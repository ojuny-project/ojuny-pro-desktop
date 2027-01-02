# Options reference

All options are under `desktop.ojuny.pro.*` and are shared by the NixOS and Home Manager modules.

## Top level

- `desktop.ojuny.pro.enable` (bool, default: `false`): enable the Ojuny Pro GNOME desktop module.
- `desktop.ojuny.pro.preset` (enum: `default`, `windows-like`, `macos-like`, default: `default`): layout preset.

## Layout

- `desktop.ojuny.pro.layout.dock.enable` (null or bool, default: `null`): enable or disable the bottom dock; `null` follows the preset.
- `desktop.ojuny.pro.layout.dock.position` (null or enum: `bottom`, `left`, `right`, default: `null`): dock position; `null` follows the preset.
- `desktop.ojuny.pro.layout.dock.autoHide` (null or bool, default: `null`): auto-hide the dock; `null` follows the preset.
- `desktop.ojuny.pro.layout.panel.enable` (null or bool, default: `null`): enable or disable the dash-to-panel panel; `null` follows the preset.
- `desktop.ojuny.pro.layout.panel.position` (null or enum: `top`, `bottom`, default: `null`): panel position; `null` follows the preset.
- `desktop.ojuny.pro.layout.panel.appMenu` (null or bool, default: `null`): show the applications menu button; `null` follows the preset.
- `desktop.ojuny.pro.layout.panel.windowList` (null or bool, default: `null`): show the taskbar window list; `null` follows the preset.
- `desktop.ojuny.pro.layout.overview.hotCorner` (null or bool, default: `null`): enable the top-left hot corner; `null` follows the preset.
- `desktop.ojuny.pro.layout.workspaces.dynamic` (null or bool, default: `null`): use dynamic workspaces; `null` follows the preset.

## Keybindings

- `desktop.ojuny.pro.keybindings.preset` (null or enum: `default`, `windows-like`, `macos-like`, default: `null`): keybinding preset; `null` follows the layout preset.

## GDM

- `desktop.ojuny.pro.gdm.enable` (bool, default: `true`): enable GDM for the GNOME session.
- `desktop.ojuny.pro.gdm.wayland` (bool, default: `true`): use the Wayland backend for GDM.

## Theme and wallpaper

- `desktop.ojuny.pro.theme.accentColor` (null or enum: `blue`, `teal`, `green`, `yellow`, `orange`, `red`, `pink`, `purple`, `slate`, default: `null`): GNOME accent color; `null` derives the accent from the active palette (`blue` for Google Dark).
- `desktop.ojuny.pro.theme.colorScheme` (enum: `default`, `prefer-dark`, `prefer-light`, default: `prefer-dark`): GNOME interface color scheme.
- `desktop.ojuny.pro.theme.font` (string, default: `Cantarell 11`): GNOME interface font.
- `desktop.ojuny.pro.theme.documentFont` (string, default: `Cantarell 11`): GNOME document font.
- `desktop.ojuny.pro.theme.monospaceFont` (string, default: `Adwaita Mono 11`): GNOME monospace font.
- `desktop.ojuny.pro.theme.cursorTheme` (string, default: `Adwaita`): GNOME cursor theme.
- `desktop.ojuny.pro.theme.cursorSize` (positive integer, default: `24`): GNOME cursor size in pixels.
- `desktop.ojuny.pro.wallpaper.preset` (enum: `default`, `floyd`, `stripes`, `waves`, `abstract`, `retro`, `logo`, `city`, default: `default`): bundled wallpaper preset, recolored with the active palette.
- `desktop.ojuny.pro.wallpaper.image` (null or path, default: `null`): custom wallpaper image; overrides the bundled preset.

## Stylix

- `desktop.ojuny.pro.stylix.enable` (bool, default: `true`): enable Stylix theming for GNOME and applications. The modules import the Stylix NixOS and Home Manager modules and force `stylix.base16Scheme` to Google Dark, `stylix.polarity` to `dark`, and `stylix.image` to the selected wallpaper, overriding host Stylix settings while enabled.

## Extensions

- `desktop.ojuny.pro.extensions.enable` (list of allowlisted extension ids, default: `[]`): allowlisted extensions to enable in addition to the preset.
- `desktop.ojuny.pro.extensions.disable` (list of allowlisted extension ids, default: `[]`): allowlisted extensions to disable from the preset.
- `desktop.ojuny.pro.extensions.settings` (attrs of attrs of anything, default: `{}`): per-extension dconf settings keyed by allowlisted extension id.

## Applications

- `desktop.ojuny.pro.defaultApps` (list of package, default: `[]`): desktop application packages installed for the session.
- `desktop.ojuny.pro.defaultBrowser` (null or package, default: `null`): browser package installed for the session.
- `desktop.ojuny.pro.favoriteApps` (list of string, default: `[]`): GNOME favorite desktop entry ids shown in the dock, taskbar and quick apps menu. The `org/gnome/shell` `favorite-apps` key is rendered only when the list is not empty; when it is empty, GNOME's default favorites are left untouched.

## Screen and accessibility

- `desktop.ojuny.pro.screenLock.enable` (bool, default: `true`): enable screen locking.
- `desktop.ojuny.pro.screenLock.delay` (non-negative integer, default: `0`): seconds after blanking before locking.
- `desktop.ojuny.pro.screenBlank.delay` (positive integer, default: `300`): seconds of idle time before blanking.
- `desktop.ojuny.pro.animations.enable` (bool, default: `true`): enable GNOME interface animations.
- `desktop.ojuny.pro.accessibility.largeText` (bool, default: `false`): enable GNOME large text scaling.
- `desktop.ojuny.pro.accessibility.alwaysShowScrollbars` (bool, default: `false`): always show scrollbars instead of overlay scrolling.
