{ pkgs, ... }:

{
  env = {
    BUILDX_BAKE_ENTITLEMENTS_FS = 0;
  };

  packages = with pkgs; [
    dagger

    labctl
    labx

    just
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
