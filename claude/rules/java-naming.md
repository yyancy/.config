---
paths:
- "**/*.java"
---

# Java Naming Rules

Name things by what they are or do, in the domain's own words, briefly, in correct English.

## General

- Reuse the business term already in the code, tables, or product. No synonyms (`conversation` for `session`). Run `rg` before inventing a name.
- Every word must add information. Drop filler (`Manager`, `Handler`, `Helper`, `Processor`, `Common`, `data`, `info`, `obj`, `tmp`) and words the context already gives: `Order.status`, not `Order.orderStatus`.
- Use full words. Abbreviations only when universal (`id`, `url`, `http`, `json`) or established in the module (`uid`). Single letters only for loop indexes and one-line lambdas.
- Correct American English. No pinyin, no mixed Chinese and English.
- Acronyms are words in camel case (`HttpClient`, `parseJson`). Match the module if it writes `URL` / `JSON`.
- Never tell two things apart by a digit or letter case (`order1` / `order2`). Use meaning (`originalOrder` / `refundOrder`).

## Classes

A class name is a noun phrase with the head noun last: `OrderPaymentValidator`. No verb phrases, no plurals (except utility classes).

Do not add `DTO`, `VO`, `BO`, `PO`, `DO`, `POJO`, `Bean`, `Info`, `Data`, or `Model` suffixes to new classes. Name by role:

| Role | Name |
|---|---|
| Domain object | No suffix: `Order`, `Session` |
| MyBatis table mapping | `OrderEntity`, or no suffix if the module does so |
| Inbound API body | `<Action><Name>Request`: `CreateSessionRequest` |
| Outbound API body | `<Action><Name>Response`. If the module wraps in lib-base `Result<T>`, this is the `T`. |
| Page-only data | `OrderView` |
| Search filter | `OrderQuery` |
| Service input | `CancelOrderCommand`, only when fields differ from the `Request` or there are several callers (API, MQ, job). Otherwise reuse the `Request`. |
| Internal outcome | `SyncOrderResult` (not the `Result<T>` wrapper) |
| Event / MQ | `OrderPaidEvent`, `OrderSyncMessage` |
| Enum | `OrderStatus`, `OrderType`, implementing `BaseEnum` |
| Config | `RedisProperties` |

Behavior classes: name the action as an agent noun, not `Manager` / `Handler` / `Processor` / `Helper`: `OrderPriceCalculator`, `OrderCanceller`, `OrderIdGenerator`. Use `Service` only for an application service owning a use case, `Client` for remote calls, `Dao` / `Repository` as the module does, and `Validator`, `Converter`, `Factory`, `Builder`, `Publisher`, `Resolver` when exact. A static helper with no domain meaning keeps the module's `Util` convention (`IpUtil`). Never use `Util` for a stateful or rule-bearing class.

- One word per concept: if `Request` is used, do not also use `Param`, `Req`, or `Form`.
- No near-identical classes per layer (`OrderDTO` / `OrderVO` / `OrderBO`). Reuse one unless fields or audience differ. A value used inside one class can be a nested record.
- `Impl` only for the single implementation of a service interface in a module that already does so. Otherwise use a specific name (`RedisSessionStore`). No `I` prefix. `Abstract` / `Base` prefix only for a real template base class (`BaseEnum`).
- Packages are lowercase, singular, and carry the layer (`...client.dto`). The class name does not repeat it.
- Existing code: do not rename unless asked, and never rename classes used by public client or facade APIs. New classes follow this rule even when siblings use `DTO` / `VO`, except a subclass or one-to-one pair of an existing `xxxDTO` / `xxxVO`, which matches it.

## Methods

A verb phrase for the effect or answer. One verb per kind of operation.

| Verb | Meaning |
|---|---|
| `get` | Must exist, throws if absent |
| `find` | May be absent (`Optional` or `null`) |
| `list` / `query` | Several items, filtered or paged |
| `create` / `update` / `delete` | Change state (`save` only for upsert) |
| `build` / `convert` / `to<Type>` | In-memory, no side effect |
| `validate` | Throws on invalid input |
| `is` / `has` / `can` / `should` | Boolean |

- Name the object only when the class has several subjects: `cancelOrder` in a class that also handles refunds, `cancel` in an order-only class.
- DAO and mapper methods follow the module's verbs (`select`, `insert`). If the module uses a verb differently (e.g. `get` returns `null`), follow it in code you touch.
- Name the effect, not the implementation: `refreshToken`, not `callAuthApiAndSaveRedis`.

## Variables and Fields

- Name by meaning, not type: `expiredOrders`, not `list1` / `orderList`. No `flag`, `tmp`, `data`, `obj`, `result` unless the scope is 2 to 3 lines.
- Collections are plural (`orders`). A map reads value-by-key: `orderById`, not `orderMap`.
- `Id` is an identifier, `Count` a quantity (`orderCount`, not `orderNum`). `No` only for a serial number the domain calls a number (`orderNo`).
- Booleans are positive adjectives or participles (`enabled`, `expired`, `paid`), never negative (`notExpired`). Fields of serialized or mapped classes have no `is` prefix (`deleted`, not `isDeleted`), to avoid Jackson and MyBatis mismatches. Methods and locals may use `is` / `has` / `can`.
- Put the unit in the name when unclear: `timeoutMillis`, `amountInCents`, `fileSizeBytes`.
- Time names carry time semantics: `startTime`, `endTime`, `createTime`, `expireTime`, `queryStartTime`. Avoid `time`, `date`, `timestamp`, `t`.
- Constants and enum values are `UPPER_SNAKE_CASE` with full meaning: `MAX_RETRY_COUNT`.
- A parameter matches the concept it feeds: `createSession(userId)`, not `(id)` when several ids are in scope.

Sources: Alibaba Java Development Manual (origin of the `DO` / `DTO` / `BO` / `VO` habit), Google Java Style §5, Google AIP-131 to 136 and 190, Fowler's "Data Transfer Object", CQRS / DDD.
