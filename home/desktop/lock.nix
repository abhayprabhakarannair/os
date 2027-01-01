{ pkgs, theme, ... }:
let
  inherit (theme.palette)
    base
    panel
    focus
    muted
    text
    alert
    ;
  # The pause gives it time to cover the screen before sleep
  lock = "${pkgs.hyprlock}/bin/hyprlock & ${pkgs.coreutils}/bin/sleep 1";
  screen = state: "${pkgs.wlopm}/bin/wlopm --${state} '*'";

  caffeine = pkgs.writeShellApplication {
    name = "caffeine";
    runtimeInputs = [
      pkgs.libnotify
      pkgs.procps
      pkgs.util-linux
      pkgs.wlinhibit
    ];
    text = ''
      if pkill -x wlinhibit; then
        notify-send -t 3000 "Caffeine off"
      else
        setsid -f wlinhibit
        notify-send -t 3000 "Caffeine on"
      fi
    '';
  };
in
{
  home.packages = [ caffeine ];

  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = lock;
      }
      {
        timeout = 330;
        command = screen "off";
        resumeCommand = screen "on";
      }
      {
        timeout = 900;
        command = "${pkgs.systemd}/bin/systemd-ac-power || ${pkgs.systemd}/bin/systemctl suspend";
      }
    ];
    events = {
      before-sleep = lock;
      after-resume = screen "on";
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      auth.fingerprint.enabled = false;
      animations.enabled = false;
      general.immediate_render = true; # Lock first, then load the wallpaper
      background = {
        path = "~/.config/wallpaper";
        color = "rgb(${base})";
      };
      input-field = {
        size = "400, 50";
        rounding = 0;
        outline_thickness = 2;
        inner_color = "rgb(${panel})";
        outer_color = "rgb(${focus})";
        check_color = "rgb(${muted})";
        fail_color = "rgb(${alert})";
        font_color = "rgb(${text})";
        font_family = "monospace";
        fade_on_empty = false;
        placeholder_text = "Locked";
      };
    };
  };
}
