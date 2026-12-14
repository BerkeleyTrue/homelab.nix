{self, ...}: {
  # Modules shared by every host. Host-specific modules (boot, host identity,
  # sops, snapraid, services) are listed directly in each host's config.
  flake.modules.nixos.base = {
    imports = with self.modules.nixos; [
      locale
      networking
      nix
      openssh
      security
      system
      tailscale
      user
    ];
  };
}
