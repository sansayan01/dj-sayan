import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Mixxx 1.0 as Mixxx
import "Theme"
import "." as Skin
import "Library/Streaming" as StreamingComponent

Popup {
    id: root

    property string targetDeck: "[Channel1]"
    property int activeTab: 0 // 0: Local Library, 1: Streaming Hub

    readonly property bool isDeck1: targetDeck === "[Channel1]"
    readonly property color deckColor: Theme.amber
    readonly property color deckBgColor: Theme.ink700
    readonly property string deckName: isDeck1 ? "DECK 1" : "DECK 2"

    // Bottom sheet: slides up over the decks, 160 ms, one surface only.
    width: parent ? parent.width : 400
    height: Math.min(620, (parent ? parent.height : 800) * 0.78)
    x: 0
    y: parent ? parent.height - height + (opened ? 0 : 40) : 0

    Behavior on y {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    dim: true

    // Loading any track closes the drawer at once, giving the full screen
    // back to the decks (both Load buttons below may target either deck).
    // Hidden: it must not take a row in the header layout.
    Repeater {
        visible: false
        model: ["[Channel1]", "[Channel2]"]

        Item {
            id: deckWatcher

            required property string modelData
            readonly property var player: Mixxx.PlayerManager.getPlayer(modelData)

            Connections {
                target: deckWatcher.player

                function onTrackChanged() {
                    if (root.opened && deckWatcher.player?.currentTrack) {
                        Qt.callLater(root.close);
                    }
                }
            }
        }
    }

    background: Rectangle {
        color: Theme.ink800
        border.color: Theme.hair
        border.width: Theme.hairline
        radius: Theme.radiusSheet

        MouseArea {
            anchors.fill: parent
            preventStealing: true
            onWheel: function(wheel) { wheel.accepted = true; }
        }
    }

    Overlay.modal: Rectangle {
        color: Theme.ink900
        opacity: 0.72

        MouseArea {
            anchors.fill: parent
            preventStealing: true
            onClicked: root.close()
        }
    }

    contentItem: ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ================= TOP DRAWER HEADER =================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            color: Theme.ink800
            border.color: Theme.hair
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.width < 500 ? 6 : 12
                anchors.rightMargin: root.width < 500 ? 6 : 12
                spacing: root.width < 500 ? 4 : 10

                // Deck target pill
                Rectangle {
                    Layout.preferredHeight: 32
                    Layout.preferredWidth: root.width < 500 ? 58 : 80
                    radius: 4
                    color: root.deckBgColor
                    border.color: root.deckColor
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: root.deckName
                        color: Theme.paper
                        font.bold: true
                        font.pixelSize: Theme.fontMicro
                        font.letterSpacing: 1
                    }
                }

                Text {
                    visible: root.width >= 500
                    text: qsTr("Load track into %1").arg(root.deckName)
                    color: Theme.paper
                    font.bold: true
                    font.pixelSize: 14
                }

                // Switch deck button
                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: root.width < 500 ? 66 : 130
                    activeColor: Theme.amberInk
                    normalColor: Theme.paper
                    font.bold: true
                    font.pixelSize: root.width < 500 ? 8 : 10
                    text: root.width < 500
                        ? (root.isDeck1 ? qsTr("DECK 2") : qsTr("DECK 1"))
                        : (root.isDeck1 ? qsTr("GO TO DECK 2") : qsTr("GO TO DECK 1"))
                    onClicked: {
                        root.targetDeck = root.isDeck1 ? "[Channel2]" : "[Channel1]";
                    }
                }

                Item { Layout.fillWidth: true }

                // Source Tabs
                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: root.width < 500 ? 72 : 110
                    activeColor: Theme.amberInk
                    normalColor: root.activeTab === 0 ? Theme.paper : Theme.muted2
                    font.bold: true
                    font.pixelSize: 10
                    text: qsTr("LOCAL MUSIC")
                    onClicked: root.activeTab = 0
                }

                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: root.width < 500 ? 84 : 120
                    activeColor: Theme.amberInk
                    normalColor: root.activeTab === 1 ? Theme.paper : Theme.muted2
                    font.bold: true
                    font.pixelSize: 10
                    text: qsTr("STREAMING HUB")
                    onClicked: root.activeTab = 1
                }

                // Close Button
                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: root.width < 500 ? 42 : 72
                    activeColor: Theme.clip
                    normalColor: Theme.paper
                    font.bold: true
                    font.pixelSize: root.width < 500 ? 8 : 10
                    text: root.width < 500 ? qsTr("X") : qsTr("CLOSE")
                    onClicked: root.close()
                }
            }
        }

        // ================= DRAWER CONTENT =================
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // 1. LOCAL LIBRARY VIEW IN DRAWER
            Item {
                anchors.fill: parent
                visible: root.activeTab === 0

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            text: qsTr("Local track collection")
                            color: Theme.muted
                            font.bold: true
                            font.pixelSize: 12
                        }

                        Item { Layout.fillWidth: true }

                        Skin.Button {
                            Layout.preferredHeight: 32
                            Layout.preferredWidth: 210
                            activeColor: Theme.amberInk
                            normalColor: Theme.paper
                            font.bold: true
                            font.pixelSize: 11
                            text: qsTr("📂 Open full library view")
                            onClicked: {
                                root.close();
                                if (typeof root.parent?.viewMode !== "undefined") {
                                    root.parent.viewMode = 2;
                                }
                            }
                        }
                    }

                    // Embedded Local Library
                    Skin.Library {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }

            // 2. STREAMING HUB IN DRAWER
            StreamingComponent.StreamingHub {
                anchors.fill: parent
                targetDeck: root.targetDeck
                visible: root.activeTab === 1
            }
        }
    }
}
