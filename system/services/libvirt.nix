{ config, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };

  programs.virt-manager.enable = true;

  # Keep only kvm (avoid root-equivalent libvirtd group); qemu:///system
  # remains accessible via Polkit (passwordless read-only, auth_admin_keep manage).
  users.users.${config.my.user.name}.extraGroups = [ "kvm" ];
}
