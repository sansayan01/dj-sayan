// [AI-generated text: start]
// This file was modified autonomously by an AI Agent. Human review and a real
// DJ setup test are required before committing, pushing or submitting a PR.

import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Qt5Compat.GraphicalEffects
import "Theme"

// Touch layout for Android phones and tablets (landscape).
//
// The screen is split in three: deck 1, the mixer strip and deck 2. There is
// no permanently docked library; the full-screen loader slides up over the
// decks and closes as soon as a track is loaded. Effects, samplers, the XY
// pad, the FX Station, stems and settings stay available from the menu.
Item {
    id: root

    required property ApplicationWindow applicationWindow
    property alias menuBar: nativeApplicationMenuLoader.item

    property bool editDeck: false
    property var focusedDeck: null
    property int viewMode: 1 // 1 = decks, 3 = full-screen waveforms
    property int viewModeBeforeLibrary: 1
    property bool showEffects: false
    property bool showSamplers: false
    property int samplerPage: 0
    property string lastLoadTarget: "[Channel1]"

    readonly property int numDecks: 4
    readonly property int numPreviewDecks: 1
    readonly property int numSamplers: 16
    readonly property int waveformOverviewTypeRgb: 2
    property bool show4decks: false
    // Items of the top bar hidden in Settings → Interface
    readonly property var hiddenTopBarItems: Mixxx.MobileApp.hiddenTopBarItems

    function topBarItemShown(name) {
        return root.hiddenTopBarItems.indexOf(name) < 0;
    }

    // ================= DECK STATUS (TOP BAR) =================
    component DeckStatus: Item {
        id: status

        required property string group
        required property int number

        readonly property color accent: {
            switch (status.number) {
            case 2: return "#ff6d00";
            case 3: return "#00e676";
            case 4: return "#e040fb";
            default: return "#00b0ff";
            }
        }
        readonly property var player: Mixxx.PlayerManager.getPlayer(status.group)
        readonly property var track: status.player ? status.player.currentTrack : null
        readonly property real total: durationControl.value || 0
        readonly property real position: playPositionControl.value || 0
        property bool showRemaining: true

        function formatTime(seconds) {
            const value = Math.max(0, Math.floor(seconds));
            const minutes = Math.floor(value / 60);
            const rest = value % 60;
            return minutes + ":" + (rest < 10 ? "0" : "") + rest;
        }

        Layout.fillHeight: true
        Layout.fillWidth: true

        RowLayout {
            anchors.fill: parent
            spacing: 5

            Rectangle {
                Layout.preferredHeight: 26
                Layout.preferredWidth: 26
                border.color: status.accent
                border.width: 1
                color: Qt.alpha(status.accent, 0.16)
                radius: 7

                Text {
                    anchors.centerIn: parent
                    color: "#ffffff"
                    font.bold: true
                    font.pixelSize: 11
                    text: status.number
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    color: (status.player?.isLoaded && status.track?.title) ? "#ffffff" : "#8c96a5"
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: 11
                    text: (status.player?.isLoaded && status.track?.title) ? status.track.title : qsTr("No track")
                }
                Text {
                    Layout.fillWidth: true
                    color: status.accent
                    elide: Text.ElideRight
                    font.pixelSize: 8
                    text: status.track?.artist ? status.track.artist : qsTr("Tap LOAD")
                }
            }

            ColumnLayout {
                spacing: 0

                Text {
                    Layout.alignment: Qt.AlignRight
                    color: bpmControl.value > 0 ? "#ffffff" : "#7e8796"
                    font.bold: true
                    font.pixelSize: 10
                    text: bpmControl.value > 0 ? bpmControl.value.toFixed(1) + " BPM" : "-- BPM"
                }
                Text {
                    Layout.alignment: Qt.AlignRight
                    color: status.showRemaining ? "#b9c2cf" : "#8c96a5"
                    font.pixelSize: 9
                    text: status.total > 0 ? (status.showRemaining ? "-" + status.formatTime(status.total * (1 - status.position)) : status.formatTime(status.total * status.position)) : "--:--"
                }
            }
        }

        TapHandler {
            onTapped: status.showRemaining = !status.showRemaining
        }

        Mixxx.ControlProxy {
            id: bpmControl

            group: status.group
            key: "bpm"
        }
        Mixxx.ControlProxy {
            id: durationControl

            group: status.group
            key: "duration"
        }
        Mixxx.ControlProxy {
            id: playPositionControl

            group: status.group
            key: "playposition"
            updateInterval: 100
        }
    }




    // The FX and sampler panels are bottom sheets, opened from their flags so
    // the top bar, the menu and controller mappings all share one state.
    onShowEffectsChanged: {
        if (root.showEffects) {
            samplerPopup.close();
            fxPopup.open();
        } else {
            fxPopup.close();
        }
    }
    onShowSamplersChanged: {
        if (root.showSamplers) {
            fxPopup.close();
            samplerPopup.open();
        } else {
            samplerPopup.close();
        }
    }

    // Opening a library view from the old controller mappings must not bring
    // back the docked browser: it opens the loader instead.
    onViewModeChanged: {
        if (root.viewMode === 2 || root.viewMode === 0) {
            root.viewMode = 1;
            root.openQuickLoad(root.lastLoadTarget);
        }
    }

    function openQuickLoad(group) {
        root.lastLoadTarget = (group && group.length > 0) ? group : root.lastLoadTarget;
        quickLoadDrawer.targetDeck = root.lastLoadTarget;
        quickLoadDrawer.open();
    }

    function toggleLibraryView() {
        if (quickLoadDrawer.opened) {
            quickLoadDrawer.close();
        } else {
            root.viewModeBeforeLibrary = root.viewMode === 3 ? 3 : 1;
            root.openQuickLoad(root.lastLoadTarget);
        }
    }

    Loader {
        id: nativeApplicationMenuLoader

        active: Qt.platform.os === "osx" || (Mixxx.Application.supportsGlobalMenuBar && root.applicationWindow.visibility !== Window.FullScreen)

        sourceComponent: Skin.MainMenuBar {
            actions: applicationMenuActions
        }
    }
    Skin.ApplicationMenuCommands {
        id: applicationMenuCommands

        applicationWindow: root.applicationWindow

        onShowDeveloperToolsRequested: {
            devToolsWindow.show();
            devToolsWindow.raise();
            devToolsWindow.requestActivate();
        }
    }
    Skin.ApplicationMenuActions {
        id: applicationMenuActions

        applicationWindow: root.applicationWindow
        commands: applicationMenuCommands
        numberOfDecks: root.show4decks ? root.numDecks : 2

        onFocusLibrarySearchRequested: {
            root.openQuickLoad(root.lastLoadTarget);
            Qt.callLater(() => quickLoadDrawer.focusSearch());
        }
    }
    Skin.LibraryScanSummaryDialog {
    }
    Mixxx.ControlProxy {
        group: "[App]"
        key: "num_decks"

        onInitializedChanged: {
            value = root.numDecks;
        }
    }
    Mixxx.ControlProxy {
        group: "[App]"
        key: "num_samplers"

        onInitializedChanged: {
            value = root.numSamplers;
        }
    }
    Mixxx.ControlProxy {
        group: "[App]"
        key: "num_preview_decks"

        onInitializedChanged: {
            value = root.numPreviewDecks;
        }
    }
    Mixxx.ControlProxy {
        group: "[Waveform]"
        key: "WaveformOverviewType"

        onInitializedChanged: initialized => {
            // The C++ side owns this control (read-only, seeded from
            // config at startup). Only write back when the skin setting
            // actually differs, to avoid read-only write warnings.
            if (initialized && value !== root.waveformOverviewTypeRgb) {
                value = root.waveformOverviewTypeRgb;
            }
        }
    }
    Mixxx.ControlProxy {
        id: headSplitControl
        group: "[Master]"
        key: "headSplit"
    }

    Column {
        id: content

        anchors.fill: parent
        enabled: !quickLoadDrawer.opened && !settingsPopup.opened && !fxStationLoader.active

        // ================= TOP BAR =================
        Rectangle {
            id: topBar

            color: "#0a0c11"
            height: 46
            width: parent.width
            z: 20

            Skin.CutoutInsets {
                id: topBarInset

                target: topBar
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: topBarInset.left + 8
                anchors.rightMargin: topBarInset.right + 8
                spacing: 6

                Skin.SugarLogo {
                    Layout.alignment: Qt.AlignVCenter
                    showWordmark: root.width >= 1000
                    size: 24
                }

                DeckStatus {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    group: "[Channel1]"
                    number: 1
                }

                Rectangle {
                    Layout.bottomMargin: 10
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    Layout.topMargin: 10
                    color: "#1c222d"
                }

                DeckStatus {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    group: "[Channel2]"
                    number: 2
                }

                Skin.WaveformOverview {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 120
                    group: root.focusedDeck ? root.focusedDeck.group : "[Channel1]"
                    visible: root.width >= 820
                }

                Skin.Button {
                    Layout.preferredHeight: 34
                    Layout.preferredWidth: 46
                    backgroundColor: "#151922"
                    font.pixelSize: 10
                    normalColor: "#d6dce6"
                    text: qsTr("LIB")
                    visible: root.topBarItemShown("load1") || root.topBarItemShown("load2")

                    onClicked: root.openQuickLoad(root.lastLoadTarget)
                }

                Skin.Button {
                    Layout.preferredHeight: 34
                    Layout.preferredWidth: 40
                    backgroundColor: root.showEffects ? Qt.alpha(Theme.accentColor, 0.28) : "#151922"
                    font.pixelSize: 10
                    normalColor: root.showEffects ? Theme.accentColor : "#d6dce6"
                    text: qsTr("FX")
                    visible: root.topBarItemShown("fx")

                    onClicked: root.showEffects = !root.showEffects
                }

                Skin.Button {
                    Layout.preferredHeight: 34
                    Layout.preferredWidth: 54
                    backgroundColor: "#151922"
                    font.pixelSize: 9
                    normalColor: "#d6dce6"
                    text: qsTr("MENU")

                    onClicked: mainMenu.open()
                }

                Skin.Button {
                    id: showPreferencesButton

                    Layout.preferredHeight: 34
                    Layout.preferredWidth: 40
                    activeColor: Theme.accentColor
                    backgroundColor: "#151922"
                    checked: settingsPopup.opened
                    icon.height: 20
                    icon.source: "images/gear.svg"
                    icon.width: 20

                    onClicked: {
                        if (!settingsPopup.opened) {
                            settingsPopup.open();
                        }
                    }
                    onPressAndHold: {
                        Mixxx.PreferencesDialog.show();
                    }
                }
            }
        }

        // ================= DJ VIEW =================
        Item {
            id: djView

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: topBar.bottom
            visible: root.viewMode === 1

            Skin.CutoutInsets {
                id: deckInset

                target: djView
            }

            RowLayout {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.leftMargin: deckInset.left
                anchors.right: parent.right
                anchors.rightMargin: deckInset.right
                anchors.top: parent.top
                spacing: 0

                Item {
                    id: leftDecks

                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    Deck {
                        id: deck1

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        editMode: root.editDeck
                        group: "[Channel1]"
                        height: root.show4decks ? parent.height / 2 : parent.height

                        onToggleFocus: root.focusedDeck = (root.focusedDeck === deck1) ? null : deck1
                        onLoadRequested: group => root.openQuickLoad(group)
                    }

                    Loader {
                        id: deck3

                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: deck1.bottom
                        active: root.show4decks
                        sourceComponent: Component {
                            Deck {
                                anchors.fill: parent
                                editMode: root.editDeck
                                group: "[Channel3]"

                                onToggleFocus: root.focusedDeck = (root.focusedDeck === deck3.item) ? null : deck3.item
                                onLoadRequested: group => root.openQuickLoad(group)
                            }
                        }
                    }
                }

                Mixer {
                    id: mixer

                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.max(146, Math.min(210, Math.round(root.width * (root.show4decks ? 0.25 : 0.21))))
                    groups: ["[Channel1]", "[Channel2]", "[Channel3]", "[Channel4]"]
                    show4decks: root.show4decks
                }

                Item {
                    id: rightDecks

                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    Deck {
                        id: deck2

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        editMode: root.editDeck
                        group: "[Channel2]"
                        height: root.show4decks ? parent.height / 2 : parent.height

                        onToggleFocus: root.focusedDeck = (root.focusedDeck === deck2) ? null : deck2
                        onLoadRequested: group => root.openQuickLoad(group)
                    }

                    Loader {
                        id: deck4

                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: deck2.bottom
                        active: root.show4decks
                        sourceComponent: Component {
                            Deck {
                                anchors.fill: parent
                                editMode: root.editDeck
                                group: "[Channel4]"

                                onToggleFocus: root.focusedDeck = (root.focusedDeck === deck4.item) ? null : deck4.item
                                onLoadRequested: group => root.openQuickLoad(group)
                            }
                        }
                    }
                }
            }
        }

        // ================= FULL-SCREEN WAVEFORMS =================
        Item {
            id: waveView

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: topBar.bottom
            visible: root.viewMode === 3

            Column {
                anchors.fill: parent

                Repeater {
                    model: root.show4decks ? 4 : 2

                    Skin.WaveformDisplay {
                        required property int index

                        group: `[Channel${index + 1}]`
                        height: waveView.height / (root.show4decks ? 4 : 2)
                        isTouchMode: true
                        showHud: true
                        width: waveView.width
                    }
                }
            }

            Skin.Button {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.top: parent.top
                anchors.topMargin: 8
                backgroundColor: "#cc0a0c11"
                font.pixelSize: 10
                height: 34
                normalColor: "#ffffff"
                text: qsTr("DECKS")
                width: 74
                z: 10

                onClicked: root.viewMode = 1
            }
        }
    }



    // ================= MENU =================
    Popup {
        id: mainMenu

        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        height: Math.min(root.height - 20, 360)
        modal: true
        padding: 0
        width: root.width
        x: 0
        y: root.height - height

        background: Rectangle {
            border.color: "#1c222d"
            border.width: 1
            color: "#0d1016"
            radius: 16
        }

        contentItem: ColumnLayout {
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                color: "#0a0c11"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        color: "#ffffff"
                        font.bold: true
                        font.pixelSize: 13
                        text: qsTr("MENU")
                    }
                    Skin.Button {
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 64
                        backgroundColor: "#20242e"
                        font.pixelSize: 9
                        normalColor: "#ffffff"
                        text: qsTr("CLOSE")

                        onClicked: mainMenu.close()
                    }
                }
            }

            Flickable {
                Layout.fillHeight: true
                Layout.fillWidth: true
                clip: true
                contentHeight: menuGrid.implicitHeight + 16

                GridLayout {
                    id: menuGrid

                    columnSpacing: 6
                    columns: 2
                    rowSpacing: 6
                    width: parent.width - 16
                    x: 8
                    y: 8

                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: root.viewMode === 1 ? Qt.alpha(Theme.accentColor, 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: root.viewMode === 1 ? Theme.accentColor : "#d6dce6"
                        text: qsTr("DECKS")

                        onClicked: {
                            root.viewMode = 1;
                            mainMenu.close();
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: root.viewMode === 3 ? Qt.alpha(Theme.accentColor, 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: root.viewMode === 3 ? Theme.accentColor : "#d6dce6"
                        text: qsTr("WAVEFORMS")

                        onClicked: {
                            root.viewMode = 3;
                            mainMenu.close();
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: "#151922"
                        font.pixelSize: 11
                        normalColor: "#d6dce6"
                        text: qsTr("LIBRARY")

                        onClicked: {
                            mainMenu.close();
                            root.openQuickLoad(root.lastLoadTarget);
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: root.showEffects ? Qt.alpha(Theme.accentColor, 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: root.showEffects ? Theme.accentColor : "#d6dce6"
                        text: qsTr("EFFECTS")
                        visible: root.topBarItemShown("fx")

                        onClicked: {
                            mainMenu.close();
                            root.showEffects = !root.showEffects;
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: root.showSamplers ? Qt.alpha("#ff6600", 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: root.showSamplers ? "#ffb340" : "#d6dce6"
                        text: qsTr("SAMPLERS")
                        visible: root.topBarItemShown("smpl")

                        onClicked: {
                            mainMenu.close();
                            root.showSamplers = !root.showSamplers;
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: xyPadOverlay.visible ? Qt.alpha("#d85486", 0.3) : "#151922"
                        font.pixelSize: 11
                        normalColor: xyPadOverlay.visible ? "#d85486" : "#d6dce6"
                        text: qsTr("XY PAD")
                        visible: root.topBarItemShown("xy")

                        onClicked: {
                            mainMenu.close();
                            xyPadOverlay.visible = !xyPadOverlay.visible;
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: fxStationLoader.active ? Qt.alpha("#ff4081", 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: fxStationLoader.active ? "#ff80ab" : "#d6dce6"
                        text: qsTr("FX STATION")

                        onClicked: {
                            mainMenu.close();
                            fxPopup.close();
                            fxStationLoader.active = !fxStationLoader.active;
                        }
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: headSplitControl.value > 0 ? Qt.alpha("#ff6d00", 0.28) : "#151922"
                        font.pixelSize: 11
                        normalColor: headSplitControl.value > 0 ? "#ffb74d" : "#d6dce6"
                        text: qsTr("SPLIT CUE")
                        visible: root.topBarItemShown("split")

                        onClicked: headSplitControl.value = headSplitControl.value > 0 ? 0 : 1
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: "#151922"
                        font.pixelSize: 11
                        normalColor: "#d6dce6"
                        text: qsTr("STEMS")
                        visible: Mixxx.Stems.pendingCount > 0

                        onClicked: {
                            mainMenu.close();
                            stemsOverlay.openQueue();
                        }
                    }
                    Skin.MobileRecordButton {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        visible: root.topBarItemShown("rec")
                    }
                    Skin.Button {
                        id: show4DecksButton

                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: root.show4decks ? Qt.alpha(Theme.accentColor, 0.28) : "#151922"
                        checkable: true
                        checked: root.show4decks
                        font.pixelSize: 11
                        normalColor: root.show4decks ? Theme.accentColor : "#d6dce6"
                        text: root.show4decks ? qsTr("4 DECKS · ON") : qsTr("4 DECKS")
                        visible: root.width >= 760 && root.topBarItemShown("4d")

                        onClicked: root.show4decks = !root.show4decks
                    }
                    Skin.Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        backgroundColor: "#151922"
                        font.pixelSize: 11
                        normalColor: "#d6dce6"
                        text: qsTr("SETTINGS")

                        onClicked: {
                            mainMenu.close();
                            settingsPopup.open();
                        }
                    }
                }
            }
        }
    }

    // ================= EFFECTS SHEET =================
    Popup {
        id: fxPopup

        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        height: Math.min(root.height - 40, 260)
        modal: true
        padding: 0
        width: root.width
        x: 0
        y: root.height - height

        onClosed: root.showEffects = false

        background: Rectangle {
            border.color: "#1c222d"
            border.width: 1
            color: "#0d1016"
            radius: 16
        }

        contentItem: ColumnLayout {
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                color: "#0a0c11"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        color: "#ffffff"
                        font.bold: true
                        font.pixelSize: 13
                        text: qsTr("EFFECTS")
                    }
                    Skin.Button {
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 64
                        backgroundColor: "#20242e"
                        font.pixelSize: 9
                        normalColor: "#ffffff"
                        text: qsTr("CLOSE")

                        onClicked: fxPopup.close()
                    }
                }
            }

            Skin.EffectRow {
                Layout.fillHeight: true
                Layout.fillWidth: true
            }
        }
    }

    // ================= SAMPLERS SHEET =================
    Popup {
        id: samplerPopup

        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        height: Math.min(root.height - 40, 250)
        modal: true
        padding: 0
        width: root.width
        x: 0
        y: root.height - height

        onClosed: root.showSamplers = false

        background: Rectangle {
            border.color: "#1c222d"
            border.width: 1
            color: "#0d1016"
            radius: 16
        }

        contentItem: ColumnLayout {
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                color: "#0a0c11"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        color: "#ffffff"
                        font.bold: true
                        font.pixelSize: 13
                        text: qsTr("SAMPLERS")
                    }
                    Skin.Button {
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 80
                        backgroundColor: "#20242e"
                        font.pixelSize: 9
                        normalColor: "#ffffff"
                        text: root.samplerPage === 0 ? qsTr("9 – 16") : qsTr("1 – 8")

                        onClicked: root.samplerPage = root.samplerPage === 0 ? 1 : 0
                    }
                    Skin.Button {
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 64
                        backgroundColor: "#20242e"
                        font.pixelSize: 9
                        normalColor: "#ffffff"
                        text: qsTr("CLOSE")

                        onClicked: samplerPopup.close()
                    }
                }
            }

            Flickable {
                Layout.fillHeight: true
                Layout.fillWidth: true
                clip: true
                contentHeight: samplerRow.height
                contentWidth: samplerRow.width

                Skin.SamplerRow {
                    id: samplerRow

                    height: 180
                    samplerOffset: root.samplerPage * 8
                    width: 8 * 230
                }
            }
        }
    }

    // The FX Station, created only while open, over the whole screen.
    Loader {
        id: fxStationLoader

        anchors.fill: parent
        active: false
        z: 92
        sourceComponent: Component {
            Skin.FxStation {
                anchors.fill: parent
                onCloseRequested: fxStationLoader.active = false
            }
        }
    }

    Skin.XYPad {
        id: xyPadOverlay

        anchors.centerIn: parent
        height: Math.min(380, parent.height - 50)
        visible: false
        width: Math.min(680, parent.width - 24)
        z: 90
        onCloseRequested: visible = false
    }

    Skin.StemsOverlay {
        id: stemsOverlay

        anchors.fill: parent
        z: 95
    }

    // ================= SETTINGS =================
    Skin.Settings {
        id: settingsPopup

        height: root.applicationWindow.isMobile ? parent.height : Math.min(840, parent.height)
        modal: true
        width: root.applicationWindow.isMobile ? parent.width : Math.min(1400, parent.width)
        x: root.applicationWindow.isMobile ? 0 : Math.round((parent.width - width) / 2)
        y: root.applicationWindow.isMobile ? 0 : Math.round((parent.height - height) / 2)

        Overlay.modal: Rectangle {
            id: overlayModal

            readonly property bool hasHardwareAcceleration: Mixxx.Config.useAcceleration
            property real radius: 12

            anchors.fill: parent
            color: Qt.alpha('#00000010', hasHardwareAcceleration ? 1.0 : 0.6)

            Repeater {
                model: hasHardwareAcceleration ? 1 : 0

                GaussianBlur {
                    anchors.fill: overlayModal
                    deviation: 4
                    radius: Math.max(0, overlayModal.radius)
                    samples: 16
                    source: content
                }
            }
        }
    }

    // ================= CONTROLLER ACCESS =================
    // [Skin] controls that controller mappings can use:
    // - mobile_library_toggle: opens the loader, or closes it if it is open
    // - mobile_loader_deck1/2: opens the loader for deck 1/2
    // - LoadSelectedTrack on a deck: opens the loader for that deck
    property bool mobileControlsCreated: false

    Mixxx.SkinControlCreator {
        group: "[Skin]"
        key: "mobile_library_toggle"

        Component.onCompleted: root.mobileControlsCreated = true
    }
    Mixxx.ControlProxy {
        group: "[Skin]"
        key: root.mobileControlsCreated ? "mobile_library_toggle" : ""
        onValueChanged: value => {
            if (value > 0) {
                root.toggleLibraryView();
            }
        }
    }

    property bool fxControlCreated: false

    Mixxx.SkinControlCreator {
        group: "[Skin]"
        key: "mobile_fx_toggle"

        Component.onCompleted: root.fxControlCreated = true
    }
    Mixxx.ControlProxy {
        group: "[Skin]"
        key: root.fxControlCreated ? "mobile_fx_toggle" : ""
        onValueChanged: value => {
            if (value > 0) {
                root.showEffects = !root.showEffects;
            }
        }
    }

    Repeater {
        model: 2

        Item {
            id: deckLoaderAccess

            required property int index
            readonly property string group: `[Channel${index + 1}]`
            property bool controlCreated: false

            Mixxx.SkinControlCreator {
                group: "[Skin]"
                key: `mobile_loader_deck${deckLoaderAccess.index + 1}`

                Component.onCompleted: deckLoaderAccess.controlCreated = true
            }

            Mixxx.ControlProxy {
                group: "[Skin]"
                key: deckLoaderAccess.controlCreated ? `mobile_loader_deck${deckLoaderAccess.index + 1}` : ""
                onValueChanged: value => {
                    if (value > 0) {
                        root.openQuickLoad(deckLoaderAccess.group);
                    }
                }
            }

            Mixxx.ControlProxy {
                group: deckLoaderAccess.group
                key: "LoadSelectedTrack"
                onValueChanged: value => {
                    if (value <= 0) {
                        return;
                    }
                    if (quickLoadDrawer.opened) {
                        // The library of the deck loader loads the track,
                        // close it afterwards
                        Qt.callLater(quickLoadDrawer.close);
                    } else {
                        // Deferred, so the library of the deck loader doesn't
                        // also handle this press and load a track right away
                        Qt.callLater(root.openQuickLoad, deckLoaderAccess.group);
                    }
                }
            }
        }
    }

    Skin.QuickLoadDrawer {
        id: quickLoadDrawer

        height: root.height
        width: root.width
        x: 0
        y: 0
    }
}
// [AI-generated text: end]
