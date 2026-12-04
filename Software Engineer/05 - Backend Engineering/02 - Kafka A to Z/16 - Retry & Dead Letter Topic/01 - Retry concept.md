# Retry concept

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-retry-concept

Retry concept opens Module 16 by introducing a genuinely different way to retry a failed record compared to everything Module 15 already covered. What actually changes between the two approaches.

Module 15's DefaultErrorHandler retries a failed record right where it lives and pauses that partition until the retry cycle finishes. This Module covers an approach that moves a failed record somewhere else entirely so the original partition never has to wait.

This is the first topic in Module 16. Fixed backoff and Exponential backoff come right after this one and cover the delay strategy for this new retry topic approach specifically.

---

## 1. Blocking Retry Versus Non Blocking Retry

Retry handling already explained that DefaultErrorHandler's default retry style blocks the partition holding the failing record until every attempt either succeeds or exhausts.

![Blocking retry pausing a partition on a failing record while non blocking retry moves that record to a separate retry topic and lets the original partition keep flowing](../images/kafka-a-to-z-retry-concept/1790443749948-979628039.png)

*Non blocking retry solves the exact latency risk blocking retry accepts. A slow downstream dependency no longer stalls every other record waiting behind the failing one on the same partition.*

---

## 2. The Retry Topic Chain

A non blocking retry setup typically creates several dedicated retry topics with each one representing one stage in the retry sequence and a dead letter topic waiting at the very end.

![A record moving from the main orders topic through orders-retry-0 then orders-retry-1 then orders-retry-2 before finally landing on orders.DLT](../images/kafka-a-to-z-retry-concept/1790443750491-722980456.png)

*Each stage in this chain is its own real Kafka topic with its own consumer. A failure at one stage simply forwards the record to the next stage rather than retrying in place.*

> 💡 **Think**
> 
> A team configures three retry topics before the dead letter topic. How many total attempts does a record get before finally landing on the dead letter topic.

Four attempts total. One on the main topic plus one on each of the three retry topics before the record finally lands on the dead letter topic.

---

## 3. How A Failed Record Actually Moves Between Topics

When a listener throws the failed record gets published onto the matching retry topic carrying a header noting when it should actually be processed next.

![A listener throwing on a record while that record gets published to the matching retry topic with a delay header and the original offset commits immediately](../images/kafka-a-to-z-retry-concept/1790443750599-815486261.png)

*Committing the original offset right away is exactly what makes this non blocking. The consumer on the main topic never waits since the failed record already has a new home.*

---

## 4. Why The Original Partition Never Waits

Once the failed record is published elsewhere the main topic's consumer simply moves on to the next record exactly as if nothing had gone wrong at all.

This is the core tradeoff worth understanding early. Non blocking retry spends extra topics and extra consumers in exchange for keeping the main pipeline's throughput completely unaffected by a single struggling record.

---

## 5. A Roadmap For The Rest Of This Module

Every remaining topic in Module 16 builds directly on this non blocking foundation.

![Retry concept leading into Fixed and Exponential backoff for retry topics then Retry topics mechanics then Dead Letter Topic and DLT consumer then Recovery strategies and Failed message handling](../images/kafka-a-to-z-retry-concept/1790443750781-504009236.png)

*Fixed backoff and Exponential backoff cover the delay strategy for this retry topic chain specifically. Retry topics goes deep into the actual mechanics of creating and wiring this chain together.*

---

## 6. Comparing This Against Module 15's Approach Directly

Neither approach is universally better. Blocking retry is simpler to reason about and needs no extra topics while non blocking retry protects overall throughput at the cost of additional infrastructure.

A team handling low volume traffic where an occasional paused partition barely matters may find blocking retry entirely sufficient and never need this Module's approach at all.

---

## 7. When Non Blocking Retry Genuinely Earns Its Complexity

High throughput listeners where a single stuck record noticeably delays everything behind it on the same partition are exactly where this Module's approach pays for itself.

A listener calling a flaky external service under real production load is a common real world case where the extra retry topics genuinely justify themselves.

---

## 8. Ordering Considerations With Retry Topics

Sending With Key already established that same key records land on the same partition to preserve ordering. Moving a failed record to a different topic entirely breaks that original ordering guarantee for that specific record.

A team relying heavily on strict per key ordering should weigh this tradeoff carefully before adopting non blocking retry for a listener where order genuinely matters.

---

## 9. Monitoring A Retry Topic Chain

Each retry topic in the chain accumulates its own consumer lag and its own message count so a team can watch exactly how many records are currently sitting in each stage of the retry sequence.

A growing backlog on a specific retry topic stage is often the earliest visible sign that a downstream dependency is degrading well before any alert based purely on error rate would fire.

---

## 10. Retry Topic Naming Conventions

Most setups name retry topics by appending a stage number to the original topic name so orders becomes orders-retry-0 then orders-retry-1 and so on through however many stages a team configures.

Keeping this naming consistent across every listener in an application makes it far easier for anyone reading topic names in a monitoring dashboard to immediately understand what each one represents.

---

## 11. Cost Considerations Beyond Just Complexity

Every retry topic is a genuine Kafka topic with its own partitions and its own replication and this carries real storage and operational cost beyond just the added conceptual complexity.

A team running many listeners each with their own multi stage retry chain should account for this multiplied topic count when planning cluster capacity.

---

## 12. Spring Kafka's Built In Support

Spring Kafka ships a non blocking retry implementation through its RetryTopicConfiguration support rather than requiring a team to hand build the whole topic chain from scratch.

Retry topics covers this actual configuration API in full detail right after Fixed backoff and Exponential backoff establish the delay strategy this configuration relies on.

---

## 13. A Realistic Order Event Example

Picking the order event example back up one more time a database timeout inside handleOrderEvent now sends the failing order straight to orders-retry-0 instead of pausing the main orders partition.

![handleOrderEvent failing on a database timeout while the order publishes to orders-retry-0 and the main partition continues immediately and the retry topic's own consumer handles the delayed retry](../images/kafka-a-to-z-retry-concept/1790443750951-884410227.png)

*Every other order behind the failing one on the main partition keeps flowing through the pipeline without any delay at all. This is exactly the benefit this whole Module is built around.*

---

## 14. Comparing Setup Effort Between The Two Approaches

Blocking retry needs only a DefaultErrorHandler bean and a BackOff instance to get running. Non blocking retry needs the retry topic chain configured and named and provisioned before a single record ever flows through it.

This upfront setup cost is a genuine reason many teams start with blocking retry and only move to the non blocking approach once a specific listener demonstrates a real throughput need for it.

---

## 15. Testing A Non Blocking Retry Setup

An integration test using an embedded broker can force a listener to fail and then assert the record actually appears on the expected retry topic rather than blocking the original partition.

This kind of test catches configuration mistakes early and well before a team discovers in production that failed records were never actually reaching the retry topic chain at all.

---

## 16. Common Mistakes With The Retry Concept

Assuming non blocking retry is strictly an upgrade over Module 15's approach ignores the real ordering tradeoff and the added infrastructure complexity it brings along with it.

Forgetting that retry topics need their own monitoring separate from the main topic can leave a team blind to a growing backlog piling up on a retry topic nobody is watching.

---

## 17. A Word On Adopting This Gradually

A team new to non blocking retry rarely needs to convert every listener at once and can pick a single high throughput listener as a pilot before rolling the pattern out more broadly.

---

## 18. Where This Fits In The Bigger Picture

Module 15 built retrying and recovering in place. Module 16 offers a genuinely different mechanism for the same underlying goal and trades in place simplicity for preserved throughput.

Fixed backoff and Exponential backoff come next and cover exactly how the wait between retry topic stages gets shaped. They echo Backoff's structure from Module 15 but apply it to this new mechanism.

---

## 19. A Quick Recap

Non blocking retry moves a failing record to a dedicated retry topic instead of pausing its original partition and lets the main pipeline keep flowing while the retry happens elsewhere.

This comes at the cost of extra topics and extra consumers and a broken per key ordering guarantee for any record that actually needs to retry.

---

## 20. Common Questions

#### 1. Does Non Blocking Retry Replace DefaultErrorHandler Entirely

No it builds on top of the same CommonErrorHandler foundation Module 15 already covered rather than replacing it with something unrelated.

#### 2. Can A Team Mix Blocking And Non Blocking Retry Across Different Listeners

Yes each listener can choose whichever approach fits its own throughput and ordering needs since the choice is made per containerFactory.

#### 3. Do Retry Topics Need To Be Created Manually Ahead Of Time

Not necessarily. Spring Kafka's RetryTopicConfiguration can create these topics automatically and Retry topics covers that setup in full detail.

#### 4. Does This Mechanism Apply To Producer Side Failures

No this is a consumer side mechanism. Producer errors already covered how the sending side handles its own separate failure scenarios.

#### 5. Is A Dead Letter Topic Required When Using Non Blocking Retry

Not strictly required though nearly every real setup includes one as the final destination once every retry topic stage has been exhausted.

#### 6. Does Consumer Lag Look Different On A Retry Topic Compared To The Main Topic

Yes a healthy retry topic often shows some lag by design since records sit there deliberately waiting out their delay before the next attempt.

#### 7. Can The Number Of Retry Topic Stages Differ Between Listeners

Yes each listener can be configured with however many stages actually fit its own dependency's recovery pattern rather than sharing one fixed number across the whole application.

#### 8. Does A Consumer On A Retry Topic Need Its Own Separate group.id

Typically yes since each retry topic stage usually runs as its own listener with its own container and its own consistent group.id.

---

Retry concept sets up the core idea this whole Module builds on by moving a failing record elsewhere instead of pausing it in place. Fixed backoff and Exponential backoff now cover exactly how the delay between those retry topic stages gets shaped.

Keep this blocking versus non blocking distinction in mind for the rest of Module 16 since every remaining topic assumes the non blocking retry topic model this topic just introduced.

