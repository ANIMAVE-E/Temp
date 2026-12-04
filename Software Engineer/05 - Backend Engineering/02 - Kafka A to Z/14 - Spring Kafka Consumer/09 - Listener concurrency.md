# Listener concurrency

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-listener-concurrency

Listener concurrency controls how many threads run underneath one @KafkaListener method inside a single application instance. What does that concurrency setting actually create. Several independent single threaded containers each polling and processing its own share of partitions in parallel.

@KafkaListener's own topic and Consumer configuration have both forward-pointed here directly and promised this exact deep dive into thread count. This topic closes that promise and closes Module 14.

This is the ninth and final topic in Module 14. Module 15 picks up right after this one and covers Error Handling and the natural next concern once a listener is actually running with real concurrency.

---

## 1. What The concurrency Property Actually Creates

Listener container already introduced ConcurrentMessageListenerContainer as the object owning one or more single threaded containers underneath. concurrency is exactly the property deciding how many of those single threaded containers exist.

![concurrency set to three building a ConcurrentMessageListenerContainer that manages three separate KafkaMessageListenerContainer instances each running on its own thread](../images/kafka-a-to-z-listener-concurrency/1790105970965-972404917.png)

*Each thread runs its own independent poll loop exactly the poll loop Listener container already described just multiplied across several threads working in parallel rather than just one.*

Setting concurrency to a value higher than one is what actually enables a single application instance to process more than one partition's worth of work in parallel.

---

## 2. A First Look At The Tradeoff

More threads mean faster overall processing but also more simultaneous database connections or downstream calls and that cost is worth weighing before simply raising the number.

---

## 3. How Threads Actually Split Partitions

Kafka's own partition assignment protocol decides which partitions each concurrent thread ends up responsible for. This is the exact mechanism Module 8 already explained.

![A topic with six partitions splitting across three threads with thread one getting partitions zero and one and thread two getting partitions two and three and thread three getting partitions four and five and each thread polling its own share independently](../images/kafka-a-to-z-listener-concurrency/1790105971348-175021766.png)

*This split happens automatically the moment concurrency is set. No application code needs to manually decide which thread handles which partition.*

> 💡 **Think**
> 
> A topic has six partitions and concurrency is set to two. How many partitions does each of the two threads end up handling.

Three each assuming a roughly even split. Kafka's partition assignment strategy spreads partitions as evenly as possible across however many consumer instances actually exist within the group and in this case those instances are threads.

---

## 4. The Risk Of Setting concurrency Too High

Setting concurrency above the actual number of partitions a topic has creates threads that simply never receive any work at all.

![concurrency set to six on a topic with only four partitions leaving four threads each getting one partition and two threads sitting permanently idle](../images/kafka-a-to-z-listener-concurrency/1790105971481-351724929.png)

*This directly mirrors the same partition ceiling Module 8 already established for consumer group scaling. A thread beyond the partition count simply has nothing left to consume.*

An idle thread still consumes a small amount of memory and scheduling overhead even while doing no useful work and makes an overly high concurrency setting a quiet waste of resources.

---

## 5. Concurrency Versus Running More Instances

A team has two genuinely different ways to add more parallel processing capacity to a listener and choosing between them depends on what is actually being scaled.

![A scaling choice branching into concurrency adding more threads inside one instance and running more instances the way Consumer groups already covered for horizontal scaling](../images/kafka-a-to-z-listener-concurrency/1790105971566-157936736.png)

*concurrency scales parallelism within a single running application. Adding more instances scales parallelism across an entire fleet of separately deployed applications using exactly the approach Consumer groups already detailed.*

A team constrained by CPU or memory on a single machine often reaches for more instances instead while a team with plenty of headroom on one instance can raise concurrency first before adding infrastructure.

---

## 6. A Note On Rebalancing Under Concurrency

Each thread under a concurrent listener joins the group as its own separate consumer instance. A rebalance triggered by adding or removing threads affects the whole group the same way adding or removing entire application instances does.

---

## 7. Concurrency And Manual Acknowledgment

Manual acknowledgement already noted that each container thread manages its own acknowledgment independently. A higher concurrency setting simply means more threads each running that same independent acknowledgment logic in parallel.

No coordination between threads is needed for this since each thread only ever commits offsets for the specific partitions it was actually assigned.

---

## 8. A Short Word On Overprovisioning

Starting a new listener at a modest concurrency value and raising it only after watching real lag metrics avoids guessing at a number that may already be far too high or too low for actual traffic.

---

## 9. Concurrency And Batch Consumption Together

Batch consumption's per-thread poll loop still applies exactly the same way under higher concurrency. Each thread independently polls its own batch from its own assigned partitions.

A team combining batch mode with a higher concurrency setting gets both throughput benefits at once including larger batches per poll and more parallel threads processing those batches simultaneously.

---

## 10. A Realistic Order Event Example

Picking the order event example back up the orders topic has six partitions and OrderEventListener runs with concurrency set to three and gives each of three threads two partitions to handle.

![The orders topic with six partitions feeding OrderEventListener configured with concurrency three where three threads each handle two partitions](../images/kafka-a-to-z-listener-concurrency/1790105971639-955127540.png)

*This setup processes order events roughly three times faster than a single threaded listener would without needing to deploy any additional application instances at all.*

---

## 11. A Note On Thread Safety Inside A Listener

A listener method's own instance fields need to be safe for concurrent access once concurrency rises above one since multiple threads now call the same method body simultaneously.

A stateless listener relying only on method local variables and injected thread safe dependencies like a database repository avoids this concern entirely without needing any explicit synchronization.

---

## 12. Concurrency Across Multiple Listener Methods

Different listener methods in the same application can each set their own concurrency value independently and let a lightly loaded listener stay at one thread while a heavily loaded one runs several.

---

## 13. Testing Concurrency Behavior

The embedded broker testing support Spring Kafka introduction described can confirm that a listener with concurrency set above one actually processes records from multiple partitions in parallel rather than sequentially.

A test asserting on total throughput improvement is harder to write reliably than a test simply confirming multiple threads are actually active. That confirmation is usually the more practical thing to verify.

---

## 14. Concurrency And CPU Bound Versus IO Bound Work

A listener spending most of its time waiting on a database or a downstream network call benefits enormously from higher concurrency since those idle waiting periods overlap across threads.

A listener doing genuinely heavy CPU work per record benefits less from concurrency beyond the number of actual CPU cores available since threads beyond that count simply compete for the same limited processing power.

---

## 15. Monitoring Per Thread Behavior

Thread naming following the exact convention Listener container already described makes it straightforward to see each concurrent thread's own lag and throughput separately in a monitoring dashboard.

> 💡 **Think**
> 
> A listener with concurrency three shows one thread consistently falling behind the other two. What does this pattern usually suggest.

It usually suggests an uneven partition assignment or uneven data distribution across partitions where one thread's assigned partitions simply receive more traffic than the others.

---

## 16. Changing Concurrency Over Time

A team often starts a new listener with the Spring Boot default of a single thread and only raises concurrency once real production metrics actually justify the change.

Starting conservatively and measuring first avoids prematurely adding complexity that a lightly loaded listener never actually needed in the first place.

---

## 17. Concurrency And Startup Time

A higher concurrency setting adds a small amount of extra startup time since more threads and more underlying Consumer instances need to be created and joined to the group.

This cost is almost always negligible compared to the throughput benefit a correctly sized concurrency setting actually delivers under real load.

---

## 18. Common Mistakes With Listener Concurrency

Setting concurrency far above the actual partition count wastes resources on threads that will never receive any work. This is exactly the risk this topic already described in depth.

Assuming concurrency alone solves every scaling problem ignores that a topic with very few partitions caps how much this setting can ever help regardless of how high it gets set.

Raising concurrency without checking whether the underlying processing logic such as a shared database connection pool can actually handle that many parallel threads can create a new bottleneck instead of removing one.

---

## 19. Where This Sits In The Full Picture

@KafkaListener's discovery process builds one container per listener method. Listener container explained what that single container actually does. Listener concurrency finally answers how many of those single threaded workers exist underneath one method at once.

Every earlier Module 14 topic assumed some level of concurrency without naming it directly. This closing topic makes that final quiet assumption fully explicit.

---

## 20. A Quick Recap

Listener concurrency creates additional threads inside a single ConcurrentMessageListenerContainer with each one independently polling and processing its own share of partitions. The setting works alongside running more instances as two complementary ways to scale a listener and its ceiling is always the topic's own partition count.

This closes Module 14. Module 15 picks up next with Error Handling and covers what happens when a listener running with whatever concurrency it has been given actually fails to process a record correctly.

---

## 21. Common Questions

#### 1. Does concurrency Affect How Many Instances Of The Application Are Running

No. concurrency only affects thread count within one running instance. The number of deployed instances is a completely separate infrastructure decision.

#### 2. Can Different Listener Methods In The Same Application Use Different concurrency Values

Yes each listener sets its own concurrency independently through its own containerFactory and matches the same per-listener independence Multiple listeners already described.

#### 3. Does Raising concurrency Change How Offsets Get Committed

No the commit mechanism itself stays exactly the same whether auto or manual through ack-mode. Only the number of threads independently running that same mechanism changes.

#### 4. Is There A Recommended Default Value For concurrency

Spring Boot defaults to a single thread unless explicitly configured higher and leaves the decision to scale up entirely in the hands of the team based on actual measured need.

#### 5. Can concurrency Be Changed Without A Restart

No this property gets read once at startup to build the container and matches the same restart requirement every other Spring Kafka property covered throughout this course already follows.

#### 6. Does A Listener With concurrency Set To One Still Benefit From This Topic

Yes. Understanding what concurrency actually controls makes it far easier to recognize exactly when and why raising it later would genuinely help.

---

Module 14 is now complete. Every piece from discovery through groups through containers through acknowledgment through batching through record access through configuration through concurrency has been fully covered end to end.

