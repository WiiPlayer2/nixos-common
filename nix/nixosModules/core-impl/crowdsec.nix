{
  services = {
    crowdsec = {
      enable = true;
      autoUpdateService = true;
      hub = {
        collections = [ "crowdsecurity/linux" ];
      };
    };

    crowdsec-firewall-bouncer.enable = true;
  };
}
