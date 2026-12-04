{
  lib,
  caddyserver,
  defaultRoot,
  platforms,
  victoriametricsVersion,
  ...
}:
let
  args = lib.toBuildArgs { inherit victoriametricsVersion; };

  gatewayBase = lib.mkTarget {
    inherit args platforms;

    name = "gateway-base";
    context = lib.mkContext ./images/gateway;
    contexts = {
      root = caddyserver.targets.base;
    };
  };

  gateway = lib.tagTarget "playgrounds/victoriametrics-cluster/gateway" (
    gatewayBase
    // {
      name = "gateway";
      target = null;
    }
  );

  storageBase = lib.mkTarget {
    inherit args platforms;

    name = "storage-base";
    context = lib.mkContext ./images/storage;
    contexts = {
      root = defaultRoot;
    };
  };

  storage = lib.tagTarget "playgrounds/victoriametrics-cluster/storage" (
    storageBase
    // {
      name = "storage";
      target = null;
    }
  );
in
{
  targets = {
    inherit gateway storage;
    "gateway-base" = gatewayBase;
    "storage-base" = storageBase;
  };
  groups = {
    default = [
      gateway
      storage
    ];
  };
}
