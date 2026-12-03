# Buy a Shovel

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Find the minimum number of shovels priced at k burles each so the total can be paid exactly using 10 burle coins and one coin of r burles, by checking the last digit of the total cost.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-732a-buy-a-shovel  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-732a-buy-a-shovel

## Problem Statement

A shovel costs k burles. Polycarp has an unlimited number of 10 burle coins and exactly one coin worth r burles, where r is between 1 and 9. Find the minimum number of shovels he must buy so that the total cost can be paid exactly, without any change, using only his available coins.

![The total cost must be payable using only 10 burle coins plus at most the single r burle coin, with no change left over.](../images/cf-732a-buy-a-shovel/1786264450747-720473723.png)

*The total cost must be payable using only 10 burle coins plus at most the single r burle coin, with no change left over.*

| Field | Detail |
|---|---|
| Problem Summary | Find the smallest positive number of shovels such that their total cost can be paid exactly using 10 burle coins and at most one coin of r burles. |
| Input | Two integers k and r, the price of a shovel and the odd coin denomination. |
| Output | The minimum number of shovels, always between 1 and 10. |
| Constraints | k is between 1 and 1000, r is between 1 and 9. |
| Requirements | At least one shovel must be bought. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct search over a tiny fixed range using the last digit, that is, the value modulo 10. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that paying without change depends only on the last digit of the total cost, and that trying every count from 1 to 10 is guaranteed to find an answer. |

---

## Understand the Problem

Since Polycarp has unlimited 10 burle coins, any amount that is an exact multiple of 10 can always be paid exactly using only those coins. If the total cost is not a multiple of 10, the only way to pay exactly is if the last digit of the total cost happens to equal r, since then the single r burle coin covers exactly that remainder and the rest is covered by 10 burle coins. Buying exactly 10 shovels always works, since the last digit of the total cost cycles through every possible value as the shovel count increases, so trying counts from 1 up to 10 is guaranteed to find the true minimum.

> **A Simple Way to Picture This**
> 
> Picture the total cost as ending in some particular digit. Polycarp can only cleanly pay if that last digit is either 0, using only his 10 burle coins, or exactly matches the value of his one odd coin. Trying successively more shovels, the last digit keeps changing until it eventually lands on one of these two workable values.

---

## Understand with Examples

### Example: k = 117, r = 3

Buying 1 shovel costs 117, ending in 7, not 0 and not matching r = 3. Buying 2 costs 234, ending in 4. Continuing this way, buying 9 shovels costs 1053, ending in 3, which matches r = 3 exactly, so paying works using 10 burle coins plus the one 3 burle coin. No smaller count of shovels produces a total ending in 0 or 3, so 9 is the minimum, matching the expected output.

![Trying successively more shovels changes the last digit of the total cost until it matches either 0 or the value of the odd coin.](../images/cf-732a-buy-a-shovel/1786264452670-245150906.png)

*Trying successively more shovels changes the last digit of the total cost until it matches either 0 or the value of the odd coin.*

### Example: k = 237, r = 7

Buying just 1 shovel already costs 237, ending in 7, which matches r = 7 exactly, so Polycarp can pay immediately with 10 burle coins plus his one 7 burle coin, giving a minimum of 1, matching the expected output.

### Example: k = 15, r = 2

Buying 1 shovel costs 15, ending in 5, matching neither 0 nor 2. Buying 2 shovels costs 30, ending in 0, which can be paid exactly using only 10 burle coins, giving a minimum of 2, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any total cost that is a multiple of 10 can always be paid exactly using only 10 burle coins, requiring no change at all.  
>   
> Observation 2: any total cost whose last digit exactly matches r can be paid exactly using 10 burle coins for the rest, plus the single r burle coin for that remaining digit.  
>   
> Observation 3: the last digit of the total cost as the shovel count increases from 1 upward cycles through a repeating pattern, and since there are only 10 possible last digits, trying counts from 1 through 10 is guaranteed to find a working count.  
>   
> Observation 4: the very first count, starting from 1, that produces a total cost ending in either 0 or r is the answer, since counts are being tried in increasing order.

![Trying every shovel count from 1 through 10 and checking the last digit of the total cost against 0 or r finds the minimum directly.](../images/cf-732a-buy-a-shovel/1786264454299-429800332.png)

*Trying every shovel count from 1 through 10 and checking the last digit of the total cost against 0 or r finds the minimum directly.*

This turns the whole problem into a tiny direct search, trying shovel counts starting from 1, and stopping as soon as the last digit of the total cost matches either 0 or r.

---

## Brute Force Solution

Since the range to search is already tiny, at most 10 possible counts, the direct search described above is itself already the natural and simplest approach, so this section presents it directly as the brute force starting point.

### Step by step algorithm

- Try every shovel count n starting from 1 up through 10.
- For each count, compute the total cost as n multiplied by k.
- Check the last digit of this total cost, using the remainder when divided by 10.
- If that last digit is exactly 0 or exactly equal to r, this count works.
- Report the first, smallest count found where this condition holds.

![Checking each candidate count in increasing order and stopping at the first one that works directly finds the minimum.](../images/cf-732a-buy-a-shovel/1786264455827-356187387.png)

*Checking each candidate count in increasing order and stopping at the first one that works directly finds the minimum.*

**python**

```python
def solve(k, r):
    for n in range(1, 11):
        last_digit = (n * k) % 10
        if last_digit == 0 or last_digit == r:
            return n
    return 10
```

**java**

```java
static int solve(int k, int r) {
    for (int n = 1; n <= 10; n++) {
        int lastDigit = (n * k) % 10;
        if (lastDigit == 0 || lastDigit == r) {
            return n;
        }
    }
    return 10;
}
```

**cpp**

```cpp
int solve(int k, int r) {
    for (int n = 1; n <= 10; n++) {
        int lastDigit = (n * k) % 10;
        if (lastDigit == 0 || lastDigit == r) {
            return n;
        }
    }
    return 10;
}
```

### Why the code is written this way

- Every candidate count from 1 through 10 is tried in increasing order, guaranteeing the first success found is the true minimum.
- The last digit of the total cost is computed using the remainder when divided by 10, which is exactly what determines whether payment without change is possible.
- The search is guaranteed to succeed by count 10, since 10 shovels always produces a total cost that is an exact multiple of 10.

---

## Analyze the Brute Force

This method is already both correct and optimal, since the search space itself is inherently tiny, capped at exactly 10 possible counts, and every count is checked in constant time using simple arithmetic.

> **Time and Space Complexity**
> 
> Time: O(1), since at most 10 iterations are ever needed.  
> Space: O(1).

There is no meaningful inefficiency to analyze here, since the problem's own guarantee that buying 10 shovels always works caps the search at a small constant number of iterations.

---

## Optimize the Solution

Since the brute force approach above is already optimal given the tiny fixed search space, this section confirms there is no further algorithmic restructuring needed, and instead focuses on why exactly 10 iterations is the correct guaranteed bound.

- Recognize that the last digit of n times k, as n increases by 1 each step, changes by the last digit of k each time, modulo 10.
- Since there are only 10 possible last digits in total, cycling through 10 consecutive values of n is guaranteed to eventually produce every possible last digit at least once.
- Because 0 is always among those 10 possible last digits reached, a working count is always found by n equals 10 at the very latest.
- Therefore checking counts 1 through 10 directly is both necessary and sufficient.

---

## Optimized Solution

### Dry run for k = 117, r = 3

Checking n = 1 through n = 8 in turn, the last digits of the total costs are 7, 4, 1, 8, 5, 2, 9, 6, none of which equal 0 or 3. At n = 9, the total cost is 1053, ending in 3, which matches r exactly, so the search stops here and reports 9, matching the expected output.

### Why This Works

Since payment without change is possible exactly when the last digit of the total cost is either 0, covered entirely by 10 burle coins, or equals r, covered by 10 burle coins plus the single r burle coin, checking the last digit of each candidate total cost directly answers the question. Trying counts in increasing order from 1 guarantees the first success found is the true minimum.

![The last digit of the total cost determines exactly whether payment without change is possible for that candidate count.](../images/cf-732a-buy-a-shovel/1786264457421-878347051.png)

*The last digit of the total cost determines exactly whether payment without change is possible for that candidate count.*

### Code walkthrough

**python**

```python
def solve(k, r):
    for n in range(1, 11):
        last_digit = (n * k) % 10
        if last_digit == 0 or last_digit == r:
            return n
    return 10
```

**java**

```java
static int solve(int k, int r) {
    for (int n = 1; n <= 10; n++) {
        int lastDigit = (n * k) % 10;
        if (lastDigit == 0 || lastDigit == r) {
            return n;
        }
    }
    return 10;
}
```

**cpp**

```cpp
int solve(int k, int r) {
    for (int n = 1; n <= 10; n++) {
        int lastDigit = (n * k) % 10;
        if (lastDigit == 0 || lastDigit == r) {
            return n;
        }
    }
    return 10;
}
```

---

## Further Optimization (If Possible)

Since the search space is already a fixed constant of at most 10 iterations, there is no meaningful further optimization possible. A closed form could theoretically compute the answer directly using modular arithmetic on the last digit of k, but given how tiny the loop already is, this would only add complexity without any real performance benefit.

> **Why There Is Only One Real Rule Here**
> 
> The condition for paying without change is a single, simple check on the last digit of the total cost. Once that check is applied across the guaranteed small range of candidate counts, there is nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Direct search over counts 1 to 10 | O(1) | O(1) | The expected answer, already optimal given the guaranteed tiny search space. |

---

## Key Takeaways

The core idea is that paying without change depends entirely on the last digit of the total cost, and since buying 10 shovels always guarantees a total cost ending in 0, trying shovel counts from 1 through 10 in order is guaranteed to find the true minimum.

### Common Mistakes

- Forgetting that buying 10 shovels always works, and failing to cap the search loop correctly.
- Checking the total cost itself against 0 rather than checking only its last digit.
- Starting the search from 0 shovels instead of 1, violating the requirement to buy at least one shovel.

### Edge Cases

| Case | Detail |
|---|---|
| k already ends in 0 | One shovel alone is enough, since its cost is already a multiple of 10. |
| k already ends in r | One shovel alone is enough, since the single odd coin covers the remainder immediately. |
| No count under 10 works | The answer becomes exactly 10, since that count is always guaranteed to work. |
| r equals a digit that never appears among counts 1 through 9 | Also resolved safely by the guaranteed fallback of count 10. |

### Interview Tips

This problem rewards recognizing that payment without change is purely a question about the last digit of the total cost, not the full value itself. Explaining clearly why exactly 10 candidate counts are sufficient, tied to there being only 10 possible last digits, demonstrates solid modular arithmetic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were two odd coins instead of just one, think about how the reachable last digit set would need to expand to include sums of the two coin values as well.  
>   
> If they say can you compute the answer without any loop at all, think about deriving a closed form based on the last digit of k and the value of r directly.  
>   
> If they say what if the coin denominations were not fixed at 10, think about how the search range and the modulo base would both need to change accordingly.

### Interview Follow up Questions

- Can you derive a closed form formula for the answer without looping at all?
- What changes if Polycarp had two different odd denomination coins instead of just one?
- How would this generalize if the large coin denomination were something other than 10?
- What is the maximum possible answer across all valid inputs, and why is it exactly 10?

### Pattern Connections

- Modular arithmetic search problems, where only the remainder relative to some base actually matters.
- Bounded brute force problems, where a guaranteed small search space makes an exhaustive check both correct and efficient.
- Coin and change making problems generally, where reachability depends on combinations of a few fixed denominations.

> **Complexity Summary**
> 
> The solution runs in O(1) time and O(1) space, since the search space is capped at a fixed 10 iterations.

---

## Final Summary

- Pattern: direct search over a tiny fixed range using the last digit, that is, the value modulo 10.
- Core Idea: payment without change is possible exactly when the last digit of the total cost is 0 or equals r, and buying 10 shovels always guarantees a working total.
- Time: O(1), since at most 10 candidate counts are ever checked.
- Space: O(1).
- Most Important Observation: only the last digit of the total cost determines whether payment without change is possible.
- Interview Difficulty: easy, a clean warm up problem for modular arithmetic reasoning.
- One line memory trick: check the last digit against 0 or r, and 10 always works as the final fallback.

---

# Practice in the code editor

## Problem

Polycarp urgently needs a shovel! He comes to the shop and chooses an appropriate one. The shovel that Polycarp chooses is sold for k burles. Assume that there is an unlimited number of such shovels in the shop.

In his pocket Polycarp has an unlimited number of 10 burle coins and exactly one coin of r burles (1 <= r <= 9).

What is the minimum number of shovels Polycarp has to buy so that he can pay for the purchase without any change? It is obvious that he can pay for 10 shovels without any change (by paying the required amount with 10 burle coins and not using the coin of r burles). But perhaps he can buy fewer shovels and pay without any change.

Notes:
- Polycarp must buy at least one shovel.
- He may pay using only 10 burle coins, or using 10 burle coins together with the single r burle coin. He cannot use the r burle coin more than once.

Input format:
The only line contains two integers k and r separated by a space: the price of one shovel and the value of the special coin.

Output format:
Print a single integer, the minimum number of shovels Polycarp has to buy so that he can pay for them without any change.

## Examples

**Example 1**

```
Input:  k = 117, r = 3
Output: 9
```

9 shovels cost 9 * 117 = 1053 burles, which Polycarp pays with 105 coins of 10 burles and the 3 burle coin. For 1 to 8 shovels the cost ends in 7, 4, 1, 8, 5, 2, 9 or 6, so it can be paid neither with 10 burle coins alone nor with the 3 burle coin added.
**Example 2**

```
Input:  k = 237, r = 7
Output: 1
```

One shovel costs 237 burles, which is paid with 23 coins of 10 burles and the 7 burle coin.
**Example 3**

```
Input:  k = 15, r = 2
Output: 2
```

One shovel costs 15 burles, which ends in 5, so it cannot be paid exactly. Two shovels cost 30 burles, which is paid with three 10 burle coins.

## Constraints

- `1 <= k <= 1000`
- `1 <= r <= 9`

## Hints

<details><summary>Hint 1</summary>

Payment without change is possible only when the last digit of the total cost is 0 or equals r.

</details>

<details><summary>Hint 2</summary>

Buying 10 shovels always produces a total cost ending in 0, so a working count is always found by 10.

</details>

<details><summary>Hint 3</summary>

Try counts from 1 through 10 in order and stop at the first one that works.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k, r;
    cin >> k >> r;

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
        int k = sc.nextInt(), r = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    k, r = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [k, r] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
117 3
```

Expected output:

```
9
```
**Test 2**

Input:

```
237 7
```

Expected output:

```
1
```
**Test 3**

Input:

```
15 2
```

Expected output:

```
2
```

