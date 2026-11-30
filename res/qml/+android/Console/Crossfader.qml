import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Crossfader of the console: the two deck colours meet in the middle, exactly
// like the reference skin, with a small slab handle on the track.
Item {
    id: root

    property color leftColor: "#3ED8E5"
    property color rightColor: "#E8D23F"

    implicitHeight: 26
    implicitWidth: 120

    readonly property real position: control.parameter

    Mixxx.ControlProxy {
        id: control

        group: "[Master]"
        key: "crossfader"
    }

    Rectangle {
        id: track

        anchors.centerIn: parent
        border.color: "#2a2621"
        border.width: 1
        color: "#0f0e0d"
        height: 8
        radius: 4
        width: parent.width

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 1
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: root.leftColor
            opacity: 0.55
            radius: 4
            width: parent.width / 2
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 1
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: root.rightColor
            opacity: 0.55
            radius: 4
            width: parent.width / 2
        }
    }

    Rectangle {
        id: handle

        anchors.verticalCenter: parent.verticalCenter
        border.color: "#453f37"
        border.width: 1
        color: "#1d1b18"
        height: 22
        radius: 3
        width: 30
        x: 1 + (1 - root.position) * (parent.width - width - 2)

        Rectangle {
            anchors.centerIn: parent
            color: Theme.paper
            height: parent.height - 8
            radius: 1
            width: 2
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: -2
        anchors.verticalCenter: parent.verticalCenter
        color: root.leftColor
        font.pixelSize: 8
        opacity: 0.7
        text: "◀"
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: -2
        anchors.verticalCenter: parent.verticalCenter
        color: root.rightColor
        font.pixelSize: 8
        opacity: 0.7
        text: "▶"
    }

    MouseArea {
        anchors.fill: parent
        preventStealing: true

        onPressed: mouse => root.setFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed) {
                root.setFromX(mouse.x);
            }
        }
        onDoubleClicked: control.parameter = 0.5
    }

    function setFromX(px) {
        const p = 1 - Math.max(0, Math.min(width, px)) / width;
        control.parameter = Math.max(0, Math.min(1, p));
    }
}
