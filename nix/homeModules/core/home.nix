{ lib, ... }:
with lib;
{
  home = {
    stateVersion = mkDefault "26.05";
    sessionPath = [
      "$HOME/.local/bin"
    ];
  };
}
