{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.jemand771.office-utils.enable = lib.mkEnableOption "office utils";
  config = lib.mkIf config.jemand771.office-utils.enable {
    environment.systemPackages = with pkgs; [
      kdePackages.kcalc
      libreoffice-qt
      kdePackages.kolourpaint
      krita
      spotify
      spotify-tray
      teams-for-linux
      texliveFull
      vlc
    ];
    fonts.packages = [
      pkgs.comic-neue
      pkgs.nerd-fonts.jetbrains-mono
    ];
  };
}
