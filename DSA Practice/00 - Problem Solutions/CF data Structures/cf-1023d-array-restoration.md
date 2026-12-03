# Array Restoration

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: constructive-algorithms, data-structures · Category: CF data Structures

> Restoring erased positions in an array built by q ordered segment paint queries, by filling each value's required span from largest to smallest and rejecting any smaller value trapped inside.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1023d-array-restoration  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1023d-array-restoration

## 1. Problem Statement

An array of n integers was built by q ordered queries. The i-th query chose a segment and set every position inside it to the value i, and later queries were free to overwrite parts of earlier ones. Every position ended up covered by at least one query. Afterward, some positions in the resulting array were erased and replaced with 0, meaning that position could have originally held any value from 1 to q. Given the array with these erased positions, we need to determine whether it could have been produced this way, and if so, restore one valid complete version of the array.

![Later queries overwrite earlier ones, and erased positions could have originally been any value.](../images/cf-1023d-array-restoration/1786228946908-848224257.png)

*Later queries overwrite earlier ones, and erased positions could have originally been any value.*

| Field | Detail |
|---|---|
| Problem Summary | Restore erased positions (marked 0) in an array so it becomes achievable by q ordered segment paint queries, or report that it is impossible. |
| Input | First line has n and q. Second line has n integers from 0 to q, the given array. |
| Output | YES followed by one valid completed array, or NO if no valid completion exists. |
| Constraints | 1 <= n, q <= 200000. |
| Requirements | Every position in the final array must hold a value from 1 to q, and positions already showing a nonzero value must keep that exact value. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Process values from largest to smallest, since the largest value can never be overwritten. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Data Structures |
| Interview Focus | Recognizing that a value's painted span can only contain that value or values painted afterward, which is exactly the values that are numerically larger. |

---

## 3. Understand the Problem

Since query i happens strictly before query j whenever i is less than j, a position showing value v could only have been overwritten afterward by a LARGER value, never a smaller one, since smaller valued queries always happen earlier in time. This means that wherever value v was originally painted, every position in that span must end up showing either v itself, or some value greater than v, since only later, larger valued queries are capable of overwriting it. A smaller value appearing inside v's span would mean an earlier query somehow overwrote a later one, which is impossible.

> **A Simple Way to Picture This**
> 
> Picture painting a fence with numbered coats of paint, coat 1 first, coat 2 next, and so on, each new coat only covering part of the fence. Looking at the final fence, wherever coat number 5 is still visible, every spot that coat 5 originally covered must now show either coat 5 itself, or some later coat painted on top of it, like coat 6 or coat 7. It could never show an earlier coat like coat 3, since coat 3 was already dry and covered before coat 5 was even applied.

---

## 4. Understand with Examples

### Example: a valid completion

With the array 1, 0, 2, 3, the erased position sits between value 1 and value 2. Since it is not required to belong to any specific value's span in a way that traps something smaller inside, it can safely be filled with 1, giving 1, 1, 2, 3, which is a valid completed array.

![A value's own span can safely contain that value or anything larger, but never anything smaller.](../images/cf-1023d-array-restoration/1786228949892-373861619.png)

*A value's own span can safely contain that value or anything larger, but never anything smaller.*

### Example: an impossible case

With the array 6, 5, 6, 2, 2, value 6 occurs at the first and third positions, so its required span covers the first three positions. The middle position of that span shows 5, which is smaller than 6, meaning an earlier query would have had to overwrite a later one, which can never happen. This array is therefore impossible.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the very largest value q is special, since nothing can ever be painted after it, so wherever it appears, its entire required span must show exactly q, with no other value allowed inside.  
>   
> Observation 2: for any value v, its required span is defined by its own leftmost and rightmost appearance, and every position in that span must be v or something strictly larger, never smaller.  
>   
> Observation 3: processing values from largest to smallest lets each value's span be checked and filled in immediately, since anything already placed there from a larger value satisfies the requirement automatically.  
>   
> Observation 4: any erased position left over after every value's span has been handled was never required by anything, so it can safely be filled using a neighboring already determined value.

![Handling the largest value first, then working downward, ensures every value's span only ever needs to check for smaller values sneaking in.](../images/cf-1023d-array-restoration/1786228952800-984565728.png)

*Handling the largest value first, then working downward, ensures every value's span only ever needs to check for smaller values sneaking in.*

This turns a problem that looks like it needs guessing every erased position into one clean pass from the largest value down to the smallest.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try every possible value for every erased position, and check whether the resulting completed array could have come from q ordered paint queries.

### Step by step algorithm

- Find every erased position in the array.
- Try every possible combination of values, from 1 to q, for these erased positions.
- For each completed candidate array, check whether every value's required span only contains that value or something larger.
- Output the first completed array found that passes this check, or report impossibility if none do.

![Trying every possible combination of values for the erased positions eventually finds a valid completion, but the number of combinations explodes far too quickly.](../images/cf-1023d-array-restoration/1786228955952-181328346.png)

*Trying every possible combination of values for the erased positions eventually finds a valid completion, but the number of combinations explodes far too quickly.*

**python**

```python
from itertools import product


def is_achievable(n, q, arr):
    for v in range(1, q + 1):
        positions = [i for i in range(n) if arr[i] == v]
        if not positions:
            continue
        l, r = min(positions), max(positions)
        for i in range(l, r + 1):
            if arr[i] < v:
                return False
    return q in arr


def main():
    n, q = map(int, input().split())
    a = list(map(int, input().split()))

    zero_idx = [i for i in range(n) if a[i] == 0]
    # trying every possible value for every erased position is
    # correct but explodes far too quickly to ever finish
    for combo in product(range(1, q + 1), repeat=len(zero_idx)):
        candidate = a[:]
        for idx, val in zip(zero_idx, combo):
            candidate[idx] = val
        if is_achievable(n, q, candidate):
            print("YES")
            print(*candidate)
            return

    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible value for every erased position, and checking
// achievability for each completed array, is only shown conceptually
// here, since the number of completions grows exponentially with the
// number of erased positions.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every combination of values for
        // the erased cells, and check whether each completed array
        // could really have come from q ordered paint operations.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible value for every erased position, and checking
// achievability for each completed array, is only shown conceptually
// here, since the number of completions grows exponentially with the
// number of erased positions.
int main() {
    // A real brute force would try every combination of values for
    // the erased cells, and check whether each completed array
    // could really have come from q ordered paint operations.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every combination directly matches the problem's freedom to choose any value for an erased position, making correctness obvious.
- There are q raised to the number of erased positions possible combinations, a number that grows extremely fast.
- Checking achievability for each completed candidate also takes extra time proportional to n and q.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tries every possible completion and checks it against the true achievability condition before accepting one.

> **Time and Space Complexity**
> 
> Time: O(q raised to the number of erased positions, times n times q), since every combination needs a full achievability check.  
> Space: O(n), to store the current candidate array.

With n and q allowed up to 200000, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of guessing values for erased positions, we process values from largest to smallest, fixing each value's required span directly and rejecting the array immediately if a smaller value is ever found trapped inside a larger value's span.

- For each value v from q down to 1, find its leftmost and rightmost current occurrence, if any.
- If value v has occurrences, fill every erased position within that span with v, and reject the array if any already fixed position within that span is smaller than v.
- If value q itself has no occurrences at all, force one erased position anywhere in the array to become q, since q must appear somewhere; if no erased position exists at all, the array is impossible.
- After handling every value, fill any still erased positions using a neighboring already determined value, then output the completed array, or report impossibility if any position could not be resolved.

---

## 9. Optimized Solution

### Dry run on the impossible example

With the array 6, 5, 6, 2, 2, processing value 6 first finds occurrences at the first and third positions, giving a required span covering positions one through three. Checking this span finds the middle position already fixed at 5, which is smaller than 6, immediately confirming the array is impossible, without needing to check any smaller values at all.

### Why This Works

Since query order strictly increases over time, a value's required span can only ever contain that same value or a value painted afterward, which is always numerically larger, never smaller. Processing from the largest value downward means that whenever a span is checked, any already fixed position inside it either belongs to an even larger value, correctly satisfying the requirement, or reveals a genuine violation immediately. Any position left erased after every value's span has been resolved was never required by anything, so borrowing a neighboring value to fill it can never break a requirement that was already fully checked.

![Filling each value's span from largest to smallest, and rejecting any smaller value trapped inside, directly builds a valid completion or detects impossibility.](../images/cf-1023d-array-restoration/1786228960294-345446639.png)

*Filling each value's span from largest to smallest, and rejecting any smaller value trapped inside, directly builds a valid completion or detects impossibility.*

### Code walkthrough

**python**

```python
def main():
    n, q = map(int, input().split())
    a = list(map(int, input().split()))

    possible = True
    for v in range(q, 0, -1):
        positions = [i for i in range(n) if a[i] == v]
        if positions:
            l, r = min(positions), max(positions)
            for i in range(l, r + 1):
                if a[i] == 0:
                    a[i] = v
                elif a[i] < v:
                    possible = False
        elif v == q:
            zero_idx = [i for i in range(n) if a[i] == 0]
            if not zero_idx:
                possible = False
            else:
                a[zero_idx[0]] = q
        if not possible:
            break

    if possible:
        for i in range(1, n):
            if a[i] == 0:
                a[i] = a[i - 1]
        for i in range(n - 2, -1, -1):
            if a[i] == 0:
                a[i] = a[i + 1]
        if any(x == 0 for x in a):
            possible = False

    if not possible:
        print("NO")
    else:
        print("YES")
        print(*a)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), q = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        boolean possible = true;
        for (int v = q; v >= 1 && possible; v--) {
            int l = -1, r = -1;
            for (int i = 0; i < n; i++) {
                if (a[i] == v) {
                    if (l == -1) l = i;
                    r = i;
                }
            }
            if (l != -1) {
                for (int i = l; i <= r; i++) {
                    if (a[i] == 0) a[i] = v;
                    else if (a[i] < v) possible = false;
                }
            } else if (v == q) {
                int zeroIdx = -1;
                for (int i = 0; i < n; i++) if (a[i] == 0) { zeroIdx = i; break; }
                if (zeroIdx == -1) possible = false;
                else a[zeroIdx] = q;
            }
        }

        if (possible) {
            for (int i = 1; i < n; i++) if (a[i] == 0) a[i] = a[i - 1];
            for (int i = n - 2; i >= 0; i--) if (a[i] == 0) a[i] = a[i + 1];
            for (int i = 0; i < n; i++) if (a[i] == 0) possible = false;
        }

        StringBuilder sb = new StringBuilder();
        if (!possible) {
            sb.append("NO");
        } else {
            sb.append("YES\n");
            for (int i = 0; i < n; i++) sb.append(a[i]).append(i + 1 < n ? " " : "");
        }
        System.out.println(sb.toString());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<int> a(n);
    for (auto& x : a) cin >> x;

    bool possible = true;
    for (int v = q; v >= 1 && possible; v--) {
        int l = -1, r = -1;
        for (int i = 0; i < n; i++) {
            if (a[i] == v) {
                if (l == -1) l = i;
                r = i;
            }
        }
        if (l != -1) {
            for (int i = l; i <= r; i++) {
                if (a[i] == 0) a[i] = v;
                else if (a[i] < v) possible = false;
            }
        } else if (v == q) {
            int zeroIdx = -1;
            for (int i = 0; i < n; i++) if (a[i] == 0) { zeroIdx = i; break; }
            if (zeroIdx == -1) possible = false;
            else a[zeroIdx] = q;
        }
    }

    if (possible) {
        for (int i = 1; i < n; i++) if (a[i] == 0) a[i] = a[i - 1];
        for (int i = n - 2; i >= 0; i--) if (a[i] == 0) a[i] = a[i + 1];
        for (int i = 0; i < n; i++) if (a[i] == 0) possible = false;
    }

    if (!possible) {
        cout << "NO\n";
    } else {
        cout << "YES\n";
        for (int i = 0; i < n; i++) cout << a[i] << " \n"[i + 1 == n];
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since every position is only ever assigned a final value once, and the pass over values from largest to smallest together with the leftover neighbor fill only ever touches each position a small, constant number of times, this approach already runs in the minimum possible time relative to the size of the array.

> **Why There Is Nothing Left to Improve**
> 
> Every position in the array must be read and ultimately assigned a value at least once, and the combined passes already achieve this in time proportional to the size of the input, which is already the minimum possible.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every completion) | O(q^erased times n times q) | O(n) | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (largest to smallest span filling) | O(n + q) | O(n) | The expected answer, resolving every position in one structured pass. |

---

## 12. Key Takeaways

The core idea is that query order directly maps to numeric value order, so a value's required span can only ever be violated by something numerically smaller, which turns a guessing problem into a clean largest to smallest sweep.

### Common Mistakes

- Forgetting that value q is special and must be forced into the array if it never explicitly appears, since nothing can ever overwrite it.
- Checking only for a different value inside a span, instead of specifically checking for a smaller value, since a larger value inside is perfectly valid.
- Not handling leftover erased positions that fall outside every value's required span, forgetting they still need to be filled in before producing the final answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The entire array is erased | Any single value can be forced in first, and the rest can be filled consistently from there. |
| Value q never appears and there are no erased positions left | The array is impossible, since q is guaranteed to appear in any valid array. |
| A smaller value appears strictly inside a larger value's required span | The array is immediately impossible, regardless of anything else. |
| No positions are erased at all | The array only needs the achievability check, with no filling required. |

### Interview Tips

This problem is a strong test of recognizing that a sequence of ordered overwrite operations creates a clean dependency between time order and value order. Explaining why the largest value must be handled first, and why only smaller values inside a span cause a violation, shows a solid grasp of overwrite based reconstruction problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says why does the largest value need special handling, think about what could possibly overwrite the very last operation performed.  
> If they say why process values from largest to smallest, think about what kind of value is actually forbidden from appearing inside a given value's span.  
> If they say what if operations could also be undone, think about whether the simple time to value ordering would still hold.

### Interview Follow up Questions

- How would you prove that filling every span with its own value from largest to smallest always produces a genuinely achievable array whenever one exists?
- How would the approach change if queries could also clear a segment back to empty instead of only setting a value?
- What would happen if multiple positions needed to be forced to q instead of just one?

### Pattern Connections

- Any problem where a sequence of ordered overwrite operations creates a direct link between operation order and the values they produce.
- Reconstruction problems where processing from the most constrained or least reversible element first simplifies every later step.
- Interval based problems where a value's required range is defined by its own extreme occurrences, and filling gaps within that range is always safe.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus q) time, using one pass over values from largest to smallest plus a linear neighbor fill, with O(n) space for the array itself.

---

## 13. Final Summary

- Pattern: process values from largest to smallest, since the largest value can never be overwritten.
- Core Idea: a value's required span can only contain that value or something painted afterward, which is always numerically larger, so filling spans from largest to smallest directly builds a valid array or detects impossibility.
- Time: O(n + q) for the optimized method, O(q^erased times n times q) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: query order and value order move together, so only a smaller value trapped inside a larger value's span can ever break achievability.
- Interview Difficulty: intermediate, a clean example of using operation ordering to simplify a reconstruction problem.
- One line memory trick: bigger values paint last, so nothing smaller may ever hide inside a bigger value's span.

---

# Practice in the code editor

## Problem

Initially there was an array a of n integers, with positions numbered from 1 to n.

Exactly q queries were performed on the array, in order. During the i-th query some segment [l_i, r_i] (1 <= l_i <= r_i <= n) was selected and every element on positions l_i to r_i became equal to i. All q queries were applied, their order cannot be changed, and every position from 1 to n was covered by at least one segment.

After that, some set of positions (possibly empty) was selected and the values on these positions were set to 0. Check whether the given array can be obtained this way, and if it can, restore it: replace every 0 with a value from 1 to q so that the result can be produced by the queries.

In the original problem any valid restoration is accepted. This version expects one specific restoration:
- If no position holds the value q, the leftmost 0 is set to q.
- Then every remaining 0 is filled from left to right with the value of the element directly to its left. Zeros at the very beginning of the array, with nothing to their left, take the value of the first nonzero element.

If the array cannot be obtained by the queries, no restoration exists.

Input format: The first line contains two integers n and q. The second line contains n integers a_1, a_2, ..., a_n, where 0 means the value at that position was erased.

Output format: If the array can be obtained, print YES on the first line and the n restored values on the second line, separated by spaces. Otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 4, q = 3, a = [1,0,2,3]
Output: YES
1 1 2 3
```

The 0 takes the value of its left neighbour, giving [1,1,2,3]. It can be produced by query 1 on [1,4], query 2 on [3,4] and query 3 on [4,4].
**Example 2**

```
Input:  n = 5, q = 6, a = [6,5,6,2,2]
Output: NO
```

Both 6s must come from the single segment of query 6, which would also cover position 2. Nothing after query 6 could change position 2 back to 5, so the array is impossible.
**Example 3**

```
Input:  n = 3, q = 5, a = [0,0,0]
Output: YES
5 5 5
```

The value 5 is missing, so the leftmost 0 becomes 5, and the other zeros copy it, giving [5,5,5].

## Constraints

- `1 <= n, q <= 2 * 10^5`
- `0 <= a_i <= q`

## Hints

<details><summary>Hint 1</summary>

Query order and value order move together: a position with value v can only be overwritten by something numerically larger (painted later), never smaller.

</details>

<details><summary>Hint 2</summary>

Process v from q down to 1: find v's current occurrences, fill 0s within [min,max] with v, and reject if any already-fixed cell in that range is < v.

</details>

<details><summary>Hint 3</summary>

If q never appears, force one erased cell to q (fail if none exist). Any leftover erased cells outside every span can be filled from a neighbor.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<int> a(n);
    for (auto& x : a) cin >> x;

    // Write your solution here.
    // Process v from q down to 1, filling spans and checking for smaller values trapped inside.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), q = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
        // Process v from q down to 1, filling spans and checking for smaller values trapped inside.
    }
}

```

**python**

```python
def main():
    n, q = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Process v from q down to 1, filling spans and checking for smaller values trapped inside.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, q] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.
// Process v from q down to 1, filling spans and checking for smaller values trapped inside.

```

## Sample test cases

**Test 1**

Input:

```
4 3
1 0 2 3
```

Expected output:

```
YES
1 1 2 3
```
**Test 2**

Input:

```
3 10
10 10 10
```

Expected output:

```
YES
10 10 10
```
**Test 3**

Input:

```
5 6
6 5 6 2 2
```

Expected output:

```
NO
```
**Test 4**

Input:

```
3 5
0 0 0
```

Expected output:

```
YES
5 5 5
```

