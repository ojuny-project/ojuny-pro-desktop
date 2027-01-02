{ lib, pkgs, self, inputs, system, ... }:
let
  desktopLib = import ../lib/desktop.nix { inherit lib pkgs; };
  toDconf = import ../lib/to-dconf.nix { inherit lib; };
  presets = import ../lib/presets.nix { inherit lib; };
  themes = import ../lib/themes.nix { inherit lib; };

  mkPresetCheck =
    id:
    let
      data = desktopLib.mkWithPalette {
        cfg = desktopLib.defaultConfig // { preset = id; };
        palette = themes.googleDark;
      };
      keyfile = pkgs.writeText "ojuny-pro-${id}-dconf" (toDconf.toKeyfile data.dconfSettings);
    in
    assert builtins.isAttrs data.wallpaperFile;
    pkgs.runCommand "check-ojuny-pro-preset-${id}" {
      nativeBuildInputs = [
        pkgs.dconf
        pkgs.gnugrep
      ];
    } ''
      mkdir -p keyfiles
      cp ${keyfile} keyfiles/00-ojuny
      dconf compile db keyfiles
      test -s db
      grep -q '\[org/gnome/desktop/interface\]' keyfiles/00-ojuny
      grep -q 'ojuny-pro-default.png' keyfiles/00-ojuny
      touch $out
    '';
in
{
  checks =
    lib.listToAttrs (
      map (id: lib.nameValuePair "preset-${id}" (mkPresetCheck id)) (builtins.attrNames presets)
    )
    // {
      presets-inventory =
        assert builtins.attrNames presets == [
          "default"
          "macos-like"
          "windows-like"
        ];
        assert presets.windows-like.extensions == [
          "dash-to-panel"
          "arcmenu"
        ];
        assert presets.macos-like.extensions == [
          "dash-to-dock"
          "arcmenu"
          "just-perfection"
        ];
        assert presets.default.extensions == [ ];
        assert presets.windows-like.dconf."org/gnome/shell/extensions/dash-to-panel".hide-overview-on-startup == true;
        assert presets.macos-like.dconf."org/gnome/shell/extensions/dash-to-dock".disable-overview-on-startup == true;
        assert (
          let
            defaultDesktop = desktopLib.mkWithPalette {
              cfg = desktopLib.defaultConfig;
              palette = themes.googleDark;
            };
            favoriteDesktop = desktopLib.mkWithPalette {
              cfg = desktopLib.defaultConfig // {
                favoriteApps = [ "firefox.desktop" "org.gnome.Nautilus.desktop" ];
              };
              palette = themes.googleDark;
            };
          in
          !(defaultDesktop.dconfSettings."org/gnome/shell" ? favorite-apps)
          && favoriteDesktop.dconfSettings."org/gnome/shell".favorite-apps == [
            "firefox.desktop"
            "org.gnome.Nautilus.desktop"
          ]
          && !(builtins.elem "/org/gnome/shell/favorite-apps" favoriteDesktop.dconfLocks)
        );
        pkgs.runCommand "check-ojuny-pro-presets-inventory" { } ''
          touch $out
        '';
    };
}
