# blood-ui-kit

One look and one set of widgets for desktop apps in [Blood](https://github.com/anomalyco/blood) 0.0.24: warm neutrals,
dark and light, a wine-red Matte, and themes of your own. It comes with the window frame, the theme, short messages, a tray icon, start with the
system, one instance per session, and an installer.

It is [native-ui-kit](https://github.com/NoxLoveYa/native-ui-kit) 2.5.1 written again in Blood: the same screens to about a
pixel, the same keys, the same installer. `docs/DESIGN.md` ends with what differs.

![A screen about one picture, dark](docs/images/stage-dark.png)
![A page of pictures, light](docs/images/page-light.png)
![The widgets, dark](docs/images/widgets-dark.png)

| Document | What is in it |
|---|---|
| [docs/DESIGN.md](docs/DESIGN.md) | The rule for every size, colour, state and key. |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How the kit is built, and how to write a screen with it. |
| [docs/INSTALLER.md](docs/INSTALLER.md) | A setup for an app of your own. |

Blood is young: 0.0.24 calls itself pre-alpha, and Windows on x86-64 experimental. The kit is made and tried with exactly
that version on Windows 11. [macOS and Linux](#macos-and-linux) come second.

## What you need

- [Blood 0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24) for Windows x86-64, with what its install page
  asks for: Clang and the Build Tools of Visual Studio with a Windows SDK.
- For the installer: [Inno Setup 6](https://jrsoftware.org/isdl.php).

```
blood pkg fetch                                  # once: the packages of Blood the kit uses
blood build gallery.main -o out\gallery.exe      # every widget, and one screen of each kind
blood build app.main -o out\app.exe              # the template
installer\build.ps1                              # the sample setup, into out\setup
```

## Start an app

Copy the folder `template/`. It is a window with a settings page (theme, start with the system), a tray icon with "Open" and
"Quit", and one instance: a second start brings the first to the front. Closing the window hides it in the tray; "Quit" ends
the app. The settings are not saved, except the start with the system, which the system keeps.

In its `package.blood` give the package a name, and say where the kit is:

```
Dep { name: "buk", source: .Git { url: "https://github.com/NoxLoveYa/blood-ui-kit.git", tag: "v0.1.7", path: "kit" }, caps: [.Env, .Fs], allow_ffi: true, allow_callbacks: ["buk_frame_proc"] },
Dep { name: "buk.desktop", source: .Git { url: "https://github.com/NoxLoveYa/blood-ui-kit.git", tag: "v0.1.7", path: "desktop" }, caps: [.Scheduler], allow_ffi: true, allow_callbacks: ["buk_tray_proc"] },
```

Blood asks an app to allow what a package from outside does: `.Env` and `.Fs` are for the font files, `.Scheduler` is for the
thread of the tray, and the callbacks are the window procedures. Then run `blood pkg lock`. The name and the id of the app are two constants at the top of `main.blood`, and its icon is
`app.ico`.

`blood build` links the runtime of Visual C++ as a DLL that a new PC does not have. For a program you give to people use
`tools\release.ps1 app.main out\app.exe`, which puts it inside.

## A window

```
namespace app

@derive(Copy, Eq)
enum Do { Save }

struct State { saved: bool = false }

fn draw(s: State, k: buk.Kit<Do>, mut v: ui.View<buk.Msg<Do>>) {
    // The bar and the screen stand in one column, dialogs after it.
    v.col("app", ui.Box { h: .Fill }) { mut v =>
        buk.bar(k, mut v, buk.Bar { name: "My app" }, [], { _i => .Save }) { mut _v => () }
        buk.screen(k, mut v, "home", buk.Screen { save: .Some(.Save) }) { mut v =>
            buk.head(k, mut v, buk.Head { page: true, title: "Home" }) { mut v =>
                buk.button(k, mut v, "save", buk.Button { text: "Save", kind: .Main, disabled: s.saved }, .Save)
            }
        }
    }
}

fn update(mut s: State, mut k: buk.Kit<Do>, do: Do) {
    match do {
        .Save => {
            s.saved = true
            k.toast("Saved")
        }
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, ui.WindowHost, buk.Host, buk.Frame } {
        let s = State {}
        let ok = try {
            buk.run(buk.Look { title: "My app" }, mut s, { mut _s, mut _k, mut _w => () }, { mut _s, mut _k, mut _w, mut _c => () }, draw, { mut s, mut k, move do, mut _c => update(mut s, mut k, do) })?
        } catch { std.sys.IoError { .. } => false }
        if ok { 0 } else { 1 }
    }
}
```

## Packages

| Folder | Package | What it is |
|---|---|---|
| `kit/` | `buk` | Widgets, screens, window frame, theme, reduced motion, messages, and a window without a screen for tests. |
| `desktop/` | `buk.desktop` | Tray icon with a menu, start with the system, one instance. It does not need `buk`. |
| `gallery/`, `template/`, `installer/` | | Apps of this repository, not libraries. |

## Widgets

| Kind | Names |
|---|---|
| Window and screens | `run`, `run_hearing`, `Look`, `bar`, `notices`, `screen`, `head`, `head_menu`, `stage`, `side`, `side_group`, `dock`, `page_body`, `filter_row`, `columns` |
| Text and icons | `h1`, `h2`, `h3`, `group_title`, `body`, `soft`, `label`, `words`, `paragraph`, `link`, `icon`, `Icon` |
| Controls | `button`, `segments`, `chips`, `toggle_chips`, `switch`, `slider`, `slider_row`, `field`, `search`, `menu_button` |
| Text, secrets and keys | `text_box`, `read_text`, `secret`, `key_cap`, `key_field` |
| Lists and choices | `list`, `pick_list`, `pick_button`, `choice_cards`, `colour_field` |
| Tabs and tiles | `tab_bar`, `tab_bar_height`, `Standing`, `tile`, `tile_inside`, `tile_fold`, `status_bar`, `key_sheet`, `chooser` |
| Settings | `setting_group`, `setting` |
| Cards | `card`, `large_card`, `card_grid`, `picture_view`, `picture_ring`, `badge`, `menu_area`, `context_menu` |
| State and messages | `progress`, `mark_row`, `mark_pill`, `band`, `empty`, `dialog`, `Kit.toast`, `Kit.error`, `Kit.show_lasting` |
| For controls of an app | `control`, `focus_ring`, `lit`, `scroll`, `tip_card` |
| Values | `k.t` (`Tokens`), `Theme`, `Texts` |

## Themes

A window follows the system between Dark and Light. An app can choose, at the start with `Look.theme` or later with `k.want_theme`:

```
buk.Look { title: "My app", theme: .Some(buk.matte_theme()) }
k.want_theme(buk.light_theme())
k.follow_system()
```

There are `dark_theme()`, `light_theme()` and `matte_theme()`. A `buk.Theme` of your own is a struct with every colour, and all
widgets use it. [docs/DESIGN.md](docs/DESIGN.md#2-tokens) has the table and an example; the gallery shows that one as "Harbour".

## Tests

```
blood test kit
blood test gallery           # every widget with a pointer and keys, without a screen
blood test desktop           # puts an icon in the tray for a moment
blood test installer
installer\test.ps1           # installs, updates and removes a test app for real, on a desktop of its own
out\gallery.exe --shots out\shots       # a picture of every screen
```

For a build machine, as they use the screen for themselves: `tools/unix-window.sh`, `tools/linux-session.sh`,
`tools/linux-frame.sh` and `tools/package-test.sh` use the template on macOS and Linux as a person does, and `tools\ime.ps1` types
Japanese into the gallery with the input method of Windows.

`buk.Studio` is the window without a screen these tests use. An app can test its own screens with it; docs/ARCHITECTURE.md
shows how.

## macOS and Linux

Windows is what the kit is made for. The widgets, the screens and the template also run on macOS (Apple silicon) and on Linux
(x86-64). After every change the workflow builds them there, runs the tests, draws every screen, then opens the template and
uses it with the pointer: on macOS 15, and on Ubuntu 24.04 under X11 (openbox with the panel of Xfce) and Wayland (sway with
waybar). The pictures are those of Windows but for the smoothing of letters.

| | Windows | macOS | Linux |
|---|---|---|---|
| Widgets, screens, keys, fonts | yes | yes | yes |
| Frame of the window | drawn by the kit | the one of the system | the one of the system |
| Theme and reduced motion of the system | followed while the app runs | followed while the app runs | followed while the app runs, where the desktop has a portal (`xdg-desktop-portal`); dark without one |
| Screen readers | tried | the tree and presses, by the interface VoiceOver uses | no: Blood has no support |
| Tray icon and its menu | yes | in the menu bar; a click opens the menu | where the panel has a tray (StatusNotifierItem) |
| Notifications of the tray | yes | yes; a click on one is told only by an app in a bundle | yes |
| Start with the system | `Run` key | launch agent | `~/.config/autostart` |
| One instance, and the second start shows the first | yes | yes | yes; Wayland lets no app raise a window that is behind others |
| For other people | `installer/`: a setup | `tools/package.sh`: an app bundle in a disk image | `tools/package.sh`: an archive with an install script |

native-ui-kit has the tray, the start with the system, one instance and the installer for Windows only. The setup stays so: it
stands on Inno Setup; docs/INSTALLER.md has the other two.

GNOME draws no frame around windows of Wayland, and Blood can't draw one. There the window opens through XWayland, which gives it
one. GNOME also has no tray without an extension. `Tray.there()` says whether there is one; the template then ends when its window closes
instead of hiding where nobody finds it. A program outside Windows has no icon in its file: the template carries `app.ico`
inside and gives it to the tray and with `window_icon` to its window.

`sh tools/unix.sh` fetches Blood if it is missing, then checks, tests and builds. Linux needs what
[Blood asks for](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/README.md), above all `wgpu-native` v29; the
workflow shows each step.
Known limit: the menu Windows opens for the window (right click on the bar) and the tray menu stay light, also in dark mode.

## Licences

The kit is MIT OR Apache-2.0, at your choice (`LICENSE-MIT`, `LICENSE-APACHE`). The font, Hanken Grotesk, is under the SIL Open
Font License 1.1; its text is in `kit/fonts/OFL.txt`.
