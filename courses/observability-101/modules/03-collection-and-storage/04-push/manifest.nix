{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Collecting from producers that cannot be scraped, and what a pushed sample does and does not prove";
  kind = "lesson";
  name = "04-push";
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
            path = "/etc/vmagent/vmagent.yml";
          }
          {
            content = "light 1800\ndark 2200\n";
            mode = "644";
            owner = "root:root";
            path = "/etc/cafe/shelf";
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
  slug = "push";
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
      run = "# Menu order: 0 espresso, 1 cappuccino, 2 latte, 3 americano.\nfor drink in 2 2 0 0 0 0 0 0 0 0 0 0 0 2 2 2; do\n  /usr/share/observable-cafe/api.sh 8080 buy \"{\\\"drink\\\":$drink}\"\ndone\n";
      timeout_seconds = 30;
      user = "laborant";
    };
    verify_stocktake_pushed = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=cafe_stocktake_beans_grams{roast=\"light\"}' |\n  jq -e '.values | length >= 1' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
    verify_stocktake_rerun = {
      machine = "observable-cafe";
      needs = [ "verify_stocktake_pushed" ];
      run = "curl -fsS --max-time 3 -G http://127.0.0.1:8428/api/v1/export \\\n  --data-urlencode 'match[]=cafe_stocktake_beans_grams{roast=\"light\"}' |\n  jq -e '.values[-1] == 3800' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Push";
}
