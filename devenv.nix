{ pkgs, ... }:

{
  # labctl, just, jq and yq, from the niximiuz module that devenv.yaml imports.
  # docker (with buildx) and git come from the host.
  niximiuz.enable = true;

  env = {
    BUILDX_BAKE_ENTITLEMENTS_FS = 0;
  };

  packages = with pkgs; [
    watchexec
    gnused

    lychee

    # tools/excalidraw
    bun
  ];

  treefmt = {
    enable = true;
    config.programs = {
      nixfmt.enable = true;
    };
  };
}
