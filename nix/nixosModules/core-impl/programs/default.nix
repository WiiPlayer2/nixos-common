{ pkgs, lib, ... }:
let
  inherit (lib)
    mkDefault
    ;
in
{
  environment.systemPackages = with pkgs; [
    lshw
    pciutils
    (pkgs.callPackage ./_scripts/nix-cleanup.nix { })
    btop
    htop
    vulnix
  ];

  programs = {
    pay-respects.enable = mkDefault true;
    tmux = {
      enable = true;
      clock24 = true;
      escapeTime = 0; # ms
      newSession = true;
      extraConfig = ''
        set -g allow-passthrough on
        set -g mouse on
      '';
    };
  };
}
