import "." as Skin
import "Console" as Console
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// Mixer column of the phone console, drawn after the reference: record and
// menu keys on top, filter and gain knobs, a big master volume in the middle
// with the tone knobs either side, both channel faders with meters and the
// wide crossfader at the bottom.
Item {
    id: root

    required property var groups
    property bool show4decks: false
    property bool columnLayout: false
    property var applicationWindow: null

    readonly property color deck1Accent: "#00DEFF"
    readonly property color deck2Accent: "#FFD234"

    implicitHeight: columnLayout ? 411 : 160
    implicitWidth: columnLayout ? 210 : 320

    component KnobCell: Item {
        property string caption: ""
        property string controlGroup: ""
        property string controlKey: ""
        property color accent: "#3A3A3A"
        property int knobSize: 32

        implicitHeight: knobSize + 12
        implicitWidth: knobSize + 6

        Console.Knob {
            anchors.horizontalCenter: parent.horizontalCenter
            accent: controlKey === "filter" ? parent.accent : "#3A3A3A"
            arc: true
            group: controlGroup
            key: controlKey
            size: knobSize
            y: 0
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#D8D8D8"
            font.family: Theme.fontFamily
            font.pixelSize: 8
            text: caption
        }
    }

    component MeterBar: Item {
        property string controlGroup: ""
        property color tint: "#00DEFF"

        height: parent ? parent.height : 100
        width: 5

        Mixxx.ControlProxy {
            id: meterValue

            group: controlGroup
            key: "vu_meter"
        }

        Repeater {
            model: 18

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                color: index / 18 < meterValue.value ? (index > 14 ? "#FF3B30" : (index > 11 ? "#FFD234" : tint)) : "#1E1E1E"
                height: 4
                width: 5
                y: parent.height - (index + 1) * 7
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#191919"
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: "#2A2A2A"
        width: 1
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: "#2A2A2A"
        width: 1
    }

    // Record, headphone mix and menu.
    Row {
        id: topRow

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 6
        height: 32
        spacing: 4

        Console.Plate {
            borderColor: "#2E2E2E"
            height: parent.height
            label: "◉ REC"
            labelSize: 10
            width: (root.width - 16) / 3

            onClicked: recordControl.parameter = recordControl.parameter > 0 ? 0 : 1
        }

        Console.Plate {
            borderColor: "#2E2E2E"
            height: parent.height
            label: "⇅"
            labelSize: 14
            width: (root.width - 16) / 3

            onClicked: {
                if (root.applicationWindow) {
                    root.parent.applicationWindow.viewMode = 3;
                }
            }
        }

        Console.Plate {
            borderColor: "#2E2E2E"
            height: parent.height
            label: "☰"
            labelSize: 12
            width: (root.width - 16) / 3

            onClicked: {
                if (root.applicationWindow) {
                    root.parent.applicationWindow.navOpen = true;
                }
            }
        }
    }

    Mixxx.ControlProxy {
        id: recordControl

        group: "[Recording]"
        key: "toggle_recording"
    }

    // Filter and gain, one pair per channel.
    Row {
        id: filterRow

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: topRow.bottom
        anchors.topMargin: 8
        height: 42
        spacing: 6

        KnobCell {
            accent: root.deck1Accent
            caption: qsTr("FILTER")
            controlGroup: "[QuickEffectRack1_" + root.groups[0] + "]"
            controlKey: "super1"
            knobSize: 32
        }

        KnobCell {
            accent: root.deck1Accent
            caption: qsTr("GAIN")
            controlGroup: root.groups[0]
            controlKey: "pregain"
            knobSize: 32
        }

        KnobCell {
            accent: root.deck2Accent
            caption: qsTr("GAIN")
            controlGroup: root.groups[1]
            controlKey: "pregain"
            knobSize: 32
        }

        KnobCell {
            accent: root.deck2Accent
            caption: qsTr("FILTER")
            controlGroup: "[QuickEffectRack1_" + root.groups[1] + "]"
            controlKey: "super1"
            knobSize: 32
        }
    }

    // Master volume in the middle of the tone knobs.
    Item {
        id: masterBlock

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: filterRow.bottom
        anchors.topMargin: 6
        height: 68
        width: 74

        Console.Knob {
            anchors.horizontalCenter: parent.horizontalCenter
            accent: "#7FE9F5"
            arc: true
            group: "[Master]"
            key: "gain"
            size: 54
            y: 0
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#D8D8D8"
            font.family: Theme.fontFamily
            font.pixelSize: 8
            text: qsTr("VOLUME")
        }
    }

    // Tone knobs, one column per channel.
    Column {
        id: toneLeft

        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.top: filterRow.bottom
        anchors.topMargin: 14
        spacing: 10

        KnobCell {
            caption: qsTr("TREBLE")
            controlGroup: root.groups[0]
            controlKey: "filterHigh"
            knobSize: 32
        }

        KnobCell {
            caption: qsTr("MID")
            controlGroup: root.groups[0]
            controlKey: "filterMid"
            knobSize: 32
        }

        KnobCell {
            caption: qsTr("BASS")
            controlGroup: root.groups[0]
            controlKey: "filterLow"
            knobSize: 32
        }
    }

    Column {
        id: toneRight

        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.top: filterRow.bottom
        anchors.topMargin: 14
        spacing: 10

        KnobCell {
            caption: qsTr("TREBLE")
            controlGroup: root.groups[1]
            controlKey: "filterHigh"
            knobSize: 32
        }

        KnobCell {
            caption: qsTr("MID")
            controlGroup: root.groups[1]
            controlKey: "filterMid"
            knobSize: 32
        }

        KnobCell {
            caption: qsTr("BASS")
            controlGroup: root.groups[1]
            controlKey: "filterLow"
            knobSize: 32
        }
    }

    // Channel meters and faders.
    MeterBar {
        id: meter1

        anchors.left: fader1.left
        anchors.leftMargin: -11
        controlGroup: root.groups[0]
        height: 104
        tint: root.deck1Accent
        y: 196
    }

    MeterBar {
        id: meter2

        anchors.left: fader2.right
        anchors.leftMargin: 6
        controlGroup: root.groups[1]
        height: 104
        tint: root.deck2Accent
        y: 196
    }

    Console.Fader {
        id: fader1

        fillColor: root.deck1Accent
        group: root.groups[0]
        handleHeight: 18
        handleWidth: 28
        height: 128
        key: "volume"
        width: 28
        x: root.width / 2 - 46
        y: 200
    }

    Console.Fader {
        id: fader2

        fillColor: root.deck2Accent
        group: root.groups[1]
        handleHeight: 18
        handleWidth: 28
        height: 128
        key: "volume"
        width: 28
        x: root.width / 2 + 18
        y: 200
    }

    // Ruler ticks beside the fader tracks.
    Canvas {
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = "#2C2C2C";
            ctx.lineWidth = 1;
            for (let i = 0; i < 22; i++) {
                const yy = 200 + i * 6;
                ctx.beginPath();
                ctx.moveTo(root.width / 2 - 64, yy);
                ctx.lineTo(root.width / 2 - 56, yy);
                ctx.moveTo(root.width / 2 + 56, yy);
                ctx.lineTo(root.width / 2 + 64, yy);
                ctx.stroke();
            }
        }
    }

    // Sampler keys, tinted per channel.
    Row {
        id: samplerRow

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: crossBlock.top
        anchors.bottomMargin: 6
        height: 34
        spacing: 92

        Console.Plate {
            borderColor: root.deck1Accent
            height: parent.height
            label: "♫+"
            labelSize: 15
            textColor: root.deck1Accent
            width: 50

            onClicked: {
                if (root.applicationWindow) {
                    root.parent.applicationWindow.viewMode = 3;
                }
            }
        }

        Console.Plate {
            borderColor: root.deck2Accent
            height: parent.height
            label: "♫+"
            labelSize: 15
            textColor: root.deck2Accent
            width: 50

            onClicked: {
                if (root.applicationWindow) {
                    root.parent.applicationWindow.viewMode = 3;
                }
            }
        }
    }

    // Crossfader.
    Item {
        id: crossBlock

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        height: 30
        width: parent.width - 8

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            color: "#BDBDBD"
            font.family: Theme.fontFamily
            font.pixelSize: 10
            text: "< A"
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: "#BDBDBD"
            font.family: Theme.fontFamily
            font.pixelSize: 10
            text: "B >"
        }

        Console.Crossfader {
            anchors.centerIn: parent
            height: 26
            width: parent.width - 64
        }
    }

    // Tick marks under the faders, a small detail of the reference.
    Canvas {
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
        }
    }
}
