# What if duplicate payments happen?

*HLD › API*

Difficulty: **Hard** · Read: 11 min · Tags: idempotency, deduplication, reconciliation

> Idempotency keys, exactly-once payment processing, deduplication at the DB layer, and reconciliation jobs.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-duplicate-payments

#### **Interviewer:**

What if duplicate payments happen?

#### **Himanshu:**

If duplicate payments happen, then the customer may get charged multiple times for the same transaction.

This is one of the most critical problems in payment systems because it directly affects customer trust and financial correctness.

Duplicate payments usually happen because distributed systems are not fully reliable. Requests may timeout, retries may happen automatically, or users may click the payment button multiple times.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a user is paying ₹5000 using an online banking app.

The payment request reaches the backend successfully and money gets deducted.

But before the success response reaches the user, the network connection breaks.

Now from the user’s side, it looks like the payment failed.

So naturally, the user clicks the “Pay” button again.

If the backend processes the second request also, then another ₹5000 gets deducted.

Now the customer gets charged twice for the same payment.

#### **Interviewer:**

Why is this problem common in distributed systems?

#### **Himanshu:**

Because distributed systems constantly deal with:

- network failures
- retries
- timeout issues
- server restarts

Sometimes payment gateways also retry requests automatically if acknowledgments are not received properly.

So duplicate requests are actually very common in real production systems.

#### **Interviewer:**

So how do you prevent duplicate payments?

#### **Himanshu:**

The most common solution is using idempotency keys or unique transaction IDs.

The idea is simple.

Every payment request gets a unique identifier.

For example:

`txn_101`

Now before processing the payment, the backend first checks whether `txn_101` was already processed earlier.

If yes, the system does not process the payment again and simply returns the previous response.

This ensures that even if the same request comes multiple times, the actual payment happens only once.

#### **Interviewer:**

Can database constraints also help here?

#### **Himanshu:**

Yes.

Databases often use unique constraints on transaction IDs to prevent duplicate inserts.

So even if two duplicate requests arrive almost simultaneously, only one transaction succeeds.

This helps avoid race conditions during concurrent processing.

#### **Interviewer:**

What if the payment succeeds but the response is lost?

#### **Himanshu:**

That is actually one of the most common real-world scenarios.

The backend may complete the payment successfully, but the client may never receive the success response because of network failure.

In such cases, instead of retrying blindly, the system should first check payment status using the transaction ID.

This prevents accidental duplicate charging.

#### **Interviewer:**

Can retries make this problem worse?

#### **Himanshu:**

Yes, definitely.

Retries are useful for temporary failures, but without idempotency they can easily create duplicate payments.

That is why payment systems always combine retries with proper transaction tracking and deduplication logic.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While handling payment webhooks, I noticed that payment providers sometimes sent the same event multiple times because of retries.

We solved this by storing unique event IDs and checking whether an event was already processed before handling it again.

This helped prevent duplicate subscription updates and duplicate payment handling.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, duplicate requests are normal.

So payment systems should never assume a request will arrive only once.

Instead, systems should be designed in a way where even if the same request comes multiple times, the payment is processed safely only once.
