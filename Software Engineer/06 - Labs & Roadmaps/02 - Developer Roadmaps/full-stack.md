# Full Stack Developer

*role roadmap* · about 700 hours · Web Development, Absolute Beginners

> Step by step guide to becoming a modern full stack developer in 2026

Source: https://roadmap.algorithmxlr8.io/full-stack

A full stack developer can take a feature from idea to production: the interface, the API, the database and the deployment. You do not need to be the deepest expert in every layer, but you need enough depth to build and debug the whole thing.
This path is popular with startups and small teams where one person often owns a feature end to end. It rewards curiosity and the habit of shipping small, working pieces.

## 1. How the Web Works

### Overview

Know what a browser and a server say to each other before you build either side.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/journey-of-a-request

- *official*: [MDN: How the web works](https://developer.mozilla.org/en-US/docs/Learn/Getting_started_with_the_web/How_the_Web_works)

### HTTP and HTTPS

Requests and responses, methods, status codes, headers and cookies.

Lesson: https://algorithmxlr8.io/hld/topic/http-vs-https

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### DNS and domains

How a name becomes an address and how to point one at your app.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-resolution-flow

- *article*: [Domain Name System](https://en.wikipedia.org/wiki/Domain_Name_System)

### Browsers

Parsing, layout, paint and the dev tools you will use daily.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/request-response-lifecycle

### Client server model

The split of work between the interface and the backend.

Lesson: https://algorithmxlr8.io/hld/topic/client-server-architecture

- *article*: [Client server model](https://en.wikipedia.org/wiki/Client%E2%80%93server_model)

## 2. HTML

### Overview *(rec)*

The structure and meaning of every page. Good HTML makes later work easier.

- *official*: [MDN: HTML](https://developer.mozilla.org/en-US/docs/Web/HTML)

### Semantic elements

Use nav, main, article and button for what they mean.

### Forms

Inputs, labels and built in validation.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-forms

- *official*: [MDN: Web forms](https://developer.mozilla.org/en-US/docs/Learn/Forms)

### Accessibility basics

Alt text, labels, focus order and contrast.

- *official*: [W3C: Accessibility fundamentals](https://www.w3.org/WAI/fundamentals/accessibility-intro/)

### SEO basics

Titles, headings and meta tags that help search engines.

## 3. CSS

### Overview *(rec)*

Layout, color and typography. Modern CSS replaces a lot of old tricks.

- *official*: [MDN: CSS](https://developer.mozilla.org/en-US/docs/Web/CSS)

### Box model and cascade

Specificity, spacing and how rules combine.

### Flexbox and Grid

The two layout systems you will use constantly.

- *article*: [A complete guide to CSS Grid](https://css-tricks.com/snippets/css/complete-guide-grid/)

### Responsive design

Media queries, fluid units and mobile first thinking.

- *official*: [MDN: Responsive design](https://developer.mozilla.org/en-US/docs/Learn/CSS/CSS_layout/Responsive_Design)

### Tailwind CSS *(alt)*

Utility classes that speed up styling once you know plain CSS.

- *official*: [Tailwind CSS](https://tailwindcss.com/docs)

### Sass *(opt)*

A preprocessor with variables and mixins. Less needed now.

## 4. JavaScript

### Overview *(rec)*

The language of the browser and a good choice for the server too.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

- *official*: [MDN: JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript)

### Language fundamentals

Variables, functions, objects, arrays and modules.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-variables

### The DOM and events

Select elements, react to clicks and update the page.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-dom-basics

- *official*: [MDN: DOM](https://developer.mozilla.org/en-US/docs/Web/API/Document_Object_Model)

### Async JavaScript

Promises, async await and the event loop.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-asyncawait

### Fetch and APIs

Call a server from the browser and handle errors.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

- *official*: [MDN: Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API)

## 5. Git and Tooling

### Overview *(rec)*

Track your work and automate boring tasks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git documentation](https://git-scm.com/doc)

### Git and GitHub

Commits, branches, pull requests and code review.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-requests

- *official*: [GitHub Docs](https://docs.github.com/)

### The terminal

Navigate, run scripts and chain commands.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/common-linux-commands

### Package managers

npm or pnpm for installing and locking dependencies.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-npm

- *official*: [npm Docs](https://docs.npmjs.com/)

### Bundlers and dev servers

Vite handles builds and fast reloads.

Lesson: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-code-splitting

- *official*: [Vite](https://vite.dev/guide/)

## 6. TypeScript

### Overview *(rec)*

Types catch bugs early and make big codebases easier to navigate.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

- *official*: [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)

### Basic types

Primitives, unions, interfaces and type inference.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

### Generics

Write reusable typed functions and components.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

### Narrowing and utility types

Safely refine values and transform types.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-narrowing

### Type level patterns *(opt)*

Advanced mapped and conditional types when needed.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

### More

#### checkpoint

Checkpoint: Solid frontend base. You can build a responsive typed page that calls an API.

## 7. A Frontend Framework

### Overview *(rec)*

Frameworks organize UI into reusable components with state.

### React

The most popular library with the biggest job market.

- *official*: [React](https://react.dev/learn)

### Vue

A gentle learning curve and clear docs.

- *official*: [Vue.js](https://vuejs.org/guide/introduction.html)

### Angular

A full framework popular in large organizations.

- *official*: [Angular](https://angular.dev/overview)

### Svelte

A compiler based approach with very little boilerplate.

- *official*: [Svelte](https://svelte.dev/docs)

### Component libraries *(opt)*

Ready made accessible parts such as Radix or Material UI.

## 8. State and Data Fetching

### Overview *(rec)*

Most UI bugs come from state. Handle it on purpose.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

### Local and shared state

Hooks, context and when to lift state up.

### Server state

Libraries like TanStack Query cache and refetch server data.

- *official*: [TanStack Query](https://tanstack.com/query/latest)

### Global stores

Redux Toolkit, Zustand or Pinia for app wide state.

### Forms and validation

Controlled forms with schema validation.

Lesson: https://algorithmxlr8.io/languages/javascript/module-16-events/js-form-events

### Routing *(opt)*

Client side routing for multi page feel.

Lesson: https://algorithmxlr8.io/hld/topic/routing

## 9. Meta Frameworks

### Overview *(rec)*

Server rendering and routing in one package.

- *official*: [Next.js](https://nextjs.org/docs)

### Next.js

A React framework with server components, routing and API routes.

### Nuxt

The equivalent for Vue.

- *official*: [Nuxt](https://nuxt.com/docs)

### SSR and SSG

Render on the server or at build time for speed and SEO.

- *article*: [Server side scripting](https://en.wikipedia.org/wiki/Server-side_scripting)

### Remix and Astro

Alternatives focused on web standards and content sites.

## 10. A Backend Language

### Overview *(rec)*

Pick one server side language and learn its web ecosystem.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

### Node.js

JavaScript on the server, a natural pair with a JavaScript frontend.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [Node.js docs](https://nodejs.org/en/docs)

### Python

Great for readable APIs and data work.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python docs](https://docs.python.org/3/)

### Java or C#

Strong typing and mature tooling common in enterprises.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

### Go *(opt)*

Small fast services with simple concurrency.

- *official*: [Go documentation](https://go.dev/doc/)

## 11. Server Frameworks

### Overview *(rec)*

Routing, middleware and structure for your API.

Lesson: https://algorithmxlr8.io/hld/topic/routing

### Express or Fastify

Lightweight Node.js frameworks.

- *official*: [Express](https://expressjs.com/)

### NestJS

An opinionated TypeScript framework with modules and dependency injection.

- *official*: [NestJS](https://docs.nestjs.com/)

### Django or FastAPI

Productive Python options.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fastapi/introduction/fastapi-vs-django

- *official*: [FastAPI](https://fastapi.tiangolo.com/)

### Spring Boot or ASP.NET Core

Enterprise level options.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-boot

## 12. Databases

### Overview *(rec)*

Where your data lives. Learn SQL first.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)

### SQL and modeling

Tables, keys, joins and normalization.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

- *article*: [SQL](https://en.wikipedia.org/wiki/SQL)

### Indexes and transactions

Speed up queries and keep data consistent.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-indexing

### ORMs and query builders

Prisma, Drizzle or SQLAlchemy.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-orm

- *official*: [Prisma](https://www.prisma.io/docs)

### MongoDB

A document database for flexible shapes.

- *official*: [MongoDB documentation](https://www.mongodb.com/docs/)

### Redis *(opt)*

Caching, sessions and queues.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

- *official*: [Redis documentation](https://redis.io/docs/)

## 13. Building APIs

### Overview *(rec)*

The contract between your frontend and your backend.

Lesson: https://algorithmxlr8.io/hld/topic/what-is-an-api

### REST

Resources, verbs and status codes.

Lesson: https://algorithmxlr8.io/hld/topic/rest-api-design

- *article*: [REST](https://en.wikipedia.org/wiki/REST)

### GraphQL

Clients choose the fields they need.

Lesson: https://algorithmxlr8.io/hld/topic/graphql-deep-dive

- *official*: [GraphQL](https://graphql.org/learn/)

### tRPC

End to end types between a TypeScript client and server.

### OpenAPI

Describe and document endpoints.

Lesson: https://algorithmxlr8.io/hld/topic/openapi-and-api-documentation

### Validation and errors

Return clear, consistent error shapes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

### WebSockets *(opt)*

Real time features like chat and live updates.

Lesson: https://algorithmxlr8.io/hld/topic/websockets

### More

#### checkpoint

Checkpoint: End to end app. You can build a feature across UI, API and database.

## 14. Authentication

### Overview *(rec)*

Sign users in safely.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-authentication

- *official*: [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

### Sessions and JWT

Cookies and tokens, and when to use each.

Lesson: https://algorithmxlr8.io/hld/topic/jwt

### OAuth and social login

Let users sign in with an existing account.

Lesson: https://algorithmxlr8.io/hld/topic/oauth-oauth2

- *official*: [OAuth 2.0](https://oauth.net/2/)

### Password handling

Hash with Argon2 or bcrypt.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-bcrypt

### Auth providers *(alt)*

Hosted options like Auth0 or Clerk save time.

Lesson: https://algorithmxlr8.io/hld/topic/single-sign-on

### Passkeys *(opt)*

Passwordless login with WebAuthn.

## 15. Security

### Overview *(rec)*

Protect users and data on both sides.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-xss

- *official*: [OWASP Top Ten](https://owasp.org/www-project-top-ten/)

### XSS and CSRF

How they work and how frameworks help.

Lesson: https://algorithmxlr8.io/languages/javascript/module-26-security/js-xss

### Injection attacks

Use parameterized queries always.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/common-attacks/sql-injection

### CORS

Control which origins can call your API.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-cors

- *official*: [MDN: CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)

### Secrets and config

Environment variables and secret managers.

Lesson: https://algorithmxlr8.io/hld/topic/secrets-management

### HTTPS everywhere

TLS certificates and secure headers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/https

## 16. Testing

### Overview *(rec)*

Confidence to change code.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

- *article*: [Test automation](https://en.wikipedia.org/wiki/Test_automation)

### Unit tests

Vitest or Jest for functions and components.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

- *official*: [Vitest](https://vitest.dev/guide/)

### Integration tests

Test the API with a real database.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-integration-testing

### End to end tests

Playwright drives a real browser through user flows.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

- *official*: [Playwright](https://playwright.dev/docs/intro)

### Component testing

Test UI pieces with Testing Library.

- *official*: [Testing Library](https://testing-library.com/docs/)

## 17. Web Performance

### Overview *(rec)*

Fast sites keep users and rank better.

Lesson: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-rendering-optimization

- *official*: [web.dev: Performance](https://web.dev/learn/performance)

### Core Web Vitals

Measure loading, interactivity and layout stability.

- *official*: [web.dev: Core Web Vitals](https://web.dev/articles/vitals)

### Image and asset optimization

Modern formats, lazy loading and sizing.

Lesson: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-lazy-loading

### Caching and CDNs

Cache on the server and at the edge.

Lesson: https://algorithmxlr8.io/hld/topic/content-delivery-network

### Bundle size

Code splitting and tree shaking.

Lesson: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-code-splitting

## 18. Docker and CI

### Overview *(rec)*

Package and test automatically.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

- *official*: [Docker documentation](https://docs.docker.com/)

### Docker

Containerize the app and run it with Compose.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

### CI and CD

GitHub Actions pipelines for tests and deploys.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### Environments

Dev, staging and production with matching config.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-separation

### Infrastructure as code *(opt)*

Terraform for repeatable setups.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-infrastructure-as-code-iac

## 19. Deployment and Hosting

### Overview *(rec)*

Put the app on the internet and keep it up.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-pipeline

### Static and edge hosting

Vercel, Netlify or Cloudflare for frontends.

### Managed platforms

Render, Railway or Fly.io for full apps.

### Cloud providers

AWS, Google Cloud or Azure for more control.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

- *official*: [AWS documentation](https://docs.aws.amazon.com/)

### Monitoring and logs

Know when something breaks and why.

Lesson: https://algorithmxlr8.io/hld/topic/three-pillars-of-observability

### Kubernetes *(opt)*

For large multi service systems.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes documentation](https://kubernetes.io/docs/home/)

### More

#### checkpoint

Checkpoint: Shipped product. You can deploy test monitor and secure a full application.

## FAQ

**Should I learn frontend or backend first?**

Start with the frontend because you see results immediately, and that keeps motivation high. Once you can build a decent interface, add a server and a database so the app can store real data.

**Is full stack realistic for a beginner?**

Yes, if you pick one stack and stay with it. Trying to learn three languages and four frameworks at once is the usual trap. One language across the browser and the server, like TypeScript, keeps things simple.

**Which stack should I choose?**

A common and employable choice is TypeScript, React, Node.js and PostgreSQL. Python with Django, Java with Spring or C# with ASP.NET are also strong. The best stack is the one you can ship with and find jobs for.

**Will companies hire me as full stack or do they want specialists?**

Both exist. Small companies like generalists who can unblock themselves. Larger ones hire specialists but still value people who understand the whole system. Show projects that run end to end.

## Related roadmaps

- [frontend](frontend.md)
- [backend](backend.md)
- [nodejs](nodejs.md)
- [devops](devops.md)

