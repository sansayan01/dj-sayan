import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// One hot cue pad: the number while empty, the cue time once it is set.
Item {
    id: root

    required property string group
    required property int hotcue
    property color accentColor: "#00DEFF"
    property bool clearMode: false

    implicitHeight: 28
    implicitWidth: 24

    readonly property bool isSet: enabledControl.value > 0
    // The position control publishes engine samples, not seconds.
    readonly property real seconds: {
        const rate = samplerateControl.value > 0 ? samplerateControl.value : 44100;
        const pos = positionControl.value;
        return pos > 0 ? pos / rate : 0;
    }

    Mixxx.ControlProxy {
        id: enabledControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_enabled"
    }

    Mixxx.ControlProxy {
        id: samplerateControl

        group: root.group
        key: "track_samplerate"
    }

    Mixxx.ControlProxy {
        id: positionControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_position"
    }

    Mixxx.ControlProxy {
        id: activateControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_activate"
    }

    Mixxx.ControlProxy {
        id: previewControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_activate_preview"
    }

    Mixxx.ControlProxy {
        id: setControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_set"
    }

    Mixxx.ControlProxy {
        id: clearControl

        group: root.group
        key: "hotcue_" + root.hotcue + "_clear"
    }

    function cueText() {
        const total = Math.floor(root.seconds);
        const m = Math.floor(total / 60);
        const s = total % 60;
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    Rectangle {
        anchors.fill: parent
        border.color: root.clearMode && !root.isSet ? "#3A3A3A" : root.accentColor
        border.width: 2
        color: root.isSet ? root.accentColor : (tapHandler.pressed ? "#2A2A2A" : "#0E0E0E")
        opacity: root.clearMode && !root.isSet ? 0.45 : 1.0
        radius: 3

        Text {
            anchors.centerIn: parent
            color: root.isSet ? "#080808" : (root.clearMode ? "#6F6F6F" : root.accentColor)
            font.bold: true
            font.family: Theme.fontFamily
            font.pixelSize: root.isSet ? 11 : 12
            opacity: root.clearMode && root.isSet ? 0.45 : 1.0
            text: root.isSet ? root.cueText() : root.hotcue
            width: parent.width - 4
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideNone
        }

        Canvas {
            anchors.centerIn: parent
            height: 12
            visible: root.clearMode && root.isSet
            width: 12

            onVisibleChanged: {
                if (visible) {
                    requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = "#FFFFFF";
                ctx.lineWidth = 2.2;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(2, 2);
                ctx.lineTo(10, 10);
                ctx.moveTo(10, 2);
                ctx.lineTo(2, 10);
                ctx.stroke();
            }
        }
    }

    Timer {
        id: holdTimer

        interval: 100

        onTriggered: {
            tapHandler.longPressedFlag = true;
            if (root.clearMode) {
                if (enabledControl.value > 0) {
                    clearControl.parameter = 1;
                    clearControl.parameter = 0;
                }
                return;
            }
            // Hold a set hotcue to play it while held; releasing stops and
            // returns to the cue point, like a preview button.
            if (enabledControl.value > 0) {
                previewControl.parameter = 1;
            }
        }
    }

    TapHandler {
        id: tapHandler

        property bool longPressedFlag: false

        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.ReleaseWithinBounds

        onPressedChanged: {
            if (tapHandler.pressed) {
                longPressedFlag = false;
                holdTimer.start();
            } else {
                holdTimer.stop();
                if (tapHandler.longPressedFlag) {
                    if (!root.clearMode && enabledControl.value > 0) {
                        previewControl.parameter = 0;
                    }
                    // Keep the flag until onTapped so a trailing tapped()
                    // signal cannot re-trigger the cue after a hold.
                }
            }
        }
        onTapped: {
            if (longPressedFlag) {
                longPressedFlag = false;
                return;
            }
            // Pulse the trigger: setParameter() never toggles a push button,
            // so the key has to be released again by hand.
            if (root.clearMode) {
                if (enabledControl.value > 0) {
                    clearControl.parameter = 1;
                    clearControl.parameter = 0;
                }
                return;
            }
            if (enabledControl.value > 0) {
                activateControl.parameter = 1;
                activateControl.parameter = 0;
            } else {
                setControl.parameter = 1;
                setControl.parameter = 0;
            }
        }
    }
}
