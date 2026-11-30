import QtQuick
import "../Theme"

// One library row: flat ink, a hairline under it, and a raised fill while
// the row is the one a load target will take.
Rectangle {
    id: root

    Drag.dragType: Drag.None
    anchors.fill: parent
    color: selected ? Theme.hair2 : "transparent"

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        color: Theme.hair
        height: Theme.hairline
    }
}
