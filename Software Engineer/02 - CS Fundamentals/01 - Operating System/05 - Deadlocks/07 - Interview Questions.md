# Interview Questions

*Operating System › Deadlocks*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-interview-questions

*This closing chapter of the Deadlocks module is built differently from the rest of it. Instead of introducing new theory, it works through twelve real interview style questions that pull together everything covered across What Is a Deadlock, Four Necessary Conditions, Deadlock Prevention, Deadlock Avoidance, Bankers Algorithm, Detection and Recovery, and Resource Allocation Graph, so you can walk into an interview and answer with confidence rather than just recognition.*

Interviewers rarely ask you to recite a definition and move on. They want to see that you understand why each idea matters, that you can spot a deadlock hiding in a short code snippet, and that you can reason about tradeoffs out loud. Each question below is answered the way a strong candidate would answer it in a real interview, with enough depth to show genuine understanding, plus a small diagram wherever a picture makes the idea click faster than more words would.

> **How to use this chapter**
> 
> Read this after finishing the rest of the Deadlocks module. It assumes you already know the vocabulary and is meant as review and rehearsal for an interview, not a first introduction to any of these ideas.

---

## 1. Conceptual Questions

#### What is a deadlock, and how is it different from a process that is just slow?

A deadlock is a permanent standstill among two or more processes, where every process in the set is waiting for a resource that is held by another process in that very same set, and none of them will ever proceed without outside help. This is different from a process that is simply slow. A slow process is still making forward progress, even if that progress is delayed by a busy processor, a full disk queue, or a network reply that takes longer than expected. Given enough time, a slow process finishes on its own.

A deadlocked process, by contrast, is not merely delayed, it is stuck. No amount of waiting will free it, because the very resource it needs is held by a process that is itself waiting on something the first process holds. The question an interviewer is really listening for is this one: will the wait resolve on its own if you simply give the system more time? If yes, it is ordinary blocking. If no, it is a deadlock, and only intervention such as killing a process or forcibly reclaiming a resource will break it.

![What is a deadlock, and how is it different from a process that is just slow?](../images/deadlock-interview-questions/1785408659199-424342567.png)

#### What are the four necessary conditions for deadlock?

Four conditions were identified as necessary for a deadlock to occur, meaning all four must hold at the same moment. They are mutual exclusion, hold and wait, no preemption, and circular wait. Mutual exclusion means at least one resource is held in a non shareable way, so only one process can use it at a time. Hold and wait means a process is holding at least one resource while it is simultaneously waiting to acquire another one that is currently held elsewhere.

No preemption means a resource cannot be forcibly taken away from a process, it can only be released voluntarily once that process is done using it. Circular wait means there is a cycle of two or more processes, where each one is waiting for a resource held by the next process in the cycle. The reason this list matters so much in interviews is that every prevention technique works by permanently ruling out exactly one of these four conditions, so knowing the list cold is the foundation for answering nearly every other question in this chapter.

| Condition | In one sentence |
|---|---|
| Mutual exclusion | At least one resource is held exclusively, so only one process can use it at a time |
| Hold and wait | A process holds a resource while waiting to acquire another one held elsewhere |
| No preemption | A held resource can only be released voluntarily, never taken away by force |
| Circular wait | A cycle of processes exists where each is waiting on the next in the cycle |

> **The key fact to remember**
> 
> Remove any one of the four conditions and deadlock becomes structurally impossible. That single fact is the entire idea behind deadlock prevention.

#### What is the difference between deadlock prevention and deadlock avoidance?

Deadlock prevention works at design time. It changes the rules of the system so that one of the four necessary conditions can never hold, no matter what order processes happen to request resources in. For example, forcing every process to request all of its resources in a single fixed global order removes circular wait entirely, since a cycle cannot form if every process only ever requests resources in increasing order.

Deadlock avoidance works at run time instead. It leaves all four conditions possible in principle, but before granting any resource request, it checks whether granting that specific request could ever lead to a deadlock later, using information about the maximum resources each process might eventually claim. The Bankers Algorithm is the classic example, it only grants a request if the resulting state is still safe. Prevention trades away some flexibility for a guarantee that holds by construction, while avoidance keeps more flexibility but pays a runtime cost on every request and needs to know future maximum demands in advance, which is often unrealistic to ask for.

| Aspect | Prevention | Avoidance |
|---|---|---|
| When it acts | Design time, baked into the rules | Run time, checked on every request |
| What it needs | Nothing extra beyond the rule itself | Each process declared maximum claim in advance |
| Cost | Paid once, in reduced flexibility | Paid repeatedly, as a safety check per request |
| Guarantee | Deadlock is structurally impossible | Deadlock is avoided as long as claims were honest |

#### Why do many operating systems just ignore the possibility of deadlock?

This strategy is often called the ostrich algorithm, after the myth that an ostrich buries its head in the sand to avoid a threat. General purpose operating systems, the kind that run most desktops and servers, mostly choose to do nothing special about deadlock at all. They neither prevent it structurally, nor avoid it at run time, nor actively hunt for it in the background.

The reasoning is a plain cost benefit tradeoff. Deadlocks between arbitrary user processes are rare in practice, and the machinery needed to prevent or avoid them everywhere, resource ordering constraints, safety checks on every allocation, tracking maximum claims in advance, would slow down every single resource request across the entire system, all to guard against an event that might happen once in a very long while. It is often cheaper to simply kill or restart the small number of processes that get stuck than to pay that tax on every allocation, all day, for every process on the machine. The ostrich algorithm is a deliberate engineering tradeoff used by production systems, not laziness, and framing it that way in an interview, as a cost benefit decision rather than the operating system simply failing to handle deadlock, is exactly what a strong answer sounds like.

---

## 2. Scenario Based Questions

#### Can you give a real example of a deadlock in code?

The smallest and most common deadlock in real systems involves exactly two threads and two locks, acquired in opposite order. Thread A acquires lock one and then tries to acquire lock two. At the same time, Thread B acquires lock two and then tries to acquire lock one. If the timing lines up so that Thread A grabs lock one right as Thread B grabs lock two, both threads now hold one lock each and are waiting on the other forever.

**c**

```c
// Thread A
lock(lock1);
lock(lock2);   // blocks forever if Thread B already holds lock2
do_work();
unlock(lock2);
unlock(lock1);

// Thread B
lock(lock2);
lock(lock1);   // blocks forever if Thread A already holds lock1
do_work();
unlock(lock1);
unlock(lock2);
```

All four necessary conditions are present here. The locks are held exclusively, satisfying mutual exclusion. Each thread holds one lock while waiting for the other, satisfying hold and wait. Neither thread will ever release its lock early to let the other proceed, satisfying no preemption. And Thread A waiting on lock two while Thread B waits on lock one forms a two thread circular wait. This exact shape is usually the first deadlock a programmer meets in real multi threaded code, most often while adding a second lock to code that already worked fine with just one.

![Can you give a real example of a deadlock in code?](../images/deadlock-interview-questions/1785408659199-944984705.png)

#### How does resource ordering prevent deadlock?

Resource ordering, also called lock ordering, is the most common prevention technique used in real systems, precisely because it directly removes circular wait, one of the four necessary conditions, while leaving the other three intact. The idea is simple, assign every resource in the system a fixed global number, and require every process to request resources only in increasing order of that number, never skipping around.

If every process obeys this rule, a cycle can never form. Picture a cycle of processes each waiting on the next, if every edge in that cycle had to go from a lower numbered resource toward a higher numbered one, the cycle would eventually have to come back down to a lower number to close the loop, which breaks the rule. So the rule and a cycle can never coexist. This is exactly the fix for the two thread two lock example above, if both threads always locked lock one before lock two, the deadlock could never happen no matter how the timing lines up.

![How does resource ordering prevent deadlock?](../images/deadlock-interview-questions/1785408758466-67819329.png)

#### Here is a short piece of code with two functions that each lock two mutexes. Can you spot the bug, and fix it?

Consider a transfer function that safely moves money between two shared accounts by locking both of their mutexes first.

**c**

```c
// Locks accounts in the order they were passed in
void transfer(Account *from, Account *to, int amount) {
    lock(from->mutex);
    lock(to->mutex);
    from->balance -= amount;
    to->balance += amount;
    unlock(to->mutex);
    unlock(from->mutex);
}

// Caller one, on thread 1
transfer(accountA, accountB, 50);

// Caller two, on thread 2, running at the same time
transfer(accountB, accountA, 30);
```

The bug is that transfer locks whichever account was passed as from first, and whichever account was passed as to second, so the effective lock order depends entirely on the order the caller happens to pass the two accounts in. When thread 1 calls transfer with accountA then accountB, and thread 2 calls transfer with accountB then accountA at nearly the same time, thread 1 can lock accountA and then wait for accountB, while thread 2 has already locked accountB and is waiting for accountA. That is a textbook circular wait between exactly two threads and two mutexes, identical in shape to the two thread two lock example earlier in this chapter, just dressed up as a bank transfer.

**c**

```c
// Always locks the two accounts in a fixed global order,
// regardless of which one is logically the "from" account.
void transfer(Account *from, Account *to, int amount) {
    Account *first  = (from->id < to->id) ? from : to;
    Account *second = (from->id < to->id) ? to : from;

    lock(first->mutex);
    lock(second->mutex);

    from->balance -= amount;
    to->balance += amount;

    unlock(second->mutex);
    unlock(first->mutex);
}
```

The fix applies the resource ordering idea from the previous question. Instead of locking in whatever order the caller happens to pass the accounts, the function always locks the account with the smaller identifier first, no matter which one is logically the source or destination of the transfer. Now every thread calling transfer, regardless of argument order, takes locks in the same global order, so a circular wait can never form between any two callers.

![Here is a short piece of code with two functions that each lock two mutexes. Can you spot the bug, and fix it?](../images/deadlock-interview-questions/1785408758467-272155169.png)

---

## 3. Avoidance and Safe State Questions

#### What is a safe state?

A state of the system, meaning the current allocation of resources plus the current outstanding requests, is called safe if there exists at least one order in which every process could still finish, one at a time, using only the resources currently available plus what gets freed as each earlier process in that order completes. If such an order exists, the system can guarantee every process will eventually finish, even in the worst case where every process ends up requesting its full maximum claim.

A state that is not safe is called unsafe, but it is worth being precise here, an unsafe state is not the same thing as a deadlock. An unsafe state simply means no guaranteed safe order exists, it is entirely possible that processes still finish fine if they happen to be lucky about what they request next, but there is no order the system can point to and promise will always work. A deadlock is a stronger, already realized situation, an actual circular wait happening right now with no possible way out. Every deadlocked state is unsafe, but plenty of unsafe states never actually deadlock.

![What is a safe state?](../images/deadlock-interview-questions/1785408758468-839627088.png)

> **Why this distinction matters**
> 
> Deadlock avoidance, including the Bankers Algorithm, works entirely by refusing any resource request that would move the system from a safe state into an unsafe one. It never has to detect an actual deadlock, because it never allows the system to enter a state where one could become unavoidable.

#### Explain the Bankers Algorithm at a high level.

The Bankers Algorithm is the best known deadlock avoidance algorithm, named for its resemblance to how a cautious banker extends loans without ever risking being unable to satisfy every customer. Each process declares in advance the maximum number of instances of each resource type it might ever need over its lifetime. Whenever a process actually requests some resources, the algorithm does not just check whether enough units are currently free, it pretends to grant the request, then asks a deeper question, if this is granted, does the resulting state remain safe.

It answers that question by running a safety check, trying to find some order in which every process, including the one that just received resources, could still finish using only what is currently available plus what gets released as each process completes in turn. If such an order exists, the tentative grant is confirmed and the request is genuinely allocated. If no such order exists, the grant is undone and the requesting process simply waits, even though the resources it asked for were technically free at that moment. The full worked example with real numbers and a step by step safety check walkthrough lives in the dedicated Bankers Algorithm topic, this answer is meant to be the confident summary you would give before diving into those numbers if an interviewer asks for more.

![Explain the Bankers Algorithm at a high level.](../images/deadlock-interview-questions/1785408758468-321858019.png)

---

## 4. Detection and Recovery Questions

#### How would you detect a deadlock in a running system?

Detection works after the fact. Unlike avoidance, it does not try to stop a deadlock from forming, it periodically checks whether one has already formed. The standard tool is the wait for graph, a directed graph where each node is a process, and an edge from process X to process Y means X is currently waiting for a resource that Y is holding. This graph can be built directly from the system resource allocation graph by collapsing out the resource nodes, keeping only the process to process waiting relationships.

Once the wait for graph is built, detecting a deadlock becomes a graph problem, run a cycle detection algorithm over it, for example a depth first search that watches for a node reappearing on the current search path. If a cycle exists, every process on that cycle is deadlocked, because each one is waiting, directly or indirectly, for a resource held by the next process in the cycle, all the way back to itself. If no cycle exists, no deadlock is currently present, even if some processes happen to be waiting. One subtlety worth mentioning if the interviewer pushes further, when every resource type has only a single instance, a cycle in the wait for graph is both necessary and sufficient for deadlock, but when resource types have multiple identical instances, a more general reduction algorithm is needed, since a cycle alone is no longer guaranteed to mean deadlock.

![How would you detect a deadlock in a running system?](../images/deadlock-interview-questions/1785408758468-602007403.png)

#### If you detect a deadlock, what are your options for recovering from it?

There are two broad families of recovery, process termination and resource preemption, and a good interview answer walks through the tradeoffs of each rather than just naming them. Process termination breaks the cycle by killing one or more of the deadlocked processes outright, freeing every resource that process held. You can kill every process in the cycle at once, which is fast and simple but wastes all of their work, or kill them one at a time, rechecking for deadlock after each kill, which does less unnecessary damage but costs more time and repeated detection work.

Resource preemption instead forcibly takes a resource away from one process in the cycle and gives it to another, without necessarily killing anything. This is more surgical, but it is genuinely hard to do safely, the preempted process usually needs to be rolled back to some earlier safe point, since it can no longer safely continue holding only part of what it needs, and the system has to guard against starvation, where the same unlucky process keeps getting its resources preempted every time and never actually finishes. In both families, choosing which process to victimize is itself a real decision, usually based on priority, how much computation would be lost, and how many resources the process is holding.

| Recovery option | Tradeoff |
|---|---|
| Kill every process in the cycle | Fast and simple, but wastes all of their completed work |
| Kill processes one at a time | Wastes less work, but costs more time and repeated detection |
| Preempt a resource and roll back | Surgical and avoids killing a process, but is hard to do safely and risks starvation |

![If you detect a deadlock, what are your options for recovering from it?](../images/deadlock-interview-questions/1785408758468-872789155.png)

---

## 5. One More Concept Worth Knowing

#### What is livelock, and how is it different from deadlock?

Livelock is a close cousin of deadlock that trips up a lot of candidates who only prepared for the classic definition. In a deadlock, every process involved is genuinely blocked, sitting still, doing nothing, waiting on a resource that will never come. In a livelock, no process is ever blocked at all, every process keeps actively changing state, running instructions, responding to the other process, but the group as a whole still never makes any real forward progress.

The classic intuitive picture is two people who meet walking toward each other in a narrow hallway. Both politely try to step aside to let the other pass, but they both happen to step the same direction at the same moment, so they are still blocking each other. Both apologize and step aside again, and again pick the same direction. Neither person is ever frozen, both are constantly moving and reacting to the other, yet neither one ever actually gets past the other and down the hallway.

In software, livelock often shows up in code written specifically to avoid deadlock, for example two threads that each release a lock and retry whenever they detect they cannot get the second lock they need, meant to prevent the classic hold and wait deadlock. If both threads happen to retry on the same rhythm, they can keep releasing and reacquiring locks in lockstep forever, backing off for each other endlessly without either one ever completing. The usual fix is to add randomness to the retry timing, so the pattern that keeps both threads perfectly in sync eventually breaks by chance.

![What is livelock, and how is it different from deadlock?](../images/deadlock-interview-questions/1785408758469-765211406.png)

> **The one line answer to remember**
> 
> Deadlock is processes stuck waiting and doing nothing. Livelock is processes staying busy and reacting to each other, but never actually finishing anything.

---

## 6. Final Review Checklist Before Your Interview

Before walking into an interview, it helps to compress each topic in this module down to a single sentence you can say out loud without hesitating. Here is one takeaway for each of the other topics in the Deadlocks module, in the order you would normally learn them.

1. What Is a Deadlock: a deadlock is a permanent standstill where every process in a set is waiting for a resource held by another process in that same set, and no amount of waiting alone will ever resolve it.
2. Four Necessary Conditions: mutual exclusion, hold and wait, no preemption, and circular wait must all hold at once for deadlock to occur, and removing any single one makes deadlock impossible.
3. Deadlock Prevention: rule out one of the four conditions structurally at design time, most commonly by forcing a fixed global order on resource requests to remove circular wait.
4. Deadlock Avoidance: keep all four conditions possible in principle, but check every resource request at run time and only grant it if the resulting state is still safe.
5. Bankers Algorithm: the classic avoidance algorithm, it grants a request only if some order still exists in which every process could finish using currently available resources.
6. Detection and Recovery: periodically build a wait for graph and search it for cycles, then recover by terminating processes, preempting resources, or some mix of both.
7. Resource Allocation Graph: model processes, resources, and their requests and assignments as a graph, a cycle in it is a warning sign, and with single instance resources a cycle means deadlock has already happened.

> If you can defend each of these seven sentences with a follow up example on demand, you are ready.

