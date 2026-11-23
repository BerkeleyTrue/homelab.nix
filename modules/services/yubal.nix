{inputs, ...}: {
  flake.modules.nixos.yubal = {config, ...}: let
    name = "yubal";
    public_url = config.traefik.public_url;
    host = "127.0.0.1";
    port = 8000;
    # Shared with navidrome: yubal writes here, navidrome reads.
    musicDir = "/mnt/storage/music";
    musicGroup = "music";
  in {
    imports = [inputs.yubal.nixosModules.default];

    services.yubal = {
      enable = true;
      inherit host port musicDir;
      stateDir = "/mnt/storage/${name}";
      # Primary group is the shared music group so downloaded files
      # (UMask 0027 -> 0640/0750) are group-readable by navidrome.
      group = musicGroup;
    };

    users.groups.${musicGroup} = {};

    # musicDir lives outside stateDir, so the yubal module won't create it.
    systemd.tmpfiles.rules = [
      "d ${musicDir} 2750 ${config.services.yubal.user} ${musicGroup} - -"
    ];

    services.traefik.dynamicConfigOptions.http.services.${name} = {
      loadBalancer = {
        servers = [{url = "http://${host}:${toString port}";}];
        passHostHeader = true;
      };
    };

    services.traefik.dynamicConfigOptions.http.routers.${name} = {
      entrypoints = "web";
      service = name;
      rule = "Host(`${name}.${public_url}`)";

      middlewares = ["ssl-redirect" "ssl-header"];
    };

    services.traefik.dynamicConfigOptions.http.routers."${name}-secure" = {
      entrypoints = "secureweb";
      service = name;
      rule = "Host(`${name}.${public_url}`)";

      middlewares = ["default-headers"];
      tls.certResolver = "letsencrypt";
    };
  };
}
