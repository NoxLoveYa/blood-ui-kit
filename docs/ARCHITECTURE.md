# How the kit is built

`docs/DESIGN.md` is the rule for every size, colour, state and key. This page says how the code reaches it.

## Parts

| Path | What it is |
|---|---|
| `kit/` | Package `buk`. `open.blood` and `run.blood`: opening a window and its loop. `frame.blood`: the frame, in Win32 calls. `kit.blood`: what the kit remembers between frames. `tokens.blood`, `fonts.blood`, `texts.blood`: values and words. `shell.blood`: screens, docks. `bar.blood`: the title bar with places and the buttons of the window. `tabs.blood`: the same bar with tabs. `tile.blood`, `status.blood`, `sheets.blood`: tiles, the status bar, the key sheet and the chooser. One file for each other kind of widget. `studio.blood`: a window without a screen for tests. |
| `kit/fonts/` | Hanken Grotesk with the tracking of each heading baked in, and the icons as four fonts, one for each weight of line. `tools/make_fonts.py` and `tools/make_icons.py` make them. |
| `kit/font_data.blood` | The same fonts as Base64 constants, so that they are inside the program. `tools/fonts.ps1` writes it; a test fails when it is not in step with `kit/fonts/`. |
| `kit/native/looks.c` | The theme and the reduced motion of macOS and of the desktop portal of Linux. |
| `desktop/` | Package `buk.desktop`. For Windows it is Win32 calls written in Blood. For macOS and Linux it is C and Objective-C in `desktop/native/`, since AppKit takes blocks and classes, and D-Bus calls with many arguments. |
| `gallery/` | Every widget and one screen of each kind, with the tests of the widgets. `terminal.blood` has tabs, tiles and the overlays, and a theme of its own that the kit does not know. |
| `template/` | The smallest app, to copy. |
| `template/native/icon.c` | Three lines of C that put `app.ico` into the program for the tray of macOS and Linux. It stays C so that a new `app.ico` is taken up by the next build, with no step between. |
| `tools/embed/` | Writes files as Blood constants; `buk.bytes_of` gives the bytes back. |
| `installer/` | The setup window, around Inno Setup. `lumen/` is its sample app. |

The kit stands on `ui`, the native UI package of Blood, unchanged: its `View`, layout, text and D3D12 drawing. It does not use
`ui.app.Runner`, because that hides the scene, which the kit needs for focus, menus and screen readers.

## What belongs in the kit

A widget is here when it means nothing about one app: no keyboard, no video, no transcript. What an app adds itself goes in as
children, as text, or as an image. A widget only one app uses stays in that app until a second one needs it.

## Writing a screen

- **State belongs to the app.** `draw` reads it and the kit (`k`), and never changes them. A control sends a message of the app,
  and `update` changes the state. The text in a field is the app's too: the field sends each new text.
- **What a widget remembers by itself** (the cursor in a text, how far a list is scrolled, which menu is open) is kept in `Kit` by the
  id of the control. So keys must be unique below one parent, and stay the same from frame to frame.
- **The shape of a call** is `buk.button(k, mut v, "key", buk.Button { .. }, message)`. Controls with a value take a closure
  instead: `{ on => .Autostart { on } }`.
- **One column** holds the bar and the screen: `v.col("app", ui.Box { h: .Fill })`. Without it the screen lies over the bar. Dialogs
  are drawn after it.
- **`turn`** of `buk.run` comes in every turn of the loop, for what is not input: the tray, a level that moves, a thread that has
  finished. A sleeping loop turns once a second; another thread wakes it with `buk.desktop.wake()`, and `k.turn_every` sets a shorter
  time. What changes the picture goes through a message (`c.send(.App(..))`): the kit draws again after one.
- **The events of the system.** `buk.run_hearing` is `buk.run` with one closure more, `heard`. It gets each event of the window first,
  and what it answers true for the kit never sees. A terminal takes every key this way, Tab and Esc too. It must let through what
  is not a key it uses, the pointer above all.
- **Much to read.** When a thread has more for the app than one turn should take, `turn` sets `k.at_once` and comes again at once, that one time. Input and
  the frame go between. `k.redraw()` draws the window when something changed without a message. `k.frames` counts the pictures shown.
- **A bar that grows.** `buk.BAR` is the height of `bar`. `tab_bar` can be higher; the kit then drags the window by all of it. An
  app that lays out by itself asks `tab_bar_height` in `turn`, which has the fonts (`draw` has not), and keeps the answer in its state.
  `k.size` is that of the window by then. `measure_tabs` in `gallery/terminal.blood` does this.
- **A window at rest sleeps.** Under Wayland the compositor answers each picture, which ends the wait with no event. On
  Linux the kit sleeps on after a turn that nothing called for and in which it changed nothing (`Kit.again`), so a part
  of the kit that needs the next turn sets that, or gets an event.
- **Things that must be closed** (a tray, an instance guard, a thread) are made before `buk.run` and used by its closures. The state
  itself holds only plain values.
- **Shortcuts.** The Ctrl key of Windows is `mods.cmd`; `mods.ctrl` is the Windows key. That is how `ui` names them.
- **The first focus** of a screen: `k.start_here(v)` just before the control.
- **Icons of the app.** Make a font with `tools/make_icons.py`, write it as Blood with `tools/embed`, get its bytes with `buk.bytes_of`, write them out with `buk.font_file` and give its
  path to `Look.fonts`. Its icon n is `buk.Icon.Own { face: buk.FACE_APP, code: 0xE000 + n }`.

## The `Kit`

| Member | What it does |
|---|---|
| `want_theme(Theme)`, `want_dark(bool)`, `follow_system()` | The theme: one of the kit or of the app. It follows the system until the first, or `Look.theme`. |
| `want_still(bool)` | A switch of the app for reduced motion. The motion is reduced when the app or the system asks for it. |
| `t` | The tokens for the theme and size of the window; `t.still` is reduced motion. |
| `size` | The size of the window. |
| `shown` | False while the window is minimised or hidden. |
| `turn_every`, `at_once` | The longest time between turns in ms (0 is a second); one more turn at once. |
| `calm` | A turn draws nothing by itself: the app calls `redraw` in `turn` when it changed something. For many turns a second. |
| `redraw()`, `frames` | Draw again; how many pictures were shown. |
| `asks_close`, `close_asked()` | With the first set, closing the window only makes the second true once. The app hides the window or ends with `Cmds.quit`. The end of the Windows session always ends it. |
| `toast`, `toast_with`, `toast_undo`, `drop_undo` | A short message, with a button, with "Undo". |
| `error`, `error_with`, `dismiss_error` | What went wrong, for a while. |
| `show_lasting`, `end_lasting` | An error that stays until it is closed or ended. |
| `photo`, `wanted`, `set_drawn` | Pictures from RGBA, and those the app draws at the size a card has. |

## Tests of an app

`buk.Studio` draws the app without a screen, on a clock of its own, and takes a pointer, keys and a clipboard of its own.

```
impl buk.Tested<Do> for State {
    fn change(mut s: State, mut k: buk.Kit<Do>, move do: Do, mut _c: ui.Cmds<buk.Msg<Do>>) { update(mut s, mut k, do) }
}

test "Save says so" {
    provide { std.sys.Host, buk.Host, ui.WindowHost } {
        let x = buk.Studio.open(900.0, 600.0, State {}, draw)?
        x.click_on("Save")
        assert x.there("Saved")
        x.close()
    }
}
```

`gallery/*_tests.blood` has a test for every rule of the design. They were written from the tests of native-ui-kit; what only
tested Slint itself is left out.

## The frame

Windows keeps the window a normal one, with its shadow, its snapping and its place in Alt+Tab. The kit takes the title bar away
(`blood_win_set_titlebar`), says which part of the bar may be dragged, and answers the edges itself, since the drawing covers them.
It reads the theme and "reduce motion" of the system once a second, so a change is there without a restart.

## The program file

`blood build` links the runtime of Visual C++ as `VCRUNTIME140.dll`. `tools/release.ps1` puts it into the program and has the libraries
that come before `main` taken from System32 alone. It works through the variables `LINK` and `_LINK_` of the linker: a package can't
ask for those options itself.

The fonts are written to `%LOCALAPPDATA%\blood-ui-kit\fonts` at the first start, because the system reads fonts from files only.

## The installer

Inno Setup does the work, the window shows it. `app.iss` says everything about the app, and both read it: Inno Setup as a part of
the script, `build.ps1` to write `app.blood` with constants for the window.

- **One program, two uses.** `build.ps1` builds the window once. Without a package it is `{app}\uninstall.exe`. The setup is the same
  exe with the package of Inno Setup added as a resource, so a signature made after that covers both.
- **What happens** goes one way: `window.iss` adds lines to a file the window made for it (`step copy`, `progress 420`,
  `held C:\...`), and `engine.blood` reads them until Inno Setup ends. The exit code says whether an installation worked, the uninstall
  entry whether a removal did. No pipe and no window message: whatever happens to the window, Inno Setup goes on to the end.
- **The package** is written to a new folder in the temporary folder with a random name, which only the user and the system may
  open, and is deleted after the run.
- **Removal** can't run from the folder that is to go, so `uninstall.exe` starts a copy of itself from the temporary folder. Windows
  deletes no program that runs. The copy therefore passes the handle that deletes it to a program of Windows that ends two seconds
  later. The uninstaller of Inno Setup leaves a copy of itself in its temporary folder, so it gets the folder above for that.
- **Libraries** come from System32 only, also those the loader brings in before `main`: a setup runs from the folder of downloads,
  where anything may lie beside it. The runtime of Visual C++ is linked in.
- **The icon** is scaled down by the window itself from the largest frame of the `.ico` when it has none of the size the screen needs.
- `window.blood` decides what the buttons and keys do and `words.blood` what is said. The tests of both need no screen; `test.ps1`
  does the real thing.

## What of Blood stood in the way

- A closure can't be stored, so widgets take messages and not callbacks, and `Studio` takes `update` as a trait.
- Icons can't be drawn as stroked paths on Windows. They are fonts.
- Text has no tracking on Windows. It is baked into a font file for each heading.
- Controls drawn by a kit have no way to say "slider" or "group" to a screen reader. They have a name and a value.
