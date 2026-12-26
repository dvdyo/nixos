{ config, ... }:
{
  # Authorize keys per-host via:
  #   users.users.<name>.openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];
  services.sshguard.enable = true;

  services.openssh = {
    enable = true;
    startWhenNeeded = false;
    openFirewall = false;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = [ config.my.user.name ];
    };
  };

  # Restrict SSH to tailscale0 instead of exposing port 22 on untrusted Wi-Fi.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
}
