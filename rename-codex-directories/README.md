# Codex Workspace Rebind Utility

`move_codex.sh` updates Codex's local state after a project folder is renamed or moved, so existing messaging threads continue to point at the new workspace path.

The script works by copying `~/.codex`, replacing every literal occurrence of the old repo path with the new repo path in the copy, validating the result, and then swapping the edited copy into place. It keeps rollback copies of the original Codex store.

## Usage

1. Fully quit the Codex desktop app.
2. Run the script:

   ```bash
   bash move_codex.sh
   ```

3. Enter the old repo path when prompted.
4. Enter the new repo path when prompted.
5. Confirm the final prompt after reviewing the displayed paths.
6. Restart Codex, open the renamed repo, and run:

   ```bash
   codex resume --all
   ```

## Safety Behavior

- Refuses to continue unless you confirm Codex is fully quit.
- Refuses to continue if a running Codex process is detected.
- Creates a timestamped backup before editing.
- Edits a separate working copy instead of the live `~/.codex` directory.
- Uses literal path replacement, so paths containing characters like `$` or `|` are handled correctly.
- Aborts before promotion if replacement validation fails.
- Moves the previous live Codex store aside before promoting the edited copy.

## Rollback

At the end of a successful run, the script prints a rollback command like:

```bash
rm -rf "$HOME/.codex" && mv "$HOME/.codex-original-YYYYMMDD-HHMMSS" "$HOME/.codex"
```

Use the exact command printed by the script because the timestamped rollback directory changes on every run.

## Files Created

For each run, the script creates timestamped paths under `$HOME`:

- `.codex-backup-YYYYMMDD-HHMMSS`: initial backup copy.
- `.codex-edit-YYYYMMDD-HHMMSS`: editable working copy, only left behind if the script exits before promotion.
- `.codex-original-YYYYMMDD-HHMMSS`: previous live store after a successful swap.
- `codex-files-with-old-path-YYYYMMDD-HHMMSS.txt`: list of files that matched the old path.
