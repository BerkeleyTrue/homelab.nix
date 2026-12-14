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

    hardware.deviceTree.overlays = [
      {
        name = "disable-wifi";
        dtboFile = "${pkgs.raspberrypifw}/share/raspberrypi/boot/overlays/disable-wifi.dtbo";
      }
    ];
  };

  configurations.nixos.scytale = {
    modules = with self.modules.nixos; [
      base
      scytale
      coredns
    ];
  };
}
