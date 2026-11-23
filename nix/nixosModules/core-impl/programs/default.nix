{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    lshw
    pciutils
    (pkgs.callPackage ./_scripts/nix-cleanup.nix { })
    btop
    htop
  ];

  programs = {
    pay-respects.enable = true;
    tmux = {
      enable = true;
      clock24 = true;
      escapeTime = 1000; # ms = 1s
      extraConfig = ''
        set -g allow-passthrough on
        set -g mouse on
      '';
    };
  };
}
