{
  images,
  lib,
  ...
}:
{
  base = "flexbox";
  title = "VictoriaMetrics";
  description = "A fast, cost-effective, and scalable time-series database and monitoring solution.";
  channels = {
    live = {
      name = "victoriametrics";
      public = true;
    };
    dev = {
      name = "victoriametrics-e2f9b613.dev";
    };
  };
  cover = lib.hashedCover ./cover.png;
  categories = [
    "cloud"
    "observability"
  ];
  playground = {
    networks = [
      {
        name = "local";
        subnet = "172.16.0.0/24";
      }
    ];
    machines = [
      {
        name = "victoriametrics";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
          }
        ];
        drives = [
          {
            source = images.default.passthru.imageRef;
            mount = "/";
          }
        ];
        network.interfaces = [
          { network = "local"; }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "4GiB";
        };
      }
    ];
    tabs = [
      {
        id = "terminal";
        kind = "terminal";
        name = "victoriametrics";
        machine = "victoriametrics";
      }
      {
        id = "http-port-vmui";
        kind = "http-port";
        name = "vmui";
        machine = "victoriametrics";
        number = 18428;
      }
    ];
    initTasks = { };
    initConditions = { };
  };
}
