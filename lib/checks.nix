{
  pkgs,
  nixosConfigurations,
  source,
}:

let
  inherit (pkgs) lib;

  referenceHost = nixosConfigurations.${lib.head (lib.attrNames nixosConfigurations)};

  withDesktop =
    desktop:
    referenceHost.extendModules {
      modules = [ { custom.desktop = desktop; } ];
    };

  plasmaHost = withDesktop "plasma";
  headlessHost = withDesktop "none";

  hasPlasma =
    config: config.services.desktopManager.plasma6.enable || config.services.displayManager.sddm.enable;
in
{
  formatting = pkgs.runCommand "formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
    cd ${source}
    find . -name '*.nix' -exec nixfmt --check {} +
    touch $out
  '';

  plasma-exclusion =
    assert lib.assertMsg (lib.all (host: host.config.specialisation ? plasma) (
      lib.attrValues nixosConfigurations
    )) "Every host must have a plasma specialisation";
    assert lib.assertMsg (hasPlasma plasmaHost.config) "Plasma must be enabled when it is selected";
    assert lib.assertMsg (
      !hasPlasma referenceHost.config
    ) "Plasma must be absent from the default Umbriel entry";
    assert lib.assertMsg (
      !hasPlasma headlessHost.config
    ) "Plasma must be absent when no desktop is selected";
    pkgs.runCommand "plasma-exclusion" { } "touch $out";
}
