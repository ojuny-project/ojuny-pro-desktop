# ojuny-pro-desktop design

## Overview

ojuny-pro-desktop is the GNOME desktop layer for Ojuny Pro. It is consumed by `ojuny-pro-template` as a flake input and exports one NixOS module, one Home Manager module, versioned layout preset data, the reviewed extension allowlist, wallpaper presets, and three runnable session packages. It does not contain a host, account, disk layout, or installer.

## Option namespace

All options live under `desktop.ojuny.pro.*` and are declared once in `lib/options.nix`, which both modules import. The single NixOS export is `nixosModules.default`; the preset is the `desktop.ojuny.pro.preset` option, not a separate module per preset.

## Preset and dconf rendering

`lib/presets.nix` contains the `default`, `windows-like`, and `macos-like` presets. Each has a version, label, description, extension ids, keybinding sections, and layout dconf settings. `lib/desktop.nix` selects the preset, applies option overrides for dock, panel, overview, workspaces, and keybindings, merges extension settings and the allowlist check, applies wallpaper and Google Dark or Stylix palette values, and adds security defaults:

- screen lock enabled with `lock-delay`
- idle screen blanking delay
- privacy telemetry flags disabled
- `allow-extension-installation = false`
- no remote desktop or file-sharing settings enabled

The result contains `dconfSettings`, `dconfLocks`, the enabled extension ids and UUIDs, the resolved extension packages, the wallpaper path and URI, and the chosen accent color. The selected wallpaper is generated with `lib/mk-wallpaper.nix` and `lib/mk-recolored-image.nix`, which run `lib/recolor-wallpaper.py` over the copied `ojuny-desktop` source image using the fills mapping in `lib/branding.nix` and the active palette. The resulting image therefore changes when `stylix.base16Scheme` changes and uses Google Dark by default. The values are chosen so `lib/generators.toDconfINI` and Home Manager's `dconf.settings` accept them: strings, booleans, floats, and lists are plain, and integer values use `lib.gvariant.mkInt32` or `lib.gvariant.mkUint32`.

`lib/to-dconf.nix` converts the same nested settings attribute set to a dconf keyfile with `lib.gvariant.mkValue`. The runner uses this keyfile; the modules pass the attribute set directly to `programs.dconf.profiles.user.databases` and `dconf.settings`.

## Stylix theming and Google Dark

`lib/themes.nix` defines the Google Dark base16 palette (`#1d1f21` base00 through `#3971ed` base0F) and maps a palette's base0D to a GNOME accent name. The modules import `inputs.stylix.nixosModules.stylix` or `inputs.stylix.homeModules.stylix`. When `desktop.ojuny.pro.stylix.enable` is true they force `stylix.enable`, set `stylix.base16Scheme` to the Google Dark base16 attrset, set `stylix.image` to the selected wallpaper, and set `stylix.polarity` to `dark`, overriding host Stylix settings while enabled. Stylix's GNOME target handles the GNOME Shell theme and GDM-related theming; the generated dconf supplies the GNOME accent, color scheme, fonts, cursor, background, lock screen, and security defaults. In Home Manager, the generated dconf omits the background, color-scheme, and font keys so Stylix's GNOME target owns those without conflicting definitions. When Stylix is disabled, the renderer still uses the Google Dark palette for the GNOME fallback values.

## NixOS module

`modules/nixos.nix` is the single NixOS module. It overrides the `gnome-session.sessions` output so the GNOME session entry runs a small launcher that stops `graphical-session.target` and resets failed user units before executing `gnome-session`. This lets the GNOME session start when a previous Mango, KDE or other session left `graphical-session.target` active in the persistent per-user systemd manager. When enabled the module:

- enables `services.desktopManager.gnome` and GDM with the configured Wayland setting
- writes `programs.dconf.profiles.user.databases` with the rendered settings and allowlist locks
- installs the resolved extension packages and configured application packages in `environment.systemPackages`
- enables portals through the GNOME desktop module and sets `xdg.portal.enable`
- disables `services.gnome.gnome-remote-desktop`, `gnome-online-accounts`, `gnome-user-share`, and `gnome-browser-connector`
- configures Stylix defaults for Google Dark

The module does not define users or account options.

## Home Manager module

`modules/home-manager.nix` shares the same option surface. It writes the rendered settings to `dconf.settings`, installs the resolved extension packages and application packages in `home.packages`, and installs a session entry package at `$profile/share/wayland-sessions/ojuny-pro-<preset>.desktop`. GDM and LightDM do not scan the user profile, so that session entry is not visible to them unless linked into `/usr/share/wayland-sessions`; the NixOS module is the primary path. The module imports the Stylix Home Manager module and applies the same Google Dark defaults.

## Runnable preset packages

`packages/desktop-runner/default.nix` builds one package per preset. Each runner creates a temporary root under `${XDG_RUNTIME_DIR:-/tmp}`, sets `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, `XDG_CACHE_HOME`, and `XDG_DATA_HOME` inside it, builds an extension data directory with symlinks for the allowed extension UUIDs, and generates the preset dconf keyfile. It adds the extension data, dconf service files, and gnome-session data to `XDG_DATA_DIRS`, sets `XDG_CURRENT_DESKTOP=GNOME`, `XDG_SESSION_DESKTOP=gnome`, and `XDG_SESSION_TYPE=wayland`, and applies the software GL fallback when `/run/opengl-driver` is absent.

The runner executes `dbus-run-session`, loads the keyfile with `dconf load /`, and launches GNOME Shell. On GNOME versions that still support `--nested`, it runs `gnome-shell --nested --wayland`. GNOME 49 and newer removed `--nested` and provide `gnome-shell --devkit` for a nested development-shell session; the runner selects `--devkit` there. Setting `OJUNY_PRO_HEADLESS=1` selects `gnome-shell --headless` for the workspace check. When no system D-Bus socket is available in the sandbox, it points `DBUS_SYSTEM_BUS_ADDRESS` at the session bus.

## Checks

`modules/flake/checks.nix` composes the test modules:

- `presets-check.nix`: each preset keyfile compiles with `dconf compile` and the preset inventory matches.
- `modules-check.nix`: NixOS and Home Manager evaluation for every preset, plus the disabled state, including GNOME enablement, security service overrides, Google Dark scheme, Stylix settings, and the wrapped GNOME session entry.
- `security-check.nix`: allowlist packages contain their UUID directories, preset runners are executable, Google Dark defaults are present, modules do not define accounts, and the remote access and file-sharing services are disabled.
- `session-check.nix`: runs the `windows-like` preset runner in headless GNOME Shell mode under Xvfb and checks that the session stays alive and writes the temporary dconf database.
