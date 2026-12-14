{
  self,
  inputs,
  ...
}: let
  username = "bt";
  system = "aarch64-linux";
in {
  flake.modules.nixos.graff = {
    lib,
    pkgs,
    modulesPath,
    ...
  }: {
    imports = [
      inputs.nixos-hardware.nixosModules.raspberry-pi-4
      (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ];

    homelab.hostName = "graff";
    homelab.username = username;
    nixpkgs.hostPlatform = system;
    nixpkgs.config.allowUnfree = true;
    system.stateVersion = "26.05";

    # Arducam OV5647
    hardware.deviceTree.overlays = [
      {
        name = "ov5647";
        dtboFile = "${pkgs.raspberrypifw}/share/raspberrypi/boot/overlays/ov5647.dtbo";
      }
    ];

    # The Arducam OV5647 is a CSI sensor driven by
    # libcamera pipeline as /dev/video0, which ustreamer then serves as MJPEG
    # over HTTP
    systemd.services.camera = {
      description = "µStreamer MJPEG stream of the OV5647 CSI camera";
      after = ["network.target"];
      wantedBy = ["multi-user.target"];

      serviceConfig = {
        ExecStart = lib.concatStringsSep " " [
          "${pkgs.libcamera}/bin/libcamerify"
          "${pkgs.ustreamer}/bin/ustreamer"
          "--host=0.0.0.0"
          "--port=8080"
          "--resolution=1296x972"
          "--desired-fps=15"
        ];
        Restart = "always";
        RestartSec = 5;

        DynamicUser = true;
        # Access to /dev/video*, /dev/media*, /dev/dma_heap/* and /dev/vchiq.
        SupplementaryGroups = ["video"];
        NoNewPrivileges = true;
      };
    };

    networking.firewall.allowedTCPPorts = [8080];
  };

  flake.modules.nixos.graff-traefik = {config, ...}: let
    domain = "graff.${config.traefik.public_url}";
  in {
    # uses Tailscale DNS to reach host
    services.traefik.dynamicConfigOptions = {
      http.services.graff.loadBalancer = {
        servers = [{url = "http://graff:8080";}];
        passHostHeader = true;
      };

      http.routers.graff = {
        entrypoints = "web";
        rule = "Host(`${domain}`)";
        middlewares = ["ssl-redirect" "ssl-header"];
        service = "graff";
      };

      http.routers.graff-secure = {
        entrypoints = "secureweb";
        rule = "Host(`${domain}`)";
        middlewares = ["default-headers"];
        tls.certResolver = "letsencrypt";
        service = "graff";
      };
    };
  };

  configurations.nixos.graff = {
    modules = with self.modules.nixos; [
      base
      graff
    ];
  };
}
