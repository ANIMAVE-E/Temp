# At-least-once

*Kafka A to Z › Message Delivery Semantics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-17-message-delivery-semantics/kafka-a-to-z-at-least-once

What is at-least-once delivery in Kafka. It is a simple rule a consumer or producer can follow. A message must arrive one time or more. It must never arrive zero times.

At-most-once already showed the opposite rule. That rule protected against duplicates and accepted occasional loss. At-least-once flips that completely. It protects against loss and accepts occasional duplicates instead.

This is a trade a team makes on purpose. Nothing here is an accident or a bug. A team picks this rule because losing data costs more than seeing a message twice.

---

## 1. What At-Least-Once Means

Picture an order going through a payment system. Losing that order is a real problem. A customer paid and the system forgot about it. Seeing the same order twice is annoying but fixable.

At-least-once is built for exactly this kind of situation. It puts safety first. A message may show up more than once. That is accepted as the cost of making sure it never disappears.

Most real Kafka applications end up using this guarantee. It matches how people naturally build systems since most engineers process a record first and only confirm it afterward.

The word guarantee can sound stronger than it actually is. Kafka itself does not decide which guarantee a listener gets. A team decides it through a few small choices in configuration and code.

This is also why two listeners inside the same application can follow two different guarantees at once. Nothing about Kafka forces every part of a system to behave the same way.

A notification listener might stay on at-most-once since a missed alert barely matters. A payment listener right next to it in the same codebase might use at-least-once since every payment record truly needs to arrive.

---

## 2. How It Works

Spring Kafka's manual acknowledgment pattern already walked through this exact shape back in Module 14. A listener saves to a database first and only calls acknowledge once that save actually succeeds.

The order of two simple steps decides everything. A consumer can commit its offset first and process second. Or it can process first and commit second. At-least-once always picks the second order.

![A consumer polling a record and processing it before committing the offset while a crash between those two steps causes the record to be redelivered](../images/kafka-a-to-z-at-least-once/1791058897277-366977897.png)

*Processing happens first here. The offset only moves forward once that work is done. A crash right after processing but before the commit means Kafka still thinks the record is unread and sends it again.*

That redelivery is the entire story behind every duplicate under this guarantee. The record was never lost. The consumer simply does not yet know it already did the work once.

Nothing about this redelivery involves a special feature or a hidden setting. Kafka is just doing what it always does. It tracks the last offset it was told was safe to move past and nothing more.

---

## 3. The Duplicate Risk Window

It helps to picture this window as a stopwatch that starts the instant processing ends and stops the instant the commit is confirmed. A crash anywhere on that stopwatch means a duplicate on restart.

There is one small gap in time where a duplicate can actually happen. It sits between the moment processing finishes and the moment the offset commit completes.

![Processing starting then processing finishing then a short risk window where a crash causes redelivery and finally the offset commit completing](../images/kafka-a-to-z-at-least-once/1791058897925-236809562.png)

*A crash inside this window causes a duplicate. A crash anywhere else does not. This window is usually very short and that is why duplicates under at-least-once tend to be rare rather than common.*

A team can shrink this window further by committing offsets as soon as possible after processing instead of waiting to batch several records together before one commit.

> 💡 **Think**
> 
> A consumer processes ten records as one batch and only commits once after all ten finish. If it crashes after record seven what happens to records one through ten on restart.

All ten get redelivered and not just the last three. The offset only moves once the whole batch is confirmed so any crash inside that batch sends the entire group through again.

---

## 4. Producer Side Duplicates

A producer only needs retries turned on for this to matter. Without retries a lost acknowledgment would simply be treated as a failed send and the producer would not try again at all.

Duplicates do not only come from the consumer side. A producer can create one too even when everything on the broker actually worked.

![A producer sending a record with acks all while the broker writes it successfully but the acknowledgment gets lost on the way back so the producer retries and writes the same record again](../images/kafka-a-to-z-at-least-once/1791058897731-984950586.png)

*The broker already saved the message the first time. The producer just never heard back in time. Retries already covered this exact risk back in Module 6 and it is the same at-least-once trade showing up on the sending side.*

A producer using acks zero avoids this specific duplicate entirely since it never waits for an acknowledgment in the first place. That trade only brings back the loss risk At-most-once already described.

---

## 5. At-Most-Once vs At-Least-Once

Neither option is better in some absolute sense. Each one simply protects against a different failure and a team has to decide which failure actually hurts more for a specific piece of data.

Placing both guarantees side by side makes the single real difference between them easy to see.

![At-most-once committing before processing and risking loss compared with at-least-once processing before committing and risking a duplicate instead](../images/kafka-a-to-z-at-least-once/1791058897836-335095042.png)

*One tiny ordering choice decides which guarantee a listener ends up with. Everything else about the two configurations can look almost identical.*

This is worth remembering the next time a listener behaves unexpectedly. Checking whether the commit happens before or after processing is often the fastest way to explain a surprising loss or a surprising duplicate.

---

## 6. Why Idempotency Matters

Think of idempotency as a promise a piece of code makes about itself. Run me once or run me five times on the same input and the end result stays exactly the same.

At-least-once only stays safe when the actual processing logic can run twice on the same record without causing harm. That quality is called idempotency.

Retry handling and DLT consumer and Recovery strategies all pointed toward this same idea earlier in the course. This Module has its own topic coming up named Idempotency and it covers the full pattern in depth.

A simple example helps here. An email service that checks whether a specific order already received a confirmation before sending one again protects itself even if the same event arrives twice.

A database write can follow the same idea using an upsert instead of a plain insert. Writing the same row twice with an upsert simply produces the same final row rather than a second copy.

A message queue consumer updating a shared counter is a case where this gets harder. Adding the same amount twice by mistake actually changes the final number so a naive add is not safe to repeat on its own.

That harder case is exactly what pushes some teams toward storing a record of which specific events already ran rather than trusting the operation itself to be naturally safe to repeat.

---

## 7. When To Use It

A good test is asking one plain question about a piece of data. If this single record vanished tomorrow with nobody noticing until a customer complained would that be a serious problem.

This guarantee fits almost any case where losing a record has a real cost and the processing work can be made safe to repeat.

Order confirmations and payment events and inventory updates are common examples. A missing record in any of these causes a real problem. A rare duplicate usually does not.

The guarantee fits poorly only when a duplicate would cause real damage on its own such as charging a card twice with no safeguard in place. That specific case usually needs the stronger guarantee Exactly-once covers next.

---

## 8. The Email Example

This example is deliberately simple since the point is the pattern and not the specific business. The same shape applies to a shipping notification or a password reset email just as easily.

Picture a service that sends a confirmation email the moment an order finishes. This fits at-least-once well since a missing confirmation upsets a customer far more than an extra one.

![An order confirmation event being read and the email being sent then the offset being committed afterward while a crash right after sending causes the email to go out a second time](../images/kafka-a-to-z-at-least-once/1791058898008-462052479.png)

*A customer getting two copies of the same confirmation is a small annoyance. A customer getting none at all with no proof their order went through is the outcome this guarantee is built to prevent.*

A real email service would likely add one small safeguard on top of this. It would check a sent flag on the order before sending again and turn an occasional duplicate delivery into zero duplicate emails.

---

## 9. Testing It

A good test forces a crash right after processing finishes but before the commit happens and then checks that the record actually comes back on restart.

An integration test running against a real test broker gives the most confidence here. A unit test alone cannot see the actual commit timing the way a full running consumer can.

A second test should run the processing logic twice on the exact same record and confirm nothing breaks. That second test is really checking the idempotency half of the whole picture.

Both tests matter on their own. The first proves Kafka actually redelivers as expected. The second proves the application code survives that redelivery without creating a second real-world effect.

---

## 10. Common Mistakes

The biggest mistake is assuming this guarantee alone solves everything. It only promises delivery. The actual safety against duplicates still has to live inside the processing code.

Another common mistake is picking this guarantee without ever checking what the business actually needs. A quick conversation with whoever owns the data usually settles the question quickly.

A related mistake is writing idempotent logic once and never testing it directly. A team that only tests the happy path often misses the exact case this whole guarantee exists to protect against.

A second mistake is treating a duplicate as a sign something broke. A rare duplicate here is expected behavior and not a bug report waiting to happen.

A third mistake is copying idempotency logic from one listener to another without checking whether the new listener's actual operation is safe to repeat in the exact same way as the first.

---

## 11. Where This Fits

At-most-once accepted loss to avoid duplicates. At-least-once accepts duplicates to avoid loss. Exactly-once comes next and tries to avoid both at the same time.

Every topic in this Module after this one stands on the same simple question. What matters more for this specific piece of data: never losing it or never seeing it twice.

Holding that question in mind makes the rest of the Module much easier to follow since every new idea is really just a different answer to it.

---

## 12. Quick Recap

At-least-once processes a record before committing its offset. Nothing gets lost. A rare duplicate can happen if a crash lands in the short gap between processing and commit.

The same idea applies on the producer side whenever retries are turned on alongside acks all.

This guarantee only stays safe alongside idempotent processing logic. The Idempotency topic later in this Module covers that pairing in full.

---

## 13. Common Questions

#### 1. Is at-least-once the most common choice in real systems

Yes. It fits naturally with manual acknowledgment and only needs idempotent logic rather than a harder mechanism.

#### 2. Does batch consumption change this guarantee

No. The same rule applies to a whole batch. A crash before the batch commits redelivers the entire batch again.

#### 3. Can a duplicate be caught after it happens

Often yes if the processing logic checks a unique key first. That exact pattern is what the Idempotency topic covers.

#### 4. Does this guarantee block using non blocking retry from Module 16

No. The two ideas work fine together. A listener can use non blocking retry while still processing before it commits.

#### 5. Is a duplicate always visible to the end user

Not always. Good idempotent logic often absorbs a duplicate quietly before it ever reaches the user.

#### 6. Does increasing consumer instances change the duplicate risk

No. The risk still comes from the gap between processing and commit on whichever instance happens to own a given partition at the time.

#### 7. Can a listener switch from at-most-once to at-least-once later

Yes. It usually just means reordering the commit relative to processing and adding idempotent logic if it was not there already.

---

At-least-once trades an occasional duplicate for a strong promise that nothing is ever lost. Exactly-once comes next and goes after both guarantees together.

The pairing between this delivery promise and idempotent code is the real takeaway here. One without the other leaves a real gap somewhere in the system.

