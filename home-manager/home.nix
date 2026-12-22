{ inputs, pkgs, lib, username, stateVersion, hostFeatures, ... }:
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
      inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.delta
      inputs.yandex-browser.packages.${pkgs.stdenv.hostPlatform.system}.yandex-browser-stable
      libreoffice
      hunspell
      hunspellDicts.ru_RU
    ] ++ lib.optionals hostFeatures.programs.electron.enable [
      nodejs
      (lib.hiPrio corepack)
    ];
  };
}
