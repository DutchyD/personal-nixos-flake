{
  lib,
  pkgs,
  osConfig,
  ...
}:

{
  config = lib.mkIf (osConfig.custom.desktop != "none") {
    home.packages = with pkgs; [
      jetbrains-toolbox
      (vivaldi.override {
        proprietaryCodecs = true;
        enableWidevine = true;
        commandLineArgs = "--password-store=kwallet6";
      })
      firefox
      google-chrome
      # Umbriel sends no frame callbacks to covered Wayland windows, which freezes Discord.
      (symlinkJoin {
        name = "discord-x11";
        paths = [ discord ];
        nativeBuildInputs = [ makeWrapper ];
        postBuild = ''
          for bin in discord Discord; do
            rm $out/bin/$bin
            makeWrapper ${discord}/bin/$bin $out/bin/$bin --add-flags "--ozone-platform=x11"
          done
        '';
      })
      spotify
      ghostty
      obs-studio
    ];
  };
}
