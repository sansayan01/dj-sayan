import ".." as Skin
import "../Theme"

Skin.ControlButton {
    id: root

    property bool minimized: false

    activeColor: Theme.amberInk
    key: "cue_default"
    armedFilled: true
    text: "CUE"
    font.bold: true
}
