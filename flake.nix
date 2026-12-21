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
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Temporary: .NET SDK 11.0.101 until nixos-unstable has it; then remove it with dotnetOverlay and its uses.
    nixpkgs-dotnet.url = "github:NixOS/nixpkgs/e734e28f08cbd1b3b67811d85a177d3cb1d60146";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      plasma-manager,
      umbriel,
      luciole,
      nixpkgs-dotnet,
      ...
    }:
    let
      system = "x86_64-linux";
      dotnetOverlay = final: prev: {
        dotnet-sdk_11-servicing = nixpkgs-dotnet.legacyPackages.${system}.dotnetCorePackages.sdk_11_0-bin;
      };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ dotnetOverlay ];
      };
      nixosConfigurations = import ./lib {
        inherit
          nixpkgs
          home-manager
          plasma-manager
          umbriel
          luciole
          dotnetOverlay
          ;
      };
    in
    {
      inherit nixosConfigurations;

      devShells.${system} = import ./shells { inherit pkgs; };

      formatter.${system} = pkgs.nixfmt-tree;

      checks.${system} = import ./lib/checks.nix {
        inherit pkgs nixosConfigurations;
        source = ./.;
      };
    };
}
