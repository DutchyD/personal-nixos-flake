{ pkgs }:

let
  rustToolchain = import ../lib/rust-toolchain.nix { inherit pkgs; };
in
pkgs.mkShell {
  packages = [
    rustToolchain
    pkgs.mold
    pkgs.pkg-config
  ];

  buildInputs = with pkgs; [
    aws-lc
    fontconfig
    freetype
    libxcb
    libxkbcommon
  ];

  CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUSTFLAGS = "-Clink-arg=-fuse-ld=mold";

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
