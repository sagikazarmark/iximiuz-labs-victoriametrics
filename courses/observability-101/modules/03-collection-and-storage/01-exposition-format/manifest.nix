{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "The exposition format a metrics endpoint serves to the machine that collects from it";
  kind = "lesson";
  name = "01-exposition-format";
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
        ];
      }
    ];
    name = lib.nameOf "playground" "observable-cafe";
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
  slug = "exposition-format";
  tasks = {
    verify_exposition_sales = {
      machine = "observable-cafe";
      run = "curl -fsS --max-time 3 http://127.0.0.1:8080/metrics |\n  awk '/^cafe_coffees_sold_total\\{drink=\"latte\"\\}/ { l = $2 }\n       /^cafe_coffees_sold_total\\{drink=\"espresso\"\\}/ { e = $2 }\n       END { exit !(l >= 2 && e >= 1) }'\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Prometheus Exposition Format";
}
