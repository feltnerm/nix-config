{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.feltnerm.developer.ai;
  mcpCfg = config.programs.mcp;

  # pi's built-in MCP client reads ~/.pi/agent/mcp.json and the HM pi module
  # has no enableMcpIntegration, so render programs.mcp.servers ourselves.
  # transformMcpServer resolves enabled/disabled and drops null/empty fields
  # (pi treats a server with a `url` key as HTTP, even when null).
  piMcpServers = lib.mapAttrs (
    name: server:
    lib.hm.mcp.transformMcpServer {
      inherit server;
      # pi has no {file:...} env syntax; read file-backed env in a wrapper
      extraTransforms = [ (lib.hm.mcp.wrapEnvFilesCommand { inherit pkgs name; }) ];
    }
  ) mcpCfg.servers;
in
{
  config = lib.mkIf config.feltnerm.developer.ai.enable {
    programs.nixvim.plugins.codecompanion = {
      enable = lib.mkDefault true;
      settings = {
        display = {
          action_palette = {
            provider = lib.mkDefault "snacks";
          };
        };
        interactions.cli = {
          agent = "pi";
          agents = {
            pi = {
              cmd = "pi";
              args = [ ];
              resume_args = [ "--continue" ];
              description = "pi";
            };
          };
        };
      };
    };

    home = {
      shellAliases.nvimz = ''nvim -c "lua vim.defer_fn(function() vim.cmd('CodeCompanionCLI') end, 100)"'';

      file.".pi/agent/mcp.json" = lib.mkIf (mcpCfg.enable && mcpCfg.servers != { }) {
        text = builtins.toJSON {
          "$schema" = "https://pi.dev/schemas/mcp.schema.json";
          mcpServers = piMcpServers;
        };
      };

      packages =
        with pkgs;
        [
          nono
          rtk
          spec-kit
        ]
        ++ lib.optionals cfg.local.enable [
          llmfit
          llama-cpp
        ];
    };

    services.ollama = {
      # fails on aarm64-darwin
      enable = lib.mkDefault cfg.local.enable;
    };

    programs = {
      antigravity-cli.enable = lib.mkDefault cfg.antigravity.enable;

      pi-coding-agent = {
        enable = lib.mkDefault true;
        mutableSettings = lib.mkDefault true;
        extraPackages = [
          pkgs.nodejs
          pkgs.bun
        ];
        settings = {
          npmCommand = lib.mkDefault [ (lib.getExe pkgs.pnpm) ];
          selfUpdateCommand = lib.mkDefault [
            "sh"
            "-c"
            "echo 'pi is managed by Nix' >&2; exit 1"
          ];
        };
      };

      opencode = lib.mkIf cfg.opencode.enable {
        enable = true;
        enableMcpIntegration = lib.mkDefault true;
        settings = {
          autoupdate = lib.mkDefault false;
          enabled_providers = lib.mkDefault (
            lib.unique (
              lib.optional (cfg.opencode.provider.name != null) cfg.opencode.provider.name
              ++ lib.attrNames cfg.opencode.providers
            )
          );
          provider = lib.mkMerge [
            (lib.mkDefault (
              lib.optionalAttrs (cfg.opencode.provider.name != null) {
                ${cfg.opencode.provider.name} = cfg.opencode.provider.settings;
              }
            ))
            (lib.mapAttrs (_: p: p.settings) cfg.opencode.providers)
          ];
          plugin = lib.mkDefault (
            lib.unique (lib.concatMap (p: p.plugins) (lib.attrValues cfg.opencode.providers))
          );
        }
        // lib.optionalAttrs (cfg.opencode.agents != { }) {
          agent = cfg.opencode.agents;
        };
      };
    };
  };
}
