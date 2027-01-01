{ pkgs, theme, ... }: {
  xdg.configFile."mango/config.conf".text = ''
    exec_once=${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
    exec_once=mako
    exec_once=cliphist wipe
    exec_once=wallpaper
    source=/etc/nixos/home/desktop/mango/mango.conf
  ''
  + theme.render ./colors.conf.in;
}
