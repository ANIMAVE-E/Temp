# Optimistic vs. Pessimistic Locking

*Master Concurrent Interview › Locking Strategies*

Source: https://algorithmxlr8.io/concurrency/optimistic-vs-pessimistic-locking

*Picture two very different ways of editing a shared document with a colleague. One approach checks the document out entirely so nobody else can touch it while you work then checks it back in when you are done. The other approach lets anyone open and edit their own copy freely and only checks right before saving whether someone else already changed the original underneath you. If they did you simply reload the latest version and reapply your edit. These two approaches map directly onto pessimistic locking and optimistic locking in concurrent programming.*

---

## 1. What Pessimistic Locking Means

Pessimistic locking acquires a lock before touching any shared data at all on the assumption that a conflict is likely enough to guard against upfront. Every other thread wanting that same data must wait until the lock holder finishes and releases it.

![A thread acquiring the lock before touching the data then reading and modifying that data safely then releasing the lock once finished. This is the standard pessimistic locking sequence](../images/optimistic-vs-pessimistic-locking/1788723086818-984752698.png)

> 💡 **Definition**
> 
> Pessimistic locking acquires a lock upfront before any read or write happens since it assumes conflicts are likely enough to prevent proactively. Optimistic locking instead assumes conflicts are rare and only checks for them right before committing a change.

---

## 2. What Optimistic Locking Means

Optimistic locking assumes conflicts between threads are rare enough that locking upfront would waste more effort than it saves. A thread reads the current data along with a version marker then works on its own local copy without holding any lock at all and only checks whether that version marker still matches right before actually committing its change.

![A thread reading the data and its current version number then modifying a local copy without locking anything then checking on commit whether the version still matches. It saves successfully and bumps the version if it matches or discards the attempt and retries from a fresh read if it does not](../images/optimistic-vs-pessimistic-locking/1788723087735-621265150.png)

**java**

```java
// optimistic update using a version column
int currentVersion = row.getVersion();
row.setBalance(newBalance);
int rowsUpdated = jdbcTemplate.update(
    "UPDATE accounts SET balance = ? version = version + 1 WHERE id = ? AND version = ?",
    newBalance, accountId, currentVersion
);
if (rowsUpdated == 0) {
    retryWithFreshRead();
}
```

*An optimistic update that only succeeds if the version column still matches the version originally read. It retries from a fresh read whenever another writer got there first*

---

## 3. Why The Version Check Is The Entire Mechanism

The version check is what makes optimistic locking safe without ever holding a traditional lock. Since the update statement itself only succeeds when the version still matches two concurrent writers can never both believe they succeeded on the exact same stale version at once.

![A database row carrying its own version column where an update statement checks that version in its where clause. If zero rows were actually updated another writer already won the race and changed that version first](../images/optimistic-vs-pessimistic-locking/1788723089169-201143116.png)

---

## 4. The Real Tradeoff Between These Two Strategies

Pessimistic locking pays an upfront cost on every single access regardless of whether a real conflict would have ever happened. Optimistic locking pays no upfront cost at all but risks wasted work whenever a conflict actually does occur and a retry becomes necessary.

![Low contention favoring optimistic locking since conflicts and therefore wasted retries stay rare. Moderate contention depends heavily on the specific workload while high contention favors pessimistic locking since retries would otherwise become constant and expensive](../images/optimistic-vs-pessimistic-locking/1788723088466-76871686.png)

| Aspect | Pessimistic Locking | Optimistic Locking |
|---|---|---|
| When the check happens | Upfront before any work begins | Only right before committing |
| Cost under low contention | Wasted locking overhead | Very low with almost no overhead |
| Cost under high contention | Threads simply wait their turn | Frequent wasted retries |

---

## 5. Why Optimistic Locking Requires A Retry Strategy

A failed version check under optimistic locking is not itself an error condition. It simply signals that the calling code should read the latest data again reapply its intended change and attempt the commit once more typically inside a small bounded retry loop.

**java**

```java
for (int attempt = 0; attempt < 3; attempt++) {
    Account fresh = readLatest(accountId);
    fresh.setBalance(fresh.getBalance() + delta);
    if (tryOptimisticUpdate(fresh)) {
        return;
    }
}
throw new TooManyConflictsException();
```

*A bounded retry loop that rereads the latest data and reattempts the optimistic update whenever a version conflict is detected. It gives up only after repeated genuine conflicts*

---

## 6. Real World Example Database Optimistic Concurrency Control

Many relational databases and object relational mapping frameworks such as Hibernate support a built in version column specifically for optimistic locking. This is extremely common in web applications where the actual time between reading data and saving it spans an entire user interaction rather than a few milliseconds.

> **Interview Tip**
> 
> A classic scenario for optimistic locking in an interview is a web form. Holding a database lock for the entire time a user spends filling out a form would be far too costly compared to checking a version number only at the moment they submit it.

---

## 7. Real World Example A High Contention Counter

A shared counter incremented thousands of times per second by many threads is a poor fit for optimistic locking since nearly every commit attempt would conflict with another one that happened microseconds earlier. Pessimistic locking or a dedicated atomic counter fits this specific workload far better.

---

## 8. Optimistic Concurrency Across The Languages And Systems Covered In This Course

Java's atomic classes covered in an earlier module use a closely related compare and swap approach that mirrors optimistic locking's core idea at the CPU instruction level. Many NoSQL databases also expose an explicit version field for exactly this same optimistic concurrency pattern at the application level.

---

## 9. Choosing Between These Two Strategies In Practice

- Estimate how frequently two threads or requests are actually likely to touch the exact same record
- Favor optimistic locking whenever that estimated contention is low since it avoids unnecessary locking overhead entirely
- Favor pessimistic locking whenever contention is genuinely high since repeated optimistic retries would waste more effort than locking upfront
- Always pair optimistic locking with a sensible bounded retry strategy rather than assuming the first attempt will usually succeed

---

## 10. Common Mistakes Engineers Make

- Choosing optimistic locking for a genuinely high contention workload where retries become the common case rather than the rare exception
- Forgetting to implement a retry loop at all and simply surfacing every version conflict as a hard failure to the user
- Assuming optimistic locking requires no coordination at all when it actually still depends on a correctly enforced version check
- Holding a pessimistic lock far longer than actually necessary which increases contention unnecessarily for every other thread waiting

---

## 11. Why Interviewers Test This

This topic checks whether a candidate can reason about a real tradeoff driven by expected contention rather than picking one strategy as a universal habit. It also reveals whether a candidate understands how a version column actually enforces safety without a traditional lock.

---

## 12. How To Explain This Cleanly In An Interview

1. Define pessimistic locking as acquiring a lock upfront and optimistic locking as checking for conflicts only at commit time
2. Explain that a version column is the standard mechanism enforcing safety under optimistic locking
3. State that low contention favors optimistic locking while high contention favors pessimistic locking
4. Mention that optimistic locking always requires a bounded retry strategy to handle genuine conflicts gracefully

---

## 13. Common Misconceptions

- Optimistic locking is not the same as having no concurrency control at all since the version check still enforces correctness
- Pessimistic locking is not automatically safer since holding locks too long can itself create new contention problems
- A failed optimistic update is not an error to surface directly to a user without first attempting a reasonable retry
- Neither strategy is universally correct since the right choice always depends on the actual expected contention level

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the core assumption behind optimistic locking compared against pessimistic locking
2. How does a version column enforce correctness without ever using a traditional lock
3. Why does a web form editing scenario favor optimistic locking over pessimistic locking
4. Why does a high contention shared counter favor pessimistic locking over optimistic locking

> 💡 **Self Check**
> 
> If you can explain exactly why a failed version check does not mean the update was unsafe but simply means it needs to retry you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- Pessimistic locking acquires a lock upfront before any shared data is touched
- Optimistic locking checks a version marker only right before committing a change
- A version column is the standard mechanism that enforces optimistic locking correctness
- Contention level is the primary factor that should drive the choice between these two strategies

---

## 16. Key Takeaway

1. Pessimistic locking trades upfront cost for certainty while optimistic locking trades certainty for lower average cost
2. A version column enforces optimistic locking safety without ever holding a traditional lock
3. The right choice between these two strategies depends directly on realistic expected contention
4. The next topic covers two phase locking which structures how and when locks are acquired and released within a transaction
