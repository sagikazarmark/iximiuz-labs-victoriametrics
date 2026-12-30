let
  defaults = import ./vars.nix;
in
{
  lib,
  caddyserver,
  platforms,
  observableCafeVersion ? defaults.observableCafeVersion,
  dioxusCliVersion ? defaults.dioxusCliVersion,
  rustVersion ? defaults.rustVersion,
  ...
}:
let
  vars = {
    inherit dioxusCliVersion observableCafeVersion rustVersion;
  };
in
{
  passthru.vars = vars;
  targets = {
    default = lib.tagTarget "playgrounds/observable-cafe" (
      lib.mkTarget {
        inherit platforms;
        args = lib.toBuildArgs vars;

        name = "default";
        context = lib.mkContext ./image;
        contexts = {
          root = caddyserver.targets.base;
        };
      }
    );
  };
}
