# WeirdSort

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sorting, union-find, implementation · Category: CF implementation And Simulation

> Deciding if an array can be sorted using only a given set of allowed adjacent swap positions, by grouping indices into connected stretches.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1369b-weirdsort  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1369b-weirdsort

## 1. Problem Statement

We are given an array a of length n, along with a set of m distinct positions. Each position p means we are allowed to swap the elements at that position and the very next one, as many times as we like. We need to decide whether it is possible to sort the array into non-decreasing order using only these allowed swaps.

![Allowed swap positions link neighboring indices together, and within a linked group the values can be freely rearranged.](../images/cf-1369b-weirdsort/1786229448596-770830960.png)

*Allowed swap positions link neighboring indices together, and within a linked group the values can be freely rearranged.*

| Field | Detail |
|---|---|
| Problem Summary | Given an array and a set of allowed adjacent swap positions, determine if the array can be sorted using only those swaps. |
| Input | An integer t for the number of test cases, then for each test case two integers n and m, followed by the array of n values, followed by m allowed positions. |
| Output | For each test case, print YES if the array can be sorted using only the allowed swaps, otherwise print NO. |
| Constraints | n is up to 100, each array value is up to 100, and the number of allowed positions m is between 1 and n minus 1, always fewer than n. |
| Requirements | Each allowed position can be swapped any number of times, and positions not in the given set can never be used. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Grouping connected indices, then sorting within each group. |
| Difficulty | Intermediate |
| Tags | Sorting, Union Find style grouping, Implementation |
| Interview Focus | Recognizing that allowed adjacent swaps between indices behave like connections in a graph, and that any permutation is reachable within a connected stretch. |

---

## 3. Understand the Problem

Each allowed position sits between two neighboring indices, and repeated swapping there lets those two values trade places freely. When several allowed positions sit right next to each other, they chain together into one connected stretch of indices, and within that stretch, using enough adjacent swaps, any value can be moved to any position inside the stretch. This means every connected stretch behaves like its own small array that can be freely sorted on its own, while values can never cross the boundary into a different stretch. The whole array is sortable exactly when sorting every stretch independently and placing the results back produces a fully sorted array.

> **A Simple Way to Picture This**
> 
> Picture the array cut into separate fenced sections, where a fence exists at every gap that is not an allowed swap position. Inside a fenced section, values can be shuffled into any order at all, but they can never hop over a fence into a neighboring section.

---

## 4. Understand with Examples

### Example: a = 3 2 1, allowed positions 1 and 2

Both gaps in this three element array are allowed, so all three indices form one connected stretch. Every value can be freely rearranged within that stretch, so we can reach 1, 2, 3, which is sorted. The answer is YES.

![Both gaps are allowed, linking all three indices into one freely sortable stretch.](../images/cf-1369b-weirdsort/1786229450549-892190330.png)

*Both gaps are allowed, linking all three indices into one freely sortable stretch.*

### Example: a = 4 1 2 3, allowed positions 2 and 3

The gap before index 1 is not allowed, so index 1 stays isolated with its value 4 fixed in place. The gap at positions 2 and 3 links indices 2, 3, and 4 into one stretch, which already holds the sorted values 1, 2, 3. Combining the fixed 4 with the sorted stretch gives 4, 1, 2, 3, which is not sorted overall. The answer is NO.

![Index 1 is isolated and keeps its fixed value 4, which sits before the smaller sorted values, so the full array stays unsorted.](../images/cf-1369b-weirdsort/1786229452329-891866222.png)

*Index 1 is isolated and keeps its fixed value 4, which sits before the smaller sorted values, so the full array stays unsorted.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: An allowed position at index i links index i and index i plus 1 into the same connected stretch.  
>   
> Observation 2: A run of consecutive allowed positions chains together into one longer connected stretch, spanning every index in that run.  
>   
> Observation 3: Within a connected stretch, repeated adjacent swaps can achieve any ordering of the values in that stretch, just like a normal sort would.  
>   
> Observation 4: Values can never move between two different stretches, since there is no allowed swap connecting them.

![Consecutive allowed positions chain indices into stretches, and each stretch can be freely sorted on its own.](../images/cf-1369b-weirdsort/1786229453930-662977151.png)

*Consecutive allowed positions chain indices into stretches, and each stretch can be freely sorted on its own.*

This means the whole problem reduces to splitting the array into stretches using the allowed positions, sorting each stretch independently, and checking if the combined result is fully sorted.

---

## 6. Brute Force Solution

A more direct but slower way to simulate this is to repeatedly sweep through every allowed position from left to right, swapping whenever a pair is currently out of order, and keep repeating full sweeps until an entire sweep produces no more changes. This mimics bubble sort, but restricted to only the allowed positions.

### Step by step algorithm

- Repeat the following sweep up to about n times.
- During a sweep, go through every allowed position in order, and swap the pair there if it is currently out of order.
- Track whether any swap happened during the sweep.
- If a full sweep produces no swaps at all, the array has stabilized, stop early.
- After stabilizing, check whether the array is now fully sorted.

![Repeated left to right sweeps over the allowed positions gradually bubble the array toward its final stable arrangement.](../images/cf-1369b-weirdsort/1786229455493-566038590.png)

*Repeated left to right sweeps over the allowed positions gradually bubble the array toward its final stable arrangement.*

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); m = int(data[idx + 1]); idx += 2
        a = list(map(int, data[idx:idx + n])); idx += n
        p = list(map(int, data[idx:idx + m])); idx += m

        allowed = [x - 1 for x in p]  # 0-indexed left position of each allowed swap

        # repeatedly sweep through allowed positions, swapping whenever
        # a pair is out of order, until nothing changes anymore
        for _ in range(n + 2):
            changed = False
            for i in allowed:
                if a[i] > a[i + 1]:
                    a[i], a[i + 1] = a[i + 1], a[i]
                    changed = True
            if not changed:
                break

        out.append("YES" if a == sorted(a) else "NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int m = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            int[] allowed = new int[m];
            for (int i = 0; i < m; i++) allowed[i] = sc.nextInt() - 1;

            for (int pass = 0; pass < n + 2; pass++) {
                boolean changed = false;
                for (int pos : allowed) {
                    if (a[pos] > a[pos + 1]) {
                        int tmp = a[pos];
                        a[pos] = a[pos + 1];
                        a[pos + 1] = tmp;
                        changed = true;
                    }
                }
                if (!changed) break;
            }

            int[] sorted = a.clone();
            Arrays.sort(sorted);
            sb.append(Arrays.equals(a, sorted) ? "YES" : "NO").append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n, m;
        cin >> n >> m;
        vector<int> a(n);
        for (auto &x : a) cin >> x;
        vector<int> allowed(m);
        for (auto &x : allowed) { cin >> x; x--; }

        for (int pass = 0; pass < n + 2; pass++) {
            bool changed = false;
            for (int pos : allowed) {
                if (a[pos] > a[pos + 1]) {
                    swap(a[pos], a[pos + 1]);
                    changed = true;
                }
            }
            if (!changed) break;
        }

        vector<int> sorted_a = a;
        sort(sorted_a.begin(), sorted_a.end());
        out += (a == sorted_a ? "YES" : "NO");
        out += "\n";
    }
    cout << out;
    return 0;
}
```

### Why the code is written this way

- Repeating sweeps until nothing changes correctly simulates every possible sequence of allowed swaps, since it keeps applying beneficial swaps until none remain.
- This still works correctly, since a connected stretch of allowed positions behaves like a tiny bubble sort limited to that stretch.
- It does more repeated work than necessary, resweeping positions that already settled long before the rest of the array finished.

---

## 7. Analyze the Brute Force

This method is correct, since repeated sweeps of restricted adjacent swaps are a well known way to simulate exactly what a sequence of those swaps can achieve, similar to how ordinary bubble sort works.

> **Time and Space Complexity**
> 
> Time: O(n times m) in the worst case, since up to about n full sweeps are needed, and each sweep checks all m allowed positions.  
> Space: O(1) extra, beyond the array itself.

With n up to 100, this is fast enough here, but it repeats a lot of sweeping that a direct grouping approach can skip entirely by reasoning about connected stretches directly.

---

## 8. Optimize the Solution

Instead of simulating swaps repeatedly, we can directly figure out which indices are linked together into the same stretch, based on which gaps are allowed positions, and then simply sort the values within each stretch in one step.

- Mark every allowed position as a connection between its two neighboring indices.
- Walk through the array once, splitting it into stretches wherever a gap is not marked as connected.
- Sort the values within each stretch directly, since any ordering inside a stretch is reachable.
- Compare the rebuilt array against a fully sorted copy of the original array, and answer YES if they match.

---

## 9. Optimized Solution

### Dry run for a = 4 1 2 3, allowed positions 2 and 3

Position 2 connects indices 2 and 3, and position 3 connects indices 3 and 4, so indices 2, 3, 4 form one stretch, while index 1 stands alone. Sorting the stretch, which already holds 1, 2, 3, leaves it unchanged. The rebuilt array is 4, 1, 2, 3, which does not match the fully sorted 1, 2, 3, 4, so the answer is NO.

### Why This Works

Since any ordering is reachable within a connected stretch, sorting each stretch directly always produces the best possible arrangement that the allowed swaps can achieve. If that best possible arrangement still does not match a fully sorted array, then no sequence of allowed swaps ever could, since sorting each stretch is already the most helpful thing those swaps can do.

![Splitting into stretches and sorting each one directly finds the best arrangement the allowed swaps can ever reach.](../images/cf-1369b-weirdsort/1786229457180-920041277.png)

*Splitting into stretches and sorting each one directly finds the best arrangement the allowed swaps can ever reach.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); m = int(data[idx + 1]); idx += 2
        a = list(map(int, data[idx:idx + n])); idx += n
        p = list(map(int, data[idx:idx + m])); idx += m

        connected = [False] * n
        for pi in p:
            connected[pi] = True  # links 0-indexed (pi - 1) and pi

        b = a[:]
        start = 0
        for i in range(1, n + 1):
            if i == n or not connected[i]:
                b[start:i] = sorted(b[start:i])
                start = i

        out.append("YES" if b == sorted(a) else "NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int m = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            boolean[] connected = new boolean[n];
            for (int i = 0; i < m; i++) connected[sc.nextInt()] = true;

            int[] b = a.clone();
            int start = 0;
            for (int i = 1; i <= n; i++) {
                if (i == n || !connected[i]) {
                    Arrays.sort(b, start, i);
                    start = i;
                }
            }

            int[] sorted = a.clone();
            Arrays.sort(sorted);
            sb.append(Arrays.equals(b, sorted) ? "YES" : "NO").append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n, m;
        cin >> n >> m;
        vector<int> a(n);
        for (auto &x : a) cin >> x;
        vector<bool> connected(n, false);
        for (int i = 0; i < m; i++) {
            int pos;
            cin >> pos;
            connected[pos] = true;
        }

        vector<int> b = a;
        int start = 0;
        for (int i = 1; i <= n; i++) {
            if (i == n || !connected[i]) {
                sort(b.begin() + start, b.begin() + i);
                start = i;
            }
        }

        vector<int> sorted_a = a;
        sort(sorted_a.begin(), sorted_a.end());
        out += (b == sorted_a ? "YES" : "NO");
        out += "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each stretch with a direct sort and never repeats any sweeping, so there is little left to improve for the given constraints. Since n is at most 100, both methods already run quickly, but the direct grouping approach avoids all the repeated passes that the sweeping simulation needs.

> **Why There Is Nothing Left to Improve**
> 
> Every index needs to be placed into exactly one stretch, and every value within a stretch needs to be sorted at least once, which the direct approach already does with no wasted repetition.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeated sweeps until stable) | O(n times m) | O(1) extra | Correct, but repeats a lot of sweeping that direct grouping avoids. |
| Optimized (group into stretches, sort each directly) | O(n log n) | O(n) | The expected answer, splitting into stretches and sorting each one once. |

---

## 12. Key Takeaways

The core idea is recognizing that allowed adjacent swap positions act like connections that group indices into stretches, and any ordering is reachable within a single connected stretch.

### Common Mistakes

- Assuming only the specific listed swaps can be applied once each, instead of realizing they can be applied any number of times, which allows full rearrangement within a stretch.
- Forgetting that values from one stretch can never move into a different stretch, even if that would help sort the array.
- Stopping the sweeping simulation too early, before the array has actually settled into its final stable arrangement.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All positions from 1 to n minus 1 are allowed | The entire array forms one stretch, and it can always be fully sorted. |
| Only isolated, non-adjacent positions are allowed | Each allowed position forms its own tiny stretch of exactly two indices. |
| The array is already sorted | The answer is always YES, regardless of which positions are allowed. |
| A single allowed position in a longer array | Only the two indices at that position can ever be swapped with each other, everything else stays fixed. |

### Interview Tips

This problem tests whether a candidate can translate a swapping rule into a grouping structure, rather than trying to simulate every possible swap sequence by hand. Mentioning that consecutive allowed positions chain together into stretches, and that any ordering is reachable inside a stretch, shows strong structural thinking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid simulating swaps directly, think about grouping indices into connected stretches first.  
> If they say what if the allowed positions were not adjacent pairs but arbitrary index pairs, think about using a proper union find structure instead of simple contiguous grouping.  
> If they say what if we wanted the minimum number of swaps needed, think about counting inversions within each stretch instead of just checking feasibility.

### Interview Follow up Questions

- How would the solution change if the allowed swaps connected arbitrary pairs of indices, not just adjacent ones?
- How would you count the minimum number of swaps needed, instead of just answering yes or no?
- Could you solve this using a union find data structure instead of contiguous grouping, and would that generalize better?

### Pattern Connections

- Any problem where a set of allowed operations links elements into groups, and each group can be treated independently.
- Union find and connected component problems in general, where grouping decides what is reachable.
- Sorting feasibility problems, where the real question is not how to sort, but whether the allowed operations even permit reaching a sorted state.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting the values within each stretch, using O(n) space to store the grouped and rebuilt array.

---

## 13. Final Summary

- Pattern: grouping connected indices using allowed adjacent swaps, then sorting each group independently.
- Core Idea: consecutive allowed positions chain indices into stretches, and any ordering is reachable within a single stretch.
- Time: O(n log n) for the optimized method. O(n times m) for the repeated sweeping brute force.
- Space: O(n) for the optimized method, O(1) extra for the brute force.
- Most Important Observation: values can never cross from one connected stretch into another, no matter how many swaps are used.
- Interview Difficulty: intermediate, a clean example of turning an operation rule into a grouping structure before sorting.
- One line memory trick: allowed gaps are fences with holes, group by the holes, then sort inside each group.

---

# Practice in the code editor

## Problem

You are given an array a of length n. You are also given a set of distinct positions p_1, p_2, ..., p_m, where 1 <= p_i < n. A position p_i means that you can swap the elements a[p_i] and a[p_i + 1] (positions are 1-indexed). You can apply this operation any number of times for each of the given positions.

Your task is to determine whether it is possible to sort the initial array in non decreasing order (a_1 <= a_2 <= ... <= a_n) using only the allowed swaps.

Notes:
- Swaps can be repeated as often as you like, so inside any block of consecutive positions connected by allowed swaps the elements can be rearranged in any order.
- Elements can never cross a boundary p where swapping a[p] and a[p + 1] is not allowed.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and m. The second line contains n integers a_1, a_2, ..., a_n. The third line contains m distinct integers p_1, p_2, ..., p_m.

Output format:
For each test case print YES if the array can be sorted using only the allowed swaps and NO otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  t = 6, cases: (a = [3,2,1], p = [1,2]), (a = [4,1,2,3], p = [3,2]), (a = [1,2,3,4,5], p = [1]), (a = [2,1,4,3], p = [1,3]), (a = [4,3,2,1], p = [1,3]), (a = [2,1,2,3,3], p = [1,4])
Output: YES
NO
YES
YES
NO
YES
```

Case 1: all adjacent swaps are allowed, so the array can be sorted. Case 2: the boundary between positions 1 and 2 is closed, so 4 can never leave position 1, answer NO. Case 3: already sorted. Case 4: swap at 1 and at 3 gives [1,2,3,4]. Case 5: the boundary between positions 2 and 3 is closed, but 4 and 3 must move to the right half, answer NO. Case 6: swap at 1 gives [1,2,2,3,3].
**Example 2**

```
Input:  t = 1, cases: (a = [5,4,3,2,1], p = [1,2,3,4])
Output: YES
```

Every adjacent swap is allowed, so bubble sort can fully sort the array.

## Constraints

- `1 <= t <= 100`
- `1 <= m < n <= 100`
- `1 <= a_i <= 100`
- `1 <= p_i < n`
- `All p_i are distinct`

## Hints

<details><summary>Hint 1</summary>

An allowed position links its two neighboring indices into the same group.

</details>

<details><summary>Hint 2</summary>

A run of consecutive allowed positions chains indices together into one larger group.

</details>

<details><summary>Hint 3</summary>

Any ordering of values is reachable within a single connected group, so sort each group directly and compare to a fully sorted array.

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
    // Group indices using the allowed positions, sort each group, compare to fully sorted.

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
        // Group indices using the allowed positions, sort each group, compare to fully sorted.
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
    # Group indices using the allowed positions, sort each group, compare to fully sorted.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Group indices using the allowed positions, sort each group, compare to fully sorted.

```

## Sample test cases

**Test 1**

Input:

```
6
3 2
3 2 1
1 2
4 2
4 1 2 3
3 2
5 1
1 2 3 4 5
1
4 2
2 1 4 3
1 3
4 2
4 3 2 1
1 3
5 2
2 1 2 3 3
1 4
```

Expected output:

```
YES
NO
YES
YES
NO
YES
```

