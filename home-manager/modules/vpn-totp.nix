{ config, pkgs, lib, ... }:
let
  readProfile = ''
    profileFile="''${XDG_CONFIG_HOME:-$HOME/.config}/vpn-totp/connection"
    if [[ ! -r "$profileFile" ]]; then
      printf 'VPN profile UUID is missing: %s\n' "$profileFile" >&2
      exit 1
    fi

    uuid=$(< "$profileFile")
    if [[ ! "$uuid" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
      printf 'Invalid VPN profile UUID in %s\n' "$profileFile" >&2
      exit 1
    fi
  '';

  vpnUp = pkgs.writeShellApplication {
    name = "vpn-up";
    runtimeInputs = with pkgs; [
      networkmanager
      oath-toolkit
      gnupg
      coreutils
    ];

    text = readProfile + ''
      secretFile="''${XDG_DATA_HOME:-$HOME/.local/share}/vpn/totp.gpg"
      if [[ ! -r "$secretFile" ]]; then
        printf 'Encrypted TOTP key is missing: %s\n' "$secretFile" >&2
        exit 1
      fi
      if [[ -z "''${XDG_RUNTIME_DIR:-}" || ! -d "$XDG_RUNTIME_DIR" ]]; then
        printf 'A user runtime directory is required.\n' >&2
        exit 1
      fi
      if [[ ! -t 0 ]]; then
        printf 'Run vpn-up in an interactive terminal to unlock the TOTP key.\n' >&2
        exit 1
      fi

      GPG_TTY=$(tty)
      export GPG_TTY

      otp=$(gpg --quiet --pinentry-mode loopback --no-symkey-cache --decrypt "$secretFile" \
        | oathtool --totp --base32 -)
      if [[ ! "$otp" =~ ^[0-9]{6}$ ]]; then
        printf 'Expected a six-digit TOTP code.\n' >&2
        exit 1
      fi

      umask 077
      passFile=$(mktemp "$XDG_RUNTIME_DIR/vpn-totp.XXXXXXXX")
      trap 'rm -f -- "$passFile"' EXIT

      printf 'vpn.secrets.password:%s\n' "$otp" > "$passFile"
      unset otp

      nmcli connection up uuid "$uuid" passwd-file "$passFile"
    '';
  };

  vpnDown = pkgs.writeShellApplication {
    name = "vpn-down";
    runtimeInputs = [ pkgs.networkmanager ];
    text = readProfile + ''
      nmcli connection down uuid "$uuid"
    '';
  };
in
{
  options.my.programs.vpnTotp.enable = lib.mkEnableOption "interactive VPN TOTP commands";

  config = lib.mkIf config.my.programs.vpnTotp.enable {
    home.packages = with pkgs; [
      gnupg
      oath-toolkit
      vpnUp
      vpnDown
    ];
  };
}
