# Don't Blame Me

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: combinatorics, bit-manipulation, inclusion-exclusion · Category: CF combinatorics

> Counting subsequences whose bitwise AND has exactly k set bits, using bitmask counting and a superset sum inversion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1829h-dont-blame-me  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1829h-dont-blame-me

## 1. Problem Statement

We are given an array a of n positive integers, each at most 63. We need to count how many non-empty subsequences have a bitwise AND, computed across every chosen element, with exactly k set bits in its binary representation. The answer is printed modulo one billion and seven.

![We want to count subsequences whose combined bitwise AND has exactly k bits turned on.](../images/cf-1829h-dont-blame-me/1786228733773-339446968.png)

*We want to count subsequences whose combined bitwise AND has exactly k bits turned on.*

| Field | Detail |
|---|---|
| Problem Summary | Count non-empty subsequences whose bitwise AND has exactly k set bits. |
| Input | An integer t for the number of test cases, then for each test case two integers n and k, followed by n integers. |
| Output | For each test case, print the count of valid subsequences, modulo one billion and seven. |
| Constraints | n is up to 200000, k is between 0 and 6, each array value is between 0 and 63, and the sum of n across test cases is at most 200000. |
| Requirements | Since values are at most 63, every value fits within 6 bits. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask counting with a superset sum inversion. |
| Difficulty | Advanced |
| Tags | Combinatorics, Bit Manipulation, Inclusion-Exclusion |
| Interview Focus | Recognizing that since values fit in only 6 bits, counting subsequences by mask relationships, rather than tracking actual AND values combinatorially, makes the problem tractable. |

---

## 3. Understand the Problem

Since every value is at most 63, it fits within 6 bits, meaning there are only 64 possible bitmasks to consider in total. For any mask, the elements that contain every one of that mask's bits are exactly the elements that could possibly contribute to an AND result containing that mask. Counting these elements, and using powers of two, gives the number of non-empty subsequences whose AND result contains at least that mask's bits, though it may contain more. To find subsequences whose AND is exactly a given mask, no more and no less, we need to subtract away the counts belonging to strictly larger masks, a standard inclusion-exclusion technique often called a superset sum inversion.

> **A Simple Way to Picture This**
> 
> Picture 64 labeled boxes, one for every possible combination of up to 6 bits. First, count how many subsequences have an AND result that is at least as full as each box's label, meaning it includes those bits and possibly more. Then, carefully subtract away the counts that actually belong to fuller boxes, leaving behind exactly the subsequences whose AND result matches each box's label precisely.

---

## 4. Understand with Examples

### Example: values 5, 5, 7, 4, 2, k = 1

Since values are small, we consider every one of the 64 possible masks. For each mask, we count how many array values contain all of its bits, convert that into a count of subsequences whose AND includes at least those bits, then subtract away the contributions belonging to larger masks to isolate subsequences whose AND is exactly that mask. Summing the exact counts for every mask with exactly 1 set bit gives the expected output of 10.

![Every possible mask is checked, converted into at-least counts, then refined into exact counts before summing those with k bits.](../images/cf-1829h-dont-blame-me/1786228739083-449423426.png)

*Every possible mask is checked, converted into at-least counts, then refined into exact counts before summing those with k bits.*

### Example: values 0, 2, 0, 2, repeated, k = 0

With only the values 0 and 2 present, many subsequences that include at least one 0 will have an AND result of exactly 0, which has 0 set bits. Careful counting across every relevant mask correctly totals these cases, along with any other subsequences whose AND also happens to be exactly 0, giving the expected output of 4032.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Since every value fits within 6 bits, there are only 64 possible masks to consider, making a per mask approach entirely feasible.  
>   
> Observation 2: For any mask, the elements containing all of its bits are exactly the elements eligible to form a subsequence whose AND includes at least that mask.  
>   
> Observation 3: The number of non-empty subsequences using only those eligible elements is 2 to the power of how many eligible elements exist, minus 1, giving an at least count for that mask.  
>   
> Observation 4: Subtracting the at least counts of every strictly larger mask from a given mask's own at least count isolates exactly the subsequences whose AND equals that mask precisely, a standard inclusion-exclusion step performed efficiently bit by bit.

![At least counts per mask, refined by subtracting larger masks, give exact counts, which are then summed for masks with k bits.](../images/cf-1829h-dont-blame-me/1786228743781-848665198.png)

*At least counts per mask, refined by subtracting larger masks, give exact counts, which are then summed for masks with k bits.*

This means the whole problem reduces to a small, fixed size loop over 64 masks, backed by a standard bitmask inclusion-exclusion technique.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible non-empty subsequence directly, compute its bitwise AND, and count how many set bits that result has.

### Step by step algorithm

- Generate every possible non-empty subset of the array using a bitmask over element indices.
- Compute the bitwise AND of every element included in that subset.
- Count how many set bits the resulting AND value has.
- Count the subset if this matches exactly k.

![Trying every possible subsequence directly grows exponentially and is far too slow for large arrays.](../images/cf-1829h-dont-blame-me/1786228752357-286159629.png)

*Trying every possible subsequence directly grows exponentially and is far too slow for large arrays.*

**python**

```python
MOD = 10**9 + 7


def popcount(x):
    return bin(x).count("1")


def solve_small(n, k, a):
    count = 0
    for mask in range(1, 1 << n):
        val = -1  # all bits set, acts as the AND identity
        for i in range(n):
            if (mask >> i) & 1:
                val = val & a[i] if val != -1 else a[i]
        if popcount(val) == k:
            count += 1
    return count % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, k, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every non-empty subsequence directly is only shown
// conceptually here, since it does not scale to n up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every non-empty subset of the
        // array, compute its bitwise AND, and count its set bits.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every non-empty subsequence directly is only shown
// conceptually here, since it does not scale to n up to 200000.
int main() {
    // A real brute force would try every non-empty subset of the
    // array, compute its bitwise AND, and count its set bits.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subsequence directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- The number of subsequences doubles with every additional element, making this approach infeasible almost immediately.
- This cannot handle n anywhere close to 200000, since the number of subsequences would be astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible subsequence and checks its exact AND value directly.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since every subsequence requires computing its AND across up to n elements.  
> Space: O(1) extra, beyond a running count.

With n up to 200000, this exponential approach is completely impractical, since the number of subsequences vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of examining subsequences directly, we exploit the small value range, only 64 possible masks, computing at least counts per mask, then refining them into exact counts using a bitmask inclusion-exclusion technique, before summing the exact counts for masks with exactly k bits.

- For every one of the 64 possible masks, count how many array values contain all of that mask's bits.
- Convert each count into an at least count, the number of non-empty subsequences whose AND includes at least that mask, using 2 to the power of the count minus 1.
- Refine these at least counts into exact counts by subtracting, for every bit position, the count belonging to the mask with that bit additionally set, processing bit by bit.
- Sum the exact counts for every mask whose number of set bits equals k, giving the final answer.

---

## 9. Optimized Solution

### Dry run for a small mask on values 5, 5, 7, 4, 2

For a mask representing a single specific bit, we count how many of the 5 values contain that bit, convert this into an at least count using a power of two, then subtract away the at least counts of every mask that includes this bit plus additional bits, isolating subsequences whose AND has exactly this one bit and no others. Repeating this for every mask with exactly 1 bit and summing gives the expected output of 10.

### Why This Works

Since every possible AND result is itself one of the 64 possible masks, and the relationship between at least counts and exact counts follows a well understood superset structure, subtracting larger mask counts from smaller ones, processed one bit at a time, correctly isolates the exact count for every mask without ever needing to examine individual subsequences directly.

![Converting at-least counts into exact counts through bitwise inclusion-exclusion answers every mask's true subsequence count.](../images/cf-1829h-dont-blame-me/1786228761730-241203953.png)

*Converting at-least counts into exact counts through bitwise inclusion-exclusion answers every mask's true subsequence count.*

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

    for _ in range(t):
        n = int(data[idx]); k = int(data[idx + 1]); idx += 2
        a = list(map(int, data[idx:idx + n])); idx += n

        # cnt[mask] = how many array values contain every bit of mask
        cnt = [0] * 64
        for mask in range(64):
            c = 0
            for v in a:
                if (v & mask) == mask:
                    c += 1
            cnt[mask] = c

        # f[mask] = number of non-empty subsequences whose AND
        # contains at least every bit of mask (a superset relationship)
        f = [(pow(2, cnt[mask], MOD) - 1) % MOD for mask in range(64)]

        # peel supersets away to isolate subsequences whose AND is
        # exactly this mask, using a standard superset sum inversion
        g = f[:]
        for bit in range(6):
            for mask in range(64):
                if not (mask & (1 << bit)):
                    g[mask] = (g[mask] - g[mask | (1 << bit)]) % MOD

        total = 0
        for mask in range(64):
            if bin(mask).count("1") == k:
                total = (total + g[mask]) % MOD

        out.append(str(total % MOD))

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
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int k = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            long[] cnt = new long[64];
            for (int mask = 0; mask < 64; mask++) {
                long c = 0;
                for (int v : a) {
                    if ((v & mask) == mask) c++;
                }
                cnt[mask] = c;
            }

            long[] g = new long[64];
            for (int mask = 0; mask < 64; mask++) {
                g[mask] = (power(2, cnt[mask], MOD) - 1 + MOD) % MOD;
            }

            for (int bit = 0; bit < 6; bit++) {
                for (int mask = 0; mask < 64; mask++) {
                    if ((mask & (1 << bit)) == 0) {
                        g[mask] = ((g[mask] - g[mask | (1 << bit)]) % MOD + MOD) % MOD;
                    }
                }
            }

            long total = 0;
            for (int mask = 0; mask < 64; mask++) {
                if (Integer.bitCount(mask) == k) total = (total + g[mask]) % MOD;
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

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n, k;
        cin >> n >> k;
        vector<int> a(n);
        for (auto& v : a) cin >> v;

        vector<long long> cnt(64, 0);
        for (int mask = 0; mask < 64; mask++) {
            long long c = 0;
            for (int v : a) {
                if ((v & mask) == mask) c++;
            }
            cnt[mask] = c;
        }

        vector<long long> g(64);
        for (int mask = 0; mask < 64; mask++) {
            g[mask] = (power(2, cnt[mask], MOD) - 1 + MOD) % MOD;
        }

        for (int bit = 0; bit < 6; bit++) {
            for (int mask = 0; mask < 64; mask++) {
                if (!(mask & (1 << bit))) {
                    g[mask] = ((g[mask] - g[mask | (1 << bit)]) % MOD + MOD) % MOD;
                }
            }
        }

        long long total = 0;
        for (int mask = 0; mask < 64; mask++) {
            if (__builtin_popcount(mask) == k) total = (total + g[mask]) % MOD;
        }

        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes the 64 possible masks with a fixed, small amount of work per mask, dominated by counting eligible elements once per mask, giving a total time proportional to n times 64, which is already very fast given the small, fixed bit width. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Since values are guaranteed to fit within 6 bits, the number of masks to consider is fixed at 64 regardless of n, and the optimized method already processes every mask and every array element the minimum necessary number of times.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subsequence directly) | O(2 to the power n times n) | O(1) extra | Completely infeasible for n up to 200000. |
| Optimized (bitmask counting with superset inversion) | O(n times 64) plus O(64 times 6) | O(64) | The expected answer, exploiting the small, fixed value range. |

---

## 12. Key Takeaways

The core idea is recognizing that a small, fixed value range turns an exponential subsequence search into a fixed size loop over masks, backed by a classic bitmask inclusion-exclusion technique.

### Common Mistakes

- Forgetting to convert raw element counts into at least subsequence counts using powers of two minus one, instead of using the raw counts directly.
- Applying the superset sum inversion in the wrong direction, subtracting subsets instead of supersets, which would produce an entirely different, incorrect result.
- Not handling the modulo correctly during subtraction, which can produce negative intermediate values in languages where the modulo operator does not wrap negative numbers automatically.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 0 | Subsequences whose AND is exactly 0, having no set bits at all, are counted, often a very large portion of the total. |
| Every array value is identical | The AND of any subsequence equals that shared value, concentrating almost the entire count into a single mask. |
| k equals 6, the maximum possible | Only subsequences made entirely of the value 63 can ever have an AND with all 6 bits set. |
| Array contains the value 0 | Any subsequence including a 0 always has an AND result of exactly 0, contributing only to the k equals 0 case. |

### Interview Tips

This problem is an excellent test of recognizing when a small, bounded value range should shift the entire approach from thinking about subsequences to thinking about masks. Explaining the at least versus exact count distinction, and why a superset based inclusion-exclusion bridges them, shows strong bitmask reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid enumerating subsequences, think about how many distinct possible AND results actually exist, given the value range.  
> If they say why compute at least counts before exact counts, think about how directly counting exact AND results per subsequence would require examining every subsequence individually.  
> If they say how would the approach change with a wider value range, think about how the fixed 64 mask trick relies entirely on the small, bounded number of bits.

### Interview Follow up Questions

- How would the solution change if values could be much larger, using many more bits?
- How would you adapt this approach to count subsequences based on their bitwise OR instead of their bitwise AND?
- Can you extend this technique to count subsequences whose AND falls within a specific bit count range, rather than an exact value?

### Pattern Connections

- Any problem where a small, bounded value range turns an otherwise exponential subsequence problem into a fixed size mask based one.
- Sum over subsets and supersets problems in general, a classic bitmask dynamic programming and inclusion-exclusion technique.
- Bitwise operation counting problems, where converting between at least and exact counts is a frequently reused building block.

> **Complexity Summary**
> 
> The optimized method runs in O(n times 64) time for the counting step, plus O(64 times 6) for the inclusion-exclusion refinement, using O(64) space for the mask tables.

---

## 13. Final Summary

- Pattern: bitmask counting with a superset sum inversion.
- Core Idea: since values fit in 6 bits, compute at least counts per mask using eligible element counts, then refine them into exact counts through bitwise inclusion-exclusion.
- Time: O(n times 64) plus O(64 times 6) for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(64) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: a small, fixed value range bounds the number of possible AND results, making a per mask approach entirely tractable.
- Interview Difficulty: advanced, a strong example of using a bounded value range to unlock a fixed size bitmask technique.
- One line memory trick: count eligible elements per mask, convert to at-least counts, subtract supersets, sum masks with k bits.

---

# Practice in the code editor

## Problem

You are given an array a consisting of n integers, each between 0 and 63, and an integer k. Count the number of non-empty subsequences of a for which the bitwise AND of the elements in the subsequence has exactly k set bits in its binary representation. The answer may be large, so output it modulo 10^9 + 7.

A subsequence is obtained by deleting some (possibly zero) elements of the array without changing the order of the rest. Subsequences are distinguished by the positions of the chosen elements, so two equal values at different positions give different subsequences. There are 2^n - 1 non-empty subsequences in total.

The number of set bits of a value is the number of ones in its binary representation; for example 5 = 101 in binary has 2 set bits and 0 has 0 set bits.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer: the number of non-empty subsequences whose bitwise AND has exactly k set bits, modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  t = 6
n = 5, k = 1, a = [1, 1, 1, 1, 1]
n = 4, k = 0, a = [0, 1, 2, 3]
n = 5, k = 1, a = [5, 5, 7, 4, 2]
n = 1, k = 2, a = [3]
n = 12, k = 0, a = [0, 2, 0, 2, 0, 2, 0, 2, 0, 2, 0, 2]
n = 10, k = 6, a = [63, 0, 63, 5, 5, 63, 63, 4, 12, 13]
Output: 31
10
10
1
4032
15
```

Test 1: every one of the 2^5 - 1 = 31 non-empty subsequences has AND 1, which has one set bit.
Test 2: the subsequences with AND 0 are the 8 that contain the 0, plus [1, 2] and [1, 2, 3], for a total of 10.
Test 4: the only subsequence is [3], whose AND 3 = 11 in binary has 2 set bits, so the answer is 1.
Test 5: only the 2^6 - 1 = 63 subsequences made purely of 2s have a non-zero AND, so 4095 - 63 = 4032 subsequences have AND 0.
Test 6: an AND with 6 set bits must be 63, so the subsequence uses only the four 63s: 2^4 - 1 = 15.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `0 <= k <= 6`
- `0 <= a_i <= 63`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Since values fit in 6 bits, there are only 64 possible masks to consider.

</details>

<details><summary>Hint 2</summary>

For each mask, count elements containing all of its bits; 2^count - 1 gives subsequences whose AND is a superset of that mask.

</details>

<details><summary>Hint 3</summary>

Use a superset sum inversion (subtract counts of masks with one more bit set, bit by bit) to get exact-match counts, then sum over masks with popcount k.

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
    // For each of 64 masks: count supersets, convert to at-least count, invert to exact count, sum masks with popcount k.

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
        // For each of 64 masks: count supersets, convert to at-least count, invert to exact count, sum masks with popcount k.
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
    # For each of 64 masks: count supersets, convert to at-least count, invert to exact count, sum masks with popcount k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// For each of 64 masks: count supersets, convert to at-least count, invert to exact count, sum masks with popcount k.

```

## Sample test cases

**Test 1**

Input:

```
6
5 1
1 1 1 1 1
4 0
0 1 2 3
5 1
5 5 7 4 2
1 2
3
12 0
0 2 0 2 0 2 0 2 0 2 0 2
10 6
63 0 63 5 5 63 63 4 12 13
```

Expected output:

```
31
10
10
1
4032
15
```

