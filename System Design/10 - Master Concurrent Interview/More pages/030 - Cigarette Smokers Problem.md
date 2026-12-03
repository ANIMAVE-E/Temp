# Cigarette Smokers Problem

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-cigarette-smokers-problem

*Picture a strange vending arrangement with three regular customers each already permanently supplied with exactly one ingredient needed to roll and smoke a cigarette. One customer always has tobacco one always has paper and one always has matches. A vending agent places exactly two of the three ingredients on a counter at random and only the customer already holding the missing third ingredient can step up and use them. The cigarette smokers problem models this exact asymmetric resource matching challenge.*

---

## 1. Understanding The Problem

An agent thread randomly places two of three possible ingredients such as tobacco paper and matches on a shared table. Each of three smoker threads permanently holds an unlimited supply of exactly one specific ingredient. Only the smoker holding the one ingredient not placed by the agent may pick up the two placed ingredients and smoke.

> 💡 **Definition**
> 
> This problem requires an agent thread to supply ingredients and smoker threads with different fixed ingredients to synchronize so that exactly the correct smoker makes and smokes a cigarette for each round. Each smoker only ever acts when the other two ingredients are the ones placed on the table.

---

## 2. Why This Problem Feels Trickier Than It Looks

Unlike most problems in this section where any waiting thread of a given role can proceed once signaled here exactly one specific smoker out of three must be identified correctly based on which two ingredients the agent happens to place. This makes a naive single semaphore per smoker insufficient on its own.

![The agent placing tobacco and paper so only the smoker who already has matches can proceed or placing tobacco and matches so only the smoker who already has paper can proceed or placing paper and matches so only the smoker who already has tobacco can proceed](../images/synchronization-problems-cigarette-smokers-problem/1788726507740-793835130.png)

---

## 3. The Classic Solution Using Helper Threads

The standard solution introduces one dedicated helper thread for each of the three possible ingredient pairings. Each helper watches specifically for its own pairing to appear on the table and signals only the one correct smoker's semaphore once it detects that exact pairing.

![The agent placing two specific ingredients on the table while a dedicated helper thread detects exactly that pairing and signals the semaphore belonging to the one correct smoker who can now proceed](../images/synchronization-problems-cigarette-smokers-problem/1788726508688-903422101.png)

**java**

```java
class CigaretteSmokers {
    private final Semaphore agentSem = new Semaphore(1);
    private final Semaphore tobaccoSem = new Semaphore(0);
    private final Semaphore paperSem = new Semaphore(0);
    private final Semaphore matchSem = new Semaphore(0);
    private final Semaphore tobaccoSmokerSem = new Semaphore(0);
    private final Semaphore paperSmokerSem = new Semaphore(0);
    private final Semaphore matchSmokerSem = new Semaphore(0);

    // helper for the tobacco and paper pairing signals the match smoker
    void tobaccoPaperHelper() throws InterruptedException {
        while (true) {
            tobaccoSem.acquire();
            paperSem.acquire();
            matchSmokerSem.release();
        }
    }
    // two more mirrored helpers exist for the other two possible pairings
}
```

*One dedicated helper thread per possible ingredient pairing where each one waits for both of its specific ingredients and then signals only the one smoker who genuinely needs that exact pairing*

---

## 4. Why A Naive Single Semaphore Per Ingredient Fails

Simply releasing a semaphore for each individually placed ingredient does not identify which specific pairing actually appeared on the table at once since the correct smoker depends on which two of the three ingredients were placed together rather than which single ingredient was placed.

---

## 5. Why The Agent Only Acts Once Per Round

The agent semaphore ensures only one round of ingredient placement happens at a time. The agent places two ingredients then waits until the correct smoker finishes smoking and signals back before placing the next round of two ingredients.

> **Interview Tip**
> 
> Explicitly explaining why a helper thread per pairing is needed instead of one semaphore per ingredient is the single most distinguishing insight interviewers look for in a strong answer to this specific problem.

---

## 6. Why This Problem Generalizes Beyond Cigarettes

The underlying pattern here of matching a randomly generated pair of conditions to exactly one of several possible consumers appears in real systems whenever a dispatcher must route a combination of available resources to the one specific worker that can actually use that exact combination.

---

## 7. Common Mistakes Engineers Make On This Problem

- Using one semaphore per ingredient instead of one helper thread per possible ingredient pairing
- Forgetting the agent semaphore which allows a new round to start before the current smoker actually finishes
- Signaling more than one smoker's semaphore for a single round which breaks the exclusivity the problem requires
- Assuming this problem is solved the same way as earlier turn based problems in this section without the additional pairing logic

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize when a simple per role semaphore is insufficient and design an additional layer of coordination namely the helper threads to correctly route a combined condition to exactly one consumer.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe why a single semaphore per ingredient cannot identify which specific pairing occurred
2. Introduce the concept of one dedicated helper thread per possible ingredient pairing
3. Explain how the agent semaphore keeps rounds from overlapping incorrectly
4. Walk through one full round end to end from the agent's placement through the correct smoker's completion

---

## 10. Common Misconceptions

- This problem is not solved by giving each smoker its own semaphore alone without any additional pairing detection logic
- The agent does not need to know which smoker will respond since it only needs to know which two ingredients it is placing
- This problem is not fundamentally different in structure from a dispatcher routing a combined signal to one of several possible handlers
- Helper threads here are not optional convenience since they are the actual mechanism that identifies the correct pairing

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is a single semaphore per ingredient insufficient to solve this problem correctly
2. What specific role does each helper thread play in identifying the correct smoker
3. Why is the agent semaphore necessary to keep rounds from overlapping
4. How does this problem's underlying pattern generalize beyond the specific cigarette smoking scenario

> 💡 **Self Check**
> 
> If you can explain exactly why one helper thread per ingredient pairing is required you have genuinely internalized this problem.

---

## 12. A Fully Worked Reference Implementation With All Three Helpers

Seeing every helper thread laid out side by side makes the pattern concrete rather than theoretical.

![An agent thread placing two random ingredients on the table while three separate helper threads each watch for one specific pairing and signal the one smoker who was missing exactly the third ingredient](../images/synchronization-problems-cigarette-smokers-problem/1788759051993-308740645.png)

**java**

```java
class CigaretteSmokers {
    private final Semaphore agentSem = new Semaphore(1);
    private final Semaphore tobaccoSem = new Semaphore(0);
    private final Semaphore paperSem = new Semaphore(0);
    private final Semaphore matchSem = new Semaphore(0);
    private final Semaphore tobaccoSmokerSem = new Semaphore(0);
    private final Semaphore paperSmokerSem = new Semaphore(0);
    private final Semaphore matchSmokerSem = new Semaphore(0);

    void agent() throws InterruptedException {
        while (true) {
            agentSem.acquire();
            int choice = randomChoice();
            if (choice == 0) { tobaccoSem.release(); paperSem.release(); }
            else if (choice == 1) { tobaccoSem.release(); matchSem.release(); }
            else { paperSem.release(); matchSem.release(); }
        }
    }

    void tobaccoPaperHelper() throws InterruptedException {
        while (true) { tobaccoSem.acquire(); paperSem.acquire(); matchSmokerSem.release(); }
    }

    void tobaccoMatchHelper() throws InterruptedException {
        while (true) { tobaccoSem.acquire(); matchSem.acquire(); paperSmokerSem.release(); }
    }

    void paperMatchHelper() throws InterruptedException {
        while (true) { paperSem.acquire(); matchSem.acquire(); tobaccoSmokerSem.release(); }
    }
}
```

*All three helper threads laid out together each watching for exactly one possible pairing and signaling exactly one specific smoker semaphore once that pairing appears*

---

## 13. Why Only One Helper Ever Actually Fires Per Round

Since the agent places exactly two ingredients per round only one helper's specific pair of semaphores ever both become available at once.

The other two helpers remain blocked waiting on an ingredient that was never placed this round so they simply never proceed until a future round happens to match their specific pairing.

---

## 14. The Agent Semaphore Lifecycle In Detail

![The agent semaphore starting with one permit letting the agent place two ingredients and release the corresponding two ingredient semaphores before blocking until the chosen smoker finishes and signals back](../images/synchronization-problems-cigarette-smokers-problem/1788759052871-324835431.png)

A smoker finishing its cigarette must release the agent semaphore so the next round can actually begin.

**java**

```java
void tobaccoSmoker() throws InterruptedException {
    while (true) {
        tobaccoSmokerSem.acquire();
        makeAndSmoke();
        agentSem.release();
    }
}
```

*A smoker acquiring its own dedicated semaphore released by its matching helper then making and smoking a cigarette before releasing the agent semaphore to start the next round*

---

## 15. Why Forgetting To Release The Agent Semaphore Deadlocks Everything

If a smoker finishes and forgets to release the agent semaphore no new round can ever begin at all.

Every single thread in the system including the agent every helper and every smoker would sit permanently blocked forever.

---

## 16. Comparing This Design To A Simpler But Broken Attempt

| Approach | Correctness | Reason |
|---|---|---|
| One semaphore per ingredient only | Broken | Cannot identify which pairing actually appeared |
| Helper thread per pairing | Correct | Each helper watches for exactly one specific combination |
| A single lock around everything | Overly restrictive | Serializes every round even when correctness does not require it |

---

## 17. Why A Single Lock Approach Would Actually Work But Waste Effort

Wrapping the entire agent and smoker interaction in one giant lock would technically produce correct behavior.

It would needlessly serialize every single round even when the helper thread approach already provides exactly the right amount of parallelism this problem actually needs.

---

## 18. Extending This Problem To Four Ingredients

Adding a fourth possible ingredient means the agent now places three ingredients per round instead of two. Four helper threads are needed with one per possible group of three ingredients out of the four available.

- Each helper still watches for exactly the specific set of ingredients that would leave exactly one smoker missing their piece
- The number of helpers grows combinatorially as more ingredients are added
- The core detection principle itself never changes regardless of how many ingredients exist

---

## 19. Real World Systems That Mirror This Exact Pattern

A payment processing system that only completes a transaction once both a fraud check and an inventory check have independently succeeded mirrors this exact combined condition detection pattern.

A dedicated coordinator thread watching for that specific combination of two completed checks plays the same role a helper thread plays in this classic problem.

---

## 20. Quick Practice Questions

1. Why does each helper thread need to watch for exactly one specific pairing of ingredients
2. What would happen if a smoker forgot to release the agent semaphore after finishing
3. Why is a single lock around everything correct but wasteful compared to the helper thread approach
4. How many helper threads would four possible ingredients require

---

## 21. Why This Problem Rarely Comes Up In Everyday Coding Work

Unlike a bounded buffer or a thread pool this specific coordination shape is genuinely rare in ordinary application code.

It survives as a teaching problem specifically because it forces a candidate to abandon the instinct of one semaphore per resource and design a genuinely different detection mechanism instead.

---

## 22. How To Recognize This Shape In A Novel Problem

- Multiple independent conditions must combine before exactly one specific consumer can proceed
- No single condition alone determines which consumer should act
- A naive per condition semaphore cannot distinguish which specific combination actually occurred

---

## 23. A Note On Testing This Design Thoroughly

Verifying this solution under a stress test that runs many rounds rapidly is important since the specific race the helper threads prevent only manifests under genuine timing pressure.

> **Interview Tip**
> 
> Mentioning that you would stress test this solution with many rapid rounds rather than trusting a single manual run through demonstrates the same testing discipline covered for other classic problems earlier in this section.

---

## 24. Closing Thought Before The Next Problem

Carrying forward the exact instinct of naming what specific combination of conditions a scenario requires will serve you well throughout the rest of this course and in any real system where several independent signals must align before one specific action can safely proceed.

---

## 25. A Short Recap List

- The agent controls exactly one round of ingredient placement at a time
- Helper threads detect combinations rather than individual ingredients
- The smoker missing exactly the placed pair proceeds while the other two wait

---

## 26. Key Takeaway Revisited

> **Interview Tip**
> 
> This problem is one of the clearest illustrations in this entire course of why a simple per resource semaphore is sometimes insufficient and a dedicated detection mechanism is genuinely required instead.

---

## 27. Key Takeaway

1. This problem requires identifying a specific combined condition rather than signaling a single generic role
2. One dedicated helper thread per possible ingredient pairing correctly routes control to exactly the right smoker
3. The agent semaphore keeps each round of ingredient placement cleanly separated from the next
4. The next topic covers the santa claus problem which introduces coordinating two entirely different group sizes at once
