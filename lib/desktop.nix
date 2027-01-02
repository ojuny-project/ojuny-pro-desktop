{ lib, pkgs }:
let
  presets = import ./presets.nix { inherit lib; };
  allowlist = import ./extension-allowlist.nix;
  extensions = import ./extensions.nix { inherit pkgs; };
  branding = import ./branding.nix;
  themes = import ./themes.nix { inherit lib; };

  stringArray = values:
    if values == [ ] then
      lib.gvariant.mkEmptyArray lib.gvariant.type.string
    else
      values;

  panelElements = appMenu: windowList: builtins.toJSON {
    "0" = [
      { element = "showAppsButton"; visible = appMenu; position = "stackedTL"; }
      { element = "activitiesButton"; visible = false; position = "stackedTL"; }
      { element = "leftBox"; visible = true; position = "stackedTL"; }
      { element = "taskbar"; visible = windowList; position = "stackedTL"; }
      { element = "centerBox"; visible = true; position = "stackedBR"; }
      { element = "rightBox"; visible = true; position = "stackedBR"; }
      { element = "dateMenu"; visible = true; position = "stackedBR"; }
      { element = "systemMenu"; visible = true; position = "stackedBR"; }
      { element = "desktopButton"; visible = true; position = "stackedBR"; }
    ];
  };

  defaultConfig = {
    preset = "default";
    layout = {
      dock = {
        enable = null;
        position = null;
        autoHide = null;
      };
      panel = {
        enable = null;
        position = null;
        appMenu = null;
        windowList = null;
      };
      overview.hotCorner = null;
      workspaces.dynamic = null;
    };
    keybindings.preset = null;
    theme = {
      accentColor = null;
      colorScheme = "prefer-dark";
      font = "Cantarell 11";
      documentFont = "Cantarell 11";
      monospaceFont = "Adwaita Mono 11";
      cursorTheme = "Adwaita";
      cursorSize = 24;
    };
    wallpaper = {
      preset = branding.defaultPreset;
      image = null;
    };
    stylix.enable = true;
    extensions = {
      enable = [ ];
      disable = [ ];
      settings = { };
    };
    defaultApps = [ ];
    favoriteApps = [ ];
    defaultBrowser = null;
    screenLock = {
      enable = true;
      delay = 0;
    };
    screenBlank.delay = 300;
    animations.enable = true;
    accessibility = {
      largeText = false;
      alwaysShowScrollbars = false;
    };
  };

  mkWithPalette =
    { cfg, palette ? themes.googleDark }:
    let
      cfg' = defaultConfig // cfg;
      preset = presets.${cfg'.preset};
      wallpaperFile = import ./mk-wallpaper.nix { inherit lib pkgs; } {
        name = cfg'.wallpaper.preset;
        preset = branding.wallpapers.${cfg'.wallpaper.preset};
        colors = palette;
        image = cfg'.wallpaper.image;
      };
      wallpaperUri = "file://${wallpaperFile}";
      accentColor =
        if cfg'.theme.accentColor != null then
          cfg'.theme.accentColor
        else
          themes.accentFor (palette.base0D or themes.googleDark.base0D);
      keybindingsPreset =
        presets.${if cfg'.keybindings.preset != null then cfg'.keybindings.preset else cfg'.preset};

      baseExtensions = (preset.extensions or [ ]) ++ cfg'.extensions.enable;
      dockApplied =
        if cfg'.layout.dock.enable == true then
          lib.unique (baseExtensions ++ [ "dash-to-dock" ])
        else if cfg'.layout.dock.enable == false then
          builtins.filter (id: id != "dash-to-dock") baseExtensions
        else
          baseExtensions;
      panelApplied =
        if cfg'.layout.panel.enable == true then
          lib.unique (dockApplied ++ [ "dash-to-panel" ])
        else if cfg'.layout.panel.enable == false then
          builtins.filter (id: id != "dash-to-panel") dockApplied
        else
          dockApplied;
      enabledExtensions = builtins.filter (id: !(builtins.elem id cfg'.extensions.disable)) panelApplied;
      extensionUuids = map (id: allowlist.${id}.uuid) enabledExtensions;
      extensionPackages = map (id: extensions.resolve id) enabledExtensions;

      dockOverrides =
        lib.optionalAttrs (cfg'.layout.dock.position != null) {
          dock-position = lib.toUpper cfg'.layout.dock.position;
        }
        // lib.optionalAttrs (cfg'.layout.dock.autoHide != null) {
          autohide = cfg'.layout.dock.autoHide;
          dock-fixed = !cfg'.layout.dock.autoHide;
          intellihide = false;
        };
      panelOverrides =
        lib.optionalAttrs (cfg'.layout.panel.position != null) {
          panel-position = lib.toUpper cfg'.layout.panel.position;
        }
        // lib.optionalAttrs (cfg'.layout.panel.appMenu != null || cfg'.layout.panel.windowList != null) {
          panel-element-positions = panelElements
            (if cfg'.layout.panel.appMenu != null then cfg'.layout.panel.appMenu else true)
            (if cfg'.layout.panel.windowList != null then cfg'.layout.panel.windowList else true);
        };
      extensionOverrides = {
        "org/gnome/shell/extensions/dash-to-dock" = dockOverrides;
        "org/gnome/shell/extensions/dash-to-panel" = panelOverrides;
      };
      extensionUserSettings = lib.mapAttrs' (
        id: settings:
        lib.nameValuePair allowlist.${id}.dconfPath settings
      ) (lib.filterAttrs (id: _: builtins.elem id enabledExtensions) cfg'.extensions.settings);

      rawSettings =
        lib.recursiveUpdate
          (lib.recursiveUpdate
            (lib.recursiveUpdate preset.dconf keybindingsPreset.keybindings)
            {
              "org/gnome/desktop/interface" = {
                accent-color = accentColor;
                color-scheme = cfg'.theme.colorScheme;
                font-name = cfg'.theme.font;
                document-font-name = cfg'.theme.documentFont;
                monospace-font-name = cfg'.theme.monospaceFont;
                cursor-theme = cfg'.theme.cursorTheme;
                cursor-size = lib.gvariant.mkInt32 cfg'.theme.cursorSize;
                enable-animations = cfg'.animations.enable;
                overlay-scrolling = !cfg'.accessibility.alwaysShowScrollbars;
                text-scaling-factor = if cfg'.accessibility.largeText then 1.25 else 1.0;
              }
              // lib.optionalAttrs (cfg'.layout.overview.hotCorner != null) {
                enable-hot-corners = cfg'.layout.overview.hotCorner;
              };
              "org/gnome/desktop/background" = {
                picture-uri = wallpaperUri;
                picture-uri-dark = wallpaperUri;
                picture-options = "zoom";
                color-shading-type = "solid";
              };
              "org/gnome/desktop/screensaver" = {
                picture-uri = wallpaperUri;
                lock-enabled = cfg'.screenLock.enable;
                lock-delay = lib.gvariant.mkUint32 cfg'.screenLock.delay;
              };
              "org/gnome/desktop/session" = {
                idle-delay = lib.gvariant.mkUint32 cfg'.screenBlank.delay;
              };
              "org/gnome/desktop/privacy" = {
                report-technical-problems = false;
                send-software-usage-stats = false;
              };
              "org/gnome/shell" = {
                enabled-extensions = stringArray extensionUuids;
                disabled-extensions = stringArray [ ];
                allow-extension-installation = false;
              } // lib.optionalAttrs (cfg'.favoriteApps != [ ]) {
                favorite-apps = stringArray cfg'.favoriteApps;
              };
            }
            // lib.optionalAttrs (cfg'.layout.workspaces.dynamic != null) {
              "org/gnome/mutter" = {
                dynamic-workspaces = cfg'.layout.workspaces.dynamic;
              };
            })
          extensionOverrides
        // extensionUserSettings;
      dconfSettings = lib.filterAttrs (_: section: section != { }) rawSettings;
    in
    {
      inherit
        accentColor
        enabledExtensions
        extensionPackages
        wallpaperFile
        wallpaperUri
        ;
      dconfSettings = lib.filterAttrs (_: section: section != { }) rawSettings;
      dconfLocks = [
        "/org/gnome/shell/enabled-extensions"
        "/org/gnome/shell/disabled-extensions"
        "/org/gnome/shell/allow-extension-installation"
      ];
    };
in
{
  inherit defaultConfig;
  mk = cfg: mkWithPalette { inherit cfg; };
  inherit mkWithPalette;
}
