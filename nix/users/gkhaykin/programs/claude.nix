{ lib, pkgs, ... }:
let
  mcpServers = (import ./agents/mcp.nix { inherit lib pkgs; }).claude;

  skillSources = (import ../../shared/programs/agents/skills.nix { inherit lib; }) ./agents/skills;
  skillFiles = lib.mapAttrs' (
    skillName: source:
    lib.nameValuePair ".claude/skills/${skillName}" {
      inherit source;
      recursive = true;
    }
  ) skillSources;
in
{
  home.file = skillFiles;

  # Preserve Claude's mutable user settings while enforcing attribution preferences.
  home.activation.claudeAttribution = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings_file="$HOME/.claude/settings.json"

    if [[ -v DRY_RUN ]]; then
      verboseEcho "Would disable Claude commit and PR attribution"
    else
      install -d -m 700 "$(dirname "$settings_file")"

      if [[ -f "$settings_file" ]]; then
        ${lib.getExe pkgs.jq} \
          '.attribution = { commit: "", pr: "", sessionUrl: false }' \
          "$settings_file" > "$settings_file.tmp"
      else
        printf '%s\n' '{"attribution":{"commit":"","pr":"","sessionUrl":false}}' > "$settings_file.tmp"
      fi

      mv "$settings_file.tmp" "$settings_file"
    fi
  '';

  # Claude keeps user MCP servers in ~/.claude.json next to state it rewrites at runtime, so replace only that key.
  # Servers registered outside this configuration are removed.
  home.activation.claudeMcpServers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    state_file="$HOME/.claude.json"

    if [[ -v DRY_RUN ]]; then
      verboseEcho "Would set Claude MCP servers in $state_file"
    else
      [[ -f "$state_file" ]] || printf '{}\n' > "$state_file"

      ${lib.getExe pkgs.jq} \
        --argjson servers ${lib.escapeShellArg (builtins.toJSON mcpServers)} \
        '.mcpServers = $servers' \
        "$state_file" > "$state_file.tmp"

      mv "$state_file.tmp" "$state_file"
    fi
  '';
}
