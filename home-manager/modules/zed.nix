{ pkgs, ... }:
{
  # Zed and its language servers are installed by the NixOS module.
  xdg.configFile."zed/settings.json".source = (pkgs.formats.json { }).generate "zed-settings.json" {
    proxy = "socks5h://localhost:1080";
    lsp.eslint.settings.experimental.useFlatConfig = false;

    languages.Nix = {
      language_servers = [ "nixd" "!nil" ];
      format_on_save = "on";
      formatter.external.command = "nixfmt";
    };
  };
}
