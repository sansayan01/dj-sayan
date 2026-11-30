# DJ Sayan · Design System

Version 1.0 · Android skin · composition only

This document is the contract between the mocks and the QML. If a screen needs something it does not define, the document is updated before the screen is built.

Companion files:

- `direction-sheet.html`: visual sheet for color, type, spacing, components, motion, do and don't.
- `landscape-mock.html`: the console at 911 x 411 dp, idle, playing and with a panel open.
- `mobile-mock.html`: portrait at 411 x 911 dp, deck view, library, menu sheet.
- `djsayan-plan.html`: screens, file map, phases, acceptance criteria, risks.

## 1. What this is

A redesign of how the Android Mixxx skin is composed and presented. Not a reimplementation: the audio engine, the library backend, the controller layer and every ControlObject name stay exactly as they are.

The current Android skin is a desktop console squeezed onto a phone. Controls are small, labels collide, and the layout reads as a web page opened in desktop mode. This system replaces that with a phone console: fewer controls per screen, larger targets, panels that replace each other instead of stacking.

Scope:

- Landscape is the performance view. Two decks and a mixer are visible at once, nothing scrolls.
- Portrait is the library and single deck view. One column, one thumb, no shrunken console.
- All new QML lives in the Android overlay so an upstream rebase does not fight it.

## 2. The read

Warm dark ink, one amber signal, two identical decks. The console is a piece of hardware that happens to be a screen: flat panels, hairline seams, engraved labels, values in a bold slab of a typeface.

The amber is not decoration. It is the answer to one question: what is happening right now.

Five principles, in priority order:

1. **Amber is a signal, not a palette.** If it does not report state or position, it is not amber.
2. **Composition scales, pixels do not.** At 360 dp the layout loses columns, it never shrinks type or targets.
3. **Numbers and words are different typefaces.** Ubuntu Bold for data, Open Sans for language.
4. **Panels replace, they never stack.** One deck body, one panel, one scroll region.
5. **Every control maps to a real ControlProxy.** No dead controls, no fake meters.

## 3. Color

| Token | Hex | Role |
|---|---|---|
| `ink900` | `#0B0A09` | page, console stage, waveform trough |
| `ink800` | `#141312` | deck panel, mixer panel, list surface |
| `ink700` | `#1E1C1A` | transport bar, sheet surface, pressed control |
| `hair` | `#2A2724` | 1 dp separators, sheet borders |
| `hair2` | `#3A352F` | control outline, knob body edge |
| `paper` | `#F1ECE3` | primary text, knob cap highlight |
| `muted` | `#A39B90` | secondary text, inactive labels |
| `muted2` | `#6F685F` | tertiary, uppercase hardware labels |
| `amber` | `#F2A63B` | now: playhead, active tab, playing pad, armed control |
| `onAmber` | `#0B0A09` | text and glyphs inside an amber fill |
| `clip` | `#E5484D` | clipping only, never a second accent |

Two core darks, two text tones, one accent, one semantic color. That is the budget. A third hue is a bug.

**Deck identity is position and a digit, never hue.** Deck 1 sits left, deck 2 sits right, each carries a small digit tag. Two deck colors would spend the accent budget twice and turn to mud under red stage light.

### Measured contrast

Computed with the WCAG relative luminance formula, not eyeballed.

| Pair | Ratio | Passes |
|---|---|---|
| paper on ink900 | 16.8:1 | AAA |
| paper on ink800 | 15.8:1 | AAA |
| paper on ink700 | 14.4:1 | AAA |
| muted on ink900 | 7.2:1 | AAA |
| muted on ink800 | 6.8:1 | AA |
| muted on ink700 | 6.2:1 | AA |
| amber on ink900 | 9.7:1 | AAA |
| amber on ink800 | 9.1:1 | AAA |
| ink900 on amber | 9.7:1 | AAA |
| clip on ink900 | 5.1:1 | AA |

No text pair below 4.5:1 ships. `muted2` is never used for text the user must read, only for 10 dp uppercase labels that duplicate a number.

State is never carried by color alone. A playing pad is filled, an armed button gains a 1.5 dp edge, an active tab gains a 2 dp underline, a clipped meter grows a red block.

### Texture

Texture appears once, on the platter: concentric 1 dp grooves at 8 percent paper, a 2 dp amber needle at the downbeat, and a 3 dp track position ring. Everything else is flat. No gradients on panels, no glow, no glass.

## 4. Type

Both families already ship in `res/fonts`, so the redesign adds no asset and no licence:

- `Ubuntu-B.ttf` and `OpenSans-Bold` carry numbers.
- `OpenSans-Regular` and `OpenSans-Semibold` carry words.

| Role | Family | Size | Weight | Tracking | Use |
|---|---|---|---|---|---|
| Display | Ubuntu | 34 | Bold | -0.02em | BPM, remaining time, big counts |
| Title | Open Sans | 18 | Semibold | -0.01em | track title, page title |
| Value | Ubuntu | 16 | Bold | 0 | time, key, gain, pad number |
| Label | Open Sans | 13 | Semibold | 0 | control labels, rows, tabs |
| Micro | Open Sans | 12 | Semibold | 0.04em | hardware labels, secondary rows |

Rules:

- 12 dp is the absolute floor. Nothing smaller ships, including pad captions and hardware labels.
- Figures are tabular so a running clock never jitters the row.
- Uppercase only on hardware labels: PLAY, CUE, SYNC, LOOP, FX. They are learned words, not shouting.
- Sentence case everywhere else. No all caps titles, no letter-spaced headings.
- One line, one weight. No faux bold, no text shadows.

At 130 percent system text scale the layout reflows by growing rows, not by clipping.

## 5. Space, shape, elevation

Everything is a multiple of 4: 4, 8, 12, 16, 24, 32.

| Radius | Where |
|---|---|
| 4 dp | buttons, pads, fader thumbs, knobs |
| 8 dp | panels, list cards, mini consoles |
| 12 dp | sheets, dialogs |
| 50% | platter, status dots |

Separation is a 1 dp hairline, not a shadow. Two shadows exist in the whole app: the transport bar (0 8 24, 55 percent black) and an open sheet (0 12 32, 60 percent black). Lists never use shadows; they use a hairline and 8 dp of inner padding.

Control construction is consistent: 1 dp `hair2` outline, `ink800` fill, `ink700` pressed, `paper` label, 4 dp radius. A control is a panel with a word on it, not a rounded pill.

## 6. Touch and density

| Target | Size |
|---|---|
| PLAY | 78 x 72 dp |
| CUE | 56 x 72 dp |
| SYNC, utility | 48 x 72 dp |
| Pad | 56 x 56 dp |
| Rail tab | 44 x 46 dp |
| Fader thumb | 44 x 28 dp |
| Knob | 34, 44, 52 dp |
| Library row | 64 dp |
| Sheet row | 48 dp |
| Minimum anywhere | 44 dp |

Thumb zones:

- Bottom 120 dp is the action zone. Transport, crossfader, pads and the play button live there.
- The middle band is for platters and faders, reached with a resting thumb.
- The top band is read only: waveform, deck header, titles. Nothing destructive sits within 24 dp of the top edge.

Portrait puts PLAY at the bottom, full width of its column, because the thumb comes down from above. Landscape puts PLAY at the outer edges so both hands find one without looking.

## 7. Layout

### Landscape, 911 x 411 dp

```
 40  waveform band: deck 1 | BPM | deck 2
239  stage:  395 deck | 121 mixer | 395 deck
 96  transport: PLAY CUE SYNC        crossfader        SYNC CUE PLAY
```

Deck internals, 395 x 239:

```
 36  header: tag, title, key, remaining time
203  body: 52 rail + platter 225 + 44 pitch
```

Rail: five tabs at 44 dp with 3 dp gaps inside 52 dp, so 5 x 44 + 4 x 3 + 8 padding = 240, one dp of slack.

Crossfader is 262 dp and centred on the canvas, not inside the mixer column, so it stays under the same thumb at every width.

### The formula

```
deckWidth    = (canvasWidth - mixerWidth) / 2
mixerWidth   = 121 (landscape), 108 (narrow)
railWidth    = 52 (landscape), 44 (narrow)
platter      = min(bodyHeight, bodyWidth - rail - pitch)
waveBand     = 40, 44 at 600 dp and wider
transport    = 96, 88 at 360 dp
```

Sizes come from the dp scale in `Theme.qml`. No hardcoded pixel values in a component, no magic numbers at call sites.

| Canvas | Deck | Mixer | Rail | Platter | Wave | Transport |
|---|---|---|---|---|---|---|
| 360 x 740 | 126 | 108 | 44 | 118 | 36 | 88 |
| 411 x 911 | 395 | 121 | 52 | 225 | 40 | 96 |
| 480 x 850 | 186 | 108 | 44 | 152 | 40 | 96 |
| 600 x 960 | 246 | 108 | 44 | 190 | 44 | 96 |

### Portrait, 411 x 911 dp

```
 28  status
 56  nav: back, title, menu
 64  waveform, elapsed and total on one line
 34  deck header
302  platter and pitch
  -  pads, 2 rows of 4 at 56 dp
  -  transport: PLAY 1fr, CUE 64, SYNC 64
  -  crossfader
  -  two channel strips with volume and cue
```

Portrait never compresses the console. It shows one deck, one platter and the pads, and the library is a page, not a panel.

### Reflow rules

- Below 360 dp the still frame stays single column and the now bar shrinks to 56 dp.
- 360 to 480 dp keeps identical component sizes, only columns change.
- 600 dp and wider is still the phone composition, just with more air. No tablet two pane layout in v1.
- Nothing scrolls in landscape. Only lists scroll in portrait.

## 8. Components

### Transport buttons

`Button.qml` becomes a three variant component: solid amber (play, primary), outlined (cue, sync, loop), ghost (utility). Label 12 dp uppercase, glyph 20 dp, pressed state drops to `ink700` with no scale change.

Armed state is a 1.5 dp amber border plus an amber label, never a second fill. Only one primary per screen.

### Pads

56 x 56, 8 dp gap, radius 4, number 16 dp Ubuntu with the name at 10.5 dp under it. Four states:

| State | Fill | Border | Text |
|---|---|---|---|
| Empty | ink800 | hair | muted2 |
| Loaded | ink800 + 4 dp amber dot | hair2 | paper |
| Playing | amber | amber | onAmber |
| Disabled | ink800 at 40 percent | hair | muted2 at 50 percent |

A pad lights on touch, before audio confirms. At 128 BPM a beat is 469 ms, so deferred feedback already feels broken.

### Faders

Track 6 dp wide, `hair` border, `ink900` trough. Fill is amber below the thumb for channel and master, 2 dp amber centre mark for pitch and crossfader. Thumb 44 x 28, radius 4, `hair2` outline, 2 dp `paper` centre line.

Pitch shows a numeric value beside it at 16 dp Ubuntu. Double tap resets to zero.

### Knobs

34, 44 and 52 dp diameter, 270 degree sweep from 7:30 to 4:30, 2 dp amber arc from the minimum to the current value, `paper` indicator line, `hair2` body edge. Bypassed knobs drop the arc and dim to 40 percent. No endless rotary; the value is absolute.

### Deck header

36 dp: digit tag, title, key chip, remaining time. Tap the title to open the load sheet. The header survives every panel change; only the body swaps.

### Tab rail

Five tabs: DECK, CUE, LOOP, EQ, FX. 44 dp square-ish targets, key at 12 dp Ubuntu, name at 9 dp uppercase. Active tab is an `ink700` fill with an amber key and `paper` name. Never an amber block: a solid amber rail would read as a play state.

### Waveform band

40 dp. Played audio amber, upcoming audio `muted2` at 45 percent, cue markers as 2 dp paper lines with a small index digit, loop region as a 2 dp amber bracket, and a 2 dp amber playhead. The centre cell carries BPM at 34 dp Ubuntu. The band is shared and split at the centre, one strip per deck.

### Mixer

Landscape: 121 dp column, two channel strips (3 EQ knobs, gain, volume fader, cue), then meters, then master and headphone at the bottom. Portrait: two cards under the transport with volume and cue only; the full EQ lives in the deck rail.

### Meter

10 dp tall segments, amber to 80 percent, `clip` for the last two. No gradient and no peak hold animation. Clipping latches for 800 ms and then decays, because a flashing red block would be a loop.

### Library

Search field 48 dp, category tabs 44 dp with an amber underline, rows 64 dp: title 14, artist 11.5, BPM and key right aligned in Ubuntu. The playing row is marked by an amber dot, never a background tint. Now bar 64 dp, fixed. LOAD is the only floating control in the app, 56 dp, bottom right, above the now bar.

### Sheets

300 dp wide from the edge, 48 dp rows, grouped by job, one level deep. Scrim 62 percent black. Dismiss by X, scrim, or back. Drag to dismiss is supported but never required.

### Dialogs

Only three exist: analyse library, unsaved recording, and a destructive clear confirmation. 12 dp radius, title 18, body 13, two actions, the destructive one on the right in `clip`, never amber.

## 9. States

| State | Rule |
|---|---|
| Empty | One sentence, one action, no illustration. Example: `No tracks yet. Add a folder to start.` |
| Loading | Determinate bar when progress exists, 3 dot pulse only for unknown waits, both stop when done. |
| Error | Say what failed and what to do next, in that order. No error codes in the primary line. |
| Offline | Engine not ready shows a disabled console with a single line, not a spinner over dead controls. |
| Disabled | 40 percent, no shadow, no hover. Never hide a control that will exist later. |
| Pressed | Fill moves to `ink700`, label stays put, no scale. |
| Armed | 1.5 dp amber border, amber label. |
| Playing | Amber fill on the pad, amber label on the tab, amber ring on the platter. |

## 10. Motion

Scroll shows change, rolling is decoration. When the two conflict, the scroll wins. Nothing loops unless it reports real audio position.

| Token | Duration | Use |
|---|---|---|
| instant | 0 ms | every control state change |
| fade | 90 ms | tab content swap |
| sheet | 160 ms | panel and sheet enter |
| ceiling | 240 ms | nothing animates longer |

Easing is OutCubic only. The platter turns only while audio plays and freezes on pause. The waveform playhead is driven by playback position, not by a timer. Spinners become determinate bars wherever progress is knowable.

No pulsing, no breathing, no shimmer, no looping highlight. A blinking control in a dark booth is a false alarm.

## 11. Accessibility

- Contrast: every text pair at 4.5:1 or better, measured in section 3.
- Targets: 44 dp minimum, 48 dp for anything repeated, 56 dp for pads.
- Text scale: 130 percent supported, rows grow, labels never clip.
- Focus: visible 2 dp amber ring on hardware keyboards and accessibility switch control.
- Names: every control exposes an accessible name that includes the deck, `Deck 1 play`, `Deck 2 cue`, `Pad 3 vocal`.
- Haptics: light on play, cue, pad and beat actions, none on scrolling or tab changes.
- Color is never the only state signal; every amber state also changes fill, border or shape.
- Motion respects the system reduce motion setting: durations drop to 0, transforms are removed, opacity is kept.

## 12. Implementation map

| File | Change | Responsibility |
|---|---|---|
| `res/qml/Theme/Theme.qml` | rewrite | tokens, dp(), type roles, 8 colors |
| `res/qml/+android/Console.qml` | new | wave band, stage grid, transport slot, panel host |
| `res/qml/+android/TransportBar.qml` | new | play, cue, sync, crossfader, armed states |
| `res/qml/+android/DeckTabRail.qml` | new | five tabs, active state, accessible names |
| `res/qml/+android/PadGrid.qml` | new | 8 pads, 4 states, hotcue bindings |
| `res/qml/+android/Sheet.qml` | new | scrim, slide, dismiss, focus trap |
| `res/qml/+android/MenuSheet.qml` | new | grouped rows, one level |
| `res/qml/+android/LibraryPage.qml` | new | search, tabs, rows, now bar, load |
| `res/qml/+android/Deck.qml` | edit | header, rail, panel host, platter sizing |
| `res/qml/+android/Mixer.qml` | edit | strip (portrait) and column (landscape) modes |
| `res/qml/+android/MainWindow.qml` | edit | orientation routing, overlay stack |
| `res/qml/+android/Library.qml` | edit | keep model and search, replace delegate and chrome |

Token names are stable and spelled once in Theme: `Theme.color.amber`, `Theme.color.ink800`, `Theme.type.display`, `Theme.space.s4`, `Theme.radius.panel`, `Theme.dp(12)`.

Binding rules:

- ControlProxy groups and keys are copied from the current skin, never renamed. `[Channel1], play`, `[Channel1], hotcue_1_activate`, `[Channel1], loop_enabled`, `[Channel1], filterLowKill` and their neighbours stay byte for byte.
- No new C++ and no new ControlObject. If a control cannot bind to an existing object, it does not ship.
- Layout values come from Theme. A component that hardcodes a pixel is rejected in review.

## 13. Decision log

| Decision | Choice | Why |
|---|---|---|
| Accent count | one amber plus one semantic red | A second accent spends the signal and muddies deck identity. |
| Deck identity | position and digit tag | Hue would imply a state that does not exist. |
| Deck panels | replace the body | Stacking a second row would break the 411 dp height budget. |
| Platter | always on the DECK panel | It is the physical anchor of the app, hiding it costs orientation. |
| Waveform | one shared band | Saves 40 dp and keeps both tracks comparable at a glance. |
| Volume | separate master and headphone | Merging them is a mixing bug waiting to happen. |
| Numbers typeface | Ubuntu Bold | Tabular by default and already bundled, no new licence. |
| Portrait | a real single deck screen | A rotate hint is a nag, and the library is genuinely useful in one hand. |
| Motion ceiling | 240 ms | Anything longer is felt as lag at performance tempo. |

## 14. Non-goals

- Not a visual clone of djay, edjing or rekordbox. Reference only for information hierarchy.
- No tablet two pane layout in v1.
- No theming or user color picker.
- No light mode. The app is used in the dark, and a light console loses the waveform contrast.
- No animated backgrounds, no album art gradients on the console.
- No new engine features, no stem separation UI beyond what the engine already exposes.

## 15. Delivery gate

PASS requires all of the following, checked on 360, 411 and 600 dp:

- [ ] Ten rules from `direction-sheet.html` hold on every screen.
- [ ] No text below 12 dp, no target below 44 dp.
- [ ] Every amber element reports state or position.
- [ ] Contrast table re-measured on device, no pair below 4.5:1.
- [ ] Nothing loops while idle; platter stops on pause.
- [ ] Landscape fits 411 dp visible height with no overlap and no clipping.
- [ ] Portrait loads a track in three taps from cold start.
- [ ] ControlProxy names unchanged, verified by diff against the current skin.
- [ ] Empty, loading, error and offline states reachable.
- [ ] 60 fps with both decks playing on the reference device.

Current status: design PASS, implementation pending phases 1 to 5 in `djsayan-plan.html`.
