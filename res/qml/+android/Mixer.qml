// [AI-generated text: start]
// This file was modified autonomously by an AI Agent. Human review and a real
// DJ setup test are required before committing, pushing or submitting a PR.

import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "Theme"

// Central mixer strip of the touch layout.
//
// Two channel strips (four when 4-deck mode is on) with gain, 3-band EQ,
// channel volume, VU meters and PFL, plus the master/headphone knobs and a
// full-width crossfader at the bottom.
Item {
    id: root

    required property var groups
    property bool show4decks: false

    implicitHeight: 320
    implicitWidth: root.show4decks ? 200 : 168

    // ================= KNOB WITH LABEL =================
    component MixerKnob: Item {
        id: cell

        required property string group
        required property string key
        property string label: ""
        property color color: "#ffffff"
        property int knobSize: 30

        implicitHeight: cell.knobSize + 11
        implicitWidth: cell.knobSize

        Skin.ControlKnob {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            color: cell.color
            group: cell.group
            height: cell.knobSize
            key: cell.key
            width: cell.knobSize
        }
        Text {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: cell.color
            font.bold: true
            font.pixelSize: 7
            text: cell.label
        }
    }

    // ================= CHANNEL STRIP =================
    component ChannelStrip: Item {
        id: strip

        required property string group
        required property int number

        readonly property color accent: {
            switch (strip.number) {
            case 1: return "#00b0ff";
            case 2: return "#ff6d00";
            case 3: return "#00e676";
            default: return "#e040fb";
            }
        }
        readonly property int knobSize: root.show4decks ? 22 : (root.width < 160 ? 26 : 30)

        Layout.fillHeight: true
        Layout.fillWidth: true

        ColumnLayout {
            anchors.fill: parent
            spacing: 2

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 18
                border.color: Qt.alpha(strip.accent, 0.55)
                border.width: 1
                color: Qt.alpha(strip.accent, 0.12)
                radius: 4

                Text {
                    anchors.centerIn: parent
                    color: strip.accent
                    font.bold: true
                    font.pixelSize: 9
                    text: strip.number
                }
            }

            GridLayout {
                Layout.alignment: Qt.AlignHCenter
                columnSpacing: 1
                columns: 2
                rowSpacing: 0

                MixerKnob {
                    color: strip.accent
                    group: strip.group
                    key: "pregain"
                    knobSize: strip.knobSize
                    label: qsTr("G")
                }
                MixerKnob {
                    color: "#ffffff"
                    group: "[EqualizerRack1_" + strip.group + "_Effect1]"
                    key: "parameter3"
                    knobSize: strip.knobSize
                    label: qsTr("H")
                }
                MixerKnob {
                    color: Theme.activeColor
                    group: "[EqualizerRack1_" + strip.group + "_Effect1]"
                    key: "parameter2"
                    knobSize: strip.knobSize
                    label: qsTr("M")
                }
                MixerKnob {
                    color: Theme.accentColor
                    group: "[EqualizerRack1_" + strip.group + "_Effect1]"
                    key: "parameter1"
                    knobSize: strip.knobSize
                    label: qsTr("L")
                }
            }

            Item {
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.minimumHeight: 34

                Skin.VuMeter {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    anchors.left: parent.left
                    anchors.leftMargin: 1
                    anchors.top: parent.top
                    anchors.topMargin: 2
                    group: strip.group
                    key: "vu_meter_left"
                    width: 3
                }
                Skin.VuMeter {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    anchors.right: parent.right
                    anchors.rightMargin: 1
                    anchors.top: parent.top
                    anchors.topMargin: 2
                    group: strip.group
                    key: "vu_meter_right"
                    width: 3
                }
                Skin.ControlFader {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.top: parent.top
                    bar.color: strip.accent
                    bg: Theme.imgVolumeSliderBackground
                    group: strip.group
                    key: "volume"
                }
            }

            Skin.Button {
                Layout.fillWidth: true
                Layout.preferredHeight: root.show4decks ? 20 : 24
                font.pixelSize: 8
                highlight: pflControl.value > 0
                text: qsTr("PFL")

                onClicked: pflControl.value = pflControl.value > 0 ? 0 : 1
            }
        }

        Mixxx.ControlProxy {
            id: pflControl

            group: strip.group
            key: "pfl"
        }
    }

    Rectangle {
        anchors.fill: parent
        border.color: "#161a22"
        border.width: 1
        color: "#080a0e"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ================= CHANNEL STRIPS =================
        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 3

                Repeater {
                    model: root.show4decks ? 4 : 2

                    ChannelStrip {
                        required property int index

                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        group: root.groups[index]
                        number: index + 1
                    }
                }
            }
        }

        // ================= CROSSFADER =================
        Rectangle {
            id: crossfaderSection

            Layout.fillWidth: true
            Layout.preferredHeight: 76
            border.color: "#161a22"
            border.width: 1
            color: "#0b0d12"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    spacing: 4

                    Text {
                        color: "#7e8796"
                        font.bold: true
                        font.pixelSize: 7
                        text: qsTr("MASTER")
                    }
                    Skin.ControlKnob {
                        color: Theme.accentColor
                        group: "[Master]"
                        height: 24
                        key: "gain"
                        width: 24
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        color: "#7e8796"
                        font.bold: true
                        font.pixelSize: 7
                        text: qsTr("HEAD")
                    }
                    Skin.ControlKnob {
                        color: Theme.activeColor
                        group: "[Master]"
                        height: 24
                        key: "headMix"
                        width: 24
                    }
                }

                RowLayout {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    spacing: 3

                    GridLayout {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: root.show4decks ? 30 : 26
                        columnSpacing: 1
                        columns: root.show4decks ? 2 : 1
                        rowSpacing: 1

                        Repeater {
                            model: root.show4decks ? 4 : 2

                            Skin.ControlButton {
                                required property int index

                                Layout.preferredHeight: root.show4decks ? 14 : 18
                                Layout.preferredWidth: root.show4decks ? 14 : 24
                                Layout.minimumHeight: root.show4decks ? 14 : 18
                                Layout.minimumWidth: root.show4decks ? 14 : 24
                                activeColor: Theme.accentColor
                                font.pixelSize: 7
                                group: `[Channel${index + 1}]`
                                key: "orientation_left"
                                text: `${index + 1}`
                                toggleable: true
                            }
                        }
                    }

                    Skin.ControlFader {
                        id: crossfader

                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        bar.color: Theme.crossfaderBarColor
                        bar.start: 0.5
                        bg: Theme.imgCrossfaderBackground
                        fg: Theme.imgCrossfaderHandle
                        group: "[Master]"
                        key: "crossfader"
                        orientation: Qt.Horizontal

                        handleImage {
                            height: 32
                        }
                    }

                    GridLayout {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: root.show4decks ? 30 : 26
                        columnSpacing: 1
                        columns: root.show4decks ? 2 : 1
                        rowSpacing: 1

                        Repeater {
                            model: root.show4decks ? 4 : 2

                            Skin.ControlButton {
                                required property int index

                                Layout.preferredHeight: root.show4decks ? 14 : 18
                                Layout.preferredWidth: root.show4decks ? 14 : 24
                                Layout.minimumHeight: root.show4decks ? 14 : 18
                                Layout.minimumWidth: root.show4decks ? 14 : 24
                                activeColor: Theme.accentColor
                                font.pixelSize: 7
                                group: `[Channel${index + 1}]`
                                key: "orientation_right"
                                text: `${index + 1}`
                                toggleable: true
                            }
                        }
                    }
                }
            }
        }
    }


}
// [AI-generated text: end]
