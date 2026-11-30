import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// One hot cue pad: the number while empty, the cue time once it is set.
Item {
    id: root

    required property string group
    required property int hotcue
    property color accentColor: "#00DEFF"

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
        border.color: root.accentColor
        border.width: 2
        color: root.isSet ? root.accentColor : (mouse.pressed ? "#2A2A2A" : "#0E0E0E")
        radius: 3

        Text {
            anchors.centerIn: parent
            color: root.isSet ? "#080808" : root.accentColor
            font.bold: true
            font.family: Theme.fontFamily
            font.pixelSize: root.isSet ? 9 : 11
            text: root.isSet ? root.cueText() : root.hotcue
            width: parent.width - 4
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideNone
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        onClicked: {
            // Pulse the trigger: setParameter() never toggles a push button,
            // so the key has to be released again by hand.
            if (enabledControl.value > 0) {
                activateControl.parameter = 1;
                activateControl.parameter = 0;
            } else {
                setControl.parameter = 1;
                setControl.parameter = 0;
            }
        }
        onPressAndHold: {
            clearControl.parameter = 1;
            clearControl.parameter = 0;
        }
    }
}
