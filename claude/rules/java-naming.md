---
paths:
- "**/*.java"
---

# Java Naming Rules

Name things by what they are or do, in the domain's words, briefly, in correct English.

## General

- Reuse the existing business term from code, tables, or product; no synonyms (`conversation` for `session`). `rg` before inventing a name.
- Every word must add information. No filler (`Manager`, `Handler`, `Helper`, `Processor`, `Common`, `data`, `info`, `obj`, `tmp`), no words the context gives: `Order.status`, not `Order.orderStatus`.
- Full words; abbreviations only if universal (`id`, `url`, `http`, `json`) or established in the module (`uid`). Single letters only for loop indexes and one-line lambdas.
- American English; no pinyin, no Chinese-English mixing. Acronyms in camel case (`HttpClient`, `parseJson`), matching the module if it writes `URL` / `JSON`.
- Never distinguish by a digit or case (`order1` / `order2`); use meaning (`originalOrder` / `refundOrder`).
- One word per concept: no `Param` / `Req` / `Form` if `Request` is used.

## Classes

Noun phrase with the head noun last: `OrderPaymentValidator`. No verb phrases, no plurals (except utility classes). No `DTO` / `VO` / `BO` / `PO` / `DO` / `POJO` / `Bean` / `Info` / `Data` / `Model` suffixes on new classes; name by role:

| Role | Name |
|---|---|
| Domain object | No suffix: `Order`, `Session` |
| MyBatis table mapping | `OrderEntity`, or no suffix if the module does so |
| Inbound / outbound API body | `<Action><Name>Request` / `<Action><Name>Response` (`T` in lib-base `Result<T>`) |
| Page-only data · search filter | `OrderView` · `OrderQuery` |
| Service input | `CancelOrderCommand` only if fields differ from `Request` or several callers exist; else reuse `Request` |
| Internal outcome | `SyncOrderResult` (not the `Result<T>` wrapper) |
| Event / MQ | `OrderPaidEvent`, `OrderSyncMessage` |
| Enum · config | `OrderStatus`, `OrderType` (`BaseEnum`) · `RedisProperties` |

- Behavior classes: agent noun for the action (`OrderPriceCalculator`, `OrderCanceller`, `OrderIdGenerator`), not `Manager` / `Handler` / `Processor` / `Helper`. `Service` only for an application service owning a use case; `Client` for remote calls; `Dao` / `Repository` as the module does; `Validator` / `Converter` / `Factory` / `Builder` / `Publisher` / `Resolver` when exact. Static helpers with no domain meaning keep the module's `Util` convention (`IpUtil`); never `Util` for stateful or rule-bearing classes.
- No near-identical classes per layer (`OrderDTO` / `OrderVO` / `OrderBO`); reuse one unless fields or audience differ. One-class values can be nested records.
- `Impl` only for the single implementation of a service interface in a module already doing so; else a specific name (`RedisSessionStore`). No `I` prefix. `Abstract` / `Base` only for a real template base class (`BaseEnum`).
- Packages lowercase, singular, with the layer (`...client.dto`); do not repeat it in class names.
- Existing code: do not rename unless asked, and never rename classes in public client/facade APIs. New classes follow this rule even when siblings use `DTO` / `VO`, except a subclass or one-to-one pair of an existing `xxxDTO` / `xxxVO`.

## Methods

Verb phrase for the effect or answer; one verb per kind of operation.

| Verb | Meaning |
|---|---|
| `get` | Must exist; throws if absent |
| `find` | May be absent (`Optional` or `null`) |
| `list` / `query` | Several items, filtered or paged |
| `create` / `update` / `delete` | Change state (`save` only for upsert) |
| `build` / `convert` / `to<Type>` | In-memory, no side effect |
| `validate` | Throws on invalid input |
| `is` / `has` / `can` / `should` | Boolean |

- Name the object only when the class has several subjects: `cancelOrder` in a class also handling refunds; `cancel` in an order-only class.
- DAO / mapper methods follow the module's verbs (`select`, `insert`); follow the module where a verb differs (e.g. `get` returning `null`).
- Name the effect, not the implementation: `refreshToken`, not `callAuthApiAndSaveRedis`.

## Variables and Fields

- Name by meaning, not type: `expiredOrders`, not `list1` / `orderList`. No `flag`, `tmp`, `data`, `obj`, `result` beyond a 2–3 line scope.
- Collections plural (`orders`); maps read value-by-key: `orderById`, not `orderMap`.
- `Id` is an identifier, `Count` a quantity (`orderCount`, not `orderNum`); `No` only for a serial number the domain calls a number (`orderNo`).
- Booleans positive adjectives or participles (`enabled`, `expired`, `paid`), never negative (`notExpired`). Serialized/mapped fields have no `is` prefix (`deleted`), avoiding Jackson and MyBatis mismatches; methods and locals may use `is` / `has` / `can`.
- Put the unit in the name when unclear: `timeoutMillis`, `amountInCents`, `fileSizeBytes`.
- Time names carry semantics: `startTime`, `endTime`, `createTime`, `expireTime`, `queryStartTime`; avoid `time`, `date`, `timestamp`, `t`.
- Constants and enum values: `UPPER_SNAKE_CASE`, full meaning (`MAX_RETRY_COUNT`).
- Parameters match the concept they feed: `createSession(userId)`, not `(id)` when several IDs are in scope.
