{ pkgs, ... }:
{
  home.username = "cossen";
  home.homeDirectory = "/home/cossen";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    discord
    librewolf
    google-chrome
    signal-desktop
    steam
    stremio-linux-shell
  ];

  programs.home-manager.enable = true;
}
