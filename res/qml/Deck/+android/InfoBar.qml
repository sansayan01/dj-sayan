import ".." as Skin
import "." as DeckComponent
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "../Theme"

// Deck header: the number, the track, the three numbers that matter.
// Nothing here is a pill: values sit on the deck, separated by space alone.
Rectangle {
    id: root

    readonly property var currentTrack: deckPlayer ? deckPlayer.currentTrack : null
    property var deckPlayer: Mixxx.PlayerManager.getPlayer(group)
    property bool editMode: false
    required property string group
    property bool minimized: false
    required property int rightColumnWidth

    readonly property bool isDeck1: group === "[Channel1]"
    readonly property bool isDeck2: group === "[Channel2]"
    readonly property string deckName: isDeck1 ? "1" : (isDeck2 ? "2" : (group === "[Channel3]" ? "3" : "4"))
    readonly property bool loaded: deckPlayer ? deckPlayer.isLoaded : false
    property int timeMode: 0

    signal triggerLoadTrack()

    color: "transparent"

    // The header is closed by one hairline, never by a filled bar.
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        color: Theme.hair
        height: 1
    }

    Mixxx.ControlProxy {
        id: bpmControl
        group: root.group
        key: "bpm"
    }

    Mixxx.ControlProxy {
        id: rateControl
        group: root.group
        key: "rate"
    }

    Mixxx.ControlProxy {
        id: durationControl
        group: root.group
        key: "duration"
    }

    Mixxx.ControlProxy {
        id: playPositionControl
        group: root.group
        key: "playposition"
        // Changes with every audio buffer. 100 ms is enough for the screen.
        updateInterval: 100
    }

    Mixxx.ControlProxy {
        id: keyControl
        group: root.group
        key: "visual_key"
    }

    Mixxx.ControlProxy {
        id: pflControl
        group: root.group
        key: "pfl"
    }

    function clockText() {
        var total = durationControl.value || 0;
        var pos = playPositionControl.value || 0;
        if (total <= 0)
            return "--:--";

        var cur = Math.max(0, Math.min(total, total * pos));
        var rem = Math.max(0, total - cur);
        var secs = root.timeMode === 0 ? cur : (root.timeMode === 1 ? rem : cur);
        var m = Math.floor(secs / 60);
        var s = Math.floor(secs % 60);
        return (root.timeMode === 1 ? "-" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignVCenter
            color: Theme.amber
            font.bold: true
            font.family: Theme.fontFamilyDisplay
            font.pixelSize: 18
            text: root.deckName
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: root.minimized ? 0 : 4
            Layout.bottomMargin: root.minimized ? 0 : 4
            spacing: 0

            Text {
                Layout.fillWidth: true
                color: root.loaded ? Theme.paper : Theme.muted2
                elide: Text.ElideRight
                font.bold: true
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                text: root.loaded && root.currentTrack && root.currentTrack.title ? root.currentTrack.title : qsTr("Load a track")
            }

            Text {
                Layout.fillWidth: true
                visible: !root.minimized
                color: Theme.muted
                elide: Text.ElideRight
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontMicro
                text: root.currentTrack && root.currentTrack.artist ? root.currentTrack.artist : ""
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            // The phone console shows the tempo on the waveform band instead.
            visible: root.width >= 430
            spacing: 0

            Text {
                Layout.alignment: Qt.AlignRight
                color: bpmControl.value > 0 ? Theme.paper : Theme.muted2
                font.bold: true
                font.family: Theme.fontFamilyDisplay
                font.pixelSize: Theme.fontValue
                text: bpmControl.value > 0 ? bpmControl.value.toFixed(1) : "--.-"

                MouseArea {
                    anchors.fill: parent
                    enabled: bpmControl.value > 0 && !root.editMode
                    onClicked: beatgridPopup.open()
                }
            }

            Text {
                Layout.alignment: Qt.AlignRight
                visible: !root.minimized && bpmControl.value > 0
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontMicro
                text: (rateControl.value * 8.0 > 0 ? "+" : "") + (rateControl.value * 8.0).toFixed(1) + "%"
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            visible: !root.minimized && root.width >= 360 && keyControl.value !== "" && keyControl.value !== undefined
            color: Theme.paper
            font.bold: true
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            text: keyControl.value !== undefined ? keyControl.value.toString() : ""
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            visible: !root.minimized && root.width >= 320
            color: Theme.paper
            font.family: Theme.fontFamilyDisplay
            font.pixelSize: Theme.fontLabel
            text: root.clockText()

            MouseArea {
                anchors.fill: parent
                onClicked: root.timeMode = (root.timeMode + 1) % 3
            }
        }

        Skin.Button {
            Layout.alignment: Qt.AlignVCenter
            // On a phone the cue lives in the mixer column.
            visible: root.width >= 520
            Layout.preferredHeight: 28
            Layout.preferredWidth: 40
            font.pixelSize: Theme.fontMicro
            highlight: pflControl.value > 0
            armedFilled: true
            text: qsTr("CUE")
            onClicked: pflControl.value = pflControl.value > 0 ? 0 : 1
        }
    }

    DeckComponent.BeatgridPopup {
        id: beatgridPopup
        group: root.group
    }
}
