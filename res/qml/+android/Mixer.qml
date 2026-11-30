import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "Theme"

Item {
    id: root

    required property var groups
    property bool show4decks: false

    implicitHeight: 132
    implicitWidth: 320
    height: implicitHeight

    Rectangle {
        anchors.fill: parent
        color: "#11141b"
        border.color: "#252b36"
        border.width: 1
    }

    RowLayout {
        id: channels
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: crossfader.top
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.topMargin: 5
        anchors.bottomMargin: 2
        spacing: 8

        ChannelStrip {
            Layout.fillHeight: true
            Layout.fillWidth: true
            accent: Theme.libraryDeck1Background
            group: root.groups[0]
            label: "1"
        }

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: "#303744"
        }

        ChannelStrip {
            Layout.fillHeight: true
            Layout.fillWidth: true
            accent: Theme.libraryDeck2Background
            group: root.groups[1]
            label: "2"
        }
    }

    Item {
        id: crossfader
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 39

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: "#252b36"
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 9
            anchors.rightMargin: 9
            spacing: 5

            AssignmentButtons {
                Layout.preferredWidth: 19
                count: root.show4decks ? 4 : 2
                side: "left"
            }

            Skin.ControlFader {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                bar.color: Theme.crossfaderBarColor
                bar.start: 0.5
                bg: Theme.imgCrossfaderBackground
                fg: Theme.imgCrossfaderHandle
                group: "[Master]"
                key: "crossfader"
                orientation: Qt.Horizontal

                handleImage {
                    height: 30
                }
            }

            AssignmentButtons {
                Layout.preferredWidth: 19
                count: root.show4decks ? 4 : 2
                side: "right"
            }
        }
    }

    component ChannelStrip: RowLayout {
        id: strip

        required property color accent
        required property string group
        required property string label
        spacing: 5

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 28
            color: "#171b23"
            radius: 5
            border.color: "#303744"

            Text {
                anchors.top: parent.top
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: strip.accent
                font.bold: true
                font.pixelSize: 9
                text: strip.label
            }

            Skin.ControlFader {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 12
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                width: 23
                bar.color: strip.accent
                bg: Theme.imgVolumeSliderBackground
                group: strip.group
                key: "volume"
                orientation: Qt.Vertical

                handleImage {
                    width: 21
                }
            }
        }

        Repeater {
            model: [
                { label: "H", key: "parameter3", status: "button_parameter3" },
                { label: "M", key: "parameter2", status: "button_parameter2" },
                { label: "L", key: "parameter1", status: "button_parameter1" }
            ]

            ColumnLayout {
                required property var modelData
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 0

                Skin.EqKnob {
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    knob.color: strip.accent
                    knob.group: "[EqualizerRack1_" + strip.group + "_Effect1]"
                    knob.key: modelData.key
                    statusKey: modelData.status
                    width: Math.min(38, parent.width)
                    height: Math.min(38, parent.width)
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    color: "#9aa4b3"
                    font.bold: true
                    font.pixelSize: 8
                    text: modelData.label
                }
            }
        }
    }

    component AssignmentButtons: GridLayout {
        required property int count
        required property string side
        columns: count > 2 ? 2 : 1
        rows: count > 2 ? 2 : count
        rowSpacing: 0
        columnSpacing: 0

        Repeater {
            model: count

            Skin.ControlButton {
                required property int index
                Layout.fillWidth: true
                Layout.fillHeight: true
                activeColor: Theme.deckActiveColor
                group: `[Channel${index + 1}]`
                key: side === "left" ? "orientation_left" : "orientation_right"
                text: `${index + 1}`
                toggleable: true
            }
        }
    }
}
