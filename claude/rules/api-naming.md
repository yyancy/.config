---
paths:
- "**/*.java"
---

# HTTP API Naming Rules

New endpoints only. Never rename a published path; under an existing controller or prefix, keep the prefix and apply these rules to the rest.

## Resources

- Path is a noun naming a resource; the HTTP method is the verb: `GET /orders/{orderId}`, not `/getOrder`.
- Collections plural lowercase; singular only where there is no plural (`info`, `metadata`).
- Multi-word segments kebab-case (`/shipment-orders`); path variables camelCase naming the resource (`{orderId}`, not `{id}`).
- Nest only when the child cannot exist without the parent, at most two levels (`/users/{userId}/sessions/{sessionId}`); otherwise use a top-level collection with a filter.
- No trailing slash, no file extension, no `/api/order/list` prefixes. Resource IDs must not contain `:`.

## Standard Operations

| Operation | HTTP and path | Java method |
|---|---|---|
| Get one | `GET /orders/{orderId}` | `getOrder` |
| List | `GET /orders` | `listOrders` |
| Create | `POST /orders` | `createOrder` |
| Partial update | `PATCH /orders/{orderId}` | `updateOrder` |
| Delete | `DELETE /orders/{orderId}` | `deleteOrder` |

- `PUT` only for whole-resource replacement. Filter, sort, and page via query parameters, using the module's paging names.
- If only `GET` / `POST` are allowed, keep the resource path and use `POST` for create, update, and delete; no `/update` or `/delete` segment unless the module already does.

## Custom Actions

Only when standard operations cannot express the intent (a state change such as cancel or publish). Put a lowerCamelCase verb taken from the Java method after a colon at the end of the path:

```
POST /orders/{orderId}:cancel
POST /orders:batchCreate
```

- No standard verb (`get`, `list`, `create`, `update`, `delete`), no preposition (`for`, `with`, `by`); look up by another field with a query parameter, not `:getByPhone`.
- No `async`; for a long-running action use a `LongRunning` suffix on the method. `POST` for side effects, `GET` only for read-only actions.
- A resource action's only path variable is the resource ID; a collection action keeps the collection segment literal.
- Request/response: `CancelOrderRequest` / `CancelOrderResponse`, or return the resource.
- The ID rule exists because Spring 5.3 matches `/orders/123:cancel` to `/orders/{orderId}` with `orderId=123:cancel`.

## Fields

- One case for all JSON properties and query parameters in a module, following its Jackson setting (default camelCase).
- Same word for the same concept in every endpoint (`userId`, not `uid` in some).
