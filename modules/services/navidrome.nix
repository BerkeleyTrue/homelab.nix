{
  flake.modules.nixos.navidrome = {config, ...}: let
    name = "navidrome";
    public_url = config.traefik.public_url;
    host = "127.0.0.1";
    port = 4533;
  in {
    services.navidrome = {
      enable = true;
      # Primary group (not supplementary) so access survives the unit's
      # PrivateUsers=true, which maps only the service's own uid/gid.
      group = "music";
      settings = {
        Address = host;
        Port = port;
        # Library populated by yubal; bind-mounted read-only by the module.
        MusicFolder = config.services.yubal.musicDir;
        DataFolder = "/mnt/storage/${name}";
      };
    };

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
