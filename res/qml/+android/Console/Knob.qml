import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// Console knob, drawn like the reference hardware: a brushed bezel, a dark
// metal cap with a light pointer and a bright dot sitting on the cap edge at
// the current value. Dragging up or down turns it, a double tap restores the
// control's neutral value.
Item {
    id: root

    property color accent: "#EDE7DB"
    // Progress arc along the bezel, used by the master volume.
    property bool arc: false
    property bool interactive: true
    // Neutral value in real units (dB, factor). NaN means use resetParameter.
    property real resetValue: NaN
    property real resetParameter: 0.5
    property int size: 40
    // Extra touch area around the cap, so a 40 dp knob is still easy to grab.
    property real touchPadding: Math.max(4, Math.round(size * 0.1))

    required property string group
    required property string key

    implicitHeight: size
    implicitWidth: size

    readonly property real position: control.parameter
    readonly property real startAngle: Math.PI * 0.75
    readonly property real sweepAngle: Math.PI * 1.5
    readonly property real angle: startAngle + sweepAngle * position

    function reset() {
        if (isNaN(root.resetValue)) {
            control.parameter = root.resetParameter;
        } else {
            control.value = root.resetValue;
        }
    }

    Mixxx.ControlProxy {
        id: control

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
            function onArcChanged() {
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
            const r = Math.min(w, h) / 2 - 0.5;
            const bezelWidth = Math.max(2, w * 0.06);
            ctx.clearRect(0, 0, w, h);

            // Bezel: light metal top left, dark bottom right.
            const bezel = ctx.createLinearGradient(0, 0, w, h);
            bezel.addColorStop(0, "#4C4A46");
            bezel.addColorStop(0.55, "#242322");
            bezel.addColorStop(1, "#121212");
            ctx.beginPath();
            ctx.strokeStyle = bezel;
            ctx.lineWidth = bezelWidth;
            ctx.arc(cx, cy, r - bezelWidth / 2, 0, Math.PI * 2);
            ctx.stroke();

            // Optional value arc riding on the bezel.
            if (root.arc && root.position > 0.001) {
                ctx.beginPath();
                ctx.strokeStyle = root.accent;
                ctx.lineWidth = bezelWidth;
                ctx.lineCap = "round";
                ctx.arc(cx, cy, r - bezelWidth / 2, root.startAngle, root.angle);
                ctx.stroke();
            }

            // Cap: radial brushed metal.
            const capRadius = r - Math.max(4, w * 0.12);
            const cap = ctx.createRadialGradient(cx - capRadius * 0.4, cy - capRadius * 0.5, capRadius * 0.1, cx, cy, capRadius);
            cap.addColorStop(0, "#3E3D3B");
            cap.addColorStop(0.7, "#242322");
            cap.addColorStop(1, "#171717");
            ctx.beginPath();
            ctx.fillStyle = cap;
            ctx.arc(cx, cy, capRadius, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "#0E0E0E";
            ctx.lineWidth = 1;
            ctx.stroke();

            // Light catching the top edge of the cap.
            ctx.beginPath();
            ctx.strokeStyle = "rgba(255, 255, 255, 0.12)";
            ctx.lineWidth = Math.max(1, w * 0.03);
            ctx.arc(cx, cy, capRadius - 1, Math.PI * 1.06, Math.PI * 1.46);
            ctx.stroke();

            // Pointer.
            const inner = capRadius * 0.24;
            const outer = capRadius * 0.84;
            ctx.beginPath();
            ctx.strokeStyle = "#F4EFE6";
            ctx.lineWidth = Math.max(1.6, w * 0.045);
            ctx.lineCap = "round";
            ctx.moveTo(cx + Math.cos(root.angle) * inner, cy + Math.sin(root.angle) * inner);
            ctx.lineTo(cx + Math.cos(root.angle) * outer, cy + Math.sin(root.angle) * outer);
            ctx.stroke();

            // Dot marking the value on the cap edge.
            ctx.beginPath();
            ctx.fillStyle = root.accent;
            ctx.arc(cx + Math.cos(root.angle) * (capRadius - 0.5), cy + Math.sin(root.angle) * (capRadius - 0.5), Math.max(1.8, w * 0.05), 0, Math.PI * 2);
            ctx.fill();
        }
    }

    MouseArea {
        id: touch

        // Drag state stays here: it is reset by the press, so a half finished
        // drag never leaves a stale offset behind.
        property point pressPoint
        property real pressValue: 0

        anchors.fill: parent
        anchors.bottomMargin: -root.touchPadding
        anchors.leftMargin: -root.touchPadding
        anchors.rightMargin: -root.touchPadding
        anchors.topMargin: -root.touchPadding
        enabled: root.interactive
        preventStealing: true

        onDoubleClicked: root.reset()
        onPositionChanged: mouse => {
            if (!touch.pressed) {
                return;
            }
            const delta = (touch.pressPoint.y - mouse.y) / 150;
            control.parameter = Math.max(0, Math.min(1, touch.pressValue + delta));
        }
        onPressed: mouse => {
            touch.pressPoint = Qt.point(mouse.x, mouse.y);
            touch.pressValue = control.parameter;
        }
    }
}
