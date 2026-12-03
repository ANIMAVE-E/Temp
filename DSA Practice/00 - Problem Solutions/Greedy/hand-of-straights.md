# Hand of Straights

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: greedy, hash-table, sorting · Category: Greedy

> Brute force to optimized: an explicit backtracking framing versus recognizing the greedy choice is provably forced, enabling direct greedy consumption.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hand-of-straights  
Code editor: https://algorithmxlr8.io/solve-dsa/hand-of-straights

## 1. Problem Statement

**Problem Summary:** Alice has a hand of cards, each with an integer value. She wants to rearrange the cards into groups so that each group has exactly groupSize cards, and each group consists of groupSize CONSECUTIVE integer values. Return true if this is possible.

![](../images/hand-of-straights/1785426342521-397006821.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | hand (card values), groupSize (required group size) |
| Output | true if the hand can be split into valid consecutive-value groups, false otherwise |
| Goal | Determine feasibility greedily by always starting a new group at the smallest remaining value |
| Constraints | 1 <= hand.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Partition into groups of consecutive values" | Count occurrences, then greedily consume consecutive runs starting from the smallest remaining value |
| A count-based feasibility check | A hash map of value counts, combined with sorted unique values, drives the greedy consumption |

---

## 3. Understand the Problem

Since every group must be groupSize consecutive values, the SMALLEST value remaining in the hand can only ever be the START of a group (it can never be the middle or end of a group, since that would require an even smaller value to exist, which would then itself need to start its own group first). This forces a deterministic greedy strategy.

> **Analogy: Sorting a Deck into Consecutive Straights, Starting from the Lowest Card**
> 
> Picture sorting playing cards (of various duplicate values) into groups that each form a straight run of a fixed length. The lowest remaining card in the deck must always begin a new straight, since nothing smaller exists to have started one for it; following this rule strictly and checking feasibility at each step determines whether a full valid grouping exists.

![](../images/hand-of-straights/1785426344359-381554961.png)

*The smallest remaining value must always start a new group, since nothing smaller could have consumed it as a later member*

---

## 4. Understand with Examples

### Example: hand = [1, 2, 3, 6, 2, 3, 4, 7, 8], groupSize = 3

Result: true. Groups [1,2,3], [2,3,4], [6,7,8] use every card exactly once, each a valid consecutive run of size 3.

---

## 5. How Should We Think?

Before trying every possible way to partition the hand, notice that the smallest remaining value is FORCED to start a new group (nothing smaller exists to place it elsewhere), which makes the entire process deterministic: repeatedly take the smallest remaining value, consume it and the next groupSize-1 consecutive values, and fail immediately if any of them are unavailable.

> 💡 **Building the Intuition**
> 
> Observation 1: If groupSize does not evenly divide the hand's total size, it is immediately impossible to form complete groups, so this check can be done first as a quick rejection.  
>   
> Observation 2: Counting occurrences of each value, and looking at the SMALLEST value with a remaining positive count, that value must start a group, since no smaller value exists to have already "used it up" as a later member of an earlier group.  
>   
> Observation 3: Once a starting value is identified, that many copies of it (specifically, however many are needed to fully consume its available count in properly-sized batches, though in practice this greedy takes the count first appearing) forces the SAME number of consecutive values (start, start+1, ..., start+groupSize-1) to also be consumed at least that many times; if any of these values lacks sufficient count, the hand cannot be validly grouped.  
>   
> Observation 4: Repeating this process (always starting from the current smallest remaining positive-count value) until all counts reach zero, or a required value runs out, determines feasibility.

This leads to counting occurrences per value, then repeatedly starting a group at the smallest remaining positive-count value, consuming that count from each of the next groupSize consecutive values, failing immediately if any is insufficient.

---

## 6. Brute Force Solution

Try every possible way to partition the hand into groups of groupSize, checking whether each group forms a valid consecutive run.

### Step by step algorithm

- Recursively pick groupSize cards from the remaining hand to form the next group.
- Check if the picked cards, when sorted, form a consecutive run.
- If a full valid partition is found, return true; if all attempts fail, return false.

**python**

```python
from collections import Counter

def is_n_straight_hand_brute(hand, group_size):
    if len(hand) % group_size != 0:
        return False
    count = Counter(hand)

    def helper():
        if not count:
            return True
        start = min(count)                                  # smallest remaining value
        for i in range(group_size):
            v = start + i
            if count.get(v, 0) == 0:
                return False
            count[v] -= 1
            if count[v] == 0:
                del count[v]
        if helper():
            return True
        # backtrack (not actually needed here since the choice is forced, but shown for brute-force framing)
        for i in range(group_size):
            count[start + i] = count.get(start + i, 0) + 1
        return False

    return helper()
```

**java**

```java
// Conceptually: recursively pick groups of groupSize cards from the
// remaining hand, checking if each forms a valid consecutive run, with
// backtracking on failure. Since the smallest remaining value is always
// forced to start a group, this brute-force framing does no extra search
// beyond the greedy approach, but conceptually represents trying all ways.
```

### Why the code is written this way

- Explicitly trying to form each group and backtracking on failure directly implements the problem's literal grouping requirement.
- Since the smallest remaining value is always FORCED to start the next group (no other valid choice exists), this framing does no real additional search, but naming it explicitly as a brute-force / backtracking approach clarifies why the greedy version below is not actually a "heuristic," it is the ONLY valid choice at each step.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for the sorted map operations, similar to the optimized version since the choice is forced (no true branching).  
> **Space:** O(n) for the count map.

**Limitation:** since the smallest remaining value is always forced to start the next group, there is no actual backtracking needed; recognizing this determinism directly, without any exploratory framing, leads to the clean greedy solution.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why there is no real "search" here: the smallest remaining value with a positive count has no other valid role except starting a new group, since nothing smaller exists to consume it as a later group member.  
>   
> The greedy consumption rule: maintain a count map; repeatedly find the smallest value with a positive count, then consume that same count from each of the next groupSize consecutive values (start, start+1, ..., start+groupSize-1), failing immediately if any lacks sufficient count.  
>   
> Efficient implementation: sorting the distinct values once, then processing them in order (skipping any already fully consumed), avoids repeatedly searching for "the current smallest" from scratch.  
>   
> The core idea: since the greedy choice is forced (not just convenient), directly implementing it, without any exploratory backtracking, is both correct and efficient.

Count occurrences per value. Sort distinct values. For each in order (if its count is still positive), consume that count from it and the next groupSize-1 consecutive values, failing if any lacks sufficient count.

---

## 9. Optimized Solution

### Dry run for hand = [1, 2, 3, 6, 2, 3, 4, 7, 8], groupSize = 3

| Step | Action |
|---|---|
| Counts | {1:1, 2:2, 3:2, 4:1, 6:1, 7:1, 8:1} |
| Start at 1 (count 1) | consume 1 from 1,2,3 -> counts become {2:1,3:1,4:1,6:1,7:1,8:1} |
| Start at 2 (count 1) | consume 1 from 2,3,4 -> counts become {6:1,7:1,8:1} |
| Start at 6 (count 1) | consume 1 from 6,7,8 -> all counts now 0, success |

![](../images/hand-of-straights/1785426347171-465539543.png)

*Greedily consume consecutive runs starting from the smallest remaining value each time*

**python**

```python
from collections import Counter

def is_n_straight_hand(hand, group_size):
    if len(hand) % group_size != 0:
        return False
    count = Counter(hand)
    for start in sorted(count):
        need = count[start]
        if need > 0:
            for i in range(group_size):
                if count.get(start + i, 0) < need:            # not enough of this consecutive value
                    return False
                count[start + i] -= need
    return True
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isNStraightHand(int[] hand, int groupSize) {
        if (hand.length % groupSize != 0) return false;
        TreeMap<Integer, Integer> count = new TreeMap<>();
        for (int c : hand) count.merge(c, 1, Integer::sum);
        for (int start : new ArrayList<>(count.keySet())) {
            int need = count.get(start);
            if (need > 0) {
                for (int i = 0; i < groupSize; i++) {
                    int c = count.getOrDefault(start + i, 0);
                    if (c < need) return false;                   // not enough of this consecutive value
                    count.put(start + i, c - need);
                }
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isNStraightHand(vector<int>& hand, int groupSize) {
    if (hand.size() % groupSize != 0) return false;
    map<int,int> count;
    for (int c : hand) count[c]++;
    for (auto& [start, need] : count) {
        if (need > 0) {
            for (int i = 0; i < groupSize; i++) {
                if (count[start + i] < need) return false;          // not enough of this consecutive value
                count[start + i] -= need;
            }
        }
    }
    return true;
}
```

### Why This Works

Since the smallest remaining value can only ever be the start of a group (no smaller value exists to have consumed it earlier), the greedy process of always starting a new group there, and consuming exactly its count from the next groupSize-1 consecutive values as well, correctly and deterministically follows the ONLY valid grouping strategy. If at any point a required consecutive value has insufficient count, no valid grouping can exist, since that group starting position was forced and had no alternative.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), for building and iterating the sorted count map.  
> **Space:** O(n) for the count map.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Explicit backtracking framing | O(n log n) (no real extra branching) | O(n) | Conceptually correct, but obscures that the choice is forced. |
| Direct greedy consumption | O(n log n) | O(n) | The expected, clean, efficient solution. |

---

## 11. Key Takeaways

Hand of Straights demonstrates a greedy choice that is not just convenient but PROVABLY FORCED: the smallest remaining value has no valid alternative role, making the entire algorithm deterministic once this is recognized.

### Common Mistakes

- Forgetting the quick length-divisibility check upfront, which can reject many invalid inputs immediately.
- Not skipping already-fully-consumed values when iterating the sorted keys, potentially redoing work (though this does not affect correctness if guarded by a "need > 0" check).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| groupSize = 1 | Always true, since every single card trivially forms its own valid group of size 1. |
| hand.length not divisible by groupSize | Immediately false, detected before any counting logic runs. |

### Interview Tips

Explicitly proving WHY the smallest remaining value must start a group (no smaller value exists to place it otherwise) is the key insight that justifies the greedy approach as provably correct, not just a heuristic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"partition into groups of consecutive values"**, think: the smallest remaining value is forced to start each new group; consume greedily and check feasibility.

### Interview Follow-up Questions

- How would you adapt this to Divide Array in Sets of K Consecutive Numbers, a nearly identical problem?
- How would you report the actual groups formed, not just whether a valid grouping exists?

### Pattern Connections

- Divide Array in Sets of K Consecutive Numbers, essentially the identical problem under a different name.
- Any "forced greedy choice due to no valid alternative" problem, recognizable by proving the smallest/first element has no other possible role.

> **Complexity Summary**
> 
> Both the explicit backtracking framing and the direct greedy approach run in O(n log n) time and O(n) space, since the greedy choice is provably forced with no real branching to explore.

---

## 12. Final Summary

- **Pattern:** a provably forced greedy choice, since the smallest remaining value has no valid alternative role except starting a new group.
- **Core Idea:** repeatedly consume the smallest remaining value's count from it and the next groupSize-1 consecutive values, failing if any lacks sufficient count.
- **Time:** O(n log n) for both the explicit and direct greedy framings.
- **Space:** O(n) for the count map.
- **Most Important Observation:** the smallest remaining value can only ever start a group, making the entire process deterministic.
- **Interview Difficulty:** a clean greedy problem rewarding a rigorous proof of why the greedy choice is forced, not just convenient.
- **One line memory trick:** the smallest remaining value always starts a group; consume its count from the next groupSize consecutive values.

---

# Practice in the code editor

## Problem

Alice has some number of cards and she wants to rearrange the cards into groups so that each group is of size groupSize, and consists of groupSize consecutive cards.

Given an integer array hand where hand[i] is the value written on the ith card and an integer groupSize, return true if she can rearrange the cards, or false otherwise.

Every card must be used in exactly one group. Consecutive means the values in a group are v, v + 1, ..., v + groupSize - 1 for some v, so cards with equal values must go into different groups. If the number of cards is not a multiple of groupSize the answer is false.

Input format: the first line contains two integers n (the number of cards) and groupSize separated by a space. The second line contains the n card values separated by spaces.

Output format: print true if the cards can be rearranged into such groups, otherwise print false.

## Examples

**Example 1**

```
Input:  hand = [1,2,3,6,2,3,4,7,8], groupSize = 3
Output: true
```

Alice's hand can be rearranged as [1,2,3],[2,3,4],[6,7,8].
**Example 2**

```
Input:  hand = [1,2,3,4,5], groupSize = 4
Output: false
```

Alice's hand of 5 cards cannot be rearranged into groups of 4.

## Constraints

- `1 <= hand.length <= 10^4`
- `0 <= hand[i] <= 10^9`
- `1 <= groupSize <= hand.length`

## Hints

<details><summary>Hint 1</summary>

If hand.length is not divisible by groupSize, immediately return false.

</details>

<details><summary>Hint 2</summary>

Count occurrences per value; the smallest remaining value must start a new group.

</details>

<details><summary>Hint 3</summary>

Consume its count from it and the next groupSize-1 consecutive values, failing if any is insufficient.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, groupSize;
    cin >> n >> groupSize;
    vector<int> hand(n);
    for (int i = 0; i < n; i++) cin >> hand[i];

    // Write your solution here.
    // Print "true" or "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), groupSize = sc.nextInt();
        int[] hand = new int[n];
        for (int i = 0; i < n; i++) hand[i] = sc.nextInt();

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n, group_size = map(int, input().split())
    hand = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, groupSize] = data[0].split(' ').map(Number);
const hand = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
9 3
1 2 3 6 2 3 4 7 8
```

Expected output:

```
true
```

