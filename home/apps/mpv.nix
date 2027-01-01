{ pkgs, theme, ... }:
let
  inherit (theme.palette)
    base
    text
    bright
    alert
    ;
in
{
  programs.mpv = {
    enable = true;
    scripts = [
      pkgs.mpvScripts.uosc
      pkgs.mpvScripts.thumbfast
    ];
    config = {
      hwdec = "auto-safe";
      osd-bar = false;
    };
    scriptOpts.uosc.color = "foreground=${bright},foreground_text=${base},background=${base},background_text=${text},error=${alert}";
  };
}
