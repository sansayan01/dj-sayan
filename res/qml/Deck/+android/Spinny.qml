import ".." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "../Theme"

// The platter of the phone console: a dark vinyl with fine grooves, the amber
// label carrying the deck number, and a needle tick that follows the audio.
Item {
    id: root

    required property string group

    implicitHeight: 200
    implicitWidth: 200

    readonly property int deckNumber: group === "[Channel2]" ? 2 : (group === "[Channel3]" ? 3 : (group === "[Channel4]" ? 4 : 1))

    Mixxx.ControlProxy {
        id: trackLoadedControl

        group: root.group
        key: "track_loaded"
    }

    Item {
        id: platter

        anchors.centerIn: parent
        height: Math.min(parent.width, parent.height)
        width: height

        Rectangle {
            anchors.fill: parent
            border.color: trackLoadedControl.value ? Theme.hair2 : "#35302a"
            border.width: 1
            color: "#0e0d0c"
            radius: width / 2

            Rectangle {
                anchors.fill: parent
                anchors.margins: Math.round(parent.width * 0.06)
                border.color: "#221f1c"
                border.width: 1
                color: "transparent"
                radius: width / 2
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: Math.round(parent.width * 0.14)
                border.color: "#221f1c"
                border.width: 1
                color: "transparent"
                radius: width / 2
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: Math.round(parent.width * 0.22)
                border.color: "#1c1a17"
                border.width: 1
                color: "transparent"
                radius: width / 2
            }
        }

        TouchSpinny {
            id: spinnyIndicator

            anchors.fill: parent
            group: root.group
            indicatorVisible: trackLoadedControl.value > 0

            indicator: Item {
                height: spinnyIndicator.height
                width: spinnyIndicator.width

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 5
                    color: Theme.amber
                    height: platter.height / 2 - 12
                    radius: 1
                    width: 2
                }
            }
        }

        Rectangle {
            id: label

            anchors.centerIn: parent
            color: Theme.amber
            height: Math.round(platter.height * 0.36)
            radius: width / 2
            width: height

            Column {
                anchors.centerIn: parent
                spacing: 1

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Theme.amberInk
                    font.bold: true
                    font.family: "monospace"
                    font.pixelSize: Math.max(12, Math.round(label.height * 0.40))
                    text: root.deckNumber
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Theme.amberInk
                    font.letterSpacing: 1
                    font.pixelSize: Math.max(6, Math.round(label.height * 0.13))
                    text: qsTr("DECK")
                }
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 2
            color: Theme.amber
            height: Math.round(platter.height * 0.045)
            width: 2
        }
    }
}
