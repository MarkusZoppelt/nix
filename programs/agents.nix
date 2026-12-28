# Point Claude Code and OpenCode at my agent rules and skills.
#
# The files live in ~/.agents, a private jj repo. This only makes the links, so
# edits there work without a rebuild. Add a new skill's name to the list.
{ config, lib, ... }:
let
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/${path}";
  skills = [
    "dispatch"
    "handoff"
    "incremental-commits"
    "orchestrate"
    "pr-review"
    "simplify"
  ];
in
{
  home.file = {
    ".claude/CLAUDE.md".source = link "AGENTS.md";
    ".config/opencode/AGENTS.md".source = link "AGENTS.md";
  }
  # OpenCode finds ~/.agents/skills by itself. Claude Code does not.
  // lib.genAttrs' skills (
    name:
    lib.nameValuePair ".claude/skills/${name}" {
      source = link "skills/${name}";
    }
  );

  # Without the repo the links dangle silently.
  home.activation.checkAgents = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -e "$HOME/.agents/AGENTS.md" ]]; then
      warnEcho "~/.agents is missing, so agents have no rules or skills. Clone it before running 'rex skill setup'."
    fi
  '';
}
