{
  images,
  lib,
  ...
}:
{
  base = "flexbox";
  title = "Observable Cafe";
  description = "An interactive cafe for exploring metric samples, labels, counters, and gauges.";
  channels = {
    live = {
      name = "observable-cafe";
      public = true;
    };
    dev = {
      name = "observable-cafe-e2f9b613.dev";
    };
  };
  cover = lib.hashedCover ./cover.svg;
  categories = [ "observability" ];
  playground = {
    networks = [
      {
        name = "local";
        subnet = "172.16.0.0/24";
      }
    ];
    machines = [
      {
        name = "observable-cafe";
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
          ramSize = "2GiB";
        };
      }
    ];
    tabs = [
      {
        id = "http-port-cafe";
        kind = "http-port";
        name = "Cafe";
        machine = "observable-cafe";
        number = 8080;
      }
      {
        id = "http-port-cafe-admin";
        kind = "http-port";
        name = "Cafe Admin";
        machine = "observable-cafe";
        number = 8081;
      }
      {
        id = "terminal";
        kind = "terminal";
        name = "observable-cafe";
        machine = "observable-cafe";
      }
    ];
    initTasks = { };
    initConditions = { };
  };
}
