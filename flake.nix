{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    bake.url = "github:sagikazarmark/nix-docker-bake/v0.10.0";
    bake.inputs.nixpkgs.follows = "nixpkgs";

    niximiuz.url = "github:sagikazarmark/niximiuz/feat/course-loader";
    niximiuz.inputs.nixpkgs.follows = "nixpkgs";

    base.url = "github:sagikazarmark/iximiuz-labs-base";
    base.inputs.nixpkgs.follows = "nixpkgs";
    base.inputs.bake.follows = "bake";
    base.inputs.niximiuz.follows = "niximiuz";
  };

  outputs =
    {
      self,
      nixpkgs,
      bake,
      niximiuz,
      base,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f {
            inherit system;
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ niximiuz.overlays.default ];
            };
          }
        );

      registry = "ghcr.io/sagikazarmark/iximiuz-labs";
      defaultRoot = "docker-image://ghcr.io/iximiuz/labs/rootfs:ubuntu-26-04";
      vars = import ./vars.nix;

      packagesFor =
        pkgs:
        let
          content = niximiuz.mkContentPipeline {
            inherit
              pkgs
              registry
              defaultRoot
              vars
              ;

            bake = bake.lib;
            root = ./.;

            extraBakeModules = base.lib.bakeModules;

            extraManifestArgs =
              _name: _path: _channel:
              vars # TODO: this should be injected by the framework (https://github.com/sagikazarmark/niximiuz/issues/6)
              // {
                inherit (import ./nix/defaults.nix { })
                  defaultNetwork
                  defaultMachineNetwork
                  defaultUsers
                  defaultResources
                  ;
              };
          };
        in
        niximiuz.mkPackages { inherit pkgs content; };
    in
    {
      packages = forAllSystems ({ pkgs, ... }: packagesFor pkgs);

      checks = forAllSystems ({ pkgs, ... }: packagesFor pkgs);
    };
}
