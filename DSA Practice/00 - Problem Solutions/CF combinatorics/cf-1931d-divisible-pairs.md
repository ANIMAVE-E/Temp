# Divisible Pairs

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, hash-map, math · Category: CF combinatorics

> Counting pairs whose sum is divisible by one number and whose difference is divisible by another, using remainder classes and a hash map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1931d-divisible-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1931d-divisible-pairs

## 1. Problem Statement

Polycarp has two favorite integers x and y, and an array a of n integers. A pair of indices i and j, with i before j, is called beautiful if the sum of a at i and a at j is divisible by x, and the difference of a at i and a at j is divisible by y. We need to count how many beautiful pairs exist in the array.

![A pair is beautiful only if its sum is divisible by x and its difference is divisible by y at the same time.](../images/cf-1931d-divisible-pairs/1786228524198-703961091.png)

*A pair is beautiful only if its sum is divisible by x and its difference is divisible by y at the same time.*

| Field | Detail |
|---|---|
| Problem Summary | Count pairs of indices where the sum of the two values is divisible by x and the difference is divisible by y. |
| Input | An integer t for the number of test cases, then for each test case three integers n, x, and y, followed by n integers. |
| Output | For each test case, print the number of beautiful pairs. |
| Constraints | n is up to 200000, x and y are each up to one billion, and the sum of n across test cases is at most 200000. |
| Requirements | Both conditions, the sum divisibility and the difference divisibility, must hold at the same time for a pair to count. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Counting pairs using remainder classes and a hash map. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Hash Map, Math |
| Interview Focus | Translating both divisibility conditions into remainder relationships, and recognizing that this reduces the problem to counting matching remainder pairs seen so far. |

---

## 3. Understand the Problem

Whether a sum is divisible by x depends only on the two values' remainders modulo x, and specifically, their remainders must add up to exactly x, or both be zero. Whether a difference is divisible by y depends only on the two values' remainders modulo y, and specifically, they must be exactly equal. This means that for any element, we can compute exactly what remainder modulo x and what remainder modulo y a valid partner would need to have, and then simply check how many earlier elements already have that exact combination of remainders.

> **A Simple Way to Picture This**
> 
> Picture sorting every number into small labeled boxes, one box for every possible combination of remainder modulo x and remainder modulo y. For each new number, its ideal partner's box is already known in advance, since the required remainders can be computed directly from the number itself. Counting how many numbers are already sitting in that exact box tells us how many beautiful pairs this new number completes.

---

## 4. Understand with Examples

### Example: x = 5, y = 2, a = 1 2 7 4 9 6

Consider the value 9, its remainder modulo 5 is 4 and modulo 2 is 1. A valid partner needs a remainder modulo 5 of 5 minus 4, which is 1, and a remainder modulo 2 of exactly 1, matching. The value 1, seen earlier, has remainder 1 modulo 5 and remainder 1 modulo 2, exactly matching what is needed, forming the beautiful pair with indices 1 and 5.

![The value 9 needs a partner with remainder 1 modulo 5 and remainder 1 modulo 2, which the earlier value 1 provides exactly.](../images/cf-1931d-divisible-pairs/1786228527346-348800629.png)

*The value 9 needs a partner with remainder 1 modulo 5 and remainder 1 modulo 2, which the earlier value 1 provides exactly.*

### Example: tracking remainder pairs as we scan

As we move through the array from left to right, we keep a running record of how many times each combination of remainder modulo x and remainder modulo y has appeared so far. Every time we reach a new element, we look up how many earlier elements have the exact combination this element needs, add that count to our answer, and then record this element's own combination for future lookups.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A sum is divisible by x exactly when the two remainders modulo x add up to x, or both happen to be zero, which can be written uniformly as one remainder being x minus the other, taken modulo x.  
>   
> Observation 2: A difference is divisible by y exactly when the two remainders modulo y are identical.  
>   
> Observation 3: Combining both conditions, every element has one specific target combination of remainders that any valid partner must have.  
>   
> Observation 4: Scanning left to right and maintaining a running count of every remainder combination seen so far lets us answer each element's requirement with a single lookup.

![Each element's valid partner requirement translates into one exact target combination of remainders.](../images/cf-1931d-divisible-pairs/1786228529488-112884515.png)

*Each element's valid partner requirement translates into one exact target combination of remainders.*

This means the whole problem reduces to a single pass through the array, using a hash map to count matching remainder combinations.

---

## 6. Brute Force Solution

A much slower way to think about this is to check every possible pair of indices directly, testing both divisibility conditions for each one.

### Step by step algorithm

- Compare every pair of indices using a nested loop.
- For each pair, check whether the sum of the two values is divisible by x.
- Check whether the difference of the two values is divisible by y.
- Count the pair only if both conditions hold at the same time.

![Checking every pair of indices directly with both divisibility tests is far too slow for large arrays.](../images/cf-1931d-divisible-pairs/1786228531823-417999528.png)

*Checking every pair of indices directly with both divisibility tests is far too slow for large arrays.*

**python**

```python
def solve_small(n, x, y, a):
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if (a[i] + a[j]) % x == 0 and (a[i] - a[j]) % y == 0:
                count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, x, y = map(int, input().split())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, x, y, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking every pair of indices directly is only shown conceptually
// here, since it does not scale to n up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would check both divisibility conditions
        // for every pair of indices directly. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Checking every pair of indices directly is only shown conceptually
// here, since it does not scale to n up to 200000.
int main() {
    // A real brute force would check both divisibility conditions
    // for every pair of indices directly. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Checking every pair directly matches the problem's definition exactly, making correctness easy to verify.
- This approach recomputes divisibility from scratch for every single pair, repeating a huge amount of work.
- With n up to 200000, the number of pairs grows quadratically, making this approach far too slow.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks both required conditions for every possible pair of indices.

> **Time and Space Complexity**
> 
> Time: O(n squared), since every pair of indices is checked directly.  
> Space: O(1) extra, beyond a running count.

With n up to 200000, this quadratic approach is far too slow, since the number of pairs can reach into the tens of billions.

---

## 8. Optimize the Solution

Instead of checking every pair, we scan the array once, and for every element, compute the exact remainder combination a valid partner needs, look up how many earlier elements already match it, and then record this element's own remainder combination for future lookups.

- For each element, compute its remainder modulo x and its remainder modulo y.
- Compute the exact remainder modulo x that a valid partner would need, using x minus the current remainder, taken modulo x.
- Look up how many earlier elements have this exact target remainder modulo x, combined with the same remainder modulo y, and add that count to the running answer.
- Record the current element's own remainder combination in the same lookup structure before moving to the next element.

---

## 9. Optimized Solution

### Dry run for x = 5, y = 2, a = 1 2 7 4 9 6

Processing values in order, by the time we reach 9, we have already recorded the remainder combinations for 1, 2, and 7. The value 9 needs a partner with remainder 1 modulo 5 and remainder 1 modulo 2, and the value 1 seen earlier provides exactly that, adding 1 to the running count. Continuing through the rest of the array in the same way, tracking and matching remainder combinations, gives a final total of 2, matching the expected output.

### Why This Works

Since both divisibility conditions translate directly into exact requirements on the two remainder values, and these requirements only depend on the current element, not on any specific earlier element, looking up how many earlier elements already match the required combination correctly counts every valid pair exactly once, since each pair is counted precisely when its later element is processed.

![A single pass with a hash map of remainder combinations replaces checking every possible pair.](../images/cf-1931d-divisible-pairs/1786228533919-54928911.png)

*A single pass with a hash map of remainder combinations replaces checking every possible pair.*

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
        n = int(data[idx]); x = int(data[idx + 1]); y = int(data[idx + 2]); idx += 3
        a = list(map(int, data[idx:idx + n])); idx += n

        seen = {}
        count = 0
        for v in a:
            rx = v % x
            ry = v % y
            target_x = (x - rx) % x  # the remainder mod x that a partner needs

            count += seen.get((target_x, ry), 0)

            key = (rx, ry)
            seen[key] = seen.get(key, 0) + 1

        out.append(str(count))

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
            long x = sc.nextLong();
            long y = sc.nextLong();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            Map<Long, Long> seen = new HashMap<>();
            long count = 0;

            for (long v : a) {
                long rx = v % x;
                long ry = v % y;
                long targetX = (x - rx) % x;

                long key = targetX * 2_000_000_000L + ry;
                count += seen.getOrDefault(key, 0L);

                long ownKey = rx * 2_000_000_000L + ry;
                seen.merge(ownKey, 1L, Long::sum);
            }

            sb.append(count).append('\n');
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
        int n;
        long long x, y;
        cin >> n >> x >> y;
        vector<long long> a(n);
        for (auto &v : a) cin >> v;

        map<pair<long long, long long>, long long> seen;
        long long count = 0;

        for (long long v : a) {
            long long rx = v % x;
            long long ry = v % y;
            long long targetX = (x - rx) % x;

            auto it = seen.find({targetX, ry});
            if (it != seen.end()) count += it->second;

            seen[{rx, ry}]++;
        }

        out += to_string(count) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each element exactly once, performing a constant number of hash map operations per element, which is already close to the minimum possible work, since every element must be examined at least once to know its remainders. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every element needs to be looked at at least once to determine its remainders, and the optimized method already achieves this with a single pass and constant time hash map operations per element.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n squared) | O(1) extra | Too slow for n up to 200000, checks far more pairs than necessary. |
| Optimized (single pass with a remainder hash map) | O(n) average | O(n) | The expected answer, using a hash map to answer each element's requirement instantly. |

---

## 12. Key Takeaways

The core idea is translating two separate divisibility conditions into one exact remainder requirement, which turns a pairwise checking problem into a single pass counting problem.

### Common Mistakes

- Forgetting to handle the case where the current remainder modulo x is zero, since the target remainder in that case is also zero, not x itself.
- Using the value itself instead of its remainders as the hash map key, which fails to correctly group values that share the same remainder pattern.
- Checking for a match before correctly computing both target remainders, mixing up which one needs to be the complement and which one needs to match exactly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x equals 1 | Every sum is automatically divisible by 1, so only the difference condition modulo y actually matters. |
| y equals 1 | Every difference is automatically divisible by 1, so only the sum condition modulo x actually matters. |
| Many elements share the exact same remainder pair | The count of matches for later elements grows correspondingly, since every earlier match contributes to the total. |
| x and y are very large, close to their maximum values | Remainders can still be computed and compared directly, without any special handling needed. |

### Interview Tips

This problem rewards translating divisibility conditions into remainder relationships before reaching for any data structure. Explaining clearly why the sum condition requires complementary remainders while the difference condition requires identical remainders shows a solid grasp of modular arithmetic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every pair, think about what exact remainder combination a valid partner for the current element would need to have.  
> If they say what if the condition were sum divisible by x and sum divisible by y instead, think about how both target remainders would then need to be complements, not one complement and one exact match.  
> If they say how do you handle very large x and y efficiently, think about why using the values directly as hash map keys, without any range reduction, is not actually a problem here.

### Interview Follow up Questions

- How would the solution change if the condition required the sum to be divisible by x and the sum to also be divisible by y?
- How would you extend this approach to count triples instead of pairs, satisfying similar divisibility conditions?
- Can you adapt this approach to answer queries about beautiful pairs restricted to a specific subrange of the array?

### Pattern Connections

- Any problem where a pairwise numeric condition can be translated into an exact requirement on some derived key, enabling a hash map based counting approach.
- Modular arithmetic problems in general, where remainders capture all the information needed for divisibility based conditions.
- Complement counting problems, similar to the classic two sum pattern, but extended to combine two separate modular conditions at once.

> **Complexity Summary**
> 
> The optimized method runs in O(n) average time and O(n) space, using a single pass and a hash map keyed by remainder combinations.

---

## 13. Final Summary

- Pattern: counting pairs using remainder classes and a hash map.
- Core Idea: translate the sum and difference divisibility conditions into an exact target combination of remainders, then count matches seen so far.
- Time: O(n) average for the optimized method. O(n squared) for the brute force method.
- Space: O(n) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: the sum condition needs complementary remainders modulo x, while the difference condition needs identical remainders modulo y.
- Interview Difficulty: intermediate, a clean example of translating modular conditions into a hash map lookup problem.
- One line memory trick: complement for the sum, match for the difference, track remainder pairs as you scan.

---

# Practice in the code editor

## Problem

Monocarp has two favorite integers x and y, and he considers a pair of indices (i, j) (1 <= i < j <= n) beautiful if both of the following hold:
- a_i + a_j is divisible by x;
- a_i - a_j is divisible by y.

For example, if x = 5, y = 2, n = 6 and a = [1, 2, 7, 4, 9, 6], the beautiful pairs are (1, 5), because 1 + 9 = 10 is divisible by 5 and 1 - 9 = -8 is divisible by 2, and (4, 6), because 4 + 6 = 10 and 4 - 6 = -2.

Given the array a and the integers x and y, count the number of beautiful pairs. Pairs are counted by indices, so equal values at different positions form different pairs. A negative difference counts as divisible by y when it is a multiple of y.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains three integers n, x and y. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer, the number of beautiful pairs.

## Examples

**Example 1**

```
Input:  t = 1
n = 2, x = 1, y = 1, a = [5, 10]
Output: 1
```

Every integer is divisible by 1, so the only pair (1, 2) is beautiful. The answer is 1.
**Example 2**

```
Input:  t = 7
n = 6, x = 5, y = 2, a = [1, 2, 7, 4, 9, 6]
n = 7, x = 9, y = 5, a = [1, 10, 15, 3, 8, 12, 15]
n = 9, x = 4, y = 10, a = [14, 10, 2, 2, 11, 11, 13, 5, 6]
n = 9, x = 5, y = 6, a = [10, 7, 6, 7, 9, 7, 7, 10, 10]
n = 9, x = 6, y = 2, a = [4, 9, 7, 1, 2, 2, 13, 3, 15]
n = 9, x = 2, y = 3, a = [14, 6, 1, 15, 12, 15, 8, 2, 15]
n = 10, x = 5, y = 7, a = [13, 3, 3, 2, 12, 11, 3, 7, 13, 14]
Output: 2
0
1
3
5
7
0
```

In the first test the beautiful pairs are (1, 5) and (4, 6), as shown in the statement, so the answer is 2. The remaining answers are computed the same way.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= x, y <= 10^9`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A sum is divisible by x exactly when the two remainders modulo x are complementary (add up to x, or both zero).

</details>

<details><summary>Hint 2</summary>

A difference is divisible by y exactly when the two remainders modulo y are identical.

</details>

<details><summary>Hint 3</summary>

Scan left to right, and for each element look up how many earlier elements have the exact required (complementary mod x, matching mod y) remainder pair, using a hash map.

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
    // For each element compute (rx, ry), look up matches for (x-rx)%x, ry in a map, then record (rx, ry).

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
        // For each element compute (rx, ry), look up matches for (x-rx)%x, ry in a map, then record (rx, ry).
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
    # For each element compute (rx, ry), look up matches for (x-rx)%x, ry in a map, then record (rx, ry).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// For each element compute (rx, ry), look up matches for (x-rx)%x, ry in a map, then record (rx, ry).

```

## Sample test cases

**Test 1**

Input:

```
7
6 5 2
1 2 7 4 9 6
7 9 5
1 10 15 3 8 12 15
9 4 10
14 10 2 2 11 11 13 5 6
9 5 6
10 7 6 7 9 7 7 10 10
9 6 2
4 9 7 1 2 2 13 3 15
9 2 3
14 6 1 15 12 15 8 2 15
10 5 7
13 3 3 2 12 11 3 7 13 14
```

Expected output:

```
2
0
1
3
5
7
0
```

