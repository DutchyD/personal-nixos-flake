{ pkgs }:

{
  dotnet-desktop = import ./dotnet-desktop.nix { inherit pkgs; };
  gpui = import ./gpui.nix { inherit pkgs; };
  php = import ./php.nix { inherit pkgs; };
}
