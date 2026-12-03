# What if retry causes duplicate payment/order?

*LLD › Transactions*

Difficulty: **Hard** · Read: 10 min · Tags: idempotency, dedup, retry

> Idempotency key per request, deduplication at DB layer with unique constraint, and atomic check-and-insert.

Source: https://algorithmxlr8.io/system-design-scenario/lld-retry-duplicate-payment

#### **Interviewer:**

What if retries cause duplicate payments or duplicate orders?

#### **Himanshu:**

If retries are not handled properly, then the same request may get processed multiple times, which can create duplicate payments, duplicate orders, or repeated operations.

This is a very common problem in distributed systems because retries happen frequently due to:

- network failures
- timeouts
- temporary service issues
- lost responses

So systems should never assume a request will arrive only once.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a user placing an order and making payment.

The backend processes the payment successfully, but before sending the success response back, the network connection breaks.

Now from the user’s side, it looks like the request failed.

So the user clicks the payment button again or the client automatically retries the request.

If the backend processes the retry as a completely new request, then:

- payment may get charged twice
- duplicate orders may get created

This creates serious business and customer trust issues.

#### **Interviewer:**

Why are retries so common in distributed systems?

#### **Himanshu:**

Because failures are normal in distributed environments.

Sometimes:

- APIs timeout
- packets get lost
- services restart
- responses never reach the client

Retries help recover from temporary failures automatically.

But without proper protection, retries can accidentally repeat the same operation multiple times.

#### **Interviewer:**

So how do companies prevent duplicate processing?

#### **Himanshu:**

The most common solution is idempotency.

The idea is simple.

Even if the same request comes multiple times, the final result should happen only once.

Usually this is implemented using a unique transaction ID or idempotency key.

For example:

`payment_101`

Before processing the request, the system checks whether `payment_101` was already completed earlier.

If yes, the system simply returns the previous result instead of processing again.

#### **Interviewer:**

Can database constraints also help?

#### **Himanshu:**

Yes.

Databases often use unique constraints on transaction IDs or order IDs.

So even if two duplicate requests arrive simultaneously, only one insert succeeds.

This helps prevent race conditions during concurrent retries.

#### **Interviewer:**

What if retries are still necessary?

#### **Himanshu:**

Retries are still very important because many failures are temporary.

The goal is not removing retries.

The goal is making retries safe.

That is why retries are usually combined with:

- idempotency
- deduplication logic
- transaction tracking

so repeated execution does not create duplicate side effects.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While handling payment webhooks and asynchronous event processing, I saw situations where the same event was retried multiple times.

Initially, this risked duplicate updates.

We solved it by storing unique event IDs and checking whether an event was already processed before handling it again.

After that, retries became safe and duplicate operations were avoided.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Retries are necessary in distributed systems because failures are unavoidable.

But every retry should be designed assuming the original request may have already succeeded.

That is why idempotency and duplicate protection are extremely important for reliable distributed systems.
