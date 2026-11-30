import Qt5Compat.GraphicalEffects
import QtQuick 2
import QtQuick.Controls 2
import "Theme"
import "." as Skin

// One control, one surface: ink fill, hairline edge, paper label.
// Armed (checked or highlighted) means "this is the thing that is on now".
// Filled armed controls take the amber fill; the rest take an amber edge.
AbstractButton {
    id: root

    property color activeColor: Theme.paper
    property color normalColor: Theme.buttonNormalColor
    property color pressedColor: Theme.paper
    property color backgroundColor: Theme.darkGray4
    property bool highlight: false
    // Draw the amber fill instead of just the amber edge when armed.
    property bool armedFilled: false
    // A left or right arrow, drawn as a triangle: Android renders the
    // text glyphs for these as emoji.
    property bool arrowLeft: false
    property bool arrowRight: false
    readonly property real arrowSize: Math.round(label.font.pixelSize * 0.7)
    readonly property real arrowSpace: Math.round(arrowSize * 0.85 + label.font.pixelSize * 0.35)
    readonly property bool isArmed: root.highlight || root.checked

    implicitHeight: Theme.touchMin
    implicitWidth: Math.max(52, label.implicitWidth + 16)
    opacity: root.enabled ? 1.0 : 0.4

    // Flat surface, no shadow and no glow: both cost an offscreen pass
    // per control on phone GPUs.
    background: Rectangle {
        id: backgroundImage

        anchors.fill: parent
        border.color: root.isArmed ? Theme.amber : Theme.hair2
        border.width: Theme.hairline
        color: root.isArmed ? (root.armedFilled ? Theme.amber : Theme.ink700) : (root.pressed ? Theme.ink700 : root.backgroundColor)
        radius: Theme.radiusControl
    }
    contentItem: Item {
        anchors.fill: parent

        Label {
            id: label

            anchors.fill: parent
            color: root.isArmed ? (root.armedFilled ? Theme.amberInk : root.activeColor) : (root.pressed ? root.pressedColor : root.normalColor)
            font.bold: true
            font.capitalization: Font.AllUppercase
            font.family: Theme.fontFamily
            font.pixelSize: Theme.buttonFontPixelSize
            horizontalAlignment: Text.AlignHCenter
            leftPadding: root.arrowLeft ? root.arrowSpace : 0
            rightPadding: root.arrowRight ? root.arrowSpace : 0
            text: root.text
            verticalAlignment: Text.AlignVCenter
            visible: root.text != null
        }
        Repeater {
            model: [root.arrowLeft ? -1 : 0, root.arrowRight ? 1 : 0].filter(side => side !== 0)

            Skin.Triangle {
                required property int modelData
                readonly property real textStart: label.leftPadding + (label.width - label.leftPadding - label.rightPadding - label.contentWidth) / 2

                anchors.verticalCenter: parent.verticalCenter
                color: label.color
                height: root.arrowSize
                pointsRight: modelData > 0
                width: Math.round(root.arrowSize * 0.85)
                x: label.text.length === 0 ? (root.width - width) / 2 : (modelData < 0 ? textStart - root.arrowSpace : textStart + label.contentWidth + root.arrowSpace - width)
            }
        }
        Image {
            id: image

            anchors.centerIn: parent
            asynchronous: true
            fillMode: Image.PreserveAspectFit
            height: icon.height
            source: icon.source
            visible: false
            width: icon.width
        }
        ColorOverlay {
            anchors.fill: image
            antialiasing: true
            color: label.color
            source: image
            visible: icon.source != null
        }
    }
}
