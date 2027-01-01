{
  pkgs,
  theme,
  user,
  ...
}:
let
  session = pkgs.writeShellScript "start-mango" ''
    export XDG_SESSION_TYPE=wayland
    exec ${pkgs.mango}/bin/mango
  '';
in
{
  # Caps Lock is Ctrl in the login screen and consoles, mango.conf does the desktop
  services.xserver.xkb.options = "ctrl:nocaps";
  console.useXkbConfig = true;
  console.colors = theme.ansi;
  programs.dconf.enable = true;

  programs.mango.enable = true;
  systemd.packages = [ pkgs.mango ];

  services.greetd = {
    useTextGreeter = true;
    enable = true;
    settings = {
      # The disk password is the login, tuigreet is for after a log out
      initial_session = {
        command = "${session}";
        user = user.name;
      };
      default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${session}";
    };
  };

  services.blueman.enable = true;
  services.gnome.gnome-keyring.enable = true;

  programs.thunar.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  environment.etc."tuigreet/config.toml".text = ''
    [theme]
    container = "black"
    border = "darkgray"
    text = "gray"
    time = "gray"
    title = "white"
    greet = "gray"
    prompt = "white"
    input = "gray"
    action = "gray"
    button = "white"
  '';
}
