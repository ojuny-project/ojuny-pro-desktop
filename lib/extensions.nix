{ pkgs }:
let
  allowlist = import ./extension-allowlist.nix;

  patchScriptFor =
    meta:
    pkgs.lib.optionalString (meta.patchGnome51 or false) ''
      menuButton="$out/share/gnome-shell/extensions/${meta.uuid}/menuButton.js"
      substituteInPlace "$menuButton" \
        --replace-fail "import * as PointerWatcher from 'resource:///org/gnome/shell/ui/pointerWatcher.js';" "const PointerWatcher = { getPointerWatcher: () => ({ addWatch: (interval, callback) => GLib.timeout_add(GLib.PRIORITY_DEFAULT, interval, () => { const [x, y] = global.get_pointer(); callback(x, y); return GLib.SOURCE_CONTINUE; }), _removeWatch: id => GLib.source_remove(id) }) };"
    '';
in
rec {
  inherit allowlist;

  ids = builtins.attrNames allowlist;

  resolve =
    id:
    if allowlist ? ${id} then
      let
        meta = allowlist.${id};
        extensionPackage = pkgs.gnomeExtensions.${meta.package};
        shellMajor = pkgs.lib.versions.major pkgs.gnome-shell.version;
        patchScript = patchScriptFor meta;
      in
      if meta.patchShellVersion or false then
        pkgs.runCommand "${extensionPackage.name}-gnome-shell-${shellMajor}" {
          nativeBuildInputs = [ pkgs.jq ];
        } ''
          cp -r ${extensionPackage} "$out"
          chmod -R u+w "$out"
          metadata="$out/share/gnome-shell/extensions/${meta.uuid}/metadata.json"
          jq --arg major "${shellMajor}" \
            '."shell-version" = ((."shell-version" // []) + [$major] | unique)' \
            "$metadata" > "$metadata.new"
          mv "$metadata.new" "$metadata"
          ${patchScript}
        ''
      else
        extensionPackage
    else
      throw "ojuny-pro-desktop: extension '${id}' is not in the reviewed allowlist";

  packages = ids: map resolve ids;

  uuids = ids: map (id: allowlist.${id}.uuid) ids;
}
