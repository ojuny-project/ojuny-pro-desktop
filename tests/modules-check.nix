{ lib, pkgs, self, inputs, system, ... }:
let
  presets = import ../lib/presets.nix { inherit lib; };
  presetNames = builtins.attrNames presets;

  nixosFor =
    preset:
    (inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        self.nixosModules.default
        ({ ... }: {
          system.stateVersion = "26.05";
          desktop.ojuny.pro.enable = true;
          desktop.ojuny.pro.preset = preset;
        })
      ];
    }).config;

  nixosDisabled =
    (inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        self.nixosModules.default
        ({ ... }: {
          system.stateVersion = "26.05";
          desktop.ojuny.pro.enable = false;
        })
      ];
    }).config;

  hmFor =
    preset:
    (inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      modules = [
        self.homeManagerModules.default
        ({ ... }: {
          home.username = "fixture";
          home.homeDirectory = "/home/fixture";
          home.stateVersion = "26.05";
          desktop.ojuny.pro.enable = true;
          desktop.ojuny.pro.preset = preset;
        })
      ];
    }).config;

  hmDisabled =
    (inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      modules = [
        self.homeManagerModules.default
        ({ ... }: {
          home.username = "fixture";
          home.homeDirectory = "/home/fixture";
          home.stateVersion = "26.05";
          desktop.ojuny.pro.enable = false;
        })
      ];
    }).config;

  mkJsonCheck = name: value:
    pkgs.writeText "check-ojuny-pro-${name}" (builtins.toJSON value);

  wrappedGnomeSession =
    c:
    let
      matching = builtins.filter (
        p: (p.providedSessions or [ ]) == [ "gnome" ]
      ) c.services.displayManager.sessionPackages;
    in
    assert lib.length matching == 1;
    builtins.head matching;

  nixosChecks = lib.listToAttrs (
    map (
      preset:
      let
        c = nixosFor preset;
        gnomeSession = wrappedGnomeSession c;
        gnomeSessionWrapped = lib.hasInfix "ojuny-pro-gnome-sessions" gnomeSession.name;
      in
      lib.nameValuePair "nixos-${preset}" (
        assert gnomeSessionWrapped;
        mkJsonCheck "nixos-${preset}" {
          inherit preset;
          gnome = c.services.desktopManager.gnome.enable;
          gdm = c.services.displayManager.gdm.enable;
          remoteDesktop = c.services.gnome.gnome-remote-desktop.enable;
          onlineAccounts = c.services.gnome.gnome-online-accounts.enable;
          userShare = c.services.gnome.gnome-user-share.enable;
          stylix = c.stylix.enable;
          scheme = c.stylix.base16Scheme.base00;
          dconfDatabaseCount = builtins.length c.programs.dconf.profiles.user.databases;
          inherit gnomeSessionWrapped;
        }
      )
    ) presetNames
  );

  hmChecks = lib.listToAttrs (
    map (
      preset:
      let
        c = hmFor preset;
      in
      lib.nameValuePair "hm-${preset}" (mkJsonCheck "hm-${preset}" {
        inherit preset;
        dconfShell = c.dconf.settings ? "org/gnome/shell";
        stylix = c.stylix.enable;
        scheme = c.stylix.base16Scheme.base00;
        packageCount = builtins.length c.home.packages;
      })
    ) presetNames
  );
in
{
  checks =
    nixosChecks
    // hmChecks
    // {
      gnome-session-entry =
        let
          c = nixosFor "default";
          gnomeSession = wrappedGnomeSession c;
        in
        pkgs.runCommand "check-ojuny-pro-gnome-session-entry" {
          nativeBuildInputs = [ pkgs.gnugrep ];
        } ''
          test -f ${gnomeSession}/share/wayland-sessions/gnome.desktop
          grep -q '^Exec=.*ojuny-pro-gnome-session' ${gnomeSession}/share/wayland-sessions/gnome.desktop
          touch $out
        '';

      modules-disabled = mkJsonCheck "modules-disabled" {
        nixosEnable = nixosDisabled.desktop.ojuny.pro.enable;
        nixosDconfUser = nixosDisabled.programs.dconf.profiles ? user;
        hmEnable = hmDisabled.desktop.ojuny.pro.enable;
        hmDconfShell = hmDisabled.dconf.settings ? "org/gnome/shell";
      };

      favorite-apps =
        let
          c = nixosFor "default";
          hm = hmFor "default";
          nixosShell = builtins.head c.programs.dconf.profiles.user.databases;
          hmShell = hm.dconf.settings."org/gnome/shell";
        in
        assert c.desktop.ojuny.pro.favoriteApps == [ ];
        assert hm.desktop.ojuny.pro.favoriteApps == [ ];
        assert !(nixosShell.settings."org/gnome/shell" ? favorite-apps);
        assert !(hmShell ? favorite-apps);
        mkJsonCheck "favorite-apps" {
          nixosFavoriteApps = c.desktop.ojuny.pro.favoriteApps;
          hmFavoriteApps = hm.desktop.ojuny.pro.favoriteApps;
        };
    };
}
