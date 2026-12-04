# Topic naming

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-naming

The previous topic settled what a topic should represent. This one settles what you actually type once that decision is made. It sounds like the smaller question and turns out to carry real lasting consequences of its own.

A cluster with three hundred topics named consistently is a pleasure to work in. The same cluster named haphazardly is a genuine daily tax on everyone who touches it. This topic exists to make sure your cluster ends up on the right side of that line.

None of what follows requires any new Kafka feature or command. Every idea here works purely through the plain text names you have already been typing into kafka-topics.sh --create since Module 3.

---

## 1. What Topic Naming Actually Covers

Topic naming is simply the practical craft of choosing the actual text string a topic gets called. What characters are even allowed. How to structure a name so it reads clearly. How to handle environments versions and multiple tenants without the name turning into a mess.

None of this is about what a topic should represent (Topic concept already answered that). This is purely about the label itself and the real day to day consequences of getting that label right or wrong.

---

## 2. What Kafka Actually Allows In A Name

Before any convention or scheme matters it helps to know the hard boundaries Kafka itself enforces since no naming scheme can violate these no matter how sensible it otherwise looks.

![A topic name allowing letters numbers dots underscores and hyphens up to two hundred forty nine characters while disallowing spaces slashes and most other punctuation](../images/kafka-a-to-z-topic-naming/1788867069926-30991106.png)

*These limits rarely feel restrictive in practice but knowing them upfront avoids a rejected create command over something as simple as an accidental space.*

Letters numbers dots underscores and hyphens cover the overwhelming majority of naming needs any team will ever have. Spaces slashes and most other punctuation are simply not accepted. This occasionally surprises someone copying a name in from an unrelated system with its own different naming rules.

The two hundred forty nine character limit is generous enough that no reasonable structured name even a fairly long one ever comes close to it. Hitting this limit is usually itself a sign a name has grown more complicated than it needs to be.

Knowing these boundaries exist mostly matters for the rare edge case such as a script generating topic names programmatically where an unexpected character could otherwise fail silently deep inside an automated pipeline rather than obviously at the moment of creation.

---

## 3. A Structured Naming Scheme

The topic module already introduced the domain dot event convention briefly. Breaking that pattern down into its actual pieces makes it something a whole team can apply consistently rather than something only its original author remembers correctly.

![The name orders.order.created broken into three segments orders as the domain order as the entity and created as the event](../images/kafka-a-to-z-topic-naming/1788867070227-234314083.png)

*Three clear segments answer three separate questions. What business area. What specific thing. And what happened to it.*

The domain segment answers which broad business area this belongs to. The entity segment answers which specific kind of thing within that domain. The event segment answers what actually happened to it. This echoes the events versus commands versus state distinction from the topic concept topic.

Reading a well formed name out loud almost forms a small sentence on its own. orders order created reads naturally as an order was created within the orders domain. That is exactly the kind of self explaining quality worth aiming for.

This structure is not the only valid one. Plenty of successful teams use a two segment version dropping the entity level for simpler domains. What matters far more than the exact structure is that every topic in a cluster follows the same one consistently.

Picking a structure and writing down exactly what belongs in each segment along with a couple of real examples is worth more than debating endlessly over which exact structure is theoretically best. Consistency beats perfection here by a wide margin.

---

## 4. Separating Environments: Prefix Or Separate Cluster

Almost every real organization runs more than one environment. Topic names have to somehow reflect that without confusing a development experiment with genuine production data.

![One shared cluster distinguishing environments through a prefix like dev orders created and prod orders created compared to separate clusters per environment where both simply use the plain name orders created](../images/kafka-a-to-z-topic-naming/1788867070319-349765229.png)

*Both approaches solve the same real problem. They differ in whether that separation lives inside the name itself or entirely outside it.*

Prefixing a name with dev or prod keeps every environment visible inside one shared cluster. This is convenient for small teams but risks a genuinely dangerous mistake: a script accidentally pointed at prod.orders.created instead of dev.orders.created with no cluster level barrier to catch it.

Running entirely separate clusters per environment each using the same plain unprefixed name removes that specific risk since a mistaken connection lands on a different cluster entirely rather than a differently prefixed topic on the same one. Most serious production setups eventually land here.

A small team just starting out reasonably begins with the shared cluster and prefix approach purely for cost and simplicity with a clear intention to graduate to separate clusters once the risk of a cross environment mistake starts to actually matter.

---

## 5. Handling Schema Changes Through Naming

A topic's message shape rarely stays frozen forever. Naming plays a real role in managing that evolution cleanly rather than breaking every existing consumer overnight.

![orders.created.v1 holding the old schema for existing consumers pointing forward to orders.created.v2 holding the new schema for migrated consumers](../images/kafka-a-to-z-topic-naming/1788867070380-924582548.png)

*A version suffix turns a breaking schema change into a managed migration with two topics running side by side rather than one topic quietly breaking every consumer at once.*

Appending a version number lets an incompatible schema change ship as an entirely new topic rather than silently altering the old one. This gives every existing consumer time to migrate deliberately rather than breaking without warning the moment a producer changes format.

Once every consumer has genuinely finished migrating to the new version the old one becomes a real candidate for the delete topic process covered in Module 3. This closes out that specific migration cleanly rather than leaving an abandoned version sitting around indefinitely.

> **Not every schema change actually needs a new topic**
> 
> A genuinely backward compatible change such as adding an optional new field existing consumers can safely ignore does not need a version bump at all. Reserve this pattern specifically for breaking changes or version suffixes multiply far faster than the actual number of real breaking changes ever justifies.

---

## 6. Naming In A Multi Tenant System

A system serving several separate customers or business units faces one more naming decision entirely its own: whether tenant identity belongs in the topic name or inside the message itself.

![One topic per tenant named acme-corp orders created compared to one shared topic where the tenant id lives inside each message instead](../images/kafka-a-to-z-topic-naming/1788867070438-221095628.png)

*Both patterns work. One trades more topics for stronger per tenant isolation. The other trades a shared topic for simpler topic management at scale.*

One topic per tenant gives the strongest isolation. It lets per tenant access control and even per tenant retention be enforced directly at the topic level at the real cost of topic count multiplying by however many tenants a system serves.

A shared topic carrying a tenant identifier field inside every message keeps topic count manageable regardless of tenant count at the cost of needing every consumer to filter by tenant itself rather than relying on topic level separation to do that job automatically.

Using the tenant identifier as the message key on a shared topic is a natural middle ground. It gives each tenant's events strict ordering within their own partition through the exact same hashing behavior the partition topic already described.

---

## 7. Casing Conventions: Dots Underscores Or Hyphens

Beyond the domain dot event structure itself teams still have to pick a consistent casing style. The earlier dot versus underscore metric collision warning from the topic module deserves one more mention here in its proper naming context.

Lowercase with hyphens between words inside each segment such as orders.order-created rather than orders.OrderCreated tends to read cleanly and avoids any ambiguity about case sensitivity that could otherwise trip someone up when typing a name from memory.

Topic names are case sensitive. This means orders.created and Orders.Created would technically be two completely different topics if both were accidentally created. Committing firmly to lowercase everywhere removes this entire category of confusion before it can ever happen.

---

## 8. Writing Down A Naming Convention Before You Need One

A convention that lives only in one senior engineer's head is not really a convention at all. It survives exactly as long as that person keeps reviewing every single topic creation personally.

A short written document naming the exact segment structure the environment handling approach and the casing style a team has agreed on turns tribal knowledge into something any new engineer can actually follow correctly on their very first attempt.

This document does not need to be long or formal. A single page with two or three concrete examples of well named topics is often more useful in practice than a lengthy specification nobody actually reads before creating their first topic.

---

## 9. Enforcing A Convention In Practice

Writing a convention down is necessary and not sufficient on its own. Real enforcement is what keeps a cluster's naming actually consistent months and years later.

The disabled auto creation setting from the topic module already removes one common source of inconsistent accidental names. Combining that with a lightweight review step or an automated check in whatever infrastructure as code pipeline creates topics closes the loop the rest of the way.

A simple automated check validating a proposed name against the team's agreed pattern before a create command is even allowed to run catches most violations far earlier and far more reliably than a human reviewer ever consistently would on their own.

---

## 10. A Worked Example Across A Growing Organization

Watching one naming convention actually survive real organizational growth rather than only reading it as an abstract rule shows why the earlier advice about writing it down matters as much as it does.

A five person startup starts simply naming topics orders.created and payments.processed with no environment or version handling at all since one small team and one shared cluster make that unnecessary overhead for now.

This starting point already follows the domain dot event structure from earlier in this topic even without needing environment or version handling yet. It shows how the core structure stays useful at any scale.

A year later with separate staging and production clusters and thirty engineers across four teams the same convention still works unchanged for the domain and event segments. Only the environment question needed solving. Separate clusters meant the topic names themselves never had to change at all.

That single detail is worth sitting with. Choosing separate clusters over environment prefixes back at the beginning is exactly what let the growing company avoid ever having to touch a single existing topic name.

Two years in a breaking change to the order event's shape finally arrives. The version suffix pattern gets applied for the first time creating orders.created.v2 alongside the untouched original. This lets four teams migrate at their own pace instead of coordinating one risky simultaneous cutover.

Notice that this version suffix pattern had been agreed on in the original written convention from year one even though nobody actually needed it until year two. Having the pattern ready in advance turned a stressful unplanned decision into a calm already rehearsed one.

Nothing about the original domain dot event decision from year one ever needed revisiting. The convention scaled because it was designed with room to add environment and version handling later rather than needing to guess every future requirement upfront.

This is the real practical payoff a good naming convention delivers. Not perfection on day one but a foundation stable enough that later genuinely new requirements can be layered on top without ever forcing a painful rename of everything that already exists.

---

## 11. Naming Internal Tooling And Dead Letter Topics

Beyond ordinary business topics a real system accumulates its own supporting topics. Giving those a clear consistent pattern too avoids a second quieter kind of naming inconsistency.

A dead letter topic covered in the consumer topic benefits from a predictable suffix such as orders.created.dlq. This makes it immediately obvious at a glance which topic is the real data stream and which one exists purely to catch its failures.

Seeing this suffix appear consistently across every dead letter topic on a cluster also makes it trivial to build the kind of periodic review the consumer topic recommended simply by filtering the topic list for that one shared pattern.

Reserving a clear consistent pattern for this kind of supporting topic separate from the main naming scheme's domain and event segments keeps a topic list scannable even as these secondary topics accumulate alongside the primary ones.

The same idea extends to any other internal tooling topic a team's own infrastructure relies on such as a topic used purely to trigger a scheduled job. Marking these clearly as infrastructure rather than business data avoids anyone mistaking one for real customer facing data.

---

## 12. Common Naming Mistakes

- Mixing dots and underscores inconsistently across different topics on the same cluster
- Choosing a naming scheme with no written record anywhere a new team member can actually find it
- Bumping a version suffix for a change that was genuinely backward compatible and never needed one
- Deciding environment separation through naming alone on a cluster where a real mistake could reach production

Every one of these compounds slowly rather than causing an immediate obvious failure. That is exactly what makes them easy to overlook until a cluster already has hundreds of inconsistently named topics to untangle.

Catching any one of these early while a cluster still has only a handful of topics costs almost nothing. Catching the same mistake after a hundred more topics have already copied the same bad pattern costs considerably more.

---

## 13. Quick Answers To The First Questions

#### 1. Can a topic name be changed after other things reference it like a naming scheme change

No. This is exactly what the topic module already established. Renaming still requires the create migrate delete workaround which is precisely why settling on a scheme before creating many topics matters so much.

#### 2. Should internal topics follow the same naming convention as regular topics

No. Kafka's own internal topics use their reserved double underscore prefix and exist outside any team's naming scheme entirely. This is exactly as covered back in the topic module.

#### 3. Is there a standard universally correct naming convention every team should use

No single scheme is objectively correct for everyone. What matters far more than which specific scheme a team picks is that they pick one deliberately and apply it consistently across every topic they create.

#### 4. Does a longer more descriptive name have any real downside

Not technically given how generous the character limit is though an unnecessarily long name still costs a little typing and reading effort every single time someone works with it. Clear and reasonably concise tends to beat exhaustively descriptive.

#### 5. Can different teams within the same company use different naming conventions

Technically yes though it defeats much of the benefit a shared convention provides once topics inevitably cross team boundaries. A single company wide convention even an imperfect one usually beats several competing good ones.

#### 6. Should a topic name ever include the data format it carries such as json or avro

Generally no. That information belongs in schema registry metadata or documentation rather than the name itself since a topic's serialization format is more likely to change over time than its underlying business meaning.

#### 7. How should a naming convention handle abbreviations

Consistently or not at all. A team that abbreviates order as ord in some topics and spells it out fully in others recreates exactly the inconsistency a naming convention exists to prevent in the first place.

#### 8. Is it worth renaming a large batch of already inconsistently named legacy topics at once

Rarely given how costly the create migrate delete workaround is per topic. A more realistic approach applies the new convention going forward and only migrates a legacy name when that specific topic needs deeper changes anyway.

#### 9. Does a naming convention need to be identical across every Kafka cluster an organization runs

Ideally yes for anything shared or compared across clusters such as the environment pattern from earlier in this topic. Clusters serving genuinely unrelated purposes have more room to diverge without causing real confusion.

---

**Key Takeaways**

- Kafka allows letters numbers dots underscores and hyphens up to two hundred forty nine characters. These hard limits rarely constrain a sensible naming scheme in practice.
- A domain entity event structure gives every topic name a consistent predictable shape that any team member can follow and not just whoever invented the convention.
- Environment separation can live inside a name as a prefix or entirely outside it through separate clusters. Separate clusters remove a real class of accidental cross environment mistakes.
- A version suffix manages a genuinely breaking schema change cleanly and lets old and new consumers coexist during a migration. It should not be reached for on every backward compatible change.
- Multi tenant naming trades topic count against isolation strength by choosing between one topic per tenant and a shared topic carrying a tenant identifier field.
- A naming convention only survives if it is written down and lightly enforced. One that lives only in someone's memory quietly erodes the moment that person stops personally reviewing every new topic.
- A good convention scales by leaving room for environment and version handling to be added later without ever touching the original domain and event structure. That is exactly what a growing organization actually needs over time.
- Supporting topics like dead letter queues deserve their own consistent predictable suffix pattern kept clearly distinct from the main naming scheme used for real business topics.

