{
  services = {
    crowdsec = {
      enable = true;
      hub = {
        collections = [ "crowdsecurity/linux" ];
      };
    };

    crowdsec-firewall-bouncer.enable = true;
  };
}
