import "." as Skin
import "Console" as Console
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// The mixer column of the single screen console: filter, gain and the three
// tone knobs per channel, the two channel faders and the crossfader in the
// middle, exactly like the reference skin.
Item {
    id: root

    required property var groups
    property bool show4decks: false
    property bool columnLayout: false

    readonly property color deck1Accent: "#3ED8E5"
    readonly property color deck2Accent: "#E8D23F"

    implicitHeight: columnLayout ? 411 : 160
    implicitWidth: columnLayout ? 200 : 320

    Rectangle {
        anchors.fill: parent
        color: "#0b0a09"

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: Theme.hair
            width: 1
        }

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: Theme.hair
            width: 1
        }
    }

    ChannelColumn {
        accent: root.deck1Accent
        group: root.groups[0]
        height: parent.height - 8
        width: 62
        x: 1
        y: 4
    }

    ChannelColumn {
        accent: root.deck2Accent
        group: root.groups[1]
        height: parent.height - 8
        width: 62
        x: parent.width - 63
        y: 4
    }

    // Master volume, the two channel faders and the crossfader.
    Item {
        id: center

        anchors.bottom: parent.bottom
        anchors.top: parent.top
        width: parent.width - 126
        x: 63

        Console.Knob {
            id: masterKnob

            accent: "#8FE6EE"
            anchors.horizontalCenter: parent.horizontalCenter
            group: "[Master]"
            key: "gain"
            size: 34
            y: 6
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: masterKnob.bottom
            color: Theme.muted2
            font.letterSpacing: 0.9
            font.pixelSize: 7
            text: qsTr("VOLUME")
        }

        Console.Fader {
            id: fader1

            anchors.bottom: crossArea.top
            anchors.bottomMargin: 8
            anchors.top: parent.top
            anchors.topMargin: 50
            fillColor: root.deck1Accent
            group: root.groups[0]
            handleHeight: 14
            handleWidth: 24
            key: "volume"
            width: 20
            x: parent.width / 2 - 30
        }

        Console.Fader {
            id: fader2

            anchors.bottom: crossArea.top
            anchors.bottomMargin: 8
            anchors.top: parent.top
            anchors.topMargin: 50
            fillColor: root.deck2Accent
            group: root.groups[1]
            handleHeight: 14
            handleWidth: 24
            key: "volume"
            width: 20
            x: parent.width / 2 + 10
        }

        LevelMeterV {
            accent: root.deck1Accent
            group: root.groups[0]
            height: fader1.height
            width: 3
            x: fader1.x - 6
            y: fader1.y
        }

        LevelMeterV {
            accent: root.deck2Accent
            group: root.groups[1]
            height: fader2.height
            width: 3
            x: fader2.x + fader2.width + 3
            y: fader2.y
        }

        Item {
            id: crossArea

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 58

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 2
                anchors.bottom: crossfader.top
                anchors.bottomMargin: 5
                color: Theme.muted2
                font.family: "monospace"
                font.pixelSize: 8
                text: "A"
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.bottom: crossfader.top
                anchors.bottomMargin: 5
                color: Theme.muted2
                font.family: "monospace"
                font.pixelSize: 8
                text: "B"
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: crossfader.top
                anchors.bottomMargin: 5
                color: Theme.muted2
                font.letterSpacing: 0.8
                font.pixelSize: 7
                text: qsTr("CROSSFADER")
            }

            Console.Crossfader {
                id: crossfader

                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                anchors.left: parent.left
                anchors.leftMargin: 2
                anchors.right: parent.right
                anchors.rightMargin: 2
                height: 26
            }
        }
    }

    component LevelMeterV: Item {
        id: meter

        readonly property real level: Math.max(0, Math.min(1, meterControl.parameter))

        required property color accent
        required property string group

        Mixxx.ControlProxy {
            id: meterControl

            group: meter.group
            key: "VuMeter"
        }

        Column {
            anchors.fill: parent
            spacing: 1

            Repeater {
                model: 20

                Rectangle {
                    required property int index

                    color: (20 - index) / 20 <= meter.level ? meter.accent : "#241f1a"
                    height: (meter.height - 19) / 20
                    radius: 1
                    width: meter.width
                }
            }
        }
    }

    component ChannelColumn: Item {
        id: column

        required property color accent
        required property string group

        Repeater {
            model: [
                {
                    "key": "super1",
                    "label": qsTr("FILTER"),
                    "group": "[QuickEffectRack1_" + column.group + "]"
                },
                {
                    "key": "pregain",
                    "label": qsTr("GAIN"),
                    "group": column.group
                },
                {
                    "key": "parameter3",
                    "label": qsTr("TREBLE"),
                    "group": "[EqualizerRack1_" + column.group + "_Effect1]"
                },
                {
                    "key": "parameter2",
                    "label": qsTr("MID"),
                    "group": "[EqualizerRack1_" + column.group + "_Effect1]"
                },
                {
                    "key": "parameter1",
                    "label": qsTr("BASS"),
                    "group": "[EqualizerRack1_" + column.group + "_Effect1]"
                }
            ]

            Item {
                required property int index
                required property var modelData

                height: 38
                width: column.width
                y: 4 + index * 38

                Console.Knob {
                    anchors.horizontalCenter: parent.horizontalCenter
                    group: modelData.group
                    key: modelData.key
                    size: 26
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    color: Theme.muted2
                    font.pixelSize: 6
                    text: modelData.label
                }
            }
        }

        Mixxx.ControlProxy {
            id: pflControl

            group: column.group
            key: "pfl"
        }

        Console.Plate {
            id: cueButton

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.right: parent.right
            anchors.rightMargin: 6
            borderColor: pflControl.parameter > 0 ? column.accent : Theme.hair
            checked: pflControl.parameter > 0
            checkedBorderColor: column.accent
            checkedFillColor: "transparent"
            checkedTextColor: column.accent
            fillColor: "transparent"
            height: 22
            label: qsTr("CUE")
            labelSize: 8
            labelSpacing: 0.8
            textColor: Theme.muted

            onClicked: pflControl.parameter = pflControl.parameter > 0 ? 0 : 1
        }
    }
}
