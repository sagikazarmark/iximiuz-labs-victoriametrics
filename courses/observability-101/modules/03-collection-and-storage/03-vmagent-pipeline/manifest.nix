{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Splitting collection from storage: moving the scrape job, remote write, and surviving a storage outage";
  kind = "lesson";
  name = "03-vmagent-pipeline";
  playground = {
    machines = [
      {
        name = "observable-cafe";
        startupFiles = [
          {
            content = "OBSERVABLE_CAFE_PRESET=types\nOBSERVABLE_CAFE_DISABLE=notebook\n";
            mode = "644";
            owner = "root:root";
            path = "/etc/default/observable-cafe";
          }
          {
            content = "PORT=8090\n";
            mode = "644";
            owner = "root:root";
            path = "/etc/default/observable-cafe-riverside";
          }
          {
            content = "global:\n  scrape_interval: 10s\n\nscrape_configs:\n  - job_name: cafe\n    static_configs:\n      - targets:\n          - localhost:8080\n          - localhost:8090\n";
            mode = "644";
            owner = "root:root";
            path = "/etc/victoriametrics/scrape.yml";
          }
        ];
      }
    ];
    name = lib.nameOf "playground" "observability-101";
    tabs = [
      {
        id = "terminal";
        kind = "terminal";
        machine = "observable-cafe";
        name = "observable-cafe";
      }
      {
        id = "http-port-cafe";
        kind = "http-port";
        machine = "observable-cafe";
        name = "Cafe";
        number = 8080;
      }
      {
        id = "http-port-vmagent";
        kind = "http-port";
        machine = "observable-cafe";
        name = "vmagent";
        number = 18429;
      }
    ];
  };
  slug = "vmagent-pipeline";
  tasks = {
    init_open_cafe = {
      init = true;
      machine = "observable-cafe";
      needs = [ "init_pipeline" ];
      run = "/usr/share/observable-cafe/open.sh 8080\n";
      timeout_seconds = 90;
      user = "laborant";
    };
    init_pipeline = {
      init = true;
      machine = "observable-cafe";
      run = "systemctl enable --now victoriametrics\n/usr/share/observable-cafe/wait.sh http://127.0.0.1:8428/-/ready\nsystemctl enable --now vmagent observable-cafe@riverside\n/usr/share/observable-cafe/wait.sh http://127.0.0.1:8429/health http://127.0.0.1:8090/\n";
      timeout_seconds = 120;
      user = "root";
    };
    init_replay_previous_lessons = {
      init = true;
      machine = "observable-cafe";
      needs = [ "init_open_cafe" ];
      run = "# Menu order: 0 espresso, 1 cappuccino, 2 latte, 3 americano.\nfor drink in 2 2 0 0 0 0 0 0 0 0 0 0 0; do\n  /usr/share/observable-cafe/api.sh 8080 buy \"{\\\"drink\\\":$drink}\"\ndone\n";
      timeout_seconds = 30;
      user = "laborant";
    };
    verify_complete_path = {
      machine = "observable-cafe";
      needs = [ "verify_queue_drained" ];
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=cafe_coffees_sold_total{drink=\"latte\",instance=\"localhost:8080\"}' \\\n  --data-urlencode 'start=-1m' |\n  jq -e '(.values | length) >= 2 and .values[-1] > .values[0]' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_queue_drained = {
      machine = "observable-cafe";
      needs = [ "verify_scrape_moved" ];
      run = "curl -fsS --max-time 3 http://127.0.0.1:8428/-/ready > /dev/null &&\n{\n  curl -fsS --max-time 3 http://127.0.0.1:8428/metrics\n  curl -fsS --max-time 3 http://127.0.0.1:8429/metrics | sed 's/^/vmagent:/'\n} |\n  awk '\n    /^vm_app_start_timestamp / { vm_start = $NF }\n    /^vmagent:vm_app_start_timestamp / { agent_start = $NF }\n    /^vmagent:vmagent_remotewrite_pending_data_bytes/ { if ($NF != 0) pending = 1 }\n    /^vmagent:vmagent_remotewrite_retries_count_total/ { retried = ($NF > 0) }\n    END { exit !(vm_start > agent_start && retried && !pending) }\n  '\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_scrape_moved = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 http://127.0.0.1:8428/api/v1/targets |\n  jq -e '.data.activeTargets | length == 0' > /dev/null &&\ncurl -fsS --max-time 3 http://127.0.0.1:8429/api/v1/targets |\n  jq -e '[.data.activeTargets[] | select(.labels.job == \"cafe\" and .health == \"up\")] | length == 2' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "vmagent";
}
