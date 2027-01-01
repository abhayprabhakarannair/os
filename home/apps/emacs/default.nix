{
  config,
  lib,
  pkgs,
  theme,
  ...
}:
let
  renderTheme =
    file:
    builtins.replaceStrings (lib.imap0 (i: _: "@ansi${toString i}@") theme.ansi) theme.ansi (
      theme.render file
    );
in
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
    extraPackages = epkgs: [
      epkgs.consult
      epkgs.corfu
      epkgs.magit
      epkgs.vertico
      epkgs.nix-mode
      epkgs.markdown-mode
      epkgs.vterm
      epkgs.xclip
      (epkgs.treesit-grammars.with-grammars (g: [
        g.tree-sitter-rust
        g.tree-sitter-tsx
        g.tree-sitter-typescript
      ]))
    ];
  };

  xdg.configFile."emacs/init.el".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/home/apps/emacs/init.el";

  home.packages = [
    pkgs.fd # Search tools for Consult
    pkgs.ripgrep
    # Emacs loads default.el by itself, after init.el
    (pkgs.writeTextDir "share/emacs/site-lisp/default.el" (renderTheme ./graphite.el.in))
  ];
}
