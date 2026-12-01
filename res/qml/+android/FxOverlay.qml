import "." as Skin
import "Effects" as Effects
import Mixxx 1.0 as Mixxx
import QtQuick 2.15
import QtQuick.Layouts 1.15
import "Theme"

// Floating phone FX Rack popup: switches cleanly between FX 1-4 without
// shifting or crushing the decks and mixer underneath.
Item {
    id: root

    property int activeUnit: 0 // 0..3 -> FX 1..4
    readonly property int unitCount: showFourUnitsControl.value > 0 ? 4 : 2

    signal closeRequested

    function openUnit(unitIndex) {
        activeUnit = Math.max(0, Math.min(unitCount - 1, unitIndex));
        visible = true;
    }

    onUnitCountChanged: {
        if (activeUnit >= unitCount) {
            activeUnit = unitCount - 1;
        }
    }

    Mixxx.ControlProxy {
        id: showFourUnitsControl

        group: "[Skin]"
        key: "show_4effectunits"
    }

    // Dimmed backdrop: tapping outside the popup closes it.
    Rectangle {
        anchors.fill: parent
        color: "#A8000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }
    }

    Rectangle {
        id: card

        anchors.centerIn: parent
        border.color: Theme.hair2
        border.width: Theme.hairline
        color: Theme.ink900
        height: Math.min(340, parent.height - 16)
        radius: Theme.radiusSheet
        width: Math.min(840, parent.width - 24)

        // Swallow touches inside the card so they don't reach the backdrop.
        MouseArea {
            anchors.fill: parent
            onPressed: mouse => mouse.accepted = true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            // Header bar: title, unit tabs, close button.
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: 8

                Rectangle {
                    color: Theme.amber
                    height: 8
                    radius: 4
                    width: 8
                }

                Text {
                    color: Theme.paper
                    font.bold: true
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    text: qsTr("FX RACK")
                }

                Rectangle {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: root.unitCount * 68 + 4
                    border.color: Theme.hair2
                    border.width: Theme.hairline
                    color: Theme.ink800
                    radius: Theme.radiusControl

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 2
                        spacing: 2

                        Repeater {
                            model: root.unitCount

                            FxUnitTab {
                                required property int index

                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                active: root.activeUnit === index
                                unitNumber: index + 1

                                onClicked: root.activeUnit = index
                            }
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Skin.Button {
                    Layout.preferredHeight: 30
                    Layout.preferredWidth: 36
                    font.pixelSize: 13
                    text: "✕"

                    onClicked: root.closeRequested()
                }
            }

            // Selected EffectUnit inside a scrollable viewport for expanded knobs.
            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                border.color: Theme.hair
                border.width: Theme.hairline
                color: Theme.ink800
                radius: Theme.radiusPanel

                Flickable {
                    id: fxScroll

                    anchors.fill: parent
                    anchors.margins: 6
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true
                    contentHeight: {
                        const item = unitRepeater.itemAt(root.activeUnit);
                        return item ? Math.max(fxScroll.height, item.implicitHeight) : fxScroll.height;
                    }
                    contentWidth: width

                    Repeater {
                        id: unitRepeater

                        model: 4

                        Effects.EffectUnit {
                            required property int index

                            unitNumber: index + 1
                            visible: index === root.activeUnit && index < root.unitCount
                            width: fxScroll.width
                            y: Math.max(0, Math.round((fxScroll.height - implicitHeight) / 2))
                        }
                    }
                }
            }
        }
    }

    component FxUnitTab: Skin.Button {
        id: tab

        required property int unitNumber
        property bool active: false

        readonly property string group: "[EffectRack1_EffectUnit" + unitNumber + "]"
        readonly property bool hasRouting: ch1Proxy.value > 0 || ch2Proxy.value > 0 || masterProxy.value > 0

        armedFilled: true
        font.pixelSize: 11
        highlight: active
        text: (hasRouting && !active ? "● " : "") + "FX " + unitNumber

        Mixxx.ControlProxy {
            id: ch1Proxy

            group: tab.group
            key: "group_[Channel1]_enable"
        }

        Mixxx.ControlProxy {
            id: ch2Proxy

            group: tab.group
            key: "group_[Channel2]_enable"
        }

        Mixxx.ControlProxy {
            id: masterProxy

            group: tab.group
            key: "group_[Master]_enable"
        }
    }
}
