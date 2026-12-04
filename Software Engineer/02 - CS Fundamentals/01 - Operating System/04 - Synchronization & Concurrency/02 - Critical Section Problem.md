# Critical Section Problem

*Operating System › Synchronization & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/critical-section-problem

*The critical section problem is the formal question of how a group of concurrent processes can safely share resources without stepping on each other. It asks for a protocol that keeps processes correct and responsive even when their execution order is unpredictable.*

![critical-section-problem](../images/critical-section-problem/1785408416408-499412781.png)

## 1. What Is the Critical Section Problem

A critical section is a segment of code where a process reads or writes data shared with other processes, such as a shared variable, file, or data structure. If two processes execute their critical sections at the same time, the shared data can end up in an inconsistent or corrupted state.

The critical section problem is the task of designing a protocol that processes follow so that no two of them ever execute inside their critical sections simultaneously. A correct solution must work regardless of the relative speed of the processes or how the scheduler interleaves them.

> **Not just about locking**
> 
> The problem is not only about keeping processes out of each other way. A valid solution also has to guarantee that waiting processes eventually get in, and that the system as a whole keeps moving forward.

---

## 2. Anatomy of a Process With a Critical Section

Any process that touches shared data can be structured into four regions that repeat in a loop. Each region has a distinct job, and a correct synchronization protocol only needs to control the first two.

![Anatomy of a Process With a Critical Section](../images/critical-section-problem/1785408416409-560699278.png)

- Entry Section: the code that requests permission to enter the critical section.
- Critical Section: the code that actually accesses the shared resource.
- Exit Section: the code that releases permission so other processes can proceed.
- Remainder Section: everything else the process does, which touches no shared state.

**c**

```c
while (true) {
    // entry section
    acquire_lock();

    // critical section
    access_shared_resource();

    // exit section
    release_lock();

    // remainder section
    do_other_work();
}
```

---

## 3. The Three Required Properties

A solution to the critical section problem is only correct if it satisfies three properties together. Satisfying just one or two of them is a common source of bugs, since each property guards against a different failure mode.

| Property | What It Guarantees | What Happens If Violated |
|---|---|---|
| Mutual Exclusion | Only one process executes its critical section at a time. | Two processes corrupt shared data at the same time. |
| Progress | The decision of who enters next cannot be postponed forever when no one is inside. | The system can stall even though the critical section is free. |
| Bounded Waiting | There is a finite limit on how many times other processes can go ahead of a waiting process. | A process can be starved indefinitely even though mutual exclusion holds. |

#### 3.1 Mutual Exclusion

Mutual exclusion means that at any given moment, at most one process is executing inside its critical section. Every other process that wants in must wait until the occupying process finishes and exits.

![Mutual Exclusion](../images/critical-section-problem/1785408416409-529913004.png)

#### 3.2 Progress

Progress means that when no process is currently in its critical section, the choice of which waiting process enters next cannot be delayed indefinitely. Only processes that actually want to enter get a say in that decision.

Processes that are not trying to enter their critical section at all must never be allowed to block that decision. If the system keeps deliberating forever while the critical section sits empty, progress has been violated.

![Progress](../images/critical-section-problem/1785408416410-451828418.png)

#### 3.3 Bounded Waiting

Bounded waiting means there is a fixed limit on how many times other processes are allowed to enter their critical section after a process has requested entry and before that request is granted. Without this bound, a process could be skipped over and over forever, a failure known as starvation.

![Bounded Waiting](../images/critical-section-problem/1785408416410-260578360.png)

---

## 4. Classic Solution Attempts

Two solutions come up repeatedly in operating systems courses because they illustrate the two fundamental approaches to the problem: pure software coordination and direct hardware support. Modern systems rarely use either one directly, but understanding them makes locks, mutexes, and semaphores much easier to reason about.

#### 4.1 Peterson Solution

Peterson Solution is a software only algorithm for two processes that uses two interest flags and a shared turn variable. Each process sets its own flag to show it wants in, then politely defers to the other process by setting turn to the other process id and waiting until either the other process loses interest or it is genuinely this process turn.

![Peterson Solution](../images/critical-section-problem/1785408416410-913749081.png)

#### 4.2 Hardware Support: TestAndSet and Compare and Swap

Modern CPUs provide atomic instructions such as TestAndSet and Compare and Swap that combine a read, a modify, and a write into one step the hardware guarantees cannot be interrupted. A lock built on these instructions is simple: a process spins until the atomic instruction reports the lock was free and grabs it in the same step.

![Hardware Support: TestAndSet and Compare and Swap](../images/critical-section-problem/1785408416624-513338585.png)

---

## 5. Why Pure Software Solutions Are Rarely Used Today

Peterson Solution works correctly, but it only handles two processes, generalizing it to N processes is notoriously tricky and inefficient. It also relies on busy waiting, where a blocked process spins in a loop burning CPU cycles instead of sleeping.

Real systems build on hardware atomic instructions and let the operating system put waiting processes to sleep instead of spinning. That combination is packaged into the practical tools engineers actually use day to day: mutexes and semaphores, both covered as their own topics.

![Why Pure Software Solutions Are Rarely Used Today](../images/critical-section-problem/1785408416625-266280077.png)

> Peterson Solution and TestAndSet are not meant to be reimplemented at work. They exist so that mutexes and semaphores stop looking like magic.

---

## 6. Common Mistakes

- Treating mutual exclusion as the whole problem and forgetting that progress and bounded waiting are separate, independently checkable requirements.
- Assuming any protocol that stops two processes from colliding is automatically a complete and correct solution.
- Ignoring starvation because mutual exclusion still holds, even though a process can be waiting forever.
- Believing busy waiting is free just because the code compiles and runs correctly on a lightly loaded system.

> **Correct is not the same as complete**
> 
> A protocol can prevent corruption and still be a broken solution to the critical section problem if it starves a process or allows the system to stall while the critical section sits empty.

![Common Mistakes](../images/critical-section-problem/1785408416626-573590915.png)

---

## 7. Interview Angle

Interviewers frequently ask for the three properties by name and expect a precise one line definition of each, not a vague description of locking. Being able to state mutual exclusion, progress, and bounded waiting from memory, and explain what breaks when each one is missing, signals real understanding rather than memorized syntax.

> **Quick recall check**
> 
> Mutual Exclusion: only one process inside at a time. Progress: the entry decision cannot be postponed forever when the section is free. Bounded Waiting: a waiting process can only be passed over a limited number of times.

