# Custom partitioner

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-custom-partitioner

Default partitioner explained the built in algorithm in detail. Partitioning strategy introduced geographic isolation and priority separation as patterns that need something beyond a plain hash. This topic is where those patterns actually get built by implementing a custom partitioner.

Writing one is not complicated mechanically. Kafka's producer client defines a small well specified interface and the challenge is almost always in the business logic decided inside it and not in the plumbing needed to plug that logic into the producer.

---

## 1. What A Custom Partitioner Actually Is

A custom partitioner is simply your own routing logic swapped in for the built in one covered in the previous topic. Same job (decide which partition a message lands on) just with rules you write yourself.

Kafka never requires one. It is purely opt in and most topics never need it at all.

In plain terms this topic teaches you to build the very thing partitioning strategy said you need whenever plain key based hashing cannot express the rule your business actually requires.

---

## 2. The Partitioner Interface

Every partitioner (custom or default) implements the same small interface with three methods each serving a distinct role in the partitioner's lifecycle.

![The Partitioner interface's three methods: configure running once at startup partition running once per message and close running at producer shutdown](../images/kafka-a-to-z-custom-partitioner/1789106087595-140619943.png)

*Only one of these three methods (partition) actually runs on the hot path for every message. The other two exist purely for setup and cleanup.*

configure runs exactly once when the producer first creates its partitioner instance and receives the full producer configuration map. That is where a custom partitioner reads any settings it needs such as which partitions to reserve for which region.

partition runs once for every single message a producer sends receiving the topic name the key and its serialized bytes the value and its serialized bytes and a Cluster object describing the topic's current partition count and broker layout. This is where the actual routing decision gets made and returned as a partition number.

close runs once when the producer shuts down giving a custom partitioner a chance to release any resources it opened during configure such as a network connection or a background thread though many custom partitioners need no real cleanup here at all.

It is worth noting that a single partitioner instance is shared across every message a producer sends during its entire lifetime. Any state the partition method reads should therefore either be set once during configure or be safe to access repeatedly from whatever threading model the producer client uses.

This shared instance model is also why configure exists separately from partition in the first place. Expensive setup work like loading a region to partition range mapping from configuration belongs in configure precisely so it runs once rather than being repeated wastefully on every single message.

---

## 3. Implementing A Geographic Partitioner

Bringing the geographic isolation pattern from partitioning strategy to life shows what a real partition method actually looks like in practice.

![A message carrying a region field checked inside a custom partition method routing us-east traffic to one reserved partition range and eu-west traffic to another](../images/kafka-a-to-z-custom-partitioner/1789106087920-949592453.png)

*The actual routing decision is a simple conditional check against a field extracted from the message then a computed offset within that region's reserved range.*

A concrete implementation extracts the region from either the key or a header on the message looks up that region's reserved partition range from configuration loaded during configure then applies ordinary hashing on some other field (like customer id) but only within that narrower reserved range rather than across the full partition count.

This two step approach (first narrow to a range by region then hash within that range by a second field) is exactly how a custom partitioner combines multiple concerns (geographic isolation and even distribution) that no single built in strategy handles together on its own.

Extracting the region from a header rather than the key itself is often the cleaner design since it keeps the key free to serve its usual ordering purpose (per customer for example) while the header carries routing specific information that a consumer can simply ignore if it does not care about region at all.

This separation mirrors the same key versus value independence the default partitioner topic already described just extended one step further to distinguish routing metadata from both the key's ordering role and the value's actual business data.

> **Always fall back to a sane default for an unrecognized region**
> 
> A custom partitioner should always define what happens if a message arrives with a region value it does not recognize rather than throwing an exception or silently defaulting to partition zero. A clearly defined fallback range even one shared by every unrecognized region keeps the producer working correctly while surfacing the unexpected value for investigation separately.

---

## 4. Handling Null Keys And Missing Data Gracefully

A custom partitioner takes on a responsibility the default partitioner already handles invisibly: deciding what to do with a null key or missing routing field. Getting this wrong is one of the most common ways a custom partitioner breaks in production.

A partition method that assumes a key is always present and calls a method directly on it without checking for null first will throw an exception the very first time an unkeyed message actually arrives which can crash or block the entire producer depending on how that exception propagates.

The safe pattern checks explicitly for a null or missing key at the very start of the partition method and falls back to a reasonable default behavior often reusing the same sticky partitioning logic the default partitioner already implements for exactly this case rather than reinventing that fallback from scratch.

The same discipline applies to any other field a custom partitioner reads: a header a nested field inside a deserialized value or metadata from the Cluster object. Any of these can be missing or malformed in ways that a quick prototype implementation might never have been tested against.

Writing this defensive handling once and early is far cheaper than discovering the gap later through a production incident especially since a partitioner failure often manifests as a producer wide outage rather than a contained easily isolated problem.

---

## 5. Testing A Custom Partitioner Before It Ever Touches Real Traffic

Because the partition method is just a plain function taking well defined inputs and returning a partition number it can be tested directly and thoroughly without needing a real running producer or broker at all.

![Sample messages fed directly into the partition method without a real producer then the actual resulting partition assignments compared against the expected ranges](../images/kafka-a-to-z-custom-partitioner/1789106088029-502812781.png)

*A custom partitioner is ordinary deterministic code. It deserves the same direct unit testing any other piece of business logic would get.*

A solid test suite for a custom partitioner covers the normal case (a handful of representative keys landing in their expected ranges) the edge cases (a null key and an unrecognized region value) and a distribution check confirming that within a given region's reserved range traffic still spreads reasonably evenly rather than clustering unexpectedly.

This kind of testing directly extends the distribution testing habit the partition key topic already recommended just applied against custom logic instead of the built in hash function and it is worth treating with the same seriousness given how much a mistake here can affect a topic's entire traffic pattern.

A useful addition beyond unit tests is a small integration test running the actual partitioner against a real disposable test topic confirming the end to end behavior matches expectations once serialization and the real Cluster metadata are involved and not just the isolated method logic in a pure unit test.

Keeping this test suite in the same code repository as the partitioner itself updated whenever the routing logic changes ensures a future change to the fallback behavior or reserved ranges gets the same scrutiny the original implementation received rather than being pushed through without equivalent verification.

---

## 6. Rolling Out A Custom Partitioner Change Safely

Switching a topic's producers from the default partitioner to a new custom one is a genuine behavior change worth rolling out carefully rather than deploying everywhere at once.

![A custom partitioner deployed to a single producer instance first its real distribution monitored then rolled out to the remaining producer instances only once confirmed healthy](../images/kafka-a-to-z-custom-partitioner/1789106088094-448449255.png)

*Watching real traffic through one instance first catches a problem while its blast radius is still small.*

Deploying to a single producer instance first while the rest keep running the previous partitioner gives a real world sample of the new logic's behavior under actual production traffic without yet committing every producer to a change that has not been proven correct outside of testing.

This staged rollout does mean temporarily that different producer instances for the same topic are making different partitioning decisions which is worth accepting deliberately for a short monitored window rather than treating it as an alarming inconsistency as long as no strict ordering guarantee is depended on during that exact window.

Once the canary instance's real distribution matches expectations rolling the change out to every remaining producer instance completes the transition and monitoring the topic's overall partition distribution for a period afterward confirms the full rollout behaved the way the canary predicted.

Having a quick rollback plan ready before starting this rollout (simply reverting partitioner.class back to its previous value on any producer instance showing unexpected behavior) keeps the actual risk of this change small even though the change itself touches every message a producer sends.

This same staged approach applies just as well to updating an existing custom partitioner's logic and not just introducing one for the first time since a logic change carries the same kind of risk a brand new partitioner does and deserves the same canary first treatment.

---

## 7. Common Custom Partitioner Pitfalls

A handful of mistakes account for the overwhelming majority of problems a custom partitioner actually causes in production and each one is avoidable with a small amount of deliberate care.

![An unhandled null key causing a producer crash random routing logic breaking the ordering guarantee and slow logic inside the partition method dragging down produce throughput](../images/kafka-a-to-z-custom-partitioner/1789106088164-862587354.png)

*Every one of these is a design mistake in the partition method itself and not a limitation of the interface Kafka provides.*

Using genuine randomness inside a partition method rather than a deterministic rule based on the message's own content silently breaks every downstream assumption about a key consistently landing on the same partition. This is exactly the guarantee the partition key topic spent its entire discussion explaining.

Putting slow logic inside the partition method (a network call or an expensive computation) directly slows down every single produce call since this method runs synchronously on the producer's hot path for every message sent unlike configure and close which only run once.

Never defining a fallback for input that does not match any expected case is a subtler version of the null key mistake and it tends to surface much later once some new upstream system starts sending a field value nobody anticipated when the partitioner was first written.

A partitioner that logs an unexpected case while still falling back safely rather than either crashing or silently misrouting gives a team visibility into these situations as they happen instead of discovering them only once a downstream consumer notices something looks wrong.

- Not handling a null key and causing an exception the first time an unkeyed message actually arrives
- Using randomness instead of deterministic logic and breaking the routing consistency consumers rely on
- Running expensive or blocking operations inside partition and slowing down every single produce call
- Never defining a clear fallback for input that does not match any expected case
- Deploying to every producer instance at once instead of validating behavior on a single canary first

---

## 8. Reusing The Default Partitioner's Logic Instead Of Reimplementing It

A custom partitioner rarely needs to reimplement hashing from scratch since most client libraries expose the default partitioner's own logic as a reusable utility that a custom implementation can simply call into for the parts it does not need to change.

This matters most for the fallback cases discussed earlier: an unrecognized region or a routine non urgent message. Delegating those cases to the exact same murmur2 based logic the default partitioner already uses keeps that behavior consistent and battle tested rather than introducing a second custom hashing implementation that could subtly diverge from it.

A custom partitioner built this way ends up being a thin layer of business specific routing logic sitting on top of the default partitioner only diverging from it for the specific cases the business actually cares about which keeps the amount of genuinely new logic small and easier to review and test thoroughly.

This thin layer approach also makes a future review much faster. A reviewer only has to check the small amount of custom logic since the fallback path is already known trusted Kafka code nobody needs to re-audit.

---

## 9. Documenting A Custom Partitioner As Part Of A Topic's Contract

Partition key already argued that key choice deserves documentation as part of a topic's contract. A custom partitioner deserves exactly the same treatment (arguably more) since its logic is genuinely code rather than a documented convention a reader could infer from field names alone.

A short written description covering which cases the custom logic handles specially what fallback applies otherwise and why this partitioner exists instead of the default gives a future engineer everything needed to understand a topic's actual partitioning behavior without having to read and reverse engineer the partitioner's source code directly.

Versioning matters here too. If a custom partitioner's logic ever changes in a way that affects which partition existing keys land on that change deserves the same rollout care described earlier and the same kind of advance notice to consumers that the topic retention topic recommended for a meaningful retention reduction.

---

## 10. A Worked Example Implementing Priority Partitioning

Bringing the priority partitioning pattern from partitioning strategy to life a team reserves partitions zero and one out of twelve total for urgent messages with the remaining ten partitions handling everything routine.

The custom partition method checks a priority header on each message. If it reads urgent the method hashes the key across just the two reserved partitions using the same murmur2 approach the default partitioner uses keeping urgent traffic itself evenly split rather than dumping everything onto just one partition.

If the header reads anything else or is missing entirely the method falls back to hashing across the remaining ten partitions using ordinary key based routing meaning routine traffic behaves almost identically to how it would under the default partitioner just confined to a slightly smaller partition range.

On the consumer side a dedicated consumer subscribing with manual partition assignment to just partitions zero and one gets a stream of nothing but urgent messages exactly the outcome partitioning strategy described as the whole point of this pattern.

The team documents this arrangement explicitly including exactly which two partitions are reserved and why so a future engineer increasing the topic's total partition count knows to preserve that same reserved range rather than accidentally reshuffling which partitions carry urgent traffic.

This last detail matters more than it might first appear. Module 4's Topic partitions topic already explained that partition count can only increase and never decrease and any custom partitioner logic tied to specific partition numbers needs to be re-examined whenever that count actually changes.

A team that plans ahead for this reserves a comfortable buffer beyond twelve partitions from the start rather than sizing exactly to today's need. That way a future partition count increase can extend the routine range without ever having to touch the two reserved priority partitions at all.

This small piece of foresight turns what could later be a delicate coordinated change into a change that only ever touches one side of the partitioner's logic. The priority side stays untouched while the routine side simply grows.

---

## 11. Quick Answers To The First Questions

#### 1. Does a custom partitioner need to handle every possible edge case perfectly from day one

It needs to handle every case it will realistically encounter in production without crashing or behaving unpredictably which the testing section's edge case coverage is specifically meant to surface before deployment even if the business logic itself evolves further over time.

#### 2. Can a custom partitioner call out to an external service to make its routing decision

Technically yes but this is strongly discouraged given how directly it affects produce throughput. Any external dependency needed for routing logic should be resolved during configure and cached and not called fresh on every single partition method invocation.

#### 3. Does switching to a custom partitioner require recreating the topic

No. A custom partitioner is entirely a producer side configuration change. The topic itself its partitions and its existing data are completely unaffected by which partitioner a producer chooses to use.

#### 4. Should a custom partitioner ever throw an exception intentionally

Only for a genuinely unrecoverable configuration error caught during configure such as a required setting being missing entirely. The partition method itself should almost never throw since a defined fallback is nearly always preferable to letting an exception propagate and potentially disrupt the producer.

#### 5. Is it possible to combine a custom partitioner's logic with the default one for some messages

Yes and this is a common and reasonable pattern exactly as the priority partitioning example showed where the custom logic handles a specific subset of messages and falls back to logic equivalent to the default partitioner for everything else.

#### 6. Does a custom partitioner need to be thread safe

Yes since a single partitioner instance is shared across a producer's internal threads handling concurrent send calls. Any mutable state read or written inside partition needs to be handled with the same care any other shared concurrently accessed code would require.

#### 7. Can two different producers for the same topic use two different custom partitioners at the same time

Technically yes nothing stops this but it is almost always a mistake unless done deliberately during a carefully staged rollout like the one this topic described. Outside of that specific situation every producer for a topic should agree on the same partitioning logic to keep behavior predictable.

#### 8. Does a custom partitioner ever need unit tests beyond what the default partitioner already gets

Yes. The default partitioner ships already tested by Kafka itself. A custom partitioner is new code you wrote and it carries none of that existing test coverage until you write your own.

---

**Key Takeaways**

- A partitioner implements three methods: configure for one time setup partition for the per message routing decision and close for cleanup at shutdown.
- Only the partition method runs on the hot path for every message making its performance directly relevant to overall produce throughput.
- A custom partitioner must explicitly handle a null key or missing routing field since none of the safety the default partitioner provides here comes for free.
- Because partition is a plain deterministic function it can and should be unit tested directly against sample keys and edge cases before ever touching real traffic.
- Rolling a custom partitioner out to one canary producer instance first monitoring its real distribution then completing the rollout limits the blast radius of any mistake.
- Randomness inside a custom partitioner breaks the routing consistency every downstream consumer implicitly depends on and should never be used in place of deterministic logic.
- Combining custom logic for a specific subset of messages with default style hashing for everything else is a common and reasonable pattern and not a compromise.
- Switching partitioners is purely a producer side change. It never requires recreating a topic or affects any data already written to it.

