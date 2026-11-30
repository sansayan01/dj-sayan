import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Round control of the console, drawn like the reference hardware knobs: a
// dark metal cap, a thin value arc and a small coloured dot at the top.
Item {
    id: root

    property color accent: "#E7E2D8"
    property bool arc: true
    property bool interactive: true
    required property string group
    required property string key
    property int size: 34

    implicitHeight: size
    implicitWidth: size

    readonly property real position: parameterControl.parameter

    Mixxx.ControlProxy {
        id: parameterControl

        group: root.group
        key: root.key
    }

    Canvas {
        id: face

        anchors.fill: parent

        Connections {
            target: root

            function onAccentChanged() {
                face.requestPaint();
            }
            function onPositionChanged() {
                face.requestPaint();
            }
            function onSizeChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            const w = width;
            const h = height;
            const cx = w / 2;
            const cy = h / 2;
            const r = Math.min(w, h) / 2 - 2;
            ctx.clearRect(0, 0, w, h);

            // Track ring.
            ctx.beginPath();
            ctx.strokeStyle = "#2b2b2b";
            ctx.lineWidth = 3;
            ctx.arc(cx, cy, r, Math.PI * 0.75, Math.PI * 2.25);
            ctx.stroke();

            if (root.arc && root.position > 0.001) {
                ctx.beginPath();
                ctx.strokeStyle = root.accent;
                ctx.lineWidth = 3;
                ctx.arc(cx, cy, r, Math.PI * 0.75, Math.PI * 0.75 + Math.PI * 1.5 * root.position);
                ctx.stroke();
            }

            // Cap.
            const capRadius = r - 6;
            const grad = ctx.createRadialGradient(cx - capRadius * 0.35, cy - capRadius * 0.45, capRadius * 0.1, cx, cy, capRadius);
            grad.addColorStop(0, "#3a3a3a");
            grad.addColorStop(0.75, "#232323");
            grad.addColorStop(1, "#161616");
            ctx.beginPath();
            ctx.fillStyle = grad;
            ctx.arc(cx, cy, capRadius, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "#454545";
            ctx.lineWidth = 1;
            ctx.stroke();

            // Pointer.
            const angle = Math.PI * 0.75 + Math.PI * 1.5 * root.position;
            ctx.beginPath();
            ctx.strokeStyle = "#F3EEE4";
            ctx.lineWidth = 2;
            ctx.lineCap = "round";
            ctx.moveTo(cx + Math.cos(angle) * capRadius * 0.35, cy + Math.sin(angle) * capRadius * 0.35);
            ctx.lineTo(cx + Math.cos(angle) * capRadius * 0.82, cy + Math.sin(angle) * capRadius * 0.82);
            ctx.stroke();

            // Dot on the value end of the arc.
            ctx.beginPath();
            ctx.fillStyle = root.accent;
            ctx.arc(cx + Math.cos(angle) * r, cy + Math.sin(angle) * r, 2.4, 0, Math.PI * 2);
            ctx.fill();
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        preventStealing: true

        property real startY: 0
        property real startValue: 0

        onDoubleClicked: parameterControl.parameter = 0.5
        onPressed: mouse => {
            root.startY = mouse.y;
            root.startValue = parameterControl.parameter;
        }
        onPositionChanged: mouse => {
            if (pressed) {
                parameterControl.parameter = Math.max(0, Math.min(1, root.startValue + (root.startY - mouse.y) / 110));
            }
        }
    }
}
