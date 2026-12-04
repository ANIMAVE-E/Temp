# Synchronous send

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-synchronous-send

Sending messages traced the five step journey a record takes on its way out of a producer. This topic zooms into the one specific choice that comes right after that journey finishes. What do you actually do with the future send just handed you.

Calling get on that future is the synchronous calling pattern this entire topic covers. It looks simple in code and it genuinely is simple. The real skill is knowing exactly when reaching for it actually makes sense.

None of what follows requires memorizing new Kafka concepts. It requires applying everything already covered about the producer's internal architecture to one specific everyday coding decision.

---

## 1. What Synchronous Send Means Here

This topic is about one specific calling pattern. Calling get directly on the future send returns rather than letting that future resolve on its own timeline through a callback.

In plain terms think of this as choosing to stand at the counter and wait for your order rather than taking a buzzer and walking away. Both get you the same order eventually. Only your own experience of waiting differs.

Keep that image in mind through the rest of this topic since nearly every section here really just examines one specific consequence of choosing to stand and wait.

---

## 2. How Calling get Actually Works

The pattern itself is short. Call send. Immediately call get on the future it returns. Your thread now blocks right there until an answer is actually known one way or another.

![send returning a future then get being called on it blocking the calling thread until it unblocks with RecordMetadata or throws an exception](../images/kafka-a-to-z-synchronous-send/1789191541492-285661349.png)

*Only one of two outcomes is possible once get finally unblocks. A concrete successful result or a thrown exception describing what went wrong.*

If the record is eventually acknowledged successfully get returns a RecordMetadata object naming the exact partition and offset the record actually landed on. This is genuinely useful information a purely async fire and forget call never hands back this directly.

If the record ultimately fails for any reason at all (whether a broker rejection or an exhausted retry budget) get throws the underlying exception directly on your calling thread exactly where you called it. This makes failure handling feel just like ordinary synchronous code.

This is genuinely the appeal of this pattern. It turns an asynchronous operation back into something that reads and behaves like an ordinary blocking function call. Many developers find that easier to reason about at first glance.

That familiarity is real and worth acknowledging honestly rather than dismissing. The rest of this topic is about knowing when that comfort is worth its real cost and when it genuinely is not.

Every remaining section walks through one specific angle of that same underlying tradeoff between comfortable simplicity and real production throughput.

---

## 3. Where This Pattern Genuinely Fits Well

Synchronous send is not a mistake to avoid entirely. It is the right tool for a specific narrow set of situations worth naming clearly.

![Synchronous send fitting well for a one time setup or initialization message a test asserting on the exact outcome and a step that genuinely must confirm before the next step runs](../images/kafka-a-to-z-synchronous-send/1789191541791-711432941.png)

*Every one of these situations shares one trait. They only ever happen rarely rather than on every single message a system produces.*

A one time setup or initialization message produced once when an application starts rather than continuously during normal operation is a natural fit since there is no meaningful throughput to protect and confirming success before continuing genuinely matters.

A test asserting directly on exactly what partition and offset a specific message landed on benefits from this pattern since the test needs a concrete known result immediately rather than a future that might resolve after the test has already finished checking.

A small operational script run manually by an engineer investigating an incident also benefits well from this pattern since the person running it genuinely wants to see the outcome immediately rather than continuing on without knowing whether the action actually succeeded.

A workflow step that genuinely cannot proceed until a specific message is confirmed delivered (such as writing an audit record before allowing a sensitive operation to continue) is exactly the case where waiting is not overhead. It is the actual correctness requirement.

---

## 4. The Real Throughput Cost Of Using This Pattern Casually

Reaching for get after every single send in a loop feels natural to write but quietly destroys nearly everything the producer batching topic's entire design exists to provide.

![Calling send then get repeatedly one record at a time collapsing to one record per network round trip compared to calling send many times without get in between letting many records batch together for far higher throughput](../images/kafka-a-to-z-synchronous-send/1789191541706-944463366.png)

*Blocking after every single send forces one round trip per message. Not blocking lets many messages share one much more efficient round trip.*

Calling get immediately after every send effectively forces the Sender thread to finish handling that exact record before your loop even sends the next one since your own thread is blocked waiting the entire time in between.

This defeats linger.ms and batch.size almost entirely. Both settings exist specifically to let multiple records accumulate together before one network trip. A tight send then get loop simply never gives them that chance to accumulate at all.

Every batch effectively ends up holding exactly one record under this pattern regardless of how generously batch.size and linger.ms were originally configured which makes tuning those two settings pointless as long as this pattern remains in place.

The real world throughput difference here is not subtle. Teams that accidentally write this pattern into a bulk import or a high volume pipeline often see throughput drop by an order of magnitude compared to the same code without the get call in the loop.

Measuring actual throughput before and after removing get from a suspect loop is often the fastest way to confirm this exact diagnosis rather than debating it in the abstract without any concrete numbers to point to.

---

## 5. Timeout Handling With get

Calling get without any argument waits indefinitely which is rarely what you actually want in real production code since a stuck broker or a network partition should never be allowed to hang your application forever.

![get called with a timeout either receiving a broker response in time or having the timeout elapse first and throwing a timeout exception instead](../images/kafka-a-to-z-synchronous-send/1789191541869-124832671.png)

*Passing an explicit timeout turns an unbounded indefinite wait into a bounded one with a clear predictable upper limit.*

Most client libraries let get accept an explicit timeout duration after which it throws a timeout specific exception rather than continuing to wait forever if a broker genuinely never responds in time.

Choosing this timeout value deliberately informed by delivery.timeout.ms (the producer retries topic covers it in depth later in this module) keeps a synchronous send call bounded and predictable rather than an open ended risk hiding inside otherwise ordinary looking code.

> **A get timeout does not cancel the underlying send attempt**
> 
> Timing out on get simply means your calling thread stops waiting. The underlying record may still eventually succeed or fail on its own separate timeline governed by the producer's own internal retry and delivery timeout settings. A get timeout is purely about how long your own code chooses to wait and not about the actual fate of the record itself.

---

## 6. The Classic Tight Loop Anti Pattern

The single most common real mistake involving synchronous send is writing exactly this pattern inside a loop meant to send a large volume of records quickly.

![A bulk import loop calling send then get for every single record causing throughput to collapse to one record per network round trip](../images/kafka-a-to-z-synchronous-send/1789191541926-620486762.png)

*This pattern looks completely reasonable in code review while quietly destroying the exact throughput the surrounding system actually needs.*

A developer writing a bulk import naturally reaches for a simple loop calling send followed immediately by get for each record since it reads clearly and handles errors right where they occur without realizing the real performance cost until load testing reveals it later.

The fix is almost always the same. Send every record without calling get in the loop at all then either call flush once at the very end or rely on callbacks to catch individual failures. This is exactly the pattern the asynchronous send topic covers next.

---

## 7. Synchronous Send And Producer Idempotence Together

It is worth being precise about how this calling pattern interacts with idempotence and retries since a common misconception assumes calling get somehow makes retries unnecessary.

get simply waits for whatever the producer's internal retry logic eventually decides. If a retry succeeds after one or two attempts get still ultimately returns success. It never bypasses or shortens the retry process happening underneath it.

This means a synchronous send call can genuinely take longer than expected if the underlying record needed several retries before finally succeeding. This is worth remembering when reasoning about how long a specific get call might realistically take under real conditions.

---

## 8. Combining Synchronous Send With A Sequential Workflow

A specific pattern worth naming directly uses synchronous send repeatedly in sequence when a workflow genuinely needs each step's message confirmed before the next step's message is even constructed.

This looks like an ordinary loop where each iteration calls send then get before moving to the next iteration which deliberately trades away all batching efficiency in exchange for a strict guarantee that step two never even begins until step one is fully confirmed.

This pattern is not the anti pattern this topic already warned about since it is applied deliberately for a genuine sequential dependency rather than accidentally applied to unrelated independent messages that never actually needed this strict ordering guarantee.

A real example is a multi step provisioning workflow where step two genuinely cannot begin until step one's completion event has been durably recorded. This makes the throughput cost of this pattern a deliberate accepted tradeoff rather than an accidental performance regression.

---

## 9. A Worked Example Choosing Correctly Between The Two Patterns

Continuing the same customer-482 order update example sending messages already introduced shows exactly where synchronous send fits and where it clearly does not.

Applying the earlier fits well checklist to both messages before writing a single line of code settles the question cleanly rather than leaving it to whichever pattern happened to be top of mind while writing the surrounding code.

A service producing a routine stream of order update events at high volume should never call get after every single send since throughput genuinely matters here and the earlier anti pattern would apply directly.

That same service producing one single critical audit record confirming a large financial transaction was recorded correctly is exactly the case where calling get once and waiting for that one specific confirmation is the right and deliberate choice.

Both messages might even travel through the exact same producer instance in the exact same application. The pattern each one uses depends entirely on the message's own purpose rather than on which producer happens to be sending it.

Notice the deciding factor is never the code pattern itself. It is always the actual real world requirement behind that specific message. This is exactly the same lens the earlier fits well section already applied.

---

## 10. Testing Code That Uses Synchronous Send

Code written around this pattern is genuinely straightforward to test since it behaves like ordinary blocking code rather than something requiring special asynchronous test infrastructure.

The mock producer implementation the producer API topic already covered typically completes its returned future immediately allowing a test calling get on it to receive a result right away without any real waiting or asynchronous coordination needed at all.

This makes synchronous send genuinely pleasant to write tests around compared to asynchronous patterns which often need more careful test infrastructure to reliably wait for a callback or a future to actually resolve before an assertion runs.

A test suite exercising a genuinely sequential workflow specifically benefits from this since each step's synchronous send call gives the test a clear natural checkpoint to assert against before moving on to verifying the next step.

---

## 11. Common Synchronous Send Mistakes

- Calling get after every single send inside a high volume loop without realizing the throughput cost
- Calling get with no timeout at all letting a stuck broker hang the calling thread indefinitely
- Using synchronous send purely out of habit rather than because a specific message genuinely needs confirmed delivery before continuing
- Assuming a get timeout cancels the underlying send attempt rather than simply stopping your own thread from waiting further

Every one of these traces back to reaching for the simplest looking code pattern without first asking whether this specific message actually needs the guarantee synchronous send provides.

A short question worth asking before writing any send call at all covers most of this ground on its own. Does the next line of code genuinely need to know this message succeeded before it can safely run.

---

## 12. Quick Answers To The First Questions

#### 1. Does synchronous send provide a stronger delivery guarantee than asynchronous send

No. The actual delivery guarantee comes entirely from acks and idempotence settings exactly as earlier topics already covered. Synchronous send only changes when your code learns the outcome and not what that outcome actually is.

#### 2. Can multiple threads each call synchronous send on the same shared producer safely

Yes exactly as the producer architecture topic already established about thread safety. Each thread simply blocks on its own future independently without interfering with any other thread's own send and get calls.

#### 3. Is there ever a middle ground between fully synchronous and fully asynchronous sending

Yes. A common pattern sends many records without blocking at all and then calls get just once on the very last one. This effectively confirms the whole batch completed without paying the per message blocking cost for every single record along the way.

#### 4. Does calling get affect what a registered callback receives

No. A callback registered on a send call still fires independently regardless of whether get is also called on that same future. The two mechanisms simply offer two different ways of learning about the exact same eventual outcome.

#### 5. Does synchronous send behave differently when the producer has enable.idempotence set to false

The blocking behavior of get itself stays the same either way. What differs is the underlying delivery guarantee that eventually determines what result get actually returns. This is exactly the distinction the message ordering topic already drew between idempotent and non idempotent producers.

#### 6. Should synchronous send ever be used for the very first message an application sends at startup

This is often a genuinely reasonable use case since confirming the producer and the connection to the cluster actually work correctly before an application accepts real traffic is exactly the kind of one time confirmation this pattern suits well.

#### 7. Does synchronous send work differently for a record with an explicit partition override versus one without

No difference at all in blocking behavior. The explicit partition override this producer record topic already covered simply determines where the record eventually lands. It has no bearing on how or when get eventually resolves.

#### 8. Does the throughput cost of synchronous send matter for a genuinely low volume producer

Much less so. A producer sending only a handful of messages per minute rarely notices the batching efficiency this topic warns about losing since there was never much batching opportunity to lose in the first place.

#### 9. Can a synchronous send call be retried manually by application code if get throws

Technically yes though this is rarely the right response since the producer's own internal retry logic already attempted this before ever surfacing the exception to your code. A manual application level retry on top of that usually just duplicates work the producer already gave up on doing safely.

---

**Key Takeaways**

- Calling get on the future send returns blocks the calling thread until a concrete result or an exception is actually known.
- This pattern genuinely fits one time setup messages tests needing an immediate concrete result and steps that must confirm delivery before continuing.
- Calling get after every single send in a loop defeats batching almost entirely and can drop real throughput by an order of magnitude.
- Passing an explicit timeout to get turns an unbounded indefinite wait into a bounded predictable one informed by delivery.timeout.ms.
- A get timeout only stops your own thread from waiting further. It never cancels or changes the underlying record's own fate.
- The classic tight loop anti pattern is exactly a bulk operation calling send then get for every single record quietly collapsing throughput to one record per round trip.
- The right choice between synchronous and asynchronous sending always follows from the specific message's actual real world requirement rather than personal coding preference.
- Synchronous send never provides a stronger delivery guarantee on its own. It only changes when your code learns about whatever outcome the acks and idempotence settings already determined.

