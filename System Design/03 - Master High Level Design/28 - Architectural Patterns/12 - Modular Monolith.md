# Modular Monolith

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/modular-monolith

A hiring platform in Noida connects small companies with job seekers. Its first codebase grew into a single tangled application where any file could call any other and every feature read every table. Changing the billing code broke interview scheduling. New engineers took months to feel safe.

The team decided to split it into microservices. Within a year they had 14 services owned by 12 engineers. A single page load crossed six network hops. Local development needed fourteen containers. Releasing one feature meant coordinating deploys across four services. Outages now came from timeouts between services that used to be simple function calls.

The real problem had never been that the code ran in one process. It was that the code had no boundaries.

![Three shapes where a big ball of mud is one deploy with no boundaries and a modular monolith is one deploy with clear modules that each own their tables and microservices are many deploys each with its own database over the network](../images/modular-monolith/shapes.png)

*Three ways to structure an application*

This topic explains the **modular monolith**. You will learn how to split one deployable application into well bounded modules and the rules and tools that keep them apart. You will also learn how modules own data and talk to each other and when a module should become a separate service.

---

## 1. What Is a Modular Monolith?

A modular monolith is one application deployed as a single unit that is divided inside into modules with strong boundaries. Each module covers one business area such as jobs or billing. It exposes a small public API and keeps everything else hidden from other modules. Each module owns its own data.

It sits between two extremes. A plain monolith is one deployable with no internal structure. Microservices are many separately deployed services. A modular monolith keeps the single deploy and gains most of the structure that teams usually seek from microservices.

> 💡 **Think of a Joint Family House**
> 
> A joint family lives in one house with one gate and one electricity meter. Each family unit has its own rooms and its own cupboards. You knock before entering another family's room and you ask before borrowing from their cupboard.
> 
> The house is easy to run because there is one roof and one kitchen schedule. It stays peaceful because everyone respects the room boundaries. If one family later needs much more space it can move to its own house without the others noticing much.
> 
> **A modular monolith is that house. One building and clear rooms with rules about how members of different rooms interact.**

---

## 2. Three Shapes Compared

The table below compares the three common ways to structure an application.

| Property | Big Ball of Mud | Modular Monolith | Microservices |
|---|---|---|---|
| Deploys | One | One | Many |
| Internal boundaries | None | Strong and enforced | Network and process boundaries |
| Calls between parts | Anything calls anything | In process through public APIs | Over the network |
| Data | Shared tables everywhere | Each module owns its tables | Each service owns its database |
| Operational cost | Low | Low | High |
| Independent scaling | No | No | Yes |
| Team independence | Low | Medium to high | High |

Many teams jump from the first column to the last. Most of the pain they were escaping came from missing boundaries and the middle column fixes that at a fraction of the cost.

---

## 3. Finding Module Boundaries

Good modules follow business capabilities rather than technical layers.

- **Business areas:** Jobs and Candidates and Interviews and Billing and Notifications for the Noida platform.
- **High cohesion:** code that changes together lives together.
- **Low coupling:** modules need little from each other and ask through narrow APIs.
- **Language:** each module has its own vocabulary. A candidate in Interviews means a scheduled person while in Billing there are no candidates at all.

Avoid modules named after layers such as controllers or services or repositories. Those cut across every business area and every feature touches all of them. The **Bounded Contexts** topic gives a deeper method for drawing these lines.

---

## 4. Rules That Keep Modules Apart

Boundaries are only real if they are enforced. Without rules a modular monolith slowly decays back into a ball of mud.

![The Jobs module calls the Candidates public API which reaches Candidates internals and its own tables while a direct path from Jobs to Candidates internals is not allowed](../images/modular-monolith/rules.png)

*Modules talk only through public APIs*

1. **Public API only:** each module exposes a small set of functions or classes. Everything else stays hidden.
2. **No reaching into internals:** Jobs may not import Candidates' internal classes or call its repositories.
3. **No shared tables:** Jobs may not query the candidates table directly.
4. **Clear dependency direction:** modules depend on each other in one direction with no cycles.
5. **Shared code is minimal:** a small common library for logging and money types and nothing business specific.

### 4.1 Tools That Enforce the Rules

| Ecosystem | Tool | What It Checks |
|---|---|---|
| Java | ArchUnit and Spring Modulith | Allowed package dependencies and module APIs |
| Ruby on Rails | Packwerk from Shopify | Which packages may reference which |
| TypeScript | Nx module boundaries and ESLint boundary rules | Import rules between libraries |
| Python | import-linter | Forbidden import paths between packages |
| .NET | Separate projects with internal visibility | The compiler blocks access to internal types |

Run these checks in continuous integration so a forbidden import fails the build. Code review alone rarely holds the line for many months.

---

## 5. Data Ownership

Shared tables are the most common way boundaries leak. Each module should own its data.

- **Separate schemas:** put each module's tables in its own database schema such as jobs and candidates and billing.
- **No cross module joins:** Jobs asks Candidates for the data it needs through the API.
- **Separate database users:** optionally give each module a database user that can only access its own schema.
- **Read models for reports:** reporting that needs data from many modules reads from a reporting store fed by events.

This feels slower at first because a join becomes two calls. It pays off because a module's tables can change without breaking the others. It also makes later extraction to a separate service a code change instead of a data untangling project.

---

## 6. How Modules Talk

Modules communicate inside one process. That makes interactions cheap and reliable.

| Style | How It Works | Good For |
|---|---|---|
| Direct call | Call a function on another module's public API | Queries and commands that need an answer now |
| In process events | Publish an event such as candidate shortlisted and let other modules react | Side effects such as sending an email |
| Outbox events | Store events in the database and deliver them after commit | Reliable reactions and an easier path to services later |

Events reduce coupling. The Interviews module does not need to know that Notifications sends an SMS. It only announces that an interview was scheduled. The **Domain Events** and **Transactional Outbox Pattern** topics explain both ideas.

---

## 7. Benefits

A well kept modular monolith brings several practical advantages.

- **One deploy:** one pipeline and one artefact and one place to look when something fails.
- **Fast calls:** a function call takes microseconds while a network call takes milliseconds and can fail.
- **Simple transactions:** work across modules can share one database transaction when truly needed.
- **Easy refactoring:** moving code between modules is an IDE operation and not a migration between services.
- **Simple local development:** one app and one database on a laptop.
- **Lower cost:** fewer servers and less networking and less observability tooling.

---

## 8. Limits

It also has real limits that grow with scale.

- **Scaling together:** a busy module cannot be scaled alone. The whole app scales as one.
- **One technology stack:** every module uses the same language and runtime.
- **Shared blast radius:** a memory leak in one module can crash the whole process.
- **Release coordination:** with many teams one deploy train can become a bottleneck.
- **Build times:** very large codebases need good build caching.

These limits usually bite only at large scale or with many independent teams. Until then the modular monolith is often the faster and cheaper choice.

---

## 9. When to Extract a Service

Clean modules make extraction possible at any time. The question is whether it is worth it.

![A modular monolith with clean boundaries asks whether a module needs its own scaling or its own team and keeps it as a module if not or extracts it behind the same API as a service if yes](../images/modular-monolith/extract.png)

*Extract a module only when it has a real reason*

Extract a module into its own service when there is a clear reason.

- **Different scaling needs:** resume parsing uses heavy CPU while the rest of the app is light.
- **Different reliability needs:** payments must stay up even if the rest of the app is being deployed.
- **Team ownership:** a separate team needs its own release schedule.
- **Different technology:** a machine learning module works best in Python.

Because the module already has a public API and owns its data extraction is mostly mechanical. Replace in process calls with network calls while keeping the same API. The **Strangler Fig Pattern** topic shows how to move traffic gradually.

---

## 10. Teams Tests and Releases

A modular monolith changes how teams work as well as how code is arranged.

- **Ownership:** each module has an owning team listed in a code owners file so changes need their review.
- **Module tests:** each module is tested through its public API with the rest of the app replaced by simple fakes.
- **Whole app tests:** a smaller set of end to end tests checks that modules work together.
- **Frequent releases:** trunk based development and feature flags let many teams ship through one pipeline several times a day.

Conway's law says systems mirror the communication structure of the teams that build them. Module boundaries that match team boundaries let each team move quickly without stepping on others even inside one deploy.

---

## 11. Real World Examples

Several well known companies favour this approach. Shopify runs one of the largest Ruby on Rails codebases as a modular monolith and built Packwerk to enforce its boundaries. Basecamp has long argued for a well structured monolith. In 2023 an Amazon Prime Video team described moving a monitoring service from distributed serverless components into a single process and cutting its infrastructure cost by over 90%.

---

## 12. A Worked Example

The Noida platform merges its 14 services back into one application with 6 modules: Jobs and Candidates and Interviews and Billing and Notifications and Search.

> 💡 **Dry Run**
> 
> - **Request path before:** the job details page called 6 services in sequence. Each hop cost about 5 to 8 ms with serialisation so the page spent about 40 ms on internal calls.
> - **Request path after:** the same calls are in process function calls that take well under 1 ms in total.
> - **Deploys:** one pipeline replaces 14. A feature that touched 4 services now ships in one deploy.
> - **Local setup:** one app and one database instead of 14 containers. New engineers run the system on day one.
> - **Boundaries:** each module gets its own schema and an import linter in CI. Twelve forbidden imports are found in the first week and removed.
> - **Incidents:** timeout cascades between services disappear because there are no internal network calls.
> - **Kept separate:** resume parsing stays a separate service because it needs heavy CPU and scales on its own.

| Measure | 14 Microservices | Modular Monolith Plus One Service |
|---|---|---|
| Internal call time per page | About 40 ms | Under 1 ms |
| Deploy pipelines | 14 | 2 |
| Containers for local development | 14 | 2 |
| Timeout incidents between services each month | About 6 | Close to 0 |

---

## 13. Common Mistakes

Modular monoliths fail when boundaries are not taken seriously.

- **No enforcement:** boundaries exist only in a diagram and code slowly ignores them.
- **Shared tables:** modules query each other's tables and become impossible to separate.
- **Layer based modules:** splitting by controllers and services instead of business areas.
- **A huge shared module:** a common package that grows until every module depends on everything.
- **Cross module transactions everywhere:** convenient today and a blocker for future extraction.
- **Splitting into services too early:** paying network and operational costs before the benefits are needed.

---

## 14. Questions Interviewers Ask

Modular monoliths come up whenever a design discussion turns to monolith versus microservices. These answers cover the usual follow ups.

- **What is a modular monolith?** One deployable application split into modules with public APIs and private internals and their own data.
- **How is it different from a plain monolith?** Boundaries are designed and enforced so modules cannot reach into each other.
- **Why choose it over microservices?** Simpler operations and faster calls and easier refactoring while still getting clear ownership.
- **How do you enforce boundaries?** Separate schemas and dependency rules checked in CI with tools such as ArchUnit or Packwerk.
- **How do modules communicate?** Through public APIs for direct calls and in process events or an outbox for side effects.
- **When would you extract a module?** When it needs separate scaling or reliability or team ownership or technology.

> **Golden Rule**
> 
> Draw boundaries around business areas and enforce them in code and in data. Keep one deploy until a module has a real reason to leave.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Modular monolith | One deploy with strong internal modules |
| Boundaries | Business areas and not technical layers |
| Public API | The only way into a module |
| Data | A private schema per module |
| Enforcement | ArchUnit and Packwerk and Nx and import-linter in CI |
| Communication | Direct calls and in process events and outbox |
| Benefits | Simple operations and fast calls and easy refactoring |
| Limits | Scales together and shares one runtime |
| Extraction | Only for scaling or reliability or team or technology needs |
| Example | Shopify with Packwerk |
