{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe
    ;

  script = pkgs.writeShellApplication {
    name = "crowdsec-desktop-notifications";
    runtimeInputs = with pkgs; [
      libnotify
      jq
    ];
    text = ''
      while IFS= read -r line; do
        echo "$line" | jq .
        eval "$(echo "$line" | jq -r '@sh "notify-send -u critical \(.alert.scenario) \("\(.alert.start_at) - \(.alert.stop_at)\n\(.alert.message)\n\(.alert.source)")"')"
      done < <(tail --follow=name --quiet --retry --lines=1 /tmp/crowdsec_alerts.json)
    '';
  };
in
{
  systemd.user.services.crowdsec-notifications = {
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStart = getExe script;
    };
    Unit = {

    };
  };
}
