{
  description = "NixOS configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    umbriel = {
      url = "github:DutchyD/umbriel/hearth";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Private: fetched with the GitHub login of the user who evaluates the flake.
    hearth = {
      url = "git+https://github.com/DutchyD/personal-app-shell";
      flake = false;
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
    # Temporary: .NET SDK 11.0.101 until nixos-unstable has it; then remove it with dotnetOverlay and its uses.
    nixpkgs-dotnet.url = "github:NixOS/nixpkgs/e734e28f08cbd1b3b67811d85a177d3cb1d60146";
    # Claude Code from nixpkgs master, which gets releases days before nixos-unstable; bump with `nix flake update nixpkgs-master`.
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      plasma-manager,
      umbriel,
      luciole,
      hearth,
      rust-overlay,
      crane,
      nixpkgs-dotnet,
      nixpkgs-master,
      ...
    }:
    let
      system = "x86_64-linux";
      dotnetOverlay = final: prev: {
        dotnet-sdk_11-servicing = nixpkgs-dotnet.legacyPackages.${system}.dotnetCorePackages.sdk_11_0-bin;
      };
      rustOverlay = rust-overlay.overlays.default;
      hearthOverlay = final: prev: {
        hearth = final.callPackage ./packages/hearth {
          inherit crane;
          src = hearth;
        };
      };
      claudeCodeOverlay = final: prev: {
        inherit
          (import nixpkgs-master {
            inherit (prev.stdenv.hostPlatform) system;
            inherit (prev) config;
          })
          claude-code
          ;
      };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          dotnetOverlay
          rustOverlay
          hearthOverlay
        ];
      };
      nixosConfigurations = import ./lib {
        inherit
          nixpkgs
          home-manager
          plasma-manager
          umbriel
          luciole
          dotnetOverlay
          rustOverlay
          hearthOverlay
          claudeCodeOverlay
          ;
      };
    in
    {
      inherit nixosConfigurations;

      devShells.${system} = import ./shells { inherit pkgs; };

      packages.${system} = {
        inherit (pkgs) hearth;
        hearth-cursors = pkgs.callPackage ./packages/hearth-cursors { };
      };

      formatter.${system} = pkgs.nixfmt-tree;

      checks.${system} = import ./lib/checks.nix {
        inherit pkgs nixosConfigurations;
        source = ./.;
      };
    };
}
