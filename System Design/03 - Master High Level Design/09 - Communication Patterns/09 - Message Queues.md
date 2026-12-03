# Message Queues

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/message-queues

You click place order on a shopping site and the confirmation appears instantly. Behind that single click, a lot has to happen: charge the card, reserve stock, send an email, update analytics, notify the warehouse. If your server tried to do all of that before answering you, the page would hang for seconds.

Instead, the server does the essential part, then drops the rest of the work into a queue and replies right away. Other services pick up that work and finish it in the background. You never wait, and the slow tasks still get done.

It is the same idea as a ticket rail in a busy kitchen. Waiters clip order tickets to the rail and go back to their tables, and cooks take tickets off the rail when they are free. Neither waits for the other, and no order is forgotten.

Message queues are one of the most useful building blocks in all of backend design, which is why they appear in almost every large system and nearly every system design interview.

That queue in the middle is a message queue. It is a buffer that lets one part of a system hand work to another without the two having to run at the same speed, or even at the same time.

![A message queue buffers work so the producer never waits on the consumer](../images/message-queues/1785396028624-117712207.png)

---

## 1. What a Message Queue Is

A message queue is a component that stores messages sent by one part of a system until another part is ready to process them. The sender puts a message in, the receiver takes it out later, and the queue holds it safely in between.

A message is just a small package of data describing something to do or something that happened, for example send a receipt for order 123, or resize this uploaded image. It is usually a small JSON payload.

The whole point is that the sender and the receiver are decoupled. The sender does not call the receiver directly and does not wait for it. It simply leaves a message and moves on, trusting that the message will be processed.

- A buffer: messages wait in the queue until a consumer is ready
- Asynchronous: the sender does not wait for the work to finish
- Decoupling: the sender and receiver do not need to know or wait for each other
- Durable: a good queue keeps messages safe even if a consumer is temporarily down

> **The one line version**
> 
> A message queue lets one service hand work to another by leaving a message, so the two can run at their own pace and never block each other.

A message itself is deliberately small. It usually carries an id, a type, a timestamp, and a small body describing the work, often as JSON. Heavy data like a large file is stored elsewhere, and the message just references it.

Keeping messages small is a real rule. Queues are for coordination, not for shipping big blobs, so you pass a pointer such as a file location rather than the file itself.

You will hear a message called an event, a task, or a job depending on context, but the mechanics are the same: a small unit of work or news placed on a queue.

If a message is ever lost or duplicated, it is far cheaper to handle when it is small and self describing, another reason to keep them lean.

That decoupling in time is the essence of the whole idea, and everything else on this page builds on it.

---

## 2. Why Message Queues Exist

Imagine building the order flow without a queue. Your order service would call the payment service, then the email service, then the warehouse service, one after another, and only reply to the user once all of them returned.

This direct, synchronous approach has three big problems. It is slow, because the user waits for every step. It is fragile, because if the email service is down, the whole order fails even though the payment succeeded. And it is tightly coupled, because the order service has to know about every other service.

A queue fixes all three at once. The order service does the critical work, drops messages for the rest, and returns immediately. The email and warehouse services consume those messages when they can. If one is down, its messages simply wait in the queue and are processed when it recovers.

- Speed: the user gets a fast response while slow work happens later
- Resilience: if a consumer is down, messages wait instead of being lost
- Decoupling: services communicate through the queue, not direct calls
- Load smoothing: a sudden spike of work piles up in the queue instead of crashing the consumer

That last point, load smoothing, is subtle but powerful. If ten thousand orders arrive in a burst, the queue absorbs them and the consumers work through the backlog at a steady rate. Without a queue, the spike would hit the services directly and could take them down.

> **Async is the theme**
> 
> A message queue is really a tool for turning synchronous, blocking work into asynchronous, background work. That single shift is what buys you speed, resilience, and smoother load.

There is a useful way to picture the difference. Synchronous is a phone call, you both have to be present and you wait for the other to finish. Asynchronous through a queue is a text message, you send it and carry on, and the other side reads it when they can.

This is why queues are the backbone of event driven and microservice systems. Services drop messages and react to messages, rather than calling each other directly and waiting.

The cost is that the work becomes eventually consistent. The email is not sent the instant you order, it is sent moments later, and for background tasks that tiny delay is invisible and completely acceptable.

---

## 3. Producers, Consumers, and the Broker

Three roles make up any message queue system, and naming them precisely keeps everything clear.

![A producer sends to the broker, a consumer receives, and then acknowledges](../images/message-queues/1785278764022-38232967.png)

- Producer: the service that creates and sends messages into the queue
- Consumer: the service that receives messages and does the work
- Broker: the system that runs the queue, stores the messages, and delivers them, such as RabbitMQ or Amazon SQS

The broker is the trusted middleman. It accepts a message from a producer, keeps it safely, hands it to a consumer when one is ready, and only removes it once the consumer confirms the work is done.

That confirmation is called an acknowledgement, and it is the heart of reliable queuing. The broker does not delete a message when it delivers it, only when the consumer acknowledges it. If the consumer crashes before acknowledging, the broker gives the message to someone else, so no work is lost.

> **Why the broker matters**
> 
> The broker is what makes a queue reliable rather than just a list. It persists messages, tracks who has what, and redelivers anything that was not acknowledged, so a crash never silently drops work.

Consumers receive messages in one of two ways. In a pull model the consumer asks the broker for the next message when it is ready, which paces the work to what the consumer can handle. In a push model the broker sends messages to the consumer, which is faster but can overwhelm a slow consumer without flow control.

Most modern systems use pull, or push with a limit on how many unacknowledged messages a consumer may hold at once, so a worker is never buried under more than it can process.

A single broker can host many queues, one per kind of work, so emails, image jobs, and analytics events each flow through their own queue with their own consumers.

Think of the three roles as sender, post office, and recipient. The post office holds the letter safely and makes sure it is delivered, even if the recipient is out when it first arrives.

---

## 4. How a Message Flows

Following one message from end to end ties the roles together.

![The full path: send, store, deliver, process, acknowledge, and redeliver on failure](../images/message-queues/1785396028629-180764391.png)

1. The producer sends a message to the broker and immediately moves on
2. The broker stores the message durably so it survives a restart
3. When a consumer is ready, the broker delivers the message to it
4. The consumer processes the message, doing the real work
5. The consumer acknowledges success, and the broker removes the message
6. If the consumer fails or never acknowledges, the broker redelivers the message later

This send and forget style is what makes the producer fast. From its point of view, the job is done the instant the broker accepts the message, even though the real work happens later in a consumer.

And because the broker only deletes on acknowledgement, a failure at any point simply means the message is tried again. That is the foundation of the reliability guarantees we look at shortly.

Durability is what separates a real queue from an in memory list. A good broker writes messages to disk or replicates them across nodes, so a broker restart or crash does not lose the backlog.

Producers and consumers often work in batches for efficiency. Sending or fetching a hundred messages in one call is far cheaper than a hundred separate round trips, which matters a lot at high throughput.

This is also why a queue survives a consumer outage. The messages sit safely in the broker, and when the consumer returns it simply resumes draining the backlog as if nothing happened.

---

## 5. Point-to-Point vs Publish-Subscribe

There are two fundamental messaging patterns, and it is important not to confuse them.

A message queue is point to point. Each message is delivered to exactly one consumer. If three workers are reading from the same queue, any given message goes to only one of them. This is perfect for distributing work, since each task should be done once.

Publish subscribe is different. A message, often called an event, is delivered to every interested subscriber, so all of them get a copy. This is for broadcasting news, where many parts of the system need to react to the same event.

- Point to point queue: one message, one consumer, ideal for work distribution
- Publish subscribe: one event, many subscribers, ideal for broadcasting

This page focuses on the point to point queue, the work distribution model. Publish subscribe has its own dedicated page, because the fan out to many subscribers brings its own patterns and tradeoffs.

> **Do not mix them up**
> 
> If the same message must be handled once, you want a queue. If many independent services each need to know about an event, you want publish subscribe. Choosing wrong leads to either duplicated work or missed reactions.

You can also combine the two patterns. A publish subscribe system can deliver an event to several queues, one per interested service, and each service then drains its own queue with competing consumers. This gives broadcast at the top and work distribution underneath.

This fan out to per service queues is a very common shape in large systems, because it gives each team an independent, retryable stream of exactly the events they care about.

Some systems blur the line and offer both models in one product, which is why it is worth asking, for any given message, should this be handled once or by everyone.

In short, one delivery per message means a queue, and one delivery per subscriber means publish subscribe.

---

## 6. Competing Consumers and Scaling

One of the best features of a queue falls out naturally from the point to point model: you can scale processing just by adding more consumers.

![Many workers read from one queue, and each message goes to exactly one of them](../images/message-queues/1785278767295-204495912.png)

This is the competing consumers pattern. Several workers all read from the same queue, and the broker hands each message to just one of them. Add more workers and the queue drains faster, remove some and it drains slower. The work spreads across whoever is available.

- Scale out by adding workers, with no change to the producer
- Automatic load balancing, since each worker pulls the next message when it is free
- Fault tolerance, because if one worker dies, its unacknowledged messages go to the others
- Elasticity, since you can add workers during a spike and remove them when it passes

This is why queues are the backbone of background job systems. A single queue of image resize tasks can be drained by one worker or by fifty, and you tune the number to match the load. The producer never knows or cares how many workers there are.

A key tuning knob here is prefetch, or concurrency, which controls how many messages a single worker handles at once. Set it too low and a worker sits idle waiting, set it too high and it takes on more than it can process.

This model also enables autoscaling. Because the queue depth directly reflects how far behind you are, you can automatically add workers when the backlog grows and remove them when it shrinks, matching capacity to demand.

There is a natural limit though. Adding workers only helps until a shared downstream, like a database, becomes the bottleneck. Past that point, more workers just pile pressure on the real constraint.

---

## 7. Delivery Guarantees

When a message travels over a network and consumers can crash, you have to decide what happens in the messy cases. This is captured by three delivery guarantees.

| Guarantee | Meaning | Cost |
|---|---|---|
| At most once | Deliver and forget, a message may be lost | Fast, no retries, but can drop work |
| At least once | Retry until acknowledged, may deliver twice | Common default, needs idempotent consumers |
| Exactly once | Never lost and never duplicated | Hardest and slowest, needs dedup and coordination |

At most once is the weakest. The broker sends a message and does not track it, so if the consumer crashes, the message is simply gone. It is fast but only acceptable when losing a message now and then does not matter.

At least once is the practical default for most systems. The broker keeps retrying until it gets an acknowledgement, so nothing is lost, but a message can be delivered more than once if an acknowledgement is delayed or lost. This means duplicates are normal and your consumer must cope with them.

Exactly once is the dream, every message processed once and only once. It is genuinely hard, because it needs deduplication and careful coordination, and it is often slower. Many systems approximate it by using at least once delivery plus idempotent consumers, which gives the same end result more simply.

> **The rule to remember**
> 
> Most real systems are at least once, so assume every message can arrive more than once and make your consumers idempotent. That single habit turns duplicates from a bug into a non issue.

It is worth being blunt about exactly once. In a distributed system with failures, true exactly once delivery is effectively impossible. What systems actually provide is exactly once processing, achieved by at least once delivery plus a consumer that deduplicates. The message may arrive twice, but its effect happens once.

So when a product advertises exactly once, it almost always means this: reliable delivery plus deduplication, not a magic guarantee that a message is physically delivered a single time.

The practical takeaway is to stop chasing perfect exactly once delivery and instead make processing idempotent, which reaches the same outcome with far less complexity.

---

## 8. Acknowledgements, Retries, and Visibility Timeout

The acknowledgement is the mechanism that makes at least once delivery work, so it is worth understanding the details.

When a consumer takes a message, the broker does not delete it. Instead it hides the message from other consumers for a while, a period called the visibility timeout, and waits for an acknowledgement. If the consumer acknowledges in time, the message is deleted. If it does not, the broker assumes the consumer failed and makes the message visible again for someone else.

- A consumer acknowledges only after the work is truly done, not when it receives the message
- The visibility timeout must be longer than the work usually takes, or the message gets redelivered while still being processed
- A failed or crashed consumer simply never acknowledges, so the message is retried automatically
- Retries usually back off, waiting longer between attempts so a struggling consumer is not hammered

Getting the visibility timeout right is a common source of bugs. Set it too short and slow tasks get processed twice because the broker redelivers them mid work. Set it too long and a genuinely failed message takes ages to be retried.

> **Acknowledge at the end**
> 
> Always acknowledge after the work succeeds, never before. Acknowledging on receipt means a crash mid processing loses the message, which defeats the whole point of the queue.

A consumer can also explicitly reject a message, sometimes called a nack, to say I cannot handle this. Depending on the setting, the broker then requeues it for another attempt or sends it straight to the dead letter queue.

For genuinely long tasks, some brokers let a consumer extend the visibility timeout while it works, a kind of heartbeat that says I am still processing, do not redeliver this yet.

The safe default is manual acknowledgement after success, plus a visibility timeout comfortably larger than your typical processing time, with a little headroom for the slow cases.

Getting acknowledgement and timeouts right is most of what makes a queue based system reliable in practice.

---

## 9. Dead Letter Queues and Poison Messages

Retrying is good, but some messages can never succeed. Maybe the payload is malformed, or it references something that no longer exists. Such a message is called a poison message, and if you retry it forever it will loop endlessly and block or waste your workers.

![After enough failed attempts, a message is moved to a dead letter queue instead of retried forever](../images/message-queues/1785396028627-809601096.png)

The solution is a dead letter queue, or DLQ. After a message has failed a set number of times, the broker stops retrying it and moves it to a separate queue instead. There it waits, out of the way, until a human or a special process looks at it.

- A DLQ catches messages that repeatedly fail, so they stop blocking normal processing
- It preserves the failed messages instead of losing them, so you can investigate
- You set a maximum retry count, after which a message is dead lettered
- Alerting on the DLQ tells you when something is going wrong, since a healthy system rarely dead letters

A DLQ is both a safety valve and a monitoring tool. It keeps one bad message from clogging the pipeline, and a sudden rise in dead lettered messages is an early warning that a consumer has a bug or a dependency is broken.

Once a problem is fixed, most systems let you redrive the dead letter queue, sending its messages back to the main queue to be processed again. So a DLQ is not a graveyard, it is a holding area for messages that can often be recovered.

Because a healthy system dead letters almost nothing, an alert on any DLQ activity is one of the highest signal alerts you can set up.

It helps to include enough context in each message, such as why it was created and when, so a message sitting in the DLQ can be understood and fixed without guesswork.

---

## 10. Ordering and Idempotency

Two subtle issues come up again and again with queues, and interviewers love them: ordering and duplicates.

Ordering is not guaranteed by default in many queues, especially once you have multiple competing consumers. Two messages sent in order can be processed out of order, because different workers pick them up and finish at different times. If order matters, you need a queue that supports ordering, often by grouping related messages so they go to the same consumer in sequence.

Duplicates come from at least once delivery. Because a message can be delivered more than once, a consumer that is not careful might charge a customer twice or send two emails. The fix is idempotency: design the consumer so that processing the same message twice has the same effect as processing it once.

**javascript**

```javascript
// idempotent consumer: key off a unique message id
if (await alreadyProcessed(message.id)) {
  return ack(message); // duplicate, safely ignore
}
await doWork(message);
await markProcessed(message.id);
ack(message);
```

Between ordering and idempotency, idempotency is the more important habit, because at least once delivery makes duplicates a certainty at scale. Ordering matters only for some workloads, but duplicates can hit any of them.

When ordering truly matters, the usual approach is to preserve order only within a group of related messages, not globally. A FIFO queue or a partitioned log routes all messages with the same key, such as one customer id, to the same consumer in order, while different keys are still processed in parallel.

This is a smart compromise: you get the ordering you actually need, per entity, without giving up the parallelism that makes queues scale.

If you truly need strict global ordering across everything, you usually give up parallelism and use a single consumer, which is why global ordering is best avoided unless the domain genuinely demands it.

---

## 11. Popular Message Queues

The concepts are universal, but it helps to know the common systems and where each fits.

| System | Style | Notable for |
|---|---|---|
| RabbitMQ | Traditional broker | Flexible routing, mature, feature rich |
| Amazon SQS | Managed queue | Simple, serverless, at least once |
| Kafka | Log based stream | Very high throughput, retains messages |
| Redis | In memory | Lightweight lists and streams, very fast |
| ActiveMQ | Traditional broker | Enterprise Java and JMS |

RabbitMQ and SQS are classic message queues in the sense of this page, delivering each message to one consumer. RabbitMQ gives you rich routing and runs anywhere, while SQS is fully managed so you never operate a server.

Kafka is a little different. It is a distributed log rather than a traditional queue, built for enormous throughput, and it keeps messages around so they can be reread. It shows up more in the publish subscribe and streaming world, but it is often used for queue like work too.

> **Managed versus self hosted**
> 
> If you do not want to operate messaging infrastructure, a managed service like SQS removes the operational burden entirely. Self hosted options like RabbitMQ give more control and features at the cost of running them yourself.

A rough way to choose: reach for a traditional queue like RabbitMQ or SQS when you want work distribution with per message acknowledgement and dead letter queues. Reach for a log like Kafka when you need very high throughput, replay of past messages, or many independent consumers reading the same stream.

Many large systems use both, a log for high volume event streams and a traditional queue for discrete background jobs, because they are genuinely good at different things.

Redis is the lightweight option worth knowing. Its lists and streams make a fast, simple queue when you already run Redis and do not need the durability guarantees of a dedicated broker.

---

## 12. When to Use a Message Queue

A message queue is the right tool whenever work can happen in the background, or whenever you want to decouple services from each other.

- Background jobs, like sending emails, generating reports, or processing images
- Smoothing spikes, so a burst of work is absorbed instead of overwhelming a service
- Decoupling services, so they communicate through the queue instead of direct calls
- Retrying unreliable work, since the queue redelivers until it succeeds
- Long running tasks that should not block a user request

It is the wrong tool when you need an immediate answer. If the caller must have the result right now, such as fetching a users profile to render a page, a normal synchronous request is correct. A queue is for work whose result the caller does not need to wait for.

> The test is simple: if the caller needs the result now, call directly. If the work can finish later without the caller waiting, use a queue.

Queues also unlock whole architectures. Event driven systems, where services emit and react to events, are built on messaging, and they let you add new consumers of an event without touching the producer at all.

That extensibility is a quiet superpower. You can bolt a new feature, like analytics or a fraud check, onto an existing flow just by consuming its messages, with zero changes to the code that produces them.

The flip side is that every queue is one more thing to run, monitor, and reason about, so you add them where the decoupling earns its keep, not everywhere by default.

---

## 13. Common Mistakes and Challenges

Queues are powerful but they introduce their own failure modes, and most trouble comes from a handful of them.

- Acknowledging before the work is done, so a crash loses the message
- Assuming exactly once delivery and skipping idempotency, so duplicates cause double effects
- A visibility timeout shorter than the work, causing the same message to be processed twice
- No dead letter queue, so a poison message retries forever and blocks the pipeline
- Assuming ordering when the system does not guarantee it
- Ignoring the queue depth, so a slow consumer lets a backlog grow unnoticed until it is a crisis

Notice how many of these trace back to the same root: at least once delivery and the possibility of failure. Design for duplicates, monitor the queue depth, and use a dead letter queue, and most of these problems disappear.

> **Watch the queue depth**
> 
> The single most useful metric is how many messages are waiting. A steadily growing queue means consumers cannot keep up, and it is your earliest warning of trouble, long before users notice.

One more antipattern deserves a mention: using a queue as a database. A queue is for messages in motion, not long term storage or querying. If you find yourself wanting to search or update messages sitting in a queue, you probably need a database, with the queue only carrying the notifications.

Similarly, avoid putting large payloads in messages. Store the big data elsewhere and pass a reference, or a slow, bloated queue becomes its own bottleneck.

---

## 14. HLD Interview: How to Talk About This

When a design has slow work, spiky load, or services that should not depend on each other directly, a message queue is the answer, and the interviewer wants the reliability reasoning.

**Lead with decoupling:** I use a queue so the producer does its critical work, drops a message, and returns fast, while consumers handle the rest in the background at their own pace.

**Assume at least once:** I make consumers idempotent by keying off a message id, because at least once delivery means duplicates are normal.

**Scale with competing consumers:** I add more workers reading the same queue to process faster, which also gives automatic load balancing and fault tolerance.

**Plan for failure:** I set a sensible visibility timeout, acknowledge only after success, use a dead letter queue for poison messages, and monitor queue depth to catch a backlog early.

**Show the tradeoff:** I acknowledge that a queue adds a moving part and eventual consistency, so I use it where async work and decoupling are worth it, and keep truly interactive requests synchronous.
