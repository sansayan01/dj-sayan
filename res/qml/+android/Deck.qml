import "." as Skin
import "Console" as Console
import "Deck" as DeckComponent
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// One deck of the phone console, laid out after the reference hardware look:
// overview, track line, scrolling waveform, loop row, then the platter, pitch
// and hotcues over a transport row. Everything stays on a single screen.
Item {
    id: root

    required property string group
    property bool mirror: false
    property var applicationWindow: null
    property color accent: "#3ED8E5"
    property bool editMode: false
    property bool minimized: false
    property int page: 0
    property bool clearMode: false
    property bool hasHotcues: false

    signal toggleChrome
    signal toggleFocus
    signal fxRequested(string group)
    signal samplerRequested(string group)

    readonly property var deckPlayer: Mixxx.PlayerManager.getPlayer(group)
    readonly property var currentTrack: deckPlayer ? deckPlayer.currentTrack : null
    readonly property string deckName: group === "[Channel2]" ? "2" : (group === "[Channel3]" ? "3" : (group === "[Channel4]" ? "4" : "1"))
    readonly property var hotcueColors: ["#00DEFF", "#FF2D55", "#FF9B21", "#5BE05B", "#B36BFF", "#FF4FD8", "#FFD234", "#2F86E8"]

    Rectangle {
        anchors.fill: parent
        color: "#1D1D1D"
    }

    Mixxx.ControlProxy {
        id: loadedControl

        group: root.group
        key: "track_loaded"
    }

    Mixxx.ControlProxy {
        id: durationControl

        group: root.group
        key: "duration"
    }

    Mixxx.ControlProxy {
        id: positionControl

        group: root.group
        key: "playposition"
    }

    Mixxx.ControlProxy {
        id: bpmControl

        group: root.group
        key: "bpm"
    }

    Mixxx.ControlProxy {
        id: loopEnabledControl

        group: root.group
        key: "loop_enabled"
    }

    // Push buttons are not toggled by setParameter(), so every trigger has to
    // be released again after it fired.
    function pulseControl(control) {
        control.parameter = 1;
        control.parameter = 0;
    }

    function refreshHotcues() {
        let any = false;
        for (let i = 0; i < padRepeater.count; i++) {
            const cell = padRepeater.itemAt(i);
            if (cell && cell.isSet) {
                any = true;
                break;
            }
        }
        root.hasHotcues = any;
        if (!any) {
            root.clearMode = false;
        }
    }

    function remainingText() {
        const total = durationControl.value || 0;
        if (total <= 0) {
            return "00:00";
        }
        const t = Math.max(0, total * (1 - (positionControl.value || 0)));
        const m = Math.floor(t / 60);
        const s = Math.floor(t % 60);
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    // Overview of the whole track, the faded strip along the top.
    Item {
        id: overview

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        clip: true
        height: 22

        Rectangle {
            anchors.fill: parent
            color: "#0B0B0B"
        }

        Skin.WaveformOverview {
            anchors.fill: parent
            group: root.group
            opacity: 0.7
        }

        // The reference overview reads cyan on black; the waveform colours
        // come from the app scheme, so tint it towards the deck accent.
        Rectangle {
            anchors.fill: parent
            color: root.accent
            opacity: loadedControl.value > 0 ? 0.30 : 0
        }
    }

    // Track line: tempo badge, title and the remaining time.
    Item {
        id: trackLine

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: overview.bottom
        height: 26

        Rectangle {
            id: bpmBadge

            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            color: root.accent
            height: 19
            radius: 3
            visible: bpmControl.value > 0
            width: 46

            Text {
                anchors.centerIn: parent
                color: "#081013"
                font.bold: true
                font.family: Theme.fontFamily
                font.pixelSize: 11
                text: bpmControl.value > 0 ? bpmControl.value.toFixed(0) : ""
            }
        }

        Text {
            id: trackTitle

            anchors.left: bpmBadge.visible ? bpmBadge.right : parent.left
            anchors.leftMargin: bpmBadge.visible ? 6 : 6
            anchors.right: timeText.left
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: loadedControl.value > 0 ? root.accent : Theme.paper
            elide: Text.ElideRight
            font.bold: true
            font.family: Theme.fontFamily
            font.pixelSize: 14
            text: loadedControl.value > 0 && root.currentTrack && root.currentTrack.title ? root.currentTrack.title : qsTr("music")

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    if (root.applicationWindow) {
                        root.applicationWindow.openQuickLoad(root.group);
                    }
                }
            }
        }

        Text {
            id: timeText

            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: root.accent
            font.family: "monospace"
            font.pixelSize: 13
            text: root.remainingText()
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            color: root.accent
            height: 1
            opacity: 0.75
        }
    }

    // Scrolling waveform of the channel.
    Skin.WaveformDisplay {
        id: wave

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: trackLine.bottom
        group: root.group
        height: 24
        isTouchMode: true
        showHud: false
    }

    // Loop row: in, out and the beat loop sizes, framed by LOOP labels.
    Item {
        id: loopRow

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: wave.bottom
        height: 26

        Text {
            id: loopLeft

            anchors.left: parent.left
            anchors.leftMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            color: "#8C8C8C"
            font.family: Theme.fontFamily
            font.pixelSize: 9
            text: qsTr("LOOP")
        }

        Row {
            id: loopChips

            anchors.left: loopLeft.right
            anchors.leftMargin: 4
            anchors.right: loopRight.left
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            height: 22
            spacing: 2

            Repeater {
                model: [
                    {
                        "label": "IN",
                        "key": "loop_in"
                    },
                    {
                        "label": "OUT",
                        "key": "loop_out"
                    },
                    {
                        "label": "1/8",
                        "key": "beatloop_0.125"
                    },
                    {
                        "label": "1/4",
                        "key": "beatloop_0.25"
                    },
                    {
                        "label": "1/2",
                        "key": "beatloop_0.5"
                    },
                    {
                        "label": "1",
                        "key": "beatloop_1"
                    },
                    {
                        "label": "2",
                        "key": "beatloop_2"
                    },
                    {
                        "label": "4",
                        "key": "beatloop_4"
                    },
                    {
                        "label": "8",
                        "key": "beatloop_8"
                    },
                    {
                        "label": "16",
                        "key": "beatloop_16"
                    }
                ]

                Item {
                    height: loopChips.height
                    width: (loopChips.width - 18) / 10

                    Console.Chip {
                        anchors.fill: parent
                        activeColor: root.accent
                        group: root.group
                        hold: modelData.key.indexOf("beatloop") === 0
                        key: modelData.key
                        label: modelData.label
                        labelSize: 10
                    }
                }
            }
        }

        Text {
            id: loopRight

            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            color: "#8C8C8C"
            font.family: Theme.fontFamily
            font.pixelSize: 9
            text: qsTr("LOOP")
        }
    }

    Item {
        id: main

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: loopRow.bottom
        anchors.bottom: parent.bottom

        // Platter with the tempo hub in the middle.
        Item {
            id: platterArea

            anchors.left: parent.left
            anchors.top: parent.top
            height: Math.min(parent.height - 46, 205)
            width: height

            Console.Jog {
                anchors.fill: parent
                accent: root.accent
                bpmText: bpmControl.value > 0 ? bpmControl.value.toFixed(1) : "--"
                group: root.group
                loaded: loadedControl.value > 0
                spinning: playControl.parameter > 0
            }
        }

        Mixxx.ControlProxy {
            id: playControl

            group: root.group
            key: "play"
        }

        // Loop and mode keys, pitch bend, tempo fader and the pitch reset.
        Item {
            id: pitchColumn

            anchors.left: platterArea.right
            anchors.leftMargin: 4
            anchors.top: parent.top
            height: parent.height - 46
            width: 72

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                y: 4

                Console.Plate {
                    borderColor: "#2E2E2E"
                    checked: loopEnabledControl.value > 0
                    checkedFillColor: root.accent
                    checkedTextColor: "#081013"
                    height: 26
                    label: "↺"
                    labelSize: 14
                    textColor: loadedControl.value > 0 ? root.accent : "#6F6F6F"
                    width: 26

                    onClicked: pulseControl(reloopControl)
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 26
                    label: "≈"
                    labelSize: 14
                    width: 26

                    onClicked: {
                        if (root.applicationWindow) {
                            root.applicationWindow.openQuickLoad(root.group);
                        }
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.paper
                font.family: Theme.fontFamily
                font.pixelSize: 9
                text: qsTr("MODE")
                y: 34
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#CFCFCF"
                font.family: Theme.fontFamily
                font.pixelSize: 9
                text: qsTr("PITCH BEND")
                y: 50
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                y: 62

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 24
                    label: "−"
                    labelSize: 16
                    width: 26

                    onClicked: {
                        rateControl.value = Math.max(-1, rateControl.value - 0.03);
                    }
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 24
                    label: "+"
                    labelSize: 16
                    width: 26

                    onClicked: {
                        rateControl.value = Math.min(1, rateControl.value + 0.03);
                    }
                }
            }

            Mixxx.ControlProxy {
                id: rateControl

                group: root.group
                key: "rate"
            }

            Console.Fader {
                anchors.horizontalCenter: parent.horizontalCenter
                fillColor: root.accent
                height: parent.height - 150
                key: "rate"
                group: root.group
                width: 12
                y: 94
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.paper
                font.family: "monospace"
                font.pixelSize: 10
                text: (rateControl.value * 100).toFixed(1) + "%"
                y: parent.height - 54
            }

            Console.Plate {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                borderColor: "#2E2E2E"
                height: 24
                label: qsTr("PITCH")
                labelSize: 9
                width: 46

                onClicked: rateControl.value = 0
            }
        }

        // Hot cues and the effect switches.
        Item {
            id: hotcueColumn

            anchors.left: pitchColumn.right
            anchors.leftMargin: 2
            anchors.right: parent.right
            anchors.top: parent.top
            height: parent.height - 46

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 2
                color: root.accent
                font.family: Theme.fontFamily
                font.pixelSize: 9
                text: qsTr("HOT CUES")
                y: 2
            }

            Grid {
                id: padGrid

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 14
                columnSpacing: 2
                columns: 2
                rowSpacing: 2

                Repeater {
                    id: padRepeater

                    model: 8

                    Item {
                        readonly property bool isSet: pad.isSet

                        height: 24
                        width: (padGrid.width - 2) / 2

                        Console.Pad {
                            id: pad

                            anchors.fill: parent
                            accentColor: root.hotcueColors[index]
                            clearMode: root.clearMode
                            group: root.group
                            hotcue: index + 1

                            onIsSetChanged: root.refreshHotcues()
                        }
                    }
                }
            }

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: padGrid.bottom
                anchors.topMargin: 4
                spacing: 2

                Console.Plate {
                    borderColor: root.hasHotcues ? root.accent : "#2E2E2E"
                    checked: root.clearMode
                    checkedFillColor: root.accent
                    checkedTextColor: "#081013"
                    height: 22
                    label: root.clearMode ? qsTr("DONE") : qsTr("CLEAR")
                    labelSize: 10
                    textColor: root.hasHotcues ? root.accent : "#6F6F6F"
                    width: parent.width

                    onClicked: {
                        if (root.hasHotcues || root.clearMode) {
                            root.clearMode = !root.clearMode;
                        }
                    }
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 22
                    label: qsTr("FX")
                    labelSize: 10
                    width: parent.width

                    onClicked: root.fxRequested(root.group)
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 22
                    label: qsTr("SAMPLER")
                    labelSize: 10
                    width: parent.width

                    onClicked: root.samplerRequested(root.group)
                }
            }
        }
    }

    // Transport along the bottom of the deck.
    Item {
        id: transport

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 34

        Row {
            anchors.fill: parent
            anchors.bottomMargin: 4
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 3
            spacing: 4

            Console.Plate {
                borderColor: "#2E2E2E"
                checked: backControl.value > 0
                checkedFillColor: root.accent
                checkedTextColor: "#081013"
                height: parent.height
                label: "◀◀"
                labelSize: 15
                width: 30

                onPressed: transport.startSeek(-1)
                onReleased: transport.stopSeek(-1)
            }

            Console.Round {
                activeRingColor: root.accent
                height: parent.height
                labelSize: 14
                ringColor: root.accent
                width: 42
                group: root.group
                key: "play"
            }

            Console.Plate {
                borderColor: "#2E2E2E"
                checked: fwdControl.value > 0
                checkedFillColor: root.accent
                checkedTextColor: "#081013"
                height: parent.height
                label: "▶▶"
                labelSize: 15
                width: 30

                onPressed: transport.startSeek(1)
                onReleased: transport.stopSeek(1)
            }

            Console.Plate {
                borderColor: loadedControl.value > 0 ? "#4A4A4A" : "#2E2E2E"
                height: parent.height
                label: qsTr("CUES")
                labelSize: 10
                textColor: loadedControl.value > 0 ? Theme.paper : "#6F6F6F"
                width: 44

                onClicked: pulseControl(cueSetControl)
            }

            Console.Plate {
                id: callCueButton

                readonly property bool hasCue: loadedControl.value > 0 && cuePointControl.value >= 0

                borderColor: hasCue ? "#4A4A4A" : "#2E2E2E"
                height: parent.height
                label: ""
                width: 38

                onClicked: pulseControl(cueGotoControl)

                onHasCueChanged: cueRecallGlyph.requestPaint()

                Canvas {
                    id: cueRecallGlyph

                    anchors.centerIn: parent
                    height: 16
                    width: 24

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        const arrowColor = callCueButton.hasCue ? root.accent : "#6F6F6F";
                        const dotColor = callCueButton.hasCue ? "#E5484D" : "#4A4A4A";

                        ctx.strokeStyle = arrowColor;
                        ctx.fillStyle = arrowColor;
                        ctx.lineWidth = 2;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";

                        // Curved return arrow pointing to the cue dot on the right.
                        ctx.beginPath();
                        ctx.moveTo(4, 12);
                        ctx.quadraticCurveTo(6, 4, 14, 5);
                        ctx.stroke();

                        ctx.beginPath();
                        ctx.moveTo(15, 5);
                        ctx.lineTo(10, 2);
                        ctx.lineTo(11, 8);
                        ctx.closePath();
                        ctx.fill();

                        ctx.beginPath();
                        ctx.fillStyle = dotColor;
                        ctx.arc(20, 10, 3, 0, Math.PI * 2);
                        ctx.fill();
                    }
                }
            }

            Console.Plate {
                borderColor: syncControl.parameter > 0 ? root.accent : "#2E2E2E"
                checked: syncControl.parameter > 0
                checkedFillColor: root.accent
                checkedTextColor: "#081013"
                height: parent.height
                label: qsTr("SYNC")
                labelSize: 10
                width: 44

                onClicked: syncControl.parameter = syncControl.parameter > 0 ? 0 : 1
            }

            Console.Plate {
                readonly property bool canReset: Math.abs(rateControl.value) > 0.0005 || syncControl.parameter > 0

                borderColor: canReset ? root.accent : "#2E2E2E"
                height: parent.height
                label: qsTr("RESET")
                labelSize: 10
                textColor: canReset ? root.accent : "#6F6F6F"
                width: 44

                onClicked: {
                    if (syncControl.parameter > 0) {
                        syncControl.parameter = 0;
                    }
                    rateControl.value = 0;
                }
            }
        }

        property int seekDir: 0
        property bool seekHeld: false

        function seekControlFor(dir) {
            return dir < 0 ? backControl : fwdControl;
        }

        function startSeek(dir) {
            const other = seekControlFor(-dir);
            if (other.parameter > 0) {
                other.parameter = 0;
            }
            seekDir = dir;
            seekHeld = true;
            seekTapTimer.restart();
            seekControlFor(dir).parameter = 1;
        }

        function stopSeek(dir) {
            if (seekDir !== dir) {
                return;
            }
            seekHeld = false;
            if (!seekTapTimer.running) {
                seekControlFor(dir).parameter = 0;
                seekDir = 0;
            }
        }

        Timer {
            id: seekTapTimer

            interval: 90

            onTriggered: {
                if (!transport.seekHeld && transport.seekDir !== 0) {
                    transport.seekControlFor(transport.seekDir).parameter = 0;
                    transport.seekDir = 0;
                }
            }
        }

        Mixxx.ControlProxy {
            id: backControl

            group: root.group
            key: "back"
        }

        Mixxx.ControlProxy {
            id: fwdControl

            group: root.group
            key: "fwd"
        }

        Mixxx.ControlProxy {
            id: cueSetControl

            group: root.group
            key: "cue_set"
        }

        Mixxx.ControlProxy {
            id: cueGotoControl

            group: root.group
            key: "cue_goto"
        }

        Mixxx.ControlProxy {
            id: cuePointControl

            group: root.group
            key: "cue_point"
        }

        Mixxx.ControlProxy {
            id: reloopControl

            group: root.group
            key: "reloop_toggle"
        }

        Mixxx.ControlProxy {
            id: syncControl

            group: root.group
            key: "sync_enabled"
        }
    }
}
