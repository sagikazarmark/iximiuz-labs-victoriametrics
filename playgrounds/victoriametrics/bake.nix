{
  lib,
  caddyserver,
  platforms,
  victoriametricsVersion,
  ...
}:
let
  args = lib.toBuildArgs { inherit victoriametricsVersion; };

  base = lib.mkTarget {
    inherit args platforms;

    name = "base";
    context = lib.mkContext ./image;
    contexts = {
      root = caddyserver.targets.base;
    };
  };

  default = lib.tagTarget "playgrounds/victoriametrics" (
    base
    // {
      name = "default";
      target = null;
    }
  );
in
{
  targets = {
    inherit base default;
  };
}
