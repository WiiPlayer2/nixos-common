{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkForce
    mkMerge
    mkOption
    types
    mapAttrsToList
    warn
    ;

  yaml = pkgs.formats.yaml { };

  cfgSettings = config.services.crowdsec.settings;

  mapSettingsAttrsToList = mapAttrsToList (name: cfg: cfg // { inherit name; });

  byNameOption = mkOption {
    type = types.lazyAttrsOf yaml.type;
    default = { };
  };
in
{
  options.services.crowdsec.settings = {
    notificationsByName = byNameOption;
    profilesByName = byNameOption;
  };

  config = mkMerge [
    {
      services.crowdsec.settings = {
        notifications = mapSettingsAttrsToList cfgSettings.notificationsByName;
        profiles = mapSettingsAttrsToList cfgSettings.profilesByName;
      };
    }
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
          settings = {
            profilesByName.default_remediation = {
              filters = [
                "Alert.Remediation == true"
              ];
              decisions = [
                {
                  duration = "4h";
                  type = "ban";
                }
              ];
              duration_expr = warn "crowdsec duration_expr currently contains escape sequence %% which should not be needed on current nixpkgs" "Sprintf('%%dh', (GetDecisionsCount(Alert.GetValue()) + 1) * 4)";
              notifications = [ "file" ];
              on_success = "break";
            };

            notificationsByName.file = {
              type = "file";
              log_level = "info";
              format = ''
                {{range . -}}
                { "time": "{{.StopAt}}", "program": "crowdsec", "alert": {{. | toJson }} }
                {{ end -}}
              '';
              log_path = "/tmp/crowdsec_alerts.json";
              rotate = {
                enabled = true;
                max_size = 10; # MB
                max_files = 5;
                max_age = 5;
                compress = true;
              };
            };
          };
        };

        crowdsec-firewall-bouncer.enable = true;
      };

      systemd.services.firewall.reloadIfChanged = mkForce false; # reload doesn't trigger the firewall bouncer to restart which messes with the blocked IPs
    }
  ];
}
