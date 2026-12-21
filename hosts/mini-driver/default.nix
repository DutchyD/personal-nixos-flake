{
  imports = [ ./hardware-configuration.nix ];

  custom = {
    development.enable = true;
    docker.enable = true;
    gaming.enable = true;
    nixLd.enable = true;
    ollama.enable = true;
  };

  specialisation.umbriel.configuration = {
    custom.desktop = "umbriel";

    # Mirrors [output.DP-1] in home/dutchy/umbriel.toml so login does not trigger a modeset.
    services.displayManager.noctalia-greeter.settings.output = {
      width = 5120;
      height = 1440;
      refresh_rate = 120;
      scale = 1.0;
    };
  };

  system.stateVersion = "26.05";
}
