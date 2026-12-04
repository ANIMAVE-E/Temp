# Topic creation

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-creation

Module 3 taught you to type kafka-topics.sh --create and watch a topic appear. That is genuinely how it works. It is also only one of several real paths a topic takes into existence inside a mature organization.

This topic looks at the other paths why a team eventually outgrows typing commands by hand and what changes and what stays exactly the same no matter which path a topic actually took to get created.

None of the mechanics from Module 3 get replaced here. They get wrapped automated and reviewed. That is a genuinely different thing from being reinvented.

---

## 1. What Topic Creation Means At This Level

Topic creation here does not mean the kafka-topics.sh --create command itself. Module 3 already covered that mechanic in full. It means the bigger real world question of who or what actually triggers a topic to be created inside a genuine organization and how much process wraps around that decision.

In plain terms this topic is a tour of the different real pathways a topic gets born through: a person typing a command application code creating one for itself a file under version control or a reviewed request going through a platform team.

---

## 2. Four Ways A Topic Actually Comes Into Existence

Every pathway ultimately runs through the exact same controller mechanism covered back in the controller topic. What differs is who or what actually triggers that mechanism and how much process surrounds the decision.

![A new topic needed branching into four paths: kafka-topics.sh run by one person an admin client API called from application code infrastructure as code declared in a file and applied by a pipeline and a self service request reviewed and approved first](../images/kafka-a-to-z-topic-creation/1788867525560-173297660.png)

*Four genuinely different pathways all converging on the same controller driven creation process underneath.*

The CLI path from Module 3 remains completely valid and is exactly right for local development quick experiments and small teams. The other three paths exist to solve problems that only show up once a topic's creation needs real coordination across more than one person.

Nothing here suggests the CLI approach was wrong or a stepping stone to be abandoned. It genuinely remains the right tool for a large share of real everyday situations even inside an organization that also uses the other three pathways elsewhere.

---

## 3. Creating A Topic From Application Code

The CLI topic already noted that kafka-topics.sh is a thin wrapper around Kafka's own admin client library. Application code can call that exact same library directly skipping the terminal entirely.

![Application code calling AdminClient createTopics which runs through the same controller path kafka-topics.sh already uses resulting in a topic created with no terminal involved](../images/kafka-a-to-z-topic-creation/1788867525916-209111612.png)

*Nothing about the underlying mechanism changes. Only the interface calling it changes from a person typing to a program executing.*

A common real pattern has an application check for its required topics at startup and create any that are missing. This lets a service be genuinely self contained without a human needing to run a setup command before it can run for the first time.

This is genuinely convenient during early development. It lets a fresh local environment stand itself up completely without anyone remembering a separate manual setup step before running the application for the first time.

> **Letting applications create topics on startup has real downsides at scale**
> 
> This pattern is convenient for a single service or a small team and becomes risky once many services all follow it independently. A typo in one service's startup code can create an unwanted topic exactly the way accidental auto creation does just triggered by application code instead of a careless producer. Most organizations that grow past a handful of services move this responsibility out of individual application startup code and into one of the more governed pathways covered later in this topic.

---

## 4. Declaring Topics As Infrastructure As Code

Rather than any person or program deciding to create a topic in the moment this approach treats a topic's existence and configuration as a fact declared in a file. It is the exact same philosophy already familiar from managing servers or cloud resources this way.

![A topic defined in a YAML file with partitions replication and config committed to git and reviewed in a pull request then applied to the cluster automatically by a CI CD pipeline](../images/kafka-a-to-z-topic-creation/1788867525977-558078955.png)

*The topic's true definition lives in a file under version control. The actual cluster state simply catches up to match whatever that file says.*

A file listing a topic's name partitions replication factor and configuration overrides gets reviewed through an ordinary pull request exactly like a code change. It is then applied automatically by a pipeline once approved giving every topic decision the same review history and rollback ability as any other code change.

This directly answers the earlier note in this series about undocumented per topic overrides being a trap. A file under version control is documentation and enforcement in one place impossible to quietly forget the way a one off terminal command can be.

A team adopting this pattern quickly finds their entire topic layout becomes searchable and diffable the same way any other codebase already is. This is a genuinely valuable side effect beyond just automating the creation step itself.

---

## 5. Imperative Versus Declarative Creation

Underneath these different pathways sits one real technical distinction worth understanding clearly since it explains why infrastructure as code tooling behaves so differently from a plain create command.

![Imperative create failing if the topic already exists compared to declarative ensure bringing the topic to match the desired state and being safe to run again and again](../images/kafka-a-to-z-topic-creation/1788867526038-245575967.png)

*An imperative command tells Kafka to do one specific action right now. A declarative tool instead tells Kafka to be in a specific state however many actions that requires.*

kafka-topics.sh --create is imperative. It attempts one specific action and fails with the TopicExistsException from Module 3 if that exact action cannot be carried out regardless of whether the topic already matches what you actually wanted.

A declarative tool instead compares a topic's current state against its desired state described in a file and applies whatever changes are needed to close that gap. That could mean creating it fresh adjusting its partition count or doing nothing at all if it already matches.

This declarative approach is genuinely safer to run repeatedly and automatically since running it again when nothing has actually changed simply confirms everything already matches rather than failing loudly the way a second imperative create command would.

This is exactly why infrastructure as code pipelines from the previous section can safely run on every single change to the shared repository even changes unrelated to that specific topic without ever needing special logic to skip topics that already exist correctly.

---

## 6. Self Service Creation With Governance

A large organization with many teams often lands on a middle ground between fully open self service and a single overworked platform team creating every topic by hand.

![An engineer requesting a topic with name partitions and owner a platform team reviewing naming and sizing and the request being approved and created through the standard pipeline](../images/kafka-a-to-z-topic-creation/1788867526099-948783786.png)

*This pathway trades a little speed for real review catching naming and sizing problems before a topic exists rather than cleaning them up afterward.*

A lightweight request naming the proposed topic its expected partition count and its owning team routed through a brief review before actually being created catches exactly the kind of naming and sizing mistakes covered in the topic naming and topic concept topics before they ever become real hard to undo decisions.

This pathway usually still ends by triggering the exact same infrastructure as code pipeline from earlier in this topic. That means governance and automation are not competing approaches. Governance decides what should exist. Automation is what actually creates it.

This is a good pattern to recognize generally. Governance answers a human judgment based question. Automation answers a mechanical repeatable one. Keeping those two responsibilities distinct rather than conflating them tends to produce a system that stays both safe and fast.

---

## 7. Why Most Real Organizations Land On Infrastructure As Code

Watching a team grow past its first handful of topics almost always leads to the same eventual conclusion. A plain terminal command scales poorly the moment more than one or two people are creating topics regularly.

Infrastructure as code gives every topic decision a reviewable history exactly like any other code change a natural place to enforce the naming convention from the previous topic automatically and a declarative safety net against the exact kind of accidental duplicate creation attempt covered in Module 3.

None of this replaces understanding what Module 3 already taught. It simply automates and governs the exact same underlying create operation rather than introducing any genuinely new Kafka concept of its own.

---

## 8. Handling Topic Creation In Automated Tests

A test suite that needs real topics to exist faces its own small version of this same question and the answer here usually differs from whatever pathway production topics actually use.

Most test suites reach for the imperative admin client approach directly creating short lived topics with random or test specific names right before a test runs and deleting them immediately afterward. This favors speed and simplicity over the governance that production topics genuinely need.

This is a perfectly reasonable inconsistency rather than a contradiction. A test topic exists for minutes and is never a real shared contract so none of the reasons for governance or infrastructure as code actually apply to it.

Matching a topic's creation pathway to its actual lifespan and audience rather than applying one uniform process to every topic regardless of purpose is really the single unifying principle running through this entire topic.

---

## 9. What Stays The Same No Matter Which Pathway You Choose

Underneath every one of these four pathways sits the exact same controller driven creation process covered in the controller and cluster topics. None of them invent new Kafka behavior.

The same replica assignment logic the same partition and replication factor decisions and the same describe command from Module 3 for confirming the result all apply identically regardless of whether a human typed a command a program called an API or a pipeline applied a file.

This consistency is genuinely reassuring. Everything learned across Module 2 and Module 3 about how a topic actually behaves once created applies fully no matter which of these four pathways ultimately brought it into existence.

---

## 10. Choosing The Right Pathway For Your Team's Size

A solo developer or a small team learning Kafka has no real need for anything beyond the plain CLI command from Module 3. Adding governance or infrastructure as code before there is a real coordination problem to solve is pure overhead.

A growing team crossing roughly a handful of engineers regularly creating topics is usually the right moment to introduce infrastructure as code. Formal governance on top of that tends to make sense once topic creation crosses team boundaries often enough that naming and sizing mistakes start actually happening in practice.

Adding process ahead of an actual need it solves is its own quiet cost. It slows down legitimate work for the sake of a problem that has not shown up yet. Matching the pathway to genuine current pain rather than imagined future scale tends to serve a team better.

---

## 11. A Worked Example Tying The Pathways Together

Following one topic's actual journey through several of these pathways over time shows how a real organization ends up using more than one of them each at the moment it genuinely fits.

A developer spins up a personal topic with the plain CLI command to experiment with a new feature idea locally exactly the Module 3 workflow since nobody else needs to know or care about this early exploration yet.

Once the feature is ready to ship that same topic definition gets written into the team's infrastructure as code repository reviewed by a teammate through a pull request and applied to the shared staging cluster through the pipeline. This gives it the review history a real shared topic deserves.

When the feature is ready for production and another team wants to consume from it too the request goes through the lightweight governance review confirming the naming convention and partition count are sound before it is finally applied to the production cluster through that same infrastructure as code pipeline.

Nowhere in this journey did the underlying Kafka mechanism change. Only the amount of process surrounding the decision grew matching exactly how much coordination that topic genuinely needed at each stage of its life.

This progression is worth internalizing as the natural default rather than something to plan out formally in advance. Most topics genuinely earn their way through these stages one at a time rather than starting life already fully governed.

---

## 12. Migrating From Manual Creation To Infrastructure As Code

A team that already has dozens of manually created topics rarely wants to recreate all of them from scratch just to adopt infrastructure as code. A real migration path exists for exactly this situation.

Most infrastructure as code tooling for Kafka supports an import step that reads a cluster's existing topics and generates matching definition files automatically. This lets a team capture its current real state as the new declarative source of truth rather than guessing it from memory.

Reviewing that generated import against the describe command output from Module 3 is a sensible sanity check confirming the imported definition genuinely matches what the cluster is actually running before treating it as authoritative.

> **Import first then change never the other way around**
> 
> Attempting to write infrastructure as code definitions from scratch based on assumptions about what already exists rather than importing real current state first is a common way to accidentally trigger unwanted changes the very first time the new pipeline runs. Always start from an accurate import of what genuinely exists before making any deliberate change through the new pathway.

---

## 13. Common Topic Creation Mistakes

- Letting many independent services create topics from their own startup code with no shared coordination
- Treating infrastructure as code and manual CLI creation as competing rather than complementary and mixing them inconsistently
- Adding heavy governance long before a team is actually large enough to need it
- Never actually documenting which pathway is the team's real source of truth for topic creation

Every one of these traces back to the same root cause. Choosing a pathway without genuinely matching it to the team's current size and real coordination needs.

---

## 14. Quick Answers To The First Questions

#### 1. Can infrastructure as code and manual CLI creation coexist on the same cluster

Technically yes though mixing them without a clear rule for which topics use which pathway tends to create exactly the kind of confusion and drift this topic has been trying to help you avoid.

#### 2. Does using infrastructure as code remove the need for the topic naming convention

No. If anything it makes enforcing that convention easier since a validation check can be built directly into the pipeline that applies topic definitions rather than relying purely on human discipline.

#### 3. Is the declarative approach always strictly better than the imperative one

Not universally. Declarative tooling adds real setup complexity that a quick local experiment or a short lived test topic genuinely does not need. Imperative creation remains the right simpler choice for exactly those cases.

#### 4. Who typically owns the infrastructure as code repository defining a company's topics

Commonly a platform or infrastructure team maintains the tooling and pipeline itself while individual application teams contribute and review the actual topic definitions relevant to their own domain.

#### 5. Does self service governance mean every topic creation request gets rejected initially

No. In a healthy setup most requests are approved quickly since the review mostly exists to catch the small minority of genuine naming or sizing problems and not to obstruct routine well formed requests.

#### 6. Can infrastructure as code also handle deleting a topic and not just creating one

Yes generally by removing that topic's definition from the source file. The pipeline then detects it is no longer desired and carries out the same deletion process covered in Module 3 with the exact same permanence and caution that topic already emphasized.

#### 7. Does adopting infrastructure as code require every engineer to learn a new tool

Only whoever authors topic definitions needs real familiarity with the tooling itself. Everyone else can simply review a plain readable file in a pull request without needing to run the tool directly.

#### 8. What happens if someone manually changes a topic that infrastructure as code also manages

The next pipeline run typically detects that drift and reverts the topic back to whatever the declared file says. That is exactly the declarative reconciliation behavior this topic described and is precisely why manual changes to a managed topic are generally discouraged.

#### 9. Is there a risk in importing existing topics into infrastructure as code for the first time

The main risk is importing an inaccurate snapshot and then having the tool try to correct real topics toward a wrong desired state. Carefully reviewing the generated import before applying anything is the safeguard against this.

---

**Key Takeaways**

- A topic can come into existence through the CLI through application code calling the admin client directly through infrastructure as code or through a governed self service request. All four ultimately trigger the exact same controller driven process.
- Application code creating topics at its own startup is convenient for one service and risky once many independent services all do it without coordination.
- Infrastructure as code treats a topic's definition as a reviewable version controlled fact rather than a one off command closing the exact undocumented override gap the topic module warned about.
- Imperative creation fails if a topic already exists. Declarative creation instead reconciles current state toward a desired state and is safe to run repeatedly.
- Governance and automation are not competing approaches. Governance decides what should exist. Automation usually infrastructure as code is what actually creates it.
- The right pathway matches team size. A solo learner needs nothing beyond the plain CLI. A growing team benefits from infrastructure as code. Formal governance earns its place once cross team topic creation genuinely needs it.
- A team migrating existing manually created topics to infrastructure as code should import current real state first rather than guessing avoiding an unwanted correction the first time the new pipeline runs.
- A single topic can reasonably pass through several pathways over its life starting with a quick local CLI experiment and graduating to a governed version controlled definition once it genuinely becomes a shared production concern.

