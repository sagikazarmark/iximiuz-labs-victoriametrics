{
  images,
  lib,
  ...
}:
{
  base = "flexbox";
  title = "Observability 101";
  description = "Observable Cafe with a metrics pipeline: a second cafe, VictoriaMetrics, and vmagent, for the Observability 101 course.";
  channels = {
    live = {
      name = "observability-101";
      public = true;
    };
    dev = {
      name = "observability-101-e2f9b613.dev";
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
        id = "terminal";
        kind = "terminal";
        name = "observable-cafe";
        machine = "observable-cafe";
      }
      {
        id = "http-port-cafe";
        kind = "http-port";
        name = "Cafe";
        machine = "observable-cafe";
        number = 8080;
      }
      {
        id = "http-port-victoriametrics";
        kind = "http-port";
        name = "VictoriaMetrics";
        machine = "observable-cafe";
        number = 18428;
      }
      {
        id = "http-port-vmagent";
        kind = "http-port";
        name = "vmagent";
        machine = "observable-cafe";
        number = 18429;
      }
    ];
    initTasks = { };
    initConditions = { };
  };
}
