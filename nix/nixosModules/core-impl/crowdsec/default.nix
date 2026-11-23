{ lib, config, ... }:
let
  inherit (lib)
    ;
in
{
  services = {
    crowdsec = {
      enable = true;
      autoUpdateService = true;
      hub = {
        collections = [ "crowdsecurity/linux" ];
        postoverflows = [
          "crowdsecurity/auditd-nix-wrappers-whitelist-process"
        ];
      };
      settings.profiles = [
        {
          decisions = [
            {
              duration = "4h";
              type = "ban";
            }
          ];
          filters = [
            "Alert.Remediation == true && Alert.GetScope() == 'Ip'"
          ];
          notifications = [ "file_default" ];
          name = "default_ip_remediation";
          on_success = "break";
        }
        {
          decisions = [
            {
              duration = "4h";
              type = "ban";
            }
          ];
          filters = [
            "Alert.Remediation == true && Alert.GetScope() == 'Range'"
          ];
          notifications = [ "file_default" ];
          name = "default_range_remediation";
          on_success = "break";
        }
      ];
    };

    crowdsec-firewall-bouncer.enable = true;
  };

  environment.etc = {
    "crowdsec/notifications/file.yaml".source = ./notifications-file.yaml;
  };
}
