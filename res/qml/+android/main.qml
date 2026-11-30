import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window 2.12
import "Theme"

ApplicationWindow {
    id: root

    readonly property bool isMobile: Qt.platform.os === "android" || Qt.platform.os === "ios"
    // The main window of the skin, for the settings that depend on it
    readonly property var skinItem: content.item
    readonly property int designWidth: 1792
    readonly property int designHeight: 1008

    // Full-screen mobile: skins draw edge-to-edge using CutoutInsets.
    bottomPadding: 0
    color: Theme.backgroundColor
    flags: isMobile ? (Qt.Window | Qt.FramelessWindowHint | Qt.MaximizeUsingFullscreenGeometryHint | Qt.ExpandedClientAreaHint) : Qt.Window
    height: isMobile ? Screen.height : designHeight
    leftPadding: 0
    menuBar: content.item ? content.item.menuBar : null
    minimumHeight: isMobile ? 0 : 300
    minimumWidth: isMobile ? 0 : 680
    rightPadding: 0
    topPadding: 0
    visibility: isMobile ? Window.FullScreen : Window.Windowed
    visible: true
    width: isMobile ? Screen.width : designWidth

    // Back closes the window when nothing catches it. On mobile: ask first.
    property bool quitConfirmed: false

    onClosing: close => {
        if (root.isMobile && !root.quitConfirmed) {
            close.accepted = false;
            quitPopup.open();
        }
    }

    // Qt 6.12 Back backgrounds the app instead of closing. Handle it here.
    Shortcut {
        context: Qt.ApplicationShortcut
        enabled: root.isMobile && (!root.Overlay.overlay || root.Overlay.overlay.children.length === 0)
        sequences: ["Back"]
        onActivated: quitPopup.open()
    }

    function quit() {
        root.quitConfirmed = true;
        Qt.quit();
    }

    function updateVisibility() {
        if (!Mixxx.Core.ready) {
            return;
        }
        root.visibility = Mixxx.Config.configStartInFullscreenKey || isMobile
                ? Window.FullScreen
                : Window.Windowed;
    }

    function openQuickLoad(group) {
        if (content.item && typeof content.item.openQuickLoad === "function") {
            content.item.openQuickLoad(group);
        }
    }

    // The main window of the selected skin: "Classic" is MainWindow.qml
    // next to this file, the others are in Skins/<name>/MainWindow.qml
    function skinSource(skin) {
        if (skin === "Classic" || Mixxx.MobileApp.skinsIn(Qt.resolvedUrl("Skins/")).indexOf(skin) < 0) {
            return Qt.resolvedUrl("MainWindow.qml");
        }
        return Qt.resolvedUrl("Skins/" + skin + "/MainWindow.qml");
    }
    // The values of the Theme singleton before any skin changed them
    property var themeDefaults: null

    // A skin can change the Theme colors through its skinTheme property.
    // Values of the previous skin are undone first.
    function applySkinTheme(skinTheme) {
        if (root.themeDefaults === null) {
            const defaults = {};
            for (const key in Theme) {
                if (key !== "objectName" && typeof Theme[key] !== "function") {
                    defaults[key] = Theme[key];
                }
            }
            root.themeDefaults = defaults;
        }
        for (const key in root.themeDefaults) {
            Theme[key] = root.themeDefaults[key];
        }
        for (const key in (skinTheme || {})) {
            if (key in root.themeDefaults) {
                Theme[key] = skinTheme[key];
            } else {
                console.warn("Unknown Theme property in the skin:", key);
            }
        }
    }
    function loadSkin() {
        if (!Mixxx.Core.ready) {
            return;
        }
        content.setSource(root.skinSource(Mixxx.MobileApp.skin), {
            "applicationWindow": root
        });
    }

    Connections {
        target: Mixxx.Core
        function onReadyChanged() {
            root.updateVisibility();
            root.loadSkin();
        }
    }
    // Switched at once; the decks keep playing. The old skin is unloaded
    // first: both skins create the same [Skin] controls (e.g. SHIFT + LOAD of
    // a controller), which the new one can only create once the old one is
    // gone, and the Loader deletes the old one later.
    Connections {
        target: Mixxx.MobileApp
        function onSkinChanged() {
            content.source = "";
            skinSwitchTimer.restart();
        }
    }
    Timer {
        id: skinSwitchTimer

        interval: 150
        onTriggered: root.loadSkin()
    }

    Component.onCompleted: {
        root.updateVisibility();
        root.loadSkin();
    }

    Timer {
        id: activateContentTimer
        interval: 45
        repeat: false
        running: Mixxx.Core.ready && !content.active
        onTriggered: {
            content.active = true;
        }
    }

    Loader {
        id: content

        anchors.fill: parent

        active: false
        asynchronous: false
        onStatusChanged: {
            if (status === Loader.Ready) {
                root.applySkinTheme(item.skinTheme);
                splash.progress = 1.0;
                loadProgressTimer.stop();
                dismissTimer.start();
            }
            if (status === Loader.Error) {
                if (Mixxx.MobileApp.skin !== "Classic") {
                    // A broken skin must not lock the user out
                    console.error("Failed to load the skin", Mixxx.MobileApp.skin, "- using Classic");
                    Mixxx.MobileApp.skin = "Classic";
                    return;
                }
                console.error("Failed to load the Mixxx main window")
                root.quit()
            }
        }
    }
    // Updates found by the check at startup (see Mixxx.AppUpdate). Created
    // once the core is ready, like the rest of the UI that uses Mixxx.
    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        // Below the top bar of the skins, so that their buttons stay usable
        anchors.topMargin: 84
        z: 1000
        active: Mixxx.Core.ready
        sourceComponent: Skin.AppUpdateBanner {
            onInstallRequested: updateInstallPopup.open()
        }
    }

    Skin.AppUpdateInstallPopup {
        id: updateInstallPopup
    }

    Popup {
        id: quitPopup

        anchors.centerIn: Overlay.overlay
        width: Math.min(460, root.width - 40)
        modal: true
        dim: true
        padding: 18

        background: Rectangle {
            color: Theme.ink800
            radius: 10
            border.color: Theme.clip
            border.width: 1
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: qsTr("Quit DJ Sayan?")
                font.bold: true
                font.pixelSize: 15
                color: Theme.white
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("The music stops. The loaded tracks and the settings are saved.")
                font.pixelSize: 12
                color: Theme.muted
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Skin.Button {
                    Layout.preferredHeight: 44
                    Layout.preferredWidth: 140
                    text: qsTr("Cancel")
                    onClicked: quitPopup.close()
                }

                Item {
                    Layout.fillWidth: true
                }

                Skin.Button {
                    Layout.preferredHeight: 44
                    Layout.preferredWidth: 140
                    activeColor: Theme.clip
                    backgroundColor: Theme.hair2
                    normalColor: Theme.clip
                    font.bold: true
                    text: qsTr("QUIT")
                    onClicked: root.quit()
                }
            }
        }
    }

    Rectangle {
        id: splash
        anchors.fill: parent
        color: Theme.ink900
        z: 99999
        visible: opacity > 0

        property real progress: Mixxx.Core.ready ? 0.65 : 0.25
        property bool fadingOut: false

        opacity: fadingOut ? 0.0 : 1.0
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutQuad }
        }

        Timer {
            id: loadProgressTimer
            interval: 60
            running: !splash.fadingOut && splash.visible
            repeat: true
            onTriggered: {
                var isReady = (content.status === Loader.Ready && content.item !== null);
                if (!isReady) {
                    if (splash.progress < 0.85) {
                        splash.progress = Math.min(0.85, splash.progress + 0.06);
                    }
                } else {
                    splash.progress = 1.0;
                    loadProgressTimer.stop();
                    dismissTimer.start();
                }
            }
        }

        Timer {
            id: dismissTimer
            interval: 40
            repeat: false
            onTriggered: {
                splash.fadingOut = true;
            }
        }

        Column {
            id: splashContent

            anchors.centerIn: parent
            spacing: 20

            // The one idea, before the app: a 2 dp amber rule over the name.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.amber
                height: 2
                radius: 1
                width: 46
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10

                Text {
                    color: Theme.muted
                    font.bold: true
                    font.family: Theme.fontFamily
                    font.letterSpacing: 5
                    font.pixelSize: 22
                    text: "DJ"
                }

                Text {
                    color: Theme.paper
                    font.bold: true
                    font.family: Theme.fontFamily
                    font.letterSpacing: 5
                    font.pixelSize: 22
                    text: "SAYAN"
                }
            }

            Item {
                id: progressBarContainer

                height: 30
                width: 220

                Rectangle {
                    id: progressTrack

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    color: Theme.ink700
                    height: 3
                    radius: 2
                    width: parent.width

                    Rectangle {
                        id: progressFill

                        Behavior on width {
                            NumberAnimation {
                                duration: 100
                                easing.type: Easing.OutCubic
                            }
                        }
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.top: parent.top
                        color: Theme.amber
                        radius: 2
                        width: Math.max(6, parent.width * splash.progress)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: progressTrack.bottom
                    anchors.topMargin: 10
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontMicro
                    text: splash.progress >= 1.0 ? qsTr("Ready to mix") : (splash.progress > 0.5 ? qsTr("Loading library and decks") : qsTr("Starting audio engine"))
                }
            }
        }
    }
}
