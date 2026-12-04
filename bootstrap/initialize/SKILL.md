---
name: initialize
description: Bootstrap this cross-project Claude Code tooling from Git. Invoke with /initialize on a new machine, or to refresh, to clone/pull the claude-dev-system-public repo into ~/GitHub/claude-dev-system-public and install its skills, the session-start initiation hook, and the continuous-improvement rule into ~/.claude.
disable-model-invocation: true
allowed-tools: Bash(git *), Bash(bash *), Bash(mkdir *), Bash(ln *)
---

# Initialize the dev-system

Pull the canonical tooling from Git and wire it locally. The checkout lives in the visible `~/GitHub/claude-dev-system-public` (browsable like any other project); `~/.claude` gets skill symlinks, a settings pointer, and real copies of agent definitions (by design, not a symlink — see `plans/agent-def-copy-not-symlink.md`), all regenerable.

```!
REPO="$HOME/GitHub/claude-dev-system-public"
mkdir -p "$HOME/GitHub"
if [ -d "$REPO/.git" ]; then
  echo "Updating $REPO"; git -C "$REPO" pull --ff-only
else
  echo "Cloning claude-dev-system-public"; git clone https://github.com/vankleekkw/claude-dev-system-public.git "$REPO"
fi
# Back-compat shim: anything referencing ~/.claude/dev-system resolves to the visible checkout
ln -sfn "$REPO" "$HOME/.claude/dev-system"
bash "$REPO/install.sh"
```

After the block runs, report what was installed (skills, session-start hook, CLAUDE.md rule, feedback log) and note the initiation routine runs on next launch.
