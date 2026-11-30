pragma Singleton
import QtQuick 2.12

// DJ Sayan Theme, warm ink and one amber signal.
// Single source for every color, type size, spacing step and radius in the
// Android skin. Components never hardcode a hex value or a pixel size.
// Every property stays writable: main.qml copies them and skins may override.
QtObject {
    id: theme

    // ---------------------------------------------------------------------
    // Palette. Two core darks, two text tones, one accent, one semantic.
    // ---------------------------------------------------------------------
    property color ink900: "#0B0A09"
    property color ink800: "#141312"
    property color ink700: "#1E1C1A"
    property color hair: "#2A2724"
    property color hair2: "#3A352F"
    property color paper: "#F1ECE3"
    property color muted: "#A39B90"
    property color muted2: "#6F685F"
    property color amber: "#F2A63B"
    property color amberInk: "#0B0A09"
    property color clip: "#E5484D"

    // ---------------------------------------------------------------------
    // Type. Ubuntu carries numbers, Open Sans carries words.
    // Both families ship in res/fonts. 12 is the absolute floor.
    // ---------------------------------------------------------------------
    property string fontFamily: "Open Sans"
    property string fontFamilyDisplay: "Ubuntu"
    property int textFloor: 12
    property int fontDisplay: 34
    property int fontTitle: 18
    property int fontValue: 16
    property int fontLabel: 13
    property int fontMicro: 12
    property int textFontPixelSize: 14
    property int buttonFontPixelSize: 12

    // ---------------------------------------------------------------------
    // Space and shape. Every size is a multiple of four.
    // ---------------------------------------------------------------------
    property int s4: 4
    property int s8: 8
    property int s12: 12
    property int s16: 16
    property int s24: 24
    property int s32: 32
    property int radiusControl: 4
    property int radiusPanel: 8
    property int radiusSheet: 12
    property int hairline: 1
    property int touchMin: 44

    // Qt Quick units are already device independent pixels on Android,
    // so the design dp values are used as they are.
    function dp(value) {
        return value;
    }

    // ---------------------------------------------------------------------
    // Legacy tokens. Names kept so every existing component keeps working;
    // values point at the palette above. Do not add new uses of these.
    // ---------------------------------------------------------------------
    property color accentColor: amber
    property color activeColor: amber
    property color backgroundColor: ink900
    property color blue: amber
    property color bpmSliderBarColor: amber
    property color buttonActiveColor: paper
    property color buttonDisableColor: muted2
    property color buttonNormalColor: paper
    property color crossfaderBarColor: amber
    property color crossfaderOrientationColor: muted2
    property color darkGray: ink900
    property color darkGray2: ink800
    property color darkGray3: ink700
    property color darkGray4: ink800
    property color deckActiveColor: paper
    property color deckBackgroundColor: ink900
    property color deckBeatjumpBackgroundColor: ink700
    property color deckBeatjumpLabelColor: muted
    property color deckEmptyCoverArt: ink700
    property color deckInfoBarBackgroundColor: ink900
    property color deckLineColor: hair
    property color deckLoopBackgroundColor: ink700
    property color deckLoopLabelColor: muted
    property color deckTextColor: paper
    property color effectColor: amber
    property color effectUnitColor: amber
    property color embeddedBackgroundColor: "#E00B0A09"
    property color eqFxColor: amber
    property color eqHighColor: paper
    property color eqLowColor: paper
    property color eqMidColor: paper
    property color gainKnobColor: amber
    property color green: amber
    property color knobBackgroundColor: ink800
    property color libraryPanelSplitterBackground: ink900
    property color libraryPanelSplitterHandle: hair2
    property color libraryPanelSplitterHandleActive: amber
    property color lightGray: muted
    property color lightGray2: paper
    property color lightGray3: muted
    property color midGray: muted2
    property color midGray2: muted2
    property color midGray3: hair2
    property color panelSplitterBackground: backgroundColor
    property color panelSplitterHandle: midGray
    property color panelSplitterHandleActive: lightGray2
    property color pflActiveButtonColor: amber
    property color red: clip
    property color samplerColor: amber
    property color sunkenBackgroundColor: ink900
    property color textColor: paper
    property color toolbarActiveColor: amberInk
    property color toolbarBackgroundColor: ink800
    property color volumeSliderBarColor: amber
    property color warningColor: clip
    property color waveformBeatColor: hair
    property color waveformCursorColor: paper
    property color waveformMarkerDefault: paper
    property color waveformMarkerIntroOutroColor: muted
    property color waveformMarkerLabel: paper
    property color waveformMarkerLoopColor: amber
    property color waveformMarkerLoopColorDisabled: muted2
    property color waveformPostrollColor: ink700
    property color waveformPrerollColor: ink700
    property color white: paper
    property color yellow: amber

    // ---------------------------------------------------------------------
    // Bitmaps kept for the components that still use the shared SVG set.
    // ---------------------------------------------------------------------
    property string imgBpmSliderBackground: "images/slider_bpm.svg"
    property string imgButton: "images/button.svg"
    property string imgButtonPressed: "images/button_pressed.svg"
    property string imgCrossfaderBackground: "images/slider_crossfader.svg"
    property string imgCrossfaderHandle: "images/slider_handle_crossfader.svg"
    property string imgKnob: "images/knob.svg"
    property string imgKnobMini: "images/miniknob.svg"
    property string imgKnobMiniShadow: "images/miniknob_shadow.svg"
    property string imgKnobShadow: "images/knob_shadow.svg"
    property string imgMicDuckingSlider: "images/slider_micducking.svg"
    property string imgMicDuckingSliderHandle: "images/slider_handle_micducking.svg"
    property string imgPopupBackground: imgButton
    property string imgSectionBackground: "images/section.svg"
    property string imgSliderHandle: "images/slider_handle.svg"
    property string imgVolumeSliderBackground: "images/slider_volume.svg"

    // ---------------------------------------------------------------------
    // Library. Deck 1 and deck 2 share one neutral tone on purpose: they are
    // told apart by position, never by hue.
    // ---------------------------------------------------------------------
    property color libraryScrollHandle: hair2
    property color libraryScrollHandleHovered: muted
    property color libraryScrollHandlePressed: amber
    property color libraryScrollTrack: ink900
    property color libraryActionBackground: ink700
    property color libraryActionDisabledBackground: ink800
    property color libraryActionText: paper
    property color libraryActionDisabledText: muted2
    property color libraryDeck1Background: ink700
    property color libraryDeck1Pressed: hair2
    property color libraryDeck2Background: ink700
    property color libraryDeck2Pressed: hair2
    property color libraryConfirmBackground: amber
    property color librarySuccessColor: amber
    property color librarySourceBarBackground: ink900
    property color librarySourceBarBorder: hair
    property int libraryRowHeight: 64
    property color librarySourceTabBackground: ink800
    property color librarySourceTabText: muted
    property color libraryLocalTabColor: amber
    property color libraryLocalTabBackground: ink700
    property color libraryStreamingTabColor: amber
    property color libraryStreamingTabText: paper
    property color libraryStreamingTabBackground: ink700
    property color libraryKeyMatchColor: paper
    property color libraryKeyMatchBackground: ink700
    property color libraryKeyHarmonicColor: muted
    property color libraryKeyHarmonicText: muted
    property color libraryKeyHarmonicBackground: ink800
}
