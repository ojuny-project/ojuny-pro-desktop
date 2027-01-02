# Layout presets

All presets have `version = 1` and live in `lib/presets.nix`. Each preset defines the extension set, layout dconf settings, and keybinding settings. The selected preset is set with `desktop.ojuny.pro.preset`.

## default

Label: `Default`.

Stock GNOME layout with Ojuny Pro branding and the Google Dark default theme.

- Extensions: none.
- `org/gnome/desktop/interface`: `enable-hot-corners = true`.
- `org/gnome/mutter`: `dynamic-workspaces = false`.
- `org/gnome/desktop/wm/preferences`: `num-workspaces = 9`.
- `org/gnome/shell`: `enabled-extensions = []`, `disabled-extensions = []`, `allow-extension-installation = false`.
- Keybindings: `switch-applications = ["<Super>Tab"]`, `switch-windows = ["<Alt>Tab"]`, `close = ["<Alt>F4"]`, `maximize = ["<Super>Up"]`, `unmaximize = ["<Super>Down"]`, `toggle-overview = ["<Super>"]`, `switch-to-workspace-1` through `switch-to-workspace-9 = ["<Super>1"]` through `["<Super>9"]`, and `switch-to-application-1` through `switch-to-application-9` cleared.

## windows-like

Label: `Windows-like`.

Bottom panel with an ArcMenu Windows-style Start menu launcher, taskbar-style window list, and fixed workspaces.

- Extensions: `dash-to-panel` (`dash-to-panel@jderose9.github.com`) and `arcmenu` (`arcmenu@arcmenu.com`).
- `org/gnome/desktop/interface`: `enable-hot-corners = false`.
- `org/gnome/mutter`: `dynamic-workspaces = false`.
- `org/gnome/desktop/wm/preferences`: `num-workspaces = 9`.
- `org/gnome/shell/extensions/dash-to-panel`: `panel-position = "BOTTOM"`, `panel-size = 40`, `stockgs-keep-top-panel = false`, `show-activities-button = false`, `hide-overview-on-startup = true`, `panel-element-positions` hides the built-in Show Applications button and enables the taskbar element.
- `org/gnome/shell/extensions/arcmenu`: `menu-layout = "windows"`, `menu-button-appearance = "Icon_Text"`, `menu-button-text = "Start"`, `menu-button-left-click-action = "ArcMenu"`, `position-in-panel = "Left"`, `arcmenu-hotkey = ["Super_L", "Super_R"]`, `arcmenu-hotkey-overlay-key-enabled = true`, pinned and frequent apps shown, user avatar, recently installed apps, update notifier, activities button, and standalone dash-to-panel placement disabled.
- Keybindings: `switch-windows = ["<Alt>Tab"]`, `switch-windows-backward = ["<Shift><Alt>Tab"]`, `switch-applications` cleared, `show-desktop = ["<Super>d"]`, `close = ["<Alt>F4"]`, `maximize = ["<Super>Up"]`, `unmaximize = ["<Super>Down"]`, `toggle-tiled-left = ["<Super>Left"]`, `toggle-tiled-right = ["<Super>Right"]`, `toggle-overview = ["<Super>Tab"]`, `switch-to-workspace-1` through `switch-to-workspace-9 = ["<Super>1"]` through `["<Super>9"]`, and `switch-to-application-1` through `switch-to-application-9` cleared.

## macos-like

Label: `macOS-like`.

Top status bar with Activities hidden and the clock moved right, a fixed bottom dock, a Spotlight-style runner on `<Super>space`, and macOS-like keybindings.

- Extensions: `dash-to-dock` (`dash-to-dock@micxgx.gmail.com`), `arcmenu` (`arcmenu@arcmenu.com`), and `just-perfection` (`just-perfection-desktop@just-perfection`).
- `org/gnome/desktop/interface`: `enable-hot-corners = false`.
- `org/gnome/mutter`: `dynamic-workspaces = false`.
- `org/gnome/desktop/wm/preferences`: `num-workspaces = 9`.
- `org/gnome/shell/extensions/dash-to-dock`: `dock-position = "BOTTOM"`, `autohide = false`, `dock-fixed = true`, `intellihide = false`, `extend-height = false`, `show-trash = true`, `show-mounts = true`, `dash-max-icon-size = 48`, `transparency-mode = "DEFAULT"`, `disable-overview-on-startup = true`.
- `org/gnome/shell/extensions/arcmenu`: `menu-layout = "runner"`, `menu-button-appearance = "None"`, `runner-hotkey = ["<Super>space"]`, `runner-hotkey-overlay-key-enabled = false`, `runner-hotkey-open-primary-monitor = true`, `runner-position = "Top"`, `runner-search-display-style = "List"`, `default-menu-view-runner = "Default"`, settings button shown, update notifier and user avatar disabled.
- `org/gnome/shell/extensions/just-perfection`: `activities-button = false`, `clock-menu-position = 1` (right), `clock-menu-position-offset = 0`, `panel-size = 32`, `support-notifier-type = 0` (never).
- Keybindings: `switch-applications = ["<Super>Tab"]`, `switch-applications-backward = ["<Shift><Super>Tab"]`, `switch-windows = ["<Alt>Tab"]`, `switch-windows-backward = ["<Shift><Alt>Tab"]`, `switch-group = ["<Super>grave"]`, `switch-group-backward = ["<Shift><Super>grave"]`, `close = ["<Super>w"]`, `minimize = ["<Super>m"]`, `maximize = ["<Super>Up"]`, `unmaximize = ["<Super>Down"]`, `switch-to-workspace-left = ["<Ctrl><Super>Left"]`, `switch-to-workspace-right = ["<Ctrl><Super>Right"]`, `switch-to-workspace-1` through `switch-to-workspace-9 = ["<Super>1"]` through `["<Super>9"]`, `switch-to-application-1` through `switch-to-application-9` cleared, `toggle-overview = ["<Super>"]`.

## Shared rendering

`lib/desktop.nix` merges the selected preset with `desktop.ojuny.pro` overrides, the Google Dark or Stylix palette, the security defaults, the selected wallpaper, and enabled extension settings. Presets never change the application set, account model, or security baseline.

The `windows-like` and `macos-like` presets suppress the GNOME overview on startup through their panel and dock extensions. Favorite applications are controlled by `desktop.ojuny.pro.favoriteApps`: when non-empty, `lib/desktop.nix` renders `favorite-apps` in `org/gnome/shell` from that list; when empty (the default), the key is omitted and GNOME's default favorites are left untouched. The `favorite-apps` key is never locked.
