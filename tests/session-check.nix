{ lib, pkgs, self, inputs, system, ... }:
let
  mkSessionCheck =
    preset:
    pkgs.runCommand "check-ojuny-pro-session-${preset}" {
      nativeBuildInputs = [
        pkgs.coreutils
        pkgs.dbus
        pkgs.gnugrep
        pkgs.xvfb-run
      ];
    } ''
      export HOME="$TMPDIR/home"
      export XDG_RUNTIME_DIR="$TMPDIR/run"
      mkdir -p "$HOME" "$XDG_RUNTIME_DIR"
      chmod 700 "$XDG_RUNTIME_DIR"
      export OJUNY_PRO_HEADLESS=1
      set +e
      timeout 25 xvfb-run -a ${self.packages.${system}.${preset}}/bin/ojuny-pro-desktop-${preset} > session.log 2>&1
      status=$?
      set -e
      if [ "$status" -ne 124 ] && [ "$status" -ne 143 ]; then
        cat session.log
        echo "the GNOME shell session exited before the timeout" >&2
        exit 1
      fi
      if grep -E 'Extension (arcmenu@arcmenu.com|just-perfection-desktop@just-perfection):' session.log; then
        cat session.log
        echo "an allowlisted extension failed to load" >&2
        exit 1
      fi
      ls "$XDG_RUNTIME_DIR"/ojuny-pro-desktop-${preset}-*/config/dconf/user >/dev/null
      touch $out
    '';
in
{
  checks = {
    session-headless = mkSessionCheck "windows-like";
    session-headless-macos-like = mkSessionCheck "macos-like";
  };
}
