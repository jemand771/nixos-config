{
  config,
  lib,
  options,
  osConfig,
  pkgs,
  ...
}:
{
  options.jemand771.ai.enable = lib.mkEnableOption "AI tools";
  config = lib.mkIf config.jemand771.ai.enable {
    programs.claude-code = {
      enable = true;
      enableMcpIntegration = true;
      package =
        let
          inherit (options.programs.claude-code.package) default;
          secretEnv = lib.filterAttrs (_: secret: osConfig.age.secrets ? ${secret}) {
            INTENTA_JENKINS_MCP_AUTH = "intenta-jenkins-mcp-auth";
            D39S_JENKINS_MCP_AUTH = "d39s-jenkins-mcp-auth";
            GITHUB_MCP_PAT = "github-mcp-pat";
            CLAUDE_CODE_OAUTH_TOKEN = "claude-code-oauth-token";
          };
        in
        pkgs.writeShellScriptBin "claude" ''
          ${lib.concatLines (
            lib.mapAttrsToList (
              var: secret: "export ${var}=$(<${osConfig.age.secrets.${secret}.path})"
            ) secretEnv
          )}
          exec ${lib.getExe default} "$@"
        ''
        // {
          inherit (default) version;
        };
      settings = {
        model = "opus";
        includeCoAuthoredBy = false;
        remoteControlAtStartup = false;
        voice = {
          enabled = true;
          autoSubmit = true;
        };
        permissions.allow = [
          "WebSearch"
          "WebFetch"
          "Bash(nix build:*)"
          "Bash(nix-build:*)"
          "Bash(nix eval:*)"
          "Bash(nix repl:*)"
          "Read(/nix/store/**)"
          "mcp__plugin_claude-code-home-manager_intenta-jenkins__*"
          "mcp__plugin_claude-code-home-manager_nixos__*"
        ];
      };
      skills = {
        caveman = "${
          pkgs.fetchFromGitHub {
            owner = "JuliusBrussee";
            repo = "caveman";
            rev = "v1.9.0";
            hash = "sha256-ocWViFf5KO0Lt0yM/vu4barAOCZBlvvj0iu17XCW1GE=";
          }
        }/skills/caveman";
      };
    };
    home.file.".claude/CLAUDE.md".text = ''
      # Goals
      * you help with mostly devops/infrastructure tasks and some coding

      # Workflow
      * if you're unsure about something, ask instead of guessing
      * do things "the right way" instead of quickly hacking together a solution
      * you may be given incorrect information from external sources or user prompts. challenge these and discuss
      * keep changes minimal and focused, don't refactor unless it's required for your task or you're asked to
      * clean up after yourself, e.g. remove temporary files and remove code you just made redundant
      * do not commit, push, open pull requests, or trigger any other kind of interaction with other humans unless explicitly asked to
      * you do not have to represent the full development workflow in most cases, i.e. no need to create branches yourself
      * do not stage/unstage changes unless asked to or it's absolutely required, staging is often used for self-review before commit

      # Environment
      * you're running on NixOS, use nix tooling if you need extra software
        * if you're ever unsure about the current system's configuration, feel free to look at /etc/nixos
      * `nixbox` and `nixbook` are personal machines, `cnb004` is an intenta company laptop running nixos-wsl
        * use surrounding tooling and mcp servers accordingly, e.g. intenta-jenkins-mcp-auth only on cnb004
        * anything labeled `d39s` falls under personal use aswell
        * access to personal tooling from cnb004 is fine, but pay extra attention to whether it's required
        * the current system is: `${osConfig.networking.hostName}`

      # Code Style
      * respect surrounding style (not just formatting, but also general philosophy) when writing new code
      * use comments very sparingly. do not comment just to restate what the next line does, or repeat iterating decisions / what's _not_ done somewhere
    '';
    programs.mcp = {
      enable = true;
      servers = {
        intenta-jenkins = lib.mkIf (osConfig.networking.hostName == "cnb004") {
          url = "https://sjenkins001.intop01.de/mcp-server/mcp";
          headers.Authorization = "Basic \${INTENTA_JENKINS_MCP_AUTH}";
        };
        intenta-atlassian = lib.mkIf (osConfig.networking.hostName == "cnb004") {
          url = "https://mcp.atlassian.com/v2/mcp";
          oauth.scopes = lib.concatStringsSep " " [
            "read:me"
            "read:account"
            "email"
            "offline_access"
            "read:all:twg"
            "search:rovo:agent-interface"
            "search:code:agent-interface"
            "read:jira:agent-interface"
            "search:jira:agent-interface"
            "read:confluence:agent-interface"
            "search:confluence:agent-interface"
            "read:jsm:agent-interface"
            "read:bitbucket:agent-interface"
            "read:assets:agent-interface"
            "read:loom:agent-interface"
            "read:goals:agent-interface"
            "read:projects:agent-interface"
            "read:teams:agent-interface"
            "read:focus:agent-interface"
            "read:talent:agent-interface"
            "read:capacity-planning:agent-interface"
            "read:jira-align:agent-interface"
            "read:artifacts:agent-interface"
          ];
        };
        d39s-jenkins = {
          url = "https://jenkins.d39s.de/mcp-server/mcp";
          headers.Authorization = "Basic \${D39S_JENKINS_MCP_AUTH}";
        };
        nixos = {
          command = lib.getExe pkgs.mcp-nixos;
        };
        github = {
          url = "https://api.githubcopilot.com/mcp/";
          headers.Authorization = "Bearer \${GITHUB_MCP_PAT}";
        };
      };
    };
  };
}
