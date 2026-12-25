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
      pkgs.hearth
      pkgs.nordic
      (pkgs.callPackage ../../packages/hearth-cursors { })
    ];

    systemd.user.services.hearth = {
      Unit = {
        Description = "Hearth desktop shell";
        PartOf = [ "graphical-session.target" ];
        After = [ "umbriel-session.target" ];
        StartLimitIntervalSec = 60;
        StartLimitBurst = 5;
      };
      Service = {
        ExecStart = lib.getExe pkgs.hearth;
        Slice = "session.slice";
        Restart = "always";
        RestartSec = 1;
      };
      Install.WantedBy = [ "umbriel-session.target" ];
    };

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
