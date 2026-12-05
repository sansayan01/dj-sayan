import QtQuick 2.12
import "../Theme"

// Console button: the flat slab used by the transport and the mixer, sized by
// its parent so the mock's 78 x 72, 56 x 72 and 48 x 72 all work.
Rectangle {
    id: root

    property string label: ""
    property string sub: ""
    property bool checked: false
    property color borderColor: Theme.hair2
    property color checkedBorderColor: "transparent"
    property color checkedFillColor: Theme.amber
    property color checkedTextColor: Theme.amberInk
    property color fillColor: Theme.ink700
    property color textColor: Theme.paper
    property int labelSize: 11
    property int subSize: 10
    property real labelSpacing: 1.2
    // When enabled, a long press fires held() instead of clicked(), so a key
    // can carry a second, hold-only action.
    property bool holdable: false
    readonly property bool isPressed: tapHandler.pressed

    signal clicked
    signal held
    signal holdReleased
    signal pressed
    signal released

    border.color: root.checked && root.checkedBorderColor.a > 0 ? root.checkedBorderColor : root.borderColor
    border.width: 1
    color: root.checked ? root.checkedFillColor : (tapHandler.pressed ? "#262320" : root.fillColor)
    radius: 4

    Column {
        anchors.centerIn: parent
        spacing: root.sub !== "" ? 2 : 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.checked ? root.checkedTextColor : root.textColor
            font.bold: true
            font.family: Theme.fontFamily
            font.letterSpacing: root.labelSpacing
            font.pixelSize: root.labelSize
            text: root.label
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.checked ? root.checkedTextColor : root.textColor
            opacity: 0.7
            font.family: Theme.fontFamily
            font.pixelSize: root.subSize
            text: root.sub
            visible: root.sub !== ""
        }
    }

    Timer {
        id: holdTimer

        interval: 100

        onTriggered: {
            tapHandler.longPressedFlag = true;
            root.held();
        }
    }

    TapHandler {
        id: tapHandler

        property bool longPressedFlag: false

        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.ReleaseWithinBounds

        onPressedChanged: {
            if (tapHandler.pressed) {
                tapHandler.longPressedFlag = false;
                if (root.holdable) {
                    holdTimer.start();
                }
                root.pressed();
            } else {
                if (root.holdable) {
                    holdTimer.stop();
                    if (tapHandler.longPressedFlag) {
                        root.holdReleased();
                    }
                }
                root.released();
            }
        }
        onTapped: {
            if (tapHandler.longPressedFlag) {
                tapHandler.longPressedFlag = false;
                return;
            }
            root.clicked();
        }
    }
}
