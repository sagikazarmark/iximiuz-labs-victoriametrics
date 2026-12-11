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
  # legacyPackages holds the on-demand environments (`preview { id; include; }`,
  # `workspace { ... }`) and the fingerprints `just changed` compares.
  outputs =
    {
      nixpkgs,
      bake,
      niximiuz,
      base,
      ...
    }:
    let
      # The base repository's vars are the defaults: its image modules (pulled in
      # through extraBakeModules) need them, e.g. crio requires `kubeVersion`.
      vars = import "${base}/vars.nix" // import ./vars.nix;
    in
    niximiuz.mkFlake {
      inherit nixpkgs vars;

      bake = bake.lib;
      root = ./.;
      registry = "ghcr.io/sagikazarmark/iximiuz-labs";
      defaultRoot = "docker-image://ghcr.io/iximiuz/labs/rootfs:ubuntu-26-04";

      extraBakeModules = base.lib.bakeModules;

      # Previews and workspaces link to the live copy of every entry they don't
      # include: live is public, so whoever reviews a preview can open what it
      # links to. Staging is owner-only.
      fallbackEnvironment = "live";

      # TODO: this should be injected by the framework (https://github.com/sagikazarmark/niximiuz/issues/6)
      extraManifestArgs =
        _name: _path: _env:
        vars;

      # Template data: `@data.bake.<var>@` is the repository's vars, overridden
      # by the entry's vars.nix.
      data = _scope: niximiuz.lib.loaders.content.mkEntryData { bakeConfigData = vars; };
    };
}
