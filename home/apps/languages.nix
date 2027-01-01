{ pkgs, ... }: {
  home.packages = [
    pkgs.cargo
    pkgs.clippy
    pkgs.gcc # Rust links with it
    pkgs.rust-analyzer
    pkgs.rustc
    pkgs.rustfmt
    pkgs.nil
    pkgs.nixfmt
    pkgs.nodejs
    pkgs.typescript
    pkgs.typescript-language-server
  ];
}
