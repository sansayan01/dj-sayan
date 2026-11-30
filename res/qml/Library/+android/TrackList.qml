import ".." as Skin
import "." as LibraryComponent
import Mixxx 1.0 as Mixxx
import Qt.labs.qmlmodels
import QtQml
import QtQuick
import QtQml.Models
import QtQuick.Layouts
import QtQuick.Controls 2.15
import "../Theme"

Rectangle {
    id: root

    required property var model

    color: Theme.darkGray

    // Shows that the controller's browse knob moves through this list
    property bool highlighted: false
    // The name of the playlist, crate or folder shown, if known
    property string sourceName: ""
    // Sort a list without a playlist position by "date added", newest first,
    // e.g. a whole USB drive
    property bool sortNewestFirst: false

    // A new list starts in playlist order if it has a position column,
    // otherwise newest first if requested, otherwise in its own order
    function applyDefaultSort() {
        horizontalHeader.sortingColumn = -1;
        if (!root.model || !root.model.columns) {
            return;
        }
        const columns = root.model.columns;
        let positionIndex = -1;
        let dateAddedIndex = -1;
        for (let i = 0; i < columns.length; ++i) {
            if (columns[i].columnIdx === Mixxx.TrackListColumn.SQLColumns.Position) {
                positionIndex = i;
            } else if (columns[i].columnIdx === Mixxx.TrackListColumn.SQLColumns.DateAdded) {
                dateAddedIndex = i;
            }
        }
        let index = -1;
        let order = Qt.AscendingOrder;
        if (positionIndex >= 0 && !root.sortNewestFirst) {
            index = positionIndex;
        } else if (dateAddedIndex >= 0 && root.sortNewestFirst) {
            index = dateAddedIndex;
            order = Qt.DescendingOrder;
        }
        if (index < 0) {
            return;
        }
        horizontalHeader.sortingColumn = index;
        horizontalHeader.sortingOrder = order;
        root.model.sort(index, order);
    }
    onModelChanged: Qt.callLater(root.applyDefaultSort)
    readonly property bool isRekordboxPlaylist: Mixxx.MobileLibrary.isRekordboxPlaylist(root.model)

    function focusList() {
        view.forceActiveFocus();
    }
    function loadSelectedTrack(group, play) {
        view.loadSelectedTrack(group, play);
    }
    function loadSelectedTrackIntoNextAvailableDeck(play) {
        view.loadSelectedTrackIntoNextAvailableDeck(play);
    }
    // Knob turns that arrive together are applied at once, so fast turns
    // don't queue up a relayout per step
    property int pendingMove: 0

    function applyPendingMove() {
        const offset = root.pendingMove;
        root.pendingMove = 0;
        view.selectionModel.moveSelectionVertical(offset);
    }
    function moveSelectionVertical(offset) {
        root.pendingMove += offset;
        Qt.callLater(root.applyPendingMove);
    }

    border.color: Theme.accentColor
    border.width: highlighted ? 2 : 0
    HorizontalHeaderView {
        id: horizontalHeader

        property int sortingColumn: -1
        property var sortingOrder: Qt.Descending

        anchors.left: parent.left
        anchors.margins: 5
        anchors.right: parent.right
        anchors.top: parent.top
        height: 0
        syncView: view
        visible: false

        delegate: Item {
            id: column

            required property string display
            required property int index

            implicitHeight: columnName.contentHeight + 5
            implicitWidth: columnName.contentWidth + 5

            MouseArea {
                id: columnMouseHandler

                acceptedButtons: Qt.LeftButton
                anchors.fill: parent

                onClicked: {
                    if (horizontalHeader.sortingColumn == index) {
                        horizontalHeader.sortingOrder = horizontalHeader.sortingOrder == Qt.DescendingOrder ? Qt.AscendingOrder : Qt.DescendingOrder;
                    } else {
                        horizontalHeader.sortingColumn = index;
                        horizontalHeader.sortingOrder = Qt.AscendingOrder;
                    }
                    view.model.sort(horizontalHeader.sortingColumn, horizontalHeader.sortingOrder);
                }
            }
            Text {
                id: columnName

                anchors.fill: parent
                anchors.leftMargin: 15
                color: Theme.textColor
                elide: Text.ElideRight
                font.capitalization: Font.Capitalize
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                horizontalAlignment: Text.AlignLeft
                text: display
                verticalAlignment: Text.AlignVCenter
            }
            Item {
                anchors {
                    bottom: parent.bottom
                    left: parent.left
                    leftMargin: 5
                    top: parent.top
                }
                // ▲ or ▼, drawn as Android draws ▶ as an emoji
                Skin.Triangle {
                    id: sortIndicator

                    anchors.centerIn: parent
                    color: Theme.clip
                    height: Math.round(Theme.buttonFontPixelSize * 0.7)
                    rotation: horizontalHeader.sortingOrder == Qt.AscendingOrder ? 90 : -90
                    visible: horizontalHeader.sortingColumn == index
                    width: Math.round(height * 0.85)
                }
            }
            Rectangle {
                id: columnResizer

                color: Theme.darkGray2
                width: 1

                anchors {
                    bottom: parent.bottom
                    right: parent.right
                    top: parent.top
                }
                MouseArea {
                    id: columnResizeHandler

                    property int sizeOffset: 0

                    anchors.fill: parent
                    cursorShape: Qt.SizeHorCursor
                    preventStealing: true

                    onMouseXChanged: {
                        if (drag.active) {
                            column.width += mouseX;
                            sizeOffset += mouseX;
                        }
                    }

                    drag {
                        axis: Drag.XAxis
                        target: parent
                        threshold: 2

                        onActiveChanged: {
                            if (!drag.active && columnResizeHandler.sizeOffset !== 0) {
                                view.model.columns[index].preferredWidth = column.width;
                                columnResizeHandler.sizeOffset = 0;
                                view.updateColumnSize();
                                view.forceLayout();
                            }
                        }
                    }
                }
            }
        }
    }
    TableView {
        id: view

        property int dynamicColumnCount: 0
        property int usedWidth: 0

        // Keyboard navigation lives here (not on the QtObject control,
        // which cannot carry Keys): view holds focus.
        Keys.onDownPressed: root.moveSelectionVertical(1)
        Keys.onEnterPressed: this.loadSelectedTrackIntoNextAvailableDeck(false)
        Keys.onReturnPressed: this.loadSelectedTrackIntoNextAvailableDeck(false)
        Keys.onUpPressed: root.moveSelectionVertical(-1)

        function loadSelectedTrack(group, play) {
            if (!this.selectionModel) {
                return;
            }
            const urls = this.selectionModel.selectedTrackUrls();
            if (urls.length == 0)
                return;

            Mixxx.PlayerManager.getPlayer(group).loadTrackFromLocationUrl(urls[0], play);
        }
        function loadSelectedTrackIntoNextAvailableDeck(play) {
            if (!this.selectionModel) {
                return;
            }
            const urls = this.selectionModel.selectedTrackUrls();
            if (urls.length == 0)
                return;

            Mixxx.PlayerManager.loadLocationUrlIntoNextAvailableDeck(urls[0], play);
        }
        function updateColumnSize() {
            const oldUsedWidth = usedWidth;
            const oldDynamicColumnCount = dynamicColumnCount;
            usedWidth = 0;
            dynamicColumnCount = 0;
            if (model == null) {
                return;
            }
            for (let c = 0; c < model.columns.length; c++) {
                if (model.columns[c].hidden || model.columns[c].autoHideWidth > view.width) {
                    continue;
                } else if (model.columns[c].preferredWidth > 0) {
                    usedWidth += model.columns[c].preferredWidth;
                } else {
                    dynamicColumnCount += model.columns[c].fillSpan || 1;
                }
            }
            return oldDynamicColumnCount != dynamicColumnCount || oldUsedWidth != usedWidth;
        }

        anchors.bottom: quickLoadBar.top
        anchors.left: parent.left
        anchors.margins: 5
        anchors.right: parent.right
        anchors.top: parent.top
        clip: true
        columnWidthProvider: function (column) {
            const columnDef = view.model.columns[column];
            if (columnDef.hidden) {
                return 0;
            }
            if (columnDef.autoHideWidth > 0 && columnDef.autoHideWidth > view.width) {
                return 0;
            }
            if (columnDef.preferredWidth >= 0) {
                return columnDef.preferredWidth;
            }
            const span = columnDef.fillSpan || 1;
            return span * (view.width - view.usedWidth) / view.dynamicColumnCount;
        }
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.DragOverBounds
        interactive: true
        keyNavigationEnabled: false
        model: root.model
        pointerNavigationEnabled: false
        reuseItems: true

        ScrollBar.vertical: ScrollBar {
            id: verticalScrollBar
            policy: ScrollBar.AlwaysOn
            width: 4
            interactive: true
            contentItem: Rectangle {
                implicitWidth: 4
                implicitHeight: 40
                radius: 2
                color: verticalScrollBar.pressed ? Theme.libraryScrollHandlePressed : (verticalScrollBar.hovered ? Theme.libraryScrollHandleHovered : Theme.libraryScrollHandle)
            }
            background: Rectangle {
                implicitWidth: 4
                color: Theme.libraryScrollTrack
                opacity: 0.5
                radius: 2
            }
        }
        delegate: Item {
            id: item

            required property url cover_art
            required property color decoration
            required property var display
            required property string file_url
            required property int row
            required property bool selected

            readonly property real ytProgress: {
                const _ = Mixxx.YouTube.downloadProgressByVideo;
                return item.file_url ? Mixxx.YouTube.videoProgress(item.file_url) : -1;
            }

            implicitHeight: Theme.libraryRowHeight

            Loader {
                id: loader

                property var capabilities: root.model ? root.model.getCapabilities() : Mixxx.LibraryTrackListModel.Capability.None
                property url cover_art: item.cover_art
                property color decoration: item.decoration
                property var display: item.display
                property url file_url: item.file_url
                property int row: item.row
                property bool selected: item.selected
                property var tableView: view

                anchors.fill: parent
                focus: true
                sourceComponent: delegate
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 3
                visible: item.ytProgress >= 0
                color: Theme.ink700
                z: 10

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * Math.max(0.05, Math.min(1.0, item.ytProgress))
                    color: Theme.amber
                    Behavior on width {
                        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }
            }
        }
        Timer {
            id: relayoutTimer

            interval: 150
            onTriggered: view.forceLayout()
        }

        selectionModel: ItemSelectionModel {
            function moveSelectionVertical(value) {
                if (value == 0 || !this.model)
                    return;

                const selected = this.selectedIndexes;
                const oldRow = (selected.length == 0) ? 0 : selected[0].row;
                this.selectRow(oldRow + value);
            }
            function selectRow(row) {
                if (!this.model) {
                    this.clear();
                    return;
                }
                // rowCount is a property of the QML model, not a function
                const rowCount = this.model.rowCount;
                if (rowCount == 0) {
                    this.clear();
                    return;
                }
                // Stay at the first or last track instead of wrapping around
                const newRow = Math.max(0, Math.min(rowCount - 1, row));
                const idx = this.model.index(newRow, 0);
                if (!idx || !idx.valid) {
                    this.clear();
                    return;
                }
                this.select(idx, ItemSelectionModel.Rows | ItemSelectionModel.Select | ItemSelectionModel.Clear | ItemSelectionModel.Current);
                // Keep the selection visible, e.g. when moving it with the controller
                view.positionViewAtRow(newRow, TableView.Contain);
            }
            function selectedTrackUrls() {
                if (!this.model) {
                    return [];
                }
                return this.selectedIndexes.map(index => {
                    return this.model.getUrl(index.row);
                });
            }

            model: view.model
        }

        Component.onCompleted: this.updateColumnSize()
        onModelChanged: this.updateColumnSize()
        // The library grows when switching to the LIB view, rows have to be
        // created for the new space once the layout has settled
        onHeightChanged: relayoutTimer.restart()
        onWidthChanged: {
            if (view.updateColumnSize()) {
                // forceLayout is costly - only invoke if there was a change in the column layouts
                view.forceLayout();
            }
        }

        Skin.PullToRefresh {
            flickable: view
            busy: false
            onRefresh: Mixxx.Library.rescanLibrary()
        }
    }
    Rectangle {
        id: quickLoadBar

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        color: Theme.ink800
        height: 64
        border.color: Theme.hair
        border.width: Theme.hairline
        // Sit above the table and its pull-to-refresh layer, otherwise the
        // load keys never receive a tap.
        z: 60

        readonly property var selectedUrls: view.selectionModel ? view.selectionModel.selectedTrackUrls() : []
        readonly property bool hasTrack: selectedUrls && selectedUrls.length > 0
        // Taking focus for the load key clears the table selection, so the
        // last real selection is cached and used for the load.
        property string cachedUrl: ""
        readonly property string loadUrl: selectedUrls && selectedUrls.length > 0 ? selectedUrls[0].toString() : cachedUrl

        // The selection model signal is not reliable here, so poll the
        // selection while the bar is up.
        Timer {
            interval: 300
            repeat: true
            running: quickLoadBar.visible

            onTriggered: {
                const urls = view.selectionModel ? view.selectionModel.selectedTrackUrls() : [];
                if (urls && urls.length > 0) {
                    quickLoadBar.cachedUrl = urls[0].toString();
                }
            }
        }
        // Without a selection, "+ ALL" adds the whole list to a playlist
        readonly property bool hasTracks: view.rows > 0

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Rectangle {
                id: selectedSongBox
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: Theme.ink700
                radius: Theme.radiusControl
                clip: true

                readonly property real selectedYtProgress: {
                    const map = Mixxx.YouTube.downloadProgressByVideo;
                    if (quickLoadBar.hasTrack) {
                        const p = Mixxx.YouTube.videoProgress(quickLoadBar.selectedUrls[0].toString());
                        if (p >= 0) {
                            return p;
                        }
                    }
                    if (map) {
                        const keys = Object.keys(map);
                        if (keys.length > 0) {
                            return Number(map[keys[0]]);
                        }
                    }
                    return -1;
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    visible: selectedSongBox.selectedYtProgress >= 0
                    width: parent.width * Math.max(0.04, Math.min(1.0, selectedSongBox.selectedYtProgress))
                    color: Theme.amber
                    opacity: 0.16
                    Behavior on width {
                        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        color: quickLoadBar.hasTrack ? Theme.paper : Theme.muted2
                        elide: Text.ElideRight
                        font.bold: quickLoadBar.hasTrack || selectedSongBox.selectedYtProgress >= 0
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        text: {
                            if (selectedSongBox.selectedYtProgress >= 0) {
                                const pct = Math.round(selectedSongBox.selectedYtProgress * 100);
                                if (quickLoadBar.hasTrack) {
                                    const urlStr = quickLoadBar.selectedUrls[0].toString();
                                    const filename = decodeURIComponent(urlStr.substring(urlStr.lastIndexOf('/') + 1));
                                    return qsTr("⬇ Downloading %1% · %2").arg(pct).arg(filename);
                                }
                                return qsTr("⬇ Downloading from YouTube… %1%").arg(pct);
                            }
                            if (!quickLoadBar.hasTrack)
                                return qsTr("Select a track to load");
                            const urlStr = quickLoadBar.selectedUrls[0].toString();
                            const filename = decodeURIComponent(urlStr.substring(urlStr.lastIndexOf('/') + 1));
                            return filename;
                        }
                    }

                    Text {
                        visible: selectedSongBox.selectedYtProgress >= 0
                        text: `${Math.round(selectedSongBox.selectedYtProgress * 100)}%`
                        color: Theme.amber
                        font.bold: true
                        font.family: Theme.fontFamilyDisplay
                        font.pixelSize: 12
                    }
                }

                // Linear download progress bar across bottom of song box
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 3
                    visible: selectedSongBox.selectedYtProgress >= 0
                    color: Theme.ink900

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * Math.max(0.04, Math.min(1.0, selectedSongBox.selectedYtProgress))
                        color: Theme.amber
                        Behavior on width {
                            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }

            Skin.Button {
                id: loadDeck1Btn

                Layout.fillHeight: true
                Layout.preferredWidth: 52
                activeColor: Theme.paper
                backgroundColor: quickLoadBar.loadUrl !== "" ? Theme.ink700 : Theme.ink800
                enabled: quickLoadBar.loadUrl !== ""
                normalColor: quickLoadBar.loadUrl !== "" ? Theme.paper : Theme.muted2
                font.pixelSize: Theme.fontMicro
                text: qsTr("D1")

                onClicked: {
                    if (quickLoadBar.loadUrl !== "") {
                        Mixxx.PlayerManager.getPlayer("[Channel1]").loadTrackFromLocationUrl(quickLoadBar.loadUrl, false);
                    }
                }
            }

            Skin.Button {
                id: loadDeck2Btn

                Layout.fillHeight: true
                Layout.preferredWidth: 52
                activeColor: Theme.paper
                backgroundColor: quickLoadBar.loadUrl !== "" ? Theme.ink700 : Theme.ink800
                enabled: quickLoadBar.loadUrl !== ""
                normalColor: quickLoadBar.loadUrl !== "" ? Theme.paper : Theme.muted2
                font.pixelSize: Theme.fontMicro
                text: qsTr("D2")

                onClicked: {
                    if (quickLoadBar.loadUrl !== "") {
                        Mixxx.PlayerManager.getPlayer("[Channel2]").loadTrackFromLocationUrl(quickLoadBar.loadUrl, false);
                    }
                }
            }

            // Playlist and stems actions live behind this: five buttons do
            // not fit a phone bar, and loading is the common action.
            Skin.Button {
                id: moreButton

                Layout.fillHeight: true
                Layout.preferredWidth: 56
                activeColor: Theme.paper
                backgroundColor: Theme.ink700
                font.pixelSize: Theme.fontMicro
                text: qsTr("MENU")

                onClicked: moreMenu.open()
            }
        }

        Popup {
            id: moreMenu

            // Popup has no anchors in this Qt version, so place it above the
            // bar it belongs to with explicit coordinates.
            parent: quickLoadBar
            x: quickLoadBar.width - width
            y: -height
            padding: 8
            width: 236

            background: Rectangle {
                color: Theme.ink800
                border.color: Theme.hair
                border.width: Theme.hairline
                radius: Theme.radiusPanel
            }
            contentItem: Column {
                spacing: 6

                Skin.Button {
                    width: parent.width
                    activeColor: Theme.paper
                    backgroundColor: Theme.ink700
                    enabled: quickLoadBar.hasTracks
                    text: quickLoadBar.hasTrack ? qsTr("ADD TO PLAYLIST") : qsTr("ADD ALL TO PLAYLIST")

                    onClicked: {
                        moreMenu.close();
                        playlistPopup.openFor(quickLoadBar.hasTrack ? quickLoadBar.selectedUrls[0] : "");
                    }
                }
                Skin.Button {
                    width: parent.width
                    activeColor: Theme.paper
                    backgroundColor: Theme.ink700
                    enabled: quickLoadBar.hasTracks
                    text: qsTr("SEPARATE STEMS")

                    onClicked: {
                        moreMenu.close();
                        stemsPopup.openFor(quickLoadBar.hasTrack ? quickLoadBar.selectedUrls[0] : "");
                    }
                }
                Skin.Button {
                    width: parent.width
                    activeColor: Theme.paper
                    backgroundColor: Theme.ink700
                    text: Mixxx.MobileLibrary.playlistCopyRunning ? qsTr("COPYING %1 OF %2").arg(Mixxx.MobileLibrary.playlistCopyDone).arg(Mixxx.MobileLibrary.playlistCopyTotal) : qsTr("COPY PLAYLIST TO DEVICE")
                    visible: root.isRekordboxPlaylist

                    onClicked: {
                        moreMenu.close();
                        copyPopup.openForList();
                    }
                }
            }
        }
    }

    Popup {
        id: playlistPopup

        property url trackUrl
        // All tracks of the list instead of the selected one
        property bool allTracks: false
        property var playlists: []
        property string message: ""
        property bool messageIsError: true

        // Without a track URL, all tracks of the list are added
        function openFor(url) {
            trackUrl = url;
            allTracks = url.toString().length === 0;
            message = "";
            newPlaylistName.text = "";
            playlists = Mixxx.MobileLibrary.playlists();
            open();
        }
        function addTo(playlistId, name) {
            if (!allTracks) {
                if (Mixxx.MobileLibrary.addTrackToPlaylist(playlistId, trackUrl)) {
                    close();
                } else {
                    messageIsError = true;
                    message = qsTr("Could not add to %1").arg(name);
                }
                return;
            }
            const count = Mixxx.MobileLibrary.addAllTracksToPlaylist(playlistId, view.model);
            messageIsError = count < 0;
            message = count < 0 ? qsTr("Could not add to %1").arg(name) : qsTr("Added %1 tracks to %2").arg(count).arg(name);
            playlists = Mixxx.MobileLibrary.playlists();
        }

        Connections {
            target: Mixxx.MobileLibrary
            enabled: playlistPopup.opened
            function onPlaylistsChanged() {
                playlistPopup.playlists = Mixxx.MobileLibrary.playlists();
            }
        }

        anchors.centerIn: parent
        width: Math.min(380, root.width - 20)
        height: Math.min(440, root.height - 20)
        modal: true
        focus: true
        padding: 10

        background: Rectangle {
            color: Theme.darkGray2
            border.color: Theme.darkGray3
            radius: 8
        }

        contentItem: ColumnLayout {
            spacing: 8

            Text {
                Layout.fillWidth: true
                color: Theme.white
                font.bold: true
                font.pixelSize: 15
                text: playlistPopup.allTracks ? qsTr("Add all tracks of the list to a playlist") : qsTr("Add to playlist")
                wrapMode: Text.WordWrap
            }
            // With a selected track, choose between it and the whole list
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                visible: playlistPopup.trackUrl.toString().length > 0

                Skin.Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    activeColor: Theme.libraryActionText
                    highlight: !playlistPopup.allTracks
                    text: qsTr("SELECTED TRACK")
                    onClicked: playlistPopup.allTracks = false
                }
                Skin.Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    activeColor: Theme.libraryActionText
                    highlight: playlistPopup.allTracks
                    text: qsTr("ALL TRACKS")
                    onClicked: playlistPopup.allTracks = true
                }
            }
            ListView {
                Layout.fillHeight: true
                Layout.fillWidth: true
                clip: true
                model: playlistPopup.playlists
                spacing: 4

                delegate: Skin.Button {
                    required property var modelData

                    width: ListView.view.width
                    height: 44
                    enabled: !modelData.locked
                    backgroundColor: Theme.libraryActionDisabledBackground
                    normalColor: Theme.white
                    activeColor: Theme.accentColor
                    font.pixelSize: 14
                    text: modelData.locked ? qsTr("%1 (locked)").arg(modelData.name) : modelData.name
                    onClicked: playlistPopup.addTo(modelData.id, modelData.name)
                }

                Text {
                    anchors.centerIn: parent
                    visible: playlistPopup.playlists.length === 0
                    color: Theme.lightGray2
                    font.pixelSize: 13
                    text: qsTr("You have no playlists yet")
                }
            }
            Text {
                Layout.fillWidth: true
                visible: playlistPopup.message.length > 0
                color: playlistPopup.messageIsError ? Theme.red : Theme.librarySuccessColor
                font.pixelSize: 12
                text: playlistPopup.message
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Skin.TextField {
                    id: newPlaylistName

                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    font.pixelSize: 14
                    placeholderText: qsTr("New playlist")
                    onAccepted: createPlaylistBtn.clicked()
                }
                Skin.Button {
                    id: createPlaylistBtn

                    Layout.preferredHeight: 44
                    Layout.preferredWidth: 90
                    enabled: newPlaylistName.displayText.trim().length > 0
                    activeColor: Theme.accentColor
                    backgroundColor: Theme.libraryConfirmBackground
                    normalColor: Theme.libraryActionText
                    font.bold: true
                    text: qsTr("CREATE")

                    onClicked: {
                        // The keyboard's word in progress counts too
                        Qt.inputMethod.commit();
                        const name = newPlaylistName.text.trim();
                        if (name.length === 0) {
                            return;
                        }
                        const playlistId = Mixxx.MobileLibrary.createNamedPlaylist(name);
                        if (playlistId < 0) {
                            playlistPopup.messageIsError = true;
                            playlistPopup.message = qsTr("A playlist named %1 already exists. Choose it in the list above to add to it.").arg(name);
                            return;
                        }
                        // The keyboard's Enter and the button both create:
                        // only the first one does
                        newPlaylistName.text = "";
                        playlistPopup.addTo(playlistId, name);
                    }
                }
            }
        }
    }
    // Copies the files of a Rekordbox playlist to the device and makes a
    // Mixxx playlist of them, see library/rekordbox/rekordboxplaylistcopy.h
    Popup {
        id: copyPopup

        property string message: ""
        property bool messageIsError: false

        function openForList() {
            if (!Mixxx.MobileLibrary.playlistCopyRunning) {
                message = "";
                copyName.text = root.sourceName;
            }
            open();
        }

        anchors.centerIn: parent
        width: Math.min(420, root.width - 20)
        modal: true
        focus: true
        padding: 12

        background: Rectangle {
            color: Theme.darkGray2
            border.color: Theme.darkGray3
            radius: 8
        }

        Connections {
            target: Mixxx.MobileLibrary

            function onPlaylistCopyFinished(message, error) {
                copyPopup.message = message;
                copyPopup.messageIsError = error;
            }
        }

        contentItem: ColumnLayout {
            spacing: 8

            Text {
                Layout.fillWidth: true
                color: Theme.white
                font.bold: true
                font.pixelSize: 15
                text: qsTr("Copy the playlist to this device")
                wrapMode: Text.WordWrap
            }
            Text {
                Layout.fillWidth: true
                color: Theme.lightGray2
                font.pixelSize: 12
                text: qsTr("Copies the files to the folder below and creates a Mixxx playlist with this name, in the order of the Rekordbox playlist. Beatgrids, cues, keys and colors from Rekordbox are kept. Copying the playlist again only copies new files and updates the Mixxx playlist. Other playlists and folders with the same name are never replaced.")
                wrapMode: Text.WordWrap
            }
            Skin.TextField {
                id: copyName

                Layout.fillWidth: true
                Layout.preferredHeight: 44
                enabled: !Mixxx.MobileLibrary.playlistCopyRunning
                font.pixelSize: 14
                placeholderText: qsTr("Playlist name")
            }
            Text {
                Layout.fillWidth: true
                color: Theme.lightGray2
                elide: Text.ElideMiddle
                font.pixelSize: 12
                text: Mixxx.MobileLibrary.rekordboxPlaylistCopyDirectory(copyName.text)
            }
            ProgressBar {
                Layout.fillWidth: true
                visible: Mixxx.MobileLibrary.playlistCopyRunning
                from: 0
                to: Math.max(1, Mixxx.MobileLibrary.playlistCopyTotal)
                value: Mixxx.MobileLibrary.playlistCopyDone
            }
            Text {
                Layout.fillWidth: true
                visible: Mixxx.MobileLibrary.playlistCopyRunning
                color: Theme.white
                font.pixelSize: 12
                text: qsTr("Copying %1 of %2 files…").arg(Math.min(Mixxx.MobileLibrary.playlistCopyDone + 1, Mixxx.MobileLibrary.playlistCopyTotal)).arg(Mixxx.MobileLibrary.playlistCopyTotal)
            }
            Text {
                Layout.fillWidth: true
                visible: copyPopup.message.length > 0
                color: copyPopup.messageIsError ? Theme.red : Theme.librarySuccessColor
                font.pixelSize: 12
                text: copyPopup.message
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Skin.Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    activeColor: Theme.accentColor
                    font.bold: true
                    text: Mixxx.MobileLibrary.playlistCopyRunning ? qsTr("STOP") : qsTr("CLOSE")
                    onClicked: {
                        if (Mixxx.MobileLibrary.playlistCopyRunning) {
                            Mixxx.MobileLibrary.cancelPlaylistCopy();
                        } else {
                            copyPopup.close();
                        }
                    }
                }
                Skin.Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    visible: !Mixxx.MobileLibrary.playlistCopyRunning
                    enabled: copyName.text.trim().length > 0 && root.isRekordboxPlaylist
                    activeColor: Theme.accentColor
                    backgroundColor: Theme.libraryConfirmBackground
                    normalColor: Theme.libraryActionText
                    font.bold: true
                    text: qsTr("COPY")
                    onClicked: {
                        const error = Mixxx.MobileLibrary.copyRekordboxPlaylist(root.model, copyName.text.trim());
                        copyPopup.messageIsError = error.length > 0;
                        copyPopup.message = error;
                    }
                }
            }
        }
    }

    LibraryComponent.StemsPopup {
        id: stemsPopup

        parent: Overlay.overlay
        trackList: view.model
    }
}
