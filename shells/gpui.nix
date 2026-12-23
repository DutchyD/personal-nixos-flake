{ pkgs }:

let
  rustToolchain = import ../lib/rust-toolchain.nix { inherit pkgs; };
in
pkgs.mkShell {
  packages = [
    rustToolchain
    pkgs.pkg-config
  ];

  buildInputs = with pkgs; [
    fontconfig
    freetype
    libxcb
    libxkbcommon
  ];

  # Loaded with dlopen at runtime, so the linker does not record them.
  LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (
    with pkgs;
    [
      libGL
      vulkan-loader
      wayland
    ]
  );
}
