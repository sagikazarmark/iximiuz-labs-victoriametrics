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
  args = lib.toBuildArgs {
    inherit dioxusCliVersion observableCafeVersion rustVersion;
  };
in
{
  targets = {
    default = lib.tagTarget "playgrounds/observable-cafe" (
      lib.mkTarget {
        inherit args platforms;

        name = "default";
        context = lib.mkContext ./image;
        contexts = {
          root = caddyserver.targets.base;
        };
      }
    );
  };
}
