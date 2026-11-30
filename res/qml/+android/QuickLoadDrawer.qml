// [AI-generated text: start]
// This file was modified autonomously by an AI Agent. Human review and a real
// DJ setup test are required before committing, pushing or submitting a PR.

import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Mixxx 1.0 as Mixxx
import "Theme"
import "." as Skin

// Full-screen deck loader. This replaces the permanently docked library of
// the desktop skin: the decks get the whole screen, and the library slides up
// over them when LOAD / LIB is tapped. It closes by itself as soon as the
// target deck receives a track (also when a streaming service loads one).
Popup {
    id: root

    property string targetDeck: "[Channel1]"
    property int activeTab: 0 // kept for the old skin API; the library has its own tabs

    readonly property bool isDeck1: targetDeck === "[Channel1]"
    readonly property color deckColor: {
        switch (root.targetDeck) {
        case "[Channel2]": return "#ff6d00";
        case "[Channel3]": return "#00e676";
        case "[Channel4]": return "#e040fb";
        default: return "#00b0ff";
        }
    }
    readonly property color deckBgColor: {
        switch (root.targetDeck) {
        case "[Channel2]": return "#bf360c";
        case "[Channel3]": return "#1b5e20";
        case "[Channel4]": return "#4a148c";
        default: return "#0d47a1";
        }
    }
    readonly property string deckName: {
        switch (root.targetDeck) {
        case "[Channel2]": return "DECK 2";
        case "[Channel3]": return "DECK 3";
        case "[Channel4]": return "DECK 4";
        default: return "DECK 1";
        }
    }
    readonly property var targetPlayer: Mixxx.PlayerManager.getPlayer(root.targetDeck)

    function focusSearch() {
        library.focusSearch();
    }

    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    dim: true
    focus: true
    modal: true
    padding: 0

    // Fade in/out instead of moving y: the drawer is pinned at 0,0 and a
    // transition on a bound property would fight the position binding.
    enter: Transition {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
            from: 0
            property: "opacity"
            to: 1
        }
    }
    exit: Transition {
        NumberAnimation {
            duration: 140
            easing.type: Easing.InCubic
            from: 1
            property: "opacity"
            to: 0
        }
    }

    background: Rectangle {
        border.color: root.deckColor
        border.width: 1
        color: "#0b0d12"
        radius: 0
    }

    contentItem: ColumnLayout {
        spacing: 0

        // ================= LOADER HEADER =================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            color: "#0a0c11"
            border.color: "#1c222d"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 8

                Rectangle {
                    Layout.preferredHeight: 34
                    Layout.preferredWidth: 82
                    border.color: root.deckColor
                    border.width: 1
                    color: root.deckBgColor
                    radius: 7

                    Text {
                        anchors.centerIn: parent
                        color: "#ffffff"
                        font.bold: true
                        font.pixelSize: 11
                        font.letterSpacing: 1
                        text: root.deckName
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        color: "#ffffff"
                        elide: Text.ElideRight
                        font.bold: true
                        font.pixelSize: 14
                        text: qsTr("LOAD TRACK")
                    }
                    Text {
                        Layout.fillWidth: true
                        color: "#8f99a8"
                        elide: Text.ElideRight
                        font.pixelSize: 9
                        text: qsTr("Pick a track, then tap LOAD TO %1").arg(root.deckName)
                    }
                }

                Skin.Button {
                    Layout.preferredHeight: 40
                    Layout.preferredWidth: 116
                    backgroundColor: Qt.alpha(root.deckColor, 0.18)
                    font.pixelSize: 10
                    normalColor: root.deckColor
                    text: root.isDeck1 ? qsTr("USE DECK 2") : qsTr("USE DECK 1")

                    onClicked: root.targetDeck = root.isDeck1 ? "[Channel2]" : "[Channel1]"
                }

                Skin.Button {
                    Layout.preferredHeight: 40
                    Layout.preferredWidth: 72
                    backgroundColor: "#20242e"
                    font.pixelSize: 10
                    normalColor: "#ffffff"
                    text: qsTr("CLOSE")

                    onClicked: root.close()
                }
            }
        }

        // ================= LIBRARY / STREAMING =================
        Skin.Library {
            id: library

            Layout.fillHeight: true
            Layout.fillWidth: true
            acceptsController: root.opened
            loadTarget: root.targetDeck

            onTrackLoaded: group => root.close()
        }
    }

    // The local track list reports its loads itself; streaming services load
    // in C++. Watching the player covers both, and does not fire just from
    // opening the drawer on a deck that already has a track.
    Connections {
        target: root.targetPlayer

        function onTrackChanged() {
            if (root.opened) {
                root.close();
            }
        }
    }
}
// [AI-generated text: end]
