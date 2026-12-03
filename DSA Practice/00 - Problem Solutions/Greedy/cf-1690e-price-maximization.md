# Price Maximization

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, two-pointers, sorting · Category: Greedy

> Pair up goods into packages to maximize the total floor-divided combined weight, using a greedy two-pointer pairing over sorted remainders after decomposing the cost into a fixed base plus a threshold-crossing bonus.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1690e-price-maximization  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1690e-price-maximization

## Problem Statement

A batch of an even number of goods, each with a known weight, must be packed into pairs, forming exactly half as many packages. The cost of a package equals its total combined weight divided by a fixed value, rounded down. Determine how to pair up every good to maximize the total combined cost across every package.

![Pairing up every good into packages, choosing pairings that maximize the sum of each package's weight divided by a fixed value, rounded down.](../images/cf-1690e-price-maximization/1786359847587-769208871.png)

*Pairing up every good into packages, choosing pairings that maximize the sum of each package's weight divided by a fixed value, rounded down.*

| Field | Detail |
|---|---|
| Problem Summary | Pair up an even number of goods into packages to maximize the total sum of each package's combined weight divided by a fixed value, rounded down. |
| Input | The number of goods, the fixed divisor, and the weight of every good. |
| Output | The maximum possible total cost achievable across every package. |
| Constraints | Up to 200000 goods per test case, requiring an efficient sorting based approach. |
| Requirements | Every good must be used in exactly 1 package, and every package must contain exactly 2 goods. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy 2 pointer pairing over remainders, decomposing each weight into a fixed base contribution plus a remainder, then greedily pairing the largest and smallest remainders together to maximize how often their combined remainder crosses the divisor threshold. |
| Difficulty | Beginner |
| Tags | Greedy, Two Pointers, Sorting |
| Interview Focus | Recognizing that the floor division of a package's total weight decomposes into a fixed, pairing independent base value plus a bonus that depends only on whether the 2 remainders sum to at least the divisor, transforming the problem into maximizing how many remainder pairs cross this threshold. |

---

## Understand the Problem

Every good's weight can be split into a base contribution, its weight divided by the fixed value rounded down, plus a leftover remainder, its weight taken modulo the fixed value. The sum of every good's individual base contribution is always the same total, no matter how the goods are paired, since every good ends up in exactly 1 package regardless of pairing. The only part of the total cost that actually depends on the specific pairing chosen is a small bonus, gained whenever 2 paired remainders sum to at least the fixed value, since that extra amount pushes the floor division of their combined weight 1 step higher than the sum of their individual base contributions alone.

> **A Simple Way to Picture This**
> 
> Picture splitting every weight into a fixed guaranteed part and a small leftover remainder. The fixed parts always add up the same regardless of pairing, so the real puzzle becomes pairing up the leftover remainders to trigger as many bonus crossings of the fixed value as possible.

---

## Understand with Examples

### Example: weights 3, 2, 7, 1, 4, 8 with divisor 3

Computing each weight's base contribution and remainder gives base values of 1, 0, 2, 0, 1, and 2, summing to a fixed total of 6 regardless of pairing. The corresponding remainders are 0, 2, 1, 1, 1, and 2. Sorting these remainders and greedily pairing the smallest and largest together, remainder 1 combined with remainder 2 crosses the divisor of 3 twice, contributing 2 bonus points. Adding this bonus to the fixed base total of 6 gives a maximum achievable total cost of 8, exactly matching the expected result.

![Sorting the remainders and greedily pairing the smallest and largest together maximizes how many pairs cross the divisor threshold, directly determining the total bonus achievable.](../images/cf-1690e-price-maximization/1786359849422-132476359.png)

*Sorting the remainders and greedily pairing the smallest and largest together maximizes how many pairs cross the divisor threshold, directly determining the total bonus achievable.*

### Example: weights 1, 1 with divisor 1

With a divisor of 1, every remainder is always 0, since any weight divided by 1 leaves no leftover. The base contribution of each weight already equals the weight itself, summing to a fixed total of 2. Since both remainders are 0, their sum of 0 never reaches the divisor of 1, meaning no bonus is achievable, giving a final total cost of exactly 2, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every weight can be decomposed into a fixed base contribution, its weight divided by the fixed value rounded down, plus a leftover remainder.  
>   
> Observation 2: the sum of every good's individual base contribution is always the same fixed total, completely independent of how the goods are paired.  
>   
> Observation 3: the only pairing dependent part of the total cost is a bonus of exactly 1, earned whenever a pair's 2 remainders sum to at least the fixed divisor.  
>   
> Observation 4: maximizing the total cost reduces entirely to maximizing the number of remainder pairs whose combined sum reaches or exceeds the divisor.  
>   
> Observation 5: sorting the remainders and greedily pairing the smallest remaining value with the largest remaining value, whenever their sum reaches the divisor, correctly maximizes this count of bonus crossings.

![Sorting remainders and greedily pairing the smallest with the largest, whenever their sum reaches the divisor, correctly maximizes the total bonus achievable.](../images/cf-1690e-price-maximization/1786359851062-929188036.png)

*Sorting remainders and greedily pairing the smallest with the largest, whenever their sum reaches the divisor, correctly maximizes the total bonus achievable.*

This turns the problem into computing a fixed base total, then sorting the remainders and applying a greedy 2 pointer sweep to count the maximum number of threshold crossing pairs.

---

## Brute Force Solution

A brute force approach might try every possible way of pairing up the goods, computing the total cost for each complete pairing, and keeping track of the best total cost found across every possible pairing.

### Step by step algorithm

- Generate every possible way of partitioning the goods into pairs, forming every valid complete pairing.
- For each generated pairing, compute the total cost by summing each package's combined weight divided by the fixed value, rounded down.
- Keep track of the best total cost found across every generated pairing.
- Report the best total cost found once every pairing has been considered.

![Trying every possible way of pairing up the goods becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1690e-price-maximization/1786359852707-949639958.png)

*Trying every possible way of pairing up the goods becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(a, k):
    n = len(a)
    best = 0

    def all_pairings(remaining):
        if not remaining:
            yield []
            return
        first = remaining[0]
        for i in range(1, len(remaining)):
            rest = remaining[1:i] + remaining[i + 1:]
            for sub in all_pairings(rest):
                yield [(first, remaining[i])] + sub

    for pairing in all_pairings(list(range(n))):
        total = sum((a[i] + a[j]) // k for i, j in pairing)
        best = max(best, total)

    return best
```

**java**

```java
static long bruteForce(long[] a, long k) {
    // Try every possible way of partitioning the goods into pairs,
    // computing the total cost for each complete pairing.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<long long>& a, long long k) {
    // Try every possible way of partitioning the goods into pairs,
    // computing the total cost for each complete pairing.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every possible complete pairing of the goods is generated directly, guaranteeing the correct answer is eventually checked.
- The total cost is computed directly for each generated pairing using the given cost formula.
- This approach only works correctly on very small numbers of goods, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible ways to pair up goods grows extremely quickly, following a double factorial pattern, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 200000 goods.

> **Time and Space Complexity**
> 
> Time: grows explosively, following a double factorial pattern, from trying every possible complete pairing.  
> Space: proportional to the number of goods being tracked within a single candidate pairing.

This motivates decomposing the cost formula into a fixed base total plus a pairing dependent bonus, letting the greedy remainder pairing approach determine the answer in a single sort and sweep.

---

## Optimize the Solution

Compute the fixed base total by summing every weight divided by the fixed value, rounded down. Compute every weight's remainder, sort these remainders, and use a 2 pointer sweep pairing the smallest and largest remaining remainders together, counting a bonus whenever their sum reaches or exceeds the fixed value.

- Compute the fixed base total by summing every good's weight divided by the fixed value, rounded down.
- Compute every good's remainder, its weight taken modulo the fixed value, and collect these remainders into a list.
- Sort this list of remainders in ascending order.
- Using 2 pointers starting at the smallest and largest remaining remainders, check whether their sum reaches or exceeds the fixed value.
- If it does, count a bonus and advance both pointers inward. Otherwise, advance only the smaller pointer, since that remainder cannot be rescued by any remaining value.
- Add the total bonus count to the fixed base total for the final answer.

---

## Optimized Solution

### Dry run for weights 5, 3, 8, 6, 3, 2 with divisor 5

The fixed base total, summing each weight divided by 5 rounded down, is 1 plus 0 plus 1 plus 1 plus 0 plus 0, equal to 3. The remainders are 0, 3, 3, 1, 3, and 2, which sorted become 0, 1, 2, 3, 3, and 3. Using the 2 pointer sweep, the smallest remainder 0 paired with the largest 3 sums to 3, falling short of the divisor 5, so the smallest pointer advances alone. The next smallest remainder 1 paired with the largest remaining 3 sums to 4, still short, advancing the smallest pointer again. The remainder 2 paired with 3 sums to 5, reaching the divisor, counting a bonus and advancing both pointers, and the final remaining pair 3 and 3 sums to 6, also reaching the divisor, counting another bonus. With a total bonus of 2 added to the fixed base total of 3, the final answer is 5, exactly matching the expected result.

### Why This Works

Since the fixed base total never changes regardless of how the goods are paired, maximizing the overall cost reduces entirely to maximizing how many remainder pairs cross the divisor threshold. Sorting the remainders and always attempting to pair the smallest remaining remainder with the largest remaining remainder gives that smallest remainder its best possible chance of crossing the threshold, since no other remaining remainder could offer it a better chance. If even the largest available remainder cannot rescue the smallest one, no other remaining remainder could possibly do so either, correctly justifying discarding that smallest remainder from consideration.

![Sorting remainders and greedily pairing the smallest with the largest at each step correctly maximizes the total number of threshold crossing pairs.](../images/cf-1690e-price-maximization/1786359854435-180526777.png)

*Sorting remainders and greedily pairing the smallest with the largest at each step correctly maximizes the total number of threshold crossing pairs.*

### Code walkthrough

**python**

```python
def solve(a, k):
    n = len(a)
    base = sum(x // k for x in a)

    remainders = sorted(x % k for x in a)
    left, right = 0, n - 1
    bonus = 0

    while left < right:
        if remainders[left] + remainders[right] >= k:
            bonus += 1
            left += 1
            right -= 1
        else:
            left += 1

    return base + bonus
```

**java**

```java
static long solve(long[] a, long k) {
    int n = a.length;
    long base = 0;
    long[] remainders = new long[n];
    for (int i = 0; i < n; i++) {
        base += a[i] / k;
        remainders[i] = a[i] % k;
    }
    Arrays.sort(remainders);

    int left = 0, right = n - 1;
    long bonus = 0;
    while (left < right) {
        if (remainders[left] + remainders[right] >= k) {
            bonus++;
            left++;
            right--;
        } else {
            left++;
        }
    }

    return base + bonus;
}
```

**cpp**

```cpp
long long solve(vector<long long>& a, long long k) {
    int n = a.size();
    long long base = 0;
    vector<long long> remainders(n);
    for (int i = 0; i < n; i++) {
        base += a[i] / k;
        remainders[i] = a[i] % k;
    }
    sort(remainders.begin(), remainders.end());

    int left = 0, right = n - 1;
    long long bonus = 0;
    while (left < right) {
        if (remainders[left] + remainders[right] >= k) {
            bonus++;
            left++;
            right--;
        } else {
            left++;
        }
    }

    return base + bonus;
}
```

---

## Further Optimization (If Possible)

Since sorting the remainders dominates the overall running time, and the subsequent 2 pointer sweep visits each remainder at most once, this approach is already close to the best possible given the need to consider remainders in a specific sorted order.

> **Why There Is Only One Real Rule Here**
> 
> Since sorting is already required to enable the correct greedy pairing, and no additional passes are needed afterward, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every complete pairing) | Grows explosively, following a double factorial pattern | Proportional to the number of goods in a candidate pairing | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy 2 pointer remainder pairing | O(good count log of good count) | O(good count) for storing the remainders | The expected and correct approach, directly exploiting the fixed base decomposition and greedy threshold crossing maximization. |

---

## Key Takeaways

The core idea is that the total cost decomposes into a fixed, pairing independent base total plus a bonus that depends only on how many remainder pairs cross the divisor threshold, letting a sort and greedy 2 pointer sweep maximize this bonus directly.

### Common Mistakes

- Forgetting that the base total is entirely fixed and does not depend on the specific pairing chosen.
- Using the wrong comparison, checking whether the remainder sum exceeds rather than reaches or exceeds the divisor.
- Advancing the wrong pointer when a pair fails to cross the threshold, instead of correctly advancing only the smaller pointer.
- Forgetting to add the accumulated bonus back to the fixed base total for the final answer.

### Edge Cases

| Case | Detail |
|---|---|
| A divisor of 1 | Correctly results in every remainder being 0, meaning no bonus is ever achievable, and the base total alone is the answer. |
| Every weight already a multiple of the divisor | Correctly results in every remainder being 0, again with no bonus achievable. |
| Every remainder summing to exactly the divisor when paired optimally | Correctly results in the maximum possible bonus, 1 per pair. |
| Remainders too small to ever reach the divisor combined | Correctly results in a bonus of 0, relying entirely on the fixed base total. |

### Interview Tips

This problem rewards recognizing that a floor division based cost function can often be decomposed into a fixed component plus a small, pairing dependent bonus. Clearly explaining why the base total never changes regardless of pairing, and why the bonus reduces to a simple threshold crossing count, demonstrates strong problem decomposition skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if packages could contain more than 2 goods instead of exactly 2, think about how the same base and remainder decomposition would need to generalize to groups of remainders instead of simple pairs.  
>   
> If they say what if the cost function used a ceiling instead of a floor, think about how the bonus condition would need to be reconsidered around when a remainder sum triggers the extra rounding.  
>   
> If they say can you prove why the greedy smallest with largest pairing is optimal, think through why the smallest remaining remainder deserves its best possible chance at crossing the threshold before any other remainder is considered.

### Interview Follow up Questions

- How would this approach generalize if packages could contain more than 2 goods instead of exactly 2?
- How would the approach change if the cost function used a ceiling instead of a floor division?
- Can you prove why greedily pairing the smallest and largest remaining remainders together is guaranteed to maximize the total bonus?
- How would you adapt this approach to also output the actual pairing achieving the maximum cost?

### Pattern Connections

- Greedy 2 pointer pairing over sorted values, a widely applicable technique whenever pairing decisions depend on whether a combined value crosses a fixed threshold.
- Decomposing a floor or ceiling based cost function into a fixed component plus a small bonus, a broadly useful technique for simplifying seemingly complex arithmetic objectives.
- Sort and sweep, a foundational pattern across many greedy problems involving pairwise combination under a numeric constraint.

> **Complexity Summary**
> 
> The greedy 2 pointer remainder pairing approach runs in O(good count log of good count) time, dominated by sorting the remainders, using O(good count) additional space.

---

## Final Summary

- Pattern: greedy 2 pointer pairing over sorted remainders.
- Core Idea: the total cost decomposes into a fixed base total plus a bonus for every remainder pair crossing the divisor threshold.
- Time: O(good count log of good count), dominated by sorting the remainders.
- Space: O(good count) for storing the remainders.
- Most Important Observation: the fixed base total never changes regardless of pairing, so only the threshold crossing bonus needs to be maximized.
- Interview Difficulty: beginner, a clean introduction to decomposing a floor division cost function into fixed and pairing dependent parts.
- One line memory trick: sum the base values first, then sort remainders and greedily pair smallest with largest to count threshold crossings.

---

# Practice in the code editor

## Problem

A batch of n goods (n is an even number) is brought to the store. The i-th of them has weight a_i. Before selling the goods, they must be packed into packages. After packing, the following holds:
- there are n / 2 packages, and each package contains exactly two goods;
- a package whose goods have total weight x costs floor(x / k) burles, where floor rounds down to the nearest integer.

Every good must be put into exactly one package. Find the maximum total cost of all the packages if the goods are paired optimally.

For example, if n = 6, k = 3 and a = [3, 2, 7, 1, 4, 8], then the goods can be packed as (1, 8), (2, 4) and (3, 7). Their total weights are 9, 6 and 10, so the costs are 3, 2 and 3, and the total is 8.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n, the weights of the goods.

Output format: For each test case print one line with a single integer: the maximum possible total cost of the packages.

## Examples

**Example 1**

```
Input:  t = 6
n = 6, k = 3, a = [3, 2, 7, 1, 4, 8]
n = 4, k = 3, a = [2, 1, 5, 6]
n = 4, k = 12, a = [0, 0, 0, 0]
n = 2, k = 1, a = [1, 1]
n = 6, k = 10, a = [2, 0, 0, 5, 9, 4]
n = 6, k = 5, a = [5, 3, 8, 6, 3, 2]
Output: 8
4
0
2
1
5
```

Test 1: pairs (1, 8), (2, 4), (3, 7) cost 3 + 2 + 3 = 8.
Test 2: pairs (1, 5) and (2, 6) have weights 6 and 8, costing 2 + 2 = 4.
Test 3: every package weighs 0, so the total is 0.
Test 4: the single package weighs 2 and costs floor(2 / 1) = 2.
Test 5: only one package can reach weight 10, for example (9, 2) with weight 11, so the total is 1.
Test 6: pairs (8, 2), (5, 6) and (3, 3) have weights 10, 11 and 6, costing 2 + 2 + 1 = 5.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5, n is even`
- `1 <= k <= 1000`
- `0 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

floor((a_i+a_j)/k) = a_i/k + a_j/k + (1 if remainders sum to >= k else 0).

</details>

<details><summary>Hint 2</summary>

The base sum of a_i/k is fixed regardless of pairing.

</details>

<details><summary>Hint 3</summary>

Sort remainders and greedily pair smallest with largest to maximize threshold crossings.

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
        long long k;
        cin >> n >> k;
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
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
            long k = sc.nextLong();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
6 3
3 2 7 1 4 8
4 3
2 1 5 6
4 12
0 0 0 0
2 1
1 1
6 10
2 0 0 5 9 4
6 5
5 3 8 6 3 2
```

Expected output:

```
8
4
0
2
1
5
```

