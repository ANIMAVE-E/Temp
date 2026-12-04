# API Design

*skill roadmap* · about 140 hours · Web Development, Computer Science

> Step by step guide to designing APIs that developers love

Source: https://roadmap.algorithmxlr8.io/api-design

An API is a promise to other developers. Good API design makes that promise clear, consistent and safe to depend on, while bad design creates support tickets and breaking changes.
This roadmap covers resource modeling, HTTP, REST, GraphQL, gRPC, errors, security, versioning, documentation and governance. The goal is APIs that are easy to learn and hard to misuse.

## 1. API Fundamentals

### Overview

Know what an API is and who it serves. Design starts with the consumer.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

- *article*: [API](https://en.wikipedia.org/wiki/API)
- *article*: [Web API](https://en.wikipedia.org/wiki/Web_API)

### What is an API

A defined way for software to talk to other software.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

### Types of APIs

Public, partner, internal and private APIs have different needs.

Lesson: https://algorithmxlr8.io/hld/topic/api-architectural-styles

### API consumers

Identify who will use it and what jobs they need done.

### API as a product

Treat the API like a product with users, docs and a roadmap.

### Design first approach

Define the contract before the implementation.

### Developer experience

Time to first successful call is a good measure.

## 2. HTTP Essentials

### Overview *(rec)*

Most web APIs sit on HTTP, so use it properly.

Lesson: https://algorithmxlr8.io/hld/topic/http-vs-https

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### Methods

GET, POST, PUT, PATCH and DELETE, and which are safe and idempotent.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-http-methods

- *official*: [MDN: HTTP request methods](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods)

### Status codes

Use the right class of code so clients can react correctly.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-http-status-codes

- *official*: [MDN: HTTP status codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status)

### Headers

Content type, accept, caching and custom headers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/request-response/headers-2

### URLs and query strings

Structure paths and parameters cleanly.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-query-parameters

### Content negotiation

Serve JSON or other formats based on the request.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-content-negotiation

### HTTP versions

HTTP 1.1, 2 and 3 and what they change for APIs.

### Statelessness

Each request carries what the server needs.

Lesson: https://algorithmxlr8.io/hld/topic/stateful-vs-stateless-architecture

## 3. REST Principles

### Overview *(rec)*

The most common style for web APIs.

Lesson: https://algorithmxlr8.io/hld/topic/rest-api-design

- *article*: [Representational state transfer](https://en.wikipedia.org/wiki/Representational_state_transfer)

### Resources

Model things as nouns, not actions.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-rest-api-design

### Resource naming

Plural nouns, lowercase and consistent hierarchy.

### CRUD mapping

Map create, read, update and delete to methods.

Lesson: https://algorithmxlr8.io/hld/topic/crud-api-design

### Relationships

Nested routes versus links and ids.

### HATEOAS

Links that guide clients. Useful in some cases, optional in most.

- *article*: [HATEOAS](https://en.wikipedia.org/wiki/HATEOAS)

### Actions that are not CRUD

Model them as sub resources or explicit action endpoints.

### Bulk operations

Create or update many items in one call.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-batch-operations

### More

#### checkpoint

Checkpoint: RESTful Thinking. You can model a domain as resources and map operations to HTTP correctly.

## 4. Request and Response Design

### Overview *(rec)*

The shape of data is the heart of an API.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-requestresponse-dtos

- *official*: [JSON](https://www.json.org/)

### JSON conventions

Naming style, null handling and date formats such as ISO 8601.

Lesson: https://algorithmxlr8.io/hld/topic/data-formats

- *article*: [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601)

### Envelopes

Decide whether to wrap responses in a data object.

### Partial responses

Let clients choose fields to save bandwidth.

### Filtering and sorting

Predictable query parameters.

Lesson: https://algorithmxlr8.io/hld/topic/pagination-and-filtering

### Pagination

Offset, page and cursor approaches and their trade offs.

Lesson: https://algorithmxlr8.io/hld/topic/pagination-and-filtering

### Search

Full text and structured queries.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/pagination-filtering/searching

### Idempotency keys

Make POST retries safe.

Lesson: https://algorithmxlr8.io/hld/topic/idempotency

### Large payloads

Uploads, streaming and async jobs.

## 5. Error Handling

### Overview *(rec)*

Good errors save hours of support time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/best-practices/error-handling-2

- *official*: [RFC 9457 Problem Details](https://www.rfc-editor.org/rfc/rfc9457)

### Error format

Use one consistent structure such as problem details.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-error-response-structure

### Error codes

Stable machine readable codes with human messages.

### Validation errors

Point to the exact fields that failed.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/exception-handling/validation-errors-2

### Do not leak internals

Hide stack traces and system details.

### Retry guidance

Use retry after and clear transient versus permanent errors.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-retry

### Correlation ids

Let users quote an id when reporting problems.

Lesson: https://algorithmxlr8.io/hld/topic/correlation-ids

## 6. Authentication and Authorization

### Overview *(rec)*

Protect data and decide who can do what.

Lesson: https://algorithmxlr8.io/hld/topic/authentication-vs-authorization

- *official*: [OAuth 2.0](https://oauth.net/2/)

### API keys

Simple identification for server to server use.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/authentication-authorization/api-keys

### OAuth 2.0

Delegated access with scopes.

Lesson: https://algorithmxlr8.io/hld/topic/oauth-oauth2

### JWT

Signed tokens, and their pitfalls such as revocation.

Lesson: https://algorithmxlr8.io/hld/topic/jwt

- *article*: [JSON Web Token](https://en.wikipedia.org/wiki/JSON_Web_Token)

### OpenID Connect

Identity on top of OAuth.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-openid-connect

### Scopes and roles

Least privilege access.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

### mTLS

Mutual authentication between services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-mtls-fundamentals

### Webhook signatures

Prove that a callback is genuine.

Lesson: https://algorithmxlr8.io/hld/topic/webhooks

## 7. API Security

### Overview *(rec)*

Assume clients will misuse your API and design for it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/api-security/api-authentication

- *official*: [OWASP API Security](https://owasp.org/API-Security/)

### Input validation

Never trust incoming data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/application-security/input-validation

### Rate limiting

Protect from abuse and noisy neighbors.

Lesson: https://algorithmxlr8.io/hld/topic/rate-limiting

### Object level authorization

Check ownership on every resource, the top API risk.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-method-level-authorization

### Transport security

HTTPS everywhere and modern TLS.

Lesson: https://algorithmxlr8.io/hld/topic/encryption-at-rest-and-in-transit

### CORS

Control which browsers may call you.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/application-security/cors

- *official*: [MDN: CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)

### Mass assignment

Do not bind request bodies blindly to models.

### Security headers and logging

Detect and trace suspicious activity.

### More

#### checkpoint

Checkpoint: Safe by Design. You can protect an API with authentication, authorization, validation and limits.

## 8. Versioning and Evolution

### Overview *(rec)*

APIs live for years. Plan for change from day one.

Lesson: https://algorithmxlr8.io/hld/topic/api-versioning-strategies

### Breaking changes

Know what counts as breaking.

### Versioning strategies

URL, header and date based versions.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-api-versioning

### Deprecation

Announce early, give a timeline and track usage.

### Backward compatibility

Add, do not remove.

### Changelogs

Publish clear release notes.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-changelog

### Sunset headers

Tell clients when something will go away.

- *official*: [RFC 8594 Sunset header](https://www.rfc-editor.org/rfc/rfc8594)

## 9. Documentation

### Overview *(rec)*

Docs are part of the product.

Lesson: https://algorithmxlr8.io/hld/topic/openapi-and-api-documentation

- *official*: [OpenAPI Initiative](https://www.openapis.org/)

### OpenAPI

A machine readable contract for REST APIs.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/api-documentation/openapi

- *official*: [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)

### Reference docs

Every endpoint, field and error described.

### Guides and tutorials

Task based content for first success.

### Examples

Working requests and responses in several languages.

### Interactive docs

Swagger UI or Redoc let people try calls.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/api-documentation/swagger-ui

- *official*: [Swagger](https://swagger.io/)

### SDKs

Generated or hand written client libraries.

### Changelog and status

Keep users informed.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-changelog

## 10. GraphQL

### Overview *(rec)*

A query language where clients ask for exactly what they need.

Lesson: https://algorithmxlr8.io/hld/topic/graphql-deep-dive

- *official*: [GraphQL](https://graphql.org/learn/)

### Schema and types

Strongly typed schema as the contract.

### Queries and mutations

Read and write operations.

### Resolvers

Functions that fetch each field.

### N plus one problem

Use batching with DataLoader.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-n-1-problem

### Pagination and connections

Relay style cursors.

### Security concerns

Depth limits, cost analysis and persisted queries.

### Subscriptions

Real time updates.

## 11. gRPC and Other Styles

### Overview *(rec)*

Other tools fit other needs.

Lesson: https://algorithmxlr8.io/hld/topic/grpc-deep-dive

- *official*: [gRPC](https://grpc.io/docs/)

### Protocol Buffers

Compact typed messages and schema evolution rules.

Lesson: https://algorithmxlr8.io/hld/topic/data-formats

- *official*: [Protocol Buffers](https://protobuf.dev/)

### gRPC services

Unary and streaming calls over HTTP2.

### gRPC Web and gateways

Reach browsers and REST clients.

### WebSockets

Two way real time channels.

Lesson: https://algorithmxlr8.io/hld/topic/websockets

### Server sent events

One way streaming over HTTP.

Lesson: https://algorithmxlr8.io/hld/topic/server-sent-events

- *official*: [MDN: Server sent events](https://developer.mozilla.org/en-US/docs/Web/API/Server-sent_events)

### Webhooks

Notify other systems when events happen.

Lesson: https://algorithmxlr8.io/hld/topic/webhooks

### AsyncAPI *(opt)*

Describe event driven APIs.

- *official*: [AsyncAPI](https://www.asyncapi.com/)

## 12. Performance and Reliability

### Overview *(rec)*

Fast and dependable APIs earn trust.

Lesson: https://algorithmxlr8.io/hld/topic/latency-throughput-bandwidth

### Caching

ETags, cache control and conditional requests.

Lesson: https://algorithmxlr8.io/hld/topic/caching-fundamentals

- *official*: [MDN: HTTP caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching)

### Compression

gzip and brotli for smaller payloads.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/performance/compression-2

### Timeouts and retries

Define what clients can expect.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-timeout-handling

### Async patterns

Return a job id for long tasks.

Lesson: https://algorithmxlr8.io/hld/topic/asynchronous-communication

### Gateways and CDNs

Offload routing, auth and caching.

Lesson: https://algorithmxlr8.io/hld/topic/api-gateways

### SLAs and SLOs

Promise only what you can measure.

Lesson: https://algorithmxlr8.io/hld/topic/slos-slis-slas

### Load testing

Find limits before users do.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-testing

## 13. Testing and Governance

### Overview *(rec)*

Keep many APIs consistent and correct as teams grow.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-api-testing

### Contract testing

Verify providers and consumers agree, for example with Pact.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-contract-testing

- *official*: [Pact](https://docs.pact.io/)

### Linting specs

Enforce style rules with Spectral.

- *official*: [Spectral](https://stoplight.io/open-source/spectral)

### Mock servers

Let clients build before the backend exists.

### Style guide

Write down naming and error rules.

### API reviews

Review design before implementation.

### Analytics

Track usage, errors and slow calls.

### Developer feedback

Listen and iterate.

### More

#### checkpoint

Checkpoint: API Owner. You can design, document, secure, evolve and govern an API that other teams happily depend on.

## FAQ

**Do I need to pick REST, GraphQL or gRPC?**

Pick based on your clients. REST suits public and general purpose APIs. GraphQL helps when clients need flexible queries. gRPC fits fast internal service calls. Many companies use more than one.

**Should I design the API before writing code?**

Yes when you can. Writing the contract first, for example in OpenAPI, lets teams review it and work in parallel, and it catches awkward designs before they are built.

**How do I change an API without breaking users?**

Prefer additive changes, deprecate with long notice and version only when you must. Add fields freely, but avoid removing or renaming anything clients rely on.

**What makes an API pleasant to use?**

Consistent naming, predictable behavior, helpful errors, good docs with examples and fast support for questions. Consistency matters more than cleverness.

## Related roadmaps

- [backend](backend.md)
- [system-design](system-design.md)
- [api-security](api-security.md)

**isNew:** true

