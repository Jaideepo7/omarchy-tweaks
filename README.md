# Omarchy Tweaks

Small additions and fixes for [Omarchy](https://omarchy.org) on Hyprland: two media widgets for
the bar, bar panels that open on hover, a bar that hides in fullscreen and comes back when you
reach for it, smoother touchpad scrolling, and a few keybindings.

![Album art and waveform in the bar](docs/bar-media.png)

*Album art, the waveform media control, then the clock.*

Each piece works **on its own**, so take only the parts you want.

---

## Contents

- [What's here](#whats-here)
- [Requirements](#requirements)
- [Installing](#installing)
- [Bar widgets](#bar-widgets)
- [Bar patches](#bar-patches)
- [Keeping cloned plugins up to date](#keeping-cloned-plugins-up-to-date)
- [Calendar fix](#calendar-fix)
- [Frosted glass](#frosted-glass)
- [Kinetic touchpad scrolling](#kinetic-touchpad-scrolling)
- [Proportional window resize](#proportional-window-resize)
- [Bluetooth speaker volume](#bluetooth-speaker-volume)
- [Other WirePlumber fixes](#other-wireplumber-fixes)
- [My Hyprland config](#my-hyprland-config)
- [Repo layout](#repo-layout)
- [Credits](#credits)
- [License](#license)

---

## What's here

| Piece | What it does | Type |
|---|---|---|
| [`jaideep.visualizer`](#waveform-media-controls-jaideepvisualizer) | Live audio waveform in the bar. Hover or click it for previous / play-pause / next | New bar widget |
| [`jaideep.albumart`](#album-art-jaideepalbumart) | Cover art of the current track. Click it to jump to the player's window and tab | New bar widget |
| [`bar-hover-open.patch`](#hover-to-open-panels) | Every bar panel opens on hover and closes when you move away | Patch to your bar |
| [`bar-fullscreen-peek.patch`](#fullscreen-peek) | The bar hides in fullscreen and slides back in when the pointer reaches the top edge | Patch to your bar |
| [`omarchy-plugin-sync`](#keeping-cloned-plugins-up-to-date) | Merges Omarchy updates into your cloned plugins without losing your edits | Script + update hook |
| [`calendar-timedrow.patch`](#calendar-fix) | Stops 12-hour times from overlapping the event dot in the calendar | Patch to `tmn73.calendar` |
| [`glass/`](#frosted-glass) | Notifications, bar panels, menus, the app launcher and pop-ups become rounded frosted glass that follows your theme | Patches + script |
| [`kinetic-scroll/`](#kinetic-touchpad-scrolling) | Momentum touchpad scrolling that feels like Firefox | Patched Hyprland plugin |
| [`omarchy-proportional-grow`](#proportional-window-resize) | Grows or shrinks a floating window while keeping its aspect ratio | Script + keybinding |
| [`bluetooth-software-volume.conf`](#bluetooth-speaker-volume) | Makes the laptop's volume keys work on Bluetooth speakers that ignore volume commands | WirePlumber config |
| [`wireplumber/`](#other-wireplumber-fixes) | Bluetooth A2DP auto-connect, and a no-suspend fix for the KEF LSX II LT over USB | WirePlumber config |
| [`hypr/`](#my-hyprland-config) | My personal Hyprland config, for reference | Config |

---

## Requirements

- **Omarchy** with the Quickshell-based `omarchy-shell` bar and the Lua Hyprland config.
  The bar patches are made for **Omarchy 4.6**; the 4.5 versions are in the history at
  commit `3aa9499`, and the 4.0 versions at `516228f`.
- **`cava`** for the waveform: `sudo pacman -S cava`
- **`jq`** for the album-art click (installed with Omarchy).
- **`base-devel`** and Hyprland headers, only if you build the kinetic-scroll plugin.

---

## Installing

Clone the repo anywhere:

```bash
git clone https://github.com/Jaideepo7/omarchy-tweaks
cd omarchy-tweaks
```

Then follow the section for each piece you want.

> **About `install.sh`:** this is the script I use to put **my own** setup back after updates. It
> **replaces** `~/.config/hypr/{autostart,bindings,hyprland,input,looknfeel,monitors}.lua`
> with symlinks to this repo, and it syncs my cloned plugins (`jaideep.*`). Don't run it unless you
> want my entire config. [What it does](#what-installsh-does) is listed further down.

After changing anything in the bar, restart the shell:

```bash
omarchy restart shell
```

Hot reload sometimes keeps the old QML running, so restart the shell even if the log says
"reloading".

---

## Bar widgets

Both widgets are copied into `~/.config/omarchy/plugins/`. Copy the folders themselves: the
shell ignores plugins that are symlinks.

### Waveform media controls (`jaideep.visualizer`)

```bash
cp -r plugins/jaideep.visualizer ~/.config/omarchy/plugins/
omarchy plugin enable jaideep.visualizer --section center
omarchy restart shell
```

- **Waveform:** 10 bars, driven by `cava`, that move with whatever is playing. `cava` only
  runs while something is playing and the bar can be seen: it stops while the bar is hidden,
  under a fullscreen window (including the screensaver), or while the screen is locked.
- **Media card:** click the waveform, or hover it for 0.5 s, to get **⏮ / ⏯ / ⏭**. The
  play/pause icon follows the player's state, and controls the player doesn't support are
  dimmed.
- **Any player that uses MPRIS** works, including Spotify clients, browsers and mpv. The card
  controls whatever is playing, or the first player if nothing is.
- **Hover to open** needs the [hover patch](#hover-to-open-panels). Without it, clicking still
  works.
- **Size:** change `popupScale` in `Visualizer.qml` (the default is `1.35`).

### Album art (`jaideep.albumart`)

```bash
cp -r plugins/jaideep.albumart ~/.config/omarchy/plugins/
chmod +x ~/.config/omarchy/plugins/jaideep.albumart/focus-player.sh
omarchy plugin enable jaideep.albumart --section center
omarchy restart shell
```

- **Shows the cover** of the playing track, and hides itself when no player has artwork.
- **Click the cover to jump to the player.** `focus-player.sh` follows the player's MPRIS D-Bus
  name to its process and then to the Hyprland window that process owns. It switches to that
  workspace and focuses the window.
- **Browsers:** in Chromium-based browsers it also brings the playing tab to the front. With
  several browser windows open, it picks the one titled after the track. Firefox can't switch
  tabs this way, so it only gets the right window focused.
- **Debugging:** `DRY_RUN=1 focus-player.sh <bus> <desktop-entry> <title>` prints the window
  it would pick instead of switching to it.

**Placement:** for either widget, use `--section left|center|right`, or `--before <id>` /
`--after <id>`, to choose where it sits.

**Removing:** `omarchy plugin disable <id>` hides a widget, and `omarchy plugin remove <id>`
deletes it.

---

## Bar patches

These patch the bar's `Bar.qml`. Omarchy's built-in bar lives in `/usr/share`, where system
updates overwrite it, so you need **your own copy of the bar** first:

```bash
omarchy plugin clone omarchy.bar   # creates ~/.config/omarchy/plugins/$USER.bar and switches to it
```

The patches are stored as patches instead of whole files so that they keep applying when the
bar changes upstream. If a hunk fails, your `Bar.qml` has drifted from the version the patch was
made against. Each patch is self-contained and commented, so it can be copied in by hand.

A clone is a frozen copy: it doesn't get Omarchy's later fixes to the bar. To keep it current
with your patches on top, see [Keeping cloned plugins up to date](#keeping-cloned-plugins-up-to-date).

### Hover to open panels

```bash
patch -p1 -d ~/.config/omarchy/plugins/$USER.bar < patches/bar-hover-open.patch
omarchy restart shell
```

This works for every bar icon that has a panel: calendar, audio, network, Bluetooth, power,
media and so on.

- **Hover for 0.5 s** and the panel opens as if you had clicked the icon.
- **It closes by itself** about 0.4 s after the pointer leaves both the icon and the panel. The
  delay lets you cross the gap between them.
- **Click inside to keep it open.** Once you press anything in the panel, it stays open until
  you click outside, as usual.
- **Panels opened by a click or a keyboard shortcut behave as before.** So does dragging an
  icon to reorder the bar.
- **Limitation:** while one panel is open, hovering a different icon doesn't switch panels.
  Clicking it still does.

<details>
<summary>How it works</summary>

An open panel covers the screen with an invisible layer that catches outside clicks, so the
bar icon stops receiving hover events. While a hover-opened panel is open, the bar reads the
pointer position from `hyprctl cursorpos` about 8 times a second to tell whether you're still
on the icon or the card.

</details>

**Undo:** `patch -R -p1 -d ~/.config/omarchy/plugins/$USER.bar < patches/bar-hover-open.patch`

### Fullscreen peek

Apply this **after** the hover patch:

```bash
patch -p1 -d ~/.config/omarchy/plugins/$USER.bar < patches/bar-fullscreen-peek.patch
omarchy restart shell
```

- **In fullscreen, the bar hides** just off the top of the screen.
- **Push the pointer to the top edge** and it slides in over the fullscreen window.
- **Move away** and it hides again about 0.35 s later.
- **It animates** (about 180 ms in, 120 ms out) and follows `omarchy toggle animations`.

<details>
<summary>How it works</summary>

A 2 px invisible strip on the Overlay layer watches the screen edge. Fullscreen state comes
from `hyprctl -j activeworkspace`, because Quickshell's `hasFullscreen` flag can fall out of
sync. It is checked on Hyprland events, and only while something is fullscreen it is also
re-checked every 1.5 s in case leaving fullscreen was missed; with no fullscreen window
nothing polls. While the bar is peeking, it checks `hyprctl cursorpos` every 0.4 s and hides
the bar if the pointer is clearly elsewhere, in case a leave event was missed. Each check is
a single `hyprctl` call with no shell or `jq`.

In Omarchy 4.6 the bar's surface is just the strip again, so the peek parks the whole surface
past the edge (the same way a manual hide does, but animated), and keeps the strip taking input
under fullscreen (stock drops all input there) so it can be hovered.

</details>

---

## Keeping cloned plugins up to date

`omarchy plugin clone` gives you a frozen copy, so every Omarchy update leaves it further behind
the built-in version. `bin/omarchy-plugin-sync` turns each clone into a small git repo:

- a **`stock`** branch holding exactly what `omarchy plugin clone` would produce from the
  installed Omarchy, one commit per version (it reuses Omarchy's own clone code to make it), and
- **`main`**, the live files: stock plus your edits.

Each run commits any edits you made, snapshots the current stock plugin, and merges it into
`main`. If Omarchy changed the same lines you did, the merge is backed out, the plugin is left as
it was, and you get a notification to merge by hand. Git's `rerere` remembers how you resolved a
conflict, so the same one resolves itself next time.

```bash
ln -s "$PWD/bin/omarchy-plugin-sync" ~/.local/bin/
omarchy-plugin-sync --init ~/.config/omarchy/plugins/$USER.bar   # once per clone
omarchy-plugin-sync            # sync now
omarchy-plugin-sync --status   # report only
```

`--init` treats the clone's current files as your edits on top of today's stock. If the clone is
older than your Omarchy install, a lot of that "edit" is just old stock code, so it's cleaner to
re-clone and re-apply your changes before tracking it.

To run it after every update and at login:

```bash
for h in post-update post-boot; do
  printf '#!/bin/bash\nomarchy-plugin-sync || true\n' > ~/.config/omarchy/hooks/$h.d/plugin-sync.hook
  chmod +x ~/.config/omarchy/hooks/$h.d/plugin-sync.hook
done
```

Plugins installed from GitHub (anything with a git `origin`) are checked for new commits and
reported, but only pulled with `omarchy-plugin-sync --pull`, since their code runs unsandboxed in
the shell. Local edits to them are kept as local commits and rebased; a rebase that conflicts is
backed out.

---

## Calendar fix

This is for the [`tmn73.calendar`](https://github.com/tmn73/omarchy-calendar) Google Calendar
plugin. In its agenda list, 12-hour times such as "10:00 AM" were wider than the time column
and ran into the coloured calendar dot. With the patch, the column sizes itself to the widest
time the current format can produce, so the dots line up and nothing overlaps.

```bash
omarchy plugin add https://github.com/tmn73/omarchy-calendar.git --enable   # if you don't have it
patch -p1 -d ~/.config/omarchy/plugins/tmn73.calendar < patches/calendar-timedrow.patch
omarchy restart shell
```

---

## Frosted glass

Gives the shell a macOS-style frosted look. Notifications, every bar panel (calendar, Wi-Fi,
Bluetooth, audio, display, power, Agents, Tailscale), the media controls, the Omarchy menu
(Super+Space), the app launcher (Super+Alt+Space), the clipboard and emoji pickers, the reminder
dialog, the password prompt and the volume/brightness pop-up all become rounded, see-through
cards with Hyprland's blur behind them.

```bash
glass/apply.sh
```

- **Rounded and floating.** Cards have 20 to 24px corners (22px for notifications), and panels
  and notifications float 10px off the bar and screen edge.
- **Frosted, not tinted.** The fill is your theme's background lifted toward its text colour, a
  smoky grey that keeps the theme's hue, with a soft edge and a faint highlight along the top.
- **Follows your theme.** No colour is hard-coded: switch themes and the glass changes with it.
  Urgent notifications keep the theme's urgent colour.
- **Rows round to 10px** inside the menus, so highlighted rows sit in the rounded card.
- **Behaviour is unchanged.** Stacking, actions, hover-to-open, keyboard navigation and
  animations work as before.

The script only touches plugins you use. For each one it makes your own clone if you don't have
one yet (like `omarchy plugin clone`), copies in `glass/GlassCard.qml` and applies the matching
patch from `patches/glass/`. It also adds a marked blur rule for the shell's layers to
`~/.config/hypr/looknfeel.lua`, then restarts the shell. Running it again skips anything already
applied. If a patch reports `FAILED`, that plugin has drifted from the version the patch was
made against; each patch is small enough to apply by hand.

Blur strength is Hyprland's global `decoration.blur` setting, shared with see-through windows.
If the cards look see-through but not frosted, turn on blur with
`omarchy hyprland window transparency glassy`.

<details>
<summary>How it works</summary>

Omarchy draws each card as a `BorderSurface` inside shared components (`KeyboardPanel`,
`PopupCard`) that live in `/usr/share` and have no setting for corner radius or fill.
`GlassCard.qml` binds the card's radius, gradient fill and border from the outside. Where the
plugin can name its card it points straight at it; inside `KeyboardPanel` and `PopupCard`,
which park plugin children in a wrapper item, it searches the window for the card. The
notification cards draw their own plate, so `notifications.patch` restyles it in place.

Cloned plugins get a narrower shell API than built-in ones, and only `menu`-kind plugins are
given the list of installed apps. The dock clone, which draws the app launcher, would show no
apps, so `dock.patch` adds `menu` to its manifest's kinds. It has no menu entry point, so the
panel loader skips it.

Each card's fill stays at least 30% opaque, because the blur rule's `ignore_alpha` leaves
anything more see-through unblurred.

The patches are made for **Omarchy 4.6**. On 4.6 the stock Agents panel imports two built-in
neighbours by a relative path (`../panels/elsewhen`, `../panels/tailscale`), which doesn't
resolve from a clone in `~/.config/omarchy/plugins/`, so any Agents clone fails to load.
`agents.patch` also points those two imports at the packaged files with `file://` URLs.

</details>

**Undo:** for each plugin, `patch -R -p1 -d ~/.config/omarchy/plugins/$USER.<name> < patches/glass/<name>.patch`
(calendar: `tmn73.calendar`), delete the `omarchy-tweaks glass` block from `looknfeel.lua`, and
restart the shell. To go back to the built-in plugins entirely, delete the clones and
re-enable the `omarchy.*` originals.

---

## Kinetic touchpad scrolling

This is a patch to [savonovv/hypr-kinetic-scroll](https://github.com/savonovv/hypr-kinetic-scroll),
a Hyprland plugin that adds momentum to touchpad scrolling.

```bash
./kinetic-scroll/build.sh                                        # clones upstream at 657a8a7, patches, builds
cat kinetic-scroll/autostart-snippet.lua >> ~/.config/hypr/autostart.lua
hyprctl plugin load ~/hypr-kinetic-scroll-patched/hypr-kinetic-scroll.so   # or log out and back in
```

> **⚠️ Rebuild after every Hyprland update.** The plugin only loads into the exact Hyprland
> version it was built against, which is why only the source patch is in this repo.

**What the patch changes:**

- **Firefox-style fling:** the defaults follow Firefox's touchpad physics (`decel = 0.967`,
  `min_velocity = 0.17`, `delta_multiplier = 1.0`).
- **Better launch:** momentum starts when your fingers lift, based on their speed over the last
  40 ms.
- **The same on every monitor:** the slowdown is based on time rather than frames, so it feels
  the same at any refresh rate.
- **Clean stop:** apps are told properly when the glide ends.
- **`stop_on_motion_key`:** a new option that stops the glide when you press an arrow key,
  Page Up/Down, Home, End or Space.
- **Hotplug and resume:** touchpads are looked up on demand, so plugging one in or waking from
  sleep keeps working.
- **Safety limits:** a glide lasts at most 6 s, and an invalid `decel` value falls back to the
  default.
- **Smaller fixes:** `disabled_classes` ignores case, and the log moved to `$XDG_RUNTIME_DIR`.

---

## Proportional window resize

`bin/omarchy-proportional-grow` grows the focused **floating** window by 10% and keeps its
aspect ratio. It stops at the edge of the screen and keeps the window on screen. With
`--shrink`, it shrinks the window by 10%, down to a minimum of 160×90. Tiled and fullscreen
windows are left alone.

```bash
install -Dm755 bin/omarchy-proportional-grow ~/.local/bin/omarchy-proportional-grow
```

Then bind it in `~/.config/hypr/bindings.lua`. `code:21` is the `=` key and `code:20` is `-`:

```lua
hl.unbind("SUPER + SHIFT + code:21")
o.bind("SUPER + SHIFT + code:21", "Grow floating window", os.getenv("HOME") .. "/.local/bin/omarchy-proportional-grow")
hl.unbind("SUPER + SHIFT + code:20")
o.bind("SUPER + SHIFT + code:20", "Shrink floating window", os.getenv("HOME") .. "/.local/bin/omarchy-proportional-grow --shrink")
```

Keep the `hl.unbind` line before each binding you change, or Omarchy's default action and your
own will both run.

---

## Bluetooth speaker volume

By default PipeWire uses Bluetooth "absolute volume": instead of turning the audio down itself,
it asks the speaker to change its own volume. Some speakers (the Creative Pebble V3 here) accept
the feature but ignore the requests, so the laptop's volume keys and slider do nothing and you
have to use the knob on the speaker.

`wireplumber/bluetooth-software-volume.conf` turns absolute volume off, so PipeWire scales the
audio itself:

```bash
install -Dm644 wireplumber/bluetooth-software-volume.conf \
  ~/.config/wireplumber/wireplumber.conf.d/bluetooth-software-volume.conf
systemctl --user restart wireplumber
```

Set the speaker's own knob high and leave it there: the laptop can now only turn the volume
down from that level. This applies to **every** Bluetooth output, including headphones. Delete
the file and restart WirePlumber to undo it.

Both `bluez5.enable-hw-volume = false` and `bluez5.hw-volume = [ ]` are needed; the second on
its own isn't enough. To check it worked, run `pw-dump` and look at the Bluetooth node's
`Props`. When `softVolumes` matches `channelVolumes`, PipeWire is controlling the volume itself.
`pactl` keeps showing the `HW_VOLUME_CTRL` flag either way, so it can't tell you.

---

## Other WirePlumber fixes

Two more configs in `wireplumber/`. Install them the same way, into
`~/.config/wireplumber/wireplumber.conf.d/`, then restart WirePlumber.

- **`bluetooth-a2dp-autoconnect.conf`** connects a Bluetooth device's A2DP playback and capture
  profiles as soon as it pairs. Without it, some speakers and receivers connect with no audio
  output until you restart PipeWire or WirePlumber.
- **`kef-lsx-no-suspend.conf`** stops WirePlumber from suspending the KEF LSX II LT's USB output
  when it goes idle. When the stream stops, the speaker's USB firmware stops responding
  (`usb_set_interface -110` in the kernel log), and only unplugging it fixes that. It only
  matches that speaker, so it does nothing on other machines. Change the `node.name` pattern
  to use it for another USB device with the same problem.

---

## My Hyprland config

`hypr/` is my own config, kept here for reference. Copy any lines you like into your own files
in `~/.config/hypr/`. Hyprland reloads when you save.

**Keybindings** (`bindings.lua`):

| Shortcut | Action |
|---|---|
| Super + Shift + W | WhatsApp web app (replaces Omawrite) |
| Super + Shift + A | Claude web app (replaces ChatGPT) |
| Super + Shift + Z | Discord web app |
| Super + M | Google Messages web app |
| Super + Shift + Q | Spotifast |
| Super + H | Hermes |
| Super + N | Omawrite |
| Super + Shift + S | Screenshot (replaces Google Maps) |
| Super + Shift + F | [Strata](https://github.com/lgse/strata) file manager (replaces Nautilus) |
| Super + Alt + Shift + F | Strata, opened in the terminal's current folder |
| Super + Shift + = / - | [Grow / shrink a floating window](#proportional-window-resize) |

**Other settings:**

- **`input.lua`:** normal Caps Lock instead of Compose. Swipe 3 fingers sideways to switch
  workspace, and pinch out with 4 fingers for fullscreen. Mouse sensitivity is `0.15` with
  scroll speed `2.0`. On the touchpad: natural scrolling at speed `0.3`, tap to click, tap and
  drag, and the touchpad is off while typing. Some apps get their own scroll speed.
- **`looknfeel.lua`:** corner rounding `4` and gaps of `0` inside, `2` outside. Video players
  keep the screen awake while focused, and any app does while fullscreen.
- **`monitors.lua`:** the laptop screen (`eDP-1`) at 2x scale.
- **`autostart.lua`:** loads the kinetic-scroll plugin at login and after config reloads.

### What `install.sh` does

1. **Symlinks** `hypr/*.lua` into `~/.config/hypr/`, **replacing** whatever is there.
2. **Symlinks** `bin/omarchy-proportional-grow` and `bin/omarchy-plugin-sync` into `~/.local/bin/`.
3. **Symlinks** `wireplumber/*.conf` (all three) into `~/.config/wireplumber/wireplumber.conf.d/`.
4. **Copies** `plugins/*` into `~/.config/omarchy/plugins/`.
5. **Runs** `omarchy-plugin-sync`, which merges Omarchy's latest built-in plugins into my
   clones (`jaideep.*`). My bar and calendar edits live as commits in those plugin repos, so
   no patches are applied here.
6. **Runs** `glass/apply.sh` for the [frosted glass](#frosted-glass), which skips anything
   already applied.
7. **Restarts** the shell and WirePlumber, and **reloads** Hyprland.

Running it again is safe. It doesn't build kinetic-scroll; run `kinetic-scroll/build.sh` for
that.

---

## Repo layout

```
.
├── install.sh                     # re-applies my full setup (see warning above)
├── bin/
│   ├── omarchy-proportional-grow  # proportional floating-window resize
│   └── omarchy-plugin-sync        # merge Omarchy updates into cloned plugins
├── plugins/
│   ├── jaideep.visualizer/        # waveform + media controls
│   └── jaideep.albumart/          # cover art + jump to player
├── patches/
│   ├── bar-hover-open.patch       # hover to open / auto-close bar panels
│   ├── bar-fullscreen-peek.patch  # hide bar in fullscreen, reveal at top edge
│   ├── calendar-timedrow.patch    # tmn73.calendar time/dot overlap fix
│   └── glass/                     # one frosted-glass patch per shell plugin
├── glass/
│   ├── GlassCard.qml              # restyles a shell card as frosted glass
│   └── apply.sh                   # clone, copy in GlassCard.qml, patch
├── kinetic-scroll/                # patch + build script for hypr-kinetic-scroll
├── wireplumber/                   # Bluetooth volume + auto-connect, KEF USB no-suspend
├── hypr/                          # my Hyprland Lua config
└── docs/                          # README images
```

---

## Credits

- [Omarchy](https://omarchy.org) by DHH and contributors
- [hypr-kinetic-scroll](https://github.com/savonovv/hypr-kinetic-scroll) by savonovv
- [omarchy-calendar](https://github.com/tmn73/omarchy-calendar) by tmn73
- [cava](https://github.com/karlstav/cava) for the audio spectrum

---

## License

[MIT](LICENSE)
