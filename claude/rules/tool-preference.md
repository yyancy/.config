# Tool Preference

Use built-in Read, Grep, Glob, and Edit first; when a shell command is needed:

- `rg` over `grep`, `fd` over `find`, `bat` over `cat` (for user-facing output; read with Read), `jq` for JSON, `yq` for YAML, `ast-grep` for structural search (e.g. `ast-grep run -p '$A.equals($B)' -l java`).
- `rg`/`fd` skip hidden and gitignored files: `--hidden` / `-H` for hidden (`~/.m2`, `.claude/`), `--no-ignore` / `-I` for gitignored (`target/`), `-uu` / `-HI` for both.
- Code analysis: search with Grep or `rg`; use `ast-grep` for syntax-aware search; read the implementation before concluding.
