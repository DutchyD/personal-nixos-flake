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

  # The portal compresses its PNG at the default level, which takes about a second on a 5120x1440 output.
  portalScreenshot = pkgs.writeShellApplication {
    name = "portal-screenshot";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.grim
      pkgs.slurp
    ];
    text = ''
      args=(-c -l 0)
      if [[ "''${1:-}" == --interactive ]]; then
        region=$(slurp -o)
        args+=(-g "$region")
      fi

      umask 077
      dir="$XDG_RUNTIME_DIR/xdg-desktop-portal-umbriel"
      mkdir -p "$dir"
      file=$(mktemp "$dir/screenshot-XXXXXXXXXX.png")
      grim "''${args[@]}" "$file" || { rm -f "$file"; exit 1; }
      echo "$file"
    '';
  };
in
{
  config = lib.mkIf (osConfig.custom.desktop == "umbriel") {
    programs.umbriel = {
      enable = true;
      package = pkgs.umbriel;
    };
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
      "xdg-desktop-portal-umbriel/config.toml".source =
        (pkgs.formats.toml { }).generate "xdg-desktop-portal-umbriel.toml"
          { screenshot.cmd = lib.getExe portalScreenshot; };
      "umbriel/outputs.toml" = lib.mkIf (builtins.pathExists (./. + "/${outputsFile}")) {
        source = link outputsFile;
      };
    };
  };
}
