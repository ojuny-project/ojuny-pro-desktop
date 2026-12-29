{ ... }:
{
  perSystem = { pkgs, ... }: {
    packages = {
      default = pkgs.callPackage ../../packages/desktop-runner {
        presetId = "default";
      };
      "windows-like" = pkgs.callPackage ../../packages/desktop-runner {
        presetId = "windows-like";
      };
      "macos-like" = pkgs.callPackage ../../packages/desktop-runner {
        presetId = "macos-like";
      };
    };
  };
}
