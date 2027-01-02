{ lib }:
let
  allowlist = import ./extension-allowlist.nix;
  int32 = lib.gvariant.mkInt32;
  stringArray = values:
    if values == [ ] then
      lib.gvariant.mkEmptyArray lib.gvariant.type.string
    else
      values;
  emptyStringArray = stringArray [ ];
  workspaceCount = 9;
  workspaceBindings = lib.listToAttrs (
    map (
      n:
      lib.nameValuePair "switch-to-workspace-${toString n}" [ "<Super>${toString n}" ]
    ) (lib.range 1 workspaceCount)
  );
  applicationSwitchBindings = lib.listToAttrs (
    map (
      n:
      lib.nameValuePair "switch-to-application-${toString n}" emptyStringArray
    ) (lib.range 1 workspaceCount)
  );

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

  mkPreset =
    {
      version ? 1,
      label,
      description,
      extensions ? [ ],
      dconf ? { },
      keybindings ? { },
    }:
    {
      inherit version label description extensions keybindings;
      dconf = lib.recursiveUpdate dconf keybindings;
    };

  defaultKeybindings = {
    "org/gnome/desktop/wm/keybindings" = {
      switch-applications = [ "<Super>Tab" ];
      switch-windows = [ "<Alt>Tab" ];
      close = [ "<Alt>F4" ];
      maximize = [ "<Super>Up" ];
      unmaximize = [ "<Super>Down" ];
    } // workspaceBindings;
    "org/gnome/shell" = {
      toggle-overview = [ "<Super>" ];
    } // applicationSwitchBindings;
  };

  windowsKeybindings = {
    "org/gnome/desktop/wm/keybindings" = {
      switch-applications = emptyStringArray;
      switch-applications-backward = emptyStringArray;
      switch-windows = [ "<Alt>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" ];
      show-desktop = [ "<Super>d" ];
      close = [ "<Alt>F4" ];
      maximize = [ "<Super>Up" ];
      unmaximize = [ "<Super>Down" ];
    } // workspaceBindings;
    "org/gnome/mutter" = {
      toggle-tiled-left = [ "<Super>Left" ];
      toggle-tiled-right = [ "<Super>Right" ];
    };
    "org/gnome/shell" = {
      toggle-overview = [ "<Super>Tab" ];
    } // applicationSwitchBindings;
  };

  macosKeybindings = {
    "org/gnome/desktop/wm/keybindings" = {
      switch-applications = [ "<Super>Tab" ];
      switch-applications-backward = [ "<Shift><Super>Tab" ];
      switch-windows = [ "<Alt>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" ];
      switch-group = [ "<Super>grave" ];
      switch-group-backward = [ "<Shift><Super>grave" ];
      close = [ "<Super>w" ];
      minimize = [ "<Super>m" ];
      maximize = [ "<Super>Up" ];
      unmaximize = [ "<Super>Down" ];
      switch-to-workspace-left = [ "<Ctrl><Super>Left" ];
      switch-to-workspace-right = [ "<Ctrl><Super>Right" ];
    } // workspaceBindings;
    "org/gnome/shell" = {
      toggle-overview = [ "<Super>" ];
    } // applicationSwitchBindings;
  };

  shellSection = enabled: {
    "org/gnome/shell" = {
      enabled-extensions = stringArray enabled;
      disabled-extensions = stringArray [ ];
      allow-extension-installation = false;
    };
  };
in
{
  default = mkPreset {
    label = "Default";
    description = "Stock GNOME layout with Ojuny Pro branding, Google Dark theme, and security defaults.";
    extensions = [ ];
    keybindings = defaultKeybindings;
    dconf = {
      "org/gnome/desktop/interface" = {
        enable-hot-corners = true;
      };
      "org/gnome/mutter" = {
        dynamic-workspaces = false;
      };
      "org/gnome/desktop/wm/preferences" = {
        num-workspaces = int32 workspaceCount;
      };
    } // shellSection [ ];
  };

  windows-like = mkPreset {
    label = "Windows-like";
    description = "Bottom panel with ArcMenu Start menu and taskbar-style window list.";
    extensions = [ "dash-to-panel" "arcmenu" ];
    keybindings = windowsKeybindings;
    dconf = {
      "org/gnome/desktop/interface" = {
        enable-hot-corners = false;
      };
      "org/gnome/mutter" = {
        dynamic-workspaces = false;
      };
      "org/gnome/desktop/wm/preferences" = {
        num-workspaces = int32 workspaceCount;
      };
      "org/gnome/shell/extensions/dash-to-panel" = {
        panel-position = "BOTTOM";
        panel-size = int32 40;
        stockgs-keep-top-panel = false;
        show-activities-button = false;
        hide-overview-on-startup = true;
        panel-element-positions = panelElements false true;
      };
      "org/gnome/shell/extensions/arcmenu" = {
        menu-layout = "windows";
        menu-button-appearance = "Icon_Text";
        menu-button-text = "Start";
        menu-button-left-click-action = "ArcMenu";
        position-in-panel = "Left";
        arcmenu-hotkey = [ "Super_L" "Super_R" ];
        arcmenu-hotkey-overlay-key-enabled = true;
        windows-show-pinned-apps = true;
        windows-show-frequent-apps = true;
        show-user-avatar = false;
        show-recently-installed-apps = false;
        update-notifier-enabled = false;
        show-activities-button = false;
        dash-to-panel-standalone = false;
      };
    } // shellSection [
      allowlist.dash-to-panel.uuid
      allowlist.arcmenu.uuid
    ];
  };

  macos-like = mkPreset {
    label = "macOS-like";
    description = "Top status bar with a bottom dock, Spotlight-style search, and macOS-like keybindings.";
    extensions = [ "dash-to-dock" "arcmenu" "just-perfection" ];
    keybindings = macosKeybindings;
    dconf = {
      "org/gnome/desktop/interface" = {
        enable-hot-corners = false;
      };
      "org/gnome/mutter" = {
        dynamic-workspaces = false;
      };
      "org/gnome/desktop/wm/preferences" = {
        num-workspaces = int32 workspaceCount;
      };
      "org/gnome/shell/extensions/dash-to-dock" = {
        dock-position = "BOTTOM";
        autohide = false;
        dock-fixed = true;
        intellihide = false;
        extend-height = false;
        show-trash = true;
        show-mounts = true;
        dash-max-icon-size = int32 48;
        transparency-mode = "DEFAULT";
        disable-overview-on-startup = true;
      };
      "org/gnome/shell/extensions/arcmenu" = {
        menu-layout = "runner";
        menu-button-appearance = "None";
        runner-hotkey = [ "<Super>space" ];
        runner-hotkey-overlay-key-enabled = false;
        runner-hotkey-open-primary-monitor = true;
        runner-position = "Top";
        runner-search-display-style = "List";
        default-menu-view-runner = "Default";
        runner-show-settings-button = true;
        update-notifier-enabled = false;
        show-user-avatar = false;
      };
      "org/gnome/shell/extensions/just-perfection" = {
        activities-button = false;
        clock-menu-position = int32 1;
        clock-menu-position-offset = int32 0;
        panel-size = int32 32;
        support-notifier-type = int32 0;
      };
    } // shellSection [
      allowlist.dash-to-dock.uuid
      allowlist.arcmenu.uuid
      allowlist.just-perfection.uuid
    ];
  };
}
