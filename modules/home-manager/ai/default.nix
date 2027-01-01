{
  pkgs,
  lib,
  ...
}:
{
  home.packages = with pkgs; [
    llmfit
    llama-cpp
  ];

  services.ollama = {
    # fails on aarch64-darwin
    enable = lib.mkDefault true;
  };
}
