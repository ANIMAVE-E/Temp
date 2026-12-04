# Node.js

*skill roadmap* · about 200 hours · Languages / Platforms, Web Development

> Step by step guide to becoming a Node.js developer in 2026

Source: https://roadmap.algorithmxlr8.io/nodejs

Node.js lets you run JavaScript outside the browser. It is used for APIs, real time services, command line tools, build systems and serverless functions, and it shares a language with your frontend.
This roadmap covers modern Node in 2026: ES modules, the built in test runner, native fetch and TypeScript support, plus the frameworks, databases, security and deployment skills needed to run services in production.

## 1. JavaScript Foundations

### Overview *(rec)*

Node runs the same language you use in the browser. Be comfortable with modern JavaScript before going deeper.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

- *official*: [MDN: JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript)
- *course*: [javascript.info](https://javascript.info/)

### Functions and closures

Callbacks, higher order functions and closures are everywhere in Node code.

Lesson: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-closures

### Async JavaScript

Promises and async await are the standard way to handle I/O without blocking.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-synchronous-vs-asynchronous

- *official*: [MDN: Promises](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Using_promises)

### Classes and modules

Organize code with ES modules and know how classes and prototypes work.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-classes

### TypeScript

Static types catch bugs early and make large Node codebases easier to change.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

- *official*: [TypeScript docs](https://www.typescriptlang.org/docs/)

## 2. Node Basics

### Overview *(rec)*

Understand what Node is and how to run and manage it.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [Node.js docs](https://nodejs.org/en/docs)

### What is Node.js

A runtime built on the V8 engine with an event driven model and a rich standard library.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *article*: [Node.js](https://en.wikipedia.org/wiki/Node.js)

### Installing and versions

Use an LTS release and a version manager such as nvm or fnm to switch between projects.

- *official*: [nvm](https://github.com/nvm-sh/nvm)

### REPL and running scripts

Run files with node, use watch mode and experiment in the REPL.

### Environment variables

Read config from process.env and load .env files with the built in flag.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-environment-variables

### Globals and process

process, argv, exit codes and signals for scripts and servers.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-process

- *official*: [Node: process](https://nodejs.org/api/process.html)

## 3. Modules and Packages

### Overview *(rec)*

Code is split into modules and shared as packages.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-modules

- *official*: [Node: Modules](https://nodejs.org/api/esm.html)

### ES modules

import and export with the type module setting. The modern default.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

### CommonJS

require and module.exports. Still used by many older packages.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-commonjs

- *official*: [Node: CommonJS](https://nodejs.org/api/modules.html)

### npm

Install, update and audit packages. Understand package.json, lockfiles and scripts.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-npm

- *official*: [npm docs](https://docs.npmjs.com/)

### pnpm *(alt)*

A fast disk efficient package manager with strict dependency handling.

- *official*: [pnpm](https://pnpm.io/)

### Yarn *(alt)*

Another popular package manager with workspaces support.

- *official*: [Yarn](https://yarnpkg.com/)

### Publishing packages *(opt)*

Version with semver and publish your own library to the registry.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-packagejson

## 4. Event Loop and Async

### Overview *(rec)*

The key to understanding Node performance and bugs.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-event-loop

- *official*: [Node: Event loop](https://nodejs.org/en/learn/asynchronous-work/event-loop-timers-and-nexttick)

### The event loop

Phases, timers, I/O callbacks and the microtask queue. Know why blocking it hurts every request.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-event-loop

### Callbacks and promises

Error first callbacks, promisify and the promise combinators.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-callbacks

### async and await

Write async code that reads top to bottom and handle errors with try and catch.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-asyncawait

### Timers and nextTick

setTimeout, setImmediate and process.nextTick ordering.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-settimeout

### Events and EventEmitter

The pattern behind streams, servers and many core APIs.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-events

- *official*: [Node: Events](https://nodejs.org/api/events.html)

### Worker threads

Run CPU heavy tasks in parallel without blocking the main thread.

- *official*: [Node: Worker threads](https://nodejs.org/api/worker_threads.html)

### More

#### checkpoint

Checkpoint: Async thinking. You can explain the event loop and write non blocking code with async and await.

## 5. Core Modules

### Overview *(rec)*

The standard library covers a lot without any dependency.

- *official*: [Node API reference](https://nodejs.org/api/)

### fs and path

Read and write files with promises and build safe paths across operating systems.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-file-system

- *official*: [Node: fs](https://nodejs.org/api/fs.html)

### Streams

Process large data piece by piece. Learn readable, writable, transform and pipeline.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-streams

- *official*: [Node: Stream](https://nodejs.org/api/stream.html)

### Buffer

Work with binary data such as files, images and network packets.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-buffers

### http and https

Build a raw server to see what frameworks do for you.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-http

- *official*: [Node: http](https://nodejs.org/api/http.html)

### fetch

A built in fetch client so most projects no longer need extra HTTP libraries.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

### crypto

Hashing, random values and encryption primitives.

- *official*: [Node: crypto](https://nodejs.org/api/crypto.html)

### os, url and util *(opt)*

Small helpers you will reach for often.

## 6. Building APIs

### Overview *(rec)*

Most Node jobs are about building HTTP APIs.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

### REST principles

Resources, verbs, status codes and idempotency.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-rest-api

- *article*: [REST](https://en.wikipedia.org/wiki/REST)

### Express

The classic minimal framework with routing and middleware.

- *official*: [Express](https://expressjs.com/)

### Fastify *(alt)*

A fast framework with schema based validation and a plugin system.

- *official*: [Fastify](https://fastify.dev/)

### NestJS *(alt)*

An opinionated framework with modules and dependency injection for large apps.

- *official*: [NestJS](https://nestjs.com/)

### Hono *(alt)*

A small web standards based framework that runs on many runtimes.

- *official*: [Hono](https://hono.dev/)

### Routing and middleware

Chain handlers for logging, parsing, auth and error handling.

Lesson: https://algorithmxlr8.io/hld/topic/routing

### Validation

Validate every input with Zod or JSON Schema before it reaches your logic.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

- *official*: [Zod](https://zod.dev/)

### Error handling

Central error middleware, typed errors and consistent JSON responses.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-error-handling

### GraphQL *(opt)*

An alternative API style with Apollo Server or GraphQL Yoga.

Lesson: https://algorithmxlr8.io/hld/topic/graphql-deep-dive

- *official*: [GraphQL](https://graphql.org/)

### OpenAPI *(opt)*

Describe your API in a spec and generate docs and clients.

Lesson: https://algorithmxlr8.io/hld/topic/openapi-and-api-documentation

- *official*: [OpenAPI](https://www.openapis.org/)

## 7. Databases

### Overview *(rec)*

Almost every service stores data. Learn both SQL and document stores.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

### PostgreSQL

A powerful relational database and the default choice for most backends.

- *official*: [PostgreSQL](https://www.postgresql.org/docs/)

### MongoDB

A document database with a flexible schema.

- *official*: [MongoDB docs](https://www.mongodb.com/docs/)

### Prisma

A type safe ORM with migrations and a clear schema file.

- *official*: [Prisma](https://www.prisma.io/docs)

### Drizzle *(alt)*

A lightweight SQL like TypeScript ORM.

- *official*: [Drizzle](https://orm.drizzle.team/)

### Knex and raw SQL *(alt)*

Query builders and plain SQL with a driver such as pg.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

### Redis

In memory store for caching, sessions, rate limits and queues.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

- *official*: [Redis](https://redis.io/docs/)

### Transactions and migrations

Keep data consistent and change schemas safely over time.

Lesson: https://algorithmxlr8.io/hld/topic/acid-transactions

## 8. Authentication

### Overview *(rec)*

Prove who a user is and decide what they can do.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-authentication

### Sessions and cookies

Server stored sessions with secure httpOnly cookies are simple and safe.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-cookies

### JWT

Signed tokens for stateless APIs. Know expiry, refresh and revocation trade offs.

Lesson: https://algorithmxlr8.io/hld/topic/jwt

- *article*: [JSON Web Token](https://en.wikipedia.org/wiki/JSON_Web_Token)

### OAuth and OpenID Connect

Sign in with Google or GitHub and delegate access safely.

Lesson: https://algorithmxlr8.io/hld/topic/oauth-oauth2

- *official*: [OAuth 2.0](https://oauth.net/2/)

### Password hashing

Use argon2 or bcrypt. Never store plain passwords.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-bcrypt

### Auth libraries *(opt)*

Passport, Auth.js or a hosted provider save time and avoid mistakes.

### Authorization *(opt)*

Roles, permissions and policy checks on every route.

Lesson: https://algorithmxlr8.io/hld/topic/authentication-vs-authorization

## 9. Real Time and Messaging

### Overview *(rec)*

For chat, live updates and background work.

Lesson: https://algorithmxlr8.io/hld/topic/real-time-communication

### WebSockets

Two way connections using ws or Socket.IO.

Lesson: https://algorithmxlr8.io/hld/topic/websockets

- *official*: [Socket.IO](https://socket.io/)

### Server sent events

One way streaming from server to browser over plain HTTP.

Lesson: https://algorithmxlr8.io/hld/topic/server-sent-events

### Job queues

BullMQ with Redis for emails, reports and retries.

Lesson: https://algorithmxlr8.io/hld/topic/message-queues

- *official*: [BullMQ](https://docs.bullmq.io/)

### Message brokers

RabbitMQ and Kafka for services that communicate by events.

Lesson: https://algorithmxlr8.io/hld/topic/publish-subscribe

- *official*: [RabbitMQ](https://www.rabbitmq.com/)

### Cron and scheduling *(opt)*

Run recurring work safely across multiple instances.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/cron-schedule-syntax

## 10. Testing

### Overview *(rec)*

Automated tests keep services stable as they grow.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

### Node test runner

The built in node:test module with assertions and mocks needs no dependency.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-assertions

- *official*: [Node: Test runner](https://nodejs.org/api/test.html)

### Vitest and Jest

Full featured test frameworks with mocking and coverage.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-jest

- *official*: [Vitest](https://vitest.dev/)

### Supertest

Send HTTP requests to your app in tests without opening a port.

### Integration tests

Test against a real database using containers.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-integration-testing

- *official*: [Testcontainers](https://testcontainers.com/)

### Load testing *(opt)*

Use k6 or autocannon to find the limits of your service.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-load-testing

- *official*: [k6](https://k6.io/)

### More

#### checkpoint

Checkpoint: Working backend. You can build, secure and test a database backed API.

## 11. Security

### Overview *(rec)*

Node services face the open internet. Build in security early.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-xss

- *official*: [Node security best practices](https://nodejs.org/en/learn/getting-started/security-best-practices)

### OWASP Top 10

Know injection, broken access control and the other common risks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-owasp-top-10-overview

- *official*: [OWASP Top 10](https://owasp.org/www-project-top-ten/)

### Input handling

Validate, sanitize and limit sizes of every request.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

### Helmet and CORS

Set secure headers and configure cross origin access carefully.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-cors-m26

### Rate limiting

Slow down abuse and brute force attempts.

Lesson: https://algorithmxlr8.io/hld/topic/rate-limiting

### Dependency safety

Run npm audit, pin versions and review new packages.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-dependency-security

### Secrets management *(opt)*

Keep keys in a vault or platform secret store, not in git.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

## 12. Performance and Scaling

### Overview *(rec)*

Make a single process fast, then run many of them.

Lesson: https://algorithmxlr8.io/hld/topic/scalability

### Profiling

Use the built in inspector and flame graphs to find hot spots.

- *official*: [Node: Diagnostics](https://nodejs.org/en/learn)

### Caching

Cache responses and queries with Redis or in memory stores.

Lesson: https://algorithmxlr8.io/hld/topic/caching-fundamentals

### Cluster and PM2

Use all CPU cores and restart crashed processes.

- *official*: [PM2](https://pm2.keymetrics.io/)

### Horizontal scaling

Run stateless instances behind a load balancer.

Lesson: https://algorithmxlr8.io/hld/topic/vertical-vs-horizontal-scaling

### Memory leaks *(opt)*

Watch heap growth and learn to take heap snapshots.

Lesson: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-memory-leaks

## 13. Deployment and Operations

### Overview *(rec)*

Take your service from laptop to production.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-pipeline

- *official*: [Docker docs](https://docs.docker.com/)

### Docker

Package the app with a small image and run as a non root user.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

### CI and CD

Run tests, lint and builds on every push with GitHub Actions.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### Cloud platforms

Deploy to AWS, Google Cloud, Fly.io, Render or Railway.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### Serverless

Run functions on AWS Lambda or Cloudflare Workers when traffic is spiky.

Lesson: https://algorithmxlr8.io/hld/topic/serverless-architecture

- *official*: [AWS Lambda](https://docs.aws.amazon.com/lambda/)

### Logging and monitoring

Structured logs with pino, metrics and alerts.

Lesson: https://algorithmxlr8.io/hld/topic/logging-best-practices

- *official*: [pino](https://getpino.io/)

### OpenTelemetry *(opt)*

Traces and metrics in a vendor neutral format.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-opentelemetry

- *official*: [OpenTelemetry](https://opentelemetry.io/)

### More

#### checkpoint

Checkpoint: Production Node. You can ship, observe and scale a Node service with confidence.

## FAQ

**Is Node.js good for CPU heavy work?**

Not by default. Node is great at handling many I/O bound requests at once. For heavy computation use worker threads, a separate service or a language better suited to it.

**Express, Fastify or NestJS?**

Express is the most common and easiest to learn. Fastify is faster and has built in schema validation. NestJS adds structure for large teams. Learn Express first, then pick what fits your project.

**Should I use TypeScript with Node?**

Yes for anything beyond small scripts. Recent Node versions can run many TypeScript files directly by stripping types, and tools like tsx fill the gaps.

**CommonJS or ES modules?**

Use ES modules for new code. You will still meet CommonJS in older packages and should understand how require and module.exports work.

## Related roadmaps

- [javascript](javascript.md)
- [backend](backend.md)
- [typescript](typescript.md)

