{ lib, theme, ... }:
let
  inherit (theme) ansi;
  inherit (theme.palette)
    base
    panel
    inactive
    focus
    muted
    text
    bright
    ;
in
{
  home.sessionVariables.TERMINAL = "kitty";

  programs.kitty = {
    enable = true;
    settings = {
      font_size = 10.5; # Same as Emacs (init.el)
      background = "#${panel}";
      foreground = "#${text}";
      cursor = "#${bright}";
      cursor_text_color = "#${base}";
      selection_background = "#${bright}";
      selection_foreground = "#${base}";
      active_tab_background = "#${bright}";
      active_tab_foreground = "#${base}";
      inactive_tab_background = "#${inactive}";
      inactive_tab_foreground = "#${muted}";
      active_border_color = "#${focus}";
      inactive_border_color = "#${inactive}";
      window_padding_width = 2;
    }
    // builtins.listToAttrs (lib.imap0 (i: c: lib.nameValuePair "color${toString i}" "#${c}") ansi);
  };
}
