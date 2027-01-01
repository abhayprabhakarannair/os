let
  palette = {
    base = "0f1012";
    panel = "1b1c1f";
    inactive = "343639";
    focus = "767980";
    muted = "9da0a7";
    text = "bfc1c6";
    bright = "cbcdd3";
    alert = "d59a9a";
  };
  inherit (palette)
    base
    focus
    text
    bright
    alert
    ;
  ansi = [
    base
    alert
    "aabca6"
    "c9bb9e"
    "a2b4ca"
    "b9aaca"
    "9cbcbf"
    text
    focus
    "e0abab"
    "b9cbb6"
    "d4c8af"
    "b2c2d4"
    "cbbcd6"
    "adcacc"
    bright
  ];
in
{
  inherit palette ansi;

  render =
    file:
    builtins.replaceStrings (map (name: "@${name}@") (
      builtins.attrNames palette
    )) (builtins.attrValues palette) (builtins.readFile file);
}
