# Plugin Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/plugin-architecture

A software company in Erode sells billing software to 3,000 textile shops and wholesalers across Tamil Nadu. The core product handles bills and stock and the ledger. Over five years shops asked for many extras. One wanted invoices sent on WhatsApp. Another wanted e-way bill checks. Some wanted barcode labels and loyalty points and agent commission reports.

The team added each feature straight into the core with a setting to switch it on. After five years the code had 40 such settings and the invoice save function alone checked 17 of them. A fix for the loyalty feature once broke e-way bill checks for 600 wholesalers. Every release needed two weeks of testing because any change could touch any shop.

The team rebuilt the product as a small **core** with a **plugin** system. The core kept billing and stock and the ledger. Every extra feature became a plugin that hooks into a few named places in the core. Shops switch on only the plugins they need. A bug in the loyalty plugin now affects only shops that use loyalty points.

![A core system with billing and inventory and ledger offers five extension points such as after invoice saved and before invoice saved and report types and print templates and payment methods and plugins such as WhatsApp invoice and loyalty points and e-way bill check and barcode labels and UPI collect plug into them](../images/plugin-architecture/overview.png)

*The core offers extension points and plugins fill them*

This topic explains **plugin architecture**. You will learn the parts of a plugin system and how plugins are found and loaded and called. You will also learn how to keep a bad plugin from hurting the core and how to change the plugin API without breaking every plugin. Finally you will see how editors and browsers and build servers and many backend tools use this pattern.

---

## 1. What Is Plugin Architecture?

Plugin architecture splits a system into a small **core** and many optional **plugins**. The core holds the minimum needed for the system to work. Plugins add features by connecting to **extension points** that the core defines. The core does not know about any specific plugin. It only knows the contract that every plugin must follow.

Mark Richards and Neal Ford call this the **microkernel architecture** in their books. The word microkernel comes from operating systems where a tiny kernel runs drivers and services as separate pieces. The same idea scales from a code editor to a payment gateway.

> 💡 **Think of a Mixer Grinder**
> 
> A mixer grinder has one motor base and several jars. A small jar grinds spices. A wet jar makes dosa batter. A juicer jar makes juice. Every jar fits the same coupling on the base.
> 
> The motor does not care which jar sits on top. The jar does not need its own motor. You can buy a new jar years later and it still fits because the coupling has not changed.
> 
> **The motor base is the core. The jars are plugins. The coupling is the plugin contract and it must stay the same for old jars to keep working.**

---

## 2. The Parts of a Plugin System

Every plugin system has the same few parts whatever the product.

| Part | Job | Erode Example |
|---|---|---|
| Core system | Runs the main features and calls plugins at known points | Billing and stock and ledger |
| Extension point | A named place where plugins can add or change behaviour | After invoice saved |
| Plugin contract | The rules and types a plugin must follow | Hook receives an invoice and returns nothing |
| Plugin | A separate package that adds one feature | WhatsApp invoice sender |
| Manifest | A file that describes the plugin and what it needs | Name and version and hooks and permissions |
| Plugin host or registry | Finds and loads and tracks plugins | Loads the plugins switched on for each shop |
| Host services | Safe tools the core lends to plugins | Logging and settings and a store for plugin data |

Host services matter more than they seem. If a plugin needs to save data the core should give it a small store with its own space. Letting plugins write straight into core tables ties them to the core's internal design and any schema change breaks them.

---

## 3. Kinds of Extension Points

Extension points come in a few common shapes. A good core uses only as many as it needs.

| Kind | How It Works | Example |
|---|---|---|
| Action hook | Core announces that something happened and plugins react | WordPress actions such as a post being published |
| Filter hook | Core passes a value and plugins may change it before it is used | WordPress filters that change post text before display |
| Provider contract | Plugin supplies a full implementation of a known role | A payment gateway or a storage backend |
| UI slot | Plugin adds a menu item or panel or button | VS Code views and commands |
| Declarative contribution | Plugin lists what it adds in its manifest without code | VS Code languages and themes and key bindings |

### 3.1 Before and After Hooks

A hook that runs **before** an action can block or change it. The e-way bill plugin runs before an invoice is saved and stops the save if a bill above 50,000 rupees has no e-way bill number. A hook that runs **after** an action can only react. The WhatsApp plugin runs after the invoice is saved and cannot undo it.

Before hooks sit on the critical path so they must be fast and well tested. After hooks can often run in the background which keeps the core fast even when a plugin is slow.

---

## 4. The Plugin Lifecycle

A plugin moves through the same steps every time the system starts.

![The core asks the plugin host to load plugins for shop 2041 and the host reads the manifest and checks core API 3 support then calls register on the WhatsApp plugin which hooks on invoice saved and later the core reports invoice 88 saved and the host runs the hook and the plugin queues a message](../images/plugin-architecture/lifecycle.png)

*The host loads each plugin and calls its hooks when the core raises events*

1. **Discover:** the host finds plugins in a folder or a database table or a marketplace.
2. **Validate:** it reads each manifest and checks the plugin supports this core version and asks only for allowed permissions.
3. **Load:** it loads the plugin code into memory or starts its process.
4. **Register:** the plugin tells the host which extension points it uses.
5. **Run:** when the core reaches an extension point the host calls every plugin registered there.
6. **Disable or unload:** a shop switches it off or the host stops a plugin that keeps failing.

### 4.1 When Plugins Load

| Timing | How It Works | Example |
|---|---|---|
| Build time | Plugins are compiled into the product | Linux kernel features built in and many mobile apps |
| Start time | Host scans for plugins when it starts | Jenkins and Eclipse and many servers |
| Run time | Plugins can be added while the system runs | Browser extensions and WordPress plugins |
| Remote | Plugin runs as a separate service called over the network | Shopify apps and webhooks |

Run time loading is the most flexible and the hardest to get right because the core must handle a plugin appearing or vanishing at any moment.

---

## 5. Keeping Plugins From Hurting the Core

A plugin is code the core team did not write and often did not review. A slow or buggy or malicious plugin can harm the whole system. There are three main levels of isolation.

![Three options where a crash in a same process plugin takes the host down while a crash in a separate process restarts only the plugin and a sandbox stops a plugin that misbehaves](../images/plugin-architecture/isolation.png)

*Three ways to isolate plugin code from the host*

| Level | Used By | Trade Off |
|---|---|---|
| Same process | WordPress and Jenkins and Eclipse | Fast but one bad plugin can crash or slow everything |
| Separate process | VS Code extension host and Terraform providers | Crashes stay contained but calls are slower |
| Sandbox or WebAssembly | Figma plugins and Shopify Functions and Envoy Wasm filters | Safe for untrusted code with strict limits on what it can touch |

VS Code runs extensions in a separate extension host process. A slow extension cannot freeze typing in the editor. Terraform runs each provider as its own process and talks to it over RPC so a provider crash does not corrupt Terraform itself.

### 5.1 More Safety Measures

- **Permissions:** plugins declare what they need such as network access and the user approves. Browser extensions do this in their manifest.
- **Timeouts:** the host stops waiting for a hook after a fixed time such as 2 seconds.
- **Resource limits:** caps on memory and CPU for each plugin.
- **Circuit breaking:** a plugin that fails many times in a row is switched off automatically and the shop owner is told.
- **Review:** marketplaces such as the Chrome Web Store and the WordPress directory review plugins before listing them.

---

## 6. Versioning the Plugin API

The plugin contract is a public API. Once outside developers write plugins against it every change can break them. Treat it with the same care as any public API.

- **Use semantic versions:** a major version change means plugins may break and minor versions only add features.
- **Let plugins declare support:** a manifest field says which core versions the plugin works with. VS Code extensions use an engines field to state it.
- **Add and do not change:** new hooks and new optional fields are safe. Renaming or removing them is not.
- **Deprecate slowly:** warn for at least one or two releases before removing anything and give a migration guide.
- **Keep adapters:** the host can translate old calls into new ones during a transition period.

Big platforms show how painful breaking changes are. Chrome's move from Manifest V2 to Manifest V3 for extensions took several years and many extensions had to be rewritten. The **API Versioning Strategies** topic covers the general techniques.

---

## 7. Plugins in Backend Systems

Plugins are not just for desktop apps. Many backend tools are built around them.

| Tool | What Plugins Add |
|---|---|
| Kafka Connect | Connectors that move data between Kafka and databases or storage |
| Envoy and Kong | Filters for auth and rate limits and logging on every request |
| Terraform | Providers for each cloud and service |
| Grafana | Data sources and panels |
| Elasticsearch | Analyzers and language support |
| PostgreSQL | Extensions such as PostGIS for maps and pg_stat_statements for query stats |
| Jenkins | Build steps and source control support and notifications |

In each case the core team cannot build support for every database or cloud or language. Plugins let others fill the gaps without waiting for the core team.

---

## 8. A Worked Example

Here is the Erode billing product after the move to plugins.

> 💡 **Dry Run**
> 
> - **Before:** 40 feature settings inside the core. Invoice save checked 17 of them. Each release took two weeks of testing across every setting.
> - **After:** the core has five extension points and the 40 features became 14 plugins. An average shop switches on 3 of them.
> - **Invoice save budget:** the core must save an invoice in under 200 ms. Before hooks run inline and the e-way bill check takes about 30 ms.
> - **Slow plugin:** the WhatsApp plugin takes about 300 ms to call the messaging API. It is an after hook so it runs in the background and the shop sees the invoice saved in about 120 ms.
> - **Bad release:** a loyalty plugin update throws errors on every invoice that uses loyalty points. The host catches each error and the invoice still saves. After 10 failures in a row the host switches the plugin off for that shop and alerts the plugin team.
> - **Blast radius:** loyalty is used by 400 of 3,000 shops. Only they lose loyalty points for an hour and nobody loses an invoice.
> - **Releases:** the core now ships once a month after four days of testing. Plugins ship on their own schedule.

| Measure | Features Inside the Core | Core With Plugins |
|---|---|---|
| Testing per core release | Two weeks | Four days |
| Effect of a loyalty bug | Could break invoice saving for everyone | Loyalty off for 400 shops |
| Adding a feature for one region | Change the core and test all shops | Write a new plugin |
| Invoice save time | About 450 ms with inline extras | About 120 ms with background hooks |

---

## 9. Real World Examples

Some of the most widely used software in the world is built this way.

| Product | Core | Plugins |
|---|---|---|
| VS Code | Editor and file handling | Language support and themes and debuggers |
| Chrome and Firefox | Browser engine | Extensions such as ad blockers and password managers |
| WordPress | Posts and pages and users | Around 60,000 free plugins in its directory |
| Eclipse IDE | Small OSGi runtime | Almost every feature including the Java tools |
| Jenkins | Job scheduling | More than 1,800 community plugins |
| Shopify | Store and checkout | Apps and Functions that change discounts and delivery options |
| Linux kernel | Process and memory management | Loadable modules such as device drivers |

---

## 10. Strengths and Limits

Plugins give flexibility at the cost of a carefully designed and frozen contract.

| Strengths | Limits |
|---|---|
| Small and stable core that is easier to test | The plugin API is hard to change once others depend on it |
| Features can be added without touching the core | Plugins that interact with each other cause surprising bugs |
| Each customer runs only what it needs | A bad plugin can still harm the core without isolation |
| Outside developers can extend the product | Performance depends on the slowest hook on the critical path |
| Features ship on their own schedule | Debugging spans code from many authors |

Plugin architecture fits products with a clear core and many optional features that differ by customer or region. It fits poorly when every feature changes the core data model or when there is only one customer with fixed needs.

---

## 11. Comparing With Related Patterns

Several patterns share ideas with plugins.

| Pattern | How It Relates |
|---|---|
| Modular monolith | Modules are all part of the product while plugins are optional and can come from outside |
| Microservices | Services are separate deployments owned by teams while plugins extend one host |
| Hexagonal architecture | Adapters plug into ports much like plugins fill extension points |
| Strategy pattern | The code level version where one of many implementations is chosen at run time |
| Webhooks | A remote form of after hook where the core calls an outside URL |

---

## 12. Designing a Good Plugin API

Most plugin systems succeed or fail on the quality of the API. These guidelines help.

1. **Start with few extension points:** add new ones when real plugins need them.
2. **Name them by business events:** invoice saved is clearer and more stable than function names.
3. **Pass copies of data:** plugins get a copy or a read only view so they cannot change core state by accident.
4. **Offer host services:** logging and settings and storage so plugins do not reach into the core.
5. **Run after hooks in the background:** keep the critical path fast.
6. **Publish a sample plugin and a test kit:** new plugin authors copy what they see.
7. **Version from day one:** put the API version in the manifest before the first outside plugin exists.

---

## 13. Common Mistakes

These mistakes make plugin systems fragile.

- **Exposing internals:** plugins read core tables or private classes and break on every core change.
- **Too many extension points:** every function becomes a hook and the core can no longer change anything.
- **Slow before hooks:** a plugin on the critical path doubles the time of a basic action.
- **No isolation for untrusted code:** one plugin can read secrets or crash the host.
- **Unordered hooks that depend on order:** two plugins change the same value and the result depends on load order.
- **No version checks:** an old plugin loads into a new core and fails in strange ways.

---

## 14. Questions Interviewers Ask

Plugin architecture comes up in designs for editors and e-commerce platforms and API gateways. These answers cover the usual follow ups.

- **What is plugin architecture?** A small core plus optional plugins that connect through extension points defined by the core.
- **What is another name for it?** Microkernel architecture.
- **What is an extension point?** A named place in the core where plugins can add or change behaviour such as a hook or a provider role.
- **How do you stop a plugin from crashing the host?** Run it in a separate process or a sandbox with timeouts and limits.
- **How do you change the plugin API safely?** Version it and add rather than change and deprecate slowly with adapters.
- **Before or after hooks?** Before hooks can block an action and must be fast while after hooks only react and can run in the background.
- **Give real examples.** VS Code and Chrome extensions and WordPress and Jenkins and Terraform providers.

> **Golden Rule**
> 
> Keep the core small and the contract stable. Give plugins a few well named extension points and safe host services and never let one plugin decide the fate of the whole system.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Small core plus optional plugins |
| Other name | Microkernel architecture |
| Extension point | Named place where plugins hook in |
| Hook kinds | Actions and filters and providers and UI slots |
| Manifest | Name and version and hooks and permissions |
| Lifecycle | Discover then validate then load then register then run |
| Isolation | Same process or separate process or sandbox |
| Safety | Permissions and timeouts and limits and auto disable |
| Versioning | Semantic versions and add rather than change |
| Before hook | Can block and must be fast |
| After hook | Reacts and can run in the background |
| Examples | VS Code and Chrome and WordPress and Jenkins |
