import ".." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// The platter of the phone console: dark vinyl with ticks and grooves, the
// amber label carrying the deck number, a needle tick and a thin progress ring
// around the outside, as drawn in the landscape mock.
Item {
    id: root

    property color accent: "#F2A63B"
    property string bpmText: "--"
    property real vinylAngle: 0
    required property string group

    readonly property int deckNumber: group === "[Channel2]" ? 2 : (group === "[Channel3]" ? 3 : (group === "[Channel4]" ? 4 : 1))
    readonly property bool loaded: loadedControl.value > 0

    Mixxx.ControlProxy {
        id: loadedControl

        group: root.group
        key: "track_loaded"
    }

    Mixxx.ControlProxy {
        id: positionControl

        group: root.group
        key: "playposition"
    }

    Item {
        id: platter

        anchors.centerIn: parent
        height: Math.min(parent.width, parent.height)
        width: height

        // The orange rim of the reference platter.
        Rectangle {
            anchors.centerIn: parent
            border.color: root.accent
            border.width: 3
            color: "transparent"
            height: parent.height - 2
            radius: width / 2
            width: height
        }

        Rectangle {
            anchors.centerIn: parent
            border.color: "#0b0a09"
            border.width: 4
            color: "transparent"
            height: parent.height - 12
            radius: width / 2
            width: height
        }

        Canvas {
            id: vinyl
            rotation: root.vinylAngle

            anchors.fill: parent

            onPaint: {
                const ctx = getContext("2d");
                const w = width;
                const h = height;
                ctx.clearRect(0, 0, w, h);
                const cx = w / 2;
                const cy = h / 2;
                const R = Math.min(w, h) / 2 - 6;
                const grad = ctx.createRadialGradient(cx, cy - R * 0.16, R * 0.05, cx, cy, R);
                grad.addColorStop(0, "#1a1917");
                grad.addColorStop(0.72, "#0e0d0c");
                grad.addColorStop(1, "#0e0d0c");
                ctx.fillStyle = grad;
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.fill();
                ctx.lineWidth = 1;
                ctx.strokeStyle = "#35302a";
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.stroke();
                ctx.strokeStyle = "#3a352f";
                for (let i = 0; i < 60; i++) {
                    const a = (i * 6 * Math.PI) / 180;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * (R - 1.5), cy + Math.sin(a) * (R - 1.5));
                    ctx.lineTo(cx + Math.cos(a) * (R - 5.5), cy + Math.sin(a) * (R - 5.5));
                    ctx.stroke();
                }
                for (let r = R * 0.86; r > R * 0.24; r -= 3) {
                    ctx.strokeStyle = Math.round(r / 3) % 2 === 0 ? "#1c1a18" : "#131211";
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.stroke();
                }
            }
        }

        Canvas {
            id: progressRing

            anchors.fill: parent

            onPaint: {
                const ctx = getContext("2d");
                const w = width;
                const h = height;
                ctx.clearRect(0, 0, w, h);
                if (!root.loaded) {
                    return;
                }
                const cx = w / 2;
                const cy = h / 2;
                const R = Math.min(w, h) / 2 - 3.5;
                const a = Math.max(0.0001, Math.min(1, positionControl.value));
                ctx.lineWidth = 2.5;
                ctx.strokeStyle = root.accent;
                ctx.beginPath();
                ctx.arc(cx, cy, R, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * a);
                ctx.stroke();
            }
        }

        TouchSpinny {
            id: spinny

            anchors.fill: parent
            group: root.group
            indicatorVisible: root.loaded

            indicator: Item {
                height: spinny.height
                width: spinny.width

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 2
                    color: root.accent
                    height: 12
                    radius: 1
                    width: 2
                }
            }
        }

        Rectangle {
            anchors.centerIn: parent
            color: "#0b0a09"
            height: Math.round(platter.height * 0.36) + 10
            radius: width / 2
            width: height
        }

        Rectangle {
            anchors.centerIn: parent
            border.color: "#35302a"
            border.width: 1
            color: "transparent"
            height: Math.round(platter.height * 0.36) + 12
            radius: width / 2
            width: height
        }

        Rectangle {
            id: label

            anchors.centerIn: parent
            color: "#0e0d0c"
            height: Math.round(platter.height * 0.36)
            radius: width / 2
            width: height

            Column {
                anchors.centerIn: parent
                spacing: 1

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.accent
                    font.bold: true
                    font.family: "monospace"
                    font.pixelSize: Math.round(label.height * 0.24)
                    text: root.bpmText
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.accent
                    font.letterSpacing: 1.1
                    font.pixelSize: Math.max(6, Math.round(label.height * 0.10))
                    opacity: 0.75
                    text: qsTr("BPM")
                }
            }
        }
    }

    Timer {
        interval: 60
        repeat: true
        running: root.visible && root.loaded

        onTriggered: progressRing.requestPaint()
    }

    onWidthChanged: {
        vinyl.requestPaint();
        progressRing.requestPaint();
    }
    onHeightChanged: {
        vinyl.requestPaint();
        progressRing.requestPaint();
    }
}
