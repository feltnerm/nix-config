{
  config,
  lib,
  ...
}:
{
  programs.nixvim.plugins = {
    # Copilot integration follows the native plugin flag. Importing the AI
    # bundle wires up Blink when the caller enables Copilot; it does not turn
    # Copilot on by itself.
    copilot-lua.settings = {
      # let blink take over
      suggestion.enabled = false;
      panel.enabled = false;
    };

    blink-cmp = lib.mkIf config.programs.nixvim.plugins.blink-copilot.enable {
      settings.sources = {
        default = [
          "lsp"
          "snippets"
          "path"
          "copilot"
          "buffer"
        ];
        providers.copilot = {
          enabled = lib.mkDefault true;
          name = "copilot";
          module = "blink-copilot";
          async = true;
          score_offset = -100;
        };
      };
    };
  };
}
