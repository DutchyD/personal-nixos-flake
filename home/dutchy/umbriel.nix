{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  repoDir = "${osConfig.custom.flakePath}/home/dutchy";
  link = file: config.lib.file.mkOutOfStoreSymlink "${repoDir}/${file}";

  # Monitor layouts are machine-specific; umbriel.toml optionally includes this file.
  outputsFile = "umbriel-outputs/${osConfig.networking.hostName}.toml";
in
{
  config = lib.mkIf (osConfig.custom.desktop == "umbriel") {
    programs.umbriel.enable = true;
    programs.noctalia.enable = true;

    home.packages = [
      pkgs.nordic
      (pkgs.callPackage ../../packages/hearth-cursors { })
    ];

    xdg.configFile = {
      "umbriel/config.toml".source = link "umbriel.toml";
      "umbriel/steampunk".source = link "umbriel-steampunk";
      "noctalia/config.toml".source = link "noctalia.toml";
      "umbriel/outputs.toml" = lib.mkIf (builtins.pathExists (./. + "/${outputsFile}")) {
        source = link outputsFile;
      };
    };
  };
}
