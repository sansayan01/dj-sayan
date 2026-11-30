import "." as Skin
import Mixxx 1.0 as Mixxx
import Qt.labs.qmlmodels
import QtQml
import QtQuick
import QtQml.Models
import QtQuick.Layouts
import QtQuick.Controls 2.15
import QtQuick.Shapes 1.6
import "Theme"
import "Library" as LibraryComponent
import "Library/Streaming" as StreamingComponent

Item {
    id: root

    property var sidebar: librarySources.sidebar()
    property int librarySourceMode: 0 // 0: Local, 1: Streaming Hub (YouTube lives inside the hub)
    // A search typed just before switching to the hub applies on return
    onLibrarySourceModeChanged: {
        if (librarySourceMode === 0) {
            applySearch();
        }
    }
    // False while a popup covers this library; only the front library
    // follows the controller
    property bool acceptsController: true
    // Remembered across restarts, see Mixxx.MobileLibrary
    readonly property bool showSidebar: Mixxx.MobileLibrary.sidebarVisible

    function applySearch() {
        if (root.sidebar && root.sidebar.tracklist && root.librarySourceMode === 0) {
            // displayText: composing word from keyboard (Samsung, Gboard)
            root.sidebar.tracklist.search(searchField.displayText);
        }
    }
    function focusSearch() {
        if (root.librarySourceMode === 0) {
            root.applySearch();
            searchField.forceActiveFocus(Qt.ShortcutFocusReason);
            searchField.selectAll();
        }
    }

    LibraryComponent.SourceTree {
        id: librarySources
    }

    // The controller's browse knob moves through the sidebar or the tracks,
    // pressing it switches between them and opens playlists and folders
    LibraryComponent.Control {
        id: libraryControl

        // Only the library view that is on screen follows the controller;
        // while the streaming hub is shown, it gets the controller instead
        enabled: root.visible && root.acceptsController && root.librarySourceMode !== 1

        onFocusWidgetChanged: {
            if (!enabled) {
                return;
            }
            switch (focusWidget) {
            case Skin.FocusedWidgetControl.WidgetKind.LibraryView:
                trackList.focusList();
                break;
            case Skin.FocusedWidgetControl.WidgetKind.Sidebar:
                root.librarySourceMode = 0;
                Mixxx.MobileLibrary.sidebarVisible = true;
                if (browser.currentRow() < 0) {
                    browser.selectRow(0);
                }
                break;
            }
        }
        onActivateSidebarItem: {
            if (browser.activateCurrent()) {
                focusWidget = Skin.FocusedWidgetControl.WidgetKind.LibraryView;
            }
        }
        onCollapseSidebarItem: browser.collapseCurrent()
        onLoadSelectedTrack: (group, play) => {
            trackList.loadSelectedTrack(group, play);
        }
        onLoadSelectedTrackIntoNextAvailableDeck: play => {
            trackList.loadSelectedTrackIntoNextAvailableDeck(play);
        }
        onMoveSidebar: offset => {
            browser.moveSelection(offset);
        }
        onMoveVertical: offset => {
            trackList.moveSelectionVertical(offset);
        }
    }

    Connections {
        target: root.sidebar

        // Playlists, crates and folders bring their own track list
        function onTracklistChanged() {
            // Also when empty: a list may keep an older search
            root.applySearch();
        }
    }

    // ================= SOURCE SELECTOR TAB BAR =================
    Rectangle {
        id: sourceSelectorBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 48
        color: Theme.ink900
        border.color: Theme.hair
        border.width: Theme.hairline

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            spacing: 6

            Skin.Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 84
                armedFilled: true
                font.pixelSize: Theme.fontMicro
                highlight: root.librarySourceMode === 0
                text: qsTr("LOCAL")

                onClicked: root.librarySourceMode = 0
            }

            Skin.Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 108
                armedFilled: true
                font.pixelSize: Theme.fontMicro
                highlight: root.librarySourceMode === 1
                text: qsTr("STREAMING")

                onClicked: root.librarySourceMode = 1
            }

            Item { Layout.fillWidth: true }

            // Shows or hides the playlists, crates and folders, remembered
            // across restarts. One label, lit while the pane is open.
            Skin.Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 84
                armedFilled: true
                font.pixelSize: Theme.fontMicro
                highlight: root.showSidebar
                text: qsTr("BROWSE")
                visible: root.librarySourceMode === 0

                onClicked: Mixxx.MobileLibrary.sidebarVisible = !Mixxx.MobileLibrary.sidebarVisible
            }
        }
    }

    // ================= CONTENT CONTAINER =================
    Item {
        id: sourceContentContainer
        anchors.top: sourceSelectorBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        // 1. LOCAL LIBRARY
        Item {
            id: localLibraryArea
            anchors.fill: parent
            visible: root.librarySourceMode === 0

            TextField {
                id: searchField
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 8
                height: 44
                leftPadding: 38
                color: Theme.paper
                font.family: Theme.fontFamily
                font.pixelSize: 14
                placeholderText: qsTr("Search songs, artists, albums")
                placeholderTextColor: Theme.muted2
                selectByMouse: true
                verticalAlignment: TextInput.AlignVCenter
                inputMethodHints: Qt.ImhNoPredictiveText
                background: Rectangle {
                    color: Theme.ink800
                    radius: Theme.radiusPanel
                    border.color: searchField.activeFocus ? Theme.amber : Theme.hair
                    border.width: searchField.activeFocus ? 2 : Theme.hairline

                    // Magnifier, drawn: no icon font needed
                    Item {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16

                        Rectangle {
                            width: 11
                            height: 11
                            radius: width / 2
                            color: "transparent"
                            border.width: 2
                            border.color: searchField.activeFocus ? Theme.amber : Theme.muted2
                        }
                        Rectangle {
                            x: 9
                            y: 11
                            width: 7
                            height: 2
                            radius: 1
                            rotation: 45
                            antialiasing: true
                            color: searchField.activeFocus ? Theme.amber : Theme.muted2
                        }
                    }
                }
                // One search once typing pauses, not one per letter
                onDisplayTextChanged: searchDebounce.restart()
                onAccepted: {
                    searchDebounce.stop();
                    root.applySearch();
                }
            }

            // Beside the field, not inside it: inside, a tap on the X reached
            // the field (cursor, keyboard) and not the X
            Skin.SearchClearButton {
                field: searchField
                padField: true
                anchors.right: searchField.right
                anchors.verticalCenter: searchField.verticalCenter
            }

            Timer {
                id: searchDebounce
                interval: Math.max(150, Mixxx.Config.librarySearchDebouncingTimeout)
                onTriggered: root.applySearch()
            }

            SplitView {
                id: librarySplitView
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: searchField.bottom
                anchors.topMargin: 6
                orientation: Qt.Horizontal

                handle: Rectangle {
                    id: handleDelegate
                    property color handleColor: SplitHandle.pressed || SplitHandle.hovered ? Theme.panelSplitterHandleActive : Theme.panelSplitterHandle
                    property int handleSize: SplitHandle.pressed || SplitHandle.hovered ? 6 : 5
                    clip: true
                    color: Theme.panelSplitterBackground
                    implicitHeight: 8
                    implicitWidth: 8

                    containmentMask: Item {
                        height: librarySplitView.height
                        width: 8
                        x: (handleDelegate.width - width) / 2
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        Repeater {
                            model: 3
                            Rectangle {
                                color: handleColor
                                height: handleSize
                                radius: handleSize
                                width: handleSize
                            }
                        }
                    }
                }

                SplitView {
                    id: sideBarSplitView
                    visible: root.showSidebar
                    SplitView.maximumWidth: 400
                    SplitView.minimumWidth: root.showSidebar ? 120 : 0
                    SplitView.preferredWidth: root.showSidebar ? Math.min(176, root.width * 0.42) : 0
                    orientation: Qt.Vertical

                    handle: Rectangle {
                        id: handleDelegateVertical
                        property color handleColor: SplitHandle.pressed || SplitHandle.hovered ? Theme.panelSplitterHandleActive : Theme.panelSplitterHandle
                        property int handleSize: SplitHandle.pressed || SplitHandle.hovered ? 6 : 5
                        clip: true
                        color: Theme.panelSplitterBackground
                        implicitHeight: 8
                        implicitWidth: 8

                        containmentMask: Item {
                            height: 8
                            width: sideBarSplitView.width
                            x: (handleDelegateVertical.width - width) / 2
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            Repeater {
                                model: 3
                                Rectangle {
                                    color: handleColor
                                    height: handleSize
                                    radius: handleSize
                                    width: handleSize
                                }
                            }
                        }
                    }

                    LibraryComponent.Browser {
                        id: browser

                        onStorageAccessNeeded: forFolders => {
                            storageAccessPopup.forFolders = forFolders;
                            storageAccessPopup.open();
                        }

                        highlighted: libraryControl.sidebarFocused
                        SplitView.fillHeight: true
                        SplitView.minimumHeight: 100
                        SplitView.preferredHeight: 500
                        model: root.sidebar
                    }
                }

                LibraryComponent.TrackList {
                    id: trackList

                    highlighted: libraryControl.sidebarFocused === false && root.showSidebar
                    SplitView.fillHeight: true
                    clip: true
                    model: root.sidebar ? root.sidebar.tracklist : null
                    sourceName: browser.activeLabel
                    sortNewestFirst: browser.activeIsDrive
                }
            }
        }

        // 2. MULTI-SERVICE STREAMING HUB (TIDAL, SOUNDCLOUD, BEATPORT, NAVIDROME, AUDIUS, URL)
        StreamingComponent.StreamingHub {
            id: streamingHubArea
            anchors.fill: parent
            visible: root.librarySourceMode === 1
            acceptsController: root.visible && root.acceptsController
        }
    }

    Popup {
        id: storageAccessPopup

        property bool forFolders: false

        anchors.centerIn: parent
        width: Math.min(460, root.width - 20)
        modal: true
        padding: 16

        background: Rectangle {
            color: Theme.darkGray2
            border.color: Theme.darkGray3
            radius: 8
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                Layout.fillWidth: true
                color: Theme.white
                font.bold: true
                font.pixelSize: 15
                text: storageAccessPopup.forFolders ? qsTr("Permission to read folders") : qsTr("Permission to read USB")
            }
            Text {
                Layout.fillWidth: true
                color: Theme.textColor
                font.pixelSize: 13
                text: storageAccessPopup.forFolders
                    ? qsTr("To browse folders on SD cards and USB drives, Android has to grant Mixxx access to all files. Enable it on the screen that opens, then tap the section again.")
                    : qsTr("To read Rekordbox and Engine DJ playlists from a USB drive, Android has to grant Mixxx access to all files. Enable it on the screen that opens, then tap the section again.")
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 8

                Skin.Button {
                    Layout.preferredHeight: 44
                    Layout.preferredWidth: 110
                    text: qsTr("NOT NOW")
                    onClicked: storageAccessPopup.close()
                }
                Skin.Button {
                    Layout.preferredHeight: 44
                    Layout.preferredWidth: 150
                    activeColor: Theme.accentColor
                    backgroundColor: Theme.libraryConfirmBackground
                    normalColor: Theme.libraryActionText
                    font.bold: true
                    text: qsTr("GRANT PERMISSION")
                    onClicked: {
                        storageAccessPopup.close();
                        Mixxx.MobileLibrary.requestFullStorageAccess();
                    }
                }
            }
        }
    }
}
