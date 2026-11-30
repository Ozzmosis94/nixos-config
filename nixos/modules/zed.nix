{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    zed-editor
    nixd
    nixfmt
    package-version-server
  ];
}
