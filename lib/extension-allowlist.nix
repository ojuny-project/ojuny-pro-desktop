{
  dash-to-panel = {
    uuid = "dash-to-panel@jderose9.github.com";
    package = "dash-to-panel";
    dconfPath = "org/gnome/shell/extensions/dash-to-panel";
    reason = "Provides the bottom panel, application menu, and taskbar window list for the Windows-like layout.";
  };

  dash-to-dock = {
    uuid = "dash-to-dock@micxgx.gmail.com";
    package = "dash-to-dock";
    dconfPath = "org/gnome/shell/extensions/dash-to-dock";
    reason = "Provides the bottom dock and top status bar for the macOS-like layout.";
  };

  arcmenu = {
    uuid = "arcmenu@arcmenu.com";
    package = "arcmenu";
    dconfPath = "org/gnome/shell/extensions/arcmenu";
    patchShellVersion = true;
    patchGnome51 = true;
    reason = "Provides the Windows-style Start menu launcher for the windows-like layout.";
  };

  just-perfection = {
    uuid = "just-perfection-desktop@just-perfection";
    package = "just-perfection";
    dconfPath = "org/gnome/shell/extensions/just-perfection";
    reason = "Hides the Activities button and moves the clock and indicators right for the macOS-like top bar.";
  };
}
