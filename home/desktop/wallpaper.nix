{ pkgs, theme, ... }: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "wallpaper";
      runtimeInputs = [
        pkgs.procps
        pkgs.swaybg
        pkgs.util-linux
      ];
      text = ''
        image=~/.config/wallpaper # The lock screen uses it too
        [ $# = 0 ] || install -m 644 "$1" "$image"
        [ -e "$image" ] || exit 0

        pkill swaybg || true
        setsid -f swaybg --mode fill --image "$image" --color '#${theme.palette.base}'
      '';
    })
  ];
}
