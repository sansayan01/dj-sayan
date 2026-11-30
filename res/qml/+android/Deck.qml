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

    signal toggleChrome
    signal toggleFocus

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

    Mixxx.ControlProxy {
        id: clearProxy1

        group: root.group
        key: "hotcue_1_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy2

        group: root.group
        key: "hotcue_2_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy3

        group: root.group
        key: "hotcue_3_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy4

        group: root.group
        key: "hotcue_4_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy5

        group: root.group
        key: "hotcue_5_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy6

        group: root.group
        key: "hotcue_6_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy7

        group: root.group
        key: "hotcue_7_clear"
    }

    Mixxx.ControlProxy {
        id: clearProxy8

        group: root.group
        key: "hotcue_8_clear"
    }

    // Push buttons are not toggled by setParameter(), so every clear has to be
    // released again after it fired.
    function pulseControl(control) {
        control.parameter = 1;
        control.parameter = 0;
    }

    function clearHotcues() {
        pulseControl(clearProxy1);
        pulseControl(clearProxy2);
        pulseControl(clearProxy3);
        pulseControl(clearProxy4);
        pulseControl(clearProxy5);
        pulseControl(clearProxy6);
        pulseControl(clearProxy7);
        pulseControl(clearProxy8);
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
                    height: 26
                    label: "↺"
                    labelSize: 14
                    width: 26

                    onClicked: pulseControl(loopInControl)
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

                Mixxx.ControlProxy {
                    id: loopInControl

                    group: root.group
                    key: "loop_in"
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
                    model: 8

                    Item {
                        height: 24
                        width: (padGrid.width - 2) / 2

                        Console.Pad {
                            anchors.fill: parent
                            accentColor: root.hotcueColors[index]
                            group: root.group
                            hotcue: index + 1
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
                    borderColor: "#2E2E2E"
                    height: 22
                    label: qsTr("CLEAR")
                    labelSize: 10
                    textColor: root.accent
                    width: parent.width

                    onClicked: clearHotcues()
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 22
                    label: qsTr("FX")
                    labelSize: 10
                    width: parent.width
                }

                Console.Plate {
                    borderColor: "#2E2E2E"
                    height: 22
                    label: qsTr("SAMPLER")
                    labelSize: 10
                    width: parent.width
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
                height: parent.height
                label: "◀◀"
                labelSize: 15
                width: 30

                onClicked: pulseControl(beatjumpBackControl)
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
                height: parent.height
                label: "▶▶"
                labelSize: 15
                width: 30

                onClicked: pulseControl(beatjumpForwardControl)
            }

            Console.Plate {
                borderColor: "#2E2E2E"
                height: parent.height
                label: qsTr("CUES")
                labelSize: 10
                width: 44

                onClicked: {
                    if (root.applicationWindow) {
                        root.applicationWindow.openQuickLoad(root.group);
                    }
                }
            }

            Console.Plate {
                borderColor: "#2E2E2E"
                height: parent.height
                label: "↺"
                labelSize: 14
                textColor: root.accent
                width: 38

                onClicked: pulseControl(reloopControl)
            }

            Console.Plate {
                borderColor: "#2E2E2E"
                height: parent.height
                label: qsTr("SYNC")
                labelSize: 10
                width: 44

                onClicked: syncControl.parameter = syncControl.parameter > 0 ? 0 : 1
            }

            Console.Plate {
                borderColor: "#2E2E2E"
                height: parent.height
                label: qsTr("RESET")
                labelSize: 10
                textColor: "#6F6F6F"
                width: 44

                onClicked: rateControl.value = 0
            }
        }

        Mixxx.ControlProxy {
            id: beatjumpBackControl

            group: root.group
            key: "beatjump_backward"
        }

        Mixxx.ControlProxy {
            id: beatjumpForwardControl

            group: root.group
            key: "beatjump_forward"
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
