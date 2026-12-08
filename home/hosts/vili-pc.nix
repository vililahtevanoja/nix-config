{ pkgs, ... }:
{
  home.packages = with pkgs; [
    typst
    just
    bubblewrap
    herdr
  ];
}
