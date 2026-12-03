# Design a Ticket Booking System

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-ticket-booking-system

*A ticket booking system for a wildly popular concert faces the worst possible version of a high contention race where thousands of people simultaneously try to claim the exact same small number of remaining seats within the same few seconds. Overselling even a single seat means a very public and very embarrassing failure. This design problem asks you to prevent that overselling using exactly the atomic operations and locking techniques covered across this course.*

---

## 1. The Core Overbooking Race Condition

If two threads both read the current available ticket count as one and both proceed to book without any additional coordination both threads believe they succeeded. This results in two bookings against only one actually available seat.

![Exactly one ticket remaining while two separate threads both read that same available count of one. This causes both threads to independently believe they successfully booked the exact same single remaining seat](../images/design-a-ticket-booking-system/1788727475287-305988704.png)

> 💡 **Definition**
> 
> This design problem requires letting multiple threads book limited tickets concurrently without allowing overbooking. The core challenge is making the check and decrement of available ticket count happen as one atomic operation.

---

## 2. The Atomic Decrement Fix

Wrapping the availability check and the decrement together in a compare and swap loop follows exactly the same pattern covered in the compare and swap topic earlier in this course. This guarantees only one of two racing threads ever actually succeeds in claiming the last available ticket.

![A compare and swap loop only decrementing the available count if it is still genuinely above zero. This guarantees exactly one of two competing threads succeeds while the other correctly sees the updated count and fails cleanly](../images/design-a-ticket-booking-system/1788727476199-164362036.png)

**java**

```java
class TicketPool {
    private final AtomicInteger available;

    boolean tryBook() {
        int current;
        do {
            current = available.get();
            if (current <= 0) return false;
        } while (!available.compareAndSet(current, current - 1));
        return true;
    }
}
```

*A compare and swap retry loop that only succeeds in decrementing the available count when it genuinely still holds a positive value. This correctly prevents two threads from both claiming the same last ticket*

---

## 3. Why A Database Backed System Needs The Same Guarantee At The Storage Layer

A real ticket booking system usually persists availability in a database rather than purely in memory. The exact same atomic check and decrement requirement applies there too typically enforced through an update statement with a where clause checking availability directly mirroring the optimistic locking version column technique covered earlier in this course.

**sql**

```sql
UPDATE seats SET available = available - 1
WHERE event_id = ? AND available > 0;
```

*A single atomic update statement that only succeeds when availability is genuinely still positive. This lets the database itself enforce the exact same guarantee the in memory compare and swap provides*

---

## 4. Handling A Temporary Hold During Checkout

Most real ticket systems reserve a seat temporarily the moment a user begins checkout rather than only decrementing availability once payment fully completes since forcing users to complete payment within the exact same atomic operation as the initial claim would be impractical.

![A ticket getting reserved and temporarily held while a timeout counts down. The booking is confirmed permanently if payment completes in time or the held ticket is released back to general availability if the timeout expires first](../images/design-a-ticket-booking-system/1788727476917-861784187.png)

> **Interview Tip**
> 
> Proactively raising the temporary hold and timeout requirement rather than only discussing the atomic decrement shows you understand the full realistic booking flow rather than just the narrow race condition at its core.

---

## 5. Implementing The Hold With A Scheduled Release

A held ticket needs a scheduled callback to release it automatically if payment does not complete within the allowed window. This directly reuses the deferred callback executor design covered in the previous topic rather than requiring an entirely new mechanism.

---

## 6. Preventing A Double Release Of The Same Hold

Both the payment completion path and the timeout release path could theoretically try to act on the exact same hold at nearly the same moment. Using an atomic compare and swap on the hold's own status field rather than a plain check then act sequence ensures only one of those two paths actually succeeds.

---

## 7. Common Mistakes Engineers Make On This Problem

- Checking availability and decrementing it as two separate non atomic steps instead of one atomic operation
- Decrementing availability permanently at checkout start instead of using a temporary hold with a timeout
- Forgetting to guard against both the payment path and the timeout path acting on the same hold simultaneously
- Relying purely on application level locking without an equivalent atomic guarantee at the database layer

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can apply atomic operations correctly to a genuinely high stakes real world scenario and whether they think beyond the narrow race condition to the full realistic booking flow including holds and timeouts.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the core overbooking race and why a plain check then decrement sequence fails under concurrency
2. Propose the atomic compare and swap fix at both the in memory and database layers
3. Introduce the temporary hold with a timeout as the realistic checkout flow requirement
4. Explain how a compare and swap on the hold's status field prevents a double release race

---

## 10. Common Misconceptions

- This problem is not solved purely at the application layer if the database itself allows a non atomic update to overbook
- A temporary hold is not optional polish since it reflects how real checkout flows actually need to behave
- Preventing overbooking does not require a single global lock since an atomic compare and swap scales far better
- The timeout release path is not a rare edge case since abandoned checkouts happen constantly in real systems

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a plain check then decrement sequence allow two threads to book the same last ticket
2. How does an atomic update statement with a where clause enforce the same guarantee at the database layer
3. Why do most real ticket systems use a temporary hold rather than an immediate permanent decrement
4. How would you prevent the payment path and the timeout path from both acting on the same hold

> 💡 **Self Check**
> 
> If you can explain exactly why the database update needs the same atomic guarantee as the in memory version you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. Preventing overbooking requires an atomic check and decrement rather than two separate non atomic steps
2. The same atomic guarantee must exist at both the in memory layer and the database layer
3. A temporary hold with a scheduled timeout release reflects how real checkout flows actually work
4. The next topic covers a multithreaded web crawler which applies similar coordination ideas to avoiding duplicate work
