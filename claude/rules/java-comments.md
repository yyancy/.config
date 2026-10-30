---
paths:
- "**/*.java"
---
# Java Comment Rules

Follow these rules when writing, generating, or modifying Java comments and Javadocs.

## Core Principles

* Prioritize **clarity and accuracy over brevity**.
* Comments MUST provide enough information to understand non-obvious behavior.
* Do not add comments that merely restate what the code already says.
* Explain **why**, business rules, constraints, side effects, edge cases, and non-obvious behavior.
* Do not remove important information just to make comments shorter.
* If code is unnecessarily complex, prefer refactoring before adding excessive comments.

## Javadocs

Use Javadocs for classes, public APIs, and methods where the behavior or contract needs explanation.

A method Javadoc should describe the method's contract and important behavior.

Include standard Javadoc tags when applicable:

* `@param` — meaningful parameters.
* `@return` — returned value and its meaning.
* `@throws` — exceptions that callers need to understand.
* `@see` — useful related APIs when appropriate.
* `{@link ...}` — important references to related classes or methods.
* `{@code ...}` — inline code, field names, values, or expressions when useful.

Do NOT omit `@param`, `@return`, or `@throws` merely to make the comment shorter.

## Javadoc Structure

Prefer structured, scan-friendly comments.

Use:

* A short summary sentence first.
* Markdown-style `-` lists for multiple independent rules.
* Numbered steps when the processing order is important.
* An ASCII flowchart when the overall flow or branching is easier to understand visually.
* Detailed paragraphs when the business logic is genuinely complex and requires precise explanation.

Example:

/**

* 处理一页节点，并按新增 / 更新分流。
*
* 处理流程：
* 1. 批量预读已落库节点，避免逐节点查询。
* 2. 不存在的节点进入新增流程。
* 3. 已存在的节点进入更新流程。
*
* 单节点失败时记录失败状态，不影响当前页其它节点继续处理。
* 当前层的 try-catch 仅用于兜底处理未预期异常，避免单节点异常
* 导致整页处理提前终止。
*
* @param nodes 当前页待处理的节点
  */

## HTML in Javadocs

Minimize HTML tags.

Prefer:

* Plain text.
* `-` for lists.
* `{@link ...}` for references.
* `{@code ...}` for inline code.
* Standard Javadoc tags such as `@param`, `@return`, and `@throws`.

Avoid unnecessary:

* `<p>`
* `<ul>`
* `<li>`
* `<br>`
* Other HTML tags used only for formatting.

Use `<pre>` only when preserving whitespace is necessary, such as for an ASCII flowchart or code-like example.

## ASCII Flowcharts

Use a simple ASCII flowchart when a method contains multiple processing stages or branches and the diagram makes the logic easier to understand.

Example:

/**

* 处理一页节点。
*
* 批量预读已落库节点
* ```
     ↓
  ```
* ┌────┴────┐
* ↓         ↓
* 不存在     已存在
* ↓         ↓
* 新增       更新
* ↓         ↓
* buildNew  updateExisting
*
* * 单节点失败记录失败状态。
* * 意外异常由当前层兜底，避免中断整页处理。
*
* @param nodes 当前页节点
  */

Do not add flowcharts to simple methods.

## Multi-line `//` Comments

Use multi-line `//` comments directly inside the code when the explanation belongs to a specific block of logic.

Use them for:

* Complex algorithms.
* Non-obvious business rules.
* Important ordering requirements.
* Why a seemingly simpler implementation is incorrect.
* Edge cases that are only relevant to a specific code block.

Example:

// 这里不能使用 else-if 链。
// 同一个节点可能同时发生正文、名称和父子关系变化，
// 如果只处理第一个命中的分支，其它变化会在本轮被跳过。
// 因此这里分别判断各类变化，确保一次同步完整修正节点状态。
if (contentChanged) {
...
}

Prefer several short lines over one extremely long `//` comment.

Do not add line-by-line comments that simply describe obvious code.

Bad:

// 查询节点
List<Node> nodes = queryNodes();

// 判断是否为空
if (nodes.isEmpty()) {
...
}

## Choosing the Comment Style

Choose the appropriate format based on complexity:

* **Simple logic** → short comment or no comment.
* **Several independent rules** → `-` list.
* **Ordered processing steps** → numbered list.
* **Complex branching or processing flow** → ASCII flowchart.
* **Complex business logic** → detailed Javadoc explanation.
* **Complex code block** → nearby multi-line `//` comment.
* **Public API contract** → Javadoc with appropriate `@param`, `@return`, and `@throws`.

Do not force every comment into the same format.

## Comment Length

There is NO strict maximum length.

The amount of explanation should match the complexity of the code.

* Keep simple comments short.
* Allow detailed comments when necessary for correctness and maintainability.
* Do not compress complex business rules into vague one-line comments.
* If a comment becomes excessively complicated, first consider whether the code should be refactored.

## Comment Quality

Every comment should answer at least one useful question:

* What does this code do?
* Why is it implemented this way?
* What business rule does it enforce?
* What edge case does it handle?
* What constraint must be preserved?
* What happens when something fails?
* Why does the order of operations matter?

Avoid comments whose only purpose is to translate code into natural language.

## Language and Style

* Write Java class, field, and method Javadocs in **Simplified Chinese**.
* Keep technical terms, API names, class names, method names, field names, and identifiers in their original form.
* Use English for code identifiers.
* Keep comments professional and factual.
* Do not use conversational or overly verbose language.
* Do not include unnecessary historical explanations unless they are important for understanding the current implementation.

## Final Rule

When deciding how to write a comment:

**Clarity > Brevity**

**Accuracy > Minimalism**

**Useful context > Repetition**

The goal is not to minimize comments. The goal is to make the code easy to understand and maintain.
