# What if multiple users book the same seat at the same time?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 10 min · Tags: race-condition, locking, mutex

> Race condition prevention using pessimistic locking, optimistic locking with versioning, or Redis-based atomic reservation.

Source: https://algorithmxlr8.io/system-design-scenario/lld-seat-booking-race

#### **Interviewer:**

What if multiple users book the same seat at the same time?

#### **Himanshu:**

If multiple users try booking the same seat simultaneously, then race conditions can happen.

Without proper concurrency control, the system may accidentally allow double booking.

This is a very common challenge in ticket booking, movie reservation, and flight booking systems.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine two users trying to book seat A10 for a movie at the exact same moment.

Both users send booking requests almost simultaneously.

Now suppose:

- User 1 checks the database and sees the seat is available
- User 2 also checks immediately and sees the same seat available

If both requests update the database together without proper locking or transaction handling, both bookings may succeed.

Now the same seat gets assigned to two different users, which creates inconsistency and customer issues.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Because both requests read the same old state before either update becomes visible.

In concurrent systems, operations happening at nearly the same time can interfere with each other if synchronization is missing.

#### **Interviewer:**

Why is this dangerous in real systems?

#### **Himanshu:**

Because double booking directly affects customer trust.

Imagine two people arriving with valid tickets for the same seat.

Resolving such conflicts in production becomes very difficult and damages user experience badly.

#### **Interviewer:**

So how do companies prevent this problem?

#### **Himanshu:**

The most common solution is database transactions with locking.

When one request starts booking a seat, the system temporarily locks that seat record.

Now other requests must wait until the first transaction finishes.

This ensures only one booking succeeds.

#### **Interviewer:**

Can optimistic locking help too?

#### **Himanshu:**

Yes.

In optimistic locking, the system checks whether the seat data changed before saving updates.

If another request already modified the seat, the second request fails and retries safely.

This works well when conflicts are relatively rare.

#### **Interviewer:**

Can distributed systems make this harder?

#### **Himanshu:**

Definitely.

In distributed architectures:

- multiple application servers
- caches
- asynchronous workflows

all increase concurrency complexity.

That is why strong consistency handling becomes extremely important for booking systems.

#### **Interviewer:**

Have you seen similar concurrency issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where concurrent requests tried updating the same resources simultaneously during high traffic.

We solved it using proper transaction handling, locking, and idempotent request processing.

After that, data consistency improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Whenever multiple users modify the same data concurrently, race conditions are possible.

So systems handling bookings, payments, or inventory should always use proper concurrency control to maintain consistency and prevent duplicate operations.
