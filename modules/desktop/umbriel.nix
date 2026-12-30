{
  config,
  options,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf (config.custom.desktop == "umbriel") {
    programs.umbriel = {
      enable = true;
      package = pkgs.umbriel;
      # Upstream tests call dbus-run-session without --config-file, which fails in the Nix sandbox.
      portalPackage = options.programs.umbriel.portalPackage.default.overrideAttrs (old: {
        doCheck = false;
        mesonFlags = (old.mesonFlags or [ ]) ++ [ (lib.mesonBool "tests" false) ];
      });
    };

    programs.noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };

    services.displayManager.noctalia-greeter.enable = true;

    # Hearth changes the brightness of external monitors over their cable, with ddcutil.
    hardware.i2c.enable = true;

    programs.luciole.enable = true;

    # Window titles use the same font as Hearth.
    fonts.packages = [ pkgs.cinzel ];

    # Luciole needs GVfs for Trash and remote folders.
    services.gvfs.enable = true;

    xdg.portal.extraPortals = [ config.programs.luciole.package ];

    # The kde platform theme reads the noctalia color scheme Noctalia writes to kdeglobals.
    qt = {
      enable = true;
      platformTheme = "kde";
      style = "breeze";
    };

    environment.systemPackages = [
      pkgs.kitty
      pkgs.ddcutil
      (pkgs.callPackage ../../packages/update-system {
        inherit (config.custom) flakePath;
        forkPath = "${dirOf config.custom.flakePath}/umbriel";
      })
      pkgs.kdePackages.kwallet
      pkgs.kdePackages.dolphin
      pkgs.kdePackages.kio-extras
      pkgs.kdePackages.ffmpegthumbs
      pkgs.kdePackages.kdegraphics-thumbnailers
    ];

    # Without a Plasma session, KService finds no applications menu and Dolphin's "Open With" stays empty.
    environment.etc."xdg/menus/applications.menu".source =
      "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

    services.dbus.packages = [ pkgs.kdePackages.kwallet ];

    security.pam.services.login.kwallet = {
      enable = true;
      package = pkgs.kdePackages.kwallet-pam;
    };

    # kwallet-pam's autostart entry sets X-systemd-skip, so the XDG autostart generator ignores it.
    systemd.user.services.kwallet-pam-init = {
      description = "Unlock KWallet from PAM credentials";
      wantedBy = [ "umbriel-session.target" ];
      after = [ "umbriel-session.target" ];
      partOf = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init";
        Slice = "background.slice";
        Restart = "no";
      };
    };
  };
}
