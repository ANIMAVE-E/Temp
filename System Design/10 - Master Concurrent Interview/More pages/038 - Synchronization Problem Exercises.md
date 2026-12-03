# Synchronization Problem Exercises

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-synchronization-problem-exercises

*A seasoned mechanic faced with an unfamiliar engine does not start from zero. They recognize a fuel system here an ignition sequence there and a cooling loop elsewhere then apply the exact same diagnostic instincts that worked on every other engine they have ever opened. This final topic in the classic synchronization problems section works the same way. It presents new variations and asks you to recognize which technique from across this entire section actually applies.*

---

## 1. The Toolkit Built Across This Section

Every problem in this section drew from a small set of recurring techniques. Turn tracking through wait and notify. Counting semaphores for bounded resources. Barriers for group gathering. First arrival last departure counting for shared access. Dedicated helper threads for identifying combined conditions.

![The toolkit built across this section including wait notify turn tracking counting semaphores barriers for group gathering first arrival last departure counting and dedicated helper threads for combined conditions](../images/synchronization-problems-synchronization-problem-exercises/1788726825968-860041130.png)

---

## 2. Exercise One A Variation On Print Foo Bar

Extend the foo bar alternation problem to four threads printing foo bar baz and qux in strict rotation. This is a direct generalization of the state variable approach used in print zero even odd which simply extends the state variable to four possible values instead of three.

**java**

```java
class FourWayAlternation {
    private int state = 0; // 0=foo, 1=bar, 2=baz, 3=qux
    private final Object lock = new Object();

    void printRole(int myState, Runnable print) throws InterruptedException {
        synchronized (lock) {
            while (state != myState) lock.wait();
            print.run();
            state = (state + 1) % 4;
            lock.notifyAll();
        }
    }
}
```

*The exact same state variable rotation technique from print zero even odd extended to four roles instead of three which shows how one core idea covers many surface level variations*

---

## 3. Exercise Two A Variation On The Bounded Buffer

Consider a bounded buffer where multiple distinct types of items require different processing but share the same fixed capacity buffer. The same two semaphore plus mutex structure from the bounded buffer problem still applies directly since the capacity constraint does not depend on what the buffer actually contains.

---

## 4. Exercise Three A Variation On Dining Philosophers

Consider ten philosophers instead of five sharing ten forks in the exact same circular arrangement. The consistent lock ordering fix from the original problem still applies unchanged since the fix depends only on establishing a global order among the forks rather than the specific count of philosophers involved.

---

## 5. Exercise Four A Variation On The Sleeping Barber

Consider a barbershop with two barbers sharing one single waiting room. This requires combining the bounded waiting room semaphore from the original problem with two separate barber threads both pulling from the exact same customer queue similar to how the thread pool pattern lets multiple workers share one task queue.

---

## 6. A General Process For Recognizing The Right Technique

![Reading a new problem statement carefully then identifying which familiar shape it actually resembles then adapting the matching technique from this section and finally tracing through edge cases to verify the adapted solution is genuinely correct](../images/synchronization-problems-synchronization-problem-exercises/1788726826937-362298484.png)

- Identify what shared resource or condition the threads are actually coordinating around
- Check whether the problem needs strict turn ordering bounded capacity group gathering or combined condition matching
- Reach for the specific technique from this section that matches that underlying shape
- Trace through the edge cases such as an empty queue a full buffer or a race at the exact boundary count

---

## 7. Why This Recognition Skill Matters More Than Memorization

Real interviews rarely ask the exact textbook version of any of these problems verbatim. They far more often present a variation specifically to see whether a candidate can recognize the underlying shape rather than having simply memorized one specific solution by rote.

---

## 8. Common Mistakes When Working Through These Exercises

- Trying to invent an entirely new technique for a variation that actually maps directly onto a technique already covered
- Forgetting to verify the adapted solution against the exact edge cases that made the original problem tricky
- Overcomplicating a variation that only requires a small parameter change rather than a structural redesign
- Missing which specific dimension changed such as group size resource count or number of distinct roles between the original and the variation

---

## 9. How To Present Your Recognition Cleanly In An Interview

1. Name the original classic problem the variation most closely resembles
2. Explain exactly which specific technique from that original problem still applies
3. Point out precisely what changed and why the same technique still handles that change correctly
4. Trace through the specific edge case that would break an incorrect adaptation

---

## 10. Quick Practice Questions

Try identifying the technique that fits each of these before checking your reasoning against the exercises above.

1. Five threads must alternate printing five different labels in strict rotation. What technique applies
2. A bounded cache must let any number of readers through but only one writer at a time. What technique applies
3. A dispatcher must route a rare combination of two specific signals to exactly one of several handlers. What technique applies
4. A group of workers must all finish their current phase before any of them starts the next phase. What technique applies

> 💡 **Self Check**
> 
> If you can map each of the four practice questions above to a specific problem covered earlier in this section you have genuinely internalized this entire section.

---

## 11. Exercise Five A Ticket Dispenser Fairness Problem

A ticketing system where customers take a numbered ticket and servers call tickets strictly in order is another concrete instance of the exact turn tracking idea covered in the print foo bar and print zero even odd problems earlier in this section. It generalizes to an arbitrary number of participants rather than a small fixed count.

![A ticketing system where customers take a numbered ticket while servers call tickets strictly in numerical order. This generalizes the fixed turn rotation idea covered earlier in this section to an arbitrary number of waiting participants](../images/synchronization-problems-synchronization-problem-exercises/1788757996693-207512937.png)

**java**

```java
class TicketDispenser {
    private final AtomicInteger nextTicket = new AtomicInteger(0);
    private final AtomicInteger nowServing = new AtomicInteger(0);

    int takeTicket() {
        return nextTicket.getAndIncrement();
    }

    void waitForTurn(int myTicket) throws InterruptedException {
        synchronized (nowServing) {
            while (nowServing.get() != myTicket) nowServing.wait();
        }
    }

    void finishServing() {
        synchronized (nowServing) {
            nowServing.incrementAndGet();
            nowServing.notifyAll();
        }
    }
}
```

*An atomic counter issuing tickets and a second counter tracking whose turn it currently is enforcing the exact same wait and notify discipline from earlier turn based problems to guarantee strict service order*

---

## 12. Exercise Six A Writer Priority Variant Of Readers Writers

Consider a variant of the readers writers problem where a writer must never starve behind a continuous stream of readers. Once a writer begins waiting every new reader must also wait its turn exactly mirroring the fair ordering fix covered in the original readers writers problem earlier in this section.

![A writer waiting for access causing every new reader that arrives afterward to also wait its turn directly reusing the fair ordering fix covered in the original readers writers problem discussion](../images/synchronization-problems-synchronization-problem-exercises/1788757997678-308801134.png)

---

## 13. Exercise Seven A Multi Resource Dining Philosophers Variant

Consider dining philosophers where each philosopher needs three shared utensils instead of two. The consistent global ordering fix still applies unchanged since the underlying deadlock cause remains a circular wait regardless of how many resources each participant needs.

- Assign every utensil a fixed global identifier exactly as in the original two utensil version
- Require every philosopher to acquire all three utensils in ascending identifier order
- Verify the fix by tracing through what happens if every philosopher grabs their lowest numbered utensil simultaneously

---

## 14. Exercise Eight A Sleeping Barber With Multiple Barbers

Extending the sleeping barber problem to multiple barbers serving from one shared waiting room requires each barber to independently block on the exact same customer ready semaphore. This lets whichever barber happens to be free next pick up the next waiting customer.

**java**

```java
// each of several barber threads runs this exact same loop
void barberLoop() throws InterruptedException {
    while (true) {
        customerReady.acquire(); // any free barber can wake here
        Customer next;
        synchronized (lock) { next = queue.poll(); }
        cutHair(next);
        waitingRoom.release();
        barberReady.release();
    }
}
```

*Multiple barber threads all blocking on the exact same semaphore. Whichever barber becomes free first naturally picks up the next customer without any additional coordination logic required*

---

## 15. Why This Multi Barber Extension Requires No New Primitive

The original single semaphore design already supports multiple barbers correctly without modification since a semaphore inherently allows any number of waiting threads to be released as permits become available with one barber per released permit.

---

## 16. Exercise Nine A Producer Consumer With Multiple Item Types

Consider a bounded buffer holding two distinct types of items where consumers can specify which type they want. This requires either separate buffers per type each with their own pair of counting semaphores or a single buffer with consumers scanning past items of the wrong type.

| Approach | Complexity | Tradeoff |
|---|---|---|
| Separate buffer per type | Simple and reuses the original design twice | Wastes capacity if one type is rare |
| Single buffer with scanning | More complex consumer logic | Better overall capacity utilization |

---

## 17. Exercise Ten Combining Two Classic Problems Into One Scenario

A realistic interview follow up often combines two classic problems into one scenario such as a bounded buffer where the buffer itself must also enforce reader writer semantics for a separate metadata field tracking total items processed so far.

> **Interview Tip**
> 
> When a problem combines two familiar shapes explicitly name both underlying problems and explain how their two solutions compose together rather than inventing an entirely new mechanism from scratch.

---

## 18. A Final Recap Of The Toolkit This Section Built

1. Shared state variable turn tracking through wait and notify for a small fixed number of roles
2. Counting semaphores for bounded resources and for coordinating a fixed number of participants
3. Barriers for requiring a specific group size to assemble before proceeding
4. Fair ordering flags for preventing one role from starving another under continuous arrivals
5. Helper threads for detecting a specific combination of conditions among several possibilities

---

## 19. Why Practicing Variations Matters More Than Memorizing Originals

Every exercise in this topic took a classic problem and changed exactly one dimension such as the number of participants the number of resources or the fairness requirement while the core fix remained recognizable. Real interviews test this exact adaptation skill far more often than the unmodified textbook version of any problem.

---

## 20. Exercise Eleven A Fizz Buzz Variant With A Skip Condition

Consider extending multithreaded fizz buzz with a fifth thread that must print a special marker for any number divisible by seven. This requires the same fizzbuzz before fizz before buzz priority ordering to now also account for a fourth possible overlapping condition.

- A number divisible by three five and seven needs its own highest priority check
- A number divisible by any two of the three factors needs the next tier of checks
- A number divisible by exactly one factor falls to the lowest tier before the plain number case

---

## 21. Exercise Twelve A Cigarette Smokers Variant With Four Ingredients

Extending the cigarette smokers problem to four possible ingredients with four smokers each missing one specific pairing requires more helper threads with one for each possible combination of three ingredients placed together following the exact same detection principle covered in the original problem.

**java**

```java
// one helper exists for each possible three ingredient combination out of four
// each helper waits for its exact three ingredients and signals the one smoker missing the fourth
```

*Extending the helper thread count to match every possible combination of ingredients the agent could place while following the exact same detection principle as the original three ingredient version*

---

## 22. Exercise Thirteen A Santa Claus Variant With Two Reindeer Teams

Consider two separate reindeer teams of five each where Santa can deliver toys once either full team has assembled. This requires two independent reindeer counters each triggering the exact same wake up path while still being subject to the same reindeer over elf priority rule.

---

## 23. Why These Deeper Variations Reward Structural Thinking

None of these deeper variations require inventing a genuinely new technique. Each one adds either more helper threads more counters or an additional priority tier layered on top of the exact mechanisms already covered in the original problems earlier in this section.

> **Interview Tip**
> 
> When facing a variation that initially looks unfamiliar explicitly ask whether it is really the original problem with one more dimension added rather than assuming it requires a completely new approach.

---

## 24. A Comparison Table Across The Core Techniques Revisited

| Technique | Primary Use | Key Risk If Misapplied |
|---|---|---|
| Shared state with wait notify | Fixed small number of turns | Missing while loop causing spurious wakeup bugs |
| Counting semaphores | Bounded resources or fixed participant counts | Wrong initial permit count breaking the logic |
| Barriers | Requiring a group to fully assemble | Forgetting the barrier resets automatically for the next round |
| Helper threads | Detecting a specific combination among many | Using too few helpers to cover every combination |

---

## 25. Final Practice Advice For This Entire Section

1. Work through each classic problem from memory without looking at a reference solution first
2. Deliberately vary one dimension of a solved problem and rebuild the fix from scratch
3. Explain your solution out loud as though presenting it live to an interviewer
4. Revisit any problem where your first instinct was to reach for an entirely new unfamiliar primitive

---

## 26. Closing Note On This Entire Interview Problems Section

Every classic problem covered across this section is a small self contained laboratory for the exact primitives introduced earlier in this course. Returning to them periodically after learning new techniques often reveals a cleaner solution than the one you found the first time through.

- Revisit dining philosophers after studying deadlock detection tools to see the connection more concretely
- Revisit the sleeping barber problem after studying the producer consumer pattern to notice the structural overlap
- Revisit the bounded buffer problem after studying lock free queues to compare a blocking and a non blocking solution side by side

---

## 27. One Last Reminder Before Moving On

The next section shifts from these individually named puzzles into full system design style problems where you will need to recognize and combine several of these primitives inside one larger realistic scenario rather than solving them in isolation.

---

## 28. Key Takeaway

1. Every classic synchronization problem in this section draws from a small recurring toolkit of coordination techniques
2. Recognizing which underlying shape a new variation actually has matters far more than memorizing exact solutions
3. Tracing through edge cases remains essential every time a familiar technique gets adapted to a new scenario
4. The next section moves from these classic interview problems into full system design style concurrency design problems
