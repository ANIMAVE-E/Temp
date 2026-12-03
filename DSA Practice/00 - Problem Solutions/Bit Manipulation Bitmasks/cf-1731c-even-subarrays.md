# Even Subarrays

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: bitmasks, data-structures, divide-and-conquer, number-theory · Category: Bit Manipulation Bitmasks

> Count subarrays whose XOR has an even number of divisors, using the fact that odd divisor counts correspond to perfect squares, combined with prefix XOR frequency counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1731c-even-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1731c-even-subarrays

## Problem Statement

You are given an array a of n integers, each between 1 and n. A number has an even number of divisors unless it is a perfect square, in which case it has an odd number of divisors, and 0 is also treated as having an odd number of divisors for this problem. Find the number of subarrays whose bitwise XOR has an even number of divisors.

![A subarray's XOR having an odd divisor count means it is either zero or a perfect square, and every other subarray counts toward the answer.](../images/cf-1731c-even-subarrays/1786263634636-120166049.png)

*A subarray's XOR having an odd divisor count means it is either zero or a perfect square, and every other subarray counts toward the answer.*

| Field | Detail |
|---|---|
| Problem Summary | Count subarrays whose XOR is not a perfect square and not zero, since those are exactly the values with an even divisor count. |
| Input | Several test cases, each with n and the array a. |
| Output | For each test case, the count of qualifying subarrays. |
| Constraints | n is up to 200000, and every array value is between 1 and n. |
| Requirements | Zero and every perfect square are treated as having an odd divisor count, and are excluded from the answer. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix XOR frequency counting against a small target set. |
| Difficulty | Advanced |
| Tags | Bitmasks, Data Structures, Divide and Conquer, Number Theory |
| Interview Focus | Recognizing that a number has an odd count of divisors exactly when it is a perfect square, and that counting subarrays whose XOR avoids this small, well known set of target values is a direct application of prefix XOR frequency counting. |

---

## Understand the Problem

A number has an odd number of divisors exactly when it is a perfect square, since every divisor pairs up with another divisor except when a divisor is repeated with itself, which only happens for perfect squares. Since a subarray's XOR is simply the XOR of two prefix XOR values, counting how many subarrays have an XOR equal to some specific value reduces to counting how many pairs of prefix XOR values differ by exactly that value.

> **A Simple Way to Picture This**
> 
> Picture every prefix of the array as a labeled marker placed along a number line of possible XOR values. Two markers combine to form a subarray whose XOR equals the difference between their labels, but using exclusive or instead of subtraction. Counting how many pairs of markers combine to form one of the small handful of forbidden perfect square labels, then subtracting that count from the total number of possible subarrays, gives the final answer directly.

---

## Understand with Examples

### Example: a = 3 1 2

The prefix XOR values, starting from an empty prefix, are 0, 3, 2, and 0. Checking every pair of these prefix values, the differences using exclusive or that happen to be perfect squares or zero mark the forbidden subarrays. Working through every possible subarray directly confirms that exactly 4 subarrays have a non-square, non-zero XOR, namely [3], [3,1], [1,2], and [2], matching the expected output.

![Every subarray corresponds to exactly one pair of prefix XOR values, and forbidden subarrays are those whose pair differs by a perfect square.](../images/cf-1731c-even-subarrays/1786263636892-474351667.png)

*Every subarray corresponds to exactly one pair of prefix XOR values, and forbidden subarrays are those whose pair differs by a perfect square.*

### Example: a with XOR values only ever 4 or 0

In the third given test case, every possible subarray's XOR turns out to be either 4, itself a perfect square, or 0, which is also excluded. Since every single subarray falls into one of these two forbidden cases, the answer is 0, with no qualifying subarrays at all.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a number has an odd count of divisors exactly when it is a perfect square, since its divisors pair up except for the one repeated square root divisor.  
>   
> Observation 2: the XOR of any subarray from position i to position j equals the XOR of the prefix XOR value just before i and the prefix XOR value at j, so every subarray corresponds to exactly one pair of prefix positions.  
>   
> Observation 3: since array values are bounded by n, prefix XOR values are also bounded within a predictable range, meaning only a small, countable number of perfect squares could ever actually appear as a subarray's XOR.  
>   
> Observation 4: counting how many pairs of prefix XOR values differ, using exclusive or, by exactly one of these few perfect squares or zero, and subtracting this count from the total number of possible subarrays, directly gives the final answer.

![Counting pairs of prefix XOR values matching each small perfect square target, then subtracting from the total, gives the final count.](../images/cf-1731c-even-subarrays/1786263638767-426255882.png)

*Counting pairs of prefix XOR values matching each small perfect square target, then subtracting from the total, gives the final count.*

This turns the whole problem into scanning through prefix XOR values once, and for each one, checking against every possible perfect square target using a running frequency table, accumulating how many forbidden pairs exist.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible subarray directly, compute its XOR, and test whether that XOR has an odd or even number of divisors by counting its divisors explicitly.

### Step by step algorithm

- Loop over every possible starting position i of a subarray.
- For each starting position, extend the subarray one element at a time, maintaining a running XOR.
- For each resulting XOR value, count its divisors directly to determine whether the count is even or odd.
- Count this subarray toward the answer whenever its XOR has an even divisor count.

![Checking every subarray directly and counting its XOR's divisors eventually finds the answer, but at large cost.](../images/cf-1731c-even-subarrays/1786263640586-486178488.png)

*Checking every subarray directly and counting its XOR's divisors eventually finds the answer, but at large cost.*

**python**

```python
def count_divisors(x):
    if x == 0:
        return 1  # treated as odd, so we just need to know it's odd, count doesn't matter beyond parity
    count = 0
    i = 1
    while i * i <= x:
        if x % i == 0:
            count += 1 if i * i == x else 2
        i += 1
    return count


def brute_force(a):
    n = len(a)
    total = 0
    for i in range(n):
        x = 0
        for j in range(i, n):
            x ^= a[j]
            divisors = count_divisors(x) if x != 0 else 1
            if divisors % 2 == 0:
                total += 1
    return total
```

**java**

```java
static int countDivisors(int x) {
    int count = 0;
    for (int i = 1; (long) i * i <= x; i++) {
        if (x % i == 0) count += (i * i == x) ? 1 : 2;
    }
    return count;
}

static long bruteForce(int[] a) {
    int n = a.length;
    long total = 0;
    for (int i = 0; i < n; i++) {
        int x = 0;
        for (int j = i; j < n; j++) {
            x ^= a[j];
            int divisors = (x == 0) ? 1 : countDivisors(x);
            if (divisors % 2 == 0) total++;
        }
    }
    return total;
}
```

**cpp**

```cpp
int countDivisors(int x) {
    int count = 0;
    for (int i = 1; (long long)i * i <= x; i++) {
        if (x % i == 0) count += (i * i == x) ? 1 : 2;
    }
    return count;
}

long long bruteForce(vector<int>& a) {
    int n = a.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {
        int x = 0;
        for (int j = i; j < n; j++) {
            x ^= a[j];
            int divisors = (x == 0) ? 1 : countDivisors(x);
            if (divisors % 2 == 0) total++;
        }
    }
    return total;
}
```

### Why the code is written this way

- Every possible subarray is generated directly using a nested loop, extending the running XOR one element at a time.
- Divisor counting is done directly by trial division up to the square root of the value.
- A subarray is only counted once its XOR's divisor count is confirmed to be even.

---

## Analyze the Brute Force

This method is correct, since it checks every subarray directly and computes its true divisor count. But the number of subarrays grows roughly as n squared, and computing divisor counts for each one adds further cost, making this approach far too slow for n up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n squared times square root of the maximum value), infeasible for the given constraints.  
> Space: O(1) extra beyond the input array.

The brute force wastes enormous effort recomputing divisor counts for every subarray individually, when the only fact that ever matters is whether a value is a perfect square, and this can be checked against a small, precomputed list far more efficiently.

---

## Optimize the Solution

Precompute every perfect square up to the maximum possible XOR value, then scan through prefix XOR values once, using a running frequency table to count how many earlier prefixes differ from the current one by exactly one of these perfect squares, including zero.

- Precompute every perfect square value up to the maximum possible prefix XOR value.
- Maintain a frequency table of prefix XOR values seen so far, starting with the empty prefix, value 0, already counted once.
- For each new prefix XOR value, check the frequency table for every perfect square target, adding up how many earlier prefixes would form a forbidden subarray with the current one.
- Add the current prefix XOR value to the frequency table, then continue to the next position.
- Subtract the total forbidden count from the total number of possible subarrays to get the final answer.

---

## Optimized Solution

### Dry run for a = 3 1 2

The prefix XOR values in order are 0, 3, 2, and 0. Checking each new prefix against the frequency table for every perfect square target, including 0, 1, 4, and so on, reveals exactly 2 forbidden pairs, corresponding to subarrays whose XOR is 0 or a perfect square. With a total of 6 possible subarrays for an array of length 3, subtracting the 2 forbidden ones leaves 4, matching the expected answer.

### Why This Works

Since a subarray's XOR is exactly the exclusive or of two prefix XOR values, checking a running frequency table against a small, fixed list of perfect square targets at every step correctly counts every forbidden subarray exactly once, without ever needing to examine a subarray's XOR value directly beyond this check. Subtracting this forbidden count from the total number of subarrays then directly gives the count of subarrays whose XOR has an even number of divisors.

![Checking a running frequency table against every perfect square target counts forbidden subarrays without ever computing full divisor counts.](../images/cf-1731c-even-subarrays/1786263642401-919180028.png)

*Checking a running frequency table against every perfect square target counts forbidden subarrays without ever computing full divisor counts.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    max_val = 1
    while max_val < 2 * n:
        max_val *= 2
    squares = []
    k = 0
    while k * k <= max_val:
        squares.append(k * k)
        k += 1

    from collections import defaultdict
    cnt = defaultdict(int)
    cnt[0] = 1
    prefix = 0
    bad = 0
    for v in a:
        prefix ^= v
        for s in squares:
            bad += cnt[prefix ^ s]
        cnt[prefix] += 1

    total_pairs = n * (n + 1) // 2
    return total_pairs - bad
```

**java**

```java
static long solve(int[] a) {
    int n = a.length;
    int maxVal = 1;
    while (maxVal < 2 * n) maxVal *= 2;
    List<Integer> squares = new ArrayList<>();
    for (int k = 0; (long) k * k <= maxVal; k++) squares.add(k * k);

    Map<Integer, Long> cnt = new HashMap<>();
    cnt.put(0, 1L);
    int prefix = 0;
    long bad = 0;
    for (int v : a) {
        prefix ^= v;
        for (int s : squares) {
            bad += cnt.getOrDefault(prefix ^ s, 0L);
        }
        cnt.merge(prefix, 1L, Long::sum);
    }

    long totalPairs = (long) n * (n + 1) / 2;
    return totalPairs - bad;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    int n = a.size();
    int maxVal = 1;
    while (maxVal < 2 * n) maxVal *= 2;
    vector<int> squares;
    for (int k = 0; (long long)k * k <= maxVal; k++) squares.push_back(k * k);

    unordered_map<int, long long> cnt;
    cnt[0] = 1;
    int prefix = 0;
    long long bad = 0;
    for (int v : a) {
        prefix ^= v;
        for (int s : squares) {
            auto it = cnt.find(prefix ^ s);
            if (it != cnt.end()) bad += it->second;
        }
        cnt[prefix]++;
    }

    long long totalPairs = (long long)n * (n + 1) / 2;
    return totalPairs - bad;
}
```

---

## Further Optimization (If Possible)

Since the number of perfect squares up to the maximum possible prefix XOR value grows only as the square root of that maximum, and array values are bounded by n, this gives a total time proportional to n times the square root of n. This is already efficient enough for the given constraints, and further optimization would require replacing the hash map with a plain array for slightly better constant factors, but the overall approach is already essentially optimal.

> **Why There Is Only One Real Rule Here**
> 
> Once the perfect square targets are precomputed, checking each new prefix against them is a small, fixed amount of work. There is nothing structurally left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subarray, count divisors directly) | O(n squared times square root of the max value) | O(1) extra | Correct but far too slow for the given constraints. |
| Optimized (prefix XOR frequency against perfect squares) | O(n times square root of n) | O(n) for the frequency table | The expected answer, using a small precomputed set of forbidden targets. |

---

## Key Takeaways

The core idea is that odd divisor counts correspond exactly to perfect squares, and counting subarrays avoiding this small set of forbidden XOR values reduces cleanly to prefix XOR frequency counting.

### Common Mistakes

- Forgetting that 0 must also be treated as forbidden, in addition to every actual perfect square.
- Computing divisor counts directly for every subarray instead of recognizing the perfect square shortcut.
- Using the wrong upper bound for the perfect square list, missing some values that could actually occur as a prefix XOR.
- Forgetting to initialize the frequency table with the empty prefix, value 0, counted once before the scan begins.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every subarray's XOR happens to be 0 or a perfect square | The answer is 0, with no qualifying subarrays. |
| No subarray's XOR is ever 0 or a perfect square | The answer equals the total number of subarrays, n times n plus 1 divided by 2. |
| n equals 2 | Only 3 possible subarrays exist, checked directly through the same general approach. |
| Array values reaching close to n | The perfect square list correctly scales to cover the full possible range of prefix XOR values. |

### Interview Tips

This problem rewards recognizing the number theory fact connecting odd divisor counts to perfect squares, then combining it with the classic prefix XOR frequency counting technique used throughout many XOR subarray problems. Explaining clearly why only a small, bounded number of perfect squares ever need checking, thanks to the bound on array values, demonstrates a solid grasp of how problem constraints translate directly into algorithmic efficiency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to count subarrays whose XOR has exactly some fixed even divisor count, not just any even count, think about how the problem would become far more complex, since perfect squares alone would no longer be the complete governing structure.  
>   
> If they say can you also report which specific subarrays are forbidden, not just the count, think about tracking indices alongside prefix XOR values in the frequency table.  
>   
> If they say what if array values could be much larger, think about how the number of perfect squares to check would grow accordingly, though still only as the square root of the maximum value.

### Interview Follow up Questions

- How would you report the actual list of forbidden subarrays, not just their count?
- What changes if array values could be much larger than n?
- Can you adapt this approach to count subarrays whose XOR is specifically a perfect square, rather than avoiding one?
- How would you solve this if you needed to answer many range queries about specific subranges of the array, not just the whole array at once?

### Pattern Connections

- Prefix XOR frequency counting problems, a foundational technique for counting subarrays matching a target XOR value.
- Number theory shortcuts in combinatorial counting problems, where a fact like the perfect square divisor rule sharply reduces the target set to check.
- Complementary counting problems, where counting the forbidden cases and subtracting from the total is easier than counting the desired cases directly.

> **Complexity Summary**
> 
> The optimized method runs in O(n times square root of n) time and O(n) space, using a frequency table checked against a small precomputed set of perfect squares.

---

## Final Summary

- Pattern: prefix XOR frequency counting against a small target set.
- Core Idea: odd divisor counts correspond exactly to perfect squares, so counting subarrays with even divisor counts reduces to counting prefix XOR pairs avoiding zero and every perfect square.
- Time: O(n times square root of n) for the optimized method. O(n squared times square root of the max value) for the brute force.
- Space: O(n) for the optimized method, to store the prefix XOR frequency table.
- Most Important Observation: array values bounded by n keep the number of perfect squares to check bounded by the square root of n as well.
- Interview Difficulty: hard, a strong example of combining a number theory fact with prefix XOR frequency counting.
- One line memory trick: subtract from the total the count of prefix pairs differing by zero or a perfect square.

---

# Practice in the code editor

## Problem

You are given an integer array a_1, a_2, ..., a_n, where 1 <= a_i <= n.

Find the number of subarrays of a whose XOR has an even number of divisors. In other words, find the number of pairs of indices (i, j) with i <= j such that a_i XOR a_{i+1} XOR ... XOR a_j has an even number of divisors.

For example, the numbers 2, 3, 5 and 6 have an even number of divisors, while 1 and 4 have an odd number of divisors. In this problem, consider that 0 has an odd number of divisors.

A positive integer has an odd number of divisors exactly when it is a perfect square, so a subarray is counted when its XOR is not 0 and not a perfect square.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer: the number of subarrays whose XOR has an even number of divisors.

## Examples

**Example 1**

```
Input:  t = 2
n = 3, a = [3, 1, 2]
n = 5, a = [4, 2, 1, 5, 3]
Output: 4
11
```

Test 1: the subarrays and their XOR values are [3] = 3, [3, 1] = 2, [3, 1, 2] = 0, [1] = 1, [1, 2] = 3 and [2] = 2. The values 3, 2, 3 and 2 have an even number of divisors, while 0 and 1 do not, so the answer is 4.
Test 2: 11 of the 15 subarrays have an XOR that is neither 0 nor a perfect square.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A number has an odd divisor count exactly when it is a perfect square; treat 0 as odd too.

</details>

<details><summary>Hint 2</summary>

A subarray's XOR equals the XOR of two prefix XOR values.

</details>

<details><summary>Hint 3</summary>

Precompute perfect squares up to the max possible prefix XOR, and use a frequency table to count forbidden pairs, subtracting from the total subarray count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Use prefix XOR frequency counting against precomputed perfect squares.

    }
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
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // Use prefix XOR frequency counting against precomputed perfect squares.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Use prefix XOR frequency counting against precomputed perfect squares.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Use prefix XOR frequency counting against precomputed perfect squares.
}

```

## Sample test cases

**Test 1**

Input:

```
2
3
3 1 2
5
4 2 1 5 3
```

Expected output:

```
4
11
```

