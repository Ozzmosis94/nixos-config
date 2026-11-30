{ pkgs, lib, username, stateVersion, hostFeatures, ... }:
{
  imports = [ ./modules ];

  nixpkgs.config.allowUnfree = true;

  home = {
    inherit username stateVersion;
    homeDirectory = "/home/${username}";
    packages = with pkgs; [
      microfetch
      unzip
      zip
    ] ++ lib.optionals hostFeatures.desktop.kde.enable [
      telegram-desktop
      libreoffice
      hunspell
      hunspellDicts.ru_RU
    ] ++ lib.optionals hostFeatures.programs.electron.enable [
      nodejs
      (lib.hiPrio corepack)
    ];
  };
}
