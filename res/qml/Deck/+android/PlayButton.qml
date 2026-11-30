import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Shapes
import QtQuick.Controls 2.12
import ".." as Skin
import "../Theme"

// PLAY. The one filled control on the deck: amber while the deck runs,
// ink with a paper triangle while it waits, muted when nothing is loaded.
Skin.ControlButton {
    id: root

    property bool minimized: false

    key: "play"
    toggleable: trackLoadedControl.value == 1
    armedFilled: true

    contentItem: Item {
        id: content

        anchors.fill: parent

        Column {
            anchors.centerIn: parent
            spacing: root.minimized ? 0 : 5

            // Fixed box so the triangle stays centred over the label.
            Item {
                height: 24
                width: Math.max(22, playLabel.implicitWidth)

                Shape {
                    anchors.centerIn: parent
                    antialiasing: true
                    height: 24
                    layer.enabled: true
                    layer.samples: 4
                    width: 22

                    ShapePath {
                        capStyle: ShapePath.RoundCap
                        fillColor: root.highlight ? Theme.amberInk : (trackLoadedControl.value > 0 ? Theme.paper : Theme.muted2)
                        fillRule: ShapePath.WindingFill
                        startX: 1
                        startY: 1
                        strokeColor: "transparent"

                        PathLine {
                            x: 20
                            y: 12
                        }
                        PathLine {
                            x: 1
                            y: 23
                        }
                        PathLine {
                            x: 1
                            y: 1
                        }
                    }
                }
            }

            Text {
                id: playLabel

                color: root.highlight ? Theme.amberInk : (trackLoadedControl.value > 0 ? Theme.paper : Theme.muted2)
                font.bold: true
                font.capitalization: Font.AllUppercase
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontMicro
                text: qsTr("Play")
                visible: !root.minimized
            }
        }
    }

    Mixxx.ControlProxy {
        id: trackLoadedControl

        group: root.group
        key: "track_loaded"
    }
}
