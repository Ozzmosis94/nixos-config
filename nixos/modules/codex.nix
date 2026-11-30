{ config, inputs, pkgs, lib, ... }:
{
  options.my.programs.codex.enable = lib.mkEnableOption "Codex CLI";

  config = lib.mkIf config.my.programs.codex.enable {
    environment.systemPackages = [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
    ];
  };
}
