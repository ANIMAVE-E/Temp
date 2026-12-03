# Unisex Bathroom

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-unisex-bathroom

*Picture a small single room bathroom shared by an entire office where any number of coworkers from one department can comfortably use it together at the same time but the moment even one coworker from a different department needs it everyone from the first department must finish up and leave first. The unisex bathroom problem captures this exact same shape of exclusivity requirement using two distinct groups of threads instead of two departments.*

---

## 1. Understanding The Problem

Threads representing two distinct groups must share one single resource such that any number of threads from the same group can use it simultaneously but no thread from the other group may enter while even one thread from the first group is still inside.

![Any number of threads from one group using the shared resource together at once while no member of the other group is allowed to enter meanwhile. The exact same freedom applies symmetrically to the other group](../images/synchronization-problems-unisex-bathroom/1788725955303-47412455.png)

> 💡 **Definition**
> 
> This problem requires threads representing two groups to share a single resource such that only one group occupies it at a time. Any number of threads from the currently active group may share it freely but the other group must wait entirely.

---

## 2. Why This Problem Mirrors The Readers Writers Problem

This problem is structurally identical to the readers writers problem covered in the previous topic except neither group gets the special unconditional priority a writer traditionally receives. Both groups are symmetric peers here rather than one being a reader and the other a writer.

---

## 3. The Counting Approach Applied To Two Symmetric Groups

The exact same first arrival last departure counting technique from the previous topic applies here for each group. The first member of a group arriving when the resource is empty acquires the shared lock on behalf of its entire group. The last member of that group leaving releases it for the other group.

![The first member of a group arriving when the resource is empty acquiring the shared lock on behalf of its group while later members of that same group simply increment a shared count. The last member of that group leaving decrements the count and only then releases the lock for the other group](../images/synchronization-problems-unisex-bathroom/1788725956278-34281183.png)

**java**

```java
class UnisexBathroom {
    private int menCount = 0, womenCount = 0;
    private final Object lock = new Object();

    public void maleEnter() throws InterruptedException {
        synchronized (lock) {
            while (womenCount > 0) lock.wait();
            menCount++;
        }
    }

    public void maleLeave() {
        synchronized (lock) {
            menCount--;
            if (menCount == 0) lock.notifyAll();
        }
    }
    // femaleEnter and femaleLeave follow the exact same mirrored shape
}
```

*A shared count per group guarded by a single lock where each group waits for the other group's count to reach zero before it can begin entering*

---

## 4. Why Symmetry Makes This Slightly Different From The Previous Problem

Since neither group holds special priority over the other a naive implementation risks either group starving the other equally depending purely on arrival timing. The fairness concern here is fully symmetric rather than being about protecting one specific privileged role.

---

## 5. The Starvation Risk This Naive Version Introduces

A continuous stream of arrivals from one group can keep that group's count from ever actually reaching zero. This leaves the other group waiting indefinitely even though it arrived and has been patiently waiting the entire time.

![A continuous stream of arrivals from one group keeping that group's count from ever actually reaching zero. This leaves the other group stuck waiting indefinitely despite having arrived and waited patiently](../images/synchronization-problems-unisex-bathroom/1788725956928-122118248.png)

> **Interview Tip**
> 
> Raising this symmetric starvation risk and proposing a strict alternating turn policy once both groups have waiting members is exactly the kind of proactive follow up that distinguishes a strong answer on this problem.

---

## 6. A Fairness Fix Using A Waiting Flag For Each Group

Tracking whether the opposite group currently has anyone waiting lets a newly arriving member of the currently active group choose to wait its own turn instead of joining immediately. This gives the waiting group a fair opportunity to eventually get access.

---

## 7. Common Mistakes Engineers Make On This Problem

- Treating one group as automatically higher priority when the problem actually calls for full symmetry between them
- Forgetting that both group counts need to be guarded by the exact same shared lock rather than two separate locks
- Ignoring the symmetric starvation risk entirely and treating the naive counting version as a complete solution
- Calling notify instead of notifyAll when transitioning from one group's occupancy to the other

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize a familiar underlying pattern such as reader writer exclusivity even when it appears in an unfamiliar symmetric framing rather than the usual asymmetric reader and writer roles.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe the counting approach applied symmetrically to both groups rather than favoring either one
2. Explain why this problem mirrors the readers writers problem but without a privileged writer role
3. Raise the symmetric starvation risk proactively before being asked about fairness
4. Propose a waiting flag or strict alternation policy as the fairness fix

---

## 10. Common Misconceptions

- This problem is not simply the readers writers problem renamed since neither group receives special priority here
- A correct solution for one group's counting logic does not automatically guarantee fairness for the other group
- This problem does not require two separate locks since one shared lock coordinating both group counts is sufficient
- Symmetric groups does not mean the solution is simpler since the fairness reasoning actually becomes slightly more subtle

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. How does this problem differ from the readers writers problem covered in the previous topic
2. Why can a naive counting solution here starve either group depending purely on arrival timing
3. How would a waiting flag for each group help guarantee fairness between them
4. Why must both group counts be guarded by the exact same shared lock

> 💡 **Self Check**
> 
> If you can explain exactly why this problem is symmetric while the readers writers problem is not you have genuinely internalized this problem.

---

## 12. A Complete Implementation With Both Directions Shown

Seeing both the male and female entry paths side by side clarifies exactly how symmetric this solution genuinely is.

![Male enter checking that the female count is zero before incrementing the male count and female enter checking that the male count is zero before incrementing the female count. Each leave path decrements and notifies once its own count reaches zero](../images/synchronization-problems-unisex-bathroom/1788759953916-964774135.png)

**java**

```java
class UnisexBathroom {
    private int menCount = 0, womenCount = 0;
    private final Object lock = new Object();

    void maleEnter() throws InterruptedException {
        synchronized (lock) {
            while (womenCount > 0) lock.wait();
            menCount++;
        }
    }

    void maleLeave() {
        synchronized (lock) {
            menCount--;
            if (menCount == 0) lock.notifyAll();
        }
    }

    void femaleEnter() throws InterruptedException {
        synchronized (lock) {
            while (menCount > 0) lock.wait();
            womenCount++;
        }
    }

    void femaleLeave() {
        synchronized (lock) {
            womenCount--;
            if (womenCount == 0) lock.notifyAll();
        }
    }
}
```

*The complete symmetric implementation where each groups enter method waits on the other groups count reaching zero and each leave method notifies once its own count reaches zero*

---

## 13. An Alternative Solution Using Strict Alternation

Rather than allowing whichever group happens to arrive next to claim the bathroom once it empties a strict alternation variant explicitly forces the turn to pass to the opposite group every single time.

![The current group finishing and the bathroom becoming completely empty while the turn explicitly passes to the opposite group regardless of who happens to arrive next. This guarantees perfect alternation between the two groups](../images/synchronization-problems-unisex-bathroom/1788759954847-233668556.png)

This alternation approach trades away some potential throughput since a group ready to go again immediately must still wait its turn. In exchange it gains a stronger and more predictable fairness guarantee.

---

## 14. Comparing The Free For All Version Against The Strict Alternation Version

| Aspect | Free For All Version | Strict Alternation Version |
|---|---|---|
| Fairness guarantee | Whichever group has waiting members claims an empty bathroom | Groups always alternate regardless of who is waiting |
| Throughput | Higher since a group can go multiple times in a row if unopposed | Lower since enforced alternation limits repeated turns |
| Implementation complexity | Simple counter based waiting | Requires an explicit turn tracking variable |

---

## 15. Implementing Strict Alternation

**java**

```java
private boolean menTurn = true; // tracks whose turn comes next once empty

void maleEnter() throws InterruptedException {
    synchronized (lock) {
        while (womenCount > 0 || !menTurn) lock.wait();
        menCount++;
    }
}

void maleLeave() {
    synchronized (lock) {
        menCount--;
        if (menCount == 0) {
            menTurn = false;
            lock.notifyAll();
        }
    }
}
```

*Adding an explicit turn flag checked alongside the opposite groups count forces strict alternation between the two groups every time the bathroom empties*

---

## 16. Why This Alternation Idea Generalizes Beyond Two Groups

The same explicit turn tracking approach extends naturally to three or more groups sharing one resource by replacing the single boolean flag with an index cycling through every group in a fixed rotation.

---

## 17. Real World Example A Shared Conference Room

A shared conference room alternating between two departments that each want extended blocks of exclusive time mirrors this exact structure especially if fairness between the two departments matters more than raw utilization.

---

## 18. Common Mistakes Engineers Make On This Problem

- Forgetting that both groups counts need protection under the exact same shared lock
- Implementing strict alternation incorrectly by forgetting to also check the opposite groups count alongside the turn flag
- Assuming the free for all version is automatically fair without recognizing its symmetric starvation risk

---

## 19. Quick Practice Questions

1. Why must both the free for all version and the strict alternation version guard their counts with one shared lock
2. What specific throughput tradeoff does strict alternation introduce compared to the free for all version
3. How would you generalize the strict alternation approach to three groups instead of two
4. What real world scenario would make strict alternation clearly preferable over the free for all version

---

## 20. A Hybrid Approach Bounding Consecutive Turns

A middle ground between the free for all version and strict alternation caps how many consecutive turns one group can take before yielding rather than forcing alternation on every single empty cycle.

**java**

```java
private int consecutiveTurns = 0;
private static final int MAX_CONSECUTIVE = 3;

void maleEnter() throws InterruptedException {
    synchronized (lock) {
        while (womenCount > 0 || (menCount == 0 && consecutiveTurns >= MAX_CONSECUTIVE && waitingWomen > 0)) {
            lock.wait();
        }
        if (menCount == 0) consecutiveTurns++;
        menCount++;
    }
}
```

*A hybrid approach allowing a group up to a fixed number of consecutive turns before yielding to the other group if it has anyone actually waiting*

---

## 21. Why This Hybrid Approach Balances Two Competing Goals

Capping consecutive turns rather than forcing strict alternation preserves most of the free for all version's throughput advantage during light contention.

It still bounds how long one group can be denied access when the other group is genuinely busy while avoiding the worst case starvation the pure free for all version allows.

---

## 22. Tracking Waiting Threads For The Hybrid Approach

Implementing this hybrid correctly requires tracking how many threads of each group are actually waiting rather than just how many are currently inside since the cap should only trigger when someone is genuinely waiting on the other side.

- Increment a waiting counter for a group immediately before it calls wait
- Decrement that same waiting counter immediately after the wait call returns
- Only enforce the consecutive turn cap when the opposite groups waiting counter is actually above zero

---

## 23. Why This Additional Bookkeeping Is Worth The Complexity

Real world fairness requirements rarely need perfect strict alternation since they need a reasonable bound on worst case waiting time instead. This is exactly what this hybrid approach delivers without sacrificing throughput unnecessarily during quiet periods.

---

## 24. Choosing The Right Value For The Consecutive Turn Cap

A cap set too low behaves almost identically to strict alternation and gives up most of the throughput benefit this hybrid approach is meant to provide.

A cap set too high behaves almost identically to the free for all version and reintroduces a meaningful starvation risk under sustained one sided load.

---

## 25. Quick Practice Questions On The Hybrid Approach

1. Why does the hybrid approach need to track waiting counts separately from active counts
2. What happens if the consecutive turn cap is set far too low
3. What happens if the consecutive turn cap is set far too high
4. How would you tune this cap for a real system given actual production traffic patterns

---

## 26. Final Thoughts On This Family Of Solutions

> **Interview Tip**
> 
> Presenting all three variants namely free for all strict alternation and the bounded hybrid while explaining exactly what tradeoff each one makes is a comprehensive answer that goes well beyond what most candidates offer for this specific problem.

---

## 27. Key Takeaway Revisited

> **Interview Tip**
> 
> Proposing the strict alternation variant unprompted after presenting the basic symmetric solution is one of the clearest ways to demonstrate awareness of the fairness tradeoff this problem is specifically designed to surface.

---

## 28. Key Takeaway

1. This problem applies the same counting technique from the readers writers problem to two fully symmetric groups
2. Neither group receives special priority which makes the fairness reasoning subtly different from a privileged writer role
3. A waiting flag or strict alternation policy addresses the symmetric starvation risk a naive version introduces
4. The next topic covers the bounded buffer problem which returns to the producer consumer pattern in a classic interview framing
