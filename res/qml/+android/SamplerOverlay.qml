import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.15
import QtQuick.Layouts 1.15
import "Theme"

// Floating phone Sampler Rack popup: 2x4 pad grid across Bank A (1-8) and
// Bank B (9-16) with TRIG/HOLD modes, loop/sync toggles, live play progress,
// and direct access to SamplePicker without crushing the decks beneath.
Item {
    id: root

    property int activeBank: 0 // 0 = Bank A (1-8), 1 = Bank B (9-16)
    property bool holdMode: false

    signal closeRequested

    function openBank(bankIndex) {
        activeBank = bankIndex === 1 ? 1 : 0;
        visible = true;
    }

    function stopAll() {
        for (let i = 0; i < stopRepeater.count; i++) {
            const item = stopRepeater.itemAt(i);
            if (item) {
                item.stopSampler();
            }
        }
    }

    function openPickerFor(samplerNumber, currentPath) {
        samplePicker.targetGroup = "[Sampler" + samplerNumber + "]";
        samplePicker.previewGroup = samplePicker.targetGroup;
        samplePicker.title = qsTr("Sampler S%1").arg(samplerNumber);
        samplePicker.current = currentPath || "";
        samplePicker.open();
    }

    // Hidden proxies for stopping all 16 samplers across both banks.
    Repeater {
        id: stopRepeater

        model: 16

        Item {
            required property int index
            readonly property string group: "[Sampler" + (index + 1) + "]"

            function stopSampler() {
                stopCueControl.parameter = 1;
                stopCueControl.parameter = 0;
                stopPlayControl.parameter = 0;
            }

            Mixxx.ControlProxy {
                id: stopPlayControl

                group: parent.group
                key: "play"
            }

            Mixxx.ControlProxy {
                id: stopCueControl

                group: parent.group
                key: "cue_gotoandstop"
            }
        }
    }

    // Dimmed backdrop: tapping outside the popup closes it.
    Rectangle {
        anchors.fill: parent
        color: "#A8000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }
    }

    Rectangle {
        id: card

        anchors.centerIn: parent
        border.color: Theme.hair2
        border.width: Theme.hairline
        color: Theme.ink900
        height: Math.min(340, parent.height - 16)
        radius: Theme.radiusSheet
        width: Math.min(840, parent.width - 24)

        // Swallow touches inside the card so they don't reach the backdrop.
        MouseArea {
            anchors.fill: parent
            onPressed: mouse => mouse.accepted = true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            // Header bar: title, banks, trigger mode, stop all, reset kit, close.
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: 6

                Rectangle {
                    color: Theme.amber
                    height: 8
                    radius: 4
                    width: 8
                }

                Text {
                    color: Theme.paper
                    font.bold: true
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    text: qsTr("SAMPLER")
                }

                // Bank A / Bank B selector.
                Rectangle {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 146
                    border.color: Theme.hair2
                    border.width: Theme.hairline
                    color: Theme.ink800
                    radius: Theme.radiusControl

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 2
                        spacing: 2

                        Repeater {
                            model: [qsTr("BANK A"), qsTr("BANK B")]

                            Skin.Button {
                                required property int index
                                required property string modelData

                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                armedFilled: true
                                font.pixelSize: 11
                                highlight: root.activeBank === index
                                text: modelData

                                onClicked: root.activeBank = index
                            }
                        }
                    }
                }

                // Trigger mode: TRIG (tap) vs HOLD (gate).
                Rectangle {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 118
                    border.color: Theme.hair2
                    border.width: Theme.hairline
                    color: Theme.ink800
                    radius: Theme.radiusControl

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 2
                        spacing: 2

                        Skin.Button {
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            armedFilled: true
                            font.pixelSize: 11
                            highlight: !root.holdMode
                            text: qsTr("TRIG")

                            onClicked: root.holdMode = false
                        }

                        Skin.Button {
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            armedFilled: true
                            font.pixelSize: 11
                            highlight: root.holdMode
                            text: qsTr("HOLD")

                            onClicked: root.holdMode = true
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 78
                    activeColor: Theme.clip
                    font.pixelSize: 11
                    normalColor: Theme.clip
                    text: qsTr("STOP ALL")

                    onClicked: root.stopAll()
                }

                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 82
                    font.pixelSize: 11
                    normalColor: Theme.muted
                    text: qsTr("RESET KIT")

                    onClicked: Mixxx.PlayerManager.resetSamplers()
                }

                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 36
                    font.pixelSize: 13
                    text: "✕"

                    onClicked: root.closeRequested()
                }
            }

            // 2x4 Pad Grid for the selected bank.
            GridLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                columnSpacing: 8
                columns: 4
                rowSpacing: 8

                Repeater {
                    model: 8

                    SamplerPadTile {
                        required property int index

                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        holdMode: root.holdMode
                        samplerNumber: root.activeBank * 8 + index + 1

                        onPickRequested: currentPath => root.openPickerFor(samplerNumber, currentPath)
                    }
                }
            }
        }
    }

    // Shared SamplePicker popup for assigning/recording/importing samples.
    Skin.SamplePicker {
        id: samplePicker

        property string targetGroup: "[Sampler1]"

        accent: Theme.amber
        defaultLabel: qsTr("Clear pad (empty)")

        onPicked: path => {
            if (path === "") {
                ejectTarget.parameter = 1;
                ejectTarget.parameter = 0;
            } else {
                Mixxx.PlayerManager.loadLocationToPlayer(path, samplePicker.targetGroup, false);
            }
        }

        Mixxx.ControlProxy {
            id: ejectTarget

            group: samplePicker.targetGroup
            key: "eject"
        }
    }

    component SamplerPadTile: Rectangle {
        id: pad

        required property int samplerNumber
        property bool holdMode: false

        signal pickRequested(string currentPath)

        readonly property string group: "[Sampler" + samplerNumber + "]"
        readonly property var player: Mixxx.PlayerManager.getPlayer(group)
        readonly property var currentTrack: player ? player.currentTrack : null
        readonly property bool loaded: loadedControl.value > 0
        readonly property bool playing: playControl.value > 0
        readonly property bool looping: repeatControl.value > 0
        readonly property bool synced: syncControl.value > 0
        readonly property string titleText: {
            if (!loaded) {
                return qsTr("Empty");
            }
            const t = currentTrack?.title || "";
            return t !== "" ? t : qsTr("Sample %1").arg(samplerNumber);
        }

        border.color: padTrigger.pressed || playing ? Theme.amber : (loaded ? Theme.hair2 : Theme.hair)
        border.width: playing ? 2 : Theme.hairline
        color: padTrigger.pressed ? Theme.ink700 : (playing ? Qt.rgba(Theme.amber.r, Theme.amber.g, Theme.amber.b, 0.14) : Theme.ink800)
        radius: Theme.radiusPanel

        Mixxx.ControlProxy {
            id: loadedControl

            group: pad.group
            key: "track_loaded"
        }

        Mixxx.ControlProxy {
            id: playControl

            group: pad.group
            key: "play"
        }

        Mixxx.ControlProxy {
            id: cuePlayControl

            group: pad.group
            key: "cue_gotoandplay"
        }

        Mixxx.ControlProxy {
            id: cueStopControl

            group: pad.group
            key: "cue_gotoandstop"
        }

        Mixxx.ControlProxy {
            id: repeatControl

            group: pad.group
            key: "repeat"
        }

        Mixxx.ControlProxy {
            id: syncControl

            group: pad.group
            key: "sync_enabled"
        }

        Mixxx.ControlProxy {
            id: posControl

            group: pad.group
            key: "playposition"
            updateInterval: 50
        }

        Mixxx.ControlProxy {
            id: vuControl

            group: pad.group
            key: "vu_meter"
            updateInterval: 50
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 4

            // Top utility bar (kept separate from padTrigger geometry).
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 24
                spacing: 4

                Rectangle {
                    Layout.preferredHeight: 20
                    Layout.preferredWidth: 30
                    color: pad.playing ? Theme.amber : Theme.ink700
                    radius: 3

                    Text {
                        anchors.centerIn: parent
                        color: pad.playing ? Theme.amberInk : (pad.loaded ? Theme.paper : Theme.muted2)
                        font.bold: true
                        font.family: Theme.fontFamilyDisplay
                        font.pixelSize: 11
                        text: "S" + pad.samplerNumber
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                // Loop toggle.
                Rectangle {
                    Layout.preferredHeight: 22
                    Layout.preferredWidth: 26
                    border.color: pad.looping ? Theme.amber : Theme.hair2
                    border.width: 1
                    color: pad.looping ? Theme.amber : Theme.ink900
                    radius: 3

                    Text {
                        anchors.centerIn: parent
                        color: pad.looping ? Theme.amberInk : Theme.muted
                        font.bold: true
                        font.pixelSize: 12
                        text: "↻"
                    }

                    TapHandler {
                        onTapped: repeatControl.parameter = pad.looping ? 0 : 1
                    }
                }

                // Sync toggle.
                Rectangle {
                    Layout.preferredHeight: 22
                    Layout.preferredWidth: 36
                    border.color: pad.synced ? Theme.amber : Theme.hair2
                    border.width: 1
                    color: pad.synced ? Theme.amber : Theme.ink900
                    radius: 3

                    Text {
                        anchors.centerIn: parent
                        color: pad.synced ? Theme.amberInk : Theme.muted
                        font.bold: true
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        text: qsTr("SYNC")
                    }

                    TapHandler {
                        onTapped: syncControl.parameter = pad.synced ? 0 : 1
                    }
                }

                // Pick / edit sample button.
                Rectangle {
                    Layout.preferredHeight: 22
                    Layout.preferredWidth: 26
                    border.color: Theme.hair2
                    border.width: 1
                    color: Theme.ink900
                    radius: 3

                    Skin.EditIcon {
                        anchors.centerIn: parent
                        color: Theme.paper
                        height: 12
                        width: 12

                        onClicked: {
                            const url = pad.currentTrack?.trackLocationUrl;
                            pad.pickRequested(url ? url.toString() : "");
                        }
                    }
                }
            }

            // Main playable pad body.
            Item {
                Layout.fillHeight: true
                Layout.fillWidth: true

                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    color: pad.playing ? Theme.amber : (pad.loaded ? Theme.paper : Theme.muted2)
                    elide: Text.ElideRight
                    font.bold: pad.loaded
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    maximumLineCount: 2
                    text: pad.titleText
                    wrapMode: Text.WordWrap
                }

                // Playback progress & VU bar along the bottom edge.
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    color: Theme.ink900
                    height: 4
                    radius: 2
                    visible: pad.loaded

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.top: parent.top
                        color: pad.playing ? Theme.amber : Theme.muted2
                        opacity: pad.playing ? 1.0 : 0.45
                        radius: 2
                        width: parent.width * Math.max(0, Math.min(1, pad.playing ? posControl.value : vuControl.value))
                    }
                }

                TapHandler {
                    id: padTrigger

                    acceptedButtons: Qt.LeftButton
                    enabled: pad.loaded
                    gesturePolicy: TapHandler.WithinBounds

                    onPressedChanged: {
                        if (pad.holdMode) {
                            if (padTrigger.pressed) {
                                cuePlayControl.parameter = 1;
                                cuePlayControl.parameter = 0;
                            } else {
                                cueStopControl.parameter = 1;
                                cueStopControl.parameter = 0;
                                playControl.parameter = 0;
                            }
                        } else if (padTrigger.pressed) {
                            if (pad.looping && pad.playing) {
                                cueStopControl.parameter = 1;
                                cueStopControl.parameter = 0;
                                playControl.parameter = 0;
                            } else {
                                cuePlayControl.parameter = 1;
                                cuePlayControl.parameter = 0;
                            }
                        }
                    }
                }
            }
        }
    }
}
