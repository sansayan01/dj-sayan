import Mixxx 1.0 as Mixxx
import QtQuick.Shapes
import QtQuick 2.12
import ".." as Skin
import "." as DeckComponent
import "../Theme"

// Deck tools: reverse, pad page and eject. One hairline row, no deck hue.
Item {
    id: root

    property color buttonColor: trackLoadedControl.value > 0 ? Theme.paper : Theme.muted2
    required property string group
    property var deck: null

    Mixxx.ControlProxy {
        id: trackLoadedControl

        group: root.group
        key: "track_loaded"
    }

    // Reverse
    Skin.ControlButton {
        id: reverseButton

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        activeColor: Theme.amberInk
        armedFilled: true
        group: root.group
        implicitHeight: 24
        implicitWidth: 24
        key: "reverse"

        contentItem: Shape {
            anchors.fill: parent
            antialiasing: true
            layer.enabled: true
            layer.samples: 4

            ShapePath {
                fillColor: reverseButton.highlight ? Theme.amberInk : root.buttonColor
                startX: 5
                startY: 11
                strokeColor: "transparent"

                PathLine {
                    x: 19
                    y: 5
                }
                PathLine {
                    x: 19
                    y: 17
                }
                PathLine {
                    x: 5
                    y: 11
                }
            }
        }
    }

    // Beatgrid corrections
    Skin.Button {
        id: beatgridButton

        readonly property bool compact: padSwitcher.visible

        anchors.right: ejectButton.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        enabled: trackLoadedControl.value > 0
        font.pixelSize: Theme.fontMicro
        implicitHeight: 24
        implicitWidth: 56
        text: qsTr("Grid")
        visible: compact ? (root.width - padSwitcher.width) / 2 >= 56 + ejectButton.width + 12 : root.width > 165

        onClicked: beatgridPopup.open()
    }

    DeckComponent.BeatgridPopup {
        id: beatgridPopup

        group: root.group
    }

    // Pad page: hotcues and stems, or loop and in/out
    Row {
        id: padSwitcher

        anchors.centerIn: parent
        spacing: 4
        visible: root.deck ? root.deck.width < 520 : false

        Skin.Button {
            height: 24
            highlight: root.deck && root.deck.mobilePadView === 0
            armedFilled: true
            font.pixelSize: Theme.fontMicro
            text: qsTr("Pads")
            width: 52

            onClicked: {
                if (root.deck)
                    root.deck.mobilePadView = 0;
            }
        }

        Skin.Button {
            height: 24
            highlight: root.deck && root.deck.mobilePadView === 1
            armedFilled: true
            font.pixelSize: Theme.fontMicro
            text: qsTr("Loop")
            width: 52

            onClicked: {
                if (root.deck)
                    root.deck.mobilePadView = 1;
            }
        }
    }

    // Eject
    Skin.ControlButton {
        id: ejectButton

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        activeColor: Theme.amberInk
        armedFilled: true
        group: root.group
        implicitHeight: 24
        implicitWidth: 24
        key: "eject"

        contentItem: Item {
            anchors.fill: parent

            Shape {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 4
                antialiasing: true
                height: 9
                layer.enabled: true
                layer.samples: 4
                width: 14

                ShapePath {
                    fillColor: ejectButton.highlight ? Theme.amberInk : root.buttonColor
                    startX: 7
                    startY: 0
                    strokeColor: "transparent"

                    PathLine {
                        x: 14
                        y: 9
                    }
                    PathLine {
                        x: 0
                        y: 9
                    }
                    PathLine {
                        x: 7
                        y: 0
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                anchors.horizontalCenter: parent.horizontalCenter
                color: ejectButton.highlight ? Theme.amberInk : root.buttonColor
                height: 2
                width: 14
            }
        }
    }
}
