# Producer configuration

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-producer-configuration-m13

Producer configuration closes Module 13 by connecting every spring.kafka.producer property back to the concrete sending behavior this Module actually covered. What is different from Module 12's own producer configuration topic. That one explained the mechanics of the property group itself. This one shows exactly which property shapes which behavior a team already wrote code against.

Sending messages through Custom message objects each relied on some property quietly working correctly underneath. This topic makes every one of those quiet dependencies explicit.

This is the eighth and final topic in Module 13. Module 14 picks up right after this one and covers the consuming side with the exact same depth this Module just gave the producing side.

---

## 1. Mapping Module 13 Topics Back To Properties

Every topic in this Module leaned on a specific property or small group of properties without always naming them directly at the time.

![value-serializer feeding Sending JSON and acks and retries feeding Async callbacks and batch.size plus linger.ms feeding sending messages in a loop](../images/kafka-a-to-z-producer-configuration-m13/1789806550939-87833228.png)

*Sending JSON only worked because value-serializer was already set to JsonSerializer. Async callbacks only mattered because acks and retries determined whether a failure was even possible to observe.*

Sending with key and Sending to specific partition depend on nothing from this property group at all since partition placement is decided in application code rather than through configuration.

---

## 2. A Short Glossary Recap

acks controls durability and retries controls automatic recovery from transient failures and batch.size plus linger.ms control batching and buffer.memory controls how much unsent data the client can hold and the serializer properties control how a value actually turns into bytes.

---

## 3. acks And retries Through This Module's Lens

Kafka configuration already covered acks and retries mechanically. Async callbacks showed what actually happens on the application side when a low acks setting lets a failure slip through more easily.

> 💡 **Think**
> 
> A team wrote a thorough exceptionally handler for every send but never once saw it fire during weeks of testing. acks is set to zero. What does this suggest.

It suggests the handler is dead code in practice since acks zero means the client never waits for a broker response at all and almost never reports a failure back through the callback. Raising acks would let that handler actually do its job.

---

## 4. Serializer Properties And This Module's Value Choices

Sending JSON depended entirely on value-serializer pointing at JsonSerializer. Custom message objects depended on that same property since a well designed class means nothing if the wrong serializer is configured to send it.

key-serializer usually stays StringSerializer throughout this Module's examples and matches the plain string key Sending with key relied on for the order id.

---

## 5. Environment Specific Producer Recipes

A development environment and a production environment reasonably run different producer settings entirely while sharing the exact same application code.

![application-dev.properties setting acks one with a small batch size and application-prod.properties setting acks all with a larger batch size both feeding the same Spring Boot application](../images/kafka-a-to-z-producer-configuration-m13/1789806551368-211053112.png)

*This mirrors the environment specific pattern Kafka configuration already established. A local developer testing Sending messages does not need production grade durability while a real order pipeline absolutely does.*

---

## 6. Troubleshooting Using What This Module Covered

A callback that keeps firing onFailure points toward a configuration issue far more often than an actual code bug in the send call itself.

![onFailure firing repeatedly branching into checking retries and acks with a timeout error pointing at delivery.timeout.ms being too low and a serialization error pointing at the wrong value-serializer being set](../images/kafka-a-to-z-producer-configuration-m13/1789806551509-573670470.png)

*A serialization error specifically almost always means value-serializer does not match the actual object type being sent. This is exactly the mismatch Sending JSON warned about when the wrong serializer gets configured.*

Reading the exception surfaced by exceptionally the way Async callbacks already recommended checking getCause usually points directly at which property needs fixing.

---

## 7. A Note On Default Values

Spring Boot's own sensible defaults get a project running quickly but rarely stay appropriate once an application actually reaches production traffic and real durability requirements.

---

## 8. Header Related Configuration

Headers themselves need no dedicated spring.kafka.producer property since they are set per record in code rather than configured globally.

The one loosely related property is spring.kafka.producer.client-id which shows up in broker side logs and metrics the same way a correlation id header shows up in application logs. Each one serves a similar tracing purpose from a different layer.

---

## 9. A Pre Production Checklist Built From This Module

A short checklist built from everything this Module covered catches most configuration mistakes before a team ships a new producer to production.

![A pre production checklist covering acks set deliberately and serializer matching the value type and a key chosen for actual ordering needs and callbacks logging every failure](../images/kafka-a-to-z-producer-configuration-m13/1789806551629-550430317.png)

*Every single item on this checklist maps directly onto a topic this Module already covered in depth and turns eight separate lessons into one short review pass before deployment.*

---

## 10. A Word On Reading Production Metrics

Micrometer exposed producer metrics mentioned briefly back in Module 12's own producer configuration topic become far more meaningful once a team can connect a specific metric back to a specific property from this Module.

A rising average send latency for example often traces straight back to acks or linger.ms rather than a network problem and saves a team from chasing the wrong root cause.

---

## 11. Testing Producer Configuration Against Real Behavior

The embedded broker testing support Spring Kafka introduction described lets a test confirm not just that a send succeeds but that it behaves the way a specific property setting actually promises.

A test asserting that a failed send actually triggers a callback rather than only checking that a successful one does catches an acks misconfiguration that a happy path test alone would completely miss.

---

## 12. A Realistic Order Event Example

Picking the order event example back up one final time order-processing-service sets value-serializer to JsonSerializer and acks to all and keys every event with the order id with onFailure wired to log and alert.

![order-processing-service configured with value-serializer JsonSerializer and acks all and key order id and onFailure logging plus alerting](../images/kafka-a-to-z-producer-configuration-m13/1789806551720-121414304.png)

*Every single one of these choices was covered somewhere across this Module. This configuration block is simply where all of them finally come together in one place.*

---

## 13. batch.size And linger.ms Through A Practical Lens

A default batch.size and linger.ms combination works reasonably well for a low volume order pipeline where a single order arrives every few seconds rather than in a tight burst.

A high volume analytics pipeline sending thousands of small events per second benefits far more from tuning these two properties together. This is exactly the connected pipeline story Kafka configuration already told back in Module 10.

---

## 14. buffer.memory And A Slow Consumer Scenario

A producer sending faster than the broker can absorb records eventually fills its buffer.memory allocation and starts blocking new sends until space frees up.

> 💡 **Think**
> 
> A team notices send calls occasionally taking several seconds longer than usual during a traffic spike. buffer.memory is set unusually low. Is this a likely cause.

Very likely. A small buffer.memory fills up faster during a spike and forces new sends to wait until older buffered records actually get delivered which produces exactly this kind of intermittent slowdown.

---

## 15. Connecting Retries To What Async Callbacks Already Taught

A bounded number of automatic retries happens entirely inside the client before a send ever reaches exceptionally. Only once those automatic retries are exhausted does the callback actually see a failure.

This means a manual retry loop built inside exceptionally following the pattern Async callbacks already described effectively adds a second retry strategy layered on top of the first one the client already runs internally.

---

## 16. Compression And The JSON Payloads This Module Sent

JSON's own verbosity already flagged back in Sending JSON makes compression especially worthwhile for a producer sending JSON heavy payloads at meaningful volume.

Enabling compression costs a small amount of extra CPU time on the producing side in exchange for meaningfully smaller records traveling over the network and sitting on disk at the broker.

---

## 17. Reviewing Configuration Alongside A Code Review

A pull request adding a new producer deserves the same scrutiny as any other change and reviewing the accompanying properties file alongside the send code catches a mismatch neither review alone would necessarily notice.

---

## 18. Common Mistakes Tying Back To This Module

Copying a producer configuration from an unrelated project without reconsidering acks or the serializer is a common mistake since a setting that made sense for logging data rarely fits an order pipeline needing strong durability.

Writing a careful Custom message objects class and then forgetting to actually point value-serializer at the matching serializer wastes all of that careful design work entirely.

Leaving default properties unexamined simply because a project happens to work in testing is risky since Sending messages already showed how a keyless send behaves very differently under real production traffic.

---

## 19. Closing Module 13

Eight topics have each looked at one piece of the producing side. This final topic simply steps back and shows how every property from Module 12 actually shows up in the code those eight topics wrote.

A team reaching the end of this Module should be able to look at any spring.kafka.producer property and immediately picture which behavior it actually controls rather than treating it as an abstract setting.

---

## 20. A Quick Recap

Producer configuration closes Module 13 by connecting every property back to the sending behavior this Module actually built. acks and retries shape what Async callbacks can observe and serializer properties shape what Sending JSON and Custom message objects can send and environment specific recipes keep development and production behaving appropriately differently.

Module 14 picks up next with @KafkaListener at the center and covers the consuming side with this exact same depth this time for receiving a record rather than sending one.

---

## 21. Common Questions

#### 1. Does This Topic Cover Any New Properties Beyond What Module 12 Already Named

No new properties. Every property here was already named in Module 12. This topic only reconnects them to the concrete behavior Module 13 built around them.

#### 2. Should A Team Read This Topic Before Or After The Rest Of Module 13

After. It assumes familiarity with sending and callbacks and headers and message objects and reads best as a wrap up rather than an introduction.

#### 3. Does Producer Configuration Ever Need To Change Without A Code Deployment

Typically no since these properties get read once at startup. A running instance needs a restart to pick up a changed property value.

#### 4. Is There A Single Most Important Property Among Everything Covered Here

acks is usually the one with the biggest consequence since it single handedly decides how much durability a producer actually gets versus how fast it sends.

#### 5. Does This Configuration Differ At All For A Consumer Heavy Application

No spring.kafka.producer only affects the sending side. A consumer heavy application still configures its producer properties independently through this exact same property group.

#### 6. What Is The One Habit Worth Carrying Forward From This Module

Treating every producer property as a deliberate choice tied to a real behavior rather than an untouched default left over from a starter template.

---

Module 13 is now complete. Producer configuration closes the loop between every property Module 12 already explained mechanically and the real sending behavior this Module built with them.

