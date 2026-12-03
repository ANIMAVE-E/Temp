# Locking Strategy Exercises

*Master Concurrent Interview › Locking Strategies*

Source: https://algorithmxlr8.io/concurrency/locking-strategy-exercises

*A skilled carpenter does not carry every tool in their belt into every single job. They look at the specific task in front of them the material involved and how much force it will actually take and only then reach for the one tool that genuinely fits. This final topic in the locking strategies section works the same way. Rather than introducing a new locking concept it hands you realistic scenarios and asks you to pick and justify the correct strategy from everything covered across this entire section.*

---

## 1. A Decision Tree For Choosing A Locking Strategy

Two questions drive almost every real locking decision. How likely is a genuine conflict between concurrent operations and how much of the shared structure does each individual operation actually touch. The answers to these two questions point toward optimistic versus pessimistic locking and toward coarse versus fine grained locking respectively.

![A decision tree asking how likely a real conflict is to steer the choice between optimistic locking with a version check and pessimistic locking upfront. It separately asks how much of the structure each operation touches to steer the choice between coarse grained and fine grained locking](../images/locking-strategy-exercises/1788723313691-498183116.png)

---

## 2. Exercise One The Bank Transfer Deadlock

Two threads transferring money between the same two accounts in opposite directions can deadlock if each thread locks whichever account it receives first without any consistent ordering rule applied across the whole system.

![Two threads locking accounts in whatever order they happen to receive them creating a risk of a classic deadlock. Both threads instead locking accounts in one consistent order based on account id makes a deadlock impossible regardless of transfer direction](../images/locking-strategy-exercises/1788723314689-842101251.png)

**java**

```java
Account first = a.getId() < b.getId() ? a : b;
Account second = a.getId() < b.getId() ? b : a;
synchronized (first) {
    synchronized (second) {
        transfer(a, b, amount);
    }
}
```

*Applying a single consistent lock ordering based on a stable account identifier so no two threads can ever acquire the same two accounts in opposite order*

The correct strategy here is pessimistic locking combined with a consistent global lock ordering. This is a coarse enough operation with real risk of conflict that skipping a lock entirely would be unsafe.

---

## 3. Exercise Two Flash Sale Inventory

Thousands of shoppers try to buy the last few units of a popular item during a flash sale within the same few seconds. Locking the entire inventory table pessimistically for every single checkout attempt would create a massive bottleneck exactly when the system needs the most throughput.

![Thousands of shoppers checking out at once each reading the current stock count and version then attempting an optimistic decrement guarded by that version. Each one succeeds if the version still matched or rereads and retries if another shopper already changed it first](../images/locking-strategy-exercises/1788723315595-204478933.png)

The correct strategy here is optimistic locking with a version column on the stock count. Most individual attempts will not actually conflict with each other and the ones that do simply retry against the freshly updated count.

---

## 4. Exercise Three A Read Heavy Configuration Cache

An application reads a shared configuration cache extremely frequently while a background thread refreshes that cache from a remote source only once every few minutes. Using a single exclusive lock for every single read would serialize thousands of reads per second behind each other for no real reason.

![Many threads reading the cache constantly while a single background thread refreshes it rarely. This is served correctly by a read write lock that lets all the readers run in parallel while the rare writer gets brief exclusive access](../images/locking-strategy-exercises/1788723316892-979359281.png)

**java**

```java
ReadWriteLock rwLock = new ReentrantReadWriteLock();
rwLock.readLock().lock();
try {
    return currentConfig;
} finally {
    rwLock.readLock().unlock();
}
```

*Using the read lock for the extremely frequent read path so many threads can read the cached configuration fully in parallel without ever blocking each other*

The correct strategy here is a read write lock rather than either a single exclusive lock or optimistic locking since reads vastly outnumber writes and readers never actually conflict with each other.

---

## 5. Exercise Four A High Contention Hit Counter

A single shared counter incremented many thousands of times per second by concurrent request handling threads needs the absolute lowest overhead possible on every single increment. Optimistic locking would fail constantly here since nearly every attempt overlaps with another one from a different thread microseconds apart.

**java**

```java
private final AtomicLong hits = new AtomicLong();
public void recordHit() {
    hits.incrementAndGet();
}
```

*A dedicated atomic counter avoiding both pessimistic and optimistic locking entirely since neither fits this specific extremely high contention increment only workload*

The correct strategy here is neither traditional locking approach at all but a dedicated atomic type built specifically for this exact high contention counting pattern. This technique is covered in more depth in the next section of this course.

---

## 6. Exercise Five A Large In Memory Graph Structure

A large in memory graph where different threads frequently update completely unrelated nodes and edges at the same time is a poor fit for one single lock covering the entire graph. Fine grained locking at the individual node level lets unrelated updates proceed fully in parallel.

- Give every node its own dedicated lock rather than one shared lock for the whole graph
- Require any operation touching multiple nodes to acquire those specific locks in a consistent global order
- Avoid holding more locks than the exact minimum needed for the current operation
- Measure actual contention before adding this complexity since a smaller graph might not need it at all

---

## 7. A General Process For Working Through Any New Scenario

- Identify what shared data or resource the scenario actually revolves around
- Estimate realistic contention meaning how often two operations would genuinely collide on that same data
- Estimate granularity meaning how much of the structure a typical operation actually touches
- Match those two answers against the strategies covered across this entire locking strategies section
- Justify the choice explicitly rather than defaulting to whichever strategy was covered most recently

---

## 8. Why Real Interviews Use Exactly This Format

Presenting a realistic scenario and asking a candidate to choose and justify a locking strategy is one of the most common ways senior level concurrency knowledge gets tested in real interviews. Practicing this decision process repeatedly matters far more than memorizing each strategy's definition in isolation.

---

## 9. Common Mistakes When Working Through These Exercises

- Reaching for pessimistic locking by default without considering whether optimistic locking would fit better
- Applying fine grained locking to a scenario with genuinely low contention where it adds needless complexity
- Forgetting that a consistent lock ordering is required the moment more than one lock is involved
- Overlooking read write locks entirely for a scenario that is overwhelmingly read heavy

---

## 10. How To Present Your Choice Cleanly In An Interview

1. State your estimate of realistic contention and granularity for the given scenario first
2. Name the specific strategy you are choosing and why it matches those two estimates
3. Mention the specific risk that strategy avoids compared against the alternatives
4. Note any additional safeguard the chosen strategy still requires such as consistent lock ordering

---

## 11. A Comparison Table Across All Five Exercises

| Scenario | Core Constraint | Best Fitting Strategy |
|---|---|---|
| Bank transfer | Two shared accounts with deadlock risk | Pessimistic locking with consistent ordering |
| Flash sale inventory | Massive contention over a shrinking count | Optimistic locking with a version column |
| Configuration cache | Overwhelmingly more reads than writes | Read write lock |
| Hit counter | Extremely frequent single value increments | Dedicated atomic type |
| In memory graph | Independent nodes updated concurrently | Fine grained per node locking |

---

## 12. Quick Practice Questions

Try choosing a strategy for each of these before checking the answer against the exercises above.

1. A shared shopping cart edited by only one user at a time but read by several background services. What strategy fits best
2. A leaderboard updated thousands of times per second by many concurrent game sessions. What strategy fits best
3. A rarely modified feature flag configuration read constantly across an entire fleet of servers. What strategy fits best
4. A large matrix where different threads update entirely separate rows at the same time. What strategy fits best

> 💡 **Self Check**
> 
> If you can justify a locking strategy choice using realistic contention and granularity estimates rather than a memorized rule you have genuinely internalized this entire section.

---

## 13. Key Takeaway

1. Choosing the right locking strategy always starts from realistic contention and granularity estimates for the actual scenario
2. Pessimistic locking optimistic locking read write locks and fine grained locking each fit a distinct pattern of access
3. A consistent lock ordering remains necessary whenever more than one lock is involved regardless of which strategy is chosen
4. The next section moves beyond traditional locks entirely into lock free programming built on atomic hardware instructions
