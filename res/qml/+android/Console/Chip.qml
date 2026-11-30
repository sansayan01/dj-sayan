import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Small bordered key of the console: loop sizes, modes and other one-shot
// controls. Momentary by default.
Rectangle {
    id: root

    property bool active: false
    property bool hold: false
    property color activeColor: Theme.amber
    property string label: ""
    property int labelSize: 11
    property color textColor: Theme.paper
    required property string group
    required property string key

    border.color: root.active || mouse.pressed ? root.activeColor : "#2E2E2E"
    border.width: 1
    color: mouse.pressed ? "#242424" : "#191919"
    radius: 4

    Mixxx.ControlProxy {
        id: control

        group: root.group
        key: root.key
    }

    Text {
        anchors.centerIn: parent
        color: root.active || mouse.pressed ? root.activeColor : root.textColor
        font.family: "monospace"
        font.pixelSize: root.labelSize
        text: root.label
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        onClicked: {
            if (root.hold) {
                control.parameter = control.parameter > 0 ? 0 : 1;
            }
        }
        onPressed: {
            if (!root.hold) {
                control.parameter = 1;
            }
        }
        onReleased: {
            if (!root.hold) {
                control.parameter = 0;
            }
        }
    }
}
