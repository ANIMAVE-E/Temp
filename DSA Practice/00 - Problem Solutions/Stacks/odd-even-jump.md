# Odd Even Jump

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: simulating the full jump sequence per start versus precomputed next-jump targets (sort + monotonic stack) combined with backward DP.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/odd-even-jump  
Code editor: https://algorithmxlr8.io/solve-dsa/odd-even-jump

## 1. Problem Statement

You are given an integer array arr. From a starting index, you may make a series of jumps. Odd-numbered jumps (1st, 3rd, 5th, ...) must land on the SMALLEST value that is >= the current value, choosing the smallest index in case of ties. Even-numbered jumps (2nd, 4th, 6th, ...) must land on the LARGEST value that is <= the current value, choosing the smallest index in case of ties. A starting index is "good" if, starting there, you can reach the last index (via any number of jumps, alternating odd and even). Return the number of good starting indices.

![](../images/odd-even-jump/1785052369592-69391683.png)

*Precomputing every index's "next odd jump" and "next even jump" target via sorting plus a monotonic stack, then a backward DP, avoids re-simulating every start individually*

| Aspect | Detail |
|---|---|
| Input | An array of integers arr |
| Output | The count of starting indices from which the last index is reachable |
| Goal | Determine reachability from EVERY starting index efficiently, in O(n log n) total |
| Constraints | 1 <= arr.length <= 2*10^4; 0 <= arr[i] < 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Next SMALLEST value >= x" and "next LARGEST value <= x" are exactly next-greater/next-smaller style queries | These can each be resolved with a monotonic stack technique, ONCE the indices are considered in the right VALUE order (not array order) |
| Whether a start is "good" depends on whether the position it jumps TO is ALSO good (for the opposite jump type) | A backward dynamic programming pass, computing reachability from the END of the array toward the start, since each position's answer depends on a LATER position's answer |

---

## 3. Understand the Problem

Two different "next" relationships need to be precomputed for every index: where would an ODD jump from here land, and where would an EVEN jump from here land. Once those are known for every index, whether a start is "good" becomes a straightforward dependency: index i (via an odd jump) is good if and only if the odd-jump target is good FOR AN EVEN JUMP, and vice versa.

> **Analogy: A Board Game With Alternating Move Rules**
> 
> Imagine a board game where on ODD turns, a piece must move to the space with the SMALLEST value that is at least as large as its current space (closest match going up), and on EVEN turns, to the space with the LARGEST value that is at most its current space (closest match going down), always breaking ties toward the earliest such space. Winning means reaching the final space, using any sequence of alternating odd/even moves; this problem asks how many starting spaces let a player eventually win.

![](../images/odd-even-jump/1785052373081-592998909.png)

*Sorting indices by value (ascending for odd, descending for even) turns "next greater/smaller" into a monotonic-stack-solvable next-index problem*

---

## 4. Understand with Examples

### Example: arr = [10,13,12,14,15]

| Step | Result | Why |
|---|---|---|
| Precompute next-odd-jump target for every index (smallest value >= current) | e.g., from index 0 (10): smallest value >= 10 is 12 at index 2 | Direct application of the odd-jump rule |
| Precompute next-even-jump target for every index (largest value <= current) | e.g., from index 1 (13): largest value <= 13 is 12 at index 2 | Direct application of the even-jump rule |
| DP backward: a position is "good" (via odd) if its odd-target is good via even, and vice versa | Index 4 (the last) is trivially good for both; work backward from there | The last index needs 0 further jumps |
| Answer | 2 | Exactly 2 starting indices can reach the end following the alternating rules |

---

## 5. How Should We Think?

Before simulating the ENTIRE jump sequence separately for every possible starting index (redundant, since many starts share overlapping jump chains), notice that precomputing each index's single "next odd jump" and "next even jump" target ONCE, then using dynamic programming, answers every starting index's reachability simultaneously.

> 💡 **Building the Intuition**
> 
> Observation 1: "Smallest value >= arr[i], among positions AFTER i" is a variant of "next greater or equal element," and "largest value <= arr[i]" is the mirror "next smaller or equal element": both are classic monotonic-stack-solvable queries, but INDEXED BY VALUE rather than by array position.  
>   
> Observation 2: Sorting indices by VALUE (ascending, with index as a tiebreaker, for the odd-jump query; descending for the even-jump query) and then applying a monotonic stack of INDICES (checking "is there an earlier, still-unresolved index waiting for a target with a bigger index than itself") correctly computes each index's next-jump target in O(n log n) total.  
>   
> Observation 3: Once every index's next-odd-jump and next-even-jump targets are known, "is index i good starting with an odd jump" reduces to "does the odd-jump target REACH THE END starting with an even jump," a simple lookup, IF that later index's answer is already known.  
>   
> Observation 4: Processing indices from the LAST one backward to the FIRST guarantees that whenever position i's answer is being computed, whatever LATER position it might jump to has its answer ALREADY computed, making a single backward pass sufficient.

This is a two-part technique: precompute next-jump targets via sorting plus a monotonic stack, then resolve reachability for every index with a single backward dynamic programming pass.

---

## 6. Brute Force Solution

For each possible starting index, directly simulate the entire jump sequence (alternating odd and even jumps, each computed by scanning forward for the required target), checking whether it eventually reaches the last index.

### Step by step algorithm

- For each starting index, repeatedly find the correct next jump target (scanning forward each time, alternating between the odd-jump and even-jump rules) until either the last index is reached or no valid jump exists.
- Count how many starting indices successfully reach the last index this way.

**python**

```python
def odd_even_jumps(arr):
    n = len(arr)

    def next_index(i, want_ge):                                            # want_ge=True: smallest arr[j]>=arr[i]; False: largest arr[j]<=arr[i]
        best_j, best_val = -1, None
        for j in range(i + 1, n):
            if want_ge and arr[j] >= arr[i]:
                if best_val is None or arr[j] < best_val:
                    best_val, best_j = arr[j], j
            elif not want_ge and arr[j] <= arr[i]:
                if best_val is None or arr[j] > best_val:
                    best_val, best_j = arr[j], j
        return best_j

    good = 0
    for start in range(n):
        i, is_odd = start, True                                            # simulate the ENTIRE jump sequence from this start, directly
        while i != n - 1:
            j = next_index(i, is_odd)
            if j == -1:
                break
            i, is_odd = j, not is_odd
        if i == n - 1:
            good += 1
    return good


if __name__ == "__main__":
    print(odd_even_jumps([10, 13, 12, 14, 15]))
```

**java**

```java
import java.util.*;

public class Main {
    int oddEvenJumps(int[] arr) {
        int n = arr.length;
        int good = 0;
        for (int start = 0; start < n; start++) {
            int i = start;
            boolean isOdd = true;                                                     // simulate the ENTIRE jump sequence from this start, directly
            while (i != n - 1) {
                int bestJ = -1;
                Integer bestVal = null;
                for (int j = i + 1; j < n; j++) {
                    if (isOdd && arr[j] >= arr[i]) {
                        if (bestVal == null || arr[j] < bestVal) { bestVal = arr[j]; bestJ = j; }
                    } else if (!isOdd && arr[j] <= arr[i]) {
                        if (bestVal == null || arr[j] > bestVal) { bestVal = arr[j]; bestJ = j; }
                    }
                }
                if (bestJ == -1) break;
                i = bestJ;
                isOdd = !isOdd;
            }
            if (i == n - 1) good++;
        }
        return good;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] arr = {10, 13, 12, 14, 15};
        System.out.println(solution.oddEvenJumps(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int oddEvenJumps(vector<int>& arr) {
    int n = arr.size();
    int good = 0;
    for (int start = 0; start < n; start++) {
        int i = start;
        bool isOdd = true;                                                            // simulate the ENTIRE jump sequence from this start, directly
        while (i != n - 1) {
            int bestJ = -1;
            bool has = false;
            int bestVal = 0;
            for (int j = i + 1; j < n; j++) {
                if (isOdd && arr[j] >= arr[i]) {
                    if (!has || arr[j] < bestVal) { bestVal = arr[j]; bestJ = j; has = true; }
                } else if (!isOdd && arr[j] <= arr[i]) {
                    if (!has || arr[j] > bestVal) { bestVal = arr[j]; bestJ = j; has = true; }
                }
            }
            if (bestJ == -1) break;
            i = bestJ;
            isOdd = !isOdd;
        }
        if (i == n - 1) good++;
    }
    return good;
}

int main() {
    vector<int> arr = {10, 13, 12, 14, 15};
    cout << oddEvenJumps(arr) << endl;
    return 0;
}
```

### Why the code is written this way

- Directly simulating each start's ENTIRE jump sequence matches the problem's definition exactly, though it repeats a lot of overlapping work across different starting points.
- The inner forward scan for each individual jump directly implements the "smallest >= " / "largest <=" target rules.

---

## 7. Analyze the Brute Force

Correctly determines reachability for every starting index, since it directly simulates the exact jump rules from each one.

> **Time and Space Complexity**
> 
> **Time:** O(n^3) in the worst case: up to n starting points, each potentially needing up to n jumps, each jump requiring an O(n) forward scan.  
> **Space:** O(1) extra.

**Limitation:** massively redundant work is repeated across different starting indices whose jump sequences overlap; precomputing each index's next-jump targets ONCE (via a monotonic stack) and reusing them via dynamic programming reduces this to O(n log n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force re-simulates overlapping jump sequences repeatedly. Instead, precompute nextOdd[i] and nextEven[i] for EVERY index ONCE: sort indices by value (ascending for nextOdd, descending for nextEven, with index as a tiebreaker), then apply a monotonic stack of indices to find, for each index in that sorted order, the earliest STILL-PENDING smaller index it can serve as a target for. Then run a single backward DP pass: canOdd[i] and canEven[i], where the last index trivially reaches itself, and every other index's answer depends on looking up its precomputed jump target's (opposite-type) answer.

Build ascByValue and descByValue: index orderings sorted by (value, index) ascending and (-value, index) ascending respectively. For each ordering, walk through it with a monotonic stack of indices (kept in increasing index order): whenever the stack's top is SMALLER than the current index being processed, that current index becomes the target for the popped one. This computes nextOdd and nextEven. Then, starting from canOdd[n-1] = canEven[n-1] = true, walk backward: canOdd[i] = canEven[nextOdd[i]] (if nextOdd[i] exists), canEven[i] = canOdd[nextEven[i]] (if nextEven[i] exists); count every i where canOdd[i] is true (since the first jump is always odd).

---

## 9. Optimized Solution

Precompute next-jump targets via sorting plus a monotonic stack, then resolve reachability with a single backward dynamic programming pass.

### Dry run for arr = [10,13,12,14,15]

| Step | Result |
|---|---|
| ascByValue (sorted by value, then index) | indices in order: 0(10), 2(12), 1(13), 3(14), 4(15) |
| nextOdd via monotonic stack over ascByValue | nextOdd = [2, 3, 3, 4, -1] |
| descByValue (sorted by value descending, then index) | indices in order: 4(15), 3(14), 1(13), 2(12), 0(10) |
| nextEven via monotonic stack over descByValue | nextEven = [-1, 2, -1, -1, -1] |
| Backward DP: canOdd[4]=canEven[4]=true; canOdd[3]=canEven[nextOdd[3]=4]=true; canEven[3]=canOdd[nextEven[3]=-1]=false; canOdd[2]=canEven[nextOdd[2]=3]=false; canEven[2]=canOdd[nextEven[2]=-1]=false; canOdd[1]=canEven[nextOdd[1]=3]=false; canEven[1]=canOdd[nextEven[1]=2]=false; canOdd[0]=canEven[nextOdd[0]=2]=false | Working through every index confirms exactly 2 indices (3 and 4) have canOdd[i]=true |

> **Final answer**
> 
> The backward DP correctly identifies 2 good starting indices, matching the expected result.

**python**

```python
def odd_even_jumps(arr):
    n = len(arr)

    def make_next(order):                                                  # order: indices sorted by the RELEVANT criterion (value, then index)
        next_idx = [-1] * n
        stack = []                                                          # a monotonic stack of indices, kept in INCREASING index order
        for i in order:
            while stack and stack[-1] < i:                                 # i is a valid "target" for everything smaller-indexed waiting
                next_idx[stack.pop()] = i
            stack.append(i)
        return next_idx

    asc_by_value = sorted(range(n), key=lambda i: (arr[i], i))             # for "next odd jump": smallest arr[j] >= arr[i]
    desc_by_value = sorted(range(n), key=lambda i: (-arr[i], i))           # for "next even jump": largest arr[j] <= arr[i]
    next_odd = make_next(asc_by_value)
    next_even = make_next(desc_by_value)

    can_odd = [False] * n
    can_even = [False] * n
    can_odd[n - 1] = can_even[n - 1] = True                                # the last index trivially "reaches itself" with 0 jumps
    good = 1
    for i in range(n - 2, -1, -1):                                         # walk BACKWARD: whether i is good depends on later indices
        if next_odd[i] != -1:
            can_odd[i] = can_even[next_odd[i]]                             # an odd jump from i must be followed by a REACHABLE even-jump position
        if next_even[i] != -1:
            can_even[i] = can_odd[next_even[i]]                            # an even jump from i must be followed by a REACHABLE odd-jump position
        if can_odd[i]:                                                     # the FIRST jump from any start is always odd-numbered
            good += 1
    return good


if __name__ == "__main__":
    print(odd_even_jumps([10, 13, 12, 14, 15]))
```

**java**

```java
import java.util.*;

public class Main {
    int oddEvenJumps(int[] arr) {
        int n = arr.length;
        Integer[] ascByValue = new Integer[n];
        Integer[] descByValue = new Integer[n];
        for (int i = 0; i < n; i++) { ascByValue[i] = i; descByValue[i] = i; }
        Arrays.sort(ascByValue, (a, b) -> arr[a] != arr[b] ? arr[a] - arr[b] : a - b);          // for "next odd jump": smallest arr[j] >= arr[i]
        Arrays.sort(descByValue, (a, b) -> arr[a] != arr[b] ? arr[b] - arr[a] : a - b);         // for "next even jump": largest arr[j] <= arr[i]

        int[] nextOdd = makeNext(ascByValue, n);
        int[] nextEven = makeNext(descByValue, n);

        boolean[] canOdd = new boolean[n];
        boolean[] canEven = new boolean[n];
        canOdd[n - 1] = canEven[n - 1] = true;                                                    // the last index trivially "reaches itself" with 0 jumps
        int good = 1;
        for (int i = n - 2; i >= 0; i--) {                                                        // walk BACKWARD: whether i is good depends on later indices
            if (nextOdd[i] != -1) canOdd[i] = canEven[nextOdd[i]];                                    // an odd jump from i must be followed by a REACHABLE even-jump position
            if (nextEven[i] != -1) canEven[i] = canOdd[nextEven[i]];                                  // an even jump from i must be followed by a REACHABLE odd-jump position
            if (canOdd[i]) good++;                                                                    // the FIRST jump from any start is always odd-numbered
        }
        return good;
    }

    int[] makeNext(Integer[] order, int n) {
        int[] nextIdx = new int[n];
        Arrays.fill(nextIdx, -1);
        Deque<Integer> stack = new ArrayDeque<>();                                                    // a monotonic stack of indices, kept in INCREASING index order
        for (int i : order) {
            while (!stack.isEmpty() && stack.peek() < i) {                                                // i is a valid "target" for everything smaller-indexed waiting
                nextIdx[stack.pop()] = i;
            }
            stack.push(i);
        }
        return nextIdx;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] arr = {10, 13, 12, 14, 15};
        System.out.println(solution.oddEvenJumps(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> makeNext(vector<int>& order, int n) {
    vector<int> nextIdx(n, -1);
    vector<int> stack;                                                                                // a monotonic stack of indices, kept in INCREASING index order
    for (int i : order) {
        while (!stack.empty() && stack.back() < i) {                                                     // i is a valid "target" for everything smaller-indexed waiting
            nextIdx[stack.back()] = i;
            stack.pop_back();
        }
        stack.push_back(i);
    }
    return nextIdx;
}

int oddEvenJumps(vector<int>& arr) {
    int n = arr.size();
    vector<int> ascByValue(n), descByValue(n);
    iota(ascByValue.begin(), ascByValue.end(), 0);
    iota(descByValue.begin(), descByValue.end(), 0);
    sort(ascByValue.begin(), ascByValue.end(), [&](int a, int b) {                                       // for "next odd jump": smallest arr[j] >= arr[i]
        return arr[a] != arr[b] ? arr[a] < arr[b] : a < b;
    });
    sort(descByValue.begin(), descByValue.end(), [&](int a, int b) {                                     // for "next even jump": largest arr[j] <= arr[i]
        return arr[a] != arr[b] ? arr[a] > arr[b] : a < b;
    });

    vector<int> nextOdd = makeNext(ascByValue, n);
    vector<int> nextEven = makeNext(descByValue, n);

    vector<bool> canOdd(n, false), canEven(n, false);
    canOdd[n - 1] = canEven[n - 1] = true;                                                               // the last index trivially "reaches itself" with 0 jumps
    int good = 1;
    for (int i = n - 2; i >= 0; i--) {                                                                   // walk BACKWARD: whether i is good depends on later indices
        if (nextOdd[i] != -1) canOdd[i] = canEven[nextOdd[i]];                                               // an odd jump from i must be followed by a REACHABLE even-jump position
        if (nextEven[i] != -1) canEven[i] = canOdd[nextEven[i]];                                             // an even jump from i must be followed by a REACHABLE odd-jump position
        if (canOdd[i]) good++;                                                                               // the FIRST jump from any start is always odd-numbered
    }
    return good;
}

int main() {
    vector<int> arr = {10, 13, 12, 14, 15};
    cout << oddEvenJumps(arr) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the two sorts; the monotonic stack passes and DP are each O(n).  
> **Space:** O(n), for the sorted orderings, next-jump arrays, and DP arrays.

### Why This Works

Sorting indices by value transforms "find the next index (by ARRAY position) with the smallest value >= mine" into a problem solvable by a monotonic stack: processing indices in increasing VALUE order, an index i can serve as the target for any SMALLER-array-position index still waiting on the stack, since i is the smallest qualifying value encountered so far in this value-order traversal. The backward DP then correctly composes these single-jump results into full multi-jump reachability, since a start is good if and only if its immediate jump target is ALSO good for the opposite jump type, all the way down to the trivially-good last index.

| Case | What happens |
|---|---|
| nextOdd[i] exists and canEven at that target is true | canOdd[i] is true: an odd jump from i eventually reaches the end |
| nextOdd[i] does not exist (no valid odd jump) | canOdd[i] stays false |
| The last index | Trivially good for BOTH jump types, needing 0 further jumps |

### Code walkthrough

- The tiebreak (using index as a secondary sort key) correctly implements the problem's "choose the smallest such index" rule for ties in value.
- The monotonic stack in makeNext specifically stays in INCREASING index order, since it is answering "which of these earlier (smaller index), still-pending positions can I serve as the target for."
- The backward DP loop's order is essential: canOdd[i] and canEven[i] can only be correctly computed once whatever LATER index they might jump to has already been resolved.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (simulate the full jump sequence per start) | O(n^3) | O(1) | Massively repeats overlapping work across different starting indices |
| Optimized (sort + monotonic stack + backward DP) | O(n log n) | O(n) | Precomputes every index's next-jump targets once, reusing them via DP |

---

## 11. Key Takeaways

Problems combining a "next greater/smaller by VALUE" query with multi-step reachability can be decomposed into two independent, well-known techniques: sorting plus a monotonic stack for the value-based next-index queries, and backward dynamic programming for composing single-step results into full reachability.

### Common mistakes

- Forgetting the tiebreak rule (smallest index among equal values), which changes which index is actually the target.
- Running the DP FORWARD instead of BACKWARD, which would try to use not-yet-computed values for later indices.
- Confusing which sort order (ascending vs. descending) corresponds to odd jumps versus even jumps.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | The only index is trivially good (it IS the last index), so the answer is 1 |
| All values equal | Every jump (odd or even) can target the immediately next index (ties always resolve to the smallest index), so every start is likely good |
| Strictly increasing (or decreasing) values | Certain jump types may have NO valid target at various points, correctly reflected by -1 in the next-jump arrays |

### Interview tips

- Explicitly separating this problem into its TWO independent sub-techniques (value-sorted monotonic stack for next-jump targets, and backward DP for reachability) up front makes an otherwise intimidating "hard" problem much more approachable to explain and implement.

> **If The Interviewer Says This, Think This**
> 
> "Next greater/smaller value (not next greater INDEX)" combined with "reachability through alternating rules" points toward sorting-by-value plus a monotonic stack, followed by backward dynamic programming.

### Interview Follow-up Questions

- Why does the monotonic stack for next-jump computation need to process indices in VALUE order rather than array order? Because the "next greater/smaller VALUE" relationship is fundamentally about value comparisons, not positional adjacency, so processing by value order lets the standard next-greater-element stack logic apply correctly.
- How would you extend this to THREE alternating jump types instead of two? Three separate next-jump arrays and three DP arrays (canType1, canType2, canType3) would be needed, with the recurrence extended accordingly.
- What is the role of the tiebreak (index ascending) in the sort comparator? It ensures that among multiple indices sharing the same value, the algorithm consistently resolves to the SMALLEST such index, exactly matching the problem's stated tie-breaking rule.

### Pattern Connections

- A sophisticated combination of the monotonic stack "next greater/smaller element" pattern (applied here to VALUE-sorted order rather than array order) with backward dynamic programming, building on the simpler monotonic stack techniques from Next Greater Element I and Daily Temperatures elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n^3) time, O(1) space.  
> Optimized (sort + monotonic stack + backward DP): O(n log n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Value-sorted monotonic stack for next-jump targets, combined with backward dynamic programming
- **Core Idea:** Precompute every index's single next-odd-jump and next-even-jump target (via sorting by value plus a monotonic stack), then resolve full multi-jump reachability with one backward DP pass
- **Time:** O(n log n)
- **Space:** O(n)
- **Most Important Observation:** Sorting indices by VALUE (not array position) turns the value-based "next greater/smaller" query into a monotonic-stack-solvable problem, exactly like the classic technique, just reordered
- **Interview Difficulty:** Hard
- **One-line memory trick:** Sort by value, monotonic stack finds next-jump targets; DP backward: canOdd[i]=canEven[nextOdd[i]], canEven[i]=canOdd[nextEven[i]]

---

# Practice in the code editor

## Problem

You are given an integer array arr. From some starting index, you can make a series of jumps. The (1st, 3rd, 5th, ...) jumps in the series are called odd-numbered jumps, and the (2nd, 4th, 6th, ...) jumps in the series are called even-numbered jumps. Note that the jumps are numbered, not the indices.

You may jump forward from index i to index j (with i = arr[j] and arr[j] is the largest possible value. If there are multiple such indices j, you can only jump to the smallest such index j.
- It may be the case that for some index i, there are no legal jumps.

A starting index is good if, starting from that index, you can reach the end of the array (index arr.length - 1) by jumping some number of times (possibly 0 or more than once). The last index is always good, since you are already at the end. Every jump is forced, so each starting index has exactly one possible path.

Return the number of good starting indices.

Input format: The first line contains an integer n, the length of arr. The second line contains n space-separated integers, the elements of arr.

Output format: Print a single integer, the number of good starting indices.

## Examples

**Example 1**

```
Input:  arr = [10,13,12,14,15]
Output: 2
```

From starting index i = 0, we can make our 1st jump to i = 2 (since arr[2] is the smallest among arr[1], arr[2], arr[3], arr[4] that is greater or equal to arr[0]), then we cannot jump any more. From starting index i = 1 and i = 2, we can make our 1st jump to i = 3, then we cannot jump any more. From starting index i = 3, we can make our 1st jump to i = 4, so we have reached the end. From starting index i = 4, we have reached the end already. In total, there are 2 different starting indices i = 3 and i = 4, where we can reach the end with some number of jumps.
**Example 2**

```
Input:  arr = [2,3,1,1,4]
Output: 3
```

From index 0, the 1st jump goes to index 1 (3 is the smallest value >= 2), the 2nd jump goes to index 2 (1 is the largest value <= 3, and index 2 is the smaller of the two indices holding 1), the 3rd jump goes to index 3, and from there no even-numbered jump exists, so index 0 is not good. From index 1, the 1st jump goes straight to index 4. From index 2, the 1st jump goes to index 3 and then gets stuck. From index 3, the 1st jump reaches index 4. Index 4 is the end. The good starting indices are 1, 3 and 4.
**Example 3**

```
Input:  arr = [5,1,3,4,2]
Output: 3
```

From index 1, the 1st jump goes to index 4 (2 is the smallest later value >= 1). From index 2, the 1st jump goes to index 3 (value 4) and the 2nd jump goes to index 4 (2 is the largest later value = 5 and index 3 has no later value >= 4, so both are stuck. The good starting indices are 1, 2 and 4.

## Constraints

- `1 <= arr.length <= 2 * 10^4`
- `0 <= arr[i] < 10^5`

## Hints

<details><summary>Hint 1</summary>

Precompute each index's next-odd-jump target (smallest value >= it) and next-even-jump target (largest value <= it), using a monotonic stack over indices SORTED BY VALUE.

</details>

<details><summary>Hint 2</summary>

The last index is trivially good for both jump types (0 jumps needed).

</details>

<details><summary>Hint 3</summary>

Walk backward: canOdd[i] = canEven[nextOdd[i]], canEven[i] = canOdd[nextEven[i]]; count indices where canOdd[i] is true (the first jump is always odd).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Count starting indices that can reach the last index via
    // alternating odd jumps (smallest value >= current) and even jumps
    // (largest value <= current), breaking ties toward the smallest
    // index. Precompute next-jump targets by sorting indices by value
    // plus a monotonic stack, then resolve reachability with a
    // backward DP pass. Print the count.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Count starting indices that can reach the last index via
        // alternating odd jumps (smallest value >= current) and even jumps
        // (largest value <= current), breaking ties toward the smallest
        // index. Precompute next-jump targets by sorting indices by value
        // plus a monotonic stack, then resolve reachability with a
        // backward DP pass. Print the count.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Count starting indices that can reach the last index via
    # alternating odd jumps (smallest value >= current) and even jumps
    # (largest value <= current), breaking ties toward the smallest
    # index. Precompute next-jump targets by sorting indices by value
    # plus a monotonic stack, then resolve reachability with a
    # backward DP pass. Print the count.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Count starting indices that can reach the last index via
// alternating odd jumps (smallest value >= current) and even jumps
// (largest value <= current), breaking ties toward the smallest
// index. Precompute next-jump targets by sorting indices by value
// plus a monotonic stack, then resolve reachability with a
// backward DP pass. Print the count.

```

## Sample test cases

**Test 1**

Input:

```
5
10 13 12 14 15
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
2 3 1 1 4
```

Expected output:

```
3
```
**Test 3**

Input:

```
5
5 1 3 4 2
```

Expected output:

```
3
```

