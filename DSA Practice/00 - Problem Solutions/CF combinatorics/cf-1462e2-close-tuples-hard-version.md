# Close Tuples (Hard Version)

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: combinatorics, two-pointers, sorting · Category: CF combinatorics

> Counting m-element tuples whose max and min differ by at most k, using sorting, a sliding window, and combinatorics.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1462e2-close-tuples-hard-version  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1462e2-close-tuples-hard-version

## 1. Problem Statement

We are given a sequence a of length n, with values from 1 to n, possibly containing duplicates. We need to count tuples of m indices, kept in increasing order, such that the difference between the maximum and minimum values among the chosen elements is at most k. Since this count can be very large, we print it modulo one billion and seven.

![We are counting groups of m chosen elements whose largest and smallest values differ by at most k.](../images/cf-1462e2-close-tuples-hard-version/1786228890000-102956172.png)

*We are counting groups of m chosen elements whose largest and smallest values differ by at most k.*

| Field | Detail |
|---|---|
| Problem Summary | Count tuples of m indices where the maximum and minimum chosen values differ by at most k, modulo one billion and seven. |
| Input | An integer t for the number of test cases, then for each test case three integers n, m, and k, followed by n integers. |
| Output | For each test case, print the number of valid tuples, modulo one billion and seven. |
| Constraints | n is up to 200000, m is up to 100, k is up to n, and the sum of n across test cases is at most 200000. |
| Requirements | The tuple is defined by a set of m distinct indices, order among the chosen indices does not create separate tuples, only the set matters. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sorting combined with a sliding window and combinatorial counting. |
| Difficulty | Advanced |
| Tags | Combinatorics, Two Pointers, Sorting |
| Interview Focus | Recognizing that after sorting, fixing each element as the maximum of its tuple and counting valid choices for the rest avoids any double counting. |

---

## 3. Understand the Problem

Once the array is sorted, every valid tuple corresponds to some contiguous stretch of sorted values, since choosing any m values whose maximum minus minimum is at most k means every value in between, once sorted, also falls within that same range. This means we can process the sorted array from left to right, and for each position, treat it as the largest value chosen in its tuple, counting how many earlier values still fall within k of it, and choosing the remaining m minus 1 elements from among them. Every valid tuple gets counted exactly once this way, specifically when we reach the position of its own maximum value in the sorted order.

> **A Simple Way to Picture This**
> 
> Picture the sorted values lined up on a ruler. For each value, look backward to see how far you can go before the values start slipping more than k away. Treating the current value as the tallest one in your group, count how many ways you can pick the rest of your group from that nearby stretch behind it.

---

## 4. Understand with Examples

### Example: sorted values 1, 2, 3, 4, m = 3, k = 2

Treating value 3 as the maximum of its tuple, the values within k of it going backward are 1 and 2, giving 2 eligible elements to choose 2 more from, which is exactly 1 way. Treating value 4 as the maximum, the values within k of it are 2 and 3, again giving 2 eligible elements and 1 way. Values 1 and 2 cannot serve as a maximum here, since not enough eligible elements exist behind them. Summing these gives a total of 2, matching the expected output.

![Treating each sorted value as the maximum of its own tuple, and counting eligible choices behind it, covers every valid tuple exactly once.](../images/cf-1462e2-close-tuples-hard-version/1786228897367-80884897.png)

*Treating each sorted value as the maximum of its own tuple, and counting eligible choices behind it, covers every valid tuple exactly once.*

### Example: sorted values 1, 1, 1, 1, m = 2, k = 1

Since every value is identical, every earlier value is always within k of the current one. Treating the second value as the maximum gives 1 eligible element behind it, one way. Treating the third gives 2 eligible elements, two ways. Treating the fourth gives 3 eligible elements, three ways. Summing gives 0 plus 1 plus 2 plus 3, which is 6, matching the expected output of all six possible pairs.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Sorting the array first means every valid tuple corresponds to a contiguous stretch of sorted values, since the entire stretch between the minimum and maximum chosen values also falls within the required range.  
>   
> Observation 2: Treating each sorted position as the maximum of its own tuple avoids double counting, since every tuple has exactly one specific position that serves as its maximum in sorted order.  
>   
> Observation 3: For each position, a sliding window technique can quickly find how many earlier values remain within k of it, shrinking the window's left edge as needed while moving the right edge forward.  
>   
> Observation 4: Once the eligible window size is known, choosing the remaining m minus 1 elements from it is a direct combination count.

![A sliding window finds the eligible range behind each position, and a combination count finishes each tuple.](../images/cf-1462e2-close-tuples-hard-version/1786228909523-74467266.png)

*A sliding window finds the eligible range behind each position, and a combination count finishes each tuple.*

This means the whole problem reduces to one sort, one sliding window pass, and a combination lookup at every step.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible combination of m indices directly, checking the maximum minus minimum condition for each one.

### Step by step algorithm

- Generate every possible combination of m elements from the array.
- Compute the maximum and minimum value within each combination.
- Check whether their difference is at most k.
- Count every combination that satisfies this condition.

![Trying every possible combination of m indices directly grows far too quickly for larger n and m.](../images/cf-1462e2-close-tuples-hard-version/1786228920498-941151485.png)

*Trying every possible combination of m indices directly grows far too quickly for larger n and m.*

**python**

```python
import itertools

MOD = 10**9 + 7


def solve_small(n, m, k, a):
    count = 0
    for combo in itertools.combinations(a, m):
        if max(combo) - min(combo) <= k:
            count += 1
    return count % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, m, k = map(int, input().split())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, m, k, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every combination of m indices directly is only shown
// conceptually here, since it does not scale for n up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every combination of m indices
        // and check whether the max minus min is at most k.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every combination of m indices directly is only shown
// conceptually here, since it does not scale for n up to 200000.
int main() {
    // A real brute force would try every combination of m indices
    // and check whether the max minus min is at most k.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every combination directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- The number of combinations grows extremely quickly with both n and m, making this approach infeasible almost immediately.
- This cannot handle n up to 200000 at all, since the number of combinations would be astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible combination and checks the range condition directly.

> **Time and Space Complexity**
> 
> Time: O(n choose m), since every combination of m elements is checked directly.  
> Space: O(m), for storing each candidate combination.

With n up to 200000 and m up to 100, the number of combinations is unimaginably large, making this approach entirely impractical.

---

## 8. Optimize the Solution

Instead of checking every combination, we sort the array once, then use a sliding window to quickly find, for every position treated as the maximum of its tuple, how many eligible earlier values exist, and use a combination formula to count the ways to complete the tuple.

- Sort the array so that every valid tuple corresponds to a contiguous stretch of values.
- Use a sliding window with two pointers, moving the right edge forward one position at a time, and shrinking the left edge whenever the range exceeds k.
- At each position, treat it as the maximum of its tuple, and compute how many eligible values sit before it within the current window.
- Add the combination count of choosing m minus 1 elements from this eligible group to the running total.

---

## 9. Optimized Solution

### Dry run for sorted values 1, 2, 3, 4, m = 3, k = 2

Starting with the left pointer at the first value, processing each right position in turn: at value 1, no eligible elements exist yet. At value 2, one eligible element exists but not enough for a full tuple. At value 3, the window shrinks to exclude nothing, since 3 minus 1 is 2, still within k, giving 2 eligible elements, and choosing 2 of them for the remaining slots gives 1 way. At value 4, the window shrinks to exclude value 1, since 4 minus 1 exceeds k, leaving 2 eligible elements, again giving 1 way. Summing these gives 2, matching the expected output.

### Why This Works

Since sorting guarantees every valid tuple corresponds to a contiguous stretch, and treating each position as the tuple's maximum assigns every tuple to exactly one position, counting eligible earlier elements with a sliding window and applying a direct combination formula correctly tallies every valid tuple exactly once, without any double counting or missed cases.

![A sliding window combined with a combination count at each step correctly tallies every valid tuple in a single pass.](../images/cf-1462e2-close-tuples-hard-version/1786228926621-235883445.png)

*A sliding window combined with a combination count at each step correctly tallies every valid tuple in a single pass.*

### Code walkthrough

**python**

```python
MOD = 10**9 + 7


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    max_n = 200001
    fact = [1] * (max_n + 1)
    for i in range(1, max_n + 1):
        fact[i] = fact[i - 1] * i % MOD
    inv_fact = [1] * (max_n + 1)
    inv_fact[max_n] = pow(fact[max_n], MOD - 2, MOD)
    for i in range(max_n, 0, -1):
        inv_fact[i - 1] = inv_fact[i] * i % MOD

    def comb(n_, r_):
        if r_ < 0 or r_ > n_:
            return 0
        return fact[n_] * inv_fact[r_] % MOD * inv_fact[n_ - r_] % MOD

    for _ in range(t):
        n = int(data[idx]); m = int(data[idx + 1]); k = int(data[idx + 2]); idx += 3
        a = sorted(map(int, data[idx:idx + n])); idx += n

        total = 0
        left = 0
        for right in range(n):
            while a[right] - a[left] > k:
                left += 1
            count_before = right - left  # how many eligible elements sit before 'right'
            total = (total + comb(count_before, m - 1)) % MOD

        out.append(str(total))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    static long power(long base, long exp, long mod) {
        long result = 1;
        base %= mod;
        while (exp > 0) {
            if ((exp & 1) == 1) result = result * base % mod;
            base = base * base % mod;
            exp >>= 1;
        }
        return result;
    }

    public static void main(String[] args) {
        int maxN = 200001;
        long[] fact = new long[maxN + 1];
        fact[0] = 1;
        for (int i = 1; i <= maxN; i++) fact[i] = fact[i - 1] * i % MOD;
        long[] invFact = new long[maxN + 1];
        invFact[maxN] = power(fact[maxN], MOD - 2, MOD);
        for (int i = maxN; i >= 1; i--) invFact[i - 1] = invFact[i] * i % MOD;

        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt(), m = sc.nextInt(), k = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            Arrays.sort(a);

            long total = 0;
            int left = 0;
            for (int right = 0; right < n; right++) {
                while (a[right] - a[left] > k) left++;
                int countBefore = right - left;
                if (countBefore >= m - 1) {
                    long comb = fact[countBefore] * invFact[m - 1] % MOD * invFact[countBefore - (m - 1)] % MOD;
                    total = (total + comb) % MOD;
                }
            }

            sb.append(total).append('\n');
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
const int MAXN = 200001;
long long fact[MAXN + 1], invFact[MAXN + 1];

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

long long comb(int n, int r) {
    if (r < 0 || r > n) return 0;
    return fact[n] * invFact[r] % MOD * invFact[n - r] % MOD;
}

int main() {
    fact[0] = 1;
    for (int i = 1; i <= MAXN; i++) fact[i] = fact[i - 1] * i % MOD;
    invFact[MAXN] = power(fact[MAXN], MOD - 2, MOD);
    for (int i = MAXN; i >= 1; i--) invFact[i - 1] = invFact[i] * i % MOD;

    int t;
    cin >> t;
    string out;

    while (t--) {
        int n, m, k;
        cin >> n >> m >> k;
        vector<int> a(n);
        for (auto& v : a) cin >> v;
        sort(a.begin(), a.end());

        long long total = 0;
        int left = 0;
        for (int right = 0; right < n; right++) {
            while (a[right] - a[left] > k) left++;
            int countBefore = right - left;
            total = (total + comb(countBefore, m - 1)) % MOD;
        }

        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each element with a sliding window whose pointers only ever move forward, giving a total of O(n) window operations, plus a single sort and a constant time combination lookup per position, which is already close to the minimum work needed. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every element must be examined at least once to determine its eligible window, and the sliding window technique already achieves this with pointers that only ever move forward, never backward.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every combination directly) | O(n choose m) | O(m) | Completely infeasible for n up to 200000 and m up to 100. |
| Optimized (sorting with a sliding window and combinations) | O(n log n) | O(n) | The expected answer, using sorting, a sliding window, and precomputed combinations. |

---

## 12. Key Takeaways

The core idea is sorting first so every valid tuple becomes a contiguous stretch, then assigning each tuple to exactly one position, its maximum, and counting completions with a sliding window and combinations.

### Common Mistakes

- Forgetting to sort the array first, without which the sliding window technique does not correctly identify contiguous eligible ranges.
- Miscounting the eligible window size, off by one errors when computing how many elements sit strictly before the current position.
- Not precomputing factorials and modular inverses efficiently, instead recomputing combinations from scratch, which would be too slow given the constraints.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| m equals 1 | Every single element trivially forms a valid tuple by itself, since its own maximum and minimum are identical. |
| k is very large, covering the entire value range | The sliding window never needs to shrink, and the answer becomes the full combination count of n choose m. |
| Every value in the array is identical | Every window includes every earlier value, maximizing the combination counts at each step. |
| m is close to n | Very few positions have enough eligible elements behind them to contribute anything to the total. |

### Interview Tips

This problem rewards recognizing that sorting transforms an abstract range condition into a concrete contiguous window, and that assigning each valid group to its own maximum avoids any double counting. Explaining the sliding window's monotonic pointer movement clearly demonstrates a solid grasp of the technique's efficiency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every combination, think about how sorting turns the range condition into something about contiguous stretches of values.  
> If they say why does treating each position as the maximum avoid double counting, think about how every group of values has exactly one largest value once sorted.  
> If they say how do you count the completions quickly, think about why a direct combination formula, backed by precomputed factorials, is the natural tool here.

### Interview Follow up Questions

- How would the solution change if the condition were on the sum of the tuple instead of the range between its maximum and minimum?
- How would you count tuples where the range is required to be exactly k, rather than at most k?
- Can you adapt this sliding window and combination approach to answer queries about different values of m efficiently?

### Pattern Connections

- Any problem where sorting transforms an abstract grouping condition into a concrete contiguous range, enabling a sliding window approach.
- Combinatorial counting problems where fixing one element's role, like being the maximum, avoids double counting across all valid groups.
- Two pointer and sliding window problems in general, where both pointers only ever move forward, keeping the total work linear.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting, using O(n) space for the precomputed factorial tables.

---

## 13. Final Summary

- Pattern: sorting combined with a sliding window and combinatorial counting.
- Core Idea: sort the array, treat each position as the maximum of its own tuple, and count completions using a sliding window and a combination formula.
- Time: O(n log n) for the optimized method. O(n choose m) for the brute force method.
- Space: O(n) for the optimized method, O(m) for the brute force method.
- Most Important Observation: sorting turns the range condition into a contiguous stretch, and assigning each tuple to its unique maximum avoids double counting entirely.
- Interview Difficulty: advanced, a strong example of combining sorting, sliding windows, and combinatorics.
- One line memory trick: sort first, slide a window behind each value, and count the completions with a combination.

---

# Practice in the code editor

## Problem

This is the hard version of the problem. The only difference between the easy and hard versions is the constraints on k and m. In this version you also need to output the answer modulo 10^9 + 7.

You are given a sequence a of length n consisting of integers from 1 to n. The sequence may contain duplicates (some elements can be equal).

Find the number of tuples of m elements such that the maximum number in the tuple differs from the minimum by no more than k. Formally, find the number of tuples of m indices i_1 < i_2 < ... < i_m such that max(a_{i_1}, a_{i_2}, ..., a_{i_m}) - min(a_{i_1}, a_{i_2}, ..., a_{i_m}) <= k.

For example, if n = 4, m = 3, k = 2 and a = [1, 2, 4, 3], there are two such triples: (i = 1, j = 2, z = 4) and (i = 2, j = 3, z = 4). If n = 4, m = 2, k = 1 and a = [1, 1, 1, 1], all six possible pairs are suitable.

Tuples are counted by their indices, so equal values at different positions give different tuples. As the result can be very large, print it modulo 10^9 + 7.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, m and k, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the number of suitable tuples modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  t = 2, cases: (n = 4, m = 3, k = 2, a = [1,2,4,3]), (n = 4, m = 2, k = 1, a = [1,1,1,1])
Output: 2
6
```

Case 1: the triples of indices (1,2,4) with values 1, 2, 3 and (2,3,4) with values 2, 4, 3 have max minus min equal to 2. The triples (1,2,3) and (1,3,4) contain 1 and 4, a difference of 3, so they do not count. Answer 2. Case 2: every pair has difference 0, and there are 6 pairs.

## Constraints

- `1 <= t <= 2 * 10^5`
- `1 <= n <= 2 * 10^5`
- `1 <= m <= 100`
- `1 <= k <= n`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Sort the array first, so every valid tuple becomes a contiguous stretch of sorted values.

</details>

<details><summary>Hint 2</summary>

Use a sliding window (two pointers) to find, for each position, how many earlier values are still within k.

</details>

<details><summary>Hint 3</summary>

Treat each position as the maximum of its own tuple, and add C(eligible_count, m-1) to the answer, using precomputed factorials mod 1000000007.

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
    // Sort, sliding window for eligible count, sum C(count, m-1) mod 1000000007.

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
        // Sort, sliding window for eligible count, sum C(count, m-1) mod 1000000007.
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
    # Sort, sliding window for eligible count, sum C(count, m-1) mod 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Sort, sliding window for eligible count, sum C(count, m-1) mod 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
2
4 3 2
1 2 4 3
4 2 1
1 1 1 1
```

Expected output:

```
2
6
```

