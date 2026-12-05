import "Console" as Console
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// Mixer of the phone console, redrawn after the reference mock: the record key
// row, the four filter and gain knobs, a master volume in a cyan ring, both
// channel faders tight together in the middle, the three band knobs with their
// kill keys and the EQ bracket either side, the sampler keys and the wide
// crossfader at the bottom.
Item {
    id: root

    // The console chrome lives in the main window, these ask it to act.
    signal settingsRequested
    signal waveViewRequested
    signal quickLoadRequested(string group)

    required property var groups
    property bool show4decks: false
    property bool columnLayout: false
    property var applicationWindow: null

    readonly property color deck1Accent: "#00DEFF"
    readonly property color deck2Accent: "#FFD234"
    readonly property color bandHigh: "#3ED8E5"
    readonly property color bandLow: "#E5533B"
    readonly property color bandMid: "#E8D23F"

    // Sizes. The knobs are the wide part of the reference, so the fader pair is
    // pulled close together and the band knobs take the width that frees up.
    readonly property int knobSize: 40
    readonly property int killHeight: 26
    readonly property int killWidth: 9
    readonly property int masterKnob: 46
    readonly property int masterRing: 62
    readonly property real captionHeight: 13
    readonly property real eqPitch: 52
    readonly property real gutters: 9
    readonly property real knobLabelSpace: knobSize + captionHeight

    // Everything stays inside a fixed stage, so portrait leaves the same
    // console centred instead of stretching it over the whole width.
    readonly property real stageLeft: Math.max(0, (width - Math.min(width, 250)) / 2)
    readonly property real stageWidth: Math.min(width, 250)
    readonly property real columnLeft: stageLeft + gutters + knobSize / 2
    readonly property real columnRight: stageLeft + stageWidth - gutters - knobSize / 2
    readonly property real fader1Center: width / 2 - 20
    readonly property real fader2Center: width / 2 + 20

    // Vertical rhythm, from the key row down to the crossfader.
    readonly property real topRowTop: 6
    readonly property real topRowHeight: 30
    readonly property real knobRowTop: topRowTop + topRowHeight + 6
    readonly property real toneTop: knobRowTop + knobLabelSpace + 8
    readonly property real masterTop: knobRowTop + knobLabelSpace + 4
    readonly property real faderTop: masterTop + masterRing + captionHeight + 8
    readonly property real crossTop: Math.max(faderTop + 40, height - 30)
    readonly property real samplerTop: crossTop - 8 - 36

    implicitHeight: columnLayout ? 411 : 160
    implicitWidth: columnLayout ? 210 : 320

    Rectangle {
        anchors.fill: parent
        color: "#191919"
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.top: parent.top
        color: "#2A2A2A"
        width: 1
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.top: parent.top
        color: "#2A2A2A"
        width: 1
    }

    component KnobCell: Item {
        id: cell

        property string caption: ""
        property real centerX: 0
        property string controlGroup: ""
        property string controlKey: ""
        property int knobSize: root.knobSize
        property real resetValue: NaN
        property color accent: "#EDE7DB"

        implicitHeight: cell.knobSize + root.captionHeight
        implicitWidth: cell.knobSize + 8
        x: cell.centerX - width / 2
        y: 0

        Console.Knob {
            anchors.horizontalCenter: parent.horizontalCenter
            accent: cell.accent
            group: cell.controlGroup
            key: cell.controlKey
            resetValue: cell.resetValue
            size: cell.knobSize
            y: 0
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#B6B0A6"
            font.family: Theme.fontFamily
            font.letterSpacing: 0.5
            font.pixelSize: 9
            text: cell.caption
        }
    }

    // Kill key of one EQ band: a slim coloured pill next to the knob.
    component KillKey: Item {
        id: key

        property string controlGroup: ""
        property string controlKey: ""
        property color tint: "#3ED8E5"

        height: root.killHeight
        width: root.killWidth

        Rectangle {
            anchors.fill: parent
            border.color: Qt.rgba(key.tint.r, key.tint.g, key.tint.b, 0.55)
            border.width: 1
            color: killControl.parameter > 0.5 ? key.tint : Qt.rgba(key.tint.r, key.tint.g, key.tint.b, 0.22)
            radius: 3
        }

        Mixxx.ControlProxy {
            id: killControl

            group: key.controlGroup
            key: key.controlKey
        }

        MouseArea {
            anchors.fill: parent
            anchors.bottomMargin: -8
            anchors.leftMargin: -6
            anchors.rightMargin: -6
            anchors.topMargin: -8
            onClicked: killControl.parameter = killControl.parameter > 0.5 ? 0 : 1
        }
    }

    // "EQ" bracket on the outer edge of a band column.
    Item {
        id: eqBracketLeft

        height: Math.round(root.eqPitch * 3 - root.captionHeight)
        width: root.gutters
        x: root.stageLeft
        y: root.toneTop

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.top: parent.top
            color: "#2E2B28"
            width: 1
            x: parent.width - 3
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: parent.width - 4
            anchors.top: parent.top
            color: "#2E2B28"
            height: 1
            width: 4
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.leftMargin: parent.width - 4
            color: "#2E2B28"
            height: 1
            width: 4
        }

        Text {
            anchors.centerIn: parent
            color: "#8A857D"
            font.family: Theme.fontFamily
            font.letterSpacing: 1
            font.pixelSize: 9
            rotation: -90
            text: qsTr("EQ")
            transformOrigin: Item.Center
        }
    }

    Item {
        id: eqBracketRight

        height: eqBracketLeft.height
        width: root.gutters
        x: root.stageLeft + root.stageWidth - root.gutters
        y: root.toneTop

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.top: parent.top
            color: "#2E2B28"
            width: 1
            x: 2
        }

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            color: "#2E2B28"
            height: 1
            width: 4
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            color: "#2E2B28"
            height: 1
            width: 4
        }

        Text {
            anchors.centerIn: parent
            color: "#8A857D"
            font.family: Theme.fontFamily
            font.letterSpacing: 1
            font.pixelSize: 9
            rotation: 90
            text: qsTr("EQ")
            transformOrigin: Item.Center
        }
    }

    // The cyan ring of the master volume, straight from the reference.
    Canvas {
        id: masterRingCanvas

        height: root.masterRing
        width: root.masterRing
        x: Math.round((root.width - width) / 2)
        y: root.masterTop

        onPaint: {
            const ctx = getContext("2d");
            const cx = width / 2;
            const cy = height / 2;
            const r = Math.min(width, height) / 2 - 3;
            const start = Math.PI * 0.75;
            const sweep = Math.PI * 1.5;
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "butt";

            ctx.beginPath();
            ctx.strokeStyle = "#14333A";
            ctx.lineWidth = 5;
            ctx.arc(cx, cy, r, start, start + sweep);
            ctx.stroke();

            ctx.beginPath();
            ctx.strokeStyle = "#22C7DE";
            ctx.lineWidth = 5;
            ctx.arc(cx, cy, r, start, start + sweep * 0.86);
            ctx.stroke();

            ctx.beginPath();
            ctx.strokeStyle = "#C6E455";
            ctx.lineWidth = 5;
            ctx.arc(cx, cy, r, start + sweep * 0.86, start + sweep * 0.96);
            ctx.stroke();
        }
    }

    // Per channel output meter, the dashes that fade up beside the faders.
    component MeterBar: Item {
        property string controlGroup: ""
        property color tint: "#00DEFF"

        height: Math.max(20, root.crossTop - 10 - root.faderTop)
        width: 4

        Mixxx.ControlProxy {
            id: meterValue

            group: controlGroup
            key: "vu_meter"
        }

        Repeater {
            model: 18

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                color: index / 18 < meterValue.value ? (index > 14 ? root.bandLow : (index > 11 ? root.bandMid : parent.tint)) : "#302C28"
                height: 4
                width: 4
                y: parent.height - (index + 1) * (parent.height / 18)
            }
        }
    }

    // Record, headphone mix and menu.
    Row {
        id: topRow

        anchors.left: parent.left
        anchors.leftMargin: root.stageLeft + 4
        anchors.top: parent.top
        anchors.topMargin: root.topRowTop
        height: root.topRowHeight
        spacing: 4
        width: root.stageWidth - 8

        Rectangle {
            border.color: "#2E2E2E"
            border.width: 1
            color: "#1B1A19"
            height: parent.height
            radius: 4
            width: (root.stageWidth - 16) / 3

            Row {
                anchors.centerIn: parent
                spacing: 5

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    border.color: "#E5484D"
                    border.width: 1.5
                    color: "#1B1A19"
                    height: 13
                    radius: 6.5
                    width: 13

                    Rectangle {
                        anchors.centerIn: parent
                        color: "#E5484D"
                        height: 5
                        radius: 2.5
                        width: 5
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#F1ECE3"
                    font.bold: true
                    font.family: Theme.fontFamily
                    font.letterSpacing: 1
                    font.pixelSize: 10
                    text: qsTr("REC")
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: recordControl.parameter = recordControl.parameter > 0 ? 0 : 1
            }
        }

        Console.Plate {
            borderColor: "#2E2E2E"
            fillColor: "#1B1A19"
            height: parent.height
            label: "⇅"
            labelSize: 14
            width: (root.stageWidth - 16) / 3

            onClicked: root.waveViewRequested()
        }

        Console.Plate {
            borderColor: "#2E2E2E"
            fillColor: "#1B1A19"
            height: parent.height
            label: "☰"
            labelSize: 12
            width: (root.stageWidth - 16) / 3

            onClicked: root.settingsRequested()
        }
    }

    Mixxx.ControlProxy {
        id: recordControl

        group: "[Recording]"
        key: "toggle_recording"
    }

    Mixxx.ControlProxy {
        id: headphoneControl1

        group: root.groups[0]
        key: "pfl"
    }

    Mixxx.ControlProxy {
        id: headphoneControl2

        group: root.groups[1]
        key: "pfl"
    }

    // FILTER | GAIN | GAIN | FILTER.
    KnobCell {
        caption: qsTr("FILTER")
        centerX: root.columnLeft
        controlGroup: "[QuickEffectRack1_" + root.groups[0] + "]"
        controlKey: "super1"
        y: root.knobRowTop
    }
    KnobCell {
        caption: qsTr("GAIN")
        centerX: root.columnLeft + (root.columnRight - root.columnLeft) / 3
        controlGroup: root.groups[0]
        controlKey: "pregain"
        resetValue: 1
        y: root.knobRowTop
    }
    KnobCell {
        caption: qsTr("GAIN")
        centerX: root.columnLeft + (root.columnRight - root.columnLeft) * 2 / 3
        controlGroup: root.groups[1]
        controlKey: "pregain"
        resetValue: 1
        y: root.knobRowTop
    }
    KnobCell {
        caption: qsTr("FILTER")
        centerX: root.columnRight
        controlGroup: "[QuickEffectRack1_" + root.groups[1] + "]"
        controlKey: "super1"
        y: root.knobRowTop
    }

    // Master volume.
    Console.Knob {
        accent: "#22C7DE"
        group: "[Master]"
        key: "gain"
        resetValue: 1
        size: root.masterKnob
        x: Math.round((root.width - width) / 2)
        y: root.masterTop + Math.round((root.masterRing - root.masterKnob) / 2)
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#B6B0A6"
        font.family: Theme.fontFamily
        font.letterSpacing: 0.5
        font.pixelSize: 9
        text: qsTr("VOLUME")
        y: root.masterTop + root.masterRing
    }

    // Band knobs and their kill keys, one column per channel.
    Item {
        id: toneLeft

        height: root.eqPitch * 3 - root.captionHeight
        width: root.stageWidth
        x: root.stageLeft
        y: root.toneTop

        KnobCell {
            caption: qsTr("TREBLE")
            centerX: root.columnLeft - root.stageLeft
            controlGroup: root.groups[0]
            controlKey: "filterHigh"
            y: 0
        }
        KnobCell {
            caption: qsTr("MID")
            centerX: root.columnLeft - root.stageLeft
            controlGroup: root.groups[0]
            controlKey: "filterMid"
            y: root.eqPitch
        }
        KnobCell {
            caption: qsTr("BASS")
            centerX: root.columnLeft - root.stageLeft
            controlGroup: root.groups[0]
            controlKey: "filterLow"
            y: root.eqPitch * 2
        }

        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[0] + "_Effect1]"
            controlKey: "button_parameter3"
            tint: root.bandHigh
            x: root.columnLeft - root.stageLeft + root.knobSize / 2 + 3
            y: Math.round((root.knobSize - root.killHeight) / 2)
        }
        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[0] + "_Effect1]"
            controlKey: "button_parameter2"
            tint: root.bandMid
            x: root.columnLeft - root.stageLeft + root.knobSize / 2 + 3
            y: root.eqPitch + Math.round((root.knobSize - root.killHeight) / 2)
        }
        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[0] + "_Effect1]"
            controlKey: "button_parameter1"
            tint: root.bandLow
            x: root.columnLeft - root.stageLeft + root.knobSize / 2 + 3
            y: root.eqPitch * 2 + Math.round((root.knobSize - root.killHeight) / 2)
        }
    }

    Item {
        id: toneRight

        height: toneLeft.height
        width: root.stageWidth
        x: root.stageLeft
        y: root.toneTop

        KnobCell {
            caption: qsTr("TREBLE")
            centerX: root.columnRight - root.stageLeft
            controlGroup: root.groups[1]
            controlKey: "filterHigh"
            y: 0
        }
        KnobCell {
            caption: qsTr("MID")
            centerX: root.columnRight - root.stageLeft
            controlGroup: root.groups[1]
            controlKey: "filterMid"
            y: root.eqPitch
        }
        KnobCell {
            caption: qsTr("BASS")
            centerX: root.columnRight - root.stageLeft
            controlGroup: root.groups[1]
            controlKey: "filterLow"
            y: root.eqPitch * 2
        }

        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[1] + "_Effect1]"
            controlKey: "button_parameter3"
            tint: root.bandHigh
            x: root.columnRight - root.stageLeft - root.knobSize / 2 - 3 - root.killWidth
            y: Math.round((root.knobSize - root.killHeight) / 2)
        }
        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[1] + "_Effect1]"
            controlKey: "button_parameter2"
            tint: root.bandMid
            x: root.columnRight - root.stageLeft - root.knobSize / 2 - 3 - root.killWidth
            y: root.eqPitch + Math.round((root.knobSize - root.killHeight) / 2)
        }
        KillKey {
            controlGroup: "[EqualizerRack1_" + root.groups[1] + "_Effect1]"
            controlKey: "button_parameter1"
            tint: root.bandLow
            x: root.columnRight - root.stageLeft - root.knobSize / 2 - 3 - root.killWidth
            y: root.eqPitch * 2 + Math.round((root.knobSize - root.killHeight) / 2)
        }
    }

    // Channel faders, tight together under the master volume.
    MeterBar {
        controlGroup: root.groups[0]
        tint: root.deck1Accent
        x: root.fader1Center - 21
        y: root.faderTop
    }

    MeterBar {
        controlGroup: root.groups[1]
        tint: root.deck2Accent
        x: root.fader2Center + 17
        y: root.faderTop
    }

    Console.Fader {
        id: fader1

        fillColor: root.deck1Accent
        group: root.groups[0]
        handleHeight: 20
        handleWidth: 32
        height: Math.max(40, root.crossTop - 10 - root.faderTop)
        key: "volume"
        width: 32
        x: Math.round(root.fader1Center - width / 2)
        y: root.faderTop
    }

    Console.Fader {
        id: fader2

        fillColor: root.deck2Accent
        group: root.groups[1]
        handleHeight: 20
        handleWidth: 32
        height: Math.max(40, root.crossTop - 10 - root.faderTop)
        key: "volume"
        width: 32
        x: Math.round(root.fader2Center - width / 2)
        y: root.faderTop
    }

    // Headphone cue (PFL) toggles, tinted per channel.
    Console.Plate {
        id: cueListenButton1

        borderColor: root.deck1Accent
        checked: headphoneControl1.value > 0
        checkedBorderColor: root.deck1Accent
        checkedFillColor: root.deck1Accent
        fillColor: "#141312"
        height: 36
        label: ""
        width: 52
        x: Math.round(root.columnLeft - width / 2)
        y: root.samplerTop

        onClicked: headphoneControl1.parameter = headphoneControl1.value > 0 ? 0 : 1

        Canvas {
            id: cueListenGlyph1

            property bool active: headphoneControl1.value > 0

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -3
            height: 18
            width: 20

            onActiveChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const glyphColor = cueListenGlyph1.active ? "#081013" : root.deck1Accent;
                ctx.strokeStyle = glyphColor;
                ctx.lineCap = "round";
                // Headband.
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.arc(width / 2, height - 7, 7, Math.PI, 0, false);
                ctx.stroke();
                // Ear cups.
                ctx.lineWidth = 4.5;
                ctx.beginPath();
                ctx.moveTo(3.5, height - 9);
                ctx.lineTo(3.5, height - 3);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(width - 3.5, height - 9);
                ctx.lineTo(width - 3.5, height - 3);
                ctx.stroke();
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            border.color: root.deck1Accent
            border.width: 2
            color: "transparent"
            radius: 7
            visible: cueListenButton1.checked

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: cueListenButton1.checked

                NumberAnimation {
                    duration: 650
                    easing.type: Easing.InOutQuad
                    from: 0.15
                    to: 0.8
                }
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.InOutQuad
                    from: 0.8
                    to: 0.15
                }
            }
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#081013"
            font.bold: true
            font.family: Theme.fontFamily
            font.letterSpacing: 1.2
            font.pixelSize: 7
            text: "PFL"
            visible: cueListenButton1.checked
        }
    }

    Console.Plate {
        id: cueListenButton2

        borderColor: root.deck2Accent
        checked: headphoneControl2.value > 0
        checkedBorderColor: root.deck2Accent
        checkedFillColor: root.deck2Accent
        fillColor: "#141312"
        height: 36
        label: ""
        width: 52
        x: Math.round(root.columnRight - width / 2)
        y: root.samplerTop

        onClicked: headphoneControl2.parameter = headphoneControl2.value > 0 ? 0 : 1

        Canvas {
            id: cueListenGlyph2

            property bool active: headphoneControl2.value > 0

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -3
            height: 18
            width: 20

            onActiveChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const glyphColor = cueListenGlyph2.active ? "#081013" : root.deck2Accent;
                ctx.strokeStyle = glyphColor;
                ctx.lineCap = "round";
                // Headband.
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.arc(width / 2, height - 7, 7, Math.PI, 0, false);
                ctx.stroke();
                // Ear cups.
                ctx.lineWidth = 4.5;
                ctx.beginPath();
                ctx.moveTo(3.5, height - 9);
                ctx.lineTo(3.5, height - 3);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(width - 3.5, height - 9);
                ctx.lineTo(width - 3.5, height - 3);
                ctx.stroke();
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            border.color: root.deck2Accent
            border.width: 2
            color: "transparent"
            radius: 7
            visible: cueListenButton2.checked

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: cueListenButton2.checked

                NumberAnimation {
                    duration: 650
                    easing.type: Easing.InOutQuad
                    from: 0.15
                    to: 0.8
                }
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.InOutQuad
                    from: 0.8
                    to: 0.15
                }
            }
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#081013"
            font.bold: true
            font.family: Theme.fontFamily
            font.letterSpacing: 1.2
            font.pixelSize: 7
            text: "PFL"
            visible: cueListenButton2.checked
        }
    }

    // Crossfader.
    Item {
        id: crossBlock

        height: 26
        width: root.stageWidth - 4
        x: root.stageLeft + 2
        y: root.crossTop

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
            height: 24
            width: parent.width - 62
        }
    }

    // The Android build has no QWidget preferences dialog, so the mixer
    // profile controls keep their ControlObject defaults. xFaderCurve
    // defaults to the middle of 0.6..1000 (500.3), which makes the
    // crossfader act like a switch. Use a smooth constant-power curve.
    Mixxx.ControlProxy {
        id: xFaderCurveControl

        group: "[Mixer Profile]"
        key: "xFaderCurve"
    }

    Mixxx.ControlProxy {
        id: xFaderCalibrationControl

        group: "[Mixer Profile]"
        key: "xFaderCalibration"
    }

    Mixxx.ControlProxy {
        id: xFaderModeControl

        group: "[Mixer Profile]"
        key: "xFaderMode"
    }

    Component.onCompleted: {
        // Only replace untouched defaults, so controller values are kept.
        if (Math.abs(xFaderCurveControl.value - 500.3) < 0.01 &&
                Math.abs(xFaderModeControl.value) < 0.01 &&
                Math.abs(xFaderCalibrationControl.value - 0.65) < 0.01) {
            xFaderCurveControl.value = 1.0;
            xFaderCalibrationControl.value = 0.5;
            xFaderModeControl.value = 1.0;
        }
    }
}
