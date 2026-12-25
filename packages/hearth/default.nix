{
  lib,
  makeRustPlatform,
  rust-bin,
  makeBinaryWrapper,
  pkg-config,
  aws-lc,
  ddcutil,
  fontconfig,
  freetype,
  libGL,
  libxcb,
  libxkbcommon,
  pipewire,
  vulkan-loader,
  wayland,
  wireplumber,
  xdg-utils,
  src,
}:

let
  # The same release as lib/rust-toolchain.nix, without the tools for editors.
  rustToolchain = rust-bin.stable.latest.minimal;
  rustPlatform = makeRustPlatform {
    cargo = rustToolchain;
    rustc = rustToolchain;
  };
in
rustPlatform.buildRustPackage {
  pname = "hearth";
  inherit ((lib.importTOML "${src}/Cargo.toml").package) version;

  inherit src;
  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    aws-lc
    fontconfig
    freetype
    libxcb
    libxkbcommon
  ];

  # The tests run during development; here they would compile everything a second time.
  doCheck = false;

  # The libraries are loaded with dlopen, so the linker does not record them. Umbriel has to match the running
  # compositor, so it comes from the session's PATH.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    } $out/bin/hearth
    wrapProgram $out/bin/hearth --suffix PATH : ${
      lib.makeBinPath [
        ddcutil
        pipewire
        wireplumber
        xdg-utils
      ]
    }
  '';

  meta = {
    description = "Steampunk desktop shell for Wayland";
    mainProgram = "hearth";
    platforms = lib.platforms.linux;
  };
}
