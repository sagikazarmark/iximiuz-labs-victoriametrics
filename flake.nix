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
      inherit (nixpkgs) lib;

      vars = import ./vars.nix;
    in
    niximiuz.mkFlake {
      inherit nixpkgs vars;

      bake = bake.lib;
      root = ./.;
      registry = "ghcr.io/sagikazarmark/iximiuz-labs";
      defaultRoot = "docker-image://ghcr.io/iximiuz/labs/rootfs:ubuntu-26-04";

      extraBakeModules = base.lib.bakeModules;

      # TODO: this should be injected by the framework (https://github.com/sagikazarmark/niximiuz/issues/6)
      extraManifestArgs =
        _name: _path: _env:
        vars;

      # Template data, as `@data.<key>@`:
      #
      # - `bake`: the repository's vars, overridden by the entry's vars.nix.
      # - `assetVersion`: a hash of the entry's static/ files, to bust the
      #   browser cache of images when they change:
      #   `__static__/foo.svg?v=@data.assetVersion@`.
      data =
        _scope: name: path:
        niximiuz.lib.loaders.content.mkEntryData { bakeConfigData = vars; } name path
        // {
          assetVersion = builtins.substring 0 12 (
            builtins.hashString "sha256" (
              builtins.unsafeDiscardStringContext (
                toString (
                  builtins.path {
                    inherit path;
                    name = "${name}-static";
                    filter = p: type: type == "directory" || lib.hasInfix "/static/" p;
                  }
                )
              )
            )
          );
        };
    };
}
