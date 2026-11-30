import "." as Skin
import "Deck" as DeckComponent
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "Theme"

// Phone deck, laid out like the landscape console: a header with the deck
// number, the track and its key, a rail of pages on the outer edge, and the
// platter with its pitch fader on the inside. The pads live on the rail pages
// so the platter keeps the height it needs.
Item {
    id: root

    required property string group
    property bool mirror: false
    property bool editMode: false
    property bool minimized: false
    property var applicationWindow: null
    // 0: deck, 1: cues, 2: loop, 3: eq, 4: fx
    property int page: 0

    signal toggleFocus

    readonly property var deckPlayer: Mixxx.PlayerManager.getPlayer(group)
    readonly property var currentTrack: deckPlayer ? deckPlayer.currentTrack : null

    Rectangle {
        anchors.fill: parent
        color: Theme.ink900
    }

    DeckComponent.InfoBar {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        editMode: root.editMode
        group: root.group
        height: 36
        minimized: root.minimized
        rightColumnWidth: 0

        onTriggerLoadTrack: {
            if (root.applicationWindow) {
                root.applicationWindow.openQuickLoad(root.group);
            }
        }
    }

    // Rail of pages, on the outer edge of the console.
    Item {
        id: rail

        readonly property int buttonHeight: Math.max(34, Math.min(46, (height - 8) / 5 - 3))

        anchors.bottom: parent.bottom
        anchors.left: root.mirror ? undefined : parent.left
        anchors.right: root.mirror ? parent.right : undefined
        anchors.top: header.bottom
        width: 52

        Rectangle {
            anchors.fill: parent
            color: Theme.ink800

            Rectangle {
                anchors.left: root.mirror ? undefined : parent.right
                anchors.right: root.mirror ? parent.left : undefined
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                color: Theme.hair
                width: 1
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 4
            spacing: 3

            Repeater {
                model: [
                    {
                        "code": "DK",
                        "label": qsTr("DECK")
                    },
                    {
                        "code": "CU",
                        "label": qsTr("CUE")
                    },
                    {
                        "code": "LP",
                        "label": qsTr("LOOP")
                    },
                    {
                        "code": "EQ",
                        "label": qsTr("EQ")
                    },
                    {
                        "code": "FX",
                        "label": qsTr("FX")
                    }
                ]

                Rectangle {
                    id: railButton

                    required property int index
                    required property var modelData

                    color: root.page === index ? Theme.ink700 : "transparent"
                    height: rail.buttonHeight
                    radius: Theme.radiusControl
                    width: rail.width - 8
                    x: 4

                    border.color: root.page === index ? Theme.hair2 : "transparent"
                    border.width: 1

                    Column {
                        anchors.centerIn: parent
                        spacing: 1

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: root.page === railButton.index ? Theme.amber : Theme.muted
                            font.family: "monospace"
                            font.pixelSize: 11
                            text: railButton.modelData.code
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: root.page === railButton.index ? Theme.paper : Theme.muted2
                            font.pixelSize: 8
                            text: railButton.modelData.label
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.page = railButton.index
                    }
                }
            }
        }
    }

    // Deck body: platter on the inside, pitch fader on the outer edge.
    Item {
        id: body

        anchors.bottom: parent.bottom
        anchors.left: root.mirror ? parent.left : rail.right
        anchors.right: root.mirror ? rail.left : parent.right
        anchors.top: header.bottom

        Item {
            id: platterHolder

            readonly property real availableWidth: body.width - pitch.width - 20

            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            anchors.left: root.mirror ? pitch.right : parent.left
            anchors.leftMargin: 6
            anchors.top: parent.top
            anchors.topMargin: 6
            width: Math.min(availableWidth, height)

            DeckComponent.Spinny {
                anchors.fill: parent
                group: root.group
            }
        }

        Item {
            id: pitch

            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            anchors.right: root.mirror ? undefined : parent.right
            anchors.left: root.mirror ? parent.left : undefined
            anchors.rightMargin: 8
            anchors.top: parent.top
            anchors.topMargin: 6
            width: 44

            Rectangle {
                anchors.fill: parent
                border.color: Theme.hair
                border.width: 1
                color: Theme.ink800
                radius: Theme.radiusControl

                Text {
                    id: pitchCaption

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 4
                    color: Theme.muted2
                    font.pixelSize: 7
                    font.letterSpacing: 0.8
                    text: qsTr("PITCH")
                }

                Mixxx.ControlProxy {
                    id: rateControl

                    group: root.group
                    key: "rate"
                }

                Item {
                    id: pitchTrack

                    anchors.bottom: pitchValue.top
                    anchors.bottomMargin: 3
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: pitchCaption.bottom
                    anchors.topMargin: 4
                    width: 12

                    Rectangle {
                        anchors.fill: parent
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: Theme.hair2
                        width: 2
                        y: 0
                    }

                    Rectangle {
                        id: pitchHandle

                        anchors.horizontalCenter: parent.horizontalCenter
                        color: Theme.paper
                        height: 8
                        radius: 1
                        width: parent.width
                        y: (1 - (rateControl.value + 1) / 2) * (pitchTrack.height - height)
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -14
                        preventStealing: true

                        onPositionChanged: mouse => {
                            if (pressed) {
                                const p = Math.max(0, Math.min(1, mouse.y / pitchTrack.height));
                                rateControl.value = Math.max(-1, Math.min(1, 1 - 2 * p));
                            }
                        }
                    }
                }

                Text {
                    id: pitchValue

                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Theme.muted
                    font.family: "monospace"
                    font.pixelSize: 9
                    text: (rateControl.value >= 0 ? "+" : "") + (rateControl.value * 100).toFixed(1) + "%"
                }
            }
        }

        // Pages that replace the platter.
        DeckComponent.HotcueAndStem {
            anchors.fill: parent
            currentTrack: root.currentTrack
            group: root.group
            visible: root.page === 1
        }

        DeckComponent.Loop {
            id: loopPage

            anchors.fill: parent
            anchors.margins: 6
            group: root.group
            visible: root.page === 2
        }

        Skin.EqColumn {
            anchors.fill: parent
            anchors.margins: 6
            group: root.group
            visible: root.page === 3
        }

        Item {
            anchors.fill: parent
            visible: root.page === 4

            Text {
                anchors.centerIn: parent
                color: Theme.muted2
                font.pixelSize: 11
                text: qsTr("FX assignments")
            }
        }
    }
}
