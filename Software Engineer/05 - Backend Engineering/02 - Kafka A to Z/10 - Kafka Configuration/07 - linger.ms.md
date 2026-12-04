# linger.ms

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-lingerms

linger.ms is the producer setting that controls how long a batch waits before being sent even if it is not full yet. What does a tiny wait actually buy a producer here. Real throughput at the cost of a small delay on every single record.

Producer configuration already named linger.ms as part of the batching pipeline alongside batch.size and buffer.memory. This topic gives it the full dedicated treatment those other settings will also get in this module.

Reading this topic first before the other two makes their own explanations click faster since the batching mental model is already in place.

That mental model is worth carrying forward since it applies almost unchanged to both of those settings.

Skipping ahead without this foundation makes each following topic noticeably harder to fully absorb.

retries and acks just covered what happens when things go wrong. linger.ms covers something completely different: how a healthy producer squeezes more efficiency out of every network trip.

Nothing here involves failures or edge cases. Every idea in this topic applies to a producer working exactly as intended.

That distinction is worth holding onto since it shapes the entire mindset needed for this specific topic.

---

## 1. What linger.ms Equals Zero Actually Means

With linger.ms set to zero a producer sends a record the instant it is ready rather than waiting around for anything else to join it.

![A record being created and sent immediately under linger ms zero with one record going out per network request](../images/kafka-a-to-z-lingerms/1789290960601-652515394.png)

*Nothing waits here. Every record effectively travels alone.*

This sounds appealing for latency and it genuinely does minimize the wait for any single record. The tradeoff shows up somewhere else entirely: network efficiency.

---

## 2. What Happens With linger.ms Above Zero

Raising linger.ms tells the producer to hold a batch open for a short window. That gives more records a chance to join before that batch actually goes out.

![Records arriving one after another during a short linger ms window then all being sent together as a single batch instead of three separate requests](../images/kafka-a-to-z-lingerms/1789290961068-547468806.png)

*Three records now cost one network trip instead of three.*

That reduction from three requests down to one is exactly the throughput gain this setting exists to deliver.

Scale that same effect up to thousands of records per second and the savings become substantial rather than merely noticeable.

A busy production system running at that scale genuinely notices the difference in overall broker load too.

---

## 3. Whichever Limit Gets Hit First Wins

linger.ms never works alone. batch.size sets a size ceiling on the same batch and whichever limit gets reached first is what actually triggers the send.

![A batch accumulating until either batch size fills up first triggering an immediate send or linger ms elapses first triggering a send of whatever accumulated so far](../images/kafka-a-to-z-lingerms/1789290961268-245602380.png)

*A full batch never waits around for linger.ms to finish counting down. It goes out the moment it is full.*

> 💡 **Think**
> 
> A producer sets a very large batch.size but traffic is light enough that a batch rarely fills up naturally. What role does linger.ms end up playing in that specific situation.

linger.ms becomes the real deciding factor almost every time. Without it each lightly filled batch would otherwise sit open indefinitely waiting for a fullness that traffic volume never delivers.

---

## 4. The Real Tradeoff: Throughput Versus Latency

Every increase in linger.ms trades a small amount of per-record latency for a meaningful gain in overall throughput.

![linger ms zero giving lowest latency and lowest throughput moving up through a balanced middle to a high linger ms giving highest throughput with added per record latency](../images/kafka-a-to-z-lingerms/1789290961443-231510823.png)

*There is no setting here that gives both the fastest single record and the highest overall throughput at once.*

A handful of milliseconds of added wait per record is often a completely reasonable price for a dramatic drop in the total number of network requests a producer needs to make.

Very few applications actually notice a few extra milliseconds. Most notice the difference in overall system performance far more readily.

That asymmetry is exactly why batching tends to be a net win for the large majority of real workloads.

---

## 5. Why Traffic Volume Changes Everything

linger.ms matters far more for a lightly loaded producer than a heavily loaded one since the two experience very different batch-filling behavior.

![A high traffic producer filling batches quickly with linger ms rarely the deciding factor while a low traffic producer rarely fills batches making linger ms decide almost every send](../images/kafka-a-to-z-lingerms/1789290961557-35481101.png)

*The exact same linger.ms value can matter enormously for one producer and barely at all for another.*

A single organization-wide default rarely fits every producer equally well across a diverse set of services because of exactly this variation.

This is exactly why a single default value can never be universally correct. The right number genuinely depends on how much traffic a given producer actually sees.

---

## 6. A Simple Way To Picture linger.ms

Think of a delivery van waiting a few extra minutes at a warehouse to see if one more package shows up before heading out. That short wait turns what could have been two trips into one.

Wait too long and customers start noticing their packages arrive later than expected. Wait too little and the van makes far more trips than it really needs to.

Finding that sweet spot is exactly what tuning linger.ms feels like in practice.

---

## 7. Measuring The Real Effect Of linger.ms

A producer exposes a batch-size-avg metric alongside request-rate. That lets a team see exactly how much a given linger.ms value is actually growing batch sizes in practice.

> **Note**
> 
> Comparing request-rate before and after a linger.ms change is one of the clearest ways to confirm the setting is actually doing what the theory predicts on a real running system.

---

## 8. A Quick Recap

linger.ms decides how long a batch waits before sending. It trades a small amount of per-record latency for real throughput gains. It works alongside batch.size with whichever limit hits first winning and it matters most for producers whose traffic rarely fills a batch naturally.

batch.size comes up next and covers the size half of this exact same pairing in its own full depth.

---

## 9. linger.ms And Compression Working Together

A larger batch does not just save on network requests. It also compresses more efficiently since compression algorithms generally perform better on bigger chunks of similar data.

This means a slightly higher linger.ms can improve compression ratio as a genuine side effect on top of the throughput gain it already delivers on its own.

compression.type previewed earlier in this module becomes noticeably more effective once linger.ms gives it larger batches to actually work with.

#### 1. Why This Matters For Bandwidth-Constrained Environments

A cluster running over a limited or costly network connection benefits doubly from a well tuned linger.ms: fewer requests and better compression together.

This combination is exactly why many cloud deployments running across regions pay close attention to linger.ms specifically.

---

## 10. A Realistic Before And After Example

A producer sending one small record every few milliseconds under linger.ms=0 might issue hundreds of tiny network requests per second.

The exact same traffic under linger.ms=10 could easily collapse into a fraction of that request count with each one carrying many more records per trip.

> 💡 **Think**
> 
> A team measures their producer under both linger.ms=0 and linger.ms=10 and finds throughput roughly doubled with barely any noticeable added latency. What does that result suggest about their previous configuration.

It suggests their traffic pattern was well suited to batching and their previous linger.ms=0 setting was leaving real throughput on the table for no meaningful latency benefit in return.

This kind of measurable result is exactly what justifies moving a setting away from its default value in the first place.

Without that measurement the same change would just be a guess dressed up as a decision.

---

## 11. Common Questions

#### 1. Is linger.ms Ever Worth Setting Very High

For genuinely latency-insensitive workloads like batch analytics ingestion yes. A few hundred milliseconds of added delay barely registers there while the throughput gain can be substantial.

The key qualifier is genuinely latency-insensitive. Guessing that a workload qualifies without checking is a common and avoidable mistake.

Reviewing actual user-facing latency requirements before raising this setting keeps that mistake from ever happening.

#### 2. Does linger.ms Affect Consumers At All

Not directly. It only shapes how a producer batches outgoing records. A consumer simply receives whatever batches eventually arrive without any visibility into how long they waited to be sent.

This is another example of a producer-only setting that never crosses over into consumer configuration territory.

Keeping that boundary clear in your head avoids ever hunting for a linger.ms equivalent on the consumer side that simply does not exist.

Consumer configuration already covered the equivalent performance settings that actually do apply on that side instead.

max.poll.records comes up soon in this same module and plays a role on the read side comparable to what linger.ms plays on the write side.

#### 3. Can linger.ms Cause Records To Be Lost

No. Records sitting in an open batch are still safely held in the producer's memory. A short wait before sending does not put them at any additional risk of loss.

buffer.memory comes up soon in this same module and covers what happens if that memory itself ever runs out entirely.

#### 4. What Is A Reasonable Starting Value For linger.ms

Somewhere between 5 and 20 milliseconds works well for many general-purpose workloads though measuring actual throughput and latency under real traffic is always more reliable than guessing a number upfront.

#### 5. Does linger.ms Interact With acks Or retries In Any Way

Only indirectly through timing. A larger batch under acks=all still needs the same confirmation from every ISR member. The batch simply carries more records through that same confirmation step.

acks itself never checks linger.ms directly. The two settings just happen to interact naturally through the shared batch they both touch.

Recognizing this kind of indirect interaction is part of what separates a surface-level understanding from a genuinely solid one.

Spotting these connections between settings is a skill that only gets sharper with real experience running production systems.

#### 6. Should linger.ms Be Set To Zero For Latency-Critical Systems

Not automatically. Even a very latency-sensitive system might tolerate a couple of milliseconds of linger without any noticeable user impact while still gaining meaningful throughput in return.

---

## 12. Why This Setting Rewards Actually Measuring

Guessing a linger.ms value without measuring real traffic almost always leaves either latency or throughput worse than it needed to be.

A short controlled experiment comparing a few candidate values under realistic load settles this question far more reliably than intuition ever could.

batch.size sits right alongside this same testing discipline since the two settings are almost always worth tuning together rather than separately.

A quick five minute check now genuinely beats an hours-long incident review later caused by a setting nobody fully understood.

That same principle of measuring before tuning carries forward into every remaining performance setting left in this module.

batch.size is the very next place that principle gets applied in full.

