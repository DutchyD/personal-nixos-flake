{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.ollama.enable = lib.mkEnableOption "the Ollama server with Vulkan GPU acceleration";

  config = lib.mkIf config.custom.ollama.enable {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
      loadModels = [ "embeddinggemma-2" ];
    };

    environment.systemPackages = [ config.services.ollama.package ];
  };
}
