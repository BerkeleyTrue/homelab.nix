{
  inputs,
  ...
}: {
  # Shared base for the Raspberry Pi 4 hosts: hardware support, the aarch64
  # SD-card image builder, and the workarounds their image builds need.
  flake.modules.nixos.rpiSdImage = {
    modulesPath,
    ...
  }: {
    imports = [
      inputs.nixos-hardware.nixosModules.raspberry-pi-4
      # Provides 'config.system.build.sdImage' plus the root + /boot/firmware
      # filesystems.
      (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ];

    nixpkgs.hostPlatform = "aarch64-linux";
    nixpkgs.config.allowUnfree = true;

    # The sd-image / all-hardware module list names kernel modules (e.g.
    # dw-hdmi) that the Raspberry Pi kernel does not build, which makes
    # makeModulesClosure fail with "modprobe: FATAL: Module ... not found".
    # Tolerate the missing ones instead of aborting the image build.
    nixpkgs.overlays = [
      (final: prev: {
        makeModulesClosure = args:
          prev.makeModulesClosure (args // {allowMissing = true;});
      })
    ];
  };
}
