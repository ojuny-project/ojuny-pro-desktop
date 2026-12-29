{ lib }:
let
  googleDarkBase16 = {
    base00 = "1d1f21";
    base01 = "282a2e";
    base02 = "373b41";
    base03 = "969896";
    base04 = "b4b7b4";
    base05 = "c5c8c6";
    base06 = "e0e0e0";
    base07 = "ffffff";
    base08 = "cc342b";
    base09 = "f96a38";
    base0A = "fba922";
    base0B = "198844";
    base0C = "3971ed";
    base0D = "3971ed";
    base0E = "a36ac7";
    base0F = "3971ed";
  };

  googleDark = googleDarkBase16 // {
    withHashtag = builtins.mapAttrs (_: value: "#${value}") googleDarkBase16;
  };

  gnomeAccents = {
    blue = "3584e4";
    teal = "2190a4";
    green = "3a944a";
    yellow = "c88800";
    orange = "ed5b00";
    red = "e62d42";
    pink = "d56199";
    purple = "9141ac";
    slate = "6f8396";
  };

  accentFor =
    color:
    let
      normalized = lib.removePrefix "#" (lib.toLower (toString color));
      matches = builtins.filter (name: gnomeAccents.${name} == normalized) (
        builtins.attrNames gnomeAccents
      );
    in
    if matches == [ ] then "blue" else builtins.head matches;
in
{
  inherit googleDark googleDarkBase16 gnomeAccents accentFor;
  googleDarkAccent = accentFor googleDark.base0D;
}
