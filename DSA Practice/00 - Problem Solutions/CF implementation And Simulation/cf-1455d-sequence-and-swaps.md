# Sequence and Swaps

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic-programming, simulation, greedy · Category: CF implementation And Simulation

> Finding the minimum number of swaps between array values and a separate variable x to make the array non-decreasing, using state tracking dynamic programming.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1455d-sequence-and-swaps  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1455d-sequence-and-swaps

## 1. Problem Statement

We are given a sequence a of n integers and a separate value x. We may repeatedly choose a position i where a[i] is strictly greater than x, and swap the values of a[i] and x. We want the sequence a to become non-decreasing, and we need the minimum number of swaps to achieve that, or a report that it is impossible.

![Swapping a large array value with the smaller x value can help fix the array, and we want the fewest swaps that make it fully sorted.](../images/cf-1455d-sequence-and-swaps/1786228504204-678238370.png)

*Swapping a large array value with the smaller x value can help fix the array, and we want the fewest swaps that make it fully sorted.*

| Field | Detail |
|---|---|
| Problem Summary | Using the fewest possible swaps between array elements greater than x and x itself, make the array non-decreasing, or report it is impossible. |
| Input | An integer t for the number of test cases, then for each test case two integers n and x, followed by n integers. |
| Output | For each test case, print the minimum number of swaps needed, or -1 if it cannot be done. |
| Constraints | n is up to 500, x and each array value are between 0 and 500, and the sum of n over all test cases does not exceed 500. |
| Requirements | A swap is only allowed at a position where the array value is strictly greater than the current value of x. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | State based dynamic programming over a slowly growing threshold value. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Simulation, Greedy |
| Interview Focus | Recognizing that a naive greedy of always swapping when possible gets the feasibility right but not the minimum count, and that tracking a small set of useful states fixes this. |

---

## 3. Understand the Problem

Every swap always places the current, smaller value of x into the array, and pulls the larger array value into x. This means x only ever grows over time, never shrinks. A tempting first idea is to swap greedily at every position where it is currently allowed, since that never makes the array less sorted at that position. This does correctly determine whether sorting is possible at all, but it does not always give the fewest swaps, since some of those swaps might turn out to have been unnecessary once we see the rest of the array. To find the true minimum, we need to track, at each position, every genuinely useful combination of the current x value and the most recently placed array value, together with how many swaps it took to reach that combination.

> **A Simple Way to Picture This**
> 
> Picture carrying a spare tile of value x in your pocket while walking down the array. At any point you can trade your pocket tile for a bigger tile sitting in the array, but only if the array tile is strictly bigger. You want to end up with a fully sorted row of tiles using as few trades as possible.

---

## 4. Understand with Examples

### Example: 2 3 5 4, x = 1

Swapping at position 0 gives array 1, 3, 5, 4 and x becomes 2. Swapping at position 1 gives array 1, 2, 5, 4 and x becomes 3. Swapping at position 2 gives array 1, 2, 3, 4 and x becomes 5. Position 3 now holds 4, which is not greater than the new x of 5, so it is left alone, and the array 1, 2, 3, 4 is already sorted. This takes 3 swaps.

![Three swaps in a row raise x step by step, ending with a fully sorted array.](../images/cf-1455d-sequence-and-swaps/1786228506323-127276956.png)

*Three swaps in a row raise x step by step, ending with a fully sorted array.*

### Example: 1 1 3 4 4, x = 6

Every value in this array is already at most 6, so no position is ever eligible for a swap in the first place, and the array is already sorted on its own. The answer is 0 swaps.

![When the array is already sorted and nothing exceeds x early on, zero swaps are needed.](../images/cf-1455d-sequence-and-swaps/1786228508085-646468179.png)

*When the array is already sorted and nothing exceeds x early on, zero swaps are needed.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: x only ever increases through swaps, so once we know the current x value, we know exactly which future positions could even be eligible.  
>   
> Observation 2: Swapping whenever possible always keeps the array locally valid at that position, but greedily swapping everywhere can waste operations if the tail of the array was already going to be sorted anyway.  
>   
> Observation 3: The two pieces of information that matter going forward are the current x value, and the value most recently placed into the array, since every future decision depends only on these two numbers.  
>   
> Observation 4: At each position, many different sequences of past decisions can lead to the same pair of x value and last placed value, so we only need to remember the cheapest way to reach each useful pair.

![Tracking pairs of the current x value and the last placed value captures everything needed to continue optimally.](../images/cf-1455d-sequence-and-swaps/1786228510346-932996630.png)

*Tracking pairs of the current x value and the last placed value captures everything needed to continue optimally.*

This means the whole problem reduces to a dynamic program over these state pairs, discarding any pair that is clearly no better than another one already found.

---

## 6. Brute Force Solution

A much slower way to think about this is to try, at every single position, both possible choices, swap or skip, branching into every combination, and keep the fewest swaps among every branch that ends up fully sorted.

### Step by step algorithm

- At each position, first try leaving the value as it is and move on.
- Then, if the value is greater than the current x, also try swapping it and move on with the updated x.
- Once every position has been decided, check whether the resulting array is non-decreasing.
- Among every branch that produces a sorted array, keep the one using the fewest swaps.

![Every position branches into up to two choices, and the number of branches doubles with every step.](../images/cf-1455d-sequence-and-swaps/1786228512519-537029442.png)

*Every position branches into up to two choices, and the number of branches doubles with every step.*

**python**

```python
def solve_small(n, x, a):
    best = [None]

    def rec(i, arr, xv, swaps):
        if i == n:
            if all(arr[j] <= arr[j + 1] for j in range(n - 1)):
                if best[0] is None or swaps < best[0]:
                    best[0] = swaps
            return
        # option 1: skip this position, leave it as is
        rec(i + 1, arr, xv, swaps)
        # option 2: swap, only allowed if a[i] > x
        if arr[i] > xv:
            new_arr = arr[:]
            new_arr[i], new_xv = xv, arr[i]
            rec(i + 1, new_arr, new_xv, swaps + 1)

    rec(0, a, x, 0)
    return best[0] if best[0] is not None else -1


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, x = map(int, input().split())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, x, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every combination of swap or skip at each position branches
// exponentially, only shown conceptually here since it does not scale.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try both swapping and
        // skipping at every position, keeping the minimum swap count among
        // every branch that ends up fully sorted. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every combination of swap or skip at each position branches
// exponentially, only shown conceptually here since it does not scale.
int main() {
    // A real brute force would recursively try both swapping and
    // skipping at every position, keeping the minimum swap count among
    // every branch that ends up fully sorted. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying both choices at every position directly matches the rules of the problem, making it easy to see it explores every possible outcome.
- The number of branches doubles with each position, so this becomes extremely slow once n grows past a small number.
- This approach is only useful for confirming correctness on tiny inputs, not for the actual given constraints.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of swap or skip decisions and keeps the best one that results in a sorted array.

> **Time and Space Complexity**
> 
> Time and Space: O(2 to the power n), since every position doubles the number of branches explored.

With n up to 500, this approach is completely infeasible, since the number of branches would be astronomically large.

---

## 8. Optimize the Solution

Instead of exploring every branch independently, we track, after each position, every distinct pair of current x value and last placed array value that is actually reachable, along with the fewest swaps needed to reach it. Many different decision sequences lead to the same pair, so we only need to remember the cheapest one for each pair, and we can safely discard any pair that is no better than another already known pair.

- Start with one known state, the initial x value, and no array value placed yet.
- For each array value in order, consider extending every current state in two ways, leaving the value as is if it does not break the ordering, or swapping if it is allowed and stays valid.
- After processing a position, discard any state that is dominated by another state with a smaller or equal last placed value and no more swaps.
- After the last position, the answer is the smallest swap count among every remaining state.

---

## 9. Optimized Solution

### Dry run for 2 3 5 4, x = 1

Starting state: x equals 1, nothing placed yet, 0 swaps. Processing 2, both leaving it and swapping it are explored, and swapping turns out to be the only path that survives to the end sorted, giving x equals 2, last placed 1, swaps 1. The same pattern continues through 3 and 5, each time swapping, reaching x equals 5, last placed 3, swaps 3. Processing the final 4, since 4 is not greater than 5, only leaving it is possible, and 4 is at least the last placed value of 3, so this state survives with swaps 3. The minimum swap count among all final states is 3, matching the expected answer.

### Why This Works

Since only the current x value and the most recently placed value affect every future decision, two different histories that reach the same pair of values are completely interchangeable from that point onward. Keeping only the cheapest way to reach each pair, and discarding any pair that is strictly worse than another, guarantees that no potentially useful state is lost while avoiding the wasted work of exploring every individual history separately.

![Tracking and pruning reachable state pairs replaces exponential branching with a manageable, correct dynamic program.](../images/cf-1455d-sequence-and-swaps/1786228514734-251283368.png)

*Tracking and pruning reachable state pairs replaces exponential branching with a manageable, correct dynamic program.*

### Code walkthrough

**python**

```python
def solve_one(n, x0, a):
    # state: current x value -> { last placed value -> minimum swaps }
    NEG_INF = -1
    states = {x0: {NEG_INF: 0}}

    def prune(last_placed_map):
        # keep only pairs where no other pair has both a smaller or equal
        # last placed value and a smaller or equal swap count
        items = sorted(last_placed_map.items())
        kept = {}
        best_swaps_so_far = float("inf")
        for last_placed, swaps in items:
            if swaps < best_swaps_so_far:
                kept[last_placed] = swaps
                best_swaps_so_far = swaps
        return kept

    for ai in a:
        next_states = {}
        for xv, last_placed_map in states.items():
            for last_placed, swaps in last_placed_map.items():
                # option 1: leave a[i] as it is
                if ai >= last_placed:
                    d = next_states.setdefault(xv, {})
                    if ai not in d or d[ai] > swaps:
                        d[ai] = swaps
                # option 2: swap, only if eligible and it stays valid
                if ai > xv and xv >= last_placed:
                    d = next_states.setdefault(ai, {})
                    if xv not in d or d[xv] > swaps + 1:
                        d[xv] = swaps + 1
        states = {xv: prune(m) for xv, m in next_states.items()}

    best = None
    for last_placed_map in states.values():
        for swaps in last_placed_map.values():
            if best is None or swaps < best:
                best = swaps
    return best if best is not None else -1


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); x0 = int(data[idx + 1]); idx += 2
        a = list(map(int, data[idx:idx + n])); idx += n
        out.append(str(solve_one(n, x0, a)))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int solveOne(int n, int x0, int[] a) {
        final int NEG_INF = -1;
        Map<Integer, TreeMap<Integer, Integer>> states = new HashMap<>();
        TreeMap<Integer, Integer> start = new TreeMap<>();
        start.put(NEG_INF, 0);
        states.put(x0, start);

        for (int ai : a) {
            Map<Integer, TreeMap<Integer, Integer>> nextStates = new HashMap<>();
            for (Map.Entry<Integer, TreeMap<Integer, Integer>> e1 : states.entrySet()) {
                int xv = e1.getKey();
                for (Map.Entry<Integer, Integer> e2 : e1.getValue().entrySet()) {
                    int lastPlaced = e2.getKey();
                    int swaps = e2.getValue();

                    if (ai >= lastPlaced) {
                        TreeMap<Integer, Integer> d = nextStates.computeIfAbsent(xv, k -> new TreeMap<>());
                        if (!d.containsKey(ai) || d.get(ai) > swaps) d.put(ai, swaps);
                    }
                    if (ai > xv && xv >= lastPlaced) {
                        TreeMap<Integer, Integer> d = nextStates.computeIfAbsent(ai, k -> new TreeMap<>());
                        if (!d.containsKey(xv) || d.get(xv) > swaps + 1) d.put(xv, swaps + 1);
                    }
                }
            }
            states = new HashMap<>();
            for (Map.Entry<Integer, TreeMap<Integer, Integer>> e : nextStates.entrySet()) {
                TreeMap<Integer, Integer> pruned = new TreeMap<>();
                int bestSoFar = Integer.MAX_VALUE;
                for (Map.Entry<Integer, Integer> e2 : e.getValue().entrySet()) {
                    if (e2.getValue() < bestSoFar) {
                        pruned.put(e2.getKey(), e2.getValue());
                        bestSoFar = e2.getValue();
                    }
                }
                states.put(e.getKey(), pruned);
            }
        }

        int best = -1;
        for (TreeMap<Integer, Integer> m : states.values()) {
            for (int swaps : m.values()) {
                if (best == -1 || swaps < best) best = swaps;
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int x0 = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(solveOne(n, x0, a)).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int solveOne(int n, int x0, vector<int>& a) {
    const int NEG_INF = -1;
    map<int, map<int, int>> states;
    states[x0][NEG_INF] = 0;

    for (int ai : a) {
        map<int, map<int, int>> nextStates;
        for (auto& [xv, lastMap] : states) {
            for (auto& [lastPlaced, swaps] : lastMap) {
                if (ai >= lastPlaced) {
                    auto& d = nextStates[xv];
                    if (!d.count(ai) || d[ai] > swaps) d[ai] = swaps;
                }
                if (ai > xv && xv >= lastPlaced) {
                    auto& d = nextStates[ai];
                    if (!d.count(xv) || d[xv] > swaps + 1) d[xv] = swaps + 1;
                }
            }
        }
        states.clear();
        for (auto& [xv, m] : nextStates) {
            int bestSoFar = INT_MAX;
            for (auto& [lastPlaced, swaps] : m) {
                if (swaps < bestSoFar) {
                    states[xv][lastPlaced] = swaps;
                    bestSoFar = swaps;
                }
            }
        }
    }

    int best = -1;
    for (auto& [xv, m] : states) {
        for (auto& [lastPlaced, swaps] : m) {
            if (best == -1 || swaps < best) best = swaps;
        }
    }
    return best;
}

int main() {
    int t;
    cin >> t;
    string out;
    while (t--) {
        int n, x0;
        cin >> n >> x0;
        vector<int> a(n);
        for (auto& v : a) cin >> v;
        out += to_string(solveOne(n, x0, a)) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since both the array values and x are bounded between 0 and 500, and n is at most 500, the number of distinct reachable states at any position is naturally limited, and the pruning step keeps this small in practice. Given these limits, this dynamic programming approach is already efficient enough, and no further algorithmic restructuring is necessary.

> **Why This Is Already Efficient Enough**
> 
> The values in this problem are tightly bounded, and the pruning step ensures we never carry around more states than are genuinely useful, which keeps the whole approach fast within the given constraints.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every swap or skip combination) | O(2 to the power n) | O(n) | Only usable for tiny arrays, completely infeasible for n up to 500. |
| Optimized (state tracking dynamic program) | Bounded by the number of distinct value pairs times n | Bounded by the number of distinct value pairs | The expected answer, correctly finding the true minimum by tracking only useful states. |

---

## 12. Key Takeaways

The core idea is realizing that a naive always-swap greedy gets feasibility right but not minimality, and that tracking a small set of reachable state pairs, pruned carefully, recovers the true minimum.

### Common Mistakes

- Assuming that swapping whenever eligible always gives the minimum number of swaps, when it can actually overcount in cases where the tail of the array was already going to be sorted.
- Forgetting that skipping an early eligible swap can sometimes be strictly better, not just neutral, since it avoids an unnecessary operation.
- Not pruning dominated states, which can let the number of tracked states grow much larger than necessary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The array is already sorted | Zero swaps are needed, even if some values exceed x. |
| A single element array | Always trivially sorted, so the answer is always 0. |
| A value exceeds x but swapping still cannot fix a later violation | The answer is -1, since no sequence of swaps can repair it. |
| Every value in the array is identical | Already sorted regardless of x, so the answer is always 0. |

### Interview Tips

This problem is a strong test of whether a candidate notices that an intuitive greedy strategy can be correct for feasibility but wrong for optimality. Explaining clearly why swapping unconditionally can overcount, with a small concrete example, shows a deeper level of verification than simply trusting the first idea that works on the sample cases.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can a simple greedy solve this, think about testing it against a case where the tail of the array is already sorted without needing any swaps.  
> If they say what information do you actually need going forward, think about which two values fully determine every future decision.  
> If they say how do you avoid tracking every possible history, think about which states are clearly no better than another already known state.

### Interview Follow up Questions

- How would you reconstruct the actual sequence of swap positions, not just the count?
- How would the solution change if swaps had different costs depending on the position?
- Can you prove that discarding a dominated state never loses the true optimal answer?

### Pattern Connections

- Any problem where a greedy strategy correctly determines feasibility but requires extra care to also minimize a cost.
- State compression dynamic programming problems, where many different histories collapse into a small number of meaningfully different situations.
- Problems involving a monotonically changing threshold value, where tracking just the threshold and one other quantity is enough to capture the future.

> **Complexity Summary**
> 
> The optimized method runs in time bounded by the number of distinct reachable state pairs multiplied by n, using pruning to keep that number manageable within the given value limits.

---

## 13. Final Summary

- Pattern: state tracking dynamic programming over a monotonically growing threshold value.
- Core Idea: track every useful pair of current x value and last placed value, keeping only the cheapest way to reach each one.
- Time: bounded by the number of distinct state pairs times n for the optimized method. O(2 to the power n) for the brute force method.
- Space: bounded by the number of distinct state pairs for the optimized method, O(n) for the brute force method.
- Most Important Observation: swapping whenever possible correctly determines feasibility, but only careful state tracking finds the true minimum swap count.
- Interview Difficulty: advanced, a strong example of a greedy idea that needs dynamic programming to become fully correct.
- One line memory trick: track the pair, current x and last placed value, keep only the cheapest way to reach each one.

---

# Practice in the code editor

## Problem

You are given a sequence a consisting of n integers a_1, a_2, ..., a_n, and an integer x. Your task is to make the sequence a sorted, which means the condition a_1  x, and swap the values of a_i and x.

For example, if a = [0, 2, 3, 5, 4] and x = 1, this sequence of operations is possible:
- choose i = 2 (allowed since a_2 > x), then a = [0, 1, 3, 5, 4] and x = 2;
- choose i = 3 (allowed since a_3 > x), then a = [0, 1, 2, 5, 4] and x = 3;
- choose i = 4 (allowed since a_4 > x), then a = [0, 1, 2, 3, 4] and x = 5.

Calculate the minimum number of operations needed to make a sorted, or report that it is impossible. If a is already sorted the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n and x, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line: the minimum number of operations, or -1 if the sequence cannot be sorted.

## Examples

**Example 1**

```
Input:  t = 6, cases: (n = 4, x = 1, a = [2,3,5,4]), (n = 5, x = 6, a = [1,1,3,4,4]), (n = 1, x = 10, a = [2]), (n = 2, x = 10, a = [11,9]), (n = 2, x = 10, a = [12,11]), (n = 5, x = 18, a = [81,324,218,413,324])
Output: 3
0
0
-1
1
3
```

Case 1: swap at i = 1 gives a = [1,3,5,4], x = 2; swap at i = 2 gives [1,2,5,4], x = 3; swap at i = 3 gives [1,2,3,4], x = 5. That is 3 operations. Cases 2 and 3 are already sorted, so 0. Case 4: the only possible swap gives [10,9] with x = 11, and nothing can fix 10 > 9, so -1. Case 5: one swap at i = 1 gives [10,11]. Case 6 needs 3 swaps.
**Example 2**

```
Input:  t = 1, n = 2, x = 0, a = [6,6]
Output: 0
```

The sequence [6,6] is already non-decreasing, so no operation is needed and the answer is 0.

## Constraints

- `1 <= t <= 500`
- `1 <= n <= 500`
- `0 <= x <= 500`
- `0 <= a_i <= 500`
- `The sum of n over all test cases does not exceed 500`

## Hints

<details><summary>Hint 1</summary>

A swap always makes x strictly larger, since it takes on the larger of the two swapped values.

</details>

<details><summary>Hint 2</summary>

Swapping whenever eligible correctly determines whether sorting is possible, but does not always give the minimum number of swaps.

</details>

<details><summary>Hint 3</summary>

Track every reachable pair of the current x value and the most recently placed array value, keeping only the cheapest way to reach each pair.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Track reachable (x value, last placed value) pairs with minimum swaps.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // Track reachable (x value, last placed value) pairs with minimum swaps.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Track reachable (x value, last placed value) pairs with minimum swaps.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Track reachable (x value, last placed value) pairs with minimum swaps.

```

## Sample test cases

**Test 1**

Input:

```
6
4 1
2 3 5 4
5 6
1 1 3 4 4
1 10
2
2 10
11 9
2 10
12 11
5 18
81 324 218 413 324
```

Expected output:

```
3
0
0
-1
1
3
```

