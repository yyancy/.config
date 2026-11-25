---
paths:
- "**/*.java"
---

# Java Backend Rules

Comment and Javadoc rules are in `java-comments.md`.

## Logging

- Write all log content in English: the prefix, the message text, and parameter names. Keep business terms, class names, and identifiers in their original form.
- Prefix every log with the business action in English, in brackets and PascalCase, e.g. `[CreateSession]`. Fall back to the method name. Use the same prefix across one business workflow.
- Log key business steps, decisions, external calls, and exceptions. Avoid meaningless logs such as start, end, success, failed.
- Include business identifiers (uid, orderId, sessionId, etc.) when available. If the project injects traceId through MDC (e.g. lib-base `MdcLogFilter`), do not add it manually.
- Use `{}` placeholders, never string concatenation.
- Include request/response for important external calls when useful.
- Pass the exception object as the last argument so the stack trace is kept. Always include context in exception logs.
- Levels: expected business failures use `warn`; use `error` only when someone must intervene. lib-base `HiAppender` forwards ERROR logs to Ruliu groups, so misuse floods alerts.
- Never log sensitive data: phone numbers, ID numbers, passwords, tokens, secrets.

```java
log.info("[CreateSession] Existing session found, uid={}, sessionId={}", uid, sessionId);
log.error("[SyncOrder] Downstream call failed, orderId={}, request={}", orderId, request, e);
```

## Code Style

- Never use `System.out.println` or `e.printStackTrace()`.
- Prefer Hutool and Guava utilities when the module already depends on them. Do not add a dependency just for a utility.
- Method and variable names must be meaningful English names. Avoid unnecessary abbreviations.
- Time-related names must carry time semantics: `startTime`, `endTime`, `createTime`, `expireTime`, `queryStartTime`. Avoid `time`, `date`, `timestamp`, `t`.

## Java Version Features

Determine the project's Java version before choosing language features:

- Maven: `maven.compiler.release` / `maven.compiler.source` / `java.version` in `pom.xml` or its parent pom, or `<release>` / `<source>` in `maven-compiler-plugin`.
- Gradle: `sourceCompatibility` or `java.toolchain.languageVersion`.
- If none is found, assume Java 8.

Use the features that the version supports when they make the code simpler or safer, for example:

- 8: lambda, Stream, `Optional`, `java.time`
- 10: `var` for local variables when the type is obvious from the right-hand side
- 11: `String.isBlank()` / `strip()`, `List.of()` / `Map.of()`
- 14: switch expressions
- 15: text blocks for multi-line SQL, JSON, or templates
- 16: records for immutable DTOs and value objects, pattern matching for `instanceof`
- 17: sealed classes and interfaces
- 21: pattern matching for `switch`, record patterns, `SequencedCollection.getFirst()` / `getLast()`, virtual threads

Constraints:

- Never use features above the project's version or preview features (`--enable-preview`).
- Apply new features to new or changed code only. Do not rewrite existing code just to adopt them.
- Keep consistent with the surrounding code. Do not use records for MyBatis entities or classes that need setters or a no-arg constructor.
- Do not switch existing thread pools to virtual threads unless asked.

## Null Safety

- Prefer the implementation that is simpler, safer, and less prone to NPE.
- Add null handling only when a value can realistically be null. Do not add redundant checks for provably non-null values.

Prefer:

- Validate nullable inputs early and return early.
- Return empty collections instead of `null` where appropriate.
- Use `Objects.requireNonNull()` when `null` is not a valid input.
- Compare with `Objects.equals()` / `StrUtil.equals()`, or put the constant first (`"SUCCESS".equals(status)`). Never call `equals()` on a nullable object.
- Handle nullable results from DAO, RPC, Redis, cache, HTTP clients, and third-party libraries.
- Avoid auto-unboxing nullable wrappers (`Boolean`, `Integer`, `Long`, etc.).

Avoid:

- Chained calls on nullable objects.
- Defensive code that hurts readability without improving safety.

## Code Changes

- Make the smallest change that solves the problem.
- Prefer modifying existing code over introducing new abstractions, utility classes, frameworks, or design patterns.
- Preserve the existing module coding style.

## Code Readability

- Separate major phases within a method (validation, data retrieval, business logic, persistence) with blank lines.
- Keep tightly coupled statements and control structures together. Avoid both dense uninterrupted blocks and excessive blank lines.

## Dependency Investigation

When a class definition cannot be found:

1. Check the local repository index in the global `~/.claude/CLAUDE.md`. If the coordinate is listed, read the local source directly and stop here.
2. Search the current module, then sibling modules.
3. Check `pom.xml` dependencies.
4. Run `mvn dependency:tree -Dincludes=<groupId>` to find the providing artifact, its version, and the transitive chain.
5. If the jar must be inspected, prefer the `-sources.jar` in `~/.m2/repository`; otherwise use `unzip -l` and `javap -p`.
6. Report the providing dependency, version, and chain if transitive.
