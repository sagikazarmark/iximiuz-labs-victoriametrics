let
  defaults = import ./vars.nix;
in
{
  lib,
  vmOperatorVersion ? defaults.vmOperatorVersion,
  ...
}:
let
  markdown = builtins.replaceStrings [ "@vmOperatorVersion@" ] [ vmOperatorVersion ] (
    builtins.readFile ./README.md
  );
in
{
  base = "flexbox";
  title = "VictoriaMetrics on Kubernetes";
  description = "VictoriaMetrics Operator on a multi-node Kubernetes cluster.";
  channels = {
    live = {
      name = "victoriametrics-kubernetes";
      public = true;
    };
    dev = {
      name = "victoriametrics-kubernetes-9eebc258.dev";
    };
  };
  cover = lib.hashedCover ./cover.png;
  inherit markdown;
  categories = [
    "cloud"
    "kubernetes"
    "observability"
  ];
  playground = {
    name = "flexbox";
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
            welcome = "-";
          }
        ];
        drives = [
          {
            source = "k3s-dev-machine";
            mount = "/";
            size = "30GiB";
          }
        ];
        network.interfaces = [
          {
            address = "172.16.0.5/24";
            network = "local";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "4GiB";
        };
      }
      {
        name = "cplane-01";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
          }
        ];
        drives = [
          {
            source = "k3s-cplane";
            mount = "/";
            size = "30GiB";
          }
        ];
        network.interfaces = [
          {
            address = "172.16.0.2/24";
            network = "local";
          }
        ];
        resources = {
          cpuCount = 4;
          ramSize = "4GiB";
        };
      }
      {
        name = "node-01";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
          }
        ];
        drives = [
          {
            source = "k3s-node";
            mount = "/";
            size = "30GiB";
          }
        ];
        network.interfaces = [
          {
            address = "172.16.0.3/24";
            network = "local";
          }
        ];
        resources = {
          cpuCount = 2;
          ramSize = "4GiB";
        };
      }
      {
        name = "node-02";
        users = [
          { name = "root"; }
          {
            name = "laborant";
            default = true;
          }
        ];
        drives = [
          {
            source = "k3s-node";
            mount = "/";
            size = "30GiB";
          }
        ];
        network.interfaces = [
          {
            address = "172.16.0.4/24";
            network = "local";
          }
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
        name = "Terminal";
        machine = "dev-machine";
      }
    ];
    initTasks = {
      init_kubeconfig = {
        init = true;
        machine = "dev-machine";
        user = "laborant";
        run = "test -f ~/.kube/config";
      };
      init_install_operator = {
        init = true;
        machine = "dev-machine";
        user = "laborant";
        needs = [ "init_kubeconfig" ];
        env = [ "VM_OPERATOR_VERSION=${vmOperatorVersion}" ];
        run = ''
          kubectl apply -f "https://github.com/VictoriaMetrics/operator/releases/download/${vmOperatorVersion}/install-no-webhook.yaml"
        '';
      };
      init_verify_operator_ready = {
        init = true;
        machine = "dev-machine";
        user = "laborant";
        needs = [ "init_install_operator" ];
        run = "kubectl -n vm wait --for=condition=Available deployment vm-operator";
      };
    };
    initConditions = { };
  };
}
