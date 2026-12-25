---
paths:
- "**/*.java"
---

# Java Comment Rules

This file is the single source of comment rules for Java. Follow it for comments and Javadocs you write, generate, or modify.

## Principles

- Clarity > Brevity. Accuracy > Minimalism. Match explanation to complexity; there is no length limit.
- Explain why: business rules, constraints, side effects, edge cases, ordering requirements, failure behavior.
- Do not restate the code or translate it line by line. Do not squeeze complex rules into vague one-liners.
- If a comment is hard to write, consider refactoring the code first.

## Language

- Write Javadocs and `//` comments in Simplified Chinese. Keep technical terms, API, class, method, and field names in their original form.
- Stay professional and factual: no conversational tone, no history unless it explains the current implementation.

## Javadoc

Required for: classes; class fields (use `/** */`, never `//`); public methods of service, facade, controller, and DAO interfaces; complex business methods (purpose and key rules).

May be omitted for: getters and setters; `@Override` methods whose interface method has a Javadoc; private methods obvious from name and body.

- Start with a short summary sentence of the contract.
- Use `@param`, `@return`, `@throws` when applicable.
- Use `{@link ...}` for related classes or methods and `{@code ...}` for inline code, fields, and values.
- Separate paragraphs with `<p>` at the start of each paragraph after the first, on the same line as the text, after a blank ` *` line. No `</p>`.
- No other formatting HTML (`<ul>`, `<li>`, `<br>`). Write lists with `-` or numbers. `<pre>` only to preserve whitespace, such as an ASCII flowchart.

## Choosing the Format

| Situation | Format |
|---|---|
| Simple logic | Short comment or none |
| Several independent rules | `-` list |
| Ordered steps | Numbered list |
| Complex branching or multi-stage flow | ASCII flowchart in `<pre>` |
| Complex business logic | Detailed Javadoc paragraphs |
| Non-obvious code block | Multi-line `//` right above the block |
| Public API contract | `@param` / `@return` / `@throws` |

Do not force one format everywhere, and do not add flowcharts to simple methods. Prefer several short `//` lines over one long line.

## Examples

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

```java
// 这里不能使用 else-if 链。
// 同一个节点可能同时发生正文、名称和父子关系变化，
// 如果只处理第一个命中的分支，其它变化会在本轮被跳过。
if (contentChanged) {
    ...
}
```

Bad, restates the code: `// 查询节点` above `queryNodes()`, `// 判断是否为空` above `nodes.isEmpty()`.
