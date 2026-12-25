---
paths:
- "**/*.java"
---

# Java Backend Rules

Related rules: `java-comments.md` (Javadoc and comments), `java-naming.md` (class, method, variable, time names), `spring-practices.md` (Spring), `api-naming.md` (HTTP paths and actions).

## Logging

- Write logs in English: prefix, message, and parameter names. Keep business terms, class names, and identifiers as they are.
- Prefix each log with the business action in brackets and PascalCase, e.g. `[CreateSession]`, falling back to the method name. Use one prefix per business workflow.
- Log key business steps, decisions, external calls, and exceptions. No meaningless logs such as start, end, success, failed.
- Include business identifiers (uid, orderId, sessionId). Do not add traceId manually if MDC injects it (lib-base `MdcLogFilter`).
- Use `{}` placeholders, never concatenation.
- Include request/response for important external calls when useful.
- Pass the exception as the last argument to keep the stack trace, and always add context.
- Expected business failures use `warn`. Use `error` only when someone must intervene: lib-base `HiAppender` forwards ERROR logs to Ruliu groups.
- Never log phone numbers, ID numbers, passwords, tokens, or secrets.

```java
log.info("[CreateSession] Existing session found, uid={}, sessionId={}", uid, sessionId);
log.error("[SyncOrder] Downstream call failed, orderId={}, request={}", orderId, request, e);
```

## Code Style

- Never use `System.out.println` or `e.printStackTrace()`.
- Prefer Hutool and Guava when the module already has them. Do not add a dependency for one utility.
- Make the smallest change that solves the problem. Prefer editing existing code over new abstractions, utility classes, or patterns, and keep the module's style.
- Separate major phases in a method (validation, retrieval, business logic, persistence) with blank lines. Keep tightly coupled statements together.

## Java Version

Find the project's Java version first: `maven.compiler.release` / `source` / `java.version` in `pom.xml` or its parent, `<release>` in `maven-compiler-plugin`, or Gradle `sourceCompatibility` / `java.toolchain.languageVersion`. If none, assume Java 8. Use the features the version supports when they simplify the code:

- 8: lambda, Stream, `Optional`, `java.time`
- 10: `var` when the type is obvious
- 11: `String.isBlank()` / `strip()`, `List.of()` / `Map.of()`
- 14: switch expressions. 15: text blocks for SQL, JSON, templates
- 16: records for immutable value objects, `instanceof` patterns
- 17: sealed classes
- 21: `switch` patterns, record patterns, `getFirst()` / `getLast()`, virtual threads

Constraints:

- Never use newer features or `--enable-preview`.
- Apply new features to new or changed code only. Do not rewrite existing code to adopt them.
- No records for MyBatis entities or classes needing setters or a no-arg constructor. Use a record for a JSON request/response only if Jackson is 2.12+.
- Do not move existing thread pools to virtual threads unless asked.

## Null Safety

Prefer the simpler, safer, less NPE-prone code. Add null handling only where a value can realistically be null.

- Validate nullable input early and return early.
- Return empty collections, not `null`.
- `Objects.requireNonNull()` when `null` is invalid.
- Compare with `Objects.equals()` / `StrUtil.equals()` or constant first (`"SUCCESS".equals(status)`). Never call `equals()` on a nullable object.
- Handle nullable results from DAO, RPC, Redis, cache, HTTP clients, and third-party libraries.
- Avoid auto-unboxing nullable wrappers.
- No chained calls on nullable objects, and no defensive code that hurts readability without adding safety.

## Dependency Investigation

When a class definition cannot be found:

1. Check the repository index in global `~/.claude/CLAUDE.md`. If listed, read the local source and stop.
2. Search the current module, then sibling modules.
3. Check `pom.xml`, then `mvn dependency:tree -Dincludes=<groupId>` for the artifact, version, and transitive chain.
4. If the jar must be inspected, prefer `-sources.jar` in `~/.m2/repository`, else `unzip -l` and `javap -p`.
5. Report the providing dependency, version, and chain.
