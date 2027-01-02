{ self, inputs, ... }:
let
  gnomeSessionOverlay = _final: prev:
    let
      launcher = prev.writeShellApplication {
        name = "ojuny-pro-gnome-session";
        runtimeInputs = [ prev.systemd ];
        text = ''
          systemctl --user stop graphical-session.target >/dev/null 2>&1 || true
          systemctl --user reset-failed >/dev/null 2>&1 || true
          exec ${prev.gnome-session}/bin/gnome-session "$@"
        '';
      };
      sessions =
        prev.runCommand "ojuny-pro-gnome-sessions-${prev.gnome-session.version}" {
          nativeBuildInputs = [ prev.gnused ];
        } ''
          mkdir -p "$out/share/wayland-sessions"
          sed \
            -e 's|^Exec=.*|Exec=${launcher}/bin/ojuny-pro-gnome-session|' \
            -e 's|^TryExec=.*|TryExec=${launcher}/bin/ojuny-pro-gnome-session|' \
            ${prev.gnome-session.sessions}/share/wayland-sessions/gnome.desktop \
            > "$out/share/wayland-sessions/gnome.desktop"
        ''
        // {
          providedSessions = [ "gnome" ];
        };
    in
    {
      gnome-session = prev.gnome-session // {
        inherit sessions;
      };
    };
in
{
  flake.modules.nixos.ojuny-pro-desktop = {
    imports = [
      self.modules.nixos.ojuny-pro-desktop-base
      inputs.stylix.nixosModules.stylix
    ];
  };

  flake.modules.nixos.ojuny-pro-desktop-base =
    { config, lib, pkgs, options, ... }:
    let
      cfg = config.desktop.ojuny.pro;
      desktopLib = import ../lib/desktop.nix { inherit lib pkgs; };
      themes = import ../lib/themes.nix { inherit lib; };
      palette =
        if cfg.stylix.enable && options ? stylix then
          config.lib.stylix.colors
        else
          themes.googleDark;
      desktop = desktopLib.mkWithPalette { inherit cfg palette; };
      appPackages =
        cfg.defaultApps
        ++ lib.optional (cfg.defaultBrowser != null) cfg.defaultBrowser;
    in
    {
      imports = [
        (import ../lib/options.nix)
      ];

      config = lib.mkIf cfg.enable (
        lib.mkMerge [
          {
            nixpkgs.overlays = [ gnomeSessionOverlay ];

            services.desktopManager.gnome.enable = lib.mkDefault true;
            services.displayManager.gdm.enable = cfg.gdm.enable;
            services.displayManager.defaultSession = lib.mkDefault "gnome";

            services.gnome.gnome-online-accounts.enable = false;
            services.gnome.gnome-remote-desktop.enable = false;
            services.gnome.gnome-user-share.enable = false;
            services.gnome.gnome-browser-connector.enable = false;

            environment.gnome.excludePackages = [ pkgs.gnome-tour ];

            programs.dconf.enable = lib.mkDefault true;
            programs.dconf.profiles.user.databases = [
              {
                settings = desktop.dconfSettings;
                locks = desktop.dconfLocks;
              }
            ];

            xdg.portal.enable = lib.mkDefault true;

            environment.systemPackages =
              desktop.extensionPackages ++ appPackages;
          }

          (lib.mkIf cfg.stylix.enable {
            stylix.enable = lib.mkForce true;
            stylix.base16Scheme = lib.mkForce themes.googleDarkBase16;
            stylix.image = lib.mkForce desktop.wallpaperFile;
            stylix.polarity = lib.mkForce "dark";
          })
        ]
      );
    };
}
