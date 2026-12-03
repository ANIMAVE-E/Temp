# Equalize Prices Again

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: sorting, math, arithmetic · Category: Sorting And Searching

> Find the smallest single shared price for n goods so the new total revenue is at least the original total, using a direct ceiling division of the sum by the count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1234a-equalize-prices-again  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1234a-equalize-prices-again

## Problem Statement

Given the prices of n goods, choose a single new price to apply to every good so that the total revenue from selling all of them at this new price is at least as much as the total revenue from their original prices. Find the smallest such price.

![Replacing every good's original price with 1 shared price, chosen as small as possible while keeping the total revenue at least as high as before.](../images/cf-1234a-equalize-prices-again/1786389710302-50376874.png)

*Replacing every good's original price with 1 shared price, chosen as small as possible while keeping the total revenue at least as high as before.*

| Field | Detail |
|---|---|
| Problem Summary | Find the smallest single price for all n goods so their new total revenue is at least their original total revenue. |
| Input | The list of n original prices. |
| Output | The minimum possible single price achieving this. |
| Constraints | The number of goods and their prices stay within a range where a direct formula is expected rather than heavy computation. |
| Requirements | Every good must be sold at exactly the same new price, and the new total must be at least the original total. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Ceiling division, recognizing that the total revenue at a shared price is simply that price multiplied by the count of goods, reducing the entire problem to finding the smallest price meeting a total sum requirement. |
| Difficulty | Beginner |
| Tags | Sorting, Math, Arithmetic |
| Interview Focus | Recognizing that selling every good at 1 shared price turns the total revenue into a simple multiplication, and that meeting or exceeding a target sum with a multiplication directly calls for a ceiling division. |

---

## Understand the Problem

Selling all n goods at a single shared price gives a total revenue of that price multiplied by n. For this total to be at least the sum of the original prices, the shared price must be at least the original sum divided by n. Since prices must be whole numbers, the smallest valid price is this division rounded up to the next whole number whenever it does not divide evenly.

> **A Simple Way to Picture This**
> 
> Picture spreading the original total revenue evenly across every good, and rounding up just enough to make sure nothing is lost in that spreading, since prices cannot be fractional.

---

## Understand with Examples

### Example: prices 1, 2, 3

The original total is 6, spread across 3 goods. Dividing 6 by 3 gives exactly 2, with nothing left over, so the smallest valid shared price is 2, since selling all 3 goods at 2 gives a new total of exactly 6, matching the original.

![Spreading the original total of 6 evenly across 3 goods gives a shared price of exactly 2, with nothing left over.](../images/cf-1234a-equalize-prices-again/1786389712610-171702301.png)

*Spreading the original total of 6 evenly across 3 goods gives a shared price of exactly 2, with nothing left over.*

### Example: prices 1, 2, 3, 4, 5

The original total is 15, spread across 5 goods. Dividing 15 by 5 gives exactly 3, so the smallest valid shared price is 3. If instead the total were 16 across the same 5 goods, dividing gives 3 with a remainder, requiring the price to round up to 4, since 3 alone would total only 15, falling short.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the new total revenue at a shared price is simply that price multiplied by the number of goods.  
>   
> Observation 2: this new total must be at least the original sum of prices.  
>   
> Observation 3: dividing the original sum by the number of goods gives the smallest price that would work if fractional prices were allowed.  
>   
> Observation 4: since prices must be whole numbers, rounding this division up to the next whole number, whenever it does not divide evenly, gives the true smallest valid price.  
>   
> Observation 5: this reduces the entire problem to computing 1 sum and 1 division.

![The smallest valid shared price is exactly the original total divided by the number of goods, rounded up when needed.](../images/cf-1234a-equalize-prices-again/1786389714334-623645850.png)

*The smallest valid shared price is exactly the original total divided by the number of goods, rounded up when needed.*

This turns the problem into computing the sum of the original prices and dividing it by the count of goods, rounding up as needed.

---

## Brute Force Solution

A brute force approach might try every possible candidate price starting from 1 upward, computing the new total revenue for each candidate and stopping at the first one that meets or exceeds the original total.

### Step by step algorithm

- Compute the sum of the original prices once.
- Start with a candidate price of 1.
- Compute the new total revenue for this candidate, the candidate multiplied by the number of goods.
- If this new total is at least the original sum, report this candidate as the answer.
- Otherwise, increase the candidate by 1 and repeat.

![Trying every candidate price one at a time repeats work that a single division can replace directly.](../images/cf-1234a-equalize-prices-again/1786389716065-446094905.png)

*Trying every candidate price one at a time repeats work that a single division can replace directly.*

**python**

```python
def brute_force(a):
    n = len(a)
    total = sum(a)

    price = 1
    while price * n < total:
        price += 1

    return price
```

**java**

```java
static long bruteForce(int[] a) {
    // Try every candidate price starting from 1, checking whether
    // the resulting total meets or exceeds the original sum.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    // Try every candidate price starting from 1, checking whether
    // the resulting total meets or exceeds the original sum.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

### Why the code is written this way

- Every candidate price is checked directly, guaranteeing correctness by exhaustive search.
- Stopping at the first candidate that meets the requirement matches the goal of finding the smallest valid price.
- This approach works correctly, but incrementing 1 candidate at a time repeats work that a direct division already computes instantly.

---

## Analyze the Brute Force

Trying every candidate price 1 at a time means the number of candidates checked grows with the size of the original sum divided by the number of goods, which is unnecessary work when the exact answer can be computed directly through division.

> **Time and Space Complexity**
> 
> Time: O(the final answer's magnitude), from incrementing 1 candidate at a time.  
> Space: O(1) additional space beyond the running candidate.

This motivates replacing the incremental search with a single direct ceiling division.

---

## Optimize the Solution

Compute the sum of the original prices, then divide that sum by the number of goods, rounding the result up to the next whole number whenever the division does not come out even.

![A single ceiling division, computed directly from the total sum and the count of goods, replaces the entire incremental search.](../images/cf-1234a-equalize-prices-again/1786389717721-398952007.png)

*A single ceiling division, computed directly from the total sum and the count of goods, replaces the entire incremental search.*

- Compute the sum of every original price.
- Divide this sum by the number of goods.
- If the division leaves no remainder, this quotient is already the answer.
- If the division leaves a remainder, round the quotient up by 1 to account for it.
- Report the resulting value as the minimum valid shared price.

---

## Optimized Solution

### Dry run for prices 1, 2, 3, 4, 5

The sum of these prices is 15, and dividing by 5 goods gives exactly 3, with no remainder, so the answer is 3 directly. If 1 more good with price 1 were added, making 6 goods summing to 16, dividing 16 by 6 gives 2 with a remainder of 4, so the answer rounds up to 3 in that case as well, since 2 alone would total only 12, short of 16.

### Why This Works

Since the new total revenue at a shared price is exactly that price multiplied by the number of goods, requiring this total to meet or exceed the original sum is exactly the same as requiring the price to be at least the original sum divided by the number of goods. Because prices must be whole numbers, the smallest value satisfying this is the ceiling of that division, computed directly by adding just enough to force the division to round upward whenever a remainder exists.

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    total = sum(a)
    return (total + n - 1) // n
```

**java**

```java
static long solve(int[] a) {
    int n = a.length;
    long total = 0;
    for (int v : a) total += v;
    return (total + n - 1) / n;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    int n = a.size();
    long long total = 0;
    for (int v : a) total += v;
    return (total + n - 1) / n;
}
```

---

## Further Optimization (If Possible)

Since the answer is computed using a single sum and a single division, both taking time proportional only to reading the input itself, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every original price must be read at least once to compute the sum, which is already the minimum work required, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (increment candidate price 1 at a time) | O(the final answer's magnitude) | O(1) additional space | Correct but unnecessary work compared to a direct division. |
| Direct ceiling division | O(number of goods), from summing the prices | O(1) additional space | The expected and correct approach, computed directly from the sum and count. |

---

## Key Takeaways

The core idea is that the smallest valid shared price is exactly the ceiling of the original total divided by the number of goods, since the new total revenue is simply that price multiplied by the count.

### Common Mistakes

- Using ordinary integer division instead of rounding up, missing the extra unit needed when a remainder exists.
- Forgetting to sum the original prices correctly before dividing.
- Using a numeric type too small to hold the sum at the actual problem's largest scale.
- Assuming the answer must be an existing price from the original list, when it is actually derived purely from the total and the count.

### Edge Cases

| Case | Detail |
|---|---|
| A single good | Correctly results in that good's own original price as the answer. |
| The sum divides evenly by the number of goods | Correctly results in the exact quotient, with no rounding needed. |
| Every good already priced the same | Correctly results in that shared price as the answer directly. |
| The largest allowed number of goods, each at the largest allowed price | Correctly handled by the same formula, staying within a safe numeric range. |

### Interview Tips

This problem rewards recognizing that a seemingly pricing focused question reduces directly to a single ceiling division once the revenue requirement is expressed algebraically. Clearly explaining why rounding up, rather than down, is required demonstrates careful attention to the whole number constraint.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if fractional prices were allowed, think about how the answer would simplify to the exact division with no rounding needed at all.  
>   
> If they say what if the new total needed to strictly exceed the original rather than merely match it, think about how the ceiling division would need a small adjustment for the case of an exact match.  
>   
> If they say can you find the maximum shared price instead under some upper total limit, think about how the same reasoning would apply using floor division instead of ceiling.

### Interview Follow up Questions

- How would the answer change if fractional prices were allowed instead of only whole numbers?
- What would change if the new total needed to strictly exceed the original total, rather than merely match or exceed it?
- How would you find the maximum shared price allowed under some given total revenue limit instead?
- How would you adapt this approach if different goods needed different scaling factors applied to their shared price?

### Pattern Connections

- Ceiling division, a foundational arithmetic technique for meeting a minimum total using whole number units.
- Reducing a pricing or allocation problem to a single sum and division, a widely applicable simplification technique.
- Recognizing when a direct formula replaces an entire search, a valuable general problem solving instinct.

> **Complexity Summary**
> 
> The direct ceiling division approach runs in O(number of goods) time, from summing the original prices, using O(1) additional space.

---

## Final Summary

- Pattern: ceiling division applied to a total sum requirement.
- Core Idea: the smallest valid shared price is the original total divided by the number of goods, rounded up.
- Time: O(number of goods), from computing the sum.
- Space: O(1) additional space beyond the running sum.
- Most Important Observation: the new total revenue is simply the shared price multiplied by the number of goods.
- Interview Difficulty: beginner, a clean introduction to ceiling division reasoning.
- One line memory trick: divide the total by the count, and round up if anything is left over.

---

# Practice in the code editor

## Problem

You are both a shop keeper and a shop assistant at a small shop. You have n goods, and the i-th good costs a_i coins.

You got tired of remembering the price of each product, so you decided to set the same price for all n goods. However, you do not want to lose any money, so the new price must be chosen so that the sum of the new prices is not less than the sum of the initial prices. That is, if you sell all n goods for the new price, you receive at least as much money as if you sold them for their initial prices.

On the other hand, you do not want to lose customers because of high prices, so among all suitable prices you choose the minimum one. Find the minimum possible equal price for all n goods. The price must be an integer.

The original Codeforces problem has several queries per input; here the input contains a single query.

Input format: The first line contains an integer n, the number of goods. The second line contains n integers a_1, a_2, ..., a_n, the prices of the goods.

Output format: Print a single integer, the minimum possible equal price.

## Examples

**Example 1**

```
Input:  n = 3, a = [1,2,3]
Output: 2
```

The initial total is 1 + 2 + 3 = 6. With price 2 the new total is 3 * 2 = 6, which is enough, while price 1 gives only 3.
**Example 2**

```
Input:  n = 5, a = [1,2,3,4,5]
Output: 3
```

The initial total is 15, and 5 * 3 = 15 is the smallest multiple of 5 that is at least 15.
**Example 3**

```
Input:  n = 4, a = [1,1,1,1]
Output: 1
```

All goods already cost 1, and price 1 keeps the total at 4.

## Constraints

- `1 <= n <= 100`
- `1 <= a_i <= 10^7`

## Hints

<details><summary>Hint 1</summary>

The new total revenue is the shared price multiplied by the number of goods.

</details>

<details><summary>Hint 2</summary>

This total must be at least the sum of the original prices.

</details>

<details><summary>Hint 3</summary>

Divide the sum by the count, rounding up whenever it does not divide evenly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
```

Expected output:

```
2
```

