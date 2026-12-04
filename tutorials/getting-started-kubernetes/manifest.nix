{ lib, ... }:
{
  title = "Getting Started with VictoriaMetrics on Kubernetes";

  description = ''
    Deploy VictoriaMetrics on Kubernetes using the VM Operator,
    configure metrics scraping with CRDs, and query cluster metrics.
  '';

  channels = {
    live = {
      name = "victoriametrics-getting-started-kubernetes";
      public = true;
    };
    dev = {
      name = "victoriametrics-getting-started-kubernetes-0e9c0993.dev";
    };
  };

  categories = [
    "cloud"
    "kubernetes"
    "observability"
  ];

  tagz = [
    "victoriametrics"
    "monitoring"
    "kubernetes-operator"
  ];

  createdAt = "2026-03-20";
  updatedAt = "2026-03-20";

  cover = lib.hashedCover ./cover.png;

  playground = {
    name = "k3s";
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
      }
      { name = "cplane-01"; }
      { name = "node-01"; }
      { name = "node-02"; }
    ];
    tabs = [
      {
        id = "terminal";
        kind = "terminal";
        name = "Terminal";
        machine = "dev-machine";
      }
    ];
  };

  tasks = {
    verify_operator_running = {
      machine = "dev-machine";
      user = "laborant";
      run = "kubectl -n vm wait --for=condition=Available deployment vm-operator";
    };
    verify_vmsingle_running = {
      machine = "dev-machine";
      user = "laborant";
      needs = [ "verify_operator_running" ];
      run = "kubectl wait --for=condition=Available deployment vmsingle-victoriametrics";
    };
    verify_ingress_created = {
      machine = "dev-machine";
      user = "laborant";
      needs = [ "verify_vmsingle_running" ];
      run = "kubectl get ingress vmsingle-victoriametrics";
    };
    verify_vmagent_running = {
      machine = "dev-machine";
      user = "laborant";
      needs = [ "verify_vmsingle_running" ];
      run = "kubectl wait --for=condition=Available deployment vmagent-vmagent";
    };
    verify_scrape_configured = {
      machine = "dev-machine";
      user = "laborant";
      needs = [ "verify_vmagent_running" ];
      run = ''
        kubectl get vmnodescrape kubelet-metrics > /dev/null
        kubectl get vmnodescrape kubelet-cadvisor > /dev/null
      '';
    };
  };
}
