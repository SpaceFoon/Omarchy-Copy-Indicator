# Omarchy Copy Indicator

## Know when your copy worked — without notification popups

Ever hit Ctrl+C twice because you weren't sure it worked? Copy Indicator gives you a quick green confirmation directly in your Omarchy bar, without a floating notification, sound or extra click.

- **Text, screenshots, links and files:** confirms regular Wayland clipboard updates, regardless of the application or shortcut.
- **Horizontal and vertical bars:** `✓ Copied!` horizontally, `✓✓` vertically.
- **Out of your way:** disappears after two seconds.
- **Private:** no clipboard history, stored content or network requests.
- **Native to Omarchy 4.x:** uses the built-in Quickshell bar, not a separate notification daemon.

## Install

```sh
omarchy plugin add https://github.com/SpaceFoon/omarchy-copy-indicator.git --enable
```

Copy something to see the confirmation. Screenshots must be copied to the clipboard.

## Requirements

- Omarchy 4.x with the native Quickshell plugin system and its built-in bar.
- `wl-clipboard`, `sh` and `cat` (check with `command -v wl-paste`).
- Not designed for legacy Waybar installations.

## Local development and management

From a local checkout, without publishing:

```sh
id=io.github.spacefoon.copy-indicator
mkdir -p "$HOME/.config/omarchy/plugins/$id"
cp manifest.json BarWidget.qml "$HOME/.config/omarchy/plugins/$id/"
omarchy plugin validate "$HOME/.config/omarchy/plugins/$id"
omarchy-shell shell rescanPlugins
omarchy plugin enable "$id"
```

Run the commands from the project root. After copying updated files into a local installation, restart the shell with `omarchy restart shell` to ensure the running QML instance is replaced. To move the widget:

```sh
omarchy bar move io.github.spacefoon.copy-indicator --section right
```

To remove: `omarchy plugin remove io.github.spacefoon.copy-indicator`.

## Behavior and privacy

- The label is shown in green (`#7fbf7f`).
- Watches the regular Wayland clipboard, not keypresses. Text, images and copied file offers are eligible regardless of copy shortcut or application. Verified with plain text, screenshot snipping tools and browser "copy link". Screenshots must actually be copied to the clipboard.
- Clipboard bytes received by `wl-paste` are discarded into `/dev/null`. Only a constant event marker reaches the widget. No history, file storage, network traffic or clipboard modification is implemented.
- The initial selection notification is ignored so launching the shell does not display a stale confirmation. Empty/clear notifications never flash. If a compositor sends no initial notification, the first actual copy may be ignored.
- Clipboard managers that re-offer the selection can also trigger the indicator. Primary selection (highlight/middle-click), clipboard changes not published to Wayland, and one-time clipboard sources are not guaranteed. Reading a one-time clipboard source may consume it; this is a limitation of `wl-paste --watch`.
- The watcher restarts after an unexpected exit, with a five-second retry delay. No separate Quickshell instance or elevated privileges are used. Vertical bars show only the two checkmarks, without rotating text. Simultaneous display on two monitors has been verified by the maintainer; the vertical layout fix still needs live testing.

## Verify

Offline checks: `python3 -m unittest discover -s tests -v`.

On Omarchy, validate the manifest and run `qmllint -I "${OMARCHY_PATH:-$HOME/.local/share/omarchy}/shell" BarWidget.qml` with the installed shell imports. After enabling, use `printf 'test' | wl-copy`, then test browser copy, terminal copy, file copy, image copy, `wl-copy --clear`, rapid repeats, horizontal and vertical bar positions, and disable/re-enable. The indicator should remain hidden until a clipboard update and disappear two seconds after the last eligible event. Check `qs log` for errors if it does not show up.

The offline checks do not replace a live Wayland/Quickshell test.

## References

- [Omarchy plugin development guide](https://plugins.omarchy.org/develop.html)
- [Omarchy shell reference](https://github.com/omacom/omarchy/blob/quattro/docs/omarchy-shell.md)
- [wl-paste manual](https://man.archlinux.org/man/wl-paste.1.en)
- [Quickshell Process](https://quickshell.org/docs/v0.3.1/types/Quickshell.Io/Process/)
