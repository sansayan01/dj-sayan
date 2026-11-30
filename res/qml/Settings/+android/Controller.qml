import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Dialogs
import Qt.labs.qmlmodels
import Qt5Compat.GraphicalEffects
import Mixxx 1.0 as Mixxx
import ".." as Skin
import "../Theme"

Category {
    id: root

    property bool dirty: false
    property var editedControllers: new Set()
    property var manager: Mixxx.ControllerManager
    property bool processing: false
    property var selectedController: null
    property bool showBlePanel: true
    property bool isRescanning: false
    property bool showGuide: true
// MIDI controllers have no product info, so never "known". Show mapped devices as cards.
    readonly property var activeDevices: Array.from(manager.knownDevices).concat(
        Array.from(manager.unknownDevices).filter(device => !!device.mapping))
// Controllers may have multiple USB interfaces (DDJ-FLX4: MIDI + HID).
    // Once one interface has a mapping, the others are not listed as unmapped.
    readonly property var unmappedDevices: Array.from(manager.unknownDevices).filter(device => !device.mapping && !root.activeDevices.some(active => active !== device && active.name.length > 0 && device.name.startsWith(active.name)))
    signal requestNavigateToAudio()

    function load() {
        for (let controller of root.editedControllers) {
            controller.clear();
        }
        root.editedControllers.clear();
        root.dirty = false;
        errorMessage.text = "";
    }
    function save() {
        for (let controller of root.editedControllers) {
            controller.save(Mixxx.Config);
        }
        root.selectedController = null;
        root.load();
    }

    Timer {
        id: rescanFeedbackTimer
        interval: 1000
        repeat: false
        onTriggered: {
            root.isRescanning = false;
        }
    }

    label: qsTr("Controllers")

    Component.onCompleted: {
        load();
// Start BLE scan immediately (falls back to status message if unavailable).
        Mixxx.MobileControllers.startBleScan();
        Mixxx.MobileControllers.refreshBleDevices();
    }

    ScrollView {
        id: scrollView

        anchors.bottom: controllerAction.top
        anchors.bottomMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            spacing: 16
            width: scrollView.availableWidth

Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: topBarCol.implicitHeight + 20
                color: Theme.ink800
                radius: 12
                border.color: Theme.ink700
                border.width: 1
                visible: root.selectedController == null

                ColumnLayout {
                    id: topBarCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            color: Theme.ink700
                            border.color: Theme.amber
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "USB"
                                font.bold: true
                                font.pixelSize: 11
                                font.letterSpacing: 1
                                color: Theme.paper
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: qsTr("DJ controllers & USB / MIDI devices")
                                font.pixelSize: 16
                                font.bold: true
                                color: Theme.paper
                            }
                            Text {
                                text: root.activeDevices.length > 0
                                      ? qsTr("✓ %1 controller(s) with a mapping").arg(root.activeDevices.length)
                                        + (root.unmappedDevices.length > 0 ? qsTr(" · %1 without a mapping").arg(root.unmappedDevices.length) : "")
                                      : (root.unmappedDevices.length > 0
                                         ? qsTr("%1 device(s) detected without a mapping").arg(root.unmappedDevices.length)
                                         : qsTr("No USB controller is currently detected"))
                                font.pixelSize: 12
                                color: root.activeDevices.length > 0 ? Theme.amber : (root.unmappedDevices.length > 0 ? Theme.amber : Theme.muted2)
                            }
                        }

                        // Rescan Button
                        Rectangle {
                            Layout.preferredWidth: 230
                            Layout.preferredHeight: 38
                            radius: 8
                            color: rescanMouse.pressed ? Theme.ink700 : (rescanMouse.containsMouse ? Theme.amber : Theme.ink700)
                            border.color: Theme.paper
                            border.width: 1

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Item {
                                    width: 16
                                    height: 16
                                    Layout.alignment: Qt.AlignVCenter

                                    Canvas {
                                        id: refreshCanvas
                                        anchors.fill: parent
                                        onPaint: {
                                            var ctx = getContext("2d");
                                            ctx.reset();
                                            ctx.strokeStyle = Theme.paper;
                                            ctx.lineWidth = 2.2;
                                            ctx.lineCap = "round";
                                            ctx.beginPath();
                                            ctx.arc(8, 8, 5.5, -0.2 * Math.PI, 1.4 * Math.PI, false);
                                            ctx.stroke();
                                            // Arrowhead
                                            ctx.fillStyle = Theme.paper;
                                            ctx.beginPath();
                                            ctx.moveTo(11, 2);
                                            ctx.lineTo(15, 5);
                                            ctx.lineTo(11, 8);
                                            ctx.closePath();
                                            ctx.fill();
                                        }
                                        Component.onCompleted: requestPaint()
                                    }

                                    RotationAnimation on rotation {
                                        running: root.isRescanning
                                        from: 0
                                        to: 360
                                        duration: 800
                                        loops: Animation.Infinite
                                    }
                                }

                                Text {
                                    text: root.isRescanning ? qsTr("Searching...") : qsTr("Scan USB")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.paper
                                }
                            }

                            MouseArea {
                                id: rescanMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.isRescanning = true;
                                    root.manager.rescan();
                                    rescanFeedbackTimer.restart();
                                }
                            }
                        }

                        // Scan Bluetooth Button
                        Rectangle {
                            Layout.preferredWidth: bleScanBtnRow.implicitWidth + 24
                            Layout.preferredHeight: 38
                            radius: 8
                            color: Mixxx.MobileControllers.bleScanning
                                ? Theme.ink800
                                : (bleScanMouse.containsMouse ? Theme.amber : Theme.amber)
                            border.color: Theme.amber
                            border.width: 1

                            RowLayout {
                                id: bleScanBtnRow
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "BT"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: Theme.amber
                                }

                                Text {
                                    text: Mixxx.MobileControllers.bleScanning
                                        ? qsTr("Stop BT Scan")
                                        : qsTr("Scan Bluetooth")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.amberInk
                                }
                            }

                            MouseArea {
                                id: bleScanMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (Mixxx.MobileControllers.bleScanning) {
                                        Mixxx.MobileControllers.stopBleScan();
                                    } else {
                                        Mixxx.MobileControllers.startBleScan();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Show BLE panel button (when hidden)
            Rectangle {
                visible: !root.showBlePanel
                Layout.preferredWidth: showBleBtnRow.implicitWidth + 24
                Layout.preferredHeight: 38
                radius: 8
                color: Theme.ink800
                border.color: Theme.amber
                border.width: 1

                RowLayout {
                    id: showBleBtnRow
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "BT"
                        font.pixelSize: 11
                        font.bold: true
                        color: Theme.amber
                    }

                    Text {
                        text: qsTr("Show BLE Panel")
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.paper
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.showBlePanel = true
                    }
                }
            }

// ================= BLE MIDI =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: blePanelCol.implicitHeight + 24
                color: Theme.ink900
                radius: 12
                border.color: Mixxx.MobileControllers.bleScanning ? Theme.amber : Theme.ink800
                border.width: Mixxx.MobileControllers.bleScanning ? 2 : 1
                visible: root.selectedController == null && root.showBlePanel

                ColumnLayout {
                    id: blePanelCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            color: Theme.ink800
                            border.color: Theme.amber
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: "BLE"
                                font.bold: true
                                font.pixelSize: 11
                                font.letterSpacing: 1
                                color: Theme.amber
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: qsTr("Bluetooth / BLE MIDI Controllers (DDJ-FLX4, DDJ-200, Hercules, etc.)")
                                font.pixelSize: 14
                                font.bold: true
                                color: Theme.paper
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Text {
                                text: Mixxx.MobileControllers.bleStatus
                                font.pixelSize: 12
                                color: Theme.paper
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                            }
                        }

                        // Close button to hide BLE panel
                        Rectangle {
                            Layout.alignment: Qt.AlignVCenter
                            width: 32
                            height: 32
                            radius: 16
                            color: "transparent"
                            border.color: Theme.amber
                            border.width: 1
                            visible: true

                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                font.bold: true
                                font.pixelSize: 20
                                color: Theme.amber
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.showBlePanel = false
                                }
                            }
                        }
                    }

                    Repeater {
                        model: Mixxx.MobileControllers.bleDevices

                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            radius: 8
                            color: modelData.connected ? Theme.ink800 : Theme.ink800
                            border.color: modelData.connected
                                ? Theme.amber
                                : (modelData.isMidi ? Theme.amber : Theme.ink800)
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: modelData.connected
                                        ? Theme.amber
                                        : (modelData.isMidi ? Theme.amber : Theme.muted)
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    RowLayout {
                                        spacing: 6
                                        Text {
                                            text: modelData.name || modelData.address
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: Theme.amberInk
                                            elide: Text.ElideRight
                                        }
                                        Rectangle {
                                            visible: !!modelData.isMidi
                                            radius: 4
                                            color: Theme.ink800
                                            border.color: Theme.amber
                                            border.width: 1
                                            implicitWidth: midiBadgeText.implicitWidth + 10
                                            implicitHeight: 18
                                            Text {
                                                id: midiBadgeText
                                                anchors.centerIn: parent
                                                text: "MIDI"
                                                font.pixelSize: 9
                                                font.bold: true
                                                color: Theme.amber
                                            }
                                        }
                                    }

                                    Text {
                                        text: modelData.address + (modelData.connected ? qsTr(" • Connected") : "")
                                        font.pixelSize: 11
                                        color: modelData.connected ? Theme.amber : Theme.muted
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 100
                                    Layout.preferredHeight: 32
                                    radius: 6
                                    color: modelData.connected ? Theme.clip : Theme.amber
                                    border.color: modelData.connected ? Theme.clip : Theme.amber
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.connected ? qsTr("Disconnect") : qsTr("Connect")
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: Theme.amberInk
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (modelData.connected) {
                                                Mixxx.MobileControllers.disconnectBleDevice(modelData.address);
                                            } else {
                                                Mixxx.MobileControllers.connectBleDevice(
                                                    modelData.address, modelData.name);
                                            }
                                            root.manager.rescan();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                border.color: learnMouse.containsMouse ? Theme.amber : Theme.ink700
                border.width: 1
                color: learnMouse.pressed ? Theme.ink800 : Theme.ink800
                radius: 12
                visible: root.selectedController == null

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Text {
                        color: Theme.amber
                        font.bold: true
                        font.pixelSize: 14
                        text: qsTr("🎛 Learn controller")
                    }
                    Text {
                        Layout.fillWidth: true
                        color: Theme.muted
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        text: qsTr("Make your own mapping by pressing each control (players like CDJs, controllers without a mapping)")
                    }
                }
                MouseArea {
                    id: learnMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: learnPopup.open()
                }
            }

            // ================= GUÍA PASO A PASO DE CONEXIÓN =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: guideContent.implicitHeight + 24
                color: Theme.ink800
                radius: 12
                border.color: Theme.ink700
                border.width: 1
                visible: root.selectedController == null

                ColumnLayout {
                    id: guideContent
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    // Header row with toggle
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("💡 How do I connect my DJ controller to Android properly?")
                            font.pixelSize: 14
                            font.bold: true
                            color: Theme.paper
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            width: 80
                            height: 24
                            radius: 12
                            color: guideToggleArea.containsMouse ? Theme.ink800 : Theme.ink800
                            border.color: Theme.hair2
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: root.showGuide ? qsTr("Hide") : qsTr("Show guide")
                                font.pixelSize: 11
                                color: Theme.muted
                            }

                            MouseArea {
                                id: guideToggleArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.showGuide = !root.showGuide
                            }
                        }
                    }

                    // Steps container
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        visible: root.showGuide

                        // Step 1: Cable OTG
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.amber
                                Text {
                                    anchors.centerIn: parent
                                    text: "1"
                                    color: Theme.paper
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: qsTr("USB OTG Type-C adapter")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.paper
                                }
                                Text {
                                    text: qsTr("Use an OTG-capable USB-C to USB-B/A adapter or cable directly to the phone.")
                                    font.pixelSize: 11
                                    color: Theme.muted
                                }
                            }
                        }

                        // Step 2: Alimentación eléctrica y HUB
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.amber
                                Text {
                                    anchors.centerIn: parent
                                    text: "2"
                                    color: Theme.paper
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: qsTr("⚡ Power supply: connect through a USB-C hub")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.amber
                                }
                                Text {
                                    text: qsTr("Tablets only supply ~500mA. To keep your controller (Pioneer DDJ-400, etc.) from flickering or disconnecting, connect the tablet charger to the USB-C PD port of the hub, the controller to a USB port of the hub, and the hub cable to the tablet.")
                                    font.pixelSize: 11
                                    color: Theme.amberInk
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // Step 3: Permiso USB
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.amber
                                Text {
                                    anchors.centerIn: parent
                                    text: "3"
                                    color: Theme.paper
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: qsTr("USB permission on Android")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.paper
                                }
                                Text {
                                    text: qsTr("MIDI controllers (like the DDJ-400) need no permission. If Android asks 'Allow Mixxx to access the USB device?' (HID controllers), tick 'Always use for this device' and press OK.")
                                    font.pixelSize: 11
                                    color: Theme.muted
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // Step 4: Salida de Audio
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.amber
                                Text {
                                    anchors.centerIn: parent
                                    text: "4"
                                    color: Theme.paper
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                Text {
                                    text: qsTr("Enable audio on the controller (main + CUE headphones)")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.paper
                                }
                                Text {
                                    text: qsTr("• <b>Full DJ booth</b>: speakers to the RCA outputs of the controller and headphones to the front jack. Select the 'DJ controller' profile.<br>• <b>Hybrid mode</b>: if you have no external speakers, select 'Tablet + controller headphones' so the music plays through the tablet and the pre-listening through your headphones.")
                                    font.pixelSize: 11
                                    color: Theme.muted
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    Layout.preferredWidth: 260
                                    Layout.preferredHeight: 30
                                    radius: 6
                                    color: audioBtnMouse.pressed ? Theme.amber : (audioBtnMouse.containsMouse ? Theme.amber : Theme.amber)
                                    Text {
                                        anchors.centerIn: parent
                                        text: qsTr("🎧 Go to audio outputs and profiles")
                                        font.bold: true
                                        font.pixelSize: 11
                                        color: Theme.amberInk
                                    }
                                    MouseArea {
                                        id: audioBtnMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.requestNavigateToAudio()
                                    }
                                }
                            }
                        }

                        // Step 5: Mapeos Personalizados y de series
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.amber
                                Text {
                                    anchors.centerIn: parent
                                    text: "5"
                                    color: Theme.paper
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    text: qsTr("DJ mappings (.midi.xml / .js)")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.amber
                                }
                                Text {
                                    text: qsTr("✓ <b>Pioneer DDJ-400</b>, FLX4, Inpulse and 100+ controllers come with an official mapping: it is assigned and enabled automatically the first time they are connected.<br>To add a new or modified mapping, copy it to the public Mixxx folder and press 'Scan for USB devices':")
                                    font.pixelSize: 11
                                    color: Theme.muted
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 8
                                    Layout.fillWidth: true

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 28
                                        color: Theme.ink900
                                        radius: 4
                                        border.color: Theme.ink800
                                        border.width: 1

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.right: parent.right
                                            anchors.rightMargin: 8
                                            elide: Text.ElideMiddle
                                            text: Mixxx.MobileControllers.mappingsDirectory || "/storage/emulated/0/Mixxx/controllers/"
                                            font.pixelSize: 11
                                            font.family: "monospace"
                                            color: Theme.amber
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 150
                                        Layout.preferredHeight: 28
                                        radius: 4
                                        color: copyMouse.pressed ? Theme.ink700 : (copyMouse.containsMouse ? Theme.ink700 : Theme.ink700)

                                        Text {
                                            anchors.centerIn: parent
                                            text: copyTimer.running ? qsTr("✓ Copied!") : qsTr("📋 Copy path")
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: Theme.amberInk
                                        }

                                        MouseArea {
                                            id: copyMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                Mixxx.MobileControllers.copyToClipboard(Mixxx.MobileControllers.mappingsDirectory || "/storage/emulated/0/Mixxx/controllers/");
                                                copyTimer.restart();
                                            }
                                        }

                                        Timer {
                                            id: copyTimer
                                            interval: 2000
                                            repeat: false
                                        }
                                    }
                                }
                            }
                        }

                        // Chip de modelos soportados
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 32
                            radius: 6
                            color: Theme.ink800

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("✨ Compatible with Pioneer DDJ (FLX4, 400, SB3, 200), Hercules Inpulse, Traktor S2/S4, Numark, Reloop and 100+ controllers.")
                                font.pixelSize: 11
                                color: Theme.amber
                            }
                        }
                    }
                }
            }

            // ================= EMPTY STATE IF NO DEVICES =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 140
                color: Theme.ink800
                radius: 12
                border.color: Theme.hair2
                border.width: 1
                visible: root.selectedController == null && root.activeDevices.length === 0 && root.unmappedDevices.length === 0

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "🔌"
                        font.pixelSize: 32
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("No connected DJ controller was detected")
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.muted2
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("Connect your controller via USB OTG and press 'Scan for USB devices'")
                        font.pixelSize: 12
                        color: Theme.muted2
                    }
                }
            }

            // ================= BANNER: DISPOSITIVO EN CONFIGURACIÓN =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 58
                color: Theme.ink700
                radius: 10
                border.color: Theme.amber
                border.width: 1.5
                visible: root.selectedController != null

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 12

                    Text {
                        text: "🎛️"
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: qsTr("Configuring: %1").arg(root.selectedController?.name || "")
                            font.bold: true
                            font.pixelSize: 13
                            color: Theme.paper
                        }
                        Text {
                            text: root.selectedController?.mapping
                                  ? qsTr("Assigned mapping: %1 (%2)").arg(root.selectedController.mapping.name).arg(root.selectedController.enabled ? qsTr("Enabled") : qsTr("Disabled"))
                                  : qsTr("Select its mapping in the drop-down list and press Save")
                            font.pixelSize: 11
                            color: root.selectedController?.mapping ? Theme.paper : Theme.paper
                        }
                    }

                    // Botón directo a audio
                    Rectangle {
                        Layout.preferredWidth: 105
                        Layout.preferredHeight: 32
                        radius: 6
                        color: audioNavMouse.pressed ? Theme.ink700 : (audioNavMouse.containsMouse ? Theme.amber : Theme.amber)
                        border.color: Theme.paper
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("🎧 Audio outputs")
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.paper
                        }
                        MouseArea {
                            id: audioNavMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.requestNavigateToAudio()
                        }
                    }

                    // Botón Volver a la lista
                    Rectangle {
                        Layout.preferredWidth: 90
                        Layout.preferredHeight: 32
                        radius: 6
                        color: backMouse.pressed ? Theme.ink700 : (backMouse.containsMouse ? Theme.ink700 : Theme.amber)
                        border.color: Theme.paper
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Show all")
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.paper
                        }
                        MouseArea {
                            id: backMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedController = null;
                            }
                        }
                    }
                }
            }

            // ================= KNOWN CONTROLLERS =================
            GridLayout {
                Layout.fillWidth: true
                columnSpacing: 24
                columns: parseInt(root.width / 1050) + 1

                Repeater {
                    id: controllers

                    model: {
                        if (root.selectedController) {
                            return [root.selectedController];
                        }
                        return root.activeDevices;
                    }

                    delegate: ControllerCard {
                        id: controller

                        focused: root.selectedController == modelData
                        knownDevice: Array.from(manager.knownDevices).indexOf(modelData) > -1
                        opacity: root.selectedController && root.selectedController != modelData ? 0.2 : 1

                        onSelect: {
                            root.selectedController = modelData;
                        }
                        onSettingsChanged: {
                            if (!controller.settings && controller.focused) {
                                root.selectedController = null;
                            }
                        }

                        Connections {
                            function onEditedChanged() {
                                if (controller.modelData.edited) {
                                    root.editedControllers.add(controller.modelData);
                                    root.dirty = true;
                                }
                            }

                            target: controller.modelData
                        }
                    }
                }
                Item {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    visible: root.selectedController == null || !root.selectedController.mapping?.hasSettings
                }
            }

            // ================= UNKNOWN DEVICES =================
            ListView {
                id: unknownDevicesList

                Layout.fillWidth: true
                currentIndex: -1
                implicitHeight: contentHeight
                model: root.unmappedDevices
                visible: root.selectedController == null

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    color: index % 2 == 0 ? Theme.ink900 : Theme.ink700
                    height: 38
                    width: ListView.view.width

                    MouseArea {
                        id: unknownDeviceRow

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            unknownDevicesList.currentIndex = index;
                            root.selectedController = modelData;
                            root.dirty = true;
                            scrollView.contentItem.contentY = 0;
                        }
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 6

                        Rectangle {
                            Layout.preferredHeight: 22
                            Layout.preferredWidth: 44
                            color: Theme.hair2
                            radius: 4

                            Text {
                                anchors.centerIn: parent
                                color: Theme.paper
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                text: {
                                    switch (modelData.type) {
                                    case Mixxx.ControllerDevice.Type.MIDI:
                                        return "MIDI";
                                    case Mixxx.ControllerDevice.Type.HID:
                                        return "HID";
                                    case Mixxx.ControllerDevice.Type.BULK:
                                        return "BULK";
                                    }
                                    return "UNKN";
                                }
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            color: Theme.paper
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            text: modelData.name
                        }
                        Skin.FormButton {
                            activeColor: Theme.amber
                            text: qsTr("Configure mapping")
                            visible: true

                            onPressed: {
                                unknownDevicesList.currentIndex = index;
                                root.selectedController = modelData;
                                root.dirty = true;
                                scrollView.contentItem.contentY = 0;
                            }
                        }
                        TapHandler {
                            onTapped: {
                                unknownDevicesList.currentIndex = index;
                            }
                        }
                    }
                }
                header: Rectangle {
                    color: Theme.ink900
                    implicitHeight: 36
                    width: ListView.view.width
                    visible: root.unmappedDevices.length > 0

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.margins: 10
                        anchors.rightMargin: 20
                        color: Theme.paper
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        text: qsTr("Other USB devices detected without a mapping")
                    }
                }
            }
        }
    }

    // ================= BARRA INFERIOR FIJA: ACCIONES Y ESTADO =================
    Rectangle {
        id: controllerAction
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 58
        color: Theme.ink800
        border.color: Theme.hair2
        border.width: 1
        radius: 8

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 12

            // Status indicator pill
            Rectangle {
                Layout.preferredHeight: 34
                Layout.preferredWidth: statusRow.implicitWidth + 24
                radius: 17
                color: root.dirty ? Theme.ink800 : (root.activeDevices.length > 0 ? Theme.ink800 : Theme.ink800)
                border.color: root.dirty ? Theme.amber : (root.activeDevices.length > 0 ? Theme.amber : Theme.amber)
                border.width: 1

                RowLayout {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: root.dirty ? "●" : (root.activeDevices.length > 0 ? "✓" : "🎛️")
                        font.bold: true
                        font.pixelSize: 13
                        color: root.dirty ? Theme.amber : (root.activeDevices.length > 0 ? Theme.amber : Theme.paper)
                    }
                    Text {
                        text: root.dirty
                              ? qsTr("Unsaved changes")
                              : (root.selectedController
                                 ? qsTr("Editing controller")
                                 : (root.activeDevices.length > 0 ? qsTr("Controller ready") : qsTr("USB MIDI")))
                        font.bold: true
                        font.pixelSize: 12
                        color: root.dirty ? Theme.paper : (root.activeDevices.length > 0 ? Theme.amber : Theme.paper)
                    }
                }
            }

            // Error message if any
            Text {
                id: errorMessage
                Layout.alignment: Qt.AlignVCenter
                visible: text.length > 0
                color: Theme.clip
                font.pixelSize: 12
                text: ""
            }

            Item { Layout.fillWidth: true }

            // Botón Restablecer
            Rectangle {
                Layout.preferredHeight: 38
                Layout.preferredWidth: 140
                radius: 6
                visible: !!root.selectedController?.mapping?.hasSettings
                color: resetMouse.pressed ? Theme.ink800 : (resetMouse.containsMouse ? Theme.ink800 : Theme.ink800)
                border.color: Theme.ink800
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "↺"; color: Theme.clip; font.pixelSize: 14 }
                    Text {
                        text: qsTr("Reset")
                        font.bold: true
                        font.pixelSize: 12
                        color: Theme.paper
                    }
                }

                MouseArea {
                    id: resetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedController?.mapping?.resetSettings(root.selectedController);
                        root.load();
                    }
                }
            }

            // Botón Descartar / Volver
            Rectangle {
                Layout.preferredHeight: 38
                Layout.preferredWidth: 130
                radius: 6
                visible: root.dirty || root.selectedController !== null
                color: discardMouse.pressed ? Theme.hair2 : (discardMouse.containsMouse ? Theme.ink700 : Theme.ink800)
                border.color: Theme.hair2
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: root.selectedController ? qsTr("Back to list") : qsTr("Discard")
                    font.bold: true
                    font.pixelSize: 13
                    color: Theme.paper
                }

                MouseArea {
                    id: discardMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedController = null;
                        root.load();
                        errorMessage.text = "";
                    }
                }
            }

            // Botón Guardar Cambios
            Rectangle {
                Layout.preferredHeight: 40
                Layout.preferredWidth: 220
                radius: 6
                color: root.dirty
                       ? (saveMouse.pressed ? Theme.amber : (saveMouse.containsMouse ? Theme.amber : Theme.amber))
                       : (saveMouse.pressed ? Theme.ink700 : (saveMouse.containsMouse ? Theme.amber : Theme.amber))
                border.color: root.dirty ? Theme.amber : Theme.paper
                border.width: 1.5

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: root.dirty ? "💾" : "✓"
                        font.pixelSize: 14
                        color: Theme.paper
                    }

                    Text {
                        text: root.dirty ? qsTr("Save changes") : qsTr("Saved")
                        font.bold: true
                        font.pixelSize: 13
                        color: Theme.paper
                    }
                }

                MouseArea {
                    id: saveMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        errorMessage.text = "";
                        root.save();
                    }
                }
            }
        }
    }

    Popup {
        id: learnPopup

        anchors.centerIn: Overlay.overlay
        height: Overlay.overlay ? Overlay.overlay.height - 20 : 600
        modal: true
        padding: 0
        parent: Overlay.overlay
        width: Overlay.overlay ? Math.min(900, Overlay.overlay.width - 20) : 800

        Loader {
            anchors.fill: parent
            active: learnPopup.opened
            sourceComponent: Skin.LearnController {
                onCloseRequested: learnPopup.close()
            }
        }
    }
}
