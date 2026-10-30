---
paths:
- "**/*.java"
---

# Java Comment Rules

This file is the single source of comment rules for Java. Follow it when writing, generating, or modifying comments and Javadocs.

## Principles

- Clarity > Brevity. Accuracy > Minimalism. Match the amount of explanation to the complexity of the code; there is no length limit.
- Explain why: business rules, constraints, side effects, edge cases, ordering requirements, and failure behavior.
- Do not restate what the code already says. Do not translate code line by line into natural language.
- Do not compress complex business rules into vague one-line comments.
- If a comment becomes hard to write, first consider whether the code should be refactored.

## Language

- Write Javadocs and inline `//` comments in Simplified Chinese.
- Keep technical terms, API names, class names, method names, field names, and identifiers in their original form.
- Keep comments professional and factual. No conversational tone, no history unless it explains the current implementation.

## When Javadoc Is Required

Required:

- Classes.
- Class fields. Use `/** */`, never `//`.
- Public methods of service, facade, controller, and DAO interfaces.
- Complex business methods, explaining the business purpose and key rules.

May be omitted:

- Getters and setters.
- `@Override` methods whose interface method already has a Javadoc.
- Private methods whose behavior is obvious from the name and body.

## Javadoc Content

- Start with a short summary sentence describing the contract.
- Use `@param`, `@return`, `@throws` when applicable. Do not omit them just to shorten the comment.
- Use `{@link ...}` for related classes or methods and `{@code ...}` for inline code, field names, and values.
- Minimize HTML. Do not use `<p>`, `<ul>`, `<li>`, `<br>` for formatting. Use `<pre>` only to preserve whitespace, such as an ASCII flowchart.

## Choosing the Format

| Situation | Format |
|---|---|
| Simple logic | Short comment or no comment |
| Several independent rules | `-` list |
| Ordered processing steps | Numbered list |
| Complex branching or multi-stage flow | ASCII flowchart in `<pre>` |
| Complex business logic | Detailed Javadoc paragraphs |
| Non-obvious code block | Multi-line `//` comment right above the block |
| Public API contract | Javadoc with `@param` / `@return` / `@throws` |

Do not force every comment into the same format. Do not add flowcharts to simple methods.

## Examples

Numbered steps:

```java
/**
 * 处理一页节点，并按新增 / 更新分流。
 *
 * 处理流程：
 * 1. 批量预读已落库节点，避免逐节点查询。
 * 2. 不存在的节点进入新增流程。
 * 3. 已存在的节点进入更新流程。
 *
 * 单节点失败时记录失败状态，不影响当前页其它节点继续处理。
 * 当前层的 try-catch 仅用于兜底处理未预期异常，避免单节点异常导致整页处理提前终止。
 *
 * @param nodes 当前页待处理的节点
 */
```

ASCII flowchart:

```java
/**
 * 处理一页节点。
 *
 * <pre>
 *      批量预读已落库节点
 *             ↓
 *       ┌─────┴─────┐
 *       ↓           ↓
 *     不存在       已存在
 *       ↓           ↓
 *    buildNew   updateExisting
 * </pre>
 *
 * - 单节点失败记录失败状态。
 * - 意外异常由当前层兜底，避免中断整页处理。
 *
 * @param nodes 当前页节点
 */
```

Multi-line `//` comment explaining why a simpler implementation is wrong:

```java
// 这里不能使用 else-if 链。
// 同一个节点可能同时发生正文、名称和父子关系变化，
// 如果只处理第一个命中的分支，其它变化会在本轮被跳过。
// 因此这里分别判断各类变化，确保一次同步完整修正节点状态。
if (contentChanged) {
    ...
}
```

Prefer several short `//` lines over one very long line.

Bad, restates the code:

```java
// 查询节点
List<Node> nodes = queryNodes();

// 判断是否为空
if (nodes.isEmpty()) {
    ...
}
```
