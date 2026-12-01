import Mixxx 1.0 as Mixxx
import QtQuick 2.15
import "../Theme"

// Jog wheel of the reference console: a ring of rubber bumps around a black
// vinyl that turns while the deck plays, with the tempo hub in the middle.
Item {
    id: root

    property color accent: "#00DEFF"
    property string bpmText: "--"
    property bool loaded: false
    property bool spinning: false
    property real angle: 0
    required property string group

    readonly property real rpm: vinylSpeedTypeControl.value > 0
        ? vinylSpeedTypeControl.value : 33.33
    readonly property real rps: Math.PI * rpm / 60.0
    readonly property real frameRate: sampleRateControl.value
    readonly property bool positionDataValid: root.loaded &&
        spinnyPosition.valid &&
        isFinite(samplesControl.value) && samplesControl.value > 0 &&
        isFinite(sampleRateControl.value) && sampleRateControl.value > 0
    readonly property real totalFrames: samplesControl.value / 2
    readonly property real positionSeconds: positionDataValid
        ? spinnyPosition.playPosition * totalFrames / sampleRateControl.value : 0
    readonly property real rotationFactor: (rps / Math.PI) * positionSeconds % 1

    implicitHeight: 200
    implicitWidth: 200

    Mixxx.ControlProxy {
        id: samplesControl

        group: root.group
        key: "track_samples"
    }

    Mixxx.ControlProxy {
        id: sampleRateControl

        group: root.group
        key: "track_samplerate"
    }

    Mixxx.ControlProxy {
        id: vinylSpeedTypeControl

        group: root.group
        key: "vinylcontrol_speed_type"
    }

    Mixxx.SpinnyPosition {
        id: spinnyPosition

        group: root.group
        visible: root.visible && root.loaded
    }

    Mixxx.ControlProxy {
        id: scratchEnableControl

        group: root.group
        key: "scratch_position_enable"
        value: scratchHandler.active
    }

    Mixxx.ControlProxy {
        id: scratchPositionControl

        group: root.group
        key: "scratch_position"
    }

    Canvas {
        id: ring

        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            const w = width;
            const h = height;
            const cx = w / 2;
            const cy = h / 2;
            const r = Math.min(w, h) / 2;
            ctx.clearRect(0, 0, w, h);

            // Rubber body.
            ctx.beginPath();
            ctx.fillStyle = "#1B1B1B";
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "#0A0A0A";
            ctx.lineWidth = 2;
            ctx.stroke();

            // Bumps around the rim.
            const bumps = 30;
            const bumpR = r * 0.085;
            const ringR = r - bumpR * 1.15;
            for (let i = 0; i < bumps; i++) {
                const a = (i / bumps) * Math.PI * 2;
                const bx = cx + Math.cos(a) * ringR;
                const by = cy + Math.sin(a) * ringR;
                const grad = ctx.createRadialGradient(bx - bumpR * 0.3, by - bumpR * 0.4, bumpR * 0.1, bx, by, bumpR);
                grad.addColorStop(0, "#3A3A3A");
                grad.addColorStop(0.7, "#222222");
                grad.addColorStop(1, "#141414");
                ctx.beginPath();
                ctx.fillStyle = grad;
                ctx.arc(bx, by, bumpR, 0, Math.PI * 2);
                ctx.fill();
            }

            // Inner rim.
            ctx.beginPath();
            ctx.fillStyle = "#090909";
            ctx.arc(cx, cy, ringR - bumpR * 1.25, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "#3A3A3A";
            ctx.lineWidth = 1.5;
            ctx.stroke();
        }
    }

    // Vinyl grooves, turning with the record.
    Item {
        id: vinyl

        anchors.centerIn: parent
        height: parent.height * 0.76
        rotation: root.positionDataValid ? 360 * root.rotationFactor : root.angle
        width: height

        Canvas {
            anchors.fill: parent

            onPaint: {
                const ctx = getContext("2d");
                const w = width;
                const h = height;
                const cx = w / 2;
                const cy = h / 2;
                const r = Math.min(w, h) / 2;
                ctx.clearRect(0, 0, w, h);

                ctx.beginPath();
                ctx.fillStyle = "#070707";
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.fill();

                for (let g = 1; g < 26; g++) {
                    const gr = r * (0.34 + (g / 26) * 0.64);
                    ctx.beginPath();
                    ctx.strokeStyle = g % 2 === 0 ? "#131313" : "#0D0D0D";
                    ctx.lineWidth = 1;
                    ctx.arc(cx, cy, gr, 0, Math.PI * 2);
                    ctx.stroke();
                }

                // Two soft sheens so the turn reads on screen.
                for (let s = 0; s < 2; s++) {
                    const start = s * Math.PI + 0.25;
                    ctx.beginPath();
                    ctx.strokeStyle = "rgba(255,255,255,0.05)";
                    ctx.lineWidth = r * 0.10;
                    ctx.arc(cx, cy, r * 0.72, start, start + 0.55);
                    ctx.stroke();
                }

                // Centre label.
                ctx.beginPath();
                ctx.fillStyle = "#000000";
                ctx.arc(cx, cy, r * 0.46, 0, Math.PI * 2);
                ctx.fill();
                ctx.strokeStyle = "#262626";
                ctx.lineWidth = 1.5;
                ctx.stroke();
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 3
            color: root.loaded ? root.accent : "#333333"
            height: parent.height * 0.13
            radius: 1
            width: 2
        }
    }

    // Tempo hub.
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -9
        color: Theme.paper
        font.bold: true
        font.family: Theme.fontFamily
        font.pixelSize: Math.max(16, root.height * 0.10)
        text: root.bpmText
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 12
        color: "#B9B9B9"
        font.family: Theme.fontFamily
        font.pixelSize: Math.max(9, root.height * 0.05)
        text: qsTr("BPM")
    }

    // Phase line across the hub.
    Rectangle {
        anchors.centerIn: parent
        height: 1
        width: root.width * 0.28

        gradient: Gradient {
            GradientStop {
                color: "#3B6BFF"
                position: 0
            }

            GradientStop {
                color: "#FF3BD0"
                position: 1
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: parent.height * 0.42
        color: "#DADADA"
        font.family: Theme.fontFamily
        font.pixelSize: 9
        rotation: -24
        text: "+FWD"
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: parent.height * 0.42
        color: "#DADADA"
        font.family: Theme.fontFamily
        font.pixelSize: 9
        rotation: 24
        text: "-REV"
    }

    PointHandler {
        id: scratchHandler

        property real lastAngle: 0

        function getAngle(position) {
            return Math.atan2(position.y - root.height / 2, position.x - root.width / 2);
        }

        acceptedButtons: Qt.LeftButton
        enabled: root.visible && root.loaded && isFinite(root.frameRate) && root.frameRate > 0

        onActiveChanged: {
            if (scratchHandler.active) {
                scratchPositionControl.value = 0.0;
                scratchHandler.lastAngle = scratchHandler.getAngle(scratchHandler.point.position);
            } else {
                scratchPositionControl.value = 0.0;
            }
        }

        onPointChanged: {
            if (!scratchHandler.active) {
                return;
            }
            const position = scratchHandler.point.position;
            const currentAngle = scratchHandler.getAngle(position);
            let delta = currentAngle - scratchHandler.lastAngle;
            const radius = Math.hypot(position.x - root.width / 2, position.y - root.height / 2);
            const grip = Math.min(1, radius / (Math.min(root.width, root.height) / 6));

            // Normalize to [-π, π] to handle atan2 boundary crossing.
            while (delta > Math.PI) delta -= 2 * Math.PI;
            while (delta < -Math.PI) delta += 2 * Math.PI;

            scratchHandler.lastAngle = currentAngle;
            scratchPositionControl.value += grip * delta * root.frameRate / root.rps;
        }
    }
}
