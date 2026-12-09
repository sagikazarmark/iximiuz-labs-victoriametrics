{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Labels, time series, and the cost of adding dimensions";
  kind = "lesson";
  name = "02-labels-and-series";
  playground = {
    machines = [
      {
        name = "observable-cafe";
        startupFiles = [
          {
            content = "OBSERVABLE_CAFE_PRESET=labels\nOBSERVABLE_CAFE_ENABLE=sales\nOBSERVABLE_CAFE_DISABLE=automatic-observations\n";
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
  slug = "labels-and-series";
  tasks = {
    verify_label_series = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 http://127.0.0.1:8080/metrics |\n  awk '\n    $1 == \"cafe_coffees_sold_total{drink=\\\"latte\\\"}\" { latte = $2 }\n    $1 == \"cafe_coffees_sold_total{drink=\\\"espresso\\\"}\" { espresso = $2 }\n    $1 == \"cafe_coffees_sold_total{drink=\\\"cappuccino\\\"}\" { cappuccino = $2 }\n    END { exit !(latte >= 2 && espresso >= 1 && cappuccino >= 1) }\n  '\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Labels and Series";
}
