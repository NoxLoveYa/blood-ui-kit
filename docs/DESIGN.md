# Design of the kit

What every widget and screen of `buk` looks like and how it behaves. It is the design of
[native-ui-kit](https://github.com/NoxLoveYa/native-ui-kit) 2.5.1, with the names of this kit; what differs is in section 8.
Where another file differs from this one, this one wins. How the parts are connected is in
[ARCHITECTURE.md](ARCHITECTURE.md). The gallery shows all of it.

Sizes are logical px. The smallest window is 900x600. "Narrow" is a window up to 1000 wide, "low" one up to 640 high; both
apply at 900x600.

## 1. Principles

1. **What the app shows is the colour.** Everything around it is warm neutral: no accent colour, no borders, no glow.
2. **One stage, one dock.** The thing a screen is about has the same place on every screen that shows it. Only the dock below
   changes.
3. **A click never loses work.** What can be undone is done at once, with Undo in the message. Only what can't be undone asks.
4. **The common thing is on the surface, the rare thing is one step away** (a menu or its own dock).
5. **State is said in words**, next to the name. Colour never says it alone.

## 2. Tokens

All values are in `kit/tokens.blood`: colours and sizes that depend on the window in `k.t`, the others as constants. An app
uses them and has no colour or text size of its own beside them.

| Token | Dark | Light | Use |
|---|---|---|---|
| `page` | `#171614` | `#f1eee9` | window |
| `sheet` | `#201e1c` | `#faf8f5` | dock with settings, ground of a picture |
| `tone` / `tone_2` | `#2b2926` / `#3a3733` | `#e9e5de` / `#d8d3ca` | control at rest / under the pointer |
| `lifted` / `lifted_2` | `#3a3733` / `#484540` | `#ffffff` / `#f4f1ec` | card that lies on `tone` / under the pointer |
| `ink` / `on_ink` | `#f6f3ee` / `#171614` | `#1d1b19` / `#faf8f5` | text, main button, chosen state / text on it |
| `soft` | `#bdb7af` | `#534d46` | second-level text |
| `pop` / `pop_tone` | `#2b2926` / `#3a3733` | `#ffffff` / `#f0ede8` | menus and dialogs / control on them |
| `veil` | `#0a0908` 62 % | `#28221a` 38 % | behind a dialog |

| Type | Function | Size | Weight | Tracking | Use |
|---|---|---|---|---|---|
| h1 | `h1` | 44 (narrow 38, low 36) | 600 | -3.5 % | name of the page, or of what is open |
| h2 | `h2` | 24 | 600 | -2 % | dialog, empty state |
| group | `group_title` | 19 | 600 | -2 % | group of settings on a page |
| h3 | `h3` | 17 | 600 | -1 % | dock, side group, large card |
| sub-line | in `head` | 16 | 400 | 0 | state under the h1 |
| body | `body`, `soft`, `words` | 15 (14 in small buttons and card names) | 400, 500 on controls | 0 | |
| label | `label` | 13 | 400 | 0 | lines of help, names of groups; only badges are smaller, 12 |

- Font: Hanken Grotesk (SIL OFL 1.1), embedded. Numbers that change have a fixed width.
- Radii: 8 small control, 12 button and small card, 14 menu and message, 18 large picture, sheet and dialog.
- Space: gutter 40 (narrow 32); 8 between controls, 14 between small cards, 20 between large ones.
- Shadow: only menus and dialogs. The only line around a thing is a faint inner edge on swatches (`edge`).
- Focus: a 2 px ring of `ink`, 3 px off the control, inside it in menus. It shows only after a key was used.
- Disabled is 45 % opacity on single items. The reason is in the tooltip.

**Motion.** Springs without overshoot, which land within 120 ms (`FAST`) for hover and press, 200 ms (`NORMAL`) when a page or
dialog fades in, 280 ms (`SLOW`) when a dock rises 16 px or a progress bar or a part of a meter grows. Nothing scales. With reduced motion all durations are 0 and nothing moves by itself.

## 3. Window

| Part | 1100x700 | 900x600 | Content |
|---|---|---|---|
| `bar` | 52 | 52 | name of the app, places; right: buttons of the app, window buttons 44 wide |
| `notices` | 56 each | 56 each | bands under the bar; the screen begins below them |
| `head` | 80 (96 on pages) | 64 (80) | h1 and sub-line left, actions right |
| Stage | what is left: 372 high | 312 high | the app's own |
| `side` | 264 wide, 36 off the stage | 240 wide, 24 off | settings beside the stage |
| `dock` | 196, padding 20 | 172, padding 14 | the tools of the screen |

- An app draws the bar, one screen at a time and then its dialogs. The kit owns the message, the frame with its resize edges,
  and the keys of every screen.
- The place on show has a `tone` fill and weight 600 in the bar. A place also stays marked for the screens inside it.
- On Windows the app draws the frame, and the bar is the title bar: dragging moves the window, a double click maximises, a right click
  opens the system menu. The window has a 1 px line of `tone`, which goes when it is maximised.
- **Stage screens** (`screen` with `head`, `stage`, `dock`) are about one thing. A picture with an edge keeps 12 off the head and
  the padding of the dock off the dock, as `side` does.
- **Pages** are lists and forms: `Head { page: true }`, a `filter_row` when there is one, a `page_body` that scrolls.
- A **small window** (`Look { fixed: true }` with `SMALL_WIDTH` and `SMALL_HEIGHT`) is for one task, such as an installer. It is 560x420 and has no other size: its bar has no
  places and only minimise and close, and nothing maximises it. Its dock is 96 high and has one row: a switch at the left and
  the buttons at the right, or a progress bar. Icon, h1 and one sentence stand above the dock and stay where they are when the
  words change.
- A dock is plain, or a sheet (`sheet: true`) when it has settings. `bare` gives its content the whole width.
- A head has at most one main button. The back button leads out of a task inside the screen, else to the parent. `sub_gap`
  moves the line under the title down, where its `action` needs room.
- A page of settings has two `columns`, one under the other in a narrow window.

## 4. Widgets

| Function | Size | States and rules |
|---|---|---|
| `button` | 40 high, pad 18, r 12; small 32, pad 13, r 8, text 14 | `tone`, hover `tone-2`. **Main** = `ink` fill. **Quiet** = no fill, `soft` text, hover `tone` |
| `button` with only an icon | 40 or 32 square | always a tooltip, which is its accessible name |
| `link` | in a line of text, 24 high | underlined |
| `segments` | track `tone` r 12 pad 3; items 34 high (`low`: 28) | chosen = `ink` fill, 600. For 2 to 4 short choices |
| `chips` | 32 high, r 8 | chosen = `ink` fill. One of a set, for filters. An item can have an icon (`mark`) |
| `toggle_chips` | as `chips` | each is a switch of its own. Tab goes to the one that had the focus last |
| `crumbs` | 32 high; parts at most 220 wide, chevron 14 between them | each part is a quiet small button that leads back; the last is where you are, `ink` and 600. See below |
| `switch` | 38x22, knob 16 | on = `ink` fill and knob right |
| `slider` | track 4, knob 16, hit area 28 | arrows step, Page steps 10 times as far; `both` has no fill: its middle is zero |
| `slider_row` | 36 high | name left (80, or a width of the app), value right (44) |
| `field` | 40 high (`tall`: 44, in dialogs), r 12 | hint in `soft`; the error is a line below with an icon |
| `text_box` | 3 to 12 lines, pad 10 and 14, r 12 | as `field`; grows with its text, then scrolls. See below |
| `read_text` | as high as its text | body text without a ground, to select and copy |
| `secret` | as `field` | dots, and an eye at the right that shows the text. See below |
| `key_cap` | 24 high, pad 7, r 6, label 500 | the name of one key, in a line of text or in a `key_field` |
| `key_field` | as `field` | key caps, 4 between them, and a cross at the right that empties it. See below |
| `search` | 200 wide (narrow 150) | filters while typing; Esc empties it. It stands in the head |
| `menu`, `menu_button` | 224 to 330 wide, rows 38, r 14, pad 6 | icon or picture, text, second line 13; check on the chosen row; 6 px gap instead of a line; keys that do the same at the right. Hangs from the left edge of its button, or with `align_right` from the right one; it stays in the window |
| `card` | 164x84 (narrow 144, low 74), name row 26 | hover: 7 % `ink` over the picture. **Chosen: 2 px `ink` ring, 3 px off, check icon, name 600** |
| `large_card` | 172 high (low 142), r 18; words 54 | the picture opens it, the button uses it, "..." has the rest |
| `card_grid` | 3 columns or more | only cards near the view exist |
| `mark_row` | icons 14, label | an icon and a word each, "+" between them; or icons alone. A filled mark is an icon of the app |
| `mark_pill`, `badge` | 24 high, r 12 | on a picture: marks at the lower left, the badge at the upper right. Above three marks only the icons |
| `setting` | 60 high; 36 without a line of text | title and line left, controls right, 12 between them |
| `setting_group` | title, then rows | groups stand 20 apart |
| `side_group` | title 32 high, rows 36 | groups stand 30 apart (low 14). With `on` a switch stands beside the title; its rows are disabled while that is off |
| `progress` | bar 8 high, r 4 | see below |
| `meter` | bar 16 high, r 8; `thin` 4 high, r 2; 2 between parts; legend 12 below, lines 20, swatch 10 r 3 | parts are `ink` or `Soft`, the rest is the track. See below |
| `spinner` | 16, eight dots | something at work, in the place of an icon. See below |
| `dialog` | 400 or 500 wide, pad 24, r 18, on `veil` | h2, text, content; Cancel, then main at the right, a third quiet one at the left. See below |
| `message` | 42 high, r 14, `ink` fill | 10 above the dock, 24 from the bottom on pages; above other controls an app has there (`k.toast_bottom`), beside a `side` (`k.toast_right`). Clicks pass through except on its button |
| `band` | 48 high, r 12, `tone` | icon, sentence, one action. Offline, loading, a file that could not be read |
| `empty` | centred h2, sentence, one or two buttons | says what will be here and how to get it |
| `scroll` | bar 4 wide, 6 under the pointer | what gets the focus by a key comes into view; after Tab, a move that would stop less than 48 from the edge it goes towards goes all the way there, unless that cuts the control |
| `list`, `ListRow` | rows of one height (40, or `row_height`), r 12, pad 12 | hover half of `tone`, current row `tone`, both `tone-2`; the ring inside the row. Only rows near the view exist |
| `choice_cards` | 2 to 4 columns, 200 wide or more, pad 16, r 12, 14 apart | `tone`, hover `tone-2`. Chosen: the ring of a `card` and a check beside the title |
| `pick_list` | rows 38, box 18 r 5; search 40, foot 32 | box checked = `ink` fill with a check, else `soft` at 32 % |
| `pick_button` | a `button`, at most 280 wide; its list 300, r 14, pad 10 | says what is chosen: "English, French and 3 more" |
| `colour_field` | swatches 52 high (`low`: 46), 48 to 180 wide, r 12; on several rows 40 high, r 8; its editor 264, r 14, pad 12 | hover 14 % `sheet`; open: an `ink` bar 4 high below it. See below |

**Text of several lines.** `text_box` keeps spaces and line breaks. Enter breaks the line, also in a dialog, and Tab leaves. The
cursor stays in view while typing, and only whole lines show. `read_text` is for text of any length: what is around it scrolls. A
click in it shows no ring and no cursor. Tab does, 6 px off the text, because text has no edge.

**Secrets.** `secret` hides its text again when the focus leaves it, when it becomes empty or disabled, and when the app
sets another. Hidden text can be pasted over, but not copied or cut, and nothing goes by its words: a click selects all, and
Ctrl with an arrow, Backspace or Delete does nothing. A screen reader hears that there is something, never what or how long, also
while the eye shows it. The app takes the text away by setting it to "".

**Keys.** The app reads the keys, `key_field` only shows them. A click, Enter or Space begins, and the field has its ring and says
"Press the keys". Esc, Tab or a click on something else ends. All other keys are kept from the screen meanwhile, Ctrl+S too. The app
hears each key as a `buk.Heard`, sets `waiting` to false when it has the keys, and may change `keys` before that to show what
is held down. Without keys the field
says "Not set". A screen that goes away while its field waits does not send `end`: the app stops reading by itself then.

**Help in a setting.** The line of a `setting` may end with a `link`, which also works when the row is disabled. `reason` says
why a row is disabled. It takes the place of the line and is not dimmed, since dimmed text has a contrast of only 2:1 to 3:1.
A line is cut with dots; with `wrap` it breaks into several, the row grows and the link stands under them.

**Help below a field.** `field`, `secret` and `text_box` have `help`, a line below them in `soft`, and `link` at its end, as
in a setting. A long help is cut with dots. The error takes the place of the help and the link stays; beside a link a long error
breaks into lines. Tab reaches the link after the field (after the eye of a secret). A disabled field dims the help; its link
works.

**A dialog is drawn while it is open**, after the bar and the screen, and not otherwise. An open menu, pick list or colour
editor closes by itself when its owner is gone or disabled.

**Marks of the app.** `Icon.Own { face, code }` is a glyph of a font the app loads (a face from `ui.FACE_USER` on). Use it for a filled mark or a logo in one colour; it takes the tint of the text beside it.

**Progress.** The fill is `ink` on `tone-2`. `label` says what is done and `text` how far it is, in words ("5 of 12, about 2
minutes left"). With `unknown` a part of the bar wanders along it; with reduced motion it stands in the middle. What stops the
work is a button beside the bar, not a cross in it. Outside the window the part rests, and nothing redraws. Use it for work of more than a second. Do not show a number that jumps
back.

**Amounts.** `meter` says how much of a whole is taken: a disk, a quota. It is there for good and may go up and down, where `progress`
is about work that ends. The thick bar is for the one thing a screen is about, with a legend under it that has the name and the amount
of each part and of the rest. The thin one stands in a row or on a card, where words beside it say the same. Parts are `ink`, or `Soft`: a
colour between `soft` and the track, 3:1 to both its neighbours. Many bars in a list are `Soft`, so that the names are read first. There is no
colour for trouble: a bar that is almost full is `ink` among soft ones, and its line says so with an icon. A part that is there is
at least 6 wide (thin: 4), and parts of more than the whole fill the bar and no more. The track lies over its ground, so it also shows on
the current row. A part moves when its share changes, not when the bar appears. Without a name a meter is silent: the row says it.

**The way to where you are** (`crumbs`) is for things inside each other, such as folders; places beside each other are in the bar. It
stands under a head or in it, and its words, not the fill of its first button, begin at the edge. Where the room ends, the parts after the
first go into the menu of a "..." button, from the left. After that the name of where you are is cut, and before less than 96 of it is left the first part goes
into the menu too. The last part is no button.

**At work.** `spinner` stands beside the name of what is at work, where an icon would, when there is no room for a bar. A light goes round once
a second; with reduced motion it stands at the top. Words say what is done. How far it is, or work the user waits for, is a `progress`.

**Settings beside a stage** are for what changes the thing on the stage while you look at it. What applies to the whole app is
on a settings page. The column scrolls when it is higher than the stage.

**Pictures on cards.** A `Pic.Photo` fills the card and is cut to its shape (`k.photo` makes one from RGBA). For pictures the app
draws, the card has `Pic.Drawn { key }`: `k.wanted()` tells the exact size in pixels and which cards are in view, and the app gives
each one back with `k.set_drawn`. Until there is a picture the card is `sheet`.

**The menu of a card.** A right click on a card, on its words or its button, opens the menu with a corner at the pointer; the
Menu key and Shift+F10 open it on the card with the focus. It has all a card can do: first what a click or its button does,
Delete last. It never chooses the card. While it is open the card keeps its hover and its ring. A click beside it, Esc,
the wheel (the page scrolls with that same turn) or another screen closes it.

**A long list** (`list`) is for rows an app has many of, up to thousands. The rows are the app's own on a `ListRow`. A
heading is a row too: the title of the rows below it, in the size of a label. The keys and the pointer pass it, also many in a
row (up to 65,536). A click makes a row the current one and uses it; a button in a row does only its own work. A right click
opens the menu of the row, as on a card. When a row is added above the view, what is in view stays where it is; at the very top
the new row shows. 

**Choice cards** (`choice_cards`) are for one choice out of 2 to about 8 that needs words: an icon, a title, 2 to 4 lines, and
a badge when there is something to say. Short choices are `segments` or `chips`. The cards of a row are equally high, and no
card stands alone in the last row when one column less gives it company. A disabled card says why in its tooltip, and
the arrows pass it.

**Pick several** (`pick_list`) is for several out of about 100. What is chosen when it opens stands first, then the rest in
the order of the app. A check moves no row; the next search sorts them again. Below stand how many are chosen and "Clear", also
while a search hides them. It stands on a page or in a dialog. Where there is little room, `pick_button` opens it.
Entries swapped for as many others do not put their chosen ones first until the next search: the list sorts when their
number changes. The count and the words of a `pick_button` cover the first 512 entries.

**Colours** (`colour_field`) are one colour (`most: 1`), or a gradient of any number of them in their order. A preview of the
gradient is the app's own, below the field. A swatch opens its editor: the shades, the hue, the code and a button that removes it.
Each change counts at once, so there is no "OK", and Esc takes nothing back. The plus continues with a colour a step further round
the circle of hues and opens it. A swatch is dragged to its place; an `ink` bar shows where it lands, and Esc gives up. The last
colour can't be removed, and the tooltip of the button says why. Grey and black keep the hue they had. A code is #FF8800, FF8800 or
#F80, in any case. A wrong one changes nothing: an icon and a note over the hues say so, and nothing moves.

**Messages.** One at a time: 5 s, 8 s with a button. An error about lost work stays until it is closed. One message waits
behind the one on screen; a message without a button never takes the place of a waiting one that has one. An error may have
a button too, "Try again"; a newer error replaces it, button and all.

## 5. Words

- Sentence case, British spelling. No exclamation marks, no "successfully".
- A button says what it does: "Save changes", not "OK".
- Errors say what happened, then what to do.
- One idea has one word in the whole app.
- Names cut with dots have a tooltip with the whole name.
- The fixed words of the kit are `buk.Texts`, English by default; an app sets them (`Look.texts`), the kit never spells one out
  elsewhere. A number goes in at "{}" and names at "{names}", so a language has its own word order. There is one text
  for every number: no plural forms.

## 6. Keys, focus, accessibility

| Keys | Where | Does |
|---|---|---|
| Tab | everywhere | bar, notices, screen, message: the order of the picture. A row of cards, chips, segments or crumbs is one stop |
| Arrows | cards, chips, segments, crumbs, menus | move, past what is disabled |
| Arrows, Page Up/Down | slider | a small step, a large one |
| Arrows, Page Up/Down, Home, End | long list | another row becomes the current one; headings are passed |
| Arrows, Home, End | colours | another swatch, or the plus; Up and Down go between the rows |
| Ctrl+Left, Ctrl+Right; Delete | colours | move the colour; remove it |
| Arrows, Page Up/Down, Home, End | shades of a colour | 1 %, with Shift 10 %; brightness by 10 %; pale, full |
| Down, Up | search of a pick list, its first row | into the list, back to the search |
| Home, End | cards, crumbs, menus, slider | the first, the last; the ends of the line |
| Enter, Space | card, button, row of a menu | use it |
| Enter | dialog, also in its field | the main button |
| Enter | text box | a new line |
| Ctrl+A, Ctrl+C | fields, text to read | select all, copy; not a hidden secret |
| Enter, Space; Esc | key field | begins; ends |
| Ctrl+S | everywhere but in a dialog | `Screen.save` |
| Esc | everywhere | one step back: menu, dialog, a search with text, then `Screen.escape` |
| Menu, Shift+F10 | card | its menu |

- A new screen puts the focus on its main content (`k.start_here`), with a ring only when keys were used. After a dialog or menu the
  focus is where it was. Tab stays inside a dialog.
- A held key does a thing once: Enter, Esc and Ctrl+S ignore repeats.
- With the chosen chip, segment or choice card disabled, every item of its group is a Tab stop.
- Roles: radio buttons for chips, segments and small cards; check boxes for toggle chips; switches; sliders and progress bars with
  their value as words. Messages and bands are polite live regions, errors assertive.
- A long list and a pick list are one Tab stop with the role of a list; their rows are list items, with a check in a pick list.
  Choice cards are radio buttons.
- The swatches of a colour field and its plus are one Tab stop: a group of buttons. The swatches have names ("Colour 2 of
  3"), the code follows. The shades and the hue are sliders.
- The parts of a way are buttons in a group with a name, and Tab goes to the one that had the focus last, else to the nearest way back.
  Where you are is text, and selected. A meter has its parts, or the words of the app, as its value.
- Text has a contrast of at least 4.5:1 on every surface. Targets are at least 28 high; a `link`, which stands in a line of text, is 24.

## 7. Redraw

Nothing redraws while nothing moves. No opacity on groups, no shadow over a moving picture. A page
fades under a sheet of its own colour, and a dock only rises. A bar of an unknown amount and a spinner redraw all the time: show them
only while the work runs. Out of view, or in a window nobody sees, they rest.

## 8. What differs from native-ui-kit

Compared picture by picture with the pictures of native-ui-kit 2.5.1, every screen is the same to about a pixel, but for the
smoothing of letters, which another engine draws.

- The motion is a spring and not a curve. It takes the same time.
- Disabled fills are up to 3 of 255 off: the engine blends in linear light, and the kit corrects for it with one factor.
- The stage of a stage screen ends at the bar; it can't reach under it.
- A small window without places shows none in the bar; the original leaves that to the app.
- An app's own mark is a glyph (`Icon.Own`), not a picture that takes a tint.
- 6 px that a field in a dialog had below it without need are gone.
- `crumbs`, `meter`, `spinner` and the icons of disks, folders and files are not in the original.
- Known limit: groups with a name, sliders, progress bars and meters have a name and a value for a screen reader, but not the exact role.
  The engine has no such roles for controls drawn by a kit.
