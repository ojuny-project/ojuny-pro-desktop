{ self, inputs, ... }:
let
  lib = inputs.nixpkgs.lib;
in
{
  flake = {
    nixosModules.default = self.modules.nixos.ojuny-pro-desktop;
    homeManagerModules.default = self.modules.homeManager.ojuny-pro-desktop;
    homeModules.default = self.modules.homeManager.ojuny-pro-desktop;
    layoutPresets = import ../../lib/presets.nix { inherit lib; };
    extensionAllowlist = import ../../lib/extension-allowlist.nix;
    wallpaperPresets = (import ../../lib/branding.nix).wallpapers;
  };
}
