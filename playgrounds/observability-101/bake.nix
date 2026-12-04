{
  lib,
  observable-cafe,
  platforms,
  victoriametricsVersion,
  ...
}:
let
  args = lib.toBuildArgs { inherit victoriametricsVersion; };
in
{
  targets = {
    default = lib.tagTarget "playgrounds/observability-101" (
      lib.mkTarget {
        inherit args platforms;

        name = "default";
        context = lib.mkContext ./image;
        contexts = {
          root = observable-cafe.targets.default;
        };
      }
    );
  };
}
