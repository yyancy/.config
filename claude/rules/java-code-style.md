---
paths:
- "**/*.java"
---

# Java Backend Rules


## Logging

* Use a business action name as the log prefix (fallback to method name).
* Use the same prefix across the same business workflow.
* Log key business steps, decisions, external calls, and exceptions.
* Always include business identifiers (uid, orderId, sessionId, traceId, etc.) when available.
* Prefer structured logging with placeholders.
* Avoid meaningless logs such as start, end, success, failed.
* Include request/response for important external calls when useful.
* Always include context information in exception logs.

## Comments

* JavaDoc MUST be written in Simplified Chinese.
* Class field comments MUST use JavaDoc.
* Public methods MUST have JavaDoc.
* Complex business methods MUST have JavaDoc explaining business purpose and key rules.
* Add concise comments for complex logic, edge cases, or non-obvious behavior.
* Explain WHY, not WHAT.
* Inline comments MUST be written in Simplified Chinese.
* Do not use // comments for class fields.

## Code Style

* Never use `System.out.println`.
* Use `Objects.equals()` or `StrUtil.equals()` for comparisons.
* Never call `equals()` on nullable objects.
* Prefer Hutool and Guava utilities when appropriate.
* Method and variable names must be meaningful English names.
* Avoid unnecessary abbreviations.


## Null Safety

- Prefer code that minimizes the risk of `NullPointerException` (NPE).
- When multiple implementations are possible, prefer the one that is simpler, safer, and less prone to NPEs.
- Do not introduce unnecessary null checks solely for defensive programming. Add null handling only when there is a realistic possibility that a value may be null.

### Prefer

- Validate nullable inputs early.
- Use early returns to simplify null handling.
- Return empty collections instead of `null` where appropriate.
- Use `Objects.requireNonNull()` when `null` is not a valid input.
- Use `Objects.equals()` for nullable object comparisons.
- Use constant-first string comparisons (e.g. `"SUCCESS".equals(status)`).
- Handle nullable return values from DAO, RPC, Redis, Cache, HTTP clients, and third-party libraries appropriately.
- Avoid auto-unboxing nullable wrapper types (`Boolean`, `Integer`, `Long`, etc.).

### Avoid

- Unsafe chained method calls on nullable objects.
- Invoking methods on values that may be `null`.
- Redundant null checks when values are provably non-null.
- Excessive defensive programming that reduces readability without improving safety.



## Time Naming

* Time-related variables and methods must contain explicit time semantics.

Good examples:

```java
startTime
endTime
createTime
updateTime
expireTime
queryStartTime
queryEndTime
```

Avoid:

```java
time
date
timestamp
t
```

## Code Changes

* Make the smallest possible change that solves the problem.
* Prefer modifying existing code over introducing new abstractions.
* Do not create new utility classes, frameworks, or design patterns unless necessary.
* Preserve existing module coding style.


## Code Readability
- Separate distinct logical blocks within a method with blank lines to improve readability.
- Group related statements together; avoid dense, uninterrupted code blocks and excessive blank lines.
- Separate major phases such as validation, data retrieval, business logic, and persistence.
- Keep tightly coupled statements and control structures together.

## Dependency Investigation

When a class definition cannot be found:

1. Search current module.
2. Search sibling modules.
3. Check pom.xml dependencies.
4. Search ~/.m2/repository.
5. Inspect dependency jars if needed.
6. Identify the dependency providing the class.
7. Identify the dependency version.
8. Explain the dependency chain if transitively introduced.
