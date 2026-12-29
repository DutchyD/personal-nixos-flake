{
  lib,
  pkgs,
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
  crane,
  src,
}:

let
  # The same release as lib/rust-toolchain.nix, without the tools for editors.
  rustToolchain = rust-bin.stable.latest.minimal;
  craneLib = (crane.mkLib pkgs).overrideToolchain rustToolchain;

  commonArguments = {
    pname = "hearth";
    inherit ((lib.importTOML "${src}/Cargo.toml").package) version;
    inherit src;
    strictDeps = true;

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
  };

  # Only built again when Cargo.lock, a Cargo.toml or the toolchain changes.
  cargoArtifacts = craneLib.buildDepsOnly (
    commonArguments // { buildPhaseCargoCommand = "cargo build --release --locked --workspace"; }
  );
in
craneLib.buildPackage (
  commonArguments
  // {
    inherit cargoArtifacts;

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
)
