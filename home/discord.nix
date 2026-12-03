{ pkgs, ... }:

{
  home.packages = with pkgs; [
    xdg-utils
    unstable.vesktop
  ];

  asta.backup.directories = [
    "discord/.config/discord"
    "discord/.config/vesktop"
  ];
}
