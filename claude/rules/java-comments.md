---
paths:
- "**/*.java"
---

# Java Comment Rules

Single source of comment rules for Java, covering comments and Javadocs you write or modify.

## Principles

- Explain why and the contract (purpose, constraints, side effects, ordering, edge cases, failure behavior). Do not restate code line by line or copy branches and algorithm steps.
- Concrete implementation details (strategy, thresholds, flow, branch conditions, SQL, config keys, enum members) go only on the implementation class and its methods. Everywhere else keep the contract only, so an implementation change never forces edits to interfaces, fields, or call sites.
- A comment must add information the code cannot show. Prefer self-explanatory code; no comments on obvious operations, and none just to raise coverage.
- Accuracy first; match detail to complexity, with no length limit but no vague one-liners for complex rules. Hard to comment? Refactor first (extract a named method, constant, or enum). Do not describe temporary choices unless the constraint itself matters (compatibility, performance, external limit).

## Contract vs Implementation

| Layer | What to write | When the strategy changes |
|---|---|---|
| Interface / facade / controller / DAO / public API | Contract only: purpose, constraints, ordering, return semantics, failure behavior | Must stay valid unchanged |
| Implementation class and its methods (incl. `@Override` and private) | Concrete implementation details: strategy, thresholds, enum members, config keys, SQL, branch conditions, special cases, rationale | The only place to update |
| Fields, DTOs, call sites, inline comments | Minimal: business meaning, unit, non-obvious constraint | Avoid details that go stale |

- Contract wording describes the promise, not the current strategy: "decides whether a user may receive messages", not "blocklisted users are not sent messages".
- Implementation Javadocs may state the current strategy directly ("按黑名单过滤"), including volatile facts (thresholds, filter conditions, config keys). Still use `{@link}` / `{@code}` for referenced definitions instead of repeating values the code already names.
- State each rule once, at its owner: contract rules on the interface, implementation rules on the impl class or method. Never repeat either at call sites or fields.
- If correctness depends on an implementation detail, extract it into a named constant, method, or enum instead of a comment.
- State only facts backed by the code or a known requirement. Never invent intent; if unclear, keep the existing explanation and ask.

## Where to Comment

- Interfaces / facade / controller / DAO: short contract Javadoc; no implementation strategy.
- Implementation class: responsibility and the overall implementation structure or strategy.
- Implementation methods (incl. `@Override` and private): concrete flow, key branches, thresholds, external calls, special cases, rationale; complex flow may use numbered steps or a flowchart.
- Field: business meaning, unit, special constraints; do not restate strategy owned by the class or method.
- Inline: non-obvious decisions, special cases, rationale; multi-line `//` right above the block.
- Call sites: nothing repeating the method name or behavior.
- Complex algorithms: idea, key assumptions, edge cases — not step-by-step translation.

## Language

- Javadocs and `//` comments in Simplified Chinese; keep technical terms and identifiers as-is.
- Professional and factual: no conversational tone, no history unless it explains current behavior.

## Javadoc

Required: classes; class fields (`/** */`, never `//`); public methods of service, facade, controller, and DAO interfaces; implementation methods with non-obvious logic or strategy.
Omitted: getters/setters; `@Override` methods whose implementation is obvious from the interface Javadoc (add Javadoc only for implementation details the interface does not state); private methods obvious from name and body.

- Start with a short summary — the contract on interfaces, the concrete behavior on implementations. Use `@param`, `@return`, `@throws` when applicable.
- Implementation Javadocs describe only implementation details; do not repeat the interface contract.
- Use `{@link ...}` for related types/methods, `{@code ...}` for inline code, fields, and values.
- New paragraphs: blank ` *` line, then `<p>` at the start of the text on the same line. No `</p>`, no other HTML (`<ul>`, `<li>`, `<br>`); use `-` or numbers for lists. `<pre>` only to preserve whitespace, e.g. an ASCII flowchart.

## Choosing the Format

| Situation | Format |
|---|---|
| Simple logic | Short comment or none |
| Several independent rules | `-` list |
| Ordered steps | Numbered list |
| Complex branching or multi-stage flow | ASCII flowchart in `<pre>` |
| Complex business logic (implementation) | Detailed Javadoc paragraphs |
| Non-obvious code block | Multi-line `//` right above the block |
| Public API contract (interface) | `@param` / `@return` / `@throws` |

Do not force one format everywhere or add flowcharts to simple methods. Prefer several short `//` lines over one long line.

## Maintenance

- Strategy changed, contract unchanged: only the implementation class/method Javadoc should need editing. If a contract Javadoc has to change, it leaked implementation details — rewrite it as contract wording or delete it.
- Contract changed: update the interface Javadoc at its definition and check callers and implementations for the old contract.
- Delete comments that no longer match actual behavior; keep contract Javadocs free of implementation details.
- Do not rewrite unrelated comments.

## Examples

Interface — contract only:

```java
/**
 * 判断用户是否可接收该类消息。
 *
 * <p>规则由 {@link MessageRuleType} 决定，本方法只负责判定，不关心具体策略。
 */
boolean canReceive(long uid, MessageType type);
```

Implementation — concrete strategy lives here:

```java
/**
 * 按黑名单规则判定用户是否可接收该类消息。
 *
 * <p>命中黑名单规则返回 {@code false}；规则查询异常时放行，避免阻断消息主链路。
 */
@Override
public boolean canReceive(long uid, MessageType type) {
    ...
}
```

Implementation method — flow details:

```java
/**
 * 处理一页节点，并按新增 / 更新分流。
 *
 * <p>处理流程：
 * 1. 批量预读已落库节点，避免逐节点查询。
 * 2. 不存在的节点进入新增流程。
 * 3. 已存在的节点进入更新流程。
 *
 * <p>单节点失败时记录失败状态，不影响当前页其它节点继续处理。
 *
 * @param nodes 当前页待处理的节点
 */
```

Inline — non-obvious decision:

```java
// 这里不能使用 else-if 链。
// 同一个节点可能同时发生正文、名称和父子关系变化，
// 如果只处理第一个命中的分支，其它变化会在本轮被跳过。
if (contentChanged) {
    ...
}
```

Bad: `// 查询节点` above `queryNodes()`; `// 黑名单用户不发送消息` in an interface Javadoc (breaks on allowlist); implementation strategy copied into a caller or field comment; invented intent.
