import "." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "Theme"

Item {
    id: root

    required property var groups
    property bool show4decks: false
    // Landscape (phone held sideways): the mixer becomes a vertical column
    // between the two decks instead of a horizontal strip below them.
    property bool columnLayout: false

    readonly property color deck1Accent: Theme.muted
    readonly property color deck2Accent: Theme.muted

    implicitHeight: columnLayout ? 420 : 132
    implicitWidth: columnLayout ? 300 : 320
    height: implicitHeight

    Rectangle {
        anchors.fill: parent
        color: Theme.ink900
        border.color: Theme.hair
        border.width: 1
    }

    // ================= PORTRAIT: two channel strips + horizontal crossfader =================
    Item {
        id: portraitLayout

        visible: !root.columnLayout
        anchors.fill: parent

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
                accent: root.deck1Accent
                group: root.groups[0]
                label: "1"
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.hair2
            }

            ChannelStrip {
                Layout.fillHeight: true
                Layout.fillWidth: true
                accent: root.deck2Accent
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
                color: Theme.hair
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
    }

    // ================= LANDSCAPE: vertical column mixer =================
    Item {
        id: landscapeLayout

        visible: root.columnLayout
        anchors.fill: parent

        RowLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 4

            ChannelColumn {
                Layout.fillHeight: true
                Layout.fillWidth: true
                accent: root.deck1Accent
                group: root.groups[0]
                label: "1"
            }

            Item {
                id: crossfaderColumn

                Layout.fillHeight: true
                Layout.preferredWidth: 54

                Skin.ControlFader {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.bottom: label.bottom
                    anchors.topMargin: 6
                    width: 44
                    bar.color: Theme.crossfaderBarColor
                    bar.start: 0.5
                    bg: Theme.imgCrossfaderBackground
                    fg: Theme.imgCrossfaderHandle
                    group: "[Master]"
                    key: "crossfader"
                    orientation: Qt.Vertical

                    handleImage {
                        width: 40
                    }
                }

                Text {
                    id: label

                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 2
                    color: Theme.muted
                    font.bold: true
                    font.pixelSize: Theme.fontMicro
                    text: "XF"
                }
            }

            ChannelColumn {
                Layout.fillHeight: true
                Layout.fillWidth: true
                accent: root.deck2Accent
                group: root.groups[1]
                label: "2"
            }
        }
    }

    component ChannelStrip: RowLayout {
        id: strip

        required property color accent
        required property string group
        required property string label
        spacing: 5

        // Level meter: the strip's only live element, so it keeps the accent.
        Item {
            Layout.fillHeight: true
            Layout.preferredWidth: 4

            Mixxx.ControlProxy {
                id: stripMeter

                group: strip.group
                key: "VuMeter"
                updateInterval: 50
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.ink900
                radius: 2
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.amber
                height: Math.max(0, Math.min(1, stripMeter.parameter)) * parent.height
                radius: 2
                width: 3
            }
        }

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 28
            color: Theme.ink800
            radius: 5
            border.color: Theme.hair2

            Text {
                anchors.top: parent.top
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: strip.accent
                font.bold: true
                font.pixelSize: Theme.fontMicro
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
                    color: Theme.muted
                    font.bold: true
                    font.pixelSize: Theme.fontMicro
                    text: modelData.label
                }
            }
        }
    }

    // A channel column as used by the landscape mixer: EQ knobs on top,
    // thumb-sized volume fader below.
    component ChannelColumn: ColumnLayout {
        id: column

        required property color accent
        required property string group
        required property string label
        spacing: 3

        Text {
            Layout.alignment: Qt.AlignHCenter
            color: column.accent
            font.bold: true
            font.pixelSize: Theme.fontLabel
            text: column.label
        }

        // Landscape column has no width for a bar beside the fader, so the
        // level sits under the channel digit.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 4

            Mixxx.ControlProxy {
                id: columnMeter

                group: column.group
                key: "VuMeter"
                updateInterval: 50
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.ink900
                radius: 2
            }

            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.amber
                height: 3
                radius: 2
                width: Math.max(0, Math.min(1, columnMeter.parameter)) * parent.width
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: [
                    { label: "H", key: "parameter3", status: "button_parameter3" },
                    { label: "M", key: "parameter2", status: "button_parameter2" },
                    { label: "L", key: "parameter1", status: "button_parameter1" }
                ]

                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 0

                    Skin.EqKnob {
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        knob.color: column.accent
                        knob.group: "[EqualizerRack1_" + column.group + "_Effect1]"
                        knob.key: modelData.key
                        statusKey: modelData.status
                        width: Math.min(42, parent.width)
                        height: Math.min(42, parent.width)
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        color: Theme.muted
                        font.bold: true
                        font.pixelSize: Theme.fontMicro
                        text: modelData.label
                    }
                }
            }
        }

        Skin.ControlFader {
            Layout.fillHeight: true
            Layout.fillWidth: true
            Layout.minimumHeight: 80
            bar.color: column.accent
            bg: Theme.imgVolumeSliderBackground
            group: column.group
            key: "volume"
            orientation: Qt.Vertical

            handleImage {
                width: Math.max(24, parent.width * 0.8)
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
