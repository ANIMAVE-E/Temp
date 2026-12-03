# Rock and Lever

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Count pairs of array elements whose bitwise AND is at least their bitwise XOR, by grouping elements according to their highest set bit position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1420b-rock-and-lever  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1420b-rock-and-lever

## Problem Statement

You are given a positive integer n and an array a of n positive integers. Count the number of pairs of indices i and j, with i less than j, such that the bitwise AND of a at i and a at j is at least as large as the bitwise XOR of a at i and a at j.

![Whether AND beats XOR for a pair of numbers depends entirely on where their highest set bits sit.](../images/cf-1420b-rock-and-lever/1786261498451-666838367.png)

*Whether AND beats XOR for a pair of numbers depends entirely on where their highest set bits sit.*

| Field | Detail |
|---|---|
| Problem Summary | Count pairs of array elements whose bitwise AND is at least as large as their bitwise XOR. |
| Input | Several test cases, each with n and the array a. |
| Output | For each test case, the count of qualifying pairs. |
| Constraints | n is up to 100000, and array values are up to 1000000000. |
| Requirements | Only pairs with i strictly less than j are counted, each pair counted once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Highest set bit grouping. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that the AND versus XOR comparison between two numbers is decided entirely by whether their highest set bits sit at the same position. |

---

## Understand the Problem

Comparing bitwise AND against bitwise XOR for two numbers ultimately comes down to their most significant differing or agreeing bit. If both numbers share the same highest set bit position, that bit contributes to the AND but not the XOR, guaranteeing the AND is larger. If their highest set bits sit at different positions, the larger of those two positions always shows up in the XOR but never in the AND, guaranteeing the XOR is larger instead.

> **A Simple Way to Picture This**
> 
> Picture every number as a tower whose height is determined by its tallest bit. Two towers of exactly the same height, when compared this way, always favor AND, since that shared top floor counts fully for AND but cancels out for XOR. Two towers of different heights always favor XOR instead, since the taller one's extra height only ever shows up in the difference, never in the overlap.

---

## Understand with Examples

### Example: 4 and 7

Written in binary, 4 is 100 and 7 is 111. Both have their highest set bit at the same position, the third bit from the right. The bitwise AND of 4 and 7 is 100, which is 4, while the bitwise XOR is 011, which is 3. Since 4 is at least 3, this pair qualifies, matching the pair identified in the problem's own explanation.

![Sharing the same highest set bit position guarantees the AND result is at least as large as the XOR result.](../images/cf-1420b-rock-and-lever/1786261500834-995272155.png)

*Sharing the same highest set bit position guarantees the AND result is at least as large as the XOR result.*

### Example: 2 and 4

Written in binary, 2 is 10 and 4 is 100. Their highest set bits sit at different positions, the second bit for 2 and the third bit for 4. The bitwise AND of 2 and 4 is 000, which is 0, while the bitwise XOR is 110, which is 6. Since 0 is less than 6, this pair does not qualify.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any two numbers, look at their highest set bit positions, the position of the leftmost 1 in their binary representations.  
>   
> Observation 2: if both numbers share the same highest set bit position, that specific bit is set in both numbers, contributing to the AND, but cancels out to 0 in the XOR since both agree there, guaranteeing AND is at least as large.  
>   
> Observation 3: if the two numbers have different highest set bit positions, the larger of those two positions is set in exactly one of the numbers, meaning it contributes to the XOR but can never contribute to the AND, guaranteeing XOR is strictly larger.  
>   
> Observation 4: this means qualifying pairs are exactly those sharing the same highest set bit position, so grouping every array element by this position and counting pairs within each group answers the whole question.

![Grouping numbers by their highest set bit position separates qualifying pairs from non-qualifying ones.](../images/cf-1420b-rock-and-lever/1786261502476-480945625.png)

*Grouping numbers by their highest set bit position separates qualifying pairs from non-qualifying ones.*

This turns the whole problem into finding each number's highest set bit position, grouping numbers that share the same position together, and summing up the number of pairs within each group.

---

## Brute Force Solution

A direct way to solve this is to check every possible pair of array elements, compute both their bitwise AND and their bitwise XOR, and count the pairs where AND is at least as large as XOR.

### Step by step algorithm

- Loop over every pair of indices i and j with i strictly less than j.
- For each pair, compute the bitwise AND and the bitwise XOR of the two array elements.
- If the AND value is at least as large as the XOR value, count this pair.
- Report the total count of qualifying pairs after checking every possible pair.

![Checking every possible pair directly finds every qualifying one, but at a cost that grows quickly with array size.](../images/cf-1420b-rock-and-lever/1786261504052-928919226.png)

*Checking every possible pair directly finds every qualifying one, but at a cost that grows quickly with array size.*

**python**

```python
def brute_force(a):
    n = len(a)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if (a[i] & a[j]) >= (a[i] ^ a[j]):
                count += 1
    return count
```

**java**

```java
static long bruteForce(int[] a) {
    int n = a.length;
    long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if ((a[i] & a[j]) >= (a[i] ^ a[j])) count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    int n = a.size();
    long long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if ((a[i] & a[j]) >= (a[i] ^ a[j])) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every unique pair of indices is checked exactly once, matching the problem's own requirement of i strictly less than j.
- Both the AND and XOR values are computed directly for each pair, mirroring the problem's own comparison.
- A running count tracks every pair found to satisfy the condition.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly against the problem's own condition. But the number of pairs grows roughly as n squared, and with n reaching up to 100000, this becomes far too slow to run within a reasonable time limit.

> **Time and Space Complexity**
> 
> Time: O(n squared), infeasible for the largest allowed n.  
> Space: O(1) extra beyond the input array.

The brute force wastes enormous effort checking pairs individually, when the qualifying condition can actually be determined in advance just by comparing each number's highest set bit position, without ever needing to compute an actual AND or XOR.

---

## Optimize the Solution

Group every array element by its highest set bit position, then count the number of pairs within each group directly, without ever checking individual pairs.

- For every element in the array, compute its highest set bit position.
- Count how many elements fall into each distinct highest set bit position, using a simple frequency table.
- For each group with a given count of elements, compute how many pairs can be formed within that group.
- Sum these pair counts across every group to get the final answer.

---

## Optimized Solution

### Dry run for 6 2 5 3

Written in binary, 6 is 110 with its highest bit at position 2, 2 is 10 with its highest bit at position 1, 5 is 101 with its highest bit at position 2, and 3 is 11 with its highest bit at position 1. Grouping by position gives two elements at position 2, namely 6 and 5, and two elements at position 1, namely 2 and 3. Each group of size 2 contributes exactly 1 pair, giving a total of 1 plus 1, which is 2, matching the expected answer.

### Why This Works

Since qualifying pairs are exactly those sharing the same highest set bit position, counting pairs within each group directly counts every qualifying pair without missing any or double counting any, since elements from different groups can never form a qualifying pair. This grouping and counting approach captures the full answer in a single pass through the array followed by a single pass through the groups.

![Counting pairs within each highest-set-bit group directly gives the total count of qualifying pairs.](../images/cf-1420b-rock-and-lever/1786261505685-114006507.png)

*Counting pairs within each highest-set-bit group directly gives the total count of qualifying pairs.*

### Code walkthrough

**python**

```python
def solve(a):
    from collections import Counter
    counts = Counter(x.bit_length() - 1 for x in a)
    return sum(c * (c - 1) // 2 for c in counts.values())
```

**java**

```java
static long solve(int[] a) {
    Map<Integer, Long> counts = new HashMap<>();
    for (int x : a) {
        int pos = 31 - Integer.numberOfLeadingZeros(x);
        counts.merge(pos, 1L, Long::sum);
    }
    long total = 0;
    for (long c : counts.values()) total += c * (c - 1) / 2;
    return total;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    unordered_map<int, long long> counts;
    for (int x : a) {
        int pos = 31 - __builtin_clz(x);
        counts[pos]++;
    }
    long long total = 0;
    for (auto& [pos, c] : counts) total += c * (c - 1) / 2;
    return total;
}
```

---

## Further Optimization (If Possible)

Computing every element's highest set bit position takes constant time using hardware supported operations, and grouping with a hash map takes time proportional to n overall. This is already essentially linear in the size of the input, which is as fast as any approach can be, since every element must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every element is grouped by its highest set bit position, the entire answer collapses into a sum of simple pair counts. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n squared) | O(1) extra | Correct but far too slow for the given constraints. |
| Optimized (group by highest set bit) | O(n) | O(n) for the grouping table | The expected answer, a single pass to group plus a single pass to count. |

---

## Key Takeaways

The core idea is that AND beats or ties XOR exactly when two numbers share the same highest set bit position, turning a pairwise comparison problem into a simple grouping and counting problem.

### Common Mistakes

- Attempting to compute AND and XOR for every pair directly instead of recognizing the highest-bit grouping shortcut.
- Miscounting the highest set bit position, off by one errors when using bit length or leading zero count functions.
- Using the wrong pair counting formula, forgetting the division by two in the combination count.
- Not using a large enough data type for the final count, since the number of pairs can grow quadratically with a large group size.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every element has the same highest set bit position | Every possible pair qualifies, giving the maximum possible count. |
| Every element has a distinct highest set bit position | No pairs qualify at all, giving an answer of 0. |
| n equals 1 | No pairs exist at all, giving an answer of 0 immediately. |
| Repeated identical values | They automatically share the same highest set bit position, always qualifying with each other. |

### Interview Tips

This problem rewards recognizing that a seemingly pairwise bitwise comparison actually reduces to a much simpler classification based on a single property, the highest set bit position. Explaining clearly why sharing that position always favors AND, and differing always favors XOR, demonstrates a solid grasp of how the two operations interact with the most significant differing bit.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the comparison were AND greater than XOR strictly, instead of at least, think about how ties, where the two values are exactly equal, would need separate handling.  
>   
> If they say can you also list the actual qualifying pairs, not just count them, think about storing the indices within each highest-bit group instead of just their counts.  
>   
> If they say what if the array could be updated dynamically with new elements added over time, think about maintaining the group counts incrementally instead of recomputing from scratch.

### Interview Follow up Questions

- How would the count change if the comparison required AND to be strictly greater than XOR, not just at least as large?
- Can you list the actual qualifying pairs, not just their count?
- What changes if elements could be inserted into the array dynamically, needing an updated count after each insertion?
- How would you adapt this if you needed to count pairs where XOR is strictly greater instead?

### Pattern Connections

- Highest set bit grouping problems, where classifying numbers by their most significant bit position reveals hidden structure.
- Pairwise bitwise comparison problems, where a seemingly quadratic comparison reduces to linear grouping and counting.
- Combinatorial counting problems, where counting pairs within groups replaces checking every individual pair.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, using a single pass to group elements and a single pass to sum pair counts.

---

## Final Summary

- Pattern: highest set bit grouping.
- Core Idea: bitwise AND is at least as large as bitwise XOR exactly when two numbers share the same highest set bit position.
- Time: O(n) for the optimized method. O(n squared) for the brute force.
- Space: O(n) for the optimized method, to store the grouping table.
- Most Important Observation: the comparison between AND and XOR is decided entirely by the highest set bit, not by any of the lower bits.
- Interview Difficulty: easy, a clean example of reducing a pairwise bitwise comparison to a grouping and counting problem.
- One line memory trick: group numbers by their highest set bit, then count pairs within each group.

---

# Practice in the code editor

## Problem

Danik has to solve a task to get past a hungry dinosaur. You are given a positive integer n and an array a of n positive integers. Count the number of pairs (i, j) such that i = a_i XOR a_j, where AND is the bitwise AND and XOR is the bitwise exclusive or.

Notes:
- a_i AND a_j >= a_i XOR a_j holds exactly when a_i and a_j have the same highest set bit, so it is enough to count numbers by their highest bit.
- Pairs are counted by positions, so equal values at different positions form different pairs.
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each test case print a single line with the number of valid pairs.

## Examples

**Example 1**

```
Input:  t = 5, cases: [1,4,3,7,10], [1,1,1], [6,2,5,3], [2,4], [1]
Output: 1
3
2
0
0
```

Case 1: only (4,7) works, since 4 AND 7 = 4 and 4 XOR 7 = 3. Case 2: every pair of 1s gives 1 >= 0, so 3 pairs. Case 3: (6,5) gives 4 >= 3 and (2,3) gives 2 >= 1, so 2 pairs. Case 4: 2 AND 4 = 0 is less than 2 XOR 4 = 6, so 0 pairs. Case 5: a single element has no pairs.

## Constraints

- `1 <= t <= 10`
- `1 <= n <= 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Two numbers' AND is at least their XOR exactly when they share the same highest set bit position.

</details>

<details><summary>Hint 2</summary>

Group every array element by its highest set bit position.

</details>

<details><summary>Hint 3</summary>

The answer is the sum, over every group, of the number of pairs within that group.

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
        // Group elements by highest set bit position, sum pairs within each group.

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
            // Group elements by highest set bit position, sum pairs within each group.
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
        # Group elements by highest set bit position, sum pairs within each group.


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
  // Group elements by highest set bit position, sum pairs within each group.
}

```

## Sample test cases

**Test 1**

Input:

```
5
5
1 4 3 7 10
3
1 1 1
4
6 2 5 3
2
2 4
1
1
```

Expected output:

```
1
3
2
0
0
```

