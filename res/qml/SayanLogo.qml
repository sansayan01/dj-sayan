import "Theme"
import QtQuick

// DJ Sayan mark: a record, drawn as three rings, plus the wordmark.
// One accent only: the amber ring. The name stays paper and muted.
Item {
    id: root

    property real size: 28
    property bool showWordmark: true

    implicitHeight: root.size
    implicitWidth: root.showWordmark ? root.size + 7 + wordmark.implicitWidth : root.size

    Item {
        id: donut

        anchors.verticalCenter: parent.verticalCenter
        height: root.size
        width: root.size

        // The disc.
        Rectangle {
            anchors.fill: parent
            border.color: Theme.hair2
            border.width: 1.5
            color: Theme.ink800
            radius: width / 2
        }

        // The one accent: a thin amber groove.
        Rectangle {
            anchors.fill: parent
            anchors.margins: Math.max(3, root.size * 0.12)
            border.color: Theme.amber
            border.width: Math.max(1.5, root.size * 0.07)
            color: "transparent"
            radius: width / 2
        }

        // Label and spindle.
        Rectangle {
            anchors.centerIn: parent
            border.color: Theme.hair
            border.width: 1
            color: Theme.ink900
            height: width
            radius: width / 2
            width: root.size * 0.42

            Rectangle {
                anchors.centerIn: parent
                color: Theme.amber
                height: width
                radius: width / 2
                width: root.size * 0.13
            }
        }
    }

    Row {
        id: wordmark

        anchors.left: donut.right
        anchors.leftMargin: 7
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.size * 0.14
        visible: root.showWordmark

        Text {
            color: Theme.muted
            font.bold: true
            font.letterSpacing: root.size * 0.08
            font.pixelSize: root.size * 0.5
            text: "DJ"
        }
        Text {
            color: Theme.paper
            font.bold: true
            font.letterSpacing: root.size * 0.08
            font.pixelSize: root.size * 0.5
            text: "SAYAN"
        }
    }
}
