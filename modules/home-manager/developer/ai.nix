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

    # AI keybindings and which-key groups live with the plugins they drive and
    # follow the effective plugin enable flags, so selecting `home-ai` without
    # `home-developer` still wires them up.
    programs.nixvim = {
      keymaps =
        lib.optionals config.programs.nixvim.plugins.codecompanion.enable [
          {
            key = "<leader>at";
            action = "<cmd>CodeCompanionChat Toggle<cr>";
            options = {
              desc = "codecompanion chat toggle";
            };
          }
          {
            key = "<leader>ai";
            mode = [
              "n"
              "v"
            ];
            action = "<cmd>CodeCompanion<cr>";
            options = {
              desc = "codecompanion inline";
            };
          }
          {
            key = "<leader>aa";
            mode = [
              "n"
              "v"
            ];
            action = "<cmd>CodeCompanionActions<cr>";
            options = {
              desc = "codecompanion actions";
            };
          }
          {
            key = "<leader>al";
            action = "<cmd>CodeCompanionCLI<cr>";
            options = {
              desc = "codecompanion cli";
            };
          }
          {
            key = "<leader>aL";
            action = "<cmd>CodeCompanionCLI!<cr>";
            options = {
              desc = "codecompanion cli (submit)";
            };
          }
          {
            key = "<leader>ax";
            mode = "v";
            action = "<cmd>CodeCompanionChat Add<cr>";
            options = {
              desc = "codecompanion add to chat";
            };
          }
        ]
        ++ lib.optionals config.programs.nixvim.plugins.opencode.enable [
          {
            key = "<leader>oa";
            mode = [
              "n"
              "x"
            ];
            action = "<cmd>lua require('opencode').ask('@this: ', { submit = true })<cr>";
            options = {
              desc = "opencode ask";
            };
          }
          {
            key = "<leader>ox";
            mode = [
              "n"
              "x"
            ];
            action = "<cmd>lua require('opencode').select()<cr>";
            options = {
              desc = "opencode select action";
            };
          }
          {
            key = "<leader>ot";
            mode = "n";
            action = "<cmd>lua require('opencode').toggle()<cr>";
            options = {
              desc = "opencode toggle";
            };
          }
          {
            key = "<leader>or";
            mode = [
              "n"
              "x"
            ];
            action = "v:lua.require'opencode'.operator('@this ')";
            options = {
              desc = "opencode add range";
              expr = true;
            };
          }
          {
            key = "<leader>ol";
            mode = "n";
            action = "v:lua.require'opencode'.operator('@this ') .. '_'";
            options = {
              desc = "opencode add line";
              expr = true;
            };
          }
          {
            key = "<leader>oU";
            mode = "n";
            action = "<cmd>lua require('opencode').command('session.half.page.up')<cr>";
            options = {
              desc = "opencode scroll up";
            };
          }
          {
            key = "<leader>oD";
            mode = "n";
            action = "<cmd>lua require('opencode').command('session.half.page.down')<cr>";
            options = {
              desc = "opencode scroll down";
            };
          }
        ];

      plugins = {
        opencode = {
          enable = lib.mkDefault true;
          settings = {
            # provider = {
            #   enabled = lib.mkDefault "snacks";
            # };
          };
        };

        which-key.settings.spec =
          lib.optionals config.programs.nixvim.plugins.codecompanion.enable [
            {
              __unkeyed-1 = "<leader>a";
              group = "CodeCompanion";
              icon = "󰡣 ";
            }
          ]
          ++ lib.optionals config.programs.nixvim.plugins.opencode.enable [
            {
              __unkeyed-1 = "<leader>o";
              group = "OpenCode";
              icon = "󰚩 ";
            }
          ];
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
