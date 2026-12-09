{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Numeric measurements repeated over time";
  kind = "lesson";
  name = "01-metric-samples";
  playground = {
    machines = [
      {
        name = "observable-cafe";
        startupFiles = [
          {
            content = "OBSERVABLE_CAFE_PRESET=samples\nOBSERVABLE_CAFE_ENABLE=sales\nOBSERVABLE_CAFE_DISABLE=automatic-observations\n";
            mode = "644";
            owner = "root:root";
            path = "/etc/default/observable-cafe";
          }
        ];
      }
    ];
    name = lib.nameOf "playground" "observable-cafe";
    tabs = [
      {
        id = "http-port-cafe";
        kind = "http-port";
        machine = "observable-cafe";
        name = "Cafe";
        number = 8080;
      }
    ];
  };
  slug = "metric-samples";
  tasks = {
    verify_sample_sales = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 http://127.0.0.1:8080/metrics |\n  awk '\n    /^cafe_coffees_sold_total[ {]/ { total += $2 }\n    END { exit !(total >= 3) }\n  '\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Metric Samples";
}
