{
  self,
  inputs,
  ...
}: let
  username = "bt";
  system = "aarch64-linux";
in {
  flake.modules.nixos.scytale = {
    pkgs,
    modulesPath,
    ...
  }: {
    imports = [
      inputs.nixos-hardware.nixosModules.raspberry-pi-4
      # Provides 'config.system.build.sdImage' plus the root + /boot/firmware
      # filesystems.
      (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ];

    homelab.hostName = "scytale";
    homelab.username = username;
    nixpkgs.hostPlatform = system;
    nixpkgs.config.allowUnfree = true;
    system.stateVersion = "26.05";

    # 10.6.7.12 is handed out by a DHCP reservation on the router, keyed to
    # this host's Ethernet MAC.

    # Networking is ethernet-only (PoE).
    hardware.deviceTree.overlays = [
      {
        name = "disable-wifi";
        dtboFile = "${pkgs.raspberrypifw}/share/raspberrypi/boot/overlays/disable-wifi.dtbo";
      }
    ];
  };

  configurations.nixos.scytale = {
    modules = with self.modules.nixos;
      [
        coredns
        locale
        networking
        nix
        openssh
        scytale
        security
        tailscale
        user
      ]
      ++ [self.modules.nixos.system];
  };
}
