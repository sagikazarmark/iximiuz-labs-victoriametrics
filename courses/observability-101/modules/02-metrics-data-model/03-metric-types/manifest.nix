{ lib, ... }:
{
  createdAt = "2026-06-16";
  description = "Counters and gauges, why the type decides which math is valid, and the first measurement that fits neither";
  kind = "lesson";
  name = "03-metric-types";
  playground = {
    machines = [
      {
        name = "observable-cafe";
        startupFiles = [
          {
            content = "OBSERVABLE_CAFE_PRESET=types\n";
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
  slug = "metric-types";
  tasks = {
    verify_counter_and_gauge_entries = {
      machine = "observable-cafe";
      run = "# Server-function paths carry a per-build hash; read it off the installed binary.\nhash=$(grep -a -o '/api/\\(snapshot\\|stocktake\\|note\\|buy\\|reset\\|restock\\)[0-9]*' /usr/local/bin/observable-cafe | sed 's|/api/[a-z]*||' | sort | head -n 1)\ntest -n \"$hash\" || exit 1\ncurl -fsS --max-time 3 -X POST \"http://127.0.0.1:8080/api/stocktake$hash\" |\n  jq -e '\n    def minutes: split(\":\") | (.[0] | tonumber) * 60 + (.[1] | tonumber);\n    def sold: .sold | (.ByDrink // [.Total]) | add;\n    .observations as $entries\n    | ($entries | length) as $count\n    | $count >= 5\n      and ((($entries[-1].at | minutes) - ($entries[0].at | minutes) + 1440) % 1440) >= 20\n      and ([range(1; $count) | select(($entries[.] | sold) > ($entries[. - 1] | sold))] | length) >= 2\n      and ([range(1; $count) | select($entries[.].inside != $entries[. - 1].inside or $entries[.].outside != $entries[. - 1].outside)] | length) >= 2\n  ' > /dev/null\n";
      timeout_seconds = 10;
      user = "laborant";
    };
  };
  title = "Metric Types";
}
