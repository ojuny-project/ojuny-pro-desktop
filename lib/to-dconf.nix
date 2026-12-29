{ lib }:
let
  renderValue = value: toString (lib.gvariant.mkValue value);

  renderSection =
    path: settings:
    "[${path}]\n"
    + lib.concatStringsSep "\n" (
      lib.mapAttrsToList (key: value: "${key}=${renderValue value}") settings
    );

  render =
    settings:
    let
      sections = lib.mapAttrsToList renderSection settings;
    in
    lib.concatStringsSep "\n\n" sections + "\n";
in
{
  inherit render renderValue;
  toKeyfile = render;
}
