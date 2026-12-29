{ self, inputs, ... }:
{
  flake.modules.homeManager.ojuny-pro-desktop =
    { config, lib, pkgs, options, ... }:
    let
      cfg = config.desktop.ojuny.pro;
      desktopLib = import ../lib/desktop.nix { inherit lib pkgs; };
      presets = import ../lib/presets.nix { inherit lib; };
      themes = import ../lib/themes.nix { inherit lib; };
      palette =
        if cfg.stylix.enable && options ? stylix then
          config.lib.stylix.colors
        else
          themes.googleDark;
      desktop = desktopLib.mkWithPalette { inherit cfg palette; };

      stripStylixKeys =
        settings:
        let
          withoutBackground = builtins.removeAttrs settings [
            "org/gnome/desktop/background"
          ];
          withoutInterface = withoutBackground
          // lib.optionalAttrs (withoutBackground ? "org/gnome/desktop/interface") {
            "org/gnome/desktop/interface" = builtins.removeAttrs
              withoutBackground."org/gnome/desktop/interface"
              [
                "color-scheme"
                "font-name"
                "document-font-name"
                "monospace-font-name"
              ];
          };
        in
        lib.filterAttrs (_: section: section != { }) withoutInterface;

      dconfSettings =
        if cfg.stylix.enable then
          stripStylixKeys desktop.dconfSettings
        else
          desktop.dconfSettings;

      sessionPackage = pkgs.runCommand "ojuny-pro-desktop-session-${cfg.preset}" { } ''
        mkdir -p "$out/share/wayland-sessions"
        cat > "$out/share/wayland-sessions/ojuny-pro-${cfg.preset}.desktop" <<EOF
        [Desktop Entry]
        Name=Ojuny Pro (${presets.${cfg.preset}.label})
        Comment=Ojuny Pro GNOME session (${cfg.preset})
        Exec=env XDG_CURRENT_DESKTOP=GNOME XDG_SESSION_DESKTOP=gnome ${pkgs.gnome-session}/bin/gnome-session
        TryExec=${pkgs.gnome-session}/bin/gnome-session
        Type=Application
        DesktopNames=GNOME
        EOF
      '';

      appPackages =
        cfg.defaultApps
        ++ lib.optional (cfg.defaultBrowser != null) cfg.defaultBrowser;
    in
    {
      imports = [
        (import ../lib/options.nix)
        inputs.stylix.homeModules.stylix
      ];

      config = lib.mkIf cfg.enable (
        lib.mkMerge [
          {
            dconf.settings = dconfSettings;
            home.packages =
              desktop.extensionPackages ++ [ sessionPackage ] ++ appPackages;
          }

          (lib.mkIf cfg.stylix.enable {
            stylix.enable = lib.mkDefault true;
            stylix.base16Scheme = lib.mkDefault themes.googleDarkBase16;
            stylix.image = lib.mkDefault desktop.wallpaperFile;
            stylix.polarity = lib.mkDefault "dark";
          })
        ]
      );
    };
}
