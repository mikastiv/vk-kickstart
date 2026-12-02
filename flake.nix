{
  description = "zig flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    zig-flake.url = "github:mikastiv/zig-flake";
    zig-flake.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        {
          pkgs,
          system,
          inputs',
          ...
        }:

        let
          zig = pkgs.zig_0_17;
          zigPkgs = inputs'.zig-flake.packages.zig_0_17_1;
          zls = zigPkgs.zls;
          runtimeLibs = with pkgs; [
            wayland
            libdecor
            libxkbcommon
            vulkan-loader
          ];
        in
        {
          devShells.default = pkgs.mkShell {
            buildInputs = runtimeLibs;
            nativeBuildInputs = [
              zig
              zls
              pkgs.vulkan-validation-layers
              pkgs.vulkan-tools
              pkgs.glsl_analyzer
              pkgs.shaderc
              pkgs.pkg-config
            ];

            LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (runtimeLibs);
          };
        };
    };
}
