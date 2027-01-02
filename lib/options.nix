{ lib, ... }:
let
  allowlist = import ./extension-allowlist.nix;
  branding = import ./branding.nix;
  types = lib.types;
  mkOption = lib.mkOption;

  extensionIds = builtins.attrNames allowlist;
  wallpaperNames = builtins.attrNames branding.wallpapers;
  accentNames = [
    "blue"
    "teal"
    "green"
    "yellow"
    "orange"
    "red"
    "pink"
    "purple"
    "slate"
  ];
in
{
  options.desktop.ojuny.pro = {
    enable = lib.mkEnableOption "Ojuny Pro GNOME desktop";

    preset = mkOption {
      type = types.enum [
        "default"
        "windows-like"
        "macos-like"
      ];
      default = "default";
      description = "Layout preset for the GNOME session.";
    };

    layout = {
      dock = {
        enable = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Enable or disable the bottom dock; null follows the selected preset.";
        };
        position = mkOption {
          type = types.nullOr (types.enum [
            "bottom"
            "left"
            "right"
          ]);
          default = null;
          description = "Dock position; null follows the selected preset.";
        };
        autoHide = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Auto-hide the dock; null follows the selected preset.";
        };
      };

      panel = {
        enable = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Enable or disable the dash-to-panel panel; null follows the selected preset.";
        };
        position = mkOption {
          type = types.nullOr (types.enum [
            "top"
            "bottom"
          ]);
          default = null;
          description = "Panel position; null follows the selected preset.";
        };
        appMenu = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Show the applications menu button; null follows the selected preset.";
        };
        windowList = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Show the taskbar window list; null follows the selected preset.";
        };
      };

      overview = {
        hotCorner = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Enable the top-left hot corner; null follows the selected preset.";
        };
      };

      workspaces = {
        dynamic = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Use dynamic workspaces; null follows the selected preset.";
        };
      };
    };

    keybindings = {
      preset = mkOption {
        type = types.nullOr (types.enum [
          "default"
          "windows-like"
          "macos-like"
        ]);
        default = null;
        description = "Keybinding preset; null follows the selected layout preset.";
      };
    };

    gdm = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable GDM for the GNOME session.";
      };
      wayland = mkOption {
        type = types.bool;
        default = true;
        description = "Use the Wayland backend for GDM.";
      };
    };

    theme = {
      accentColor = mkOption {
        type = types.nullOr (types.enum accentNames);
        default = null;
        description = "GNOME accent color; null derives the accent from the active palette.";
      };
      colorScheme = mkOption {
        type = types.enum [
          "default"
          "prefer-dark"
          "prefer-light"
        ];
        default = "prefer-dark";
        description = "GNOME interface color scheme.";
      };
      font = mkOption {
        type = types.str;
        default = "Cantarell 11";
        description = "GNOME interface font.";
      };
      documentFont = mkOption {
        type = types.str;
        default = "Cantarell 11";
        description = "GNOME document font.";
      };
      monospaceFont = mkOption {
        type = types.str;
        default = "Adwaita Mono 11";
        description = "GNOME monospace font.";
      };
      cursorTheme = mkOption {
        type = types.str;
        default = "Adwaita";
        description = "GNOME cursor theme.";
      };
      cursorSize = mkOption {
        type = types.ints.positive;
        default = 24;
        description = "GNOME cursor size in pixels.";
      };
    };

    wallpaper = {
      preset = mkOption {
        type = types.enum wallpaperNames;
        default = branding.defaultPreset;
        description = "Bundled wallpaper preset.";
      };
      image = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Custom wallpaper image path; overrides the bundled preset.";
      };
    };

    stylix = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable Stylix theming for the GNOME session and applications with override priority over host Stylix settings.";
      };
    };

    extensions = {
      enable = mkOption {
        type = types.listOf (types.enum extensionIds);
        default = [ ];
        description = "Allowlisted extensions to enable in addition to the preset.";
      };
      disable = mkOption {
        type = types.listOf (types.enum extensionIds);
        default = [ ];
        description = "Allowlisted extensions to disable from the preset.";
      };
      settings = mkOption {
        type = types.attrsOf (types.attrsOf types.anything);
        default = { };
        description = "Per-extension dconf settings keyed by allowlisted extension id.";
      };
    };

    defaultApps = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Desktop application packages installed for the session.";
    };

    favoriteApps = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "GNOME favorite desktop entry ids shown in the dock, taskbar and quick apps menu.";
    };

    defaultBrowser = mkOption {
      type = types.nullOr types.package;
      default = null;
      description = "Default browser package installed for the session.";
    };

    screenLock = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable screen locking.";
      };
      delay = mkOption {
        type = types.ints.unsigned;
        default = 0;
        description = "Seconds after blanking before locking the screen.";
      };
    };

    screenBlank = {
      delay = mkOption {
        type = types.ints.positive;
        default = 300;
        description = "Seconds of idle time before blanking the screen.";
      };
    };

    animations = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable GNOME interface animations.";
      };
    };

    accessibility = {
      largeText = mkOption {
        type = types.bool;
        default = false;
        description = "Enable GNOME large text scaling.";
      };
      alwaysShowScrollbars = mkOption {
        type = types.bool;
        default = false;
        description = "Always show scrollbars instead of overlay scrolling.";
      };
    };
  };
}
