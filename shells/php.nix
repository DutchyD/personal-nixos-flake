{ pkgs }:

pkgs.mkShell {
  packages = [
    pkgs.php
    pkgs.php.packages.composer
  ];
}
