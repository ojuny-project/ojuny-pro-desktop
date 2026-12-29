{ self, inputs, ... }:
{
  perSystem = { pkgs, lib, system, ... }:
    let
      testModules = [
        ../../tests/presets-check.nix
        ../../tests/modules-check.nix
        ../../tests/security-check.nix
        ../../tests/session-check.nix
      ];
      results = lib.foldl' (
        acc: file:
        acc
        // (import file {
          inherit
            lib
            pkgs
            self
            inputs
            system
            ;
        }).checks
      ) { } testModules;
    in
    {
      checks = results // {
        default = pkgs.linkFarm "ojuny-pro-desktop-checks" (
          lib.mapAttrsToList (name: path: {
            inherit name path;
          }) results
        );
      };
    };
}
