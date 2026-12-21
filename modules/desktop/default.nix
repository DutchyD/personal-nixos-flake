{ lib, ... }:

{
  imports = [
    ./graphical.nix
    ./plasma.nix
    ./umbriel.nix
  ];

  options.custom.desktop = lib.mkOption {
    type = lib.types.enum [
      "plasma"
      "umbriel"
      "none"
    ];
    default = "umbriel";
    description = "Desktop environment of this boot entry. Only specialisations should set it.";
  };

  # Every host gets a Plasma boot entry next to the default Umbriel one.
  config.specialisation.plasma.configuration.custom.desktop = "plasma";
}
