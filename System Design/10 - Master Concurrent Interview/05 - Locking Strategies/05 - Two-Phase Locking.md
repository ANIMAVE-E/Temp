# Two-Phase Locking

*Master Concurrent Interview › Locking Strategies*

Source: https://algorithmxlr8.io/concurrency/two-phase-locking

*Picture a strict rule at a library checkout desk where a patron may only ever pick up more books during the first half of their visit and from the exact moment they return even a single book they are no longer allowed to pick up anything new for the rest of that visit. This rule sounds oddly rigid until you realize it is exactly what prevents two patrons from ever getting tangled up fighting over the same set of books in a way that leaves both of them stuck. Two phase locking applies this exact same rigid discipline to how a database transaction acquires and releases its locks.*

---

## 1. What Two Phase Locking Actually Requires

Two phase locking splits every transaction into exactly two phases. During the growing phase a transaction may acquire new locks freely but may never release one. During the shrinking phase a transaction may release locks freely but may never acquire a new one.

![A growing phase where a transaction acquires locks as needed followed by a peak holding its maximum number of locks at once then a shrinking phase where it releases locks and acquires none for the rest of its lifetime](../images/two-phase-locking/1788723182611-217748408.png)

> 💡 **Definition**
> 
> Two phase locking splits a transaction into a growing phase where locks are only acquired and a shrinking phase where locks are only released. Once a single lock is released the transaction may never acquire another one.

---

## 2. The Exact Rule That Gets Violated Most Often

The single rule that trips people up is the strict boundary between the two phases. A transaction that releases even one lock and then tries to acquire a completely different lock afterward has broken two phase locking even if every individual lock operation looked perfectly reasonable in isolation.

![A transaction acquiring lock A then releasing it too early then trying to acquire lock B afterward. This violates two phase locking since a new lock was acquired after a release already happened](../images/two-phase-locking/1788723183504-426593587.png)

**java**

```java
// violates two phase locking
lockA.lock();
readA();
lockA.unlock();  // shrinking phase begins here
lockB.lock();    // ILLEGAL, a new lock acquired after a release
readB();
lockB.unlock();
```

*Releasing lock A and then acquiring lock B afterward breaks the strict boundary between the growing and shrinking phases that two phase locking requires*

---

## 3. Why This Strict Discipline Guarantees Serializability

A schedule is serializable when its final effect matches some valid order of running every transaction one at a time with no overlap at all. Two phase locking is proven to guarantee this exact property for any set of transactions that all follow its rule correctly.

![Transaction one following two phase locking having an effect equivalent to running alone before or after others and transaction two also following it having the same guarantee. Together they ensure the combined schedule is fully serializable](../images/two-phase-locking/1788723184173-974054651.png)

---

## 4. A Correct Two Phase Locking Example

**java**

```java
// correct, all locks acquired first, all releases happen after
lockA.lock();
lockB.lock();
lockC.lock();
// growing phase complete, now do the actual work
transfer(a, b, c);
// shrinking phase, only releases from here on
lockA.unlock();
lockB.unlock();
lockC.unlock();
```

*Acquiring every lock the transaction will ever need before doing any real work and only releasing locks afterward correctly follows two phase locking*

---

## 5. Why Ordinary Two Phase Locking Still Has A Weakness

Ordinary two phase locking allows releasing locks gradually throughout the shrinking phase rather than all at once at the very end. This still permits a rare but genuine anomaly called a cascading abort where one transaction reads data written by another transaction that later itself gets rolled back.

---

## 6. Strict Two Phase Locking Closes This Gap

Strict two phase locking adds one additional requirement on top of the ordinary rule. Every write lock a transaction holds must stay held until that transaction either fully commits or fully aborts rather than being released early during an ordinary shrinking phase.

![Ordinary two phase locking allowing locks to be released gradually during the shrinking phase which can still allow certain rare anomalies. Strict two phase locking instead holds every write lock until the transaction fully commits or aborts and additionally prevents cascading aborts entirely](../images/two-phase-locking/1788723184923-536490931.png)

> **Interview Tip**
> 
> Most real world relational databases actually implement strict two phase locking rather than the plain ordinary version specifically because it eliminates the cascading abort problem cleanly.

---

## 7. Two Phase Locking Versus Deadlock Prevention

Two phase locking guarantees serializability but it does not by itself prevent deadlocks at all. Two transactions can each follow the growing phase rule perfectly while still acquiring their needed locks in opposite order and deadlocking against each other exactly like any other locking scenario covered earlier in this course.

---

## 8. Why Deadlock Detection Becomes Necessary Alongside It

Since two phase locking alone cannot prevent a deadlock most real database systems combine it with a separate deadlock detection mechanism that periodically scans for a circular wait among active transactions and aborts one of them to break the cycle.

- Two phase locking guarantees the final result will be serializable if all transactions commit
- A deadlock detector runs separately to catch circular waits between transactions holding locks
- When a deadlock is detected the database aborts one of the involved transactions to break the cycle
- The aborted transaction typically retries its entire sequence of operations from the beginning

---

## 9. Two Phase Locking Across Real Database Systems

Most major relational databases including those built on the InnoDB storage engine implement some form of strict two phase locking internally for row level locks acquired during a transaction. This is a foundational concept underlying serializable isolation levels covered in broader database courses rather than something unique to any single vendor.

---

## 10. Real World Example A Bank Transfer Transaction

A transaction transferring money between two accounts that acquires both account locks during its growing phase performs the debit and credit and only releases both locks together at commit time is a textbook example of strict two phase locking applied correctly.

---

## 11. Common Mistakes Engineers Make

- Releasing a lock early to reduce contention without realizing it violates the strict two phase boundary
- Assuming two phase locking alone prevents deadlocks when it actually requires a separate detection mechanism
- Confusing ordinary two phase locking with strict two phase locking when discussing cascading aborts
- Forgetting that two phase locking is about lock timing discipline rather than about which specific lock type is used

---

## 12. Why Interviewers Test This

This topic checks whether a candidate understands how database systems guarantee serializability at a mechanical level rather than treating it as an abstract promise. It also reveals whether a candidate knows the practical difference between ordinary and strict two phase locking.

---

## 13. How To Explain This Cleanly In An Interview

1. Define the growing phase as acquiring locks only and the shrinking phase as releasing locks only
2. State that once any lock is released a transaction can never acquire another lock again
3. Explain that two phase locking guarantees serializability but does not by itself prevent deadlocks
4. Mention that strict two phase locking holds all write locks until commit or abort to prevent cascading aborts

---

## 14. Common Misconceptions

- Two phase locking is not about acquiring exactly two locks but about two distinct phases of lock timing
- Following two phase locking correctly does not make a transaction immune to deadlocks
- Ordinary two phase locking is not identical to strict two phase locking despite sharing most of the same rule
- Two phase locking is a real mechanism implemented inside actual database engines rather than a purely theoretical concept

---

## 15. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What exact rule distinguishes the growing phase from the shrinking phase in two phase locking
2. Why does releasing a lock early and then acquiring a new one violate two phase locking
3. What specific problem does strict two phase locking solve that ordinary two phase locking does not
4. Why does following two phase locking correctly still not guarantee freedom from deadlocks

> 💡 **Self Check**
> 
> If you can explain why a cascading abort can happen under ordinary two phase locking but not under the strict variant you have genuinely internalized this topic.

---

## 16. Key Terminology Recap

- The growing phase of a transaction only acquires locks and never releases them
- The shrinking phase of a transaction only releases locks and never acquires new ones
- Strict two phase locking holds every write lock until the transaction fully commits or aborts
- Two phase locking guarantees serializability but requires a separate mechanism to handle deadlocks

---

## 17. Key Takeaway

1. Two phase locking enforces a strict growing then shrinking discipline on how a transaction handles its locks
2. This discipline is what actually guarantees a serializable outcome across concurrent transactions
3. Strict two phase locking additionally prevents cascading aborts by holding write locks until commit or abort
4. The next set of exercises applies everything covered across this entire locking strategies section together
