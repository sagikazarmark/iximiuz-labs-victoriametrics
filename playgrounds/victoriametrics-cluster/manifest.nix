{
  images,
  lib,
  ...
}:
{
  base = "flexbox";
  title = "VictoriaMetrics Cluster";
  description = "A multi-node VictoriaMetrics cluster with vminsert, vmselect, and vmstorage components.";
  channels = {
    live = {
      name = "victoriametrics-cluster";
      public = true;
    };
    dev = {
      name = "victoriametrics-cluster-8eacb19d.dev";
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
        name = "dev-machine";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
            welcome = ''
              Welcome to VictoriaMetrics Cluster! 🎉

              A scalable, distributed time-series database and monitoring solution.

              Cluster Architecture:
                gateway      vminsert (:8480), vmselect (:8481), vmagent (:8429)
                storage-01   vmstorage (:8482)
                storage-02   vmstorage (:8482)

              📥 Write endpoint:  http://gateway:8480/insert/0/prometheus/api/v1/write
              🔍 Query endpoint:  http://gateway:8481/select/0/prometheus
              ⚙️ vmagent config:  gateway:/etc/vmagent/scrape.yaml

              This is your development machine! 🚀

              Use this terminal to interact with the VictoriaMetrics cluster.

              More about VictoriaMetrics: https://victoriametrics.com

              Happy learning! 🚀
            '';
          }
        ];
        drives = [
          {
            source = "ubuntu-24-04";
            mount = "/";
            size = "50GiB";
          }
        ];
        network.interfaces = [
          {
            network = "local";
            address = "172.16.0.2";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "2GiB";
        };
      }
      {
        name = "gateway";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
            welcome = ''
              This is the gateway node of the VictoriaMetrics cluster.

              It runs the following components:
                vminsert  (:8480) - accepts incoming metrics and distributes them across storage nodes
                vmselect  (:8481) - queries data from storage nodes and merges results
                vmagent   (:8429) - scrapes metrics from cluster components and writes to vminsert

              Access the cluster from the dev-machine terminal.
            '';
          }
        ];
        drives = [
          {
            source = images.gateway.passthru.imageRef;
            mount = "/";
            size = "50GiB";
          }
        ];
        network.interfaces = [
          {
            network = "local";
            address = "172.16.0.10";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "3GiB";
        };
      }
      {
        name = "storage-01";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
            welcome = ''
              This is storage node 01 of the VictoriaMetrics cluster.

              It runs vmstorage (:8482), which stores time-series data on disk.

              Access the cluster from the dev-machine terminal.
            '';
          }
        ];
        drives = [
          {
            source = images.storage.passthru.imageRef;
            mount = "/";
            size = "50GiB";
          }
        ];
        network.interfaces = [
          {
            network = "local";
            address = "172.16.0.11";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "3GiB";
        };
      }
      {
        name = "storage-02";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
            welcome = ''
              This is storage node 02 of the VictoriaMetrics cluster.

              It runs vmstorage (:8482), which stores time-series data on disk.

              Access the cluster from the dev-machine terminal.
            '';
          }
        ];
        drives = [
          {
            source = images.storage.passthru.imageRef;
            mount = "/";
            size = "50GiB";
          }
        ];
        network.interfaces = [
          {
            network = "local";
            address = "172.16.0.12";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "3GiB";
        };
      }
    ];
    tabs = [
      {
        id = "terminal-dev-machine";
        kind = "terminal";
        name = "dev-machine";
        machine = "dev-machine";
      }
      {
        id = "terminal-gateway";
        kind = "terminal";
        name = "gateway";
        machine = "gateway";
      }
      {
        id = "terminal-storage-01";
        kind = "terminal";
        name = "storage-01";
        machine = "storage-01";
      }
      {
        id = "terminal-storage-02";
        kind = "terminal";
        name = "storage-02";
        machine = "storage-02";
      }
      {
        id = "http-port-vmui";
        kind = "http-port";
        name = "vmui";
        machine = "gateway";
        number = 18481;
      }
    ];
    initTasks = { };
    initConditions = { };
  };
}
