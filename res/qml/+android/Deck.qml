import "." as Skin
import "Console" as Console
import "Deck" as DeckComponent
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// Single screen deck of the console: track info and waveform on top, the loop
// chips under them, then the platter, the tempo fader and the eight hotcues,
// with the transport along the bottom. Nothing is hidden behind a page.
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
    readonly property string quickEffectGroup: "[QuickEffectRack1_" + group + "]"
    readonly property string deckName: group === "[Channel2]" ? "2" : (group === "[Channel3]" ? "3" : (group === "[Channel4]" ? "4" : "1"))
    readonly property var hotcueColors: ["#2F86E8", "#E5484D", "#F2A63B", "#3FBF6E", "#9B6BE8", "#E85BC0", "#E8D23F", "#3ED8E5"]

    Rectangle {
        anchors.fill: parent
        color: Theme.ink900
    }

    // Track line: title, artist and the remaining time.
    Item {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 26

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

        Rectangle {
            id: accentBar

            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: root.accent
            width: 2
        }

        Item {
            id: chromeButton

            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            height: 20
            width: 20

            Text {
                anchors.centerIn: parent
                color: Theme.muted2
                font.pixelSize: 12
                text: "☰"
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.toggleChrome()
            }
        }

        Row {
            anchors.left: chromeButton.right
            anchors.leftMargin: 4
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                color: root.accent
                font.family: "monospace"
                font.pixelSize: 12
                text: root.deckName
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                color: loadedControl.value > 0 ? Theme.paper : Theme.muted2
                elide: Text.ElideRight
                font.bold: true
                font.family: Theme.fontFamily
                font.pixelSize: 12
                text: loadedControl.value > 0 && root.currentTrack && root.currentTrack.title ? root.currentTrack.title : qsTr("Load a track")
                width: parent.width - 130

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
                anchors.verticalCenter: parent.verticalCenter
                color: root.accent
                font.family: "monospace"
                font.pixelSize: 10
                text: root.remainingText()
            }
        }
    }

    function remainingText() {
        const total = durationControl.value || 0;
        if (total <= 0) {
            return "--:--";
        }
        const t = Math.max(0, total * (1 - (positionControl.value || 0)));
        const m = Math.floor(t / 60);
        const s = Math.floor(t % 60);
        return "-" + m + ":" + (s < 10 ? "0" : "") + s;
    }

    // Scrolling waveform of the channel.
    Skin.WaveformDisplay {
        id: wave

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        group: root.group
        height: 28
        isTouchMode: true
        showHud: false
    }

    // Loop chips: in, out and the beat loop sizes.
    Row {
        id: loops

        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.top: wave.bottom
        anchors.topMargin: 3
        height: 22
        spacing: 2

        Repeater {
            model: [
                {
                    "label": qsTr("IN"),
                    "key": "loop_in"
                },
                {
                    "label": qsTr("OUT"),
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

            Console.Chip {
                required property var modelData

                group: root.group
                height: 22
                key: modelData.key
                label: modelData.label
                width: (loops.width - 18) / 10
            }
        }
    }

    // Platter, tempo and hotcues.
    Item {
        id: main

        anchors.bottom: transport.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: loops.bottom
        anchors.topMargin: 5

        readonly property real hotcueWidth: 92
        readonly property real tempoWidth: 38

        Item {
            id: platterArea

            anchors.bottom: parent.bottom
            anchors.left: root.mirror ? undefined : parent.left
            anchors.leftMargin: root.mirror ? 0 : 6
            anchors.right: root.mirror ? parent.right : undefined
            anchors.rightMargin: root.mirror ? 6 : 0
            anchors.top: parent.top
            width: parent.width - main.tempoWidth - main.hotcueWidth - 16

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.bottom: spinny.bottom
                color: Theme.muted2
                font.pixelSize: 7
                text: root.mirror ? "-REV" : "+FWD"
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.bottom: spinny.bottom
                color: Theme.muted2
                font.pixelSize: 7
                text: root.mirror ? "+FWD" : "-REV"
            }

            DeckComponent.Spinny {
                id: spinny

                accent: root.accent
                anchors.centerIn: parent
                bpmText: bpmControl.value > 0 ? bpmControl.value.toFixed(1) : "--"
                group: root.group
                height: Math.min(parent.height - 4, parent.width - 4)
                width: height
            }
        }

        // Tempo fader with its pitch bend keys.
        Item {
            id: tempoColumn

            anchors.bottom: parent.bottom
            anchors.top: parent.top
            width: main.tempoWidth
            x: root.mirror ? main.hotcueWidth + 8 : parent.width - main.hotcueWidth - 8 - main.tempoWidth

            Column {
                anchors.centerIn: parent
                spacing: 4

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 3

                    Console.Plate {
                        borderColor: Theme.hair2
                        height: 20
                        label: "-"
                        labelSize: 12
                        width: 17

                        onClicked: rateTap.value = Math.max(-1, rateTap.value - 0.04)
                    }

                    Console.Plate {
                        borderColor: Theme.hair2
                        height: 20
                        label: "+"
                        labelSize: 12
                        width: 17

                        onClicked: rateTap.value = Math.min(1, rateTap.value + 0.04)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Theme.muted2
                    font.letterSpacing: 0.8
                    font.pixelSize: 7
                    text: qsTr("PITCH")
                }

                Console.Fader {
                    anchors.horizontalCenter: parent.horizontalCenter
                    fillColor: root.accent
                    group: root.group
                    height: Math.max(60, tempoColumn.height - 130)
                    key: "rate"
                    mid: true
                    width: 34
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.accent
                    font.family: "monospace"
                    font.pixelSize: 9
                    text: (rateControl.value >= 0 ? "+" : "") + (rateControl.value * 8).toFixed(1) + "%"
                }

            }
        }

        Mixxx.ControlProxy {
            id: rateTap

            group: root.group
            key: "rate"
        }

        Mixxx.ControlProxy {
            id: rateControl

            group: root.group
            key: "rate"
        }

        // Eight hotcues in two columns, then the mode keys.
        Item {
            id: hotcues

            anchors.bottom: parent.bottom
            anchors.top: parent.top
            width: main.hotcueWidth
            x: root.mirror ? 6 : parent.width - main.hotcueWidth - 2

            Repeater {
                model: 8

                Rectangle {
                    required property int index

                    border.color: root.hotcueColors[index]
                    border.width: 1
                    color: (pad.pressed || hotcueEnabled.parameter > 0) ? root.hotcueColors[index] : "#161412"
                    height: Math.min(32, (hotcues.height - 70) / 4 - 3)
                    radius: 3
                    width: (hotcues.width - 4) / 2
                    x: (index % 2) * (width + 4)
                    y: Math.floor(index / 2) * (height + 3)

                    property alias pressed: pad.pressed

                    Text {
                        anchors.centerIn: parent
                        color: (pad.pressed || hotcueEnabled.parameter > 0) ? Theme.amberInk : root.hotcueColors[parent.index]
                        font.family: "monospace"
                        font.pixelSize: 12
                        text: parent.index + 1
                    }

                    Mixxx.ControlProxy {
                        id: hotcueControl

                        group: root.group
                        key: "hotcue_" + (parent.index + 1) + "_activate"
                    }

                    Mixxx.ControlProxy {
                        id: hotcueEnabled

                        group: root.group
                        key: "hotcue_" + (parent.index + 1) + "_enabled"
                    }

                    MouseArea {
                        id: pad

                        anchors.fill: parent

                        onPressed: hotcueControl.parameter = 1
                        onReleased: hotcueControl.parameter = 0
                    }
                }
            }

            Column {
                anchors.bottom: parent.bottom
                spacing: 3
                width: parent.width

                Console.Plate {
                    borderColor: Theme.hair
                    fillColor: "transparent"
                    height: 19
                    label: qsTr("CLEAR")
                    labelSize: 8
                    textColor: Theme.muted
                    width: parent.width

                    onClicked: clearControl.parameter = 1
                }

                Console.Plate {
                    borderColor: Theme.hair
                    fillColor: "transparent"
                    height: 19
                    label: qsTr("FX")
                    labelSize: 8
                    textColor: Theme.muted
                    width: parent.width
                }

                Console.Plate {
                    borderColor: Theme.hair
                    fillColor: "transparent"
                    height: 19
                    label: qsTr("SAMPLER")
                    labelSize: 7
                    textColor: Theme.muted
                    width: parent.width
                }
            }
        }
    }

    // Transport: previous, play/pause and next, then the mode keys.
    Item {
        id: transport

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 44

        Rectangle {
            anchors.top: parent.top
            color: Theme.hair
            height: 1
            width: parent.width
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Console.Plate {
                borderColor: Theme.hair2
                height: 34
                label: "|◀"
                labelSize: 10
                width: 30

                onClicked: beatjumpBack.parameter = 1
            }

            Console.Round {
                activeRingColor: root.accent
                group: root.group
                height: 40
                key: "play"
                label: ""
                labelSize: 8
                ringColor: root.accent
                toggle: true
                width: 44
            }

            Console.Plate {
                borderColor: Theme.hair2
                height: 34
                label: "▶|"
                labelSize: 10
                width: 30

                onClicked: beatjumpForward.parameter = 1
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Console.Plate {
                borderColor: Theme.hair
                fillColor: "transparent"
                height: 34
                label: qsTr("CUES")
                labelSize: 8
                textColor: Theme.muted
                width: 40

                onClicked: {
                    if (root.applicationWindow) {
                        root.applicationWindow.openQuickLoad(root.group);
                    }
                }
            }

            Console.Plate {
                borderColor: Theme.hair
                fillColor: "transparent"
                height: 34
                label: qsTr("SYNC")
                labelSize: 8
                textColor: syncControl.parameter > 0 ? root.accent : Theme.muted
                width: 40

                Mixxx.ControlProxy {
                    id: syncControl

                    group: root.group
                    key: "sync_enabled"
                }

                onClicked: syncControl.parameter = syncControl.parameter > 0 ? 0 : 1
            }

            Console.Plate {
                borderColor: Theme.hair
                fillColor: "transparent"
                height: 34
                label: qsTr("RESET")
                labelSize: 8
                textColor: Theme.muted
                width: 40

                onClicked: rateControl.parameter = 0.5
            }
        }
    }

    Mixxx.ControlProxy {
        id: beatjumpBack

        group: root.group
        key: "beatjump_backward"
    }

    Mixxx.ControlProxy {
        id: beatjumpForward

        group: root.group
        key: "beatjump_forward"
    }

    Mixxx.ControlProxy {
        id: clearControl

        group: root.group
        key: "hotcue_1_clear"
    }
}
