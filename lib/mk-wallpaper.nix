{ lib, pkgs }:
{
  name,
  preset,
  colors,
  image ? null,
}:
if image != null then
  image
else
  import ./mk-recolored-image.nix { inherit lib pkgs; } {
    name = "ojuny-pro-${name}.png";
    base = preset.file;
    inherit (preset) fills;
    inherit colors;
  }
