{ pkgs, lib, hostFeatures, ... }:
{
  config = lib.mkIf hostFeatures.programs.zed.enable {
    xdg.configFile."zed/settings.json".source =
      (pkgs.formats.json { }).generate "zed-settings.json" ({
        lsp.eslint.settings.experimental.useFlatConfig = false;
        languages.Nix = {
          language_servers = [ "nixd" "!nil" ];
          format_on_save = "on";
          formatter.external.command = "nixfmt";
        };
      } // lib.optionalAttrs (hostFeatures.programs.zed.proxy != null) {
        proxy = hostFeatures.programs.zed.proxy;
      });
  };
}
