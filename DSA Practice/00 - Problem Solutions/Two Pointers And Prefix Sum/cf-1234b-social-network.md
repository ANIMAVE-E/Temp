# Social Network

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, data-structures, simulation · Category: Two Pointers And Prefix Sum

> Simulate a chat display holding at most k conversations with least recently used eviction, using an ordered list maintained through every message.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1234b-social-network  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1234b-social-network

## Problem Statement

A chat application shows conversations with at most k different people at once, ordered from most recently active to least. When a message arrives from someone already shown, their conversation simply moves to the front. When a message arrives from someone not currently shown, and the display is already full, the least recently active conversation is removed to make room, and the new sender's conversation is added at the front. Given n messages in order, report which conversations remain displayed once every message has been processed, listed from most to least recently active.

![Every incoming message either refreshes an already shown conversation or evicts the least recently active one to make room for a new sender.](../images/cf-1234b-social-network/1786441665903-988689543.png)

*Every incoming message either refreshes an already shown conversation or evicts the least recently active one to make room for a new sender.*

| Field | Detail |
|---|---|
| Problem Summary | Simulate a chat display holding at most k conversations, evicting the least recently active one when a new sender arrives and the display is full. |
| Input | The number of messages, the display capacity, and the sequence of message senders. |
| Output | The conversations remaining displayed at the end, from most to least recently active. |
| Constraints | The number of messages and the display capacity stay small enough that even a direct simulation performs well. |
| Requirements | A message from someone already shown only refreshes their position, never removes anyone. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Recency ordered simulation, recognizing that maintaining the currently shown conversations in order from most to least recently used always keeps the correct eviction candidate sitting at the very back. |
| Difficulty | Beginner |
| Tags | Two Pointers, Data Structures, Simulation |
| Interview Focus | Recognizing that a fixed capacity cache with a least recently used eviction rule is a classic pattern, and that maintaining strict recency order is what makes both membership checks and evictions straightforward. |

---

## Understand the Problem

Since the display always shows at most k conversations, ordered by how recently each was active, processing a message only ever requires 2 possible actions: if the sender is already shown, move their conversation to the front, or if not, and the display is full, remove whichever conversation currently sits at the very back before adding the new sender's conversation to the front. Keeping this exact recency order intact throughout the simulation is what guarantees the correct conversation gets evicted every time.

> **A Simple Way to Picture This**
> 
> Picture a stack of recently used name tags, pulling a name to the top whenever it messages again, and dropping the bottom tag onto the floor whenever a brand new name needs to join a full stack.

---

## Understand with Examples

### Example: 7 messages, capacity 2

With messages arriving from 1, 2, 3, 2, 1, 3, 2 in order, and a display capacity of 2, the conversations shown after each message evolve step by step, evicting whichever conversation was least recently active whenever a brand new sender arrives on a full display, ending with conversations 2 and 1 remaining, in that order of recency.

![Moving an already shown sender to the front, or evicting the back and inserting a new sender, correctly maintains the display through every message.](../images/cf-1234b-social-network/1786441668541-508103387.png)

*Moving an already shown sender to the front, or evicting the back and inserting a new sender, correctly maintains the display through every message.*

### Example: why an already shown sender never causes an eviction

When a message arrives from someone whose conversation is already displayed, no eviction happens at all, since the display was never actually full of new information, only refreshed in its ordering, moving that conversation directly to the front.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the display only ever needs to track which conversations are currently shown and their relative recency order.  
>   
> Observation 2: a message from an already shown sender only changes ordering, moving that conversation to the front, without changing which conversations are displayed.  
>   
> Observation 3: a message from a new sender, when the display is already full, always evicts whichever conversation currently sits at the very back, since that is by definition the least recently active 1.  
>   
> Observation 4: processing messages 1 at a time and updating this ordered display directly after each 1 correctly maintains the true state at every point.  
>   
> Observation 5: after processing every message, the final ordered display is exactly the answer.

![Processing messages 1 at a time, moving already shown senders to the front or evicting the back for new ones, directly simulates the true final display.](../images/cf-1234b-social-network/1786441670373-983288893.png)

*Processing messages 1 at a time, moving already shown senders to the front or evicting the back for new ones, directly simulates the true final display.*

This turns the problem into 1 pass through the messages, maintaining an ordered display as it goes.

---

## Brute Force Solution

A brute force approach might, for every message, rescan the entire currently shown list from scratch to check whether the sender is already present, then apply the appropriate update.

### Step by step algorithm

- Start with an empty list representing the currently shown conversations.
- For each message, scan through the entire current list checking whether the sender already appears in it.
- If found, remove the sender from their current position and reinsert them at the front.
- If not found, and the list has reached its capacity, remove the very last conversation before inserting the new sender at the front.
- Report the final list once every message has been processed.

![Rescanning the entire displayed list from scratch for every single message repeats a check that could be answered instantly with the right tracking.](../images/cf-1234b-social-network/1786441672364-508694381.png)

*Rescanning the entire displayed list from scratch for every single message repeats a check that could be answered instantly with the right tracking.*

**python**

```python
def brute_force(n, k, senders):
    display = []

    for sender in senders:
        if sender in display:
            display.remove(sender)
            display.insert(0, sender)
        else:
            if len(display) == k:
                display.pop()
            display.insert(0, sender)

    return display
```

**java**

```java
static List<Integer> bruteForce(int n, int k, int[] senders) {
    // Rescan the entire displayed list from scratch for every
    // message, workable here but not the cleanest approach.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, int k, vector<int>& senders) {
    // Rescan the entire displayed list from scratch for every
    // message, workable here but not the cleanest approach.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every message directly checks and updates the displayed list, guaranteeing correctness by exactly following the problem's own rules.
- Removing and reinserting at the front matches the recency ordering requirement exactly.
- This approach works correctly and is fast enough given the small limits here, though a more efficient structure would matter at a larger scale.

---

## Analyze the Brute Force

Rescanning the entire displayed list for every message means the total work grows with the number of messages multiplied by the display capacity, which stays entirely practical given the small limits in this version of the problem, though it would become a bottleneck if either value grew significantly larger.

> **Time and Space Complexity**
> 
> Time: O(number of messages times display capacity), from rescanning per message.  
> Space: O(display capacity), for the displayed list.

This motivates using a structure supporting faster membership checks and reordering, useful if the limits were to grow much larger.

---

## Optimize the Solution

Maintain the currently shown conversations directly as an ordered list, processing each message by checking membership and updating the front or evicting the back exactly as the rules describe, using a supporting lookup structure to make the membership check itself fast regardless of display size.

![Combining an ordered list with a fast lookup structure keeps every message's processing quick, even as the display capacity grows.](../images/cf-1234b-social-network/1786441674537-516071089.png)

*Combining an ordered list with a fast lookup structure keeps every message's processing quick, even as the display capacity grows.*

- Maintain the displayed conversations as an ordered sequence from most to least recently active.
- Maintain a separate fast lookup structure recording which senders currently appear in this sequence.
- For each message, use the lookup structure to check membership in constant time.
- If the sender is already shown, move their conversation to the front of the sequence.
- If not, evict the conversation at the very back when the display is full, then insert the new sender at the front, updating the lookup structure to match.

---

## Optimized Solution

### Dry run for the earlier 7 message example

Processing senders 1, 2, 3, 2, 1, 3, 2 in order with a capacity of 2, the display evolves through 1, then 2 then 1, then 3 then 2 after evicting 1, then unchanged for the repeat of 2, then 1 then 3 after evicting 2, then unchanged for the repeat of 3, then finally 2 then 1 after evicting 3, ending with 2 and 1 remaining, matching the earlier walkthrough exactly.

### Why This Works

Since the displayed conversations are always kept in exact recency order, the conversation sitting at the very back is always guaranteed to be the least recently active 1 at that moment, making it always the correct choice for eviction whenever a new sender needs room, and moving an already shown sender directly to the front correctly reflects that their conversation just became the most recently active, keeping the entire ordering accurate throughout every single message processed.

### Code walkthrough

**python**

```python
def solve(n, k, senders):
    display = []
    shown = set()

    for sender in senders:
        if sender in shown:
            display.remove(sender)
            display.insert(0, sender)
        else:
            if len(display) == k:
                removed = display.pop()
                shown.discard(removed)
            display.insert(0, sender)
            shown.add(sender)

    return display
```

**java**

```java
static List<Integer> solve(int n, int k, int[] senders) {
    LinkedList<Integer> display = new LinkedList<>();
    Set<Integer> shown = new HashSet<>();

    for (int sender : senders) {
        if (shown.contains(sender)) {
            display.remove((Integer) sender);
            display.addFirst(sender);
        } else {
            if (display.size() == k) {
                int removed = display.removeLast();
                shown.remove(removed);
            }
            display.addFirst(sender);
            shown.add(sender);
        }
    }
    return display;
}
```

**cpp**

```cpp
vector<int> solve(int n, int k, vector<int>& senders) {
    list<int> display;
    unordered_set<int> shown;

    for (int sender : senders) {
        if (shown.count(sender)) {
            display.remove(sender);
            display.push_front(sender);
        } else {
            if ((int)display.size() == k) {
                shown.erase(display.back());
                display.pop_back();
            }
            display.push_front(sender);
            shown.insert(sender);
        }
    }
    return vector<int>(display.begin(), display.end());
}
```

---

## Further Optimization (If Possible)

Since a doubly linked list combined with a hash map from sender to their position node supports both membership checks and moving an entry to the front in constant time, this approach could be extended to run in time proportional only to the number of messages, entirely independent of the display capacity, which matters once both values grow much larger than in this version.

> **Why There Is Only One Real Rule Here**
> 
> Every message must be processed at least once to determine its effect on the display, so no approach can skip fewer than 1 pass through the messages.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan per message) | O(number of messages times display capacity) | O(display capacity) | Correct and fast enough at this problem's small scale. |
| Ordered list with fast lookup | O(number of messages times display capacity), with faster membership checks | O(display capacity) | A cleaner approach, extendable to constant time per message with a linked structure. |

---

## Key Takeaways

The core idea is that a fixed capacity display following a least recently used eviction rule is naturally maintained by keeping shown items in strict recency order, always making the item at the very back the correct eviction candidate.

### Common Mistakes

- Forgetting to move an already shown sender to the front, leaving stale recency ordering in place.
- Evicting from the front instead of the back, removing the most recently active conversation instead of the least.
- Checking display capacity before deciding whether the sender is already shown, potentially evicting unnecessarily.
- Forgetting to keep a lookup structure synchronized with the ordered list after every insertion and removal.

### Edge Cases

| Case | Detail |
|---|---|
| Every message coming from the exact same sender | Correctly results in that 1 conversation remaining alone, refreshed repeatedly without ever being evicted. |
| A display capacity larger than the number of distinct senders | Correctly results in every distinct sender remaining shown, since no eviction is ever triggered. |
| A display capacity of exactly 1 | Correctly results in only the most recent sender remaining shown at the end. |
| Messages arriving in a strictly repeating cycle longer than the capacity | Correctly handled, since the ordering and eviction rules apply consistently regardless of any pattern in the senders. |

### Interview Tips

This problem rewards recognizing the classic least recently used cache pattern, and explaining why maintaining strict recency order is what makes both the membership check and the eviction decision straightforward. Clearly describing how a doubly linked list paired with a hash map achieves constant time operations for the general version demonstrates a strong grasp of this widely used data structure pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the display capacity itself could change partway through processing the messages, think about how the eviction step would need to account for a shrinking or growing capacity dynamically.  
>   
> If they say what if you needed the display state after every single message, not just at the end, think about how printing the ordered list after each update already provides that directly.  
>   
> If they say can you implement this without a doubly linked list at all, think about how an array based approach might simulate the same behavior with a different tradeoff.

### Interview Follow up Questions

- How would you implement this cache with true constant time updates for every message?
- How would this approach change if the display capacity itself could change partway through the message sequence?
- What would change if you needed to report the display's exact state after every single message, not just at the end?
- How would you adapt this approach to a most frequently used eviction rule instead of least recently used?

### Pattern Connections

- Least recently used caching, a foundational pattern whenever a fixed capacity structure needs an eviction rule based on recency.
- Doubly linked list combined with a hash map, a classic technique for achieving constant time membership, insertion, and reordering together.
- Simulation with maintained invariants, a widely applicable strategy whenever a sequence of operations needs to be processed while keeping a specific ordering property intact.

> **Complexity Summary**
> 
> The ordered list with fast lookup approach runs in O(number of messages times display capacity) time in this version, extendable to O(number of messages) with a linked list and hash map combination.

---

## Final Summary

- Pattern: recency ordered simulation implementing a least recently used cache.
- Core Idea: keeping shown conversations in strict recency order always makes the conversation at the back the correct eviction candidate.
- Time: O(number of messages times display capacity) here, extendable to O(number of messages) with the right structure.
- Space: O(display capacity), for the displayed list and its lookup structure.
- Most Important Observation: an already shown sender's message only ever changes ordering, never triggers an eviction.
- Interview Difficulty: beginner, a clean introduction to the least recently used caching pattern.
- One line memory trick: move a shown sender to the front, or evict the back and insert a new sender at the front.

---

# Practice in the code editor

## Problem

You are messaging in a popular social network via your smartphone. The smartphone can show at most k most recent conversations with your friends. Initially the screen is empty (the number of displayed conversations is 0).

Each conversation is between you and one of your friends, and there is at most one conversation with any friend, so each conversation is identified by the friend's ID.

During the day you will receive n messages; the i-th message comes from the friend with ID id_i. The messages are processed in order:
- If the conversation with id_i is currently displayed on the screen, nothing happens: the conversations on the screen and their order do not change.
- Otherwise, if the screen already shows k conversations, the last conversation (at position k) is removed from the screen. Then the conversation with id_i appears at the first (topmost) position, and all other displayed conversations shift one position down.

Find the list of conversations on the screen, in the order they are displayed, after processing all n messages.

Input format: The first line contains two integers n and k. The second line contains n integers id_1, id_2, ..., id_n.

Output format: On the first line print m, the number of conversations shown after all messages. On the second line print the m IDs in the order they are displayed, from top to bottom.

## Examples

**Example 1**

```
Input:  n = 7, k = 2, ids = [1,2,3,2,1,3,2]
Output: 2
2 1
```

The screen changes as follows: [1], [2, 1], [3, 2] (1 is removed), [3, 2] (2 is already shown, nothing happens), [1, 3] (2 is removed), [1, 3] (3 is already shown), [2, 1] (3 is removed).
**Example 2**

```
Input:  n = 10, k = 4, ids = [2,3,3,1,1,2,1,2,3,3]
Output: 3
1 3 2
```

The screen becomes [2], then [3, 2], then [1, 3, 2]. Every later message comes from a friend whose conversation is already shown, so the screen stays [1, 3, 2].
**Example 3**

```
Input:  n = 3, k = 5, ids = [1,2,3]
Output: 3
3 2 1
```

The screen never fills up, and each new conversation is placed on top: [1], [2, 1], [3, 2, 1].

## Constraints

- `1 <= n, k <= 200`
- `1 <= id_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Keep the shown conversations in strict order from most to least recently active.

</details>

<details><summary>Hint 2</summary>

A message from an already shown sender only moves them to the front.

</details>

<details><summary>Hint 3</summary>

A message from a new sender evicts whoever sits at the back when the display is full.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> senders(n);
    for (auto &v : senders) cin >> v;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] senders = new int[n];
        for (int i = 0; i < n; i++) senders[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    senders = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const senders = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7 2
1 2 3 2 1 3 2
```

Expected output:

```
2
2 1
```

