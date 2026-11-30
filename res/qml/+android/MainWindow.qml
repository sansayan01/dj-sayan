import "." as Skin
import "Deck" as DeckComponent
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Shapes
import Qt5Compat.GraphicalEffects
import "Theme"

Item {
    id: root

    required property ApplicationWindow applicationWindow
    property alias menuBar: nativeApplicationMenuLoader.item

    property alias editDeck: editDeckButton.checked
    property var focusedDeck: null
    property int viewMode: 1
    // Items of the top bar hidden in Settings → Interface
    readonly property var hiddenTopBarItems: Mixxx.MobileApp.hiddenTopBarItems
    function topBarItemShown(name) {
        return root.hiddenTopBarItems.indexOf(name) < 0;
    }
    // The views of the top bar, by view mode
    readonly property var topBarViews: [{mode: 1, name: "dj"}, {mode: 3, name: "wave"}, {mode: 2, name: "lib"}, {mode: 0, name: "ctl"}]
    readonly property int shownTopBarViews: root.topBarViews.filter(view => root.topBarItemShown(view.name)).length
    // A hidden view is left for the first view still shown
    function leaveHiddenView() {
        const current = root.topBarViews.find(view => view.mode === root.viewMode);
        if (!current || root.topBarItemShown(current.name)) {
            return;
        }
        const first = root.topBarViews.find(view => root.topBarItemShown(view.name));
        if (first) {
            root.viewMode = first.mode;
        }
    }
    onHiddenTopBarItemsChanged: root.leaveHiddenView()
    Component.onCompleted: root.leaveHiddenView()
    // Library browsing is exclusively handled by the modal track drawer.
    readonly property bool maximizeLibrary: false
    readonly property int numDecks: 4
    readonly property int numPreviewDecks: 1
    readonly property int numSamplers: 16
    readonly property int waveformOverviewTypeRgb: 2
    readonly property bool show4decks: show4DecksButton.checked && show4DecksButton.visible
    property bool showEffects: false
    property bool showSamplers: false
    // Landscape (phone held sideways) gets a three column layout:
    // deck 1 | mixer | deck 2 side by side.
    readonly property bool isLandscape: width > height

    function openQuickLoad(group) {
        quickLoadDrawer.targetDeck = (group && group.length > 0) ? group : "[Channel1]";
        quickLoadDrawer.open();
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

        onFocusLibrarySearchRequested: root.openQuickLoad("[Channel1]")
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
        enabled: !quickLoadDrawer.opened && !settingsPopup.opened

        move: Transition {
            NumberAnimation {
                duration: 150
                properties: "x,y"
            }
        }

        Rectangle {
            id: toolbar

            color: Theme.toolbarBackgroundColor
            height: 48
            radius: 1
            width: parent.width
            z: 20

            // Keeps the controls clear of a camera cutout in the toolbar's rows
            Skin.CutoutInsets {
                id: toolbarInset

                target: toolbar
            }

            Skin.SayanLogo {
                id: logoText

                anchors.left: parent.left
                anchors.leftMargin: toolbarInset.left + 10
                anchors.verticalCenter: parent.verticalCenter
                size: 26
            }

            Skin.Button {
                id: stemsIndicator

                readonly property bool active: Mixxx.Stems.pendingCount > 0

                anchors.right: showPreferencesButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                visible: active
                height: 40
                width: active ? stemsIndicatorMetrics.width + 20 : 0
                activeColor: Theme.accentColor
                backgroundColor: Mixxx.Stems.hold !== "" ? Theme.ink700 : Theme.ink800
                font.bold: true
                font.pixelSize: 11
                text: Mixxx.Stems.hold !== ""
                        ? `🎚 ⏸ ${Mixxx.Stems.pendingCount}`
                        : `🎚 ${Math.round(Mixxx.Stems.progress * 100)}% · ${Mixxx.Stems.pendingCount}`

                onClicked: stemsOverlay.openQueue()

                TextMetrics {
                    id: stemsIndicatorMetrics

                    font.bold: true
                    font.pixelSize: 11
                    text: stemsIndicator.text
                }
            }

            Skin.Button {
                id: showPreferencesButton
                anchors.right: parent.right
                anchors.rightMargin: toolbarInset.right + 6
                anchors.verticalCenter: parent.verticalCenter
                height: 40
                width: 54
                activeColor: Theme.accentColor
                checked: settingsPopup.opened
                icon.height: 24
                icon.source: "images/gear.svg"
                icon.width: 24

                onClicked: {
                    if (!settingsPopup.opened) {
                        settingsPopup.open();
                    }
                }
                onPressAndHold: {
                    Mixxx.PreferencesDialog.show();
                }
            }

            Flickable {
                id: toolbarFlickable
                anchors.left: logoText.right
                anchors.leftMargin: 8
                anchors.right: stemsIndicator.active ? stemsIndicator.left : showPreferencesButton.left
                anchors.rightMargin: 8
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                contentWidth: toolbarRow.implicitWidth
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                RowLayout {
                    id: toolbarRow
                    anchors.verticalCenter: parent.verticalCenter
                    height: parent.height
                    spacing: 4

                    Rectangle {
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 300 * root.shownTopBarViews / 4
                        visible: root.shownTopBarViews > 0
                        color: Theme.ink800
                        radius: Theme.radiusControl
                        border.color: Theme.hair
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 2
                            spacing: 2

                            Skin.Button {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                highlight: root.viewMode === 1
                                armedFilled: true
                                text: "DJ"
                                font.bold: true
                                font.pixelSize: 12
                                onClicked: root.viewMode = 1
                                visible: root.topBarItemShown("dj")
                            }

                            Skin.Button {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                highlight: root.viewMode === 3
                                armedFilled: true
                                text: qsTr("WAVE")
                                font.bold: true
                                font.pixelSize: 12
                                onClicked: root.viewMode = 3
                                visible: root.topBarItemShown("wave")
                            }

                            Skin.Button {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                highlight: quickLoadDrawer.opened
                                armedFilled: true
                                text: qsTr("MUSIC")
                                font.bold: true
                                font.pixelSize: 12
                                onClicked: root.openQuickLoad("[Channel1]")
                                visible: root.topBarItemShown("lib")
                            }

                            Skin.Button {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                highlight: root.viewMode === 0
                                armedFilled: true
                                text: qsTr("CTL")
                                font.bold: true
                                font.pixelSize: 12
                                onClicked: root.viewMode = 0
                                visible: root.topBarItemShown("ctl")
                            }
                        }
                    }

                    Skin.Button {
                        id: quickLoadD1Button
                        visible: root.topBarItemShown("load1")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 62
                        font.bold: true
                        font.pixelSize: 12
                        text: qsTr("LOAD %1").arg(1)
                        onClicked: root.openQuickLoad("[Channel1]")
                    }

                    Skin.Button {
                        id: quickLoadD2Button
                        visible: root.topBarItemShown("load2")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 62
                        font.bold: true
                        font.pixelSize: 12
                        text: qsTr("LOAD %1").arg(2)
                        onClicked: root.openQuickLoad("[Channel2]")
                    }

                    Skin.Button {
                        id: showEffectsButton
                        visible: root.topBarItemShown("fx")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 42

                        checkable: true
                        checked: root.showEffects
                        armedFilled: true
                        text: "FX"
                        font.bold: true
                        font.pixelSize: 12
                        onClicked: root.showEffects = !root.showEffects
                    }

                    Skin.Button {
                        id: showSamplersButton
                        visible: root.topBarItemShown("smpl")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 54

                        checkable: true
                        checked: root.showSamplers
                        armedFilled: true
                        text: "SMPL"
                        font.bold: true
                        font.pixelSize: 12
                        onClicked: root.showSamplers = !root.showSamplers
                    }

                    Skin.Button {
                        id: xyPadButton
                        visible: root.topBarItemShown("xy")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 54

                        checkable: true
                        checked: xyPadOverlay.visible
                        armedFilled: true
                        text: "XY"
                        font.bold: true
                        font.pixelSize: 12
                        onClicked: xyPadOverlay.visible = !xyPadOverlay.visible
                    }

                    // The FX Station panel
                    Skin.Button {
                        Layout.preferredHeight: 36
                        Layout.preferredWidth: 68

                        checkable: true
                        checked: fxStationLoader.active
                        armedFilled: true
                        text: "FX ST"
                        font.bold: true
                        font.pixelSize: Theme.fontMicro
                        onClicked: fxStationLoader.active = !fxStationLoader.active
                    }

                    Skin.Button {
                        id: splitCueButton
                        visible: root.topBarItemShown("split")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 52

                        checkable: true
                        checked: headSplitControl.value > 0
                        armedFilled: true
                        text: "SPLIT"
                        font.bold: true
                        font.pixelSize: 12
                        onClicked: {
                            headSplitControl.value = (headSplitControl.value > 0) ? 0 : 1;
                        }
                    }

                    // Asks before stopping, keeps its time across skin switches
                    Skin.MobileRecordButton {
                        id: recButton
                        visible: root.topBarItemShown("rec")
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: implicitWidth
                    }

                    Skin.Button {
                        id: editDeckButton
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 42
                        activeColor: Theme.white
                        checkable: true
                        text: qsTr("Edit")
                        visible: !root.applicationWindow.isMobile
                    }

                    Skin.Button {
                        id: show4DecksButton
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: 42
                        activeColor: Theme.white
                        checkable: true
                        text: "4D"
                        visible: !root.applicationWindow.isMobile && root.height > 515 && root.topBarItemShown("4d")
                    }
                }
            }
        }

        Skin.EffectRow {
            id: effects
            visible: root.showEffects && !fxStationLoader.covering
            width: parent.width
        }

        Skin.SamplerRow {
            id: samplers
            visible: root.showSamplers
            width: parent.width
            samplerOffset: 0
        }

        Item {
            id: splitView

            // Not drawn under the FX Station when it covers it
            visible: !fxStationLoader.covering
            height: parent.height - y
            width: parent.width

            Item {
                id: waveforms

                readonly property real waveDeckBarHeight: root.viewMode === 3 ? Math.min(100, Math.max(72, Math.round(parent.height * 0.2))) : 0
                readonly property real scrollingHeight: Math.max(0, height - waveDeckBarHeight)

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: root.viewMode === 3
                    ? Math.round(splitView.height * 0.7)
                    : Math.min(root.isLandscape ? 78 : 88, Math.max(56, Math.round(splitView.height * 0.12)))
                visible: root.viewMode === 3

                FadeBehavior on visible {
                    fadeTarget: waveforms
                }

                Loader {
                    id: deck3waveform

                    readonly property string group: "[Channel3]"

                    active: root.show4decks
                    anchors.top: parent.top
                    height: waveforms.scrollingHeight / 4
                    width: waveforms.width

                    sourceComponent: Component {
                        Skin.WaveformDisplay {
                            group: deck3waveform.group
                            isTouchMode: root.viewMode === 1

                            FadeBehavior on visible {
                                fadeTarget: deck3waveform
                            }
                        }
                    }
                }
                Skin.WaveformDisplay {
                    id: deck1waveform

                    anchors.top: root.show4decks ? deck3waveform.bottom : parent.top
                    group: "[Channel1]"
                    height: waveforms.scrollingHeight / (root.show4decks ? 4 : 2)
                    isTouchMode: root.viewMode === 1
                    width: waveforms.width
                }
                Skin.WaveformDisplay {
                    id: deck2waveform

                    anchors.top: deck1waveform.bottom
                    group: "[Channel2]"
                    height: waveforms.scrollingHeight / (root.show4decks ? 4 : 2)
                    isTouchMode: root.viewMode === 1
                    width: waveforms.width
                }
                Loader {
                    id: deck4waveform

                    readonly property string group: "[Channel4]"

                    active: root.show4decks
                    anchors.top: deck2waveform.bottom
                    height: waveforms.scrollingHeight / 4
                    width: waveforms.width

                    sourceComponent: Component {
                        Skin.WaveformDisplay {
                            group: deck4waveform.group
                            isTouchMode: root.viewMode === 1

                            FadeBehavior on visible {
                                fadeTarget: deck4waveform
                            }
                        }
                    }
                }

                WaveDeckBar {
                    id: waveDeckBar
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: waveforms.waveDeckBarHeight
                    visible: root.viewMode === 3
                    z: 10
                }
            }
            Item {
                id: lowerSection

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: waveforms.visible ? waveforms.bottom : splitView.top
                anchors.bottom: splitView.bottom
                visible: root.viewMode !== 3

                // Landscape: waveform band on top, deck 1 | mixer | deck 2 in
                // the middle and one transport bar under them. Portrait: deck
                // 1, the mixer, deck 2, one under the other.
                readonly property bool landscape: root.isLandscape
                readonly property real mixerWidth: 121
                readonly property real mixerHeight: mixer.implicitHeight
                readonly property real waveBandHeight: landscape ? 40 : 0
                readonly property real transportHeight: landscape ? 96 : 0
                readonly property real stageTop: waveBandHeight
                readonly property real stageHeight: Math.max(150, height - waveBandHeight - transportHeight)
                readonly property real deckWidth: landscape
                    ? (width - mixerWidth) / 2
                    : width
                readonly property real deckHeight: landscape
                    ? stageHeight
                    : Math.max(96, (stageHeight - mixerHeight) / 2)

                // Waveform band: one scrolling waveform per deck, the tempo of
                // the channel in the middle.
                Item {
                    id: waveBand

                    height: lowerSection.waveBandHeight
                    visible: lowerSection.landscape
                    width: parent.width

                    Rectangle {
                        anchors.fill: parent
                        color: "#0d0c0b"
                    }

                    Skin.WaveformDisplay {
                        height: parent.height - 1
                        group: "[Channel1]"
                        isTouchMode: true
                        showHud: false
                        width: (parent.width - 58) / 2
                    }

                    Skin.WaveformDisplay {
                        group: "[Channel2]"
                        height: parent.height - 1
                        isTouchMode: true
                        showHud: false
                        width: (parent.width - 58) / 2
                        x: (parent.width + 58) / 2
                    }

                    Mixxx.ControlProxy {
                        id: bandBpm

                        group: "[Channel1]"
                        key: "bpm"
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 1
                        width: 58

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: Theme.paper
                            font.bold: true
                            font.family: "monospace"
                            font.pixelSize: 15
                            text: bandBpm.parameter > 0 ? bandBpm.parameter.toFixed(1) : "--.-"
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: Theme.muted2
                            font.letterSpacing: 1
                            font.pixelSize: 8
                            text: "BPM"
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        color: Theme.hair
                        height: 1
                        width: parent.width
                    }
                }

                // Transport: the two decks' play controls around the crossfader.
                Item {
                    id: transportBar

                    anchors.bottom: parent.bottom
                    height: lowerSection.transportHeight
                    visible: lowerSection.landscape
                    width: parent.width

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.ink800

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            color: Theme.hair
                            height: 1
                        }
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        DeckComponent.PlayButton {
                            group: "[Channel1]"
                            height: 72
                            width: 78
                        }

                        DeckComponent.CueButton {
                            group: "[Channel1]"
                            height: 72
                            width: 56
                        }

                        Skin.Button {
                            id: sync1

                            height: 72
                            text: qsTr("SYNC")
                            width: 48

                            Mixxx.ControlProxy {
                                id: sync1Control

                                group: "[Channel1]"
                                key: "sync_enabled"
                            }

                            onClicked: sync1Control.parameter = sync1Control.parameter > 0 ? 0 : 1
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Skin.Button {
                            id: sync2

                            height: 72
                            text: qsTr("SYNC")
                            width: 48

                            Mixxx.ControlProxy {
                                id: sync2Control

                                group: "[Channel2]"
                                key: "sync_enabled"
                            }

                            onClicked: sync2Control.parameter = sync2Control.parameter > 0 ? 0 : 1
                        }

                        DeckComponent.CueButton {
                            group: "[Channel2]"
                            height: 72
                            width: 56
                        }

                        DeckComponent.PlayButton {
                            group: "[Channel2]"
                            height: 72
                            width: 78
                        }
                    }

                    Item {
                        anchors.centerIn: parent
                        height: parent.height - 16
                        width: Math.min(262, lowerSection.width * 0.32)

                        Skin.ControlFader {
                            anchors.fill: parent
                            group: "[Master]"
                            key: "crossfader"
                            orientation: Qt.Horizontal
                        }
                    }
                }

                Deck {
                    id: deck1

                    applicationWindow: root.applicationWindow
                    editMode: root.editDeck
                    group: "[Channel1]"
                    x: 0
                    y: lowerSection.stageTop
                    width: lowerSection.deckWidth
                    height: lowerSection.deckHeight
                    minimized: false
                    visible: true

                    onToggleFocus: {
                        root.focusedDeck = (root.focusedDeck === deck1) ? null : deck1;
                    }
                }
                Mixer {
                    id: mixer

                    columnLayout: lowerSection.landscape
                    groups: [deck1.group, deck2.group, deck3.group, deck4.group]
                    show4decks: root.show4decks
                    visible: true
                    x: lowerSection.landscape ? lowerSection.deckWidth : 0
                    y: lowerSection.landscape ? lowerSection.stageTop : lowerSection.stageTop + lowerSection.deckHeight
                    width: lowerSection.landscape ? lowerSection.mixerWidth : lowerSection.width
                    height: lowerSection.landscape ? lowerSection.stageHeight : mixer.implicitHeight

                    Behavior on height {
                        SpringAnimation {
                            id: mixerHeightAnimation

                            damping: 0.2
                            duration: 500
                            spring: 2
                        }
                    }
                    FadeBehavior on visible {
                        fadeTarget: mixer
                    }
                }
                Deck {
                    id: deck2

                    editMode: root.editDeck
                    group: "[Channel2]"
                    applicationWindow: root.applicationWindow
                    mirror: true
                    x: lowerSection.landscape
                        ? lowerSection.deckWidth + lowerSection.mixerWidth
                        : 0
                    y: lowerSection.landscape
                        ? lowerSection.stageTop
                        : lowerSection.stageTop + lowerSection.deckHeight + lowerSection.mixerHeight
                    width: lowerSection.deckWidth
                    height: lowerSection.deckHeight
                    minimized: false
                    visible: true

                    onToggleFocus: {
                        root.focusedDeck = (root.focusedDeck === deck2) ? null : deck2;
                    }
                }
                Loader {
                    id: deck3

                    readonly property string group: "[Channel3]"

                    active: root.show4decks
                    height: active ? (root.maximizeLibrary ? 80 : mixer.height / 2) : 0

                    Behavior on height {
                        SpringAnimation {
                            id: deck3HeightAnimation

                            damping: 0.2
                            duration: 500
                            spring: 2
                        }
                    }
                    sourceComponent: Component {
                        Deck {
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            editMode: root.editDeck
                            group: deck3.group
                            minimized: root.maximizeLibrary
                        }
                    }
                    states: [
                        State {
                            when: root.maximizeLibrary

                            AnchorChanges {
                                anchors.right: parent.horizontalCenter
                                target: deck3
                            }
                        }
                    ]

                    x: 0
                    y: lowerSection.landscape
                        ? lowerSection.height
                        : lowerSection.deckHeight * 2 + lowerSection.mixerHeight
                    width: lowerSection.deckWidth / 2
                }
                Loader {
                    id: deck4

                    readonly property string group: "[Channel4]"

                    active: root.show4decks
                    height: active ? (root.maximizeLibrary ? 80 : mixer.height / 2) : 0

                    Behavior on height {
                        SpringAnimation {
                            id: deck4HeightAnimation

                            damping: 0.2
                            duration: 500
                            spring: 2
                        }
                    }
                    sourceComponent: Component {
                        Deck {
                            anchors.bottom: parent.bottom
                            anchors.right: parent.right
                            editMode: root.editDeck
                            group: deck4.group
                            minimized: root.maximizeLibrary
                        }
                    }
                    states: [
                        State {
                            when: root.maximizeLibrary

                            AnchorChanges {
                                anchors.left: parent.horizontalCenter
                                target: deck4
                            }
                        }
                    ]

                    x: lowerSection.deckWidth / 2
                    y: lowerSection.landscape
                        ? lowerSection.height
                        : lowerSection.deckHeight * 2 + lowerSection.mixerHeight
                    width: lowerSection.deckWidth / 2
                }

                // Library browsing lives in quickLoadDrawer; this placeholder
                // keeps the controller-access references below valid.
                Item {
                    id: library
                    visible: false
                }
            }
        }
    }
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
            color: Qt.alpha(Theme.ink900, hasHardwareAcceleration ? 1.0 : 0.6)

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

    // ================= CONTROLLER ACCESS TO THE SCREENS =================
    // [Skin] controls that controller mappings can use:
    // - mobile_library_toggle: shows the LIB view, or returns to the previous
    //   view if it is shown (SHIFT+LOAD on the DDJ-400 and DDJ-FLX4)
    // - mobile_loader_deck1/2: opens the deck loader of deck 1/2
    // Besides, LOAD 1/2 open the deck loader when no library is on screen,
    // instead of loading the track selected in a library that can't be seen.
    property int viewModeBeforeLibrary: 1
    // A ControlProxy only connects to its control if it exists when the
    // proxy is created, so the proxies of these [Skin] controls only get
    // their key once their SkinControlCreator has created them.
    property bool mobileControlsCreated: false

    function toggleLibraryView() {
        if (quickLoadDrawer.opened) {
            quickLoadDrawer.close();
        } else {
            root.openQuickLoad("[Channel1]");
        }
    }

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

    // Shows or hides the effects (FX), e.g. SHIFT + BEAT ▶ of the DDJ-FLX4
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
                    } else if (!library.visible) {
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

        height: root.applicationWindow.isMobile ? parent.height : Math.min(840, parent.height)
        width: root.applicationWindow.isMobile ? parent.width : Math.min(1400, parent.width)
        x: root.applicationWindow.isMobile ? 0 : Math.round((parent.width - width) / 2)
        y: root.applicationWindow.isMobile ? 0 : Math.round((parent.height - height) / 2)
    }

    // The FX Station, created only while open. In place of the library when
    // the library is shown, so the decks, the mixer and the waveforms stay
    // in view; otherwise over everything under the top bar.
    Loader {
        id: fxStationLoader

        // The same condition as the visibility of the library
        readonly property bool docked: false
        readonly property bool covering: active

        active: false
        height: parent.height - 48
        width: parent.width
        x: 0
        // The position of the library in the window, also after the split
        // handle or the effects row moved it
        y: 48
        z: 92
        sourceComponent: Skin.FxStation {
            onCloseRequested: fxStationLoader.active = false
        }
    }

    Skin.XYPad {
        id: xyPadOverlay
        visible: false
        z: 90
        anchors.centerIn: parent
        width: Math.min(680, parent.width - 24)
        height: Math.min(380, parent.height - 50)
        onCloseRequested: visible = false
    }

    Skin.StemsOverlay {
        id: stemsOverlay

        anchors.fill: parent
        z: 95
    }
}
