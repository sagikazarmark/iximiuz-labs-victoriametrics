{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Pull-based collection with VictoriaMetrics as the scraper: a first scrape job, targets, jobs, instances, what up proves, and what the samples cost";
  kind = "lesson";
  name = "02-scraping-targets";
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
    ];
  };
  slug = "scraping-targets";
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
      run = "systemctl enable --now victoriametrics observable-cafe@riverside\n/usr/share/observable-cafe/wait.sh http://127.0.0.1:8428/-/ready http://127.0.0.1:8090/\n";
      timeout_seconds = 120;
      user = "root";
    };
    init_replay_previous_lessons = {
      init = true;
      machine = "observable-cafe";
      needs = [ "init_open_cafe" ];
      run = "# Menu order: 0 espresso, 1 cappuccino, 2 latte, 3 americano.\nfor drink in 2 2 0; do\n  /usr/share/observable-cafe/api.sh 8080 buy \"{\\\"drink\\\":$drink}\"\ndone\n";
      timeout_seconds = 30;
      user = "laborant";
    };
    verify_espresso_burst = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=cafe_coffees_sold_total{drink=\"espresso\",instance=\"localhost:8080\"}' \\\n  --data-urlencode 'start=-10m' |\n  jq -e '.values[-1] - .values[0] >= 10' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_first_scrape_job = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 http://127.0.0.1:8428/api/v1/targets |\n  jq -e '[.data.activeTargets[] | select(.labels.job == \"cafe\" and .labels.instance == \"localhost:8080\" and .health == \"up\")] | length == 1' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_riverside_down = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=up{instance=\"localhost:8090\"}' \\\n  --data-urlencode 'start=-30s' |\n  jq -e '.values[-1] == 0' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_riverside_up = {
      machine = "observable-cafe";
      needs = [ "verify_riverside_down" ];
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=up{instance=\"localhost:8090\"}' \\\n  --data-urlencode 'start=-30s' |\n  jq -e '.values[-1] == 1' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_second_target = {
      machine = "observable-cafe";
      needs = [ "verify_first_scrape_job" ];
      run = "curl -fsS --max-time 3 http://127.0.0.1:8428/api/v1/targets |\n  jq -e '[.data.activeTargets[] | select(.labels.job == \"cafe\" and .health == \"up\") | .labels.instance] | sort == [\"localhost:8080\", \"localhost:8090\"]' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Scraping Targets";
}
