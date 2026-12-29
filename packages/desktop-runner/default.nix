{
  lib,
  pkgs,
  presetId,
}:
let
  desktopLib = import ../../lib/desktop.nix { inherit lib pkgs; };
  desktop = desktopLib.mkWithPalette {
    cfg = desktopLib.defaultConfig // {
      preset = presetId;
    };
    palette = (import ../../lib/themes.nix { inherit lib; }).googleDark;
  };
  toDconf = import ../../lib/to-dconf.nix { inherit lib; };
  allowlist = import ../../lib/extension-allowlist.nix;

  dconfFile = pkgs.writeText "ojuny-pro-desktop-${presetId}-dconf" (
    toDconf.toKeyfile desktop.dconfSettings
  );

  extensionData = pkgs.runCommand "ojuny-pro-desktop-${presetId}-extensions" { } ''
    mkdir -p "$out/share/gnome-shell/extensions"
    ${lib.concatStringsSep "\n" (
      lib.zipListsWith (
        id: extensionPackage:
        let
          uuid = allowlist.${id}.uuid;
        in
        ''ln -s ${extensionPackage}/share/gnome-shell/extensions/${uuid} "$out/share/gnome-shell/extensions/${uuid}"''
      ) desktop.enabledExtensions desktop.extensionPackages
    )}
  '';

  inner = pkgs.writeShellApplication {
    name = "ojuny-pro-desktop-${presetId}-inner";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.dconf
      pkgs.gnome-shell
      pkgs.gnugrep
    ];
    text = ''
      dconf load / < ${dconfFile}
      if [ ! -S /run/dbus/system_bus_socket ]; then
        export DBUS_SYSTEM_BUS_ADDRESS="''${DBUS_SESSION_BUS_ADDRESS}"
      fi
      if gnome-shell --help 2>&1 | grep -q -- '--nested'; then
        exec gnome-shell --nested --wayland "$@"
      elif [ "''${OJUNY_PRO_HEADLESS:-0}" = "1" ]; then
        exec gnome-shell --headless "$@"
      else
        exec gnome-shell --devkit "$@"
      fi
    '';
  };

  runner = pkgs.writeShellApplication {
    name = "ojuny-pro-desktop-${presetId}";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.dbus
    ];
    text = ''
      root="''${XDG_RUNTIME_DIR:-/tmp}/ojuny-pro-desktop-${presetId}-$$"
      export XDG_CONFIG_HOME="$root/config"
      export XDG_STATE_HOME="$root/state"
      export XDG_CACHE_HOME="$root/cache"
      export XDG_DATA_HOME="$root/data"
      mkdir -p "$XDG_CONFIG_HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME" "$XDG_DATA_HOME"
      export XDG_DATA_DIRS="${extensionData}/share:${pkgs.dconf}/share:${pkgs.gnome-session}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
      export XDG_CURRENT_DESKTOP=GNOME
      export XDG_SESSION_DESKTOP=gnome
      export XDG_SESSION_TYPE=wayland
      export GSETTINGS_BACKEND=dconf

      if [ ! -e /run/opengl-driver ]; then
        export __EGL_VENDOR_LIBRARY_FILENAMES="${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json''${__EGL_VENDOR_LIBRARY_FILENAMES:+:$__EGL_VENDOR_LIBRARY_FILENAMES}"
        export GBM_BACKENDS_PATH="${pkgs.mesa}/lib/gbm''${GBM_BACKENDS_PATH:+:$GBM_BACKENDS_PATH}"
        export LIBGL_DRIVERS_PATH="${pkgs.mesa}/lib/dri''${LIBGL_DRIVERS_PATH:+:$LIBGL_DRIVERS_PATH}"
        export LIBGL_ALWAYS_SOFTWARE="''${LIBGL_ALWAYS_SOFTWARE:-1}"
        export MESA_LOADER_DRIVER_OVERRIDE=llvmpipe
      fi

      exec ${pkgs.dbus}/bin/dbus-run-session --config-file=${pkgs.dbus}/share/dbus-1/session.conf -- ${inner}/bin/ojuny-pro-desktop-${presetId}-inner "$@"
    '';
  };
in
runner // {
  meta = (runner.meta or { }) // {
    mainProgram = "ojuny-pro-desktop-${presetId}";
  };
}
