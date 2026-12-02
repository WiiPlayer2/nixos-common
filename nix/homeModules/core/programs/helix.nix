{ lib, pkgs, ... }:
let
  inherit (lib)
    mkDefault
    ;
in
{
  programs.helix = {
    enable = true;
    extraPackages = with pkgs; [
      nil
    ];

    languages.language-server.omnisharp.timeout = 60;
  };

  home.sessionVariables = {
    EDITOR = mkDefault "hx";
    VISUAL = mkDefault "hx";
  };
}
