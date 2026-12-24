{
  self,
  ...
}: let
  username = "bt";
in {
  flake.modules.nixos.scytale = {
    pkgs,
    ...
  }: {
    homelab.hostName = "scytale";
    homelab.username = username;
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
      rpiSdImage
      scytale
      coredns
    ];
  };
}
