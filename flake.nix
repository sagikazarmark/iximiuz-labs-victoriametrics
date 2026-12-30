{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    bake.url = "github:sagikazarmark/nix-docker-bake/v0.10.0";
    bake.inputs.nixpkgs.follows = "nixpkgs";

    niximiuz.url = "github:sagikazarmark/niximiuz";
    niximiuz.inputs.nixpkgs.follows = "nixpkgs";

    base.url = "github:sagikazarmark/iximiuz-labs-base";
    base.inputs.nixpkgs.follows = "nixpkgs";
    base.inputs.bake.follows = "bake";
    base.inputs.niximiuz.follows = "niximiuz";
  };

  # Every entry under playgrounds/, tutorials/, courses/, vendors/ surfaces
  # as packages.<system>.<kind>-<entry>-<environment> (live, staging).
  # legacyPackages holds the on-demand environments (`preview { id; }`,
  # `workspace { id; }`) and the fingerprints `niximiuz changed` compares.
  outputs =
    {
      nixpkgs,
      bake,
      niximiuz,
      base,
      ...
    }:
    niximiuz.mkFlake {
      inherit nixpkgs;
      root = ./.;

      # The base repository's vars are the defaults: its image modules (pulled in
      # through extraBakeModules) need them, e.g. crio requires `kubeVersion`.
      vars = import "${base}/vars.nix" // import ./vars.nix;

      bake = {
        lib = bake.lib;
        registry = "ghcr.io/sagikazarmark/iximiuz-labs";
        defaultRoot = "docker-image://ghcr.io/iximiuz/labs/rootfs:ubuntu-26-04";
        extraBakeModules = base.lib.bakeModules;
      };

      contentOverlay = _final: prev: {
        manifestArgs = prev.manifestArgs // {
          inherit (prev.vars) vmOperatorVersion;
        };
        data = prev.data // {
          bake = prev.vars // (prev.bakeScope.modules.${prev.name}.passthru.vars or { });
        };
      };
    };
}
