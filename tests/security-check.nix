{ lib, pkgs, self, inputs, system, ... }:
let
  allowlist = import ../lib/extension-allowlist.nix;
  extensions = import ../lib/extensions.nix { inherit pkgs; };
  themes = import ../lib/themes.nix { inherit lib; };
  desktopLib = import ../lib/desktop.nix { inherit lib pkgs; };

  packageChecks = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      id: meta:
      ''test -d ${extensions.resolve id}/share/gnome-shell/extensions/${meta.uuid}''
    ) allowlist
  );
in
{
  checks = {
    allowlist-pinned = pkgs.runCommand "check-ojuny-pro-allowlist" { } ''
      ${packageChecks}
      touch $out
    '';

    runner-executables = pkgs.runCommand "check-ojuny-pro-runners" { } ''
      test -x ${self.packages.${system}.default}/bin/ojuny-pro-desktop-default
      test -x ${self.packages.${system}."windows-like"}/bin/ojuny-pro-desktop-windows-like
      test -x ${self.packages.${system}."macos-like"}/bin/ojuny-pro-desktop-macos-like
      touch $out
    '';

    google-dark-default =
      assert themes.googleDark.base00 == "1d1f21";
      assert themes.googleDarkAccent == "blue";
      assert desktopLib.defaultConfig.theme.colorScheme == "prefer-dark";
      pkgs.runCommand "check-ojuny-pro-google-dark" { } ''
        touch $out
      '';

    no-account-changes = pkgs.runCommand "check-ojuny-pro-no-account-changes" {
      nativeBuildInputs = [ pkgs.gnugrep ];
    } ''
      if grep -qE 'users\.users|users\.mutableUsers' \
        ${../modules/nixos.nix} ${../modules/home-manager.nix}; then
        echo "the desktop modules must not define accounts" >&2
        exit 1
      fi
      touch $out
    '';

    no-remote-listener = pkgs.runCommand "check-ojuny-pro-no-remote-listener" {
      nativeBuildInputs = [ pkgs.gnugrep ];
    } ''
      grep -q 'gnome-remote-desktop.enable = false' ${../modules/nixos.nix}
      grep -q 'gnome-user-share.enable = false' ${../modules/nixos.nix}
      touch $out
    '';
  };
}
