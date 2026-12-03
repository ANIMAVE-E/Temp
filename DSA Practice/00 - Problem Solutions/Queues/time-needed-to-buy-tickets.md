# Time Needed to Buy Tickets

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: queues · Category: Queues

> Brute force to optimized: a literal round-robin queue simulation versus a direct O(n) per-person contribution formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/time-needed-to-buy-tickets  
Code editor: https://algorithmxlr8.io/solve-dsa/time-needed-to-buy-tickets

## 1. Problem Statement

n people are queuing to buy tickets (person 0 at the front, person n-1 at the back). tickets[i] is how many tickets person i wants. Each person takes exactly 1 second to buy ONE ticket; if they still need more, they go to the BACK of the line instantly. Once a person has bought all their tickets, they leave. Return the total time (in seconds) for the person originally at position k to finish buying ALL of their tickets.

![](../images/time-needed-to-buy-tickets/1785054871017-442780375.png)

*A direct queue simulation (1 second per ticket, requeue at the back if more tickets are still needed) directly matches the problem's description*

| Aspect | Detail |
|---|---|
| Input | An array tickets, and an index k |
| Output | The time (in seconds) for the person at position k to finish buying all their tickets |
| Goal | Find this time efficiently, ideally in a single O(n) pass, without literally simulating the queue second by second |
| Constraints | 1 <= tickets.length <= 100; 1 <= tickets[i] <= 100; 0 <= k < tickets.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A literal queue is described (people cycling to the back of the line) | A direct queue simulation naturally and correctly models the process |
| Only person k's FINISH time matters, not the full simulation | Each OTHER person's exact contribution to that finish time can be computed directly, without simulating every second |

---

## 3. Understand the Problem

Person k finishes exactly when they have bought their LAST ticket; every OTHER person contributes exactly as many seconds to the total elapsed time as tickets they buy BEFORE person k finishes, which depends on whether they are originally ahead of or behind k in line.

> **Analogy: Counting How Many Times Everyone Ahead of (and Behind) You Gets Served Before You're Done**
> 
> Imagine a repeating round-robin line where everyone buys one ticket per turn and rejoins the back if they need more. To know exactly when a SPECIFIC person finishes, count: for everyone originally AHEAD of (or at) that person, how many tickets do they buy in every round UP TO AND INCLUDING that person's very last round; for everyone originally BEHIND that person, how many tickets do they buy in every round EXCEPT that final one (since the line has already finished by the time it would reach them again).

![](../images/time-needed-to-buy-tickets/1785054872723-453645331.png)

*A person ahead of (or at) k contributes up to tickets[k] seconds; a person behind k contributes up to tickets[k]-1 seconds, since k finishes before the line reaches them in that final round*

---

## 4. Understand with Examples

### Example: tickets = [2,3,2], k = 2

| Person | Position vs k=2 | Contribution | Why |
|---|---|---|---|
| 0 (2 tickets) | Before k | min(2, tickets[2]=2) = 2 | Buys both tickets, each within a round that k also participates in |
| 1 (3 tickets) | Before k | min(3, tickets[2]=2) = 2 | Only 2 of their 3 tickets are bought before/during k's final round |
| 2 (2 tickets, this IS k) | At k | min(2, tickets[2]=2) = 2 | k buys exactly their own 2 tickets |
| Answer | 2+2+2 = 6 | - | Matches the expected result |

---

## 5. How Should We Think?

Before literally simulating the queue second by second (correct, but doing more work than strictly needed since only person k's finish time is asked for), notice that each OTHER person's exact contribution to that finish time can be computed directly, based on whether they are ahead of or behind k.

> 💡 **Building the Intuition**
> 
> Observation 1: Person k finishes on the round where they buy their tickets[k]-th (final) ticket; that round is the LAST round that matters for computing the total elapsed time.  
>   
> Observation 2: A person originally AT OR BEFORE position k in line is served BEFORE k in every round, including k's very last round; such a person contributes exactly min(their own ticket count, tickets[k]) seconds, since they cannot buy MORE tickets than k does (rounds beyond k's last round do not count), but they DO get to participate in every round up through k's last one.  
>   
> Observation 3: A person originally AFTER position k contributes exactly min(their own ticket count, tickets[k] - 1) seconds instead, since by the time the line would cycle back around to them in k's FINAL round, k has ALREADY finished and left, so that final round never actually happens for them.  
>   
> Observation 4: Summing every person's individual contribution (computed directly via this min() formula, no simulation needed) gives the exact total time for k to finish.

This is a direct O(n) computation: each person's contribution to k's finish time is min(their tickets, tickets[k]) if positioned at or before k, or min(their tickets, tickets[k]-1) if positioned after k.

---

## 6. Brute Force Solution

Directly simulate the queue: each second, the person at the front buys one ticket and either leaves (if done) or rejoins the back of the line; stop the moment person k finishes.

### Step by step algorithm

- Maintain a queue of person indices, initialized in order, and a "remaining tickets" count per person.
- Each second, dequeue the front person, decrement their remaining count, and either stop (if this was person k finishing) or requeue them (if they still need more tickets).

**python**

```python
from collections import deque

def time_required_to_buy(tickets, k):
    n = len(tickets)
    remaining = tickets[:]
    queue = deque(range(n))                                                # everyone starts in line, in their original order
    time = 0
    while True:
        idx = queue.popleft()                                              # the person at the FRONT buys one ticket
        remaining[idx] -= 1
        time += 1
        if idx == k and remaining[idx] == 0:
            return time                                                   # person k just finished: this is the answer
        if remaining[idx] > 0:
            queue.append(idx)                                             # still needs more tickets: go to the BACK of the line


if __name__ == "__main__":
    print(time_required_to_buy([2, 3, 2], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int timeRequiredToBuy(int[] tickets, int k) {
        int n = tickets.length;
        int[] remaining = tickets.clone();
        Deque<Integer> queue = new ArrayDeque<>();
        for (int i = 0; i < n; i++) queue.addLast(i);                              // everyone starts in line, in their original order
        int time = 0;
        while (true) {
            int idx = queue.pollFirst();                                              // the person at the FRONT buys one ticket
            remaining[idx]--;
            time++;
            if (idx == k && remaining[idx] == 0) return time;                             // person k just finished: this is the answer
            if (remaining[idx] > 0) queue.addLast(idx);                                   // still needs more tickets: go to the BACK of the line
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] tickets = {2, 3, 2};
        System.out.println(solution.timeRequiredToBuy(tickets, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int timeRequiredToBuy(vector<int>& tickets, int k) {
    int n = tickets.size();
    vector<int> remaining = tickets;
    deque<int> q;
    for (int i = 0; i < n; i++) q.push_back(i);                                       // everyone starts in line, in their original order
    int time = 0;
    while (true) {
        int idx = q.front(); q.pop_front();                                              // the person at the FRONT buys one ticket
        remaining[idx]--;
        time++;
        if (idx == k && remaining[idx] == 0) return time;                                    // person k just finished: this is the answer
        if (remaining[idx] > 0) q.push_back(idx);                                            // still needs more tickets: go to the BACK of the line
    }
}

int main() {
    vector<int> tickets = {2, 3, 2};
    cout << timeRequiredToBuy(tickets, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- A queue directly and literally models the described process, making correctness easy to verify against the problem statement.
- Stopping the moment person k finishes avoids simulating any unnecessary seconds beyond what is actually asked for.

---

## 7. Analyze the Brute Force

Correctly finds person k's finish time, since it directly and faithfully simulates the exact process described.

> **Time and Space Complexity**
> 
> **Time:** O(n * max(tickets)), since the simulation runs for as many seconds as it takes person k to finish, potentially requeuing many people multiple times.  
> **Space:** O(n), for the queue and remaining-count tracking.

**Limitation:** simulating every single second is unnecessary when only ONE person's finish time is needed; each other person's exact contribution can be computed directly in O(1), without ever simulating individual seconds.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force simulates every second explicitly. Instead, recognize that each person's contribution to k's finish time depends only on their POSITION relative to k and their own ticket count: someone at or before k contributes min(their tickets, tickets[k]); someone after k contributes min(their tickets, tickets[k] - 1), since k finishes and leaves before the line would cycle back to them one final time. Summing these direct contributions across all n people gives the answer in one pass.

For each person i: if i <= k, add min(tickets[i], tickets[k]) to the total; otherwise, add min(tickets[i], tickets[k] - 1). Return the total after processing all n people.

---

## 9. Optimized Solution

Directly compute each person's contribution to k's finish time based on their position relative to k, summing in a single O(n) pass.

### Dry run for tickets = [5,1,1,1], k = 0

| Person | Position vs k=0 | Contribution | Why |
|---|---|---|---|
| 0 (5 tickets, this IS k) | At k | min(5, tickets[0]=5) = 5 | k buys all 5 of their own tickets |
| 1 (1 ticket) | After k | min(1, tickets[0]-1=4) = 1 | Only has 1 ticket, well under the 4-round cap |
| 2 (1 ticket) | After k | min(1, 4) = 1 | Same reasoning |
| 3 (1 ticket) | After k | min(1, 4) = 1 | Same reasoning |

> **Final answer**
> 
> 5+1+1+1 = 8, matching the expected result.

**python**

```python
def time_required_to_buy(tickets, k):
    total = 0
    for i, t in enumerate(tickets):
        if i <= k:
            total += min(t, tickets[k])                                    # person i is served BEFORE k in every round up to k's LAST ticket
        else:
            total += min(t, tickets[k] - 1)                                # person i is served AFTER k, so their FINAL round doesn't count
    return total


if __name__ == "__main__":
    print(time_required_to_buy([5, 1, 1, 1], 0))
```

**java**

```java
import java.util.*;

public class Main {
    int timeRequiredToBuy(int[] tickets, int k) {
        int total = 0;
        for (int i = 0; i < tickets.length; i++) {
            if (i <= k) {
                total += Math.min(tickets[i], tickets[k]);                             // person i is served BEFORE k in every round up to k's LAST ticket
            } else {
                total += Math.min(tickets[i], tickets[k] - 1);                         // person i is served AFTER k, so their FINAL round doesn't count
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] tickets = {5, 1, 1, 1};
        System.out.println(solution.timeRequiredToBuy(tickets, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int timeRequiredToBuy(vector<int>& tickets, int k) {
    int total = 0;
    for (int i = 0; i < (int)tickets.size(); i++) {
        if (i <= k) {
            total += min(tickets[i], tickets[k]);                                     // person i is served BEFORE k in every round up to k's LAST ticket
        } else {
            total += min(tickets[i], tickets[k] - 1);                                 // person i is served AFTER k, so their FINAL round doesn't count
        }
    }
    return total;
}

int main() {
    vector<int> tickets = {5, 1, 1, 1};
    cout << timeRequiredToBuy(tickets, 0) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over all people.  
> **Space:** O(1) extra.

### Why This Works

In the round-robin process, everyone gets EXACTLY one turn per "round" (one pass around the current line), in their original relative order. By the time person k buys their FINAL ticket (finishing), everyone originally BEFORE (or at) k in line has had a chance to participate in that SAME final round; everyone originally AFTER k, however, would only get their turn in that round AFTER k, but k has ALREADY finished and left by then, so that round never actually happens for them. This precisely explains the min(tickets[k]) vs. min(tickets[k]-1) distinction.

| Case | What happens |
|---|---|
| Person i is at or before k's original position | Contributes min(tickets[i], tickets[k]) seconds, participating in every round up through and including k's final one |
| Person i is after k's original position | Contributes min(tickets[i], tickets[k] - 1) seconds, missing out on k's final round entirely |
| Person i needs FEWER tickets than the cap allows | Contributes exactly their own full ticket count, since they finish (and stop contributing rounds) before the cap is even reached |

### Code walkthrough

- The i <= k check directly captures "originally at or before k's position in line," which determines which of the two contribution formulas applies.
- Using min() naturally caps each person's contribution at however many rounds actually occur, without needing separate conditional logic for "did this person finish early."
- No queue or explicit simulation is needed at all, since every person's contribution is now a direct, independent O(1) computation.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (literal queue simulation) | O(n * max(tickets)) | O(n) | Simulates every second explicitly, more work than strictly necessary |
| Optimized (direct per-person contribution formula) | O(n) | O(1) | Computes each person's contribution directly, no simulation needed |

---

## 11. Key Takeaways

When a round-robin queue simulation only asks about ONE specific participant's finish time, each OTHER participant's exact contribution can often be computed directly (based on their position relative to the target and their own count), entirely avoiding a literal step-by-step simulation.

### Common mistakes

- Using the SAME formula (min(tickets[i], tickets[k])) for everyone, missing the crucial -1 adjustment for people positioned AFTER k.
- Getting the position comparison backward (using < instead of <= for "at or before k"), which would incorrectly exclude k's own contribution.
- Defaulting to a full queue simulation when the problem only asks about one specific person's finish time, missing the more efficient direct-computation opportunity.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k = 0 (the very first person) | Contributes their full ticket count directly; everyone else uses the "after k" formula |
| Everyone wants exactly 1 ticket | The answer is simply k + 1 (everyone from position 0 through k buys their single ticket) |
| Person k wants far more tickets than everyone else combined | Everyone else finishes quickly and contributes their full (small) ticket counts, while k's own large count dominates the total |

### Interview tips

- Explicitly explaining the asymmetry (before-or-at k uses tickets[k], strictly-after k uses tickets[k]-1) and WHY it exists (k has already left by the time the line would cycle back to someone after them) demonstrates a complete understanding of the underlying round-robin mechanics.

> **If The Interviewer Says This, Think This**
> 
> "A round-robin queue, but only ONE participant's finish time is needed" points toward computing each OTHER participant's direct contribution, rather than a full step-by-step simulation.

### Interview Follow-up Questions

- How would you find the finish time for EVERY person, not just person k? Repeating this O(n) computation for each of the n people would give O(n^2) total; a smarter combined approach might process all finish times together more efficiently, though this specific problem only ever asks for one.
- How would you verify the -1 adjustment is correct without hand-deriving it? Trace a small concrete example (like tickets=[2,3,2], k=2) by both the direct formula AND a full simulation, confirming they agree exactly, as demonstrated in this walkthrough.
- What if a person could leave the line early (before finishing) under some condition? The formula would need to account for that early departure explicitly, likely requiring a more careful case-by-case adjustment or a return to simulation for that scenario.

### Pattern Connections

- A round-robin queue simulation problem where recognizing a DIRECT mathematical shortcut (avoiding the literal simulation) is the key insight, distinguishing it from other queue-based problems in this category that genuinely require step-by-step processing.

> **Complexity Summary**
> 
> Brute force: O(n * max(tickets)) time, O(n) space.  
> Optimized (direct per-person contribution formula): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Direct per-person contribution computation, replacing a round-robin queue simulation
- **Core Idea:** Each person at or before k contributes min(their tickets, tickets[k]); each person after k contributes min(their tickets, tickets[k]-1), since k finishes before the line cycles back to them one final time
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Someone positioned AFTER k misses out on k's very last round entirely, since k has already finished and left by the time the line would reach them again
- **Interview Difficulty:** Easy
- **One-line memory trick:** ik: add min(tickets[i], tickets[k]-1)

---

# Practice in the code editor

## Problem

There are n people in a line queuing to buy tickets, where the 0th person is at the front of the line and the (n - 1)th person is at the back of the line.

You are given a 0-indexed integer array tickets of length n where the number of tickets that the ith person would like to buy is tickets[i].

Each person takes exactly 1 second to buy a ticket. A person can only buy 1 ticket at a time and has to go back to the end of the line (which happens instantaneously) in order to buy more tickets. If a person does not have any tickets left to buy, the person will leave the line.

Return the time taken for the person initially at position k (0-indexed) to finish buying tickets.

Input format: the first line contains two integers n and k separated by a space. The second line contains the n integers of tickets separated by single spaces.

Output format: print a single integer, the number of seconds that pass until the person who started at position k buys their last ticket.

## Examples

**Example 1**

```
Input:  tickets = [2,3,2], k = 2
Output: 6
```

The queue starts as [2,3,2], where person 2 wants 2 tickets. In the first pass each person buys one ticket, which takes 3 seconds, and the queue becomes [1,2,1]. In the second pass person 0 and person 1 buy one more ticket each, and then person 2 buys their last ticket at second 6.
**Example 2**

```
Input:  tickets = [5,1,1,1], k = 0
Output: 8
```

In the first pass every person buys one ticket in 4 seconds, and persons 1, 2 and 3 are then done and leave the line. Person 0 still needs 4 tickets and is alone, so they buy one per second for 4 more seconds and finish at second 8.

## Constraints

- `n == tickets.length`
- `1 <= n <= 100`
- `1 <= tickets[i] <= 100`
- `0 <= k < n`

## Hints

<details><summary>Hint 1</summary>

Each person's contribution to k's finish time can be computed directly, without simulating the queue second by second.

</details>

<details><summary>Hint 2</summary>

A person at or before position k contributes min(tickets[i], tickets[k]) seconds.

</details>

<details><summary>Hint 3</summary>

A person after position k contributes min(tickets[i], tickets[k] - 1) seconds, since k finishes and leaves before the line cycles back to them one final time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> tickets(n);
    for (int i = 0; i < n; i++) cin >> tickets[i];

    // Write your solution here.
    // Person i, at or before position k, contributes
    // min(tickets[i], tickets[k]) seconds; a person after k
    // contributes min(tickets[i], tickets[k]-1) seconds (they miss
    // k's final round, since k has already left). Print the sum:
    // the time for person k to finish buying all their tickets.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int k = sc.nextInt();
        int[] tickets = new int[n];
        for (int i = 0; i < n; i++) tickets[i] = sc.nextInt();

        // Write your solution here.
        // Person i, at or before position k, contributes
        // min(tickets[i], tickets[k]) seconds; a person after k
        // contributes min(tickets[i], tickets[k]-1) seconds (they miss
        // k's final round, since k has already left). Print the sum:
        // the time for person k to finish buying all their tickets.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    tickets = list(map(int, input().split()))

    # Write your solution here.
    # Person i, at or before position k, contributes
    # min(tickets[i], tickets[k]) seconds; a person after k
    # contributes min(tickets[i], tickets[k]-1) seconds (they miss
    # k's final round, since k has already left). Print the sum:
    # the time for person k to finish buying all their tickets.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const tickets = data[1].split(' ').map(Number);

// Write your solution here.
// Person i, at or before position k, contributes
// min(tickets[i], tickets[k]) seconds; a person after k
// contributes min(tickets[i], tickets[k]-1) seconds (they miss
// k's final round, since k has already left). Print the sum:
// the time for person k to finish buying all their tickets.

```

## Sample test cases

**Test 1**

Input:

```
3 2
2 3 2
```

Expected output:

```
6
```
**Test 2**

Input:

```
4 0
5 1 1 1
```

Expected output:

```
8
```

