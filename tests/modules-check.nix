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

  nixosChecks = lib.listToAttrs (
    map (
      preset:
      let
        c = nixosFor preset;
      in
      lib.nameValuePair "nixos-${preset}" (mkJsonCheck "nixos-${preset}" {
        inherit preset;
        gnome = c.services.desktopManager.gnome.enable;
        gdm = c.services.displayManager.gdm.enable;
        remoteDesktop = c.services.gnome.gnome-remote-desktop.enable;
        onlineAccounts = c.services.gnome.gnome-online-accounts.enable;
        userShare = c.services.gnome.gnome-user-share.enable;
        stylix = c.stylix.enable;
        scheme = c.stylix.base16Scheme.base00;
        dconfDatabaseCount = builtins.length c.programs.dconf.profiles.user.databases;
      })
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
      modules-disabled = mkJsonCheck "modules-disabled" {
        nixosEnable = nixosDisabled.desktop.ojuny.pro.enable;
        nixosDconfUser = nixosDisabled.programs.dconf.profiles ? user;
        hmEnable = hmDisabled.desktop.ojuny.pro.enable;
        hmDconfShell = hmDisabled.dconf.settings ? "org/gnome/shell";
      };
    };
}
