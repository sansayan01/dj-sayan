// [AI-generated text: start]
// This file was modified autonomously by an AI Agent. Human review and a real
// DJ setup test are required before committing, pushing or submitting a PR.

import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts
import "Theme"
import "Deck" as DeckComponent

// Touch-first deck for phones and tablets.
//
// The desktop skin lets the user rearrange a layout model and hides parts
// that do not fit (which is why the jog wheel disappeared on a phone). This
// variant always shows the same controls, sized from the deck's own height:
//
//   header      deck number, title/artist, key, PFL, LOAD, tools
//   waveform    scrolling waveform, scratchable and pinch-zoomable
//   middle      large jog wheel + vertical tempo/key rail
//   transport   PLAY, CUE, SYNC, PADS (mirrored for deck 2/4)
//
// Hotcues, loops and stems open in a full-deck pad layer, so they stay big
// enough for fingers without taking height away from the jog wheel.
Item {
    id: root

    required property string group

    property bool editMode: false
    property bool minimized: false
    property int mobilePadView: 0 // kept for the controller/skin API
    property bool padsOpen: false
    property var deckPlayer: Mixxx.PlayerManager.getPlayer(group)
    readonly property var currentTrack: deckPlayer ? deckPlayer.currentTrack : null
    clip: true

    readonly property bool isDeck1: group === "[Channel1]"
    readonly property bool isDeck2: group === "[Channel2]"
    readonly property bool isDeck3: group === "[Channel3]"
    readonly property bool isOddDeck: isDeck1 || isDeck3
    readonly property int deckNumber: isDeck1 ? 1 : (isDeck2 ? 2 : (isDeck3 ? 3 : 4))
    readonly property color deckColor: isDeck1 ? "#00b0ff" : (isDeck2 ? "#ff6d00" : (isDeck3 ? "#00e676" : "#e040fb"))
    readonly property color deckBgColor: isDeck1 ? "#0d47a1" : (isDeck2 ? "#bf360c" : (isDeck3 ? "#1b5e20" : "#4a148c"))
    readonly property string deckName: "DECK " + deckNumber
    // Short decks (four decks on a phone) drop the waveform and shrink the
    // rows instead of letting the jog wheel collapse to nothing.
    readonly property bool compact: height < 240
    readonly property int headerHeight: compact ? 30 : 38
    readonly property int waveHeight: compact ? 0 : 44
    readonly property int transportHeight: compact ? 46 : 60
    readonly property int railWidth: compact ? 44 : 54

    signal toggleFocus
    signal loadRequested(string group)

    // ================= TEMPO / KEY RAIL =================
    component TempoRail: Item {
        id: rail

        required property string group
        required property color accent
        required property bool compact

        Rectangle {
            anchors.fill: parent
            border.color: "#161a22"
            border.width: 1
            color: "#0a0c11"
            radius: 8
        }

        Skin.Button {
            id: keyButton

            anchors.left: parent.left
            anchors.leftMargin: 3
            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.top: parent.top
            anchors.topMargin: 3
            backgroundColor: railKeylockControl.value > 0 ? Qt.alpha(rail.accent, 0.24) : "#151922"
            font.pixelSize: rail.compact ? 8 : 9
            height: rail.compact ? 20 : 26
            normalColor: railKeylockControl.value > 0 ? rail.accent : "#8b95a5"
            text: {
                if (railKeyControl.value === "" || railKeyControl.value === undefined) {
                    return qsTr("KEY");
                }
                return railKeyControl.value.toString();
            }

            onClicked: railKeylockControl.value = railKeylockControl.value > 0 ? 0 : 1
        }

        Item {
            id: faderArea

            anchors.bottom: bendRow.top
            anchors.bottomMargin: 3
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.top: keyButton.bottom
            anchors.topMargin: 3

            Skin.ControlFader {
                anchors.fill: parent
                bar.color: rail.accent
                bar.margin: 0
                bar.start: 0.5
                bg: Theme.imgBpmSliderBackground
                group: rail.group
                key: "rate"
            }
        }

        Row {
            id: bendRow

            anchors.bottom: rail.compact ? parent.bottom : rangeButton.top
            anchors.bottomMargin: rail.compact ? 3 : 2
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.right: parent.right
            anchors.rightMargin: 2
            height: rail.compact ? 20 : 24
            spacing: 2

            Skin.Button {
                arrowLeft: true
                backgroundColor: "#151922"
                height: parent.height
                normalColor: "#cfd6e0"
                width: (parent.width - parent.spacing) / 2

                onPressedChanged: rateTempDown.value = pressed ? 1 : 0

                Mixxx.ControlProxy {
                    id: rateTempDown
                    group: rail.group
                    key: "rate_temp_down"
                }
            }
            Skin.Button {
                arrowRight: true
                backgroundColor: "#151922"
                height: parent.height
                normalColor: "#cfd6e0"
                width: (parent.width - parent.spacing) / 2

                onPressedChanged: rateTempUp.value = pressed ? 1 : 0

                Mixxx.ControlProxy {
                    id: rateTempUp
                    group: rail.group
                    key: "rate_temp_up"
                }
            }
        }

        Skin.RangeButton {
            id: rangeButton

            anchors.bottom: parent.bottom
            anchors.bottomMargin: 3
            anchors.left: parent.left
            anchors.leftMargin: 3
            anchors.right: parent.right
            anchors.rightMargin: 3
            font.pixelSize: 8
            group: rail.group
            height: 22
            visible: !rail.compact
        }

        Mixxx.ControlProxy {
            id: railKeyControl

            group: rail.group
            key: "key"
        }
        Mixxx.ControlProxy {
            id: railKeylockControl

            group: rail.group
            key: "keylock"
        }
    }

    // ---- minimized strip, used while the full-screen library is open ----
    Rectangle {
        anchors.fill: parent
        color: "#0a0c11"
        visible: root.minimized

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 6

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 24
                color: Qt.alpha(root.deckColor, 0.18)
                radius: 6
                border.color: root.deckColor
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    color: "#ffffff"
                    font.bold: true
                    font.pixelSize: 11
                    text: root.deckNumber
                }
            }
            Text {
                Layout.fillWidth: true
                color: "#ffffff"
                elide: Text.ElideRight
                font.bold: true
                font.pixelSize: 11
                text: (root.deckPlayer?.isLoaded && root.currentTrack?.title) ? root.currentTrack.title : qsTr("No track loaded")
            }
            Text {
                color: root.deckColor
                font.bold: true
                font.pixelSize: 10
                text: bpmMiniControl.value > 0 ? bpmMiniControl.value.toFixed(1) + " BPM" : "-- BPM"

                Mixxx.ControlProxy {
                    id: bpmMiniControl
                    group: root.group
                    key: "bpm"
                }
            }
        }
    }

    ColumnLayout {
        id: deckColumn

        anchors.fill: parent
        spacing: 0
        visible: !root.minimized

        // ================= HEADER =================
        Rectangle {
            id: header

            Layout.fillWidth: true
            Layout.preferredHeight: root.headerHeight
            color: "#0a0c11"
            border.color: "#161a22"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                spacing: 5

                Rectangle {
                    Layout.preferredHeight: root.compact ? 20 : 24
                    Layout.preferredWidth: root.compact ? 28 : 34
                    border.color: root.deckColor
                    border.width: 1
                    color: Qt.alpha(root.deckColor, 0.16)
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        color: "#ffffff"
                        font.bold: true
                        font.pixelSize: root.compact ? 10 : 12
                        text: root.deckNumber
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        color: (root.deckPlayer?.isLoaded && root.currentTrack?.title) ? "#ffffff" : "#8c96a5"
                        elide: Text.ElideRight
                        font.bold: true
                        font.pixelSize: root.compact ? 9 : 11
                        text: (root.deckPlayer?.isLoaded && root.currentTrack?.title) ? root.currentTrack.title : qsTr("No track loaded")
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: !root.compact
                        color: root.deckColor
                        elide: Text.ElideRight
                        font.pixelSize: 8
                        text: root.currentTrack?.artist ? root.currentTrack.artist : qsTr("Tap LOAD to pick a track")
                    }
                }

                Rectangle {
                    Layout.preferredHeight: 22
                    Layout.preferredWidth: 30
                    border.color: "#2a303b"
                    border.width: 1
                    color: "#121620"
                    radius: 5
                    visible: !root.compact && keyControl.value !== "" && keyControl.value !== undefined

                    Text {
                        anchors.centerIn: parent
                        color: "#d6dce6"
                        font.bold: true
                        font.pixelSize: 9
                        text: keyControl.value ? keyControl.value.toString() : ""
                    }
                }

                Rectangle {
                    id: pflButton

                    Layout.preferredHeight: root.compact ? 20 : 24
                    Layout.preferredWidth: root.compact ? 28 : 32
                    border.color: pflControl.value > 0 ? "#ffe082" : "#2a303b"
                    border.width: 1
                    color: pflControl.value > 0 ? "#ff9800" : "#121620"
                    radius: 5

                    Text {
                        anchors.centerIn: parent
                        color: pflControl.value > 0 ? "#1a0e00" : "#9aa4b2"
                        font.bold: true
                        font.pixelSize: 8
                        text: "PFL"
                    }

                    TapHandler {
                        onTapped: pflControl.value = pflControl.value > 0 ? 0 : 1
                    }
                }

                Skin.Button {
                    Layout.preferredHeight: root.compact ? 20 : 24
                    Layout.preferredWidth: root.compact ? 40 : 48
                    backgroundColor: Qt.alpha(root.deckColor, 0.22)
                    font.pixelSize: root.compact ? 8 : 9
                    normalColor: root.deckColor
                    text: qsTr("LOAD")

                    onClicked: root.loadRequested(root.group)
                }

                Skin.Button {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: 24
                    backgroundColor: "#121620"
                    font.pixelSize: 15
                    normalColor: "#9aa4b2"
                    text: "\u22ee"
                    visible: !root.compact

                    onClicked: toolsPopup.open()
                }
            }
        }

        // ================= SCROLLING WAVEFORM =================
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.waveHeight
            clip: true
            visible: root.waveHeight > 0

            Skin.WaveformDisplay {
                anchors.fill: parent
                group: root.group
                isTouchMode: true
                showHud: false
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                color: "#161a22"
                height: 1
            }
        }

        // ================= JOG + TEMPO =================
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Item {
                id: jogArea

                anchors.bottom: parent.bottom
                anchors.left: root.isOddDeck ? parent.left : tempoRail.right
                anchors.margins: 3
                anchors.right: root.isOddDeck ? tempoRail.left : parent.right
                anchors.top: parent.top

                DeckComponent.Spinny {
                    anchors.centerIn: parent
                    group: root.group
                    height: Math.min(parent.width, parent.height)
                    width: height
                }
            }

            TempoRail {
                id: tempoRail

                accent: root.deckColor
                anchors.bottom: parent.bottom
                anchors.left: root.isOddDeck ? undefined : parent.left
                anchors.right: root.isOddDeck ? parent.right : undefined
                anchors.top: parent.top
                compact: root.compact
                group: root.group
                width: root.railWidth
            }
        }

        // ================= TRANSPORT =================
        RowLayout {
            id: transport

            Layout.fillWidth: true
            Layout.preferredHeight: root.transportHeight
            LayoutMirroring.childrenInherit: false
            LayoutMirroring.enabled: !root.isOddDeck
            spacing: 4

            Skin.Button {
                id: playButton

                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 78
                backgroundColor: playControl.value > 0 ? "#00c853" : "#161a22"
                font.bold: true
                font.pixelSize: root.compact ? 10 : 13
                normalColor: playControl.value > 0 ? "#04140a" : "#ffffff"
                pressedColor: "#00e676"
                text: playControl.value > 0 ? qsTr("PAUSE") : qsTr("PLAY")

                onClicked: playControl.value = playControl.value > 0 ? 0 : 1

                Mixxx.ControlProxy {
                    id: playControl
                    group: root.group
                    key: "play"
                }
            }

            Skin.Button {
                id: cueButton

                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 56
                backgroundColor: cueControl.value > 0 ? "#ff9100" : "#161a22"
                font.bold: true
                font.pixelSize: root.compact ? 9 : 11
                normalColor: cueControl.value > 0 ? "#1a0d00" : "#ffb74d"
                pressedColor: "#ffd180"
                text: qsTr("CUE")

                onPressedChanged: cueControl.value = pressed ? 1 : 0

                Mixxx.ControlProxy {
                    id: cueControl
                    group: root.group
                    key: "cue_default"
                }
            }

            Skin.Button {
                id: syncButton

                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 56
                backgroundColor: syncControl.value > 0 ? "#7c5cff" : "#161a22"
                font.bold: true
                font.pixelSize: root.compact ? 9 : 11
                normalColor: syncControl.value > 0 ? "#ffffff" : "#b8aaff"
                pressedColor: "#ffffff"
                text: qsTr("SYNC")

                onClicked: syncControl.value = syncControl.value > 0 ? 0 : 1
                onPressAndHold: leaderControl.value = leaderControl.value > 0 ? 0 : 1

                Mixxx.ControlProxy {
                    id: syncControl
                    group: root.group
                    key: "sync_enabled"
                }
                Mixxx.ControlProxy {
                    id: leaderControl
                    group: root.group
                    key: "sync_leader"
                }
            }

            Skin.Button {
                id: padsButton

                Layout.fillHeight: true
                Layout.preferredWidth: root.compact ? 42 : 50
                backgroundColor: root.padsOpen ? root.deckColor : "#161a22"
                font.bold: true
                font.pixelSize: root.compact ? 8 : 10
                normalColor: root.padsOpen ? "#071018" : "#9aa4b2"
                text: qsTr("PADS")

                onClicked: root.padsOpen = !root.padsOpen
            }
        }
    }

    // ================= PADS LAYER =================
    Item {
        id: padsOverlay

        anchors.fill: parent
        opacity: root.padsOpen ? 1 : 0
        visible: opacity > 0
        z: 80

        Behavior on opacity {
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutQuad
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#f2000000"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.padsOpen = false
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 5

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                spacing: 6

                Rectangle {
                    Layout.preferredWidth: 4
                    Layout.preferredHeight: 20
                    color: root.deckColor
                    radius: 2
                }
                Text {
                    Layout.fillWidth: true
                    color: "#ffffff"
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: 12
                    text: qsTr("PADS · %1").arg(root.deckName)
                }
                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 62
                    backgroundColor: "#20242e"
                    font.pixelSize: 9
                    normalColor: "#ffffff"
                    text: qsTr("CLOSE")

                    onClicked: root.padsOpen = false
                }
            }

            DeckComponent.HotcueAndStem {
                Layout.fillHeight: true
                Layout.fillWidth: true
                currentTrack: root.currentTrack
                group: root.group
            }
        }
    }

    // ================= DECK TOOLS =================
    Popup {
        id: toolsPopup

        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        height: toolsColumn.implicitHeight + 24
        modal: true
        padding: 10
        width: Math.min(250, root.width - 16)

        background: Rectangle {
            border.color: root.deckColor
            border.width: 1
            color: "#12151d"
            radius: 12
        }

        contentItem: Column {
            id: toolsColumn

            spacing: 4

            Text {
                color: root.deckColor
                font.bold: true
                font.pixelSize: 11
                text: qsTr("%1 TOOLS").arg(root.deckName)
            }
            Skin.Button {
                height: 42
                backgroundColor: reverseControl.value > 0 ? Qt.alpha(root.deckColor, 0.3) : "#181c25"
                normalColor: reverseControl.value > 0 ? root.deckColor : "#d6dce6"
                text: reverseControl.value > 0 ? qsTr("REVERSE ON") : qsTr("REVERSE")
                width: parent.width

                onClicked: reverseControl.value = reverseControl.value > 0 ? 0 : 1

                Mixxx.ControlProxy {
                    id: reverseControl
                    group: root.group
                    key: "reverse"
                }
            }
            Skin.Button {
                height: 42
                backgroundColor: quantizeControl.value > 0 ? Qt.alpha(root.deckColor, 0.3) : "#181c25"
                normalColor: quantizeControl.value > 0 ? root.deckColor : "#d6dce6"
                text: quantizeControl.value > 0 ? qsTr("QUANTIZE ON") : qsTr("QUANTIZE")
                width: parent.width

                onClicked: quantizeControl.value = quantizeControl.value > 0 ? 0 : 1

                Mixxx.ControlProxy {
                    id: quantizeControl
                    group: root.group
                    key: "quantize"
                }
            }
            Skin.Button {
                height: 42
                backgroundColor: keylockControl.value > 0 ? Qt.alpha(root.deckColor, 0.3) : "#181c25"
                normalColor: keylockControl.value > 0 ? root.deckColor : "#d6dce6"
                text: keylockControl.value > 0 ? qsTr("KEYLOCK ON") : qsTr("KEYLOCK")
                width: parent.width

                onClicked: keylockControl.value = keylockControl.value > 0 ? 0 : 1

                Mixxx.ControlProxy {
                    id: keylockControl
                    group: root.group
                    key: "keylock"
                }
            }
            Skin.Button {
                height: 42
                backgroundColor: "#181c25"
                normalColor: "#d6dce6"
                text: qsTr("BEATGRID")
                width: parent.width

                onClicked: {
                    toolsPopup.close();
                    beatgridPopup.open();
                }
            }
            Skin.Button {
                height: 42
                backgroundColor: "#181c25"
                normalColor: "#ffb74d"
                text: qsTr("EJECT TRACK")
                width: parent.width

                onClicked: {
                    ejectControl.trigger();
                    toolsPopup.close();
                }

                Mixxx.ControlProxy {
                    id: ejectControl
                    group: root.group
                    key: "eject"
                }
            }
        }
    }

    DeckComponent.BeatgridPopup {
        id: beatgridPopup

        group: root.group
    }

    Mixxx.ControlProxy {
        id: keyControl

        group: root.group
        key: "key"
    }
    Mixxx.ControlProxy {
        id: pflControl

        group: root.group
        key: "pfl"
    }

    Mixxx.PlayerDropArea {
        anchors.fill: parent
        group: root.group
    }


}
// [AI-generated text: end]
