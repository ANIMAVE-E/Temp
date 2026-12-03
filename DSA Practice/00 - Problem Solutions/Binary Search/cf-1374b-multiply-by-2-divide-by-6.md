# Multiply by 2, divide by 6

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, number-theory · Category: Binary Search

> Find the minimum moves to reduce n to 1 using multiply by 2 and divide by 6 operations, by counting the exponents of 2 and 3 in n's factorization.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1374b-multiply-by-2-divide-by-6  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1374b-multiply-by-2-divide-by-6

## Problem Statement

You are given an integer n. In one move, you may either multiply n by 2, or divide n by 6, but only if n is currently divisible by 6 without any remainder. Find the minimum number of moves needed to turn n into 1, or determine that it is impossible.

![Every move either doubles n or divides it by 6, and the goal is to land exactly on 1.](../images/cf-1374b-multiply-by-2-divide-by-6/1786228725393-487072771.png)

*Every move either doubles n or divides it by 6, and the goal is to land exactly on 1.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of multiply-by-2 and divide-by-6 moves needed to reduce n to exactly 1, or report impossibility. |
| Input | Several test cases, each a single integer n. |
| Output | For each test case, the minimum number of moves, or -1 if impossible. |
| Constraints | n is between 1 and 1000000000. |
| Requirements | Dividing by 6 is only allowed when n is currently a multiple of 6. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prime factorization counting. |
| Difficulty | Beginner |
| Tags | Math, Number Theory |
| Interview Focus | Recognizing that only the exponents of 2 and 3 in n's prime factorization ever matter, since multiplying by 2 and dividing by 6 only ever touch those two primes. |

---

## Understand the Problem

Reaching 1 requires eliminating every prime factor of n. Multiplying by 2 only ever adds a factor of 2, and dividing by 6 only ever removes exactly one factor of 2 together with one factor of 3. This means any prime factor of n other than 2 or 3 can never be removed, making the task immediately impossible whenever such a factor exists.

> **A Simple Way to Picture This**
> 
> Picture n as two separate piles, a pile of 2s and a pile of 3s, plus possibly some leftover pile of other primes. Multiplying by 2 adds one block to the 2 pile. Dividing by 6 removes one block from both the 2 pile and the 3 pile at the same time, but only if both piles are non-empty. If any leftover pile of other primes exists, it can never be cleared, so the task fails immediately.

---

## Understand with Examples

### Example: n = 3

Here n has zero factors of 2 and one factor of 3, and no other prime factors. Since dividing by 6 needs both a 2 and a 3 to remove, and there is no factor of 2 yet, we first multiply by 2 to get 6, giving one factor of 2 and one factor of 3. Then dividing by 6 removes both at once, reaching 1. That took 2 moves in total, matching the expected answer.

![With zero 2s and one 3, one multiply adds a 2, then one divide clears both piles at once.](../images/cf-1374b-multiply-by-2-divide-by-6/1786228731640-14060554.png)

*With zero 2s and one 3, one multiply adds a 2, then one divide clears both piles at once.*

### Example: n = 12

Here n equals 2 squared times 3, so there are two factors of 2 but only one factor of 3. Dividing by 6 can happen at most once, since only one factor of 3 exists, which would remove one 2 and the only 3, leaving one leftover factor of 2 with no factor of 3 left to pair it with. Multiplying only ever adds more 2s, never removing the stray one, so this leftover factor of 2 can never be cleared, making the task impossible.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: factor n completely first, counting how many times 2 divides it, call this a, and how many times 3 divides it, call this b, and whatever remains after removing all 2s and 3s must equal exactly 1, otherwise the task is immediately impossible.  
>   
> Observation 2: every divide-by-6 move removes exactly one 2 and one 3 together, so the total number of divide moves used must equal exactly b, since that is the only way to clear every factor of 3.  
>   
> Observation 3: after using b divide moves, the count of factors of 2 remaining is a minus b, and since multiplying only adds 2s, we need enough multiply moves to bring this down to zero, meaning we actually need at least as many 2s remaining to be non-negative before removal, so a must be at most b for this to ever be possible.  
>   
> Observation 4: when a is at most b, the number of multiply moves needed is exactly b minus a, since each multiply adds one 2, and the total number of moves is the divide count plus the multiply count.

![Counting factors of 2 and 3 directly gives the exact number of divide and multiply moves needed.](../images/cf-1374b-multiply-by-2-divide-by-6/1786228736664-287623888.png)

*Counting factors of 2 and 3 directly gives the exact number of divide and multiply moves needed.*

This turns the entire problem into factoring n by 2 and by 3 once, checking nothing else remains, checking the factor-of-3 count is at least the factor-of-2 count, and computing the answer directly from those two counts.

---

## Brute Force Solution

A more roundabout way to solve this is to explore every reachable value starting from n, trying both possible moves at each step, and searching level by level for the shortest path to 1.

### Step by step algorithm

- Start a breadth first search from n, treating each reachable value as a node and each move as an edge.
- At every value, generate its neighbors, doubling it always, and dividing it by 6 only when it is currently a multiple of 6.
- Explore level by level, and stop the moment the value 1 is reached, reporting the number of moves taken to get there.
- If the search exhausts every reasonably sized value without ever reaching 1, report -1.

![Exploring every reachable value level by level eventually finds the shortest path to 1, if one exists.](../images/cf-1374b-multiply-by-2-divide-by-6/1786228742962-804255366.png)

*Exploring every reachable value level by level eventually finds the shortest path to 1, if one exists.*

**python**

```python
from collections import deque


def brute_force(n, limit=2_000_000):
    if n == 1:
        return 0
    seen = {n}
    queue = deque([(n, 0)])
    while queue:
        cur, dist = queue.popleft()
        neighbors = [cur * 2]
        if cur % 6 == 0:
            neighbors.append(cur // 6)
        for nxt in neighbors:
            if nxt == 1:
                return dist + 1
            if nxt <= limit and nxt not in seen:
                seen.add(nxt)
                queue.append((nxt, dist + 1))
    return -1
```

**java**

```java
static long bruteForce(long n, long limit) {
    if (n == 1) return 0;
    Set<Long> seen = new HashSet<>();
    seen.add(n);
    Queue<long[]> queue = new LinkedList<>();
    queue.add(new long[]{n, 0});
    while (!queue.isEmpty()) {
        long[] cur = queue.poll();
        long val = cur[0], dist = cur[1];
        long[] neighbors = (val % 6 == 0) ? new long[]{val * 2, val / 6} : new long[]{val * 2};
        for (long nxt : neighbors) {
            if (nxt == 1) return dist + 1;
            if (nxt <= limit && !seen.contains(nxt)) {
                seen.add(nxt);
                queue.add(new long[]{nxt, dist + 1});
            }
        }
    }
    return -1;
}
```

**cpp**

```cpp
long long bruteForce(long long n, long long limit) {
    if (n == 1) return 0;
    unordered_set<long long> seen;
    seen.insert(n);
    queue<pair<long long,long long>> q;
    q.push({n, 0});
    while (!q.empty()) {
        auto [val, dist] = q.front(); q.pop();
        vector<long long> neighbors = {val * 2};
        if (val % 6 == 0) neighbors.push_back(val / 6);
        for (long long nxt : neighbors) {
            if (nxt == 1) return dist + 1;
            if (nxt <= limit && !seen.count(nxt)) {
                seen.insert(nxt);
                q.push({nxt, dist + 1});
            }
        }
    }
    return -1;
}
```

### Why the code is written this way

- A breadth first search explores values in order of increasing move count, guaranteeing the first time 1 is reached is with the fewest moves.
- A visited set avoids revisiting the same value through a longer path.
- A size limit keeps the search from growing without bound, since values can otherwise double forever.

---

## Analyze the Brute Force

This method is correct, since breadth first search always finds the shortest path in an unweighted graph of reachable values. But the search space can explode quickly, since doubling grows the value fast and there is no natural bound guaranteeing termination for impossible cases.

> **Time and Space Complexity**
> 
> Time: O(V) where V is the number of distinct reachable values explored, potentially very large or unbounded.  
> Space: O(V) for the visited set and the search queue.

The search wastes enormous effort exploring values whose prime factorization we could have computed directly in one pass. Factoring n by 2 and by 3 up front removes the need for any search at all.

---

## Optimize the Solution

Instead of searching, factor n directly. Count how many times 2 divides n, and how many times 3 divides n, then check whether anything besides 2s and 3s remains.

- Repeatedly divide n by 2, counting how many times this succeeds, call this count a.
- Repeatedly divide the remaining value by 3, counting how many times this succeeds, call this count b.
- If what remains after removing all 2s and 3s is not exactly 1, report -1, since some other prime factor can never be cleared.
- If b is less than a, report -1, since there are not enough 3s to pair with every 2 through divide-by-6 moves.
- Otherwise, report b plus the difference between b and a as the total number of moves.

---

## Optimized Solution

### Dry run for 15116544

Dividing repeatedly by 2 removes a factor of 2 a total of 8 times, leaving a value with no more factors of 2. Dividing that remaining value repeatedly by 3 removes a factor of 3 a total of 10 times, leaving exactly 1 with nothing left over. Since b, which is 10, is at least a, which is 8, the total moves are b plus the difference b minus a, which is 10 plus 2, giving 12, matching the expected answer exactly.

### Why This Works

Every divide-by-6 move removes exactly one factor of 2 together with one factor of 3, so the number of divide moves used across the whole process must equal exactly the total count of factors of 3, since that is the only operation that ever removes a 3. Once every 3 is cleared using b divide moves, exactly a minus b factors of 2 remain, which is a negative amount whenever b exceeds a, so the shortfall of b minus a additional 2s must be supplied through multiply moves, one at a time. Since neither the divide count nor the multiply count can be reduced below these exact values, this is both a valid and a minimal sequence of moves.

![The factor of 2 count and factor of 3 count directly determine the minimum divide and multiply moves needed.](../images/cf-1374b-multiply-by-2-divide-by-6/1786228752357-198644562.png)

*The factor of 2 count and factor of 3 count directly determine the minimum divide and multiply moves needed.*

### Code walkthrough

**python**

```python
def solve(n):
    a = 0
    while n % 2 == 0:
        n //= 2
        a += 1
    b = 0
    while n % 3 == 0:
        n //= 3
        b += 1
    if n != 1 or b < a:
        return -1
    return b + (b - a)
```

**java**

```java
static long solve(long n) {
    int a = 0;
    while (n % 2 == 0) { n /= 2; a++; }
    int b = 0;
    while (n % 3 == 0) { n /= 3; b++; }
    if (n != 1 || b < a) return -1;
    return b + (long) (b - a);
}
```

**cpp**

```cpp
long long solve(long long n) {
    int a = 0;
    while (n % 2 == 0) { n /= 2; a++; }
    int b = 0;
    while (n % 3 == 0) { n /= 3; b++; }
    if (n != 1 || b < a) return -1;
    return (long long) b + (b - a);
}
```

---

## Further Optimization (If Possible)

Factoring out powers of 2 and 3 already takes time proportional to the number of times those primes divide n, which is at most about 30 for values up to a billion. This is already essentially constant time per test case, so there is nothing meaningful left to speed up.

> **Why There Is Only One Real Rule Here**
> 
> Once the counts of 2s and 3s are known, the answer is a direct formula with no further searching involved. The factoring step itself is already as fast as it can be.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (breadth first search) | O(V), where V can be very large or unbounded | O(V) | Correct but impractical, no natural bound guarantees termination. |
| Optimized (direct factor counting) | O(log n) | O(1) extra | The expected answer, a direct formula from two simple division counts. |

---

## Key Takeaways

The core idea is that only the exponents of 2 and 3 in n's factorization matter, since those are the only primes either move can ever touch, turning the whole problem into two counting loops and a small formula.

### Common Mistakes

- Forgetting to check that nothing besides 2s and 3s remains after removing all factors of those two primes.
- Forgetting to check that the factor-of-3 count is at least the factor-of-2 count before applying the formula.
- Attempting to simulate the moves directly instead of counting prime factors, which is far slower and error prone.
- Mixing up which prime corresponds to the divide count and which corresponds to the multiply count.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Already done, the answer is 0 moves. |
| n has a prime factor other than 2 or 3 | Always impossible, output -1. |
| More factors of 2 than factors of 3 | Always impossible, since leftover 2s can never be removed. |
| n is a pure power of 3 | Always solvable, needing exactly as many multiplies as divides. |

### Interview Tips

This problem rewards recognizing that a sequence of operations restricted to just two specific primes can always be reduced to simple exponent counting. Explaining clearly why the number of divide moves is forced to equal the factor-of-3 count, and why leftover factors of 2 can never be cleared, shows a solid grasp of the underlying number theory rather than just pattern matching the formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operations were multiply by 3 and divide by 6 instead, think about how the roles of a and b would swap in the formula.  
>   
> If they say what if there were a third operation like multiply by 3, think about how that would relax the requirement that a be at most b.  
>   
> If they say can you also print the actual sequence of moves, think about interleaving the divide moves with multiply moves in the correct order so the value is always positive and divisible by 6 when required.

### Interview Follow up Questions

- How would you print the exact sequence of multiply and divide operations, not just the count?
- What changes if a third operation, multiply by 3, were also allowed?
- How would you solve this if n could be as large as 10 to the 18th power?
- Can you generalize this approach to any pair of operations defined by multiplying or dividing by fixed constants?

### Pattern Connections

- Prime factorization counting problems, where only the exponents of a small fixed set of primes ever matter.
- Reachability problems disguised as arithmetic, solvable by direct formula once the underlying structure is spotted.
- Any problem where one operation only adds a resource and another only removes a fixed matched pair of resources.

> **Complexity Summary**
> 
> The optimized method runs in O(log n) time and O(1) extra space, dominated by the two factor counting loops.

---

## Final Summary

- Pattern: prime factorization counting.
- Core Idea: only the exponents of 2 and 3 in n's factorization matter, since those are the only primes either move can ever affect.
- Time: O(log n) for the optimized method. O(V) for the brute force breadth first search, where V can be unbounded.
- Space: O(1) extra for the optimized method. O(V) for the brute force.
- Most Important Observation: the number of divide moves is forced to equal the count of factors of 3, and any factor-of-2 shortfall determines the multiply moves needed.
- Interview Difficulty: easy, a clean example of translating an operation sequence into direct prime factor counting.
- One line memory trick: count the 2s and count the 3s, then the difference tells you everything.

---

# Practice in the code editor

## Problem

You are given an integer n. In one move you can either multiply n by two, or divide n by 6 if it is divisible by 6 without a remainder.

Your task is to find the minimum number of moves needed to obtain 1 from n, or determine that it is impossible.

Notes:
- Dividing by 6 removes one factor 2 and one factor 3, and multiplying by 2 adds one factor 2. So n can reach 1 only if it has no prime factors other than 2 and 3 and has at most as many factors 2 as factors 3.
- If n = 1 the answer is 0.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains an integer n.

Output format:
For each test case print a single line with the minimum number of moves needed to obtain 1, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  n = [1, 2, 3, 12, 12345, 15116544, 387420489]
Output: 0
-1
2
-1
-1
12
36
```

1 needs 0 moves. 2 has no factor 3, impossible. 3: multiply by 2 to get 6, then divide by 6, 2 moves. 12 = 2^2 * 3 has more factors 2 than 3, impossible. 12345 has the prime factor 5, impossible. 15116544 = 2^8 * 3^10 needs 2 multiplications and 10 divisions, 12 moves. 387420489 = 3^18 needs 18 multiplications and 18 divisions, 36 moves.
**Example 2**

```
Input:  n = [6]
Output: 1
```

Divide 6 by 6 once to get 1.
**Example 3**

```
Input:  n = [9]
Output: 4
```

9 -> 18 -> 3 -> 6 -> 1 takes 4 moves.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Only the exponents of 2 and 3 in n's prime factorization ever matter.

</details>

<details><summary>Hint 2</summary>

Every divide-by-6 move removes exactly one factor of 2 and one factor of 3 together.

</details>

<details><summary>Hint 3</summary>

The number of divide moves must equal the factor-of-3 count, and any leftover factor-of-2 shortfall needs that many multiply moves.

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
        long long n;
        cin >> n;

        // Write your solution here.
        // Count factors of 2 (a) and factors of 3 (b), then apply the formula.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            long n = Long.parseLong(sc.nextLine().trim());

            // Write your solution here.
            // Count factors of 2 (a) and factors of 3 (b), then apply the formula.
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

        # Write your solution here.
        # Count factors of 2 (a) and factors of 3 (b), then apply the formula.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  let n = parseInt(lines[idx++]);

  // Write your solution here.
  // Count factors of 2 (a) and factors of 3 (b), then apply the formula.
}

```

## Sample test cases

**Test 1**

Input:

```
7
1
2
3
12
12345
15116544
387420489
```

Expected output:

```
0
-1
2
-1
-1
12
36
```

