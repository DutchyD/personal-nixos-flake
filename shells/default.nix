{ pkgs }:

{
  dotnet-desktop = import ./dotnet-desktop.nix { inherit pkgs; };
  php = import ./php.nix { inherit pkgs; };
}
