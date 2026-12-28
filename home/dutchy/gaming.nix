{
  lib,
  pkgs,
  osConfig,
  ...
}:

{
  config = lib.mkIf (osConfig.custom.gaming.enable && osConfig.custom.desktop != "none") {
    home.packages = with pkgs; [
      # Without fifo-v1 in the compositor, SDL picks XWayland while LWJGL loads EGL, and OpenGL fails to load.
      (symlinkJoin {
        name = "lunar-client";
        paths = [ lunar-client ];
        nativeBuildInputs = [ makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/lunarclient --set-default SDL_VIDEO_DRIVER wayland,x11
        '';
      })
      lutris
      wineWow64Packages.stable
      winetricks
    ];
  };
}
