---
paths:
- "**/*.java"
---

# HTTP API Naming Rules

New endpoints only. Never rename a published path. Under an existing controller or prefix, keep the prefix and apply these rules to the rest of the path.

## Resources

- A path is a noun naming a resource. The HTTP method is the verb: `GET /orders/{orderId}`, not `/getOrder` or `/order/queryById`.
- Collections are plural lowercase nouns (`orders`). Singular only for words with no plural (`info`, `metadata`).
- Multi-word segments are kebab-case (`/shipment-orders`). Path variables are camelCase and name the resource: `{orderId}`, not `{id}`.
- Nest only when the child cannot exist without the parent, at most two levels: `/users/{userId}/sessions/{sessionId}`. Otherwise use a top-level collection with a filter.
- No trailing slash, no file extension, no `/api/order/list` style prefixes.
- Resource IDs must not contain `:`.

## Standard Operations

| Operation | HTTP and path | Java method |
|---|---|---|
| Get one | `GET /orders/{orderId}` | `getOrder` |
| List | `GET /orders` | `listOrders` |
| Create | `POST /orders` | `createOrder` |
| Partial update | `PATCH /orders/{orderId}` | `updateOrder` |
| Delete | `DELETE /orders/{orderId}` | `deleteOrder` |

- `PUT` only for whole-resource replacement.
- Filter, sort, and page with query parameters, following the module's paging names.
- If the module or gateway allows only `GET` and `POST`, keep the resource path and use `POST` for create, update, and delete. Add no `/update` or `/delete` segment unless the module already does.

## Custom Actions

Only when standard operations cannot express the intent (a state change such as cancel or publish). Put the action after a colon at the end of the path:

```
POST /orders/{orderId}:cancel
POST /orders:batchCreate
```

- The action is a lowerCamelCase verb taken from the Java method (`cancelOrder` to `:cancel`).
- No standard verb (`get`, `list`, `create`, `update`, `delete`) and no preposition (`for`, `with`, `by`). Look up by another field with a query parameter, not `:getByPhone`.
- No `async` in the name. For a long-running action, add a `LongRunning` suffix to the method name.
- `POST` for side effects, `GET` only for read-only actions.
- A resource action's only path variable is the resource ID. A collection action keeps the collection segment literal.
- Request and response: `CancelOrderRequest` / `CancelOrderResponse`, or return the resource.
- Spring 5.3 matches `/orders/{orderId}:cancel` and binds `orderId` (checked with `AntPathMatcher` and `PathPatternParser`). `GET /orders/123:cancel` would match `/orders/{orderId}` with `orderId=123:cancel`, hence the ID rule.

## Fields

- One case for all JSON properties and query parameters in a module, following its Jackson setting (default camelCase).
- Use the same word for the same concept in every endpoint (`userId`, not `uid` in some).

Sources: Google AIP-122, 131 to 136, 190 (checked against the AIP text); Azure REST guidelines (`:action`, kebab-case paths); Zalando guidelines (plural nouns, kebab-case paths). Zalando uses sub-resources instead of `:verb` and snake_case properties, which this rule does not follow.
