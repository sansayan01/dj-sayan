// [AI-generated text: start]
// This file was modified autonomously by an AI Agent. Human review and a real
// DJ setup test are required before committing, pushing or submitting a PR.

import ".." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls 2.12
import "../Theme"

// Touch-first jog wheel. Unlike the desktop variant it has no fixed maximum
// size: the deck gives it the whole middle area and it grows with the screen,
// which is what makes scratching usable on a phone or tablet.
Item {
    id: root

    required property string group

    implicitWidth: 160
    implicitHeight: 160

    readonly property color deckAccentColor: {
        switch (root.group) {
        case "[Channel1]": return "#00b0ff";
        case "[Channel2]": return "#ff6d00";
        case "[Channel3]": return "#00e676";
        case "[Channel4]": return "#e040fb";
        default: return Theme.accentColor;
        }
    }
    readonly property real diameter: Math.max(36, Math.min(root.width, root.height) - 4)

    Mixxx.ControlProxy {
        id: trackLoadedControl

        group: root.group
        key: "track_loaded"
    }

    Rectangle {
        id: spinner

        anchors.centerIn: parent
        color: "#101218"
        border.color: trackLoadedControl.value ? root.deckAccentColor : "#2b2f3a"
        border.width: Math.max(1.5, root.diameter * 0.012)
        height: root.diameter
        radius: width / 2
        width: root.diameter

        // A soft platter edge, drawn with two rings instead of a shader so it
        // stays cheap on phone GPUs.
        Rectangle {
            anchors.fill: parent
            anchors.margins: Math.round(spinner.height * 0.035)
            border.color: trackLoadedControl.value ? Qt.alpha(root.deckAccentColor, 0.25) : "#20242e"
            border.width: 1
            color: "transparent"
            radius: width / 2
        }

        // Outer vinyl groove
        Rectangle {
            anchors.fill: parent
            anchors.margins: Math.round(spinner.height * 0.09)
            border.color: "#22252e"
            border.width: 1
            color: "transparent"
            radius: width / 2
        }

        // Inner vinyl groove
        Rectangle {
            anchors.fill: parent
            anchors.margins: Math.round(spinner.height * 0.18)
            border.color: "#1c1f27"
            border.width: 1
            color: "transparent"
            radius: width / 2
        }

        // Spindle ring behind the BPM readout
        Rectangle {
            anchors.centerIn: parent
            color: "#0a0b0f"
            height: Math.round(spinner.height * 0.5)
            radius: width / 2
            width: Math.round(spinner.width * 0.68)
        }

        TouchSpinny {
            id: spinnyIndicator

            anchors.fill: parent
            group: root.group
            indicatorVisible: trackLoadedControl.value > 0

            indicator: Item {
                height: spinnyIndicator.height
                width: spinnyIndicator.width

                // Rotating position mark, the classic "sticker" of a record
                Rectangle {
                    color: root.deckAccentColor
                    height: spinner.height * 0.5 - Math.round(spinner.height * 0.12)
                    radius: width / 2
                    width: Math.max(2, Math.round(spinner.width * 0.018))

                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        top: parent.top
                        topMargin: Math.round(spinner.height * 0.035)
                    }
                }

                // Small dot near the rim, makes slow rotations visible
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: Math.round(spinner.height * 0.22)
                    color: Qt.alpha(root.deckAccentColor, 0.55)
                    height: 4
                    radius: 2
                    width: 4
                }
            }
        }

        Rectangle {
            id: tempoInfo

            anchors.centerIn: parent
            border.color: trackLoadedControl.value ? Qt.alpha(root.deckAccentColor, 0.45) : "#262a33"
            border.width: 1
            clip: true
            color: "#08090d"
            height: Math.round(spinner.height * 0.46)
            radius: height / 2
            width: Math.round(spinner.width * 0.64)

            Behavior on height {
                SpringAnimation {
                    damping: 0.3
                    duration: 350
                    spring: 2
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: Math.max(0, Math.round(spinner.height * 0.01))

                Label {
                    id: tempo

                    readonly property real bpm: bpmControl.value

                    anchors.horizontalCenter: parent.horizontalCenter
                    color: "#ffffff"
                    font.bold: true
                    font.pixelSize: Math.max(8, Math.round(tempoInfo.height * 0.30))
                    fontSizeMode: Text.Fit
                    horizontalAlignment: Text.AlignHCenter
                    minimumPixelSize: 6
                    text: bpm > 0 ? (bpm.toFixed(2) + " BPM") : "--.-- BPM"
                    width: Math.round(tempoInfo.width * 0.86)

                    Mixxx.ControlProxy {
                        id: bpmControl

                        group: root.group
                        key: "bpm"
                    }
                }

                Label {
                    id: pitchRatio

                    readonly property real ratio: ((rateRatioControl.value - 1) * 100)

                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.deckAccentColor
                    font.bold: true
                    font.pixelSize: Math.max(8, Math.round(tempoInfo.height * 0.22))
                    fontSizeMode: Text.Fit
                    horizontalAlignment: Text.AlignHCenter
                    minimumPixelSize: 6
                    text: ((ratio > 0) ? "+" + ratio.toFixed(2) : ratio.toFixed(2)) + "%"
                    width: Math.round(tempoInfo.width * 0.86)

                    Mixxx.ControlProxy {
                        id: rateRatioControl

                        group: root.group
                        key: "rate_ratio"
                    }
                }
            }
        }
    }
}
// [AI-generated text: end]
