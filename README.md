# ojuny-pro-desktop

GNOME desktop layer for Ojuny Pro and a component of `ojuny-pro-template`. It turns structured options into a configured GNOME session, exports one NixOS module and one Home Manager module, and provides a runnable nested session for each layout preset.

## Requirements

- Nix with flakes enabled.
- NixOS with GNOME or Home Manager on an existing GNOME system.
- A Wayland-capable GNOME Shell. The runnable session uses `gnome-shell --nested --wayland` where supported and `gnome-shell --devkit` on GNOME 49 and newer.
- Stylix is imported by the modules and enabled by default with the Google Dark base16 scheme.

## Install

Add the flake input and the NixOS module:

```nix
{
  inputs.ojuny-pro-desktop.url = "github:ojuny-project/ojuny-pro-desktop";

  outputs = { nixpkgs, ojuny-pro-desktop, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      modules = [
        ojuny-pro-desktop.nixosModules.default
        {
          desktop.ojuny.pro.enable = true;
          desktop.ojuny.pro.preset = "default";
        }
      ];
    };
  };
}
```

Choose `default`, `windows-like`, or `macos-like` for `desktop.ojuny.pro.preset`. All three presets use nine workspaces with `<Super>1` through `<Super>9` switching workspaces. The Windows-like preset uses a bottom taskbar with ArcMenu as the Start menu and Windows-style window, snap, and Task View keybindings. The macOS-like preset uses a top bar with Just Perfection hiding Activities and moving the clock right, a bottom dock, ArcMenu standalone runner on `<Super>space` as a Spotlight-style search, and macOS-style application, window, close, minimize, and workspace keybindings. The single NixOS module wires GNOME, GDM, portals, the dconf database, the reviewed extension packages, and the security defaults. Presets do not change the account model or install a remote access listener.

## Try a layout preset

Run a disposable nested GNOME Shell session with temporary XDG directories:

```sh
nix run .#default
nix run .#windows-like
nix run .#macos-like
```

Each runner creates its own dconf database from the same preset and option renderer used by the modules, exposes the allowlisted extension packages through `XDG_DATA_DIRS`, and starts GNOME Shell inside `dbus-run-session`.

## Outputs

- `packages.<system>.default`: runnable session for the `default` preset.
- `packages.<system>.windows-like`: runnable session for the `windows-like` preset.
- `packages.<system>.macos-like`: runnable session for the `macos-like` preset.
- `nixosModules.default`: single NixOS module with `desktop.ojuny.pro.preset`.
- `homeManagerModules.default` and `homeModules.default`: Home Manager module with the same options.
- `layoutPresets`: versioned preset definitions shared with the template.
- `extensionAllowlist`: reviewed extension metadata and UUIDs, including Dash to Panel, Dash to Dock, and ArcMenu.
- `wallpaperPresets`: bundled wallpaper definitions copied from `ojuny-desktop`.
- `apps.ci`: runs `nix flake check`.
- `checks.<system>`: preset, module, security, and headless session checks.

## Stylix and Google Dark

The modules import the Stylix NixOS and Home Manager modules. With `desktop.ojuny.pro.stylix.enable = true` (the default), `stylix.base16Scheme` defaults to Google Dark from `lib/themes.nix`, `stylix.polarity` defaults to `dark`, and `stylix.image` defaults to the selected Ojuny Pro wallpaper. The selected wallpaper is recolored from the copied `ojuny-desktop` source image using the active palette and the fill mapping in `lib/branding.nix`, so it follows changes to `stylix.base16Scheme`. Stylix's GNOME target applies the shell theme, and the generated dconf database sets the GNOME accent, dark color scheme, fonts, cursor, background, and lock screen settings.

Override `stylix.base16Scheme` or `stylix.image` with normal priority to replace the defaults. Set `desktop.ojuny.pro.stylix.enable = false` to disable Stylix while keeping the Google Dark GNOME fallback values.

## Limits

- The Home Manager session entry lives at `$profile/share/wayland-sessions/ojuny-pro-<preset>.desktop`. GDM and LightDM do not scan the user profile, so symlink it into `/usr/share/wayland-sessions` or use the NixOS module as the primary path.
- Extensions are limited to the reviewed allowlist in `lib/extension-allowlist.nix` and resolved from the pinned `nixpkgs` `gnomeExtensions` set. The modules set `org/gnome/shell/allow-extension-installation` to `false` and lock the allowlist keys on NixOS.
- The modules do not define users, accounts, or remote access services. They disable GNOME Remote Desktop, GNOME Online Accounts, GNOME User Share, and the GNOME browser connector.
- The default wallpaper and all wallpaper presets are copied from `ojuny-desktop`.

## Documentation

- [docs/options.md](docs/options.md): every option and its default.
- [docs/presets.md](docs/presets.md): exact contents of each layout preset.
- [docs/extensions.md](docs/extensions.md): reviewed extension allowlist and reasons.
- [docs/design.md](docs/design.md): how the session is generated, themed, and run.
