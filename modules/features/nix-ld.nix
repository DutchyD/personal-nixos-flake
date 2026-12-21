{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.nixLd.enable = lib.mkEnableOption "nix-ld for running dynamically linked binaries not built by Nix";

  config = lib.mkIf config.custom.nixLd.enable {
    programs.nix-ld = {
      enable = true;
      # Added to nix-ld's defaults: what the Chromium and Firefox builds Playwright downloads need.
      # WebKit's build expects Ubuntu library versions that nixpkgs does not ship, so it stays unsupported.
      libraries = with pkgs; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        dbus-glib
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        libdrm
        libgbm
        libpulseaudio
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        libxshmfence
        libxtst
        mesa
        nspr
        nss
        pango
        udev
      ];
    };

    # Playwright checks browser libraries with plain ldd, which does not see nix-ld's libraries, and refuses to launch.
    environment.sessionVariables.PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "1";
  };
}
