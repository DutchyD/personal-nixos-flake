{
  nixpkgs,
  home-manager,
  plasma-manager,
  umbriel,
  luciole,
  dotnetOverlay,
  rustOverlay,
  hearthOverlay,
  claudeCodeOverlay,
}:

let
  inherit (nixpkgs) lib;

  hostNames = lib.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../hosts)
  );

  umbrielOverlay = _: prev: {
    umbriel = import ../packages/umbriel {
      umbriel = umbriel.packages.${prev.stdenv.hostPlatform.system}.default;
    };
  };

  homeManagerWiring =
    { config, ... }:
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        sharedModules = [
          plasma-manager.homeModules.plasma-manager
          umbriel.homeModules.default
        ];
        users.${config.custom.user.name} = import ../home/${config.custom.user.name};
      };
    };

  mkHost =
    hostName:
    lib.nixosSystem {
      modules = [
        {
          networking.hostName = hostName;
          nixpkgs.overlays = [
            dotnetOverlay
            rustOverlay
            hearthOverlay
            claudeCodeOverlay
            umbrielOverlay
          ];
        }
        ../hosts/${hostName}
        ../modules
        umbriel.nixosModules.default
        luciole.nixosModules.default
        home-manager.nixosModules.home-manager
        homeManagerWiring
      ];
    };
in
lib.genAttrs hostNames mkHost
