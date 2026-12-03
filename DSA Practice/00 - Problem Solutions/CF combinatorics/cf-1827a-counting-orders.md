# Counting Orders

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: combinatorics, greedy, binary-search · Category: CF combinatorics

> Counting reorderings of an array so that every position strictly exceeds a matching second array, using sorted greedy counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1827a-counting-orders  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1827a-counting-orders

## 1. Problem Statement

We are given two arrays a and b, each of length n, where every value in a is distinct. We want to reorder the elements of a so that at every position i, the value from a is strictly greater than the value from b at that same position. We need to count how many different reorderings of a achieve this, printed modulo one billion and seven.

![We want to count how many ways to reorder a so that every position beats the matching value in b.](../images/cf-1827a-counting-orders/1786228662210-748308921.png)

*We want to count how many ways to reorder a so that every position beats the matching value in b.*

| Field | Detail |
|---|---|
| Problem Summary | Count the reorderings of array a so that every position's value strictly exceeds the matching position's value in array b. |
| Input | An integer t for the number of test cases, then for each test case an integer n, followed by n distinct integers for a, then n integers for b. |
| Output | For each test case, print the number of valid reorderings, modulo one billion and seven. |
| Constraints | n is up to 200000, values are up to one billion, and the sum of n across test cases is at most 200000. |
| Requirements | Every value in a is distinct, but b may contain repeated values. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy counting from the hardest constraint first, using sorted order. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Greedy, Binary Search |
| Interview Focus | Recognizing that satisfying the largest, most restrictive b value first, and counting remaining choices at each step, correctly counts every valid assignment without overcounting. |

---

## 3. Understand the Problem

Think about matching values from a to values from b one at a time, starting with the largest value in b, since that is the hardest one to satisfy, it needs the biggest values from a to beat it. At each step, count how many values in a are large enough to beat the current b value, then subtract however many of those large values have already been used for a previous, even larger, b value. This remaining count tells us exactly how many valid choices exist for the current b value, and multiplying these counts together across every step in this order gives the total number of valid full assignments.

> **A Simple Way to Picture This**
> 
> Picture matching runners to hurdles, tallest hurdles first. For the tallest hurdle, count how many runners are tall enough to clear it. For the next tallest hurdle, count how many are tall enough, but some of the tallest runners have already been assigned to the first hurdle, so only the remaining ones are still available. Multiplying the number of choices at each hurdle gives the total number of ways to assign every runner successfully.

---

## 4. Understand with Examples

### Example: a = 9 6 8 4 5 2, b = 4 1 5 6 3 1

Sorting a gives 2, 4, 5, 6, 8, 9, and sorting b from largest to smallest gives 6, 5, 4, 3, 1, 1. For b equal to 6, two values in a beat it, namely 8 and 9, giving 2 choices. For b equal to 5, three values beat it, but one has already been used, leaving 2 choices. Continuing this way through every b value and multiplying the choices together gives a total of 32, matching the expected output.

![Matching the largest b values first, and tracking how many valid a values remain, gives the correct count at every step.](../images/cf-1827a-counting-orders/1786228666009-563588413.png)

*Matching the largest b values first, and tracking how many valid a values remain, gives the correct count at every step.*

### Example: a = 4 3 2, b = 3 4 9

Sorting b from largest to smallest starts with 9. No value in a is greater than 9, so there are zero valid choices for this b value right away, making the entire answer 0, since it is impossible to satisfy every position.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Processing b values from largest to smallest ensures we always satisfy the hardest constraint first, before any of the large values in a get used up on easier constraints.  
>   
> Observation 2: At each step, the number of values in a that beat the current b value can be found quickly if a is sorted, using a direct count or binary search.  
>   
> Observation 3: Subtracting how many large values have already been assigned in previous steps gives the true number of remaining valid choices for the current step.  
>   
> Observation 4: Multiplying the number of valid choices at every step together gives the total number of valid complete assignments, since each step's choice is independent of exactly which specific values were chosen before, only how many remain matters.

![Processing the largest b values first and multiplying the shrinking pool of valid choices gives the total count.](../images/cf-1827a-counting-orders/1786228668650-306211139.png)

*Processing the largest b values first and multiplying the shrinking pool of valid choices gives the total count.*

This means the whole problem reduces to sorting both arrays, then a single pass multiplying together the number of valid remaining choices at each step.

---

## 6. Brute Force Solution

A much slower way to think about this is to generate every possible reordering of a directly, and check for each one whether every position satisfies the required strict inequality against b.

### Step by step algorithm

- Generate every possible permutation of the array a.
- For each permutation, check every position to see if the value from a is strictly greater than the matching value from b.
- Count how many permutations satisfy this condition at every single position.
- Report the total count, modulo one billion and seven.

![Trying every possible reordering of a directly grows factorially and is far too slow.](../images/cf-1827a-counting-orders/1786228670726-718814936.png)

*Trying every possible reordering of a directly grows factorially and is far too slow.*

**python**

```python
import itertools

MOD = 10**9 + 7


def solve_small(n, a, b):
    count = 0
    for perm in itertools.permutations(a):
        if all(perm[i] > b[i] for i in range(n)):
            count += 1
    return count % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        b = list(map(int, input().split()))
        out.append(str(solve_small(n, a, b)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every permutation of a and checking every position directly
// is only shown conceptually here, since it does not scale.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every ordering of a and check
        // whether every position satisfies a[i] > b[i]. See the
        // optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every permutation of a and checking every position directly
// is only shown conceptually here, since it does not scale.
int main() {
    // A real brute force would try every ordering of a and check
    // whether every position satisfies a[i] > b[i]. See the
    // optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every permutation directly matches the problem's definition, making correctness easy to verify on tiny inputs.
- The number of permutations grows factorially with n, making this hopeless for anything beyond a handful of elements.
- This approach cannot handle n up to 200000 at all, since the number of permutations would be unimaginably large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible reordering and counts exactly the ones that satisfy every position.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), since every permutation requires checking all n positions.  
> Space: O(n), to store the current permutation being checked.

With n up to 200000, this approach is completely infeasible, since the factorial growth makes even modest values of n impossible to handle.

---

## 8. Optimize the Solution

Instead of generating permutations, we sort both arrays and process b values from largest to smallest, counting at each step how many values in a are still available to beat the current b value, then multiplying these counts together.

- Sort array a in ascending order, so counting how many values beat a given threshold can be done quickly.
- Sort array b in descending order, so the hardest constraints are handled first.
- For each b value in this order, count how many values in a exceed it, and subtract how many have already been assigned to previous, larger b values.
- Multiply this remaining count into a running answer, stopping immediately with an answer of zero if any step has no valid choices left.

---

## 9. Optimized Solution

### Dry run for a = 9 6 8 4 5 2, b = 4 1 5 6 3 1

Sorted a is 2, 4, 5, 6, 8, 9, and sorted b descending is 6, 5, 4, 3, 1, 1. For b equal to 6, two values beat it, giving 2 available choices. For b equal to 5, three values beat it, minus the one already used, giving 2 available choices. Continuing through every remaining b value in the same way and multiplying every step's available count together gives a final answer of 32, matching the expected output.

### Why This Works

Since the hardest to satisfy constraints are handled first, whichever values in a get used for them are guaranteed to also satisfy every easier, smaller constraint later. Counting the remaining valid choices at each step, after removing those already assigned, correctly accounts for every valid full assignment exactly once, since choices at different steps never conflict once assigned in this largest first order.

![Sorting both arrays and processing the largest constraints first turns permutation counting into a simple multiplicative pass.](../images/cf-1827a-counting-orders/1786228673354-438384072.png)

*Sorting both arrays and processing the largest constraints first turns permutation counting into a simple multiplicative pass.*

### Code walkthrough

**python**

```python
import bisect

MOD = 10**9 + 7


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); idx += 1
        a = list(map(int, data[idx:idx + n])); idx += n
        b = list(map(int, data[idx:idx + n])); idx += n

        a.sort()
        b.sort(reverse=True)

        ans = 1
        for i, bv in enumerate(b):
            # count of a values strictly greater than bv
            cnt = n - bisect.bisect_right(a, bv)
            available = cnt - i
            if available <= 0:
                ans = 0
                break
            ans = (ans * available) % MOD

        out.append(str(ans))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        final long MOD = 1_000_000_007L;
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            Integer[] b = new Integer[n];
            for (int i = 0; i < n; i++) b[i] = sc.nextInt();

            Arrays.sort(a);
            Arrays.sort(b, Collections.reverseOrder());

            long ans = 1;
            for (int i = 0; i < n; i++) {
                int bv = b[i];
                // first index where a[idx] > bv, using binary search
                int lo = 0, hi = n;
                while (lo < hi) {
                    int mid = (lo + hi) / 2;
                    if (a[mid] > bv) hi = mid;
                    else lo = mid + 1;
                }
                long cnt = n - lo;
                long available = cnt - i;
                if (available <= 0) {
                    ans = 0;
                    break;
                }
                ans = (ans * available) % MOD;
            }

            sb.append(ans).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        vector<long long> a(n), b(n);
        for (auto &v : a) cin >> v;
        for (auto &v : b) cin >> v;

        sort(a.begin(), a.end());
        sort(b.rbegin(), b.rend());

        long long ans = 1;
        for (int i = 0; i < n; i++) {
            long long cnt = n - (upper_bound(a.begin(), a.end(), b[i]) - a.begin());
            long long available = cnt - i;
            if (available <= 0) {
                ans = 0;
                break;
            }
            ans = (ans * available) % MOD;
        }

        out += to_string(ans) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already sorts both arrays once and processes each b value with a single binary search, which is already close to the fastest possible way to solve this problem. There is no meaningful algorithmic work left to remove, since counting how many values exceed a threshold fundamentally requires some form of sorted lookup.

> **Why There Is Nothing Left to Improve**
> 
> Sorting is required to efficiently count how many values exceed a given threshold, and the optimized method already performs exactly one sort per array and one lookup per b value, which is the minimum necessary work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every permutation of a) | O(n factorial times n) | O(n) | Completely infeasible beyond the tiniest arrays. |
| Optimized (sorted greedy counting with binary search) | O(n log n) | O(n) | The expected answer, sorting both arrays and multiplying shrinking available counts. |

---

## 12. Key Takeaways

The core idea is processing the hardest constraints first, in sorted order, and multiplying together the number of remaining valid choices at each step to count every valid assignment without overcounting.

### Common Mistakes

- Processing b values from smallest to largest instead of largest to smallest, which can incorrectly use up small values in a that were needed for later, harder constraints.
- Forgetting to subtract the number of already assigned values when computing the remaining available count at each step.
- Not stopping immediately once a step has zero available choices, which can lead to unnecessary extra computation or incorrect handling of the zero case.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | The answer is 1 if the single value in a exceeds the single value in b, otherwise 0. |
| Every value in b exceeds every value in a | The very first, largest b value has zero available choices, making the answer 0 immediately. |
| b contains many repeated values | Since a has distinct values, repeated b values are handled naturally by the shrinking available count at each step. |
| Values in a are only just barely larger than the corresponding b values | The strict inequality must still hold, equal values do not count as satisfying the condition. |

### Interview Tips

This problem tests whether a candidate can turn a permutation counting question into a straightforward greedy multiplication by processing constraints in the right order. Explaining clearly why the largest, hardest constraints must be handled first, before any values get used up, shows strong combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid generating permutations, think about which constraints are hardest to satisfy, and whether handling those first simplifies counting.  
> If they say what if the inequality were not strict, think about how the available count calculation would need to change to include equal values.  
> If they say what if a could also contain duplicate values, think about how the counting would need to more carefully track which specific duplicates have been used.

### Interview Follow up Questions

- How would the solution change if the inequality needed to be greater than or equal to, instead of strictly greater than?
- How would you count the number of valid reorderings if array a were also allowed to contain duplicate values?
- Can you produce one actual valid reordering, not just the count, using a similar greedy approach?

### Pattern Connections

- Any assignment counting problem where processing the most restrictive requirement first, and multiplying shrinking available counts, correctly counts every valid assignment.
- Greedy matching problems where sorting both sides and pairing from the extremes inward is provably optimal or exhaustive.
- Binary search counting problems, where quickly finding how many sorted elements exceed a threshold is a key repeated subroutine.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting and binary search lookups, using O(n) space for the sorted arrays.

---

## 13. Final Summary

- Pattern: greedy counting from the hardest constraint first, using sorted order and binary search.
- Core Idea: process b values from largest to smallest, counting and multiplying the shrinking number of available a values that still beat each one.
- Time: O(n log n) for the optimized method. O(n factorial times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: satisfying the largest, hardest constraints first guarantees every easier constraint is automatically satisfiable afterward.
- Interview Difficulty: intermediate, a clean example of greedy ordering turning permutation counting into simple multiplication.
- One line memory trick: hardest constraint first, count what still beats it, multiply the shrinking pool together.

---

# Practice in the code editor

## Problem

You are given two arrays a and b, each consisting of n integers. All elements of a are pairwise distinct.

Find the number of ways to reorder a such that a_i > b_i for all 1 <= i <= n, modulo 10^9 + 7.

Two ways of reordering are considered different if the resulting arrays are different. Since the elements of a are distinct, this is the same as counting the permutations of a that place, at every position i, an element strictly greater than b_i. The array b is not reordered. If no valid reordering exists, the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines. The first line contains an integer n, the length of the arrays. The second line contains n distinct integers a_1, a_2, ..., a_n. The third line contains n integers b_1, b_2, ..., b_n.

Output format: For each test case print one line with a single integer: the number of valid reorderings of a, modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 2, a = [5, 10], b = [1, 2]
Output: 2
```

Both elements of a are larger than both elements of b, so both orders [5, 10] and [10, 5] are valid. The answer is 2.
**Example 2**

```
Input:  t = 5
n = 6, a = [9, 6, 8, 4, 5, 2], b = [4, 1, 5, 6, 3, 1]
n = 3, a = [4, 3, 2], b = [3, 4, 9]
n = 1, a = [2], b = [1]
n = 3, a = [2, 3, 4], b = [1, 3, 3]
n = 12, a = [2, 3, 7, 10, 23, 28, 29, 50, 69, 135, 420, 1000], b = [1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144]
Output: 32
0
1
0
13824
```

Test 1: there are 32 valid reorderings.
Test 2: b_3 = 9 is larger than every element of a, so no reordering works and the answer is 0.
Test 3: the single element 2 is greater than 1, so there is exactly 1 way.
Test 4: positions 2 and 3 both need an element greater than 3, but only 4 qualifies, so the answer is 0.
Test 5: there are 13824 valid reorderings.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`
- `All a_i are pairwise distinct`
- `1 <= b_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Sort a ascending and b descending, then process b from largest to smallest.

</details>

<details><summary>Hint 2</summary>

For each b value, count how many a values exceed it using binary search.

</details>

<details><summary>Hint 3</summary>

Subtract how many have already been used for previous, larger b values, and multiply the remaining count into the running answer.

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
    // Sort a ascending, b descending, multiply shrinking available counts mod 1000000007.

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
        // Sort a ascending, b descending, multiply shrinking available counts mod 1000000007.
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
    # Sort a ascending, b descending, multiply shrinking available counts mod 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Sort a ascending, b descending, multiply shrinking available counts mod 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
5
6
9 6 8 4 5 2
4 1 5 6 3 1
3
4 3 2
3 4 9
1
2
1
3
2 3 4
1 3 3
12
2 3 7 10 23 28 29 50 69 135 420 1000
1 1 2 3 5 8 13 21 34 55 89 144
```

Expected output:

```
32
0
1
0
13824
```

