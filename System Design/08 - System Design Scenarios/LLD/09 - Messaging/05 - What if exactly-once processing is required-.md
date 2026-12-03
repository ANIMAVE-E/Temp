# What if exactly-once processing is required?

*LLD › Messaging*

Difficulty: **Hard** · Read: 10 min · Tags: exactly-once, outbox, kafka-transactions

> Transactional outbox pattern, Kafka transactions, idempotent consumers, and two-phase commit trade-offs.

Source: https://algorithmxlr8.io/system-design-scenario/lld-exactly-once-needed

#### Interviewer:

What if exactly-once processing is required?

#### Himanshu:

Exactly-once processing means the same operation should happen only one time, even if the request reaches the system multiple times.

This becomes very important in systems like payment systems, banking applications, ticket booking, or order processing because duplicate processing can create serious problems.

For example, if the same payment gets processed twice, the customer may get charged two times. So in distributed systems, we should never assume a request will come only once.

#### Interviewer:

Can you explain this with a simple real-world example?

#### Himanshu:

Sure.

Imagine you are sending ₹5000 to your friend using a banking app.

You click the “Send Money” button.

Now internally, the backend processes the payment successfully and transfers the money.

But before the success response reaches your phone, the internet connection suddenly breaks.

Now from the user’s side, it looks like the payment failed because no success message appeared.

So naturally, the user clicks the button again.

If the backend processes the second request also, another ₹5000 gets transferred.

So instead of losing ₹5000, the user loses ₹10000.

This is exactly the type of issue exactly-once processing tries to prevent.

#### Interviewer:

Why do duplicate requests happen so often in distributed systems?

#### Himanshu:

Because distributed systems are built on multiple servers, APIs, databases, networks, and message queues.

Failures can happen anywhere.

Sometimes:

- the internet connection becomes unstable
- APIs timeout
- servers restart during processing
- message queues retry automatically
- users click buttons multiple times

So duplicate requests are actually very common in production systems.

That is why good system design always assumes retries and duplicates can happen.

#### Interviewer:

So how do you solve this problem?

#### Himanshu:

The most common solution is using an idempotency key or unique transaction ID.

The idea is simple.

Every request gets a unique ID like:

**javascript**

```javascript
payment_101
```

Now before processing the payment, the backend first checks:

“***Was payment_101 already processed earlier?***”

If it was never processed, the backend processes the payment normally and stores the transaction ID.

If it was already processed, the backend does not process it again and simply returns the previous response.

So even if the same request comes multiple times, the final business operation happens only once.

#### Interviewer:

Where do you store these transaction IDs?

#### Himanshu:

Usually inside a database.

Because databases help us permanently track which requests were already completed.

For example, the system may store:

- transaction ID
- request status
- response data

Whenever a new request comes, the backend first checks whether that transaction ID already exists.

Sometimes Redis is also used for faster lookups, but for critical systems like payments, databases are preferred because the data must survive crashes safely.

#### Interviewer:

What if two duplicate requests arrive at exactly the same time?

#### Himanshu:

That is a very important edge case.

Imagine two identical requests reach two different servers at the same moment.

Both servers check the database together.

Both think:

“***This transaction is new.***”

Now both may process the payment.

This creates a race condition.

To avoid this, we use techniques like:

- database unique constraints
- atomic transactions
- distributed locks

For example, the transaction ID column can be marked UNIQUE so only one request succeeds.

#### Interviewer:

Is true exactly-once processing always possible in distributed systems?

#### Himanshu:

In pure distributed systems, achieving perfect exactly-once processing is actually very difficult.

Because networks can fail at any moment.

So most real-world systems follow:

- at-least-once delivery
- plus idempotent processing

Which practically gives near exactly-once behavior.

The main goal is simple:  
Even if duplicate requests happen, duplicate results should not happen.

#### Interviewer:

Have you seen this problem in real projects?

#### Himanshu:

Yes.

While working with webhook systems, I noticed that payment providers sometimes sent the same webhook event multiple times because of retries.

So before processing any webhook event, we first checked whether the event ID already existed in our database.

If the event was already processed, we ignored it safely.

If not, we processed the event normally and stored the event ID.

This helped us avoid duplicate subscription updates and duplicate payment handling.

#### Interviewer:

So what is the biggest learning from exactly-once processing?

#### Himanshu:

The biggest learning is this:

In distributed systems, retries and duplicate requests are completely normal.

We should never build systems assuming requests will come only once.

Instead, we should design systems in a way where even if the same request comes many times, the final business operation happens only once safely.
