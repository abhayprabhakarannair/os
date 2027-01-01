{ pkgs, theme, ... }:
let
  inherit (theme.palette)
    base
    panel
    inactive
    focus
    text
    bright
    alert
    ;

  # Four styles only, the full package is 1.2 GB
  iosevka = pkgs.runCommandLocal "iosevka-term" { } ''
    install -Dm444 -t $out/share/fonts \
      ${pkgs.nerd-fonts.iosevka-term}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFont-{Regular,Italic,Bold,BoldItalic}.ttf
  '';

  # Prebuilt Papirus with grey folders. Its own color option takes minutes to build.
  papirus = pkgs.runCommandLocal "papirus-grey" { } ''
    mkdir -p $out/share/icons && cd $out/share/icons
    cp -r --no-preserve=mode ${pkgs.papirus-icon-theme}/share/icons/Papirus{,-Dark} .
    find Papirus/*/places ! -name '*-blue*' -lname '*-blue*' | while read -r link; do
      target=$(readlink "$link")
      ln -sf "''${target/-blue/-grey}" "$link"
    done
    sed -i 's/#333333/#9e9e9e/' Papirus/*/devices/computer.svg # Too dark to see
  '';
in
{
  imports = [
    ./mango
    ./clipboard.nix
    ./lock.nix
    ./wallpaper.nix
  ];

  home.packages = [
    iosevka
    pkgs.jq
    pkgs.libnotify
  ]; # Last two for menu.sh
  fonts.fontconfig.defaultFonts.monospace = [ "IosevkaTerm Nerd Font" ];

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  gtk = {
    enable = true;
    font = {
      name = "monospace";
      size = 11;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = papirus;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "kitty -e";
        icon-theme = "Papirus-Dark";
      };
      border = {
        width = 2;
        radius = 0;
      };
      colors = {
        background = "${panel}ff";
        text = "${text}ff";
        prompt = "${bright}ff";
        input = "${text}ff";
        match = "${bright}ff";
        selection = "${bright}ff";
        selection-text = "${base}ff";
        selection-match = "${inactive}ff";
        border = "${focus}ff";
      };
    };
  };

  # Keyring without a password, the disk is encrypted already
  systemd.user.tmpfiles.rules = [
    "f %h/.local/share/keyrings/login.keyring 0600 - - - [keyring]\\ndisplay-name=Login\\n"
  ];

  services.poweralertd = {
    enable = true;
    extraArgs = [
      "-i"
      "line power"
    ]; # Battery only
  };

  services.udiskie = {
    enable = true;
    tray = "never";
  };

  services.mako = {
    enable = true;
    settings = {
      background-color = "#${panel}";
      text-color = "#${text}";
      border-color = "#${focus}";
      border-size = 1;
      progress-color = "over #${inactive}";
      layer = "overlay"; # Show over fullscreen apps
      "urgency=critical".border-color = "#${alert}";
      "category=power.update".default-timeout = 5000;
    };
  };
}
