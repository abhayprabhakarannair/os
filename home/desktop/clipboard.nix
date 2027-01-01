{ pkgs, ... }:
let
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = [
      pkgs.grim
      pkgs.libnotify
      pkgs.slurp
      pkgs.wl-clipboard
    ];
    text = ''
      area=()
      if [ "''${1:-}" = region ]; then
        selection=$(slurp) || exit 0
        area=(-g "$selection")
      fi

      file="$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"
      mkdir -p "''${file%/*}"
      grim "''${area[@]}" "$file"
      wl-copy --type image/png < "$file"
      notify-send -t 3000 -i "$file" "Screenshot saved and copied" "''${file##*/}"
    '';
  };
in
{
  home.packages = [
    screenshot
    pkgs.wl-clipboard
  ];

  services.cliphist.enable = true;

  services.wl-clip-persist = {
    enable = true;
    # Skip Emacs copies, or Emacs pastes old text
    extraOptions = [
      "--all-mime-type-regex"
      "^(?!CHARACTER_POSITION).+"
    ];
  };
}
