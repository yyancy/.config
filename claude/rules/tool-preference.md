# Tool Preference

For reading, searching, and editing files, use Claude Code's built-in Read, Grep, Glob, and Edit tools first. The preferences below apply when a shell command is needed.

Prefer:

- `rg` over `grep`
- `fd` over `find`
- `bat` over `cat` (for output shown to the user; read files yourself with Read)
- `jq` for JSON
- `yq` for YAML
- `ast-grep` for structural code search, e.g. `ast-grep run -p '$A.equals($B)' -l java`

`rg` and `fd` skip hidden and gitignored files by default. Hidden paths (`~/.m2`, `.claude/`) need `rg --hidden` / `fd -H`. Gitignored paths (`target/`) need `rg --no-ignore` / `fd -I`. Use `rg -uu` / `fd -HI` for both.

For code analysis:

1. Search with the Grep tool, or `rg` in the shell.
2. Use `ast-grep` when syntax-aware search is needed.
3. Read the implementation before drawing conclusions.
