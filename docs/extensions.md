# Extension allowlist

GNOME extensions are restricted to the reviewed allowlist in `lib/extension-allowlist.nix`. Every entry resolves through the pinned `nixpkgs` `gnomeExtensions` set from `lib/extensions.nix`; unpinned sources and arbitrary extension installation are not supported.

| id | UUID | nixpkgs attribute | reason |
|----|------|-------------------|--------|
| `dash-to-panel` | `dash-to-panel@jderose9.github.com` | `gnomeExtensions.dash-to-panel` | Bottom panel and taskbar-style window list for the `windows-like` preset. |
| `dash-to-dock` | `dash-to-dock@micxgx.gmail.com` | `gnomeExtensions.dash-to-dock` | Bottom dock and top status bar for the `macos-like` preset. |
| `arcmenu` | `arcmenu@arcmenu.com` | `gnomeExtensions.arcmenu` | Windows-style Start menu launcher for the `windows-like` preset and the Spotlight-style standalone runner for the `macos-like` preset. |
| `just-perfection` | `just-perfection-desktop@just-perfection` | `gnomeExtensions.just-perfection` | Hides the Activities button and moves the clock to the right for the `macos-like` top bar. |

## Behavior

- Presets enable only allowlisted extensions.
- `desktop.ojuny.pro.extensions.enable` adds allowlisted extensions; `desktop.ojuny.pro.extensions.disable` removes them from the preset.
- `desktop.ojuny.pro.extensions.settings` sets per-extension dconf keys under the extension's dconf path. Values use the NixOS and Home Manager GVariant conventions; wrap ambiguous integers with `lib.gvariant.mkInt32` or `lib.gvariant.mkUint32`.
- `org/gnome/shell/allow-extension-installation` is set to `false`.
- The NixOS module locks `enabled-extensions`, `disabled-extensions`, and `allow-extension-installation` in the dconf profile.
- The check `allowlist-pinned` verifies that every allowlisted UUID directory exists in its nixpkgs extension package.
- `arcmenu` is resolved from the pinned nixpkgs package. Its metadata `shell-version` list is extended with the pinned GNOME Shell major version because the package metadata stops at GNOME 50 while the flake pins GNOME Shell 51. GNOME Shell 51 removed `resource:///org/gnome/shell/ui/pointerWatcher.js`, so the build replaces that import in `menuButton.js` with a small GLib timeout shim that calls the same pointer callback and removes the timeout the same way. The extension source otherwise stays pinned by nixpkgs.
