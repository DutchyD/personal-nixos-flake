# Single source of truth for the .NET SDKs, shared by the home profile and the dotnet dev shell.
{ pkgs }:

pkgs.dotnetCorePackages.combinePackages (
  with pkgs;
  [
    dotnet-sdk_10
    dotnet-sdk_11-servicing
  ]
)
