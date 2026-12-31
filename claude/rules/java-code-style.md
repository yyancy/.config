---
paths:
- "**/*.java"
---

# Java Backend Rules

Related: `java-comments.md`, `java-naming.md`, `spring-practices.md`, `api-naming.md`.

## Logging

- English only; one `[PascalCaseAction]` prefix per business workflow (fallback: method name).
- Log key steps, decisions, external calls, and exceptions; never meaningless start/end/success/failed logs.
- Include business IDs; skip traceId when MDC injects it (lib-base `MdcLogFilter`).
- Use `{}` placeholders, never concatenation. Log request/response for important external calls.
- Pass the exception last to keep the stack trace, and add context.
- `warn` for expected business failures; `error` only when someone must act (lib-base `HiAppender` forwards ERROR to Ruliu).
- Never log phone numbers, ID numbers, passwords, tokens, or secrets.

```java
log.info("[CreateSession] Existing session found, uid={}, sessionId={}", uid, sessionId);
log.error("[SyncOrder] Downstream call failed, orderId={}, request={}", orderId, request, e);
```

## Code Style

- No `System.out.println` or `e.printStackTrace()`.
- Prefer Hutool and Guava when already present; never add a dependency for one utility.
- Smallest change that solves the problem; edit existing code rather than adding abstractions; keep the module's style.
- Blank lines separate major phases (validation, retrieval, business logic, persistence); keep tightly coupled statements together.

## Java Version

Detect from `pom.xml` (`maven.compiler.release` / `source` / `java.version`, `<release>`) or Gradle (`sourceCompatibility` / `toolchain`); default Java 8.

- 8: lambda, Stream, `Optional`, `java.time` · 10: `var` when obvious · 11: `isBlank`/`strip`, `List.of`/`Map.of` · 14: switch expressions · 15: text blocks · 16: records, `instanceof` patterns · 17: sealed classes · 21: switch/record patterns, `getFirst`/`getLast`, virtual threads
- Never use newer features or `--enable-preview`; apply them to new or changed code only.
- No records for MyBatis entities or anything needing setters or a no-arg constructor. Records for JSON bodies only with Jackson 2.12+.
- Do not move existing thread pools to virtual threads unless asked.

## Null Safety

Add null handling only where a value can realistically be null.

- Validate nullable input early and return early; return empty collections, not `null`; `Objects.requireNonNull()` for invalid null.
- Compare with `Objects.equals()` / `StrUtil.equals()` or constant first; never call `equals()` on a nullable object.
- Handle nullable results from DAO, RPC, Redis, cache, HTTP, and third-party libraries; avoid unboxing nullable wrappers.
- No chained calls on nullable objects, and no defensive code that hurts readability without adding safety.

## Dependency Investigation

When a class definition is missing: (1) check the repository index in `~/.claude/CLAUDE.md`, read local source if listed; (2) search the module, then siblings; (3) check `pom.xml`, then `mvn dependency:tree -Dincludes=<groupId>`; (4) inspect `-sources.jar` in `~/.m2/repository`, else `unzip -l` / `javap -p`; (5) report the providing dependency, version, and chain.
