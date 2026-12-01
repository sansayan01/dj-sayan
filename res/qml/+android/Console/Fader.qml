import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Console fader: a 3 dp track with an amber fill and the wide metal handle of
// the landscape mock. Vertical by default, horizontal for the crossfader.
Item {
    id: root

    property color fillColor: Theme.amber
    property bool horizontal: false
    property int handleHeight: horizontal ? 22 : 16
    property int handleWidth: horizontal ? 30 : 34
    property bool mid: false
    property bool interactive: true
    required property string group
    required property string key

    readonly property real position: control.parameter

    implicitHeight: horizontal ? 44 : 120
    implicitWidth: horizontal ? 160 : 34

    Mixxx.ControlProxy {
        id: control

        group: root.group
        key: root.key
    }

    Rectangle {
        id: track

        anchors.centerIn: parent
        color: "#2a2621"
        height: root.horizontal ? 6 : parent.height - 12
        radius: 3
        width: root.horizontal ? parent.width - 12 : 3
    }

    Rectangle {
        anchors.bottom: root.horizontal ? undefined : track.bottom
        anchors.horizontalCenter: root.horizontal ? undefined : track.horizontalCenter
        anchors.left: root.horizontal ? track.left : undefined
        anchors.verticalCenter: root.horizontal ? track.verticalCenter : undefined
        color: root.fillColor
        height: root.horizontal ? 6 : Math.max(0, track.height * root.position)
        radius: 3
        width: root.horizontal ? Math.max(0, track.width * root.position) : 3
    }

    Rectangle {
        anchors.horizontalCenter: track.horizontalCenter
        anchors.verticalCenter: track.verticalCenter
        color: Theme.amber
        height: 1
        opacity: 0.45
        visible: root.mid && !root.horizontal
        width: parent.width - 12
    }

    Rectangle {
        id: handle

        readonly property real trackLength: root.horizontal ? track.width : track.height
        readonly property real handleLength: root.horizontal ? height : width

        anchors.horizontalCenter: root.horizontal ? undefined : track.horizontalCenter
        anchors.verticalCenter: root.horizontal ? track.verticalCenter : undefined
        border.color: "#3a352f"
        border.width: 1
        color: "#1d1b18"
        height: root.handleHeight
        radius: 3
        width: root.handleWidth
        x: root.horizontal ? track.x + root.position * (trackLength - width) : track.x + (track.width - width) / 2
        y: root.horizontal ? (track.y + (track.height - height) / 2) : track.y + (1 - root.position) * (trackLength - height)

        Rectangle {
            anchors.centerIn: parent
            color: Theme.paper
            height: root.horizontal ? 2 : parent.height - 8
            radius: 1
            width: root.horizontal ? parent.width - 8 : 2
        }
    }

    MouseArea {
        id: drag

        anchors.fill: parent
        enabled: root.interactive
        preventStealing: true

        onPressed: mouse => {
            root.setFromMouse(root.horizontal ? mouse.x : mouse.y);
        }
        onPositionChanged: mouse => {
            if (drag.pressed) {
                root.setFromMouse(root.horizontal ? mouse.x : mouse.y);
            }
        }
        onDoubleClicked: control.parameter = 0.5
    }

    function setFromMouse(coord) {
        const trackLength = root.horizontal ? track.width : track.height;
        const offset = root.horizontal ? (coord - track.x) : (coord - track.y);
        const clamped = Math.max(0, Math.min(trackLength, offset));
        const p = root.horizontal ? clamped / trackLength : 1 - clamped / trackLength;
        control.parameter = Math.max(0, Math.min(1, p));
    }
}
