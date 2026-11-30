import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Round transport key of the reference skin: a dark disc inside a coloured
// ring, with a play/pause glyph and its label.
Rectangle {
    id: root

    property color activeRingColor: Theme.amber
    property string label: ""
    property int labelSize: 9
    property bool momentary: false
    property color ringColor: Theme.hair2
    property bool toggle: false
    required property string group
    required property string key

    readonly property bool on: control.parameter > 0

    border.color: root.on ? root.activeRingColor : root.ringColor
    border.width: 2
    color: root.on ? "#241f19" : "#161412"
    radius: width / 2

    Mixxx.ControlProxy {
        id: control

        group: root.group
        key: root.key
    }

    Column {
        anchors.centerIn: parent
        spacing: 3

        Canvas {
            id: glyph

            anchors.horizontalCenter: parent.horizontalCenter
            height: 14
            width: 14

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = root.on ? "#F2A63B" : "#F1ECE3";
                if (root.on) {
                    ctx.fillRect(2, 1, 4, 12);
                    ctx.fillRect(8, 1, 4, 12);
                } else {
                    ctx.beginPath();
                    ctx.moveTo(3, 1);
                    ctx.lineTo(13, 7);
                    ctx.lineTo(3, 13);
                    ctx.closePath();
                    ctx.fill();
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.on ? Theme.amber : Theme.paper
            font.bold: true
            font.family: Theme.fontFamily
            font.letterSpacing: 1
            font.pixelSize: root.labelSize
            text: root.label
        }
    }

    MouseArea {
        anchors.fill: parent

        onClicked: {
            // A latching push button is not toggled by setParameter(), so the
            // new state is derived from the current one.
            // Read the control itself: the `on` property is a binding and can
            // still hold the previous state inside this handler.
            if (!root.momentary) {
                control.parameter = control.parameter > 0 ? 0 : 1;
            }
        }
        onPressed: {
            if (root.momentary) {
                control.parameter = 1;
            }
        }
        onReleased: {
            if (root.momentary) {
                control.parameter = 0;
            }
        }
    }

    Connections {
        target: root

        function onOnChanged() {
            glyph.requestPaint();
        }
    }
}
