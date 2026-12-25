---
paths:
- "**/*.java"
---

# Spring Rules

Follow the Spring reference documentation and avoid common IDEA Spring inspections. Apply to new classes only. Do not convert existing classes unless asked.

Check the Spring Boot version in `pom.xml` first: Boot 3 / Spring 6 uses `jakarta.*` and needs Java 17, Boot 2 uses `javax.*`.

## Injection and Beans

- Constructor injection with `private final` fields. No field injection (`@Autowired` / `@Resource` / `@Inject`) and no setter injection for required dependencies.
- No `@Autowired` on a single constructor (redundant since Spring 4.3).
- With Lombok, use `@RequiredArgsConstructor`. For a `@Qualifier` field, add `lombok.copyableAnnotations += org.springframework.beans.factory.annotation.Qualifier` to `lombok.config`, or write the constructor.
- Optional dependency: `ObjectProvider<T>` or `Optional<T>`, not `@Autowired(required = false)`. Several beans of one type: `List<T>` / `Map<String, T>`, `@Qualifier`, or `@Primary`.
- Circular dependency: fix the design (extract a bean, publish an event). No `@Lazy`, setter injection, or `allow-circular-references`.
- No `ApplicationContext.getBean()` or static context holder unless unavoidable.
- Existing class with field injection: leave it, and add dependencies in its existing style.
- Stereotypes by layer: `@RestController`, `@Service`, `@Component`; `@Mapper` for MyBatis mappers.
- Singleton beans are stateless. No request data or mutable state in fields.
- `@PostConstruct` / `@PreDestroy` do light work only, with no remote or transactional calls.
- `@Configuration(proxyBeanMethods = false)` when `@Bean` methods do not call each other. Take collaborators as `@Bean` parameters.

## Configuration

- Group related properties with `@ConfigurationProperties(prefix = "...")` on a `<Name>Properties` class. `@Value` only for a single value, never on a static field.
- No hard-coded environment values, hosts, or secrets.

## Transactions

- `@Transactional` on public methods of a Spring service bean. It does nothing on `private` / `final` / `static` methods or same-class calls. Same-class calls also bypass `@Async`, `@Cacheable`, `@Retryable`, so move the method to another bean.
- `rollbackFor = Exception.class` when a checked exception is possible. By default only `RuntimeException` and `Error` roll back.
- Do not swallow exceptions in a transactional method. Rethrow, or call `TransactionAspectSupport.currentTransactionStatus().setRollbackOnly()`.
- Keep transactions short: no RPC / HTTP, MQ sends, or sleeps inside.

## Web

- `@GetMapping`, `@PostMapping`, etc., not `@RequestMapping(method = ...)`.
- A controller parses, validates with `@Valid` / `@Validated`, calls one service method, and returns. No business logic, no DAO calls.
- Never return a persistence entity. Return a `Response` or `View` (see `java-naming.md`).
- Use the module's response wrapper and exception handler. Do not log the same exception in both a controller and the handler.

## Async and Scheduling

- Run `@Async` / `@Scheduled` on a named thread pool. Where MDC is used, wrap it with lib-base `MdcTaskExecutor` to keep `traceId`.
- A `void` `@Async` method loses exceptions, so catch and log inside.
- `@Scheduled` methods take no parameters and must be idempotent across instances.
