# Backend Developer

*role roadmap* · about 600 hours · Web Development, Absolute Beginners

> Step by step guide to becoming a modern backend developer in 2026

Source: https://roadmap.algorithmxlr8.io/backend

A backend developer builds the part of an application that users never see: servers, databases, APIs, background jobs and the rules that keep data correct and safe.
Every login, payment, search result and notification passes through backend code. The job is to make that code reliable, secure and fast enough to survive real traffic, while keeping it simple enough for a team to change.

## 1. Internet Basics

### Overview

Backend code lives on the network, so start with how requests travel from a browser to your server and back.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/how-data-travels

- *official*: [MDN: How the web works](https://developer.mozilla.org/en-US/docs/Learn/Getting_started_with_the_web/How_the_Web_works)

### How the web works

Clients send requests and servers send responses over TCP and IP. Learn what happens between typing an address and seeing a page.

Lesson: https://algorithmxlr8.io/hld/topic/client-server-architecture

- *article*: [Internet protocol suite](https://en.wikipedia.org/wiki/Internet_protocol_suite)

### HTTP and HTTPS

Methods, status codes, headers, cookies and TLS. You will read and write these every day.

Lesson: https://algorithmxlr8.io/hld/topic/http-vs-https

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### DNS

DNS turns names into IP addresses. Know records like A, CNAME and TXT and how caching affects changes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-records

- *article*: [Domain Name System](https://en.wikipedia.org/wiki/Domain_Name_System)

### Hosting and domains

Where code runs and how a domain points to it. Compare shared hosts, virtual machines and managed platforms.

## 2. Pick a Language

### Overview *(rec)*

Choose one general purpose language and go deep. You need its syntax, tooling, package manager and standard library.

### JavaScript and Node.js

One language across the stack and a huge package registry. Great for APIs and real time apps.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [Node.js docs](https://nodejs.org/en/docs)

### Python

Readable and productive with strong web frameworks and a rich data ecosystem.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python docs](https://docs.python.org/3/)

### Java or Kotlin

A long standing choice for large companies with a mature JVM ecosystem and strong tooling.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

- *official*: [Java documentation](https://docs.oracle.com/en/java/)

### Go

A small fast language with built in concurrency. Popular for cloud services and tooling.

- *official*: [Go documentation](https://go.dev/doc/)

### C# and .NET *(alt)*

A modern, fast platform from Microsoft with excellent tooling and a strong enterprise presence.

- *official*: [.NET documentation](https://learn.microsoft.com/en-us/dotnet/)

## 3. Core Programming

### Overview *(rec)*

Languages differ but the fundamentals do not. These skills make every later topic easier.

- *book*: [Wikipedia: Computer programming](https://en.wikipedia.org/wiki/Computer_programming)

### Data structures and algorithms

Arrays, maps, sets, trees and sorting. You use them to reason about speed and memory.

Lesson: https://algorithmxlr8.io/dsa-topic/what-is-dsa-and-patterns

- *article*: [Data structure](https://en.wikipedia.org/wiki/Data_structure)

### Concurrency basics

Threads, async code and event loops. Learn why shared state is risky.

Lesson: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

- *article*: [Concurrency (computer science)](https://en.wikipedia.org/wiki/Concurrency_(computer_science))

### Error handling

Throw, catch and return errors in a consistent way so failures are easy to trace.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-error-handling

### Working with files and streams

Read and write files without loading everything into memory.

Lesson: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-reading-files

### Regular expressions *(opt)*

Match and transform text. Useful but easy to overuse.

Lesson: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-introduction-to-regular-expressions

- *official*: [MDN: Regular expressions](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Regular_expressions)

## 4. Version Control

### Overview *(rec)*

Git records your history and lets a team work in parallel. It is expected on every team.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git documentation](https://git-scm.com/doc)

### Git basics

Commit, branch, merge, rebase and resolve conflicts from the command line.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/file-lifecycle

- *course*: [Pro Git book](https://git-scm.com/book/en/v2)

### GitHub and GitLab

Hosted repos with pull requests, issues and code review.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-requests

- *official*: [GitHub Docs](https://docs.github.com/)

### Branching strategies

Trunk based development and feature branches. Know the trade offs of each.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/branching-strategy

## 5. Relational Databases

### Overview *(rec)*

Most products store their core data in a relational database. Learn it properly and early.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/rdbms-vs-nosql

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)

### SQL fundamentals

SELECT, JOIN, GROUP BY and subqueries. Practice on real data sets.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

- *article*: [SQL](https://en.wikipedia.org/wiki/SQL)

### Schema design and normalization

Model tables and relations so data stays consistent without duplication.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

- *article*: [Database normalization](https://en.wikipedia.org/wiki/Database_normalization)

### Transactions and ACID

Group changes so they succeed or fail together. Learn isolation levels and what anomalies they allow.

Lesson: https://algorithmxlr8.io/hld/topic/acid-transactions

- *article*: [ACID](https://en.wikipedia.org/wiki/ACID)

### Indexes and query plans

Use indexes and EXPLAIN to find why a query is slow and fix it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-indexing

### PostgreSQL

A powerful open source database with strong standards support, JSON types and extensions.

### MySQL and MariaDB *(alt)*

Widely deployed and well documented. A fine choice for many web apps.

- *official*: [MySQL documentation](https://dev.mysql.com/doc/)

### SQLite *(opt)*

A file based database that is great for tests, tools and small apps.

- *official*: [SQLite documentation](https://www.sqlite.org/docs.html)

## 6. Working With Data Layers

### Overview *(rec)*

Your code needs a clean way to talk to the database without leaking SQL everywhere.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jdbc-vs-jpa

### ORMs

Map tables to objects. Speeds up simple work but you must still understand the SQL they generate.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-orm

- *article*: [Object relational mapping](https://en.wikipedia.org/wiki/Object%E2%80%93relational_mapping)

### Query builders

A lighter option that composes SQL in code while staying close to the database.

### Migrations

Version your schema changes and apply them safely in every environment.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-why-database-migration

### Connection pooling

Reuse database connections to avoid overloading the server under load.

Lesson: https://algorithmxlr8.io/hld/topic/connection-pooling

### Repository pattern *(opt)*

Hide data access behind an interface so business code stays easy to test.

Lesson: https://algorithmxlr8.io/lld/repository-pattern

## 7. Web Frameworks

### Overview *(rec)*

A framework gives you routing, middleware and structure so you can focus on features.

### Express or Fastify

Minimal Node.js frameworks with a large plugin ecosystem.

- *official*: [Express](https://expressjs.com/)

### Django or FastAPI

Batteries included or modern and typed. Both are productive for Python teams.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/fastapi-vs-django

- *official*: [Django](https://www.djangoproject.com/)

### Spring Boot

The default for Java services with strong dependency injection and tooling.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-boot

- *official*: [Spring Boot](https://spring.io/projects/spring-boot)

### ASP.NET Core

A fast and cross platform web framework for C# developers.

### Gin or Fiber *(opt)*

Go web frameworks when the standard library is not enough.

## 8. Building APIs

### Overview *(rec)*

The API is the contract between your backend and everything else that talks to it.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

- *official*: [MDN: Server side website programming](https://developer.mozilla.org/en-US/docs/Learn/Server-side)

### REST

Resources, verbs, status codes and idempotency. Design URLs and responses that are predictable.

Lesson: https://algorithmxlr8.io/hld/topic/rest-api-design

- *article*: [REST](https://en.wikipedia.org/wiki/REST)

### GraphQL

Clients ask for exactly the fields they need. Good for varied clients but adds server complexity.

Lesson: https://algorithmxlr8.io/hld/topic/graphql-deep-dive

- *official*: [GraphQL](https://graphql.org/learn/)

### gRPC

Fast binary RPC over HTTP 2 with typed contracts. Common between internal services.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/grpc-basics

- *official*: [gRPC](https://grpc.io/docs/)

### OpenAPI

Describe your API in a machine readable file for docs, mocks and client generation.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-openapi

- *official*: [OpenAPI Initiative](https://www.openapis.org/)

### Pagination and filtering

Return big lists in pages with stable ordering. Cursor pagination scales better than offset.

Lesson: https://algorithmxlr8.io/hld/topic/pagination-and-filtering

### WebSockets and SSE *(opt)*

Push updates to clients in real time.

Lesson: https://algorithmxlr8.io/hld/topic/websockets

### More

#### checkpoint

Checkpoint: Working API. You can build a REST API on a relational database with migrations and clear error responses.

## 9. Authentication

### Overview *(rec)*

Prove who a caller is before you trust them.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-authentication

- *official*: [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

### Sessions and cookies

Server side sessions are simple and easy to revoke. Learn the cookie flags that protect them.

Lesson: https://algorithmxlr8.io/hld/topic/session-vs-token-authentication

### JWT

Signed tokens that carry claims. Powerful but easy to misuse, so know their limits.

Lesson: https://algorithmxlr8.io/hld/topic/jwt

- *official*: [JWT introduction](https://jwt.io/introduction)

### OAuth 2 and OpenID Connect

Delegate login to a provider and call APIs on a user's behalf.

Lesson: https://algorithmxlr8.io/hld/topic/oauth-oauth2

- *official*: [OAuth 2.0](https://oauth.net/2/)

### Password storage

Hash with Argon2 or bcrypt and never store plain text.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-bcrypt

### Passkeys and WebAuthn *(opt)*

Passwordless login backed by public key crypto.

- *official*: [WebAuthn guide](https://webauthn.guide/)

## 10. Authorization

### Overview *(rec)*

Decide what an identified user is allowed to do.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-authorization

### Role based access

Assign permissions through roles. Simple and works for many apps.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

### Attribute based access

Decide using user, resource and context attributes for finer rules.

### Multi tenancy

Keep each customer's data apart with row level rules or separate schemas.

### Policy engines *(opt)*

Move rules into a dedicated engine such as Open Policy Agent.

- *official*: [Open Policy Agent](https://www.openpolicyagent.org/docs/latest/)

## 11. Security Practices

### Overview *(rec)*

A backend is a target. Build safe habits from the first line.

- *official*: [OWASP Top Ten](https://owasp.org/www-project-top-ten/)

### Input validation

Validate and sanitize everything from outside your system.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

### SQL injection and XSS

Use parameterized queries and output encoding to shut these classic attacks down.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/common-attacks/sql-injection

- *official*: [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)

### CORS and CSRF

Understand browser rules for cross site calls and how to protect state changing requests.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-cors

### Secrets management

Keep keys out of Git. Use environment variables or a secret manager.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### Rate limiting

Slow down abuse and protect shared resources.

Lesson: https://algorithmxlr8.io/hld/topic/rate-limiting

## 12. Caching

### Overview *(rec)*

The fastest request is one you never compute twice.

Lesson: https://algorithmxlr8.io/hld/topic/caching-fundamentals

### Redis

An in memory store for caches, queues, locks and counters.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

- *official*: [Redis documentation](https://redis.io/docs/)

### Cache strategies

Cache aside, write through and TTLs. Invalidation is the hard part.

Lesson: https://algorithmxlr8.io/hld/topic/caching-strategies

- *article*: [Cache replacement policies](https://en.wikipedia.org/wiki/Cache_replacement_policies)

### HTTP caching

ETag, Cache-Control and conditional requests reduce load and latency.

- *official*: [MDN: HTTP caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching)

### CDNs

Serve static and cacheable content from the edge near users.

Lesson: https://algorithmxlr8.io/hld/topic/content-delivery-network

- *article*: [Content delivery network](https://en.wikipedia.org/wiki/Content_delivery_network)

## 13. NoSQL and Search

### Overview *(rec)*

Some workloads fit other data models better than tables.

Lesson: https://algorithmxlr8.io/hld/topic/sql-vs-nosql

### Document stores

Flexible JSON documents. MongoDB is the best known option.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

- *official*: [MongoDB documentation](https://www.mongodb.com/docs/)

### Key value stores

Fast lookups by key for sessions and counters.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-key-value-store

### Search engines

Full text search with Elasticsearch or OpenSearch.

Lesson: https://algorithmxlr8.io/hld/topic/elasticsearch-and-search-systems

- *official*: [Elasticsearch](https://www.elastic.co/elasticsearch)

### Time series and graph databases *(opt)*

Specialist stores for metrics and highly connected data.

## 14. Async Work and Messaging

### Overview *(rec)*

Move slow or unreliable work out of the request path.

Lesson: https://algorithmxlr8.io/hld/topic/asynchronous-communication

### Background jobs

Queue emails, reports and image processing for workers.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-async

### Message brokers

RabbitMQ and similar brokers route messages between services.

Lesson: https://algorithmxlr8.io/hld/topic/message-queues

- *official*: [RabbitMQ](https://www.rabbitmq.com/docs)

### Event streaming

Kafka keeps ordered logs of events that many consumers can replay.

Lesson: https://algorithmxlr8.io/hld/topic/streaming-engines

- *official*: [Apache Kafka](https://kafka.apache.org/documentation/)

### Delivery guarantees

At least once and exactly once. Make consumers idempotent.

Lesson: https://algorithmxlr8.io/hld/topic/message-delivery-semantics

### More

#### checkpoint

Checkpoint: Secure and scalable service. You can protect an API, cache hot reads and offload slow work to workers.

## 15. Testing

### Overview *(rec)*

Tests let you change code without fear.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

- *article*: [Test automation](https://en.wikipedia.org/wiki/Test_automation)

### Unit tests

Test small pieces of logic in isolation and keep them fast.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-unit-testing

### Integration tests

Test your code with a real database and real HTTP calls.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-integration-testing

### Test doubles

Mocks, stubs and fakes. Use them where they help and avoid over mocking.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-mockito

### Contract and load tests

Verify API contracts and see how your service behaves under traffic.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-contract-testing

### Test driven development *(opt)*

Write the test first when the design is unclear.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

- *article*: [Test driven development](https://en.wikipedia.org/wiki/Test-driven_development)

## 16. Architecture

### Overview *(rec)*

How you organize code decides how painful change will be.

Lesson: https://algorithmxlr8.io/hld/topic/layered-architecture

### Clean and layered design

Separate transport, business logic and data access.

Lesson: https://algorithmxlr8.io/lld/layered-architecture

### Design patterns

Learn common patterns like factory, strategy and observer and when not to use them.

Lesson: https://algorithmxlr8.io/lld/what-are-design-patterns

- *article*: [Software design pattern](https://en.wikipedia.org/wiki/Software_design_pattern)

### Monolith first

A well structured monolith is fine for most products and easy to operate.

Lesson: https://algorithmxlr8.io/hld/topic/monolithic-architecture

### Microservices

Split services when teams and scaling needs justify the cost.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-are-microservices

- *article*: [Microservices](https://en.wikipedia.org/wiki/Microservices)

### Domain driven design *(opt)*

Model code around the business language and bounded contexts.

Lesson: https://algorithmxlr8.io/lld/domain-models

## 17. Containers and Deployment

### Overview *(rec)*

Package your app so it runs the same everywhere.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-container

- *official*: [Docker documentation](https://docs.docker.com/)

### Docker

Write a Dockerfile and run services with Docker Compose.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

### CI and CD

Run tests and ship automatically on every merge with GitHub Actions or similar.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### Cloud basics

Compute, storage and managed databases on AWS, Google Cloud or Azure.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### Reverse proxies

Nginx or Caddy in front of your app handle TLS and routing.

Lesson: https://algorithmxlr8.io/hld/topic/proxy-vs-reverse-proxy

- *official*: [Nginx documentation](https://nginx.org/en/docs/)

### Kubernetes *(opt)*

Orchestrate containers when you outgrow simpler setups.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes documentation](https://kubernetes.io/docs/home/)

## 18. Observability

### Overview *(rec)*

You cannot fix what you cannot see.

Lesson: https://algorithmxlr8.io/hld/topic/three-pillars-of-observability

### Structured logging

Log JSON with request ids so you can trace one request across services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-structured-logging

### Metrics and alerts

Track latency, errors and saturation with Prometheus and Grafana.

Lesson: https://algorithmxlr8.io/hld/topic/metrics-and-instrumentation

- *official*: [Prometheus](https://prometheus.io/docs/introduction/overview/)

### Tracing

OpenTelemetry follows a request through every service.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/docs/)

### Health checks

Expose liveness and readiness endpoints for your platform.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-health-checks

### Error tracking *(opt)*

Tools such as Sentry group crashes and show the stack trace.

## 19. Scaling and Reliability

### Overview *(rec)*

Plan for more users and for things that break.

Lesson: https://algorithmxlr8.io/hld/topic/scalability

### Load balancing

Spread traffic across instances.

Lesson: https://algorithmxlr8.io/hld/topic/what-are-load-balancers

- *article*: [Load balancing (computing)](https://en.wikipedia.org/wiki/Load_balancing_(computing))

### Database replication and sharding

Read replicas and partitions raise capacity.

Lesson: https://algorithmxlr8.io/hld/topic/sharding

### CAP theorem

Know the trade off between consistency and availability under partitions.

Lesson: https://algorithmxlr8.io/hld/topic/cap-theorem

- *article*: [CAP theorem](https://en.wikipedia.org/wiki/CAP_theorem)

### Retries and circuit breakers

Fail gracefully when a dependency is slow or down.

Lesson: https://algorithmxlr8.io/hld/topic/circuit-breaker-pattern

### More

#### checkpoint

Checkpoint: Production ready backend. You can test deploy monitor and scale a service with confidence.

## FAQ

**Which language should I pick for backend work?**

Pick one that has jobs near you and a mature web ecosystem. JavaScript with Node.js, Python, Java, Go and C# are all solid. The concepts of HTTP, databases, auth and testing transfer between them, so depth in one beats shallow knowledge of five.

**Do I need to know frontend to work on the backend?**

You do not need to be good at it, but you should understand how a browser calls an API, what CORS is and how cookies work. That knowledge saves hours of debugging when you work with a frontend team.

**SQL or NoSQL first?**

Start with a relational database such as PostgreSQL. It teaches you modeling, transactions and indexing, and it fits most products. Add a document store or key value store later when a clear need appears.

**How much DevOps do I need as a backend developer?**

Enough to ship your own work: Git, Docker, a basic CI pipeline, reading logs and knowing how your service is deployed. Deep infrastructure work belongs to the DevOps roadmap.

## Related roadmaps

- [nodejs](nodejs.md)
- [system-design](system-design.md)
- [sql](sql.md)
- [api-design](api-design.md)

