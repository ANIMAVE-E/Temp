# Insomnia cure

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: constructive algorithms, implementation · Category: Constructive Algorithms

> Count how many dragons from 1 to d are divisible by at least one of four given numbers, checking each dragon directly to avoid double counting overlapping causes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-148a-insomnia-cure  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-148a-insomnia-cure

## Problem Statement

The princess counts d dragons, numbered 1 through d. Every k-th dragon gets punched, every l-th dragon gets his tail shut in a door, every m-th dragon gets his paws trampled, and every n-th dragon gets threatened. Count how many dragons out of the d total suffered at least one of these four things.

![A dragon counts as damaged if its position is a multiple of any one of the four given numbers.](../images/cf-148a-insomnia-cure/1786264347782-228829667.png)

*A dragon counts as damaged if its position is a multiple of any one of the four given numbers.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many numbers from 1 to d are divisible by at least one of four given numbers k, l, m, n. |
| Input | Five integers k, l, m, n, and d, each on its own line. |
| Output | A single number, the count of damaged dragons. |
| Constraints | k, l, m, n are each between 1 and 10. d is between 1 and 100000. |
| Requirements | A dragon damaged by more than one cause must still be counted only once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct counting using the divisibility, or modulo, check across a bounded range. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Implementation |
| Interview Focus | Recognizing that with d capped at just 100000, checking every position directly against all four divisors is completely practical, without needing inclusion-exclusion arithmetic. |

---

## Understand the Problem

Every dragon from 1 to d needs to be checked against four separate conditions, being a multiple of k, l, m, or n. A dragon counts once toward the total as long as at least one of these conditions holds, regardless of how many of the four conditions it actually satisfies. Since d is capped at just 100000, checking every single dragon directly against all four divisors is fast enough without needing any more clever counting formula.

> **A Simple Way to Picture This**
> 
> Picture walking down a line of a hundred thousand dragons, and for each one asking four yes or no questions. If the answer to any of the four is yes, that dragon gets added to the tally, and no dragon is ever tallied twice even if several of the answers were yes.

---

## Understand with Examples

### Example: k = 1, l = 2, m = 3, n = 4, d = 12

Since k is 1, every single dragon from 1 to 12 is automatically a multiple of 1, so every one of the 12 dragons is damaged, giving a total of 12, matching the expected output. This matches the note explaining that the pan alone, from every first dragon, was already enough.

![When one of the four numbers is 1, every dragon in the range is automatically counted.](../images/cf-148a-insomnia-cure/1786264349871-864749336.png)

*When one of the four numbers is 1, every dragon in the range is automatically counted.*

### Example: k = 2, l = 3, m = 4, n = 5, d = 24

Checking dragons 1 through 24 one at a time against being a multiple of 2, 3, 4, or 5, dragons 1, 7, 11, 13, 17, 19, and 23 satisfy none of the four conditions and escape unharmed, leaving 24 minus 7, which is 17 dragons damaged, matching both the expected output and the note listing exactly those seven untouched dragons.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since d is capped at just 100000, a direct loop over every dragon from 1 to d is completely feasible within the time limit.  
>   
> Observation 2: for each dragon, checking divisibility by each of the four given numbers using the modulo operation directly tells whether that particular cause applies.  
>   
> Observation 3: a dragon should be counted at most once in the total, regardless of how many of the four conditions it happens to satisfy, so the check should stop as soon as any one condition is found true for that dragon.  
>   
> Observation 4: summing up how many dragons satisfy at least one condition directly gives the final answer.

![Checking each dragon against all four divisibility conditions and counting it once if any condition holds gives the total damaged count.](../images/cf-148a-insomnia-cure/1786264351506-467523982.png)

*Checking each dragon against all four divisibility conditions and counting it once if any condition holds gives the total damaged count.*

This turns the whole problem into a direct loop over every dragon from 1 to d, checking divisibility by each of the four given numbers and counting each qualifying dragon exactly once.

---

## Brute Force Solution

The direct loop described above is already efficient enough given the small constraints, so this section instead considers separately counting multiples of each of the four numbers and summing those counts, to highlight why that naive approach overcounts dragons damaged by more than one cause.

### Step by step algorithm

- Count how many numbers from 1 to d are multiples of k.
- Count how many numbers from 1 to d are multiples of l.
- Count how many numbers from 1 to d are multiples of m.
- Count how many numbers from 1 to d are multiples of n.
- Sum these four separate counts together as the final answer.

![Simply summing the four separate counts of multiples overcounts any dragon that satisfies more than one condition at once.](../images/cf-148a-insomnia-cure/1786264353239-709447696.png)

*Simply summing the four separate counts of multiples overcounts any dragon that satisfies more than one condition at once.*

**python**

```python
def naive(k, l, m, n, d):
    count_k = d // k
    count_l = d // l
    count_m = d // m
    count_n = d // n
    return count_k + count_l + count_m + count_n
```

**java**

```java
static int naive(int k, int l, int m, int n, int d) {
    return d / k + d / l + d / m + d / n;
}
```

**cpp**

```cpp
int naive(int k, int l, int m, int n, int d) {
    return d / k + d / l + d / m + d / n;
}
```

### Why the code is written this way

- Each of the four counts is computed independently using integer division, giving how many multiples of that number exist up to d.
- The four counts are then summed together directly, without accounting for any overlap between them.

---

## Analyze the Brute Force

This naive summing approach is fast, but incorrect, since a dragon that happens to be a multiple of two or more of the given numbers gets counted multiple times in the sum, once for each condition it satisfies, rather than just once as the problem requires.

> **Time and Space Complexity**
> 
> Time: O(1), just four divisions and a sum.  
> Space: O(1).

Tracing through the first example, k = 1, l = 2, m = 3, n = 4, d = 12, the naive sum would give 12 plus 6 plus 4 plus 3, which is 25, far larger than the correct answer of 12, since nearly every dragon is a multiple of more than one of these four small numbers.

---

## Optimize the Solution

Instead of separately counting multiples of each divisor and summing, directly check each individual dragon against all four conditions and count it once if at least one condition holds.

- Initialize a counter to 0.
- Loop through every dragon numbered 1 through d.
- For the current dragon, check whether it is divisible by k, l, m, or n.
- If at least one of these divisibility checks holds true, increment the counter by exactly one, regardless of how many conditions actually hold.
- After the loop finishes, report the counter as the final answer.

---

## Optimized Solution

### Dry run for k = 2, l = 3, m = 4, n = 5, d = 24

Checking dragon 1, it is not divisible by 2, 3, 4, or 5, so it is not counted. Checking dragon 2, it is divisible by 2, so it is counted once. Continuing this check for every dragon up through 24, exactly 17 of them satisfy at least one of the four divisibility conditions, and the remaining 7, namely 1, 7, 11, 13, 17, 19, and 23, satisfy none, matching both the expected output and the problem's own note.

### Why This Works

Checking each dragon individually against all four conditions, and counting it exactly once if any condition holds, directly matches the problem's requirement that overlapping causes should not lead to double counting. Since d is capped at just 100000, this direct check across every dragon runs comfortably within any reasonable time limit.

![Checking every dragon individually and counting it once per qualifying dragon avoids the overcounting that a separate-sum approach would cause.](../images/cf-148a-insomnia-cure/1786264354978-510367819.png)

*Checking every dragon individually and counting it once per qualifying dragon avoids the overcounting that a separate-sum approach would cause.*

### Code walkthrough

**python**

```python
def solve(k, l, m, n, d):
    count = 0
    for i in range(1, d + 1):
        if i % k == 0 or i % l == 0 or i % m == 0 or i % n == 0:
            count += 1
    return count
```

**java**

```java
static int solve(int k, int l, int m, int n, int d) {
    int count = 0;
    for (int i = 1; i <= d; i++) {
        if (i % k == 0 || i % l == 0 || i % m == 0 || i % n == 0) {
            count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
int solve(int k, int l, int m, int n, int d) {
    int count = 0;
    for (int i = 1; i <= d; i++) {
        if (i % k == 0 || i % l == 0 || i % m == 0 || i % n == 0) {
            count++;
        }
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Since k, l, m, and n are each capped at 10, an inclusion-exclusion formula based on least common multiples could compute the answer in constant time instead of looping through every dragon. However, given that d is capped at just 100000, the direct loop already runs instantly, and the inclusion-exclusion formula adds meaningful complexity and risk of subtle sign errors for no practical benefit here.

> **Why There Is Only One Real Rule Here**
> 
> The direct loop already checks exactly the right condition for every dragon exactly once. There is nothing meaningful left to simplify given the small constraints.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Naive (sum of separate counts) | O(1) | O(1) | Fast but incorrect, since it double counts dragons damaged by more than one cause. |
| Optimized (direct per-dragon check) | O(d) | O(1) | The expected answer, simple, correct, and fast enough given the small cap on d. |

---

## Key Takeaways

The core idea is that checking each individual position directly against all given conditions, and counting it once if any condition holds, correctly avoids double counting overlapping causes, and is fast enough whenever the range being checked is small.

### Common Mistakes

- Summing separate counts of multiples for each divisor independently, which double counts any number divisible by more than one of them.
- Using an off-by-one range that excludes d itself or includes 0.
- Forgetting that the modulo check must use logical or across all four conditions, not requiring all four simultaneously.

### Edge Cases

| Case | Detail |
|---|---|
| One of k, l, m, n equals 1 | Every single dragon becomes damaged automatically, giving an answer equal to d. |
| All four numbers equal each other | The answer becomes exactly how many multiples of that single shared number exist up to d. |
| d smaller than all four divisors | No dragon may be damaged at all, giving an answer of 0. |
| All four divisors pairwise share no common factor | Overlap between conditions is minimized, but the direct check still handles this correctly without any special casing. |

### Interview Tips

This problem is a good opportunity to demonstrate awareness of double counting pitfalls when combining several independent conditions with an inclusive or. Explaining why a naive sum of separate counts fails, using a concrete example, shows a clear understanding of set overlap.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if d were much larger, in the billions, think about switching to an inclusion-exclusion formula based on least common multiples instead of a direct loop.  
>   
> If they say can you avoid double counting without looping through every dragon, think about how inclusion-exclusion systematically adds and subtracts counts of overlapping multiples.  
>   
> If they say what if there were many more than four conditions, think about how a direct per-position loop scales more gracefully than an inclusion-exclusion formula, which grows exponentially with the number of conditions.

### Interview Follow up Questions

- How would you solve this efficiently if d could be as large as a billion?
- Can you derive the inclusion-exclusion formula for exactly four overlapping conditions?
- What changes if you needed to report exactly how many dragons were damaged by all four causes simultaneously, rather than at least one?
- How would this approach scale if there were dozens of divisibility conditions instead of just four?

### Pattern Connections

- Direct range counting problems, where checking each position individually against a set of conditions is fast enough for small bounds.
- Inclusion-exclusion counting problems, useful when the range becomes too large for a direct loop.
- Overlap-aware counting problems generally, where combining independent conditions with an inclusive or risks double counting if not handled carefully.

> **Complexity Summary**
> 
> The optimized method runs in O(d) time and O(1) space, comfortably fast given the cap of 100000 on d.

---

## Final Summary

- Pattern: direct counting using the divisibility, or modulo, check across a bounded range.
- Core Idea: check each dragon individually against all four conditions and count it once if any condition holds, avoiding double counting.
- Time: O(d) for the optimized method, O(1) for the naive but incorrect summing approach.
- Space: O(1) for both approaches.
- Most Important Observation: summing separate counts of multiples double counts any number divisible by more than one divisor.
- Interview Difficulty: easy, a good warm up problem for reasoning about overlapping conditions.
- One line memory trick: check once per dragon, count once per dragon, never per condition.

---

# Practice in the code editor

## Problem

One dragon. Two dragons. Three dragons, the princess was counting. She had trouble falling asleep, and she got bored of counting lambs when she was nine.

Just counting dragons was boring as well, so she entertained herself as best she could. Tonight she imagined that all dragons were here to steal her, and she was fighting them off. Every k-th dragon got punched in the face with a frying pan. Every l-th dragon got his tail shut into the balcony door. Every m-th dragon got his paws trampled with sharp heels. Finally, she threatened every n-th dragon to call her mom, and he withdrew in panic.

How many imaginary dragons suffered moral or physical damage if the princess counted a total of d dragons?

The dragons are numbered 1, 2, ..., d. Dragon number i is damaged if i is divisible by at least one of k, l, m and n. A dragon hit in several ways is still counted only once.

Input format: The input consists of five lines, each with one integer: k, l, m, n and d, in that order.

Output format: Print one integer, the number of damaged dragons.

## Examples

**Example 1**

```
Input:  k = 1, l = 2, m = 3, n = 4, d = 12
Output: 12
```

Every number is divisible by 1, so all 12 dragons are punched with the frying pan and the answer is 12.
**Example 2**

```
Input:  k = 2, l = 3, m = 4, n = 5, d = 24
Output: 17
```

Among 1 to 24 the dragons divisible by none of 2, 3, 4, 5 are 1, 7, 11, 13, 17, 19 and 23, which is 7 dragons. The other 24 - 7 = 17 dragons are damaged.

## Constraints

- `1 <= k, l, m, n <= 10`
- `1 <= d <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Since d is small, check every dragon from 1 to d directly.

</details>

<details><summary>Hint 2</summary>

A dragon counts once if it satisfies at least one of the four divisibility conditions.

</details>

<details><summary>Hint 3</summary>

Do not sum separate counts of multiples for each divisor, since that double counts overlapping dragons.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k, l, m, n, d;
    cin >> k >> l >> m >> n >> d;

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
        int k = sc.nextInt(), l = sc.nextInt(), m = sc.nextInt(), n = sc.nextInt(), d = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    k = int(input())
    l = int(input())
    m = int(input())
    n = int(input())
    d = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n').map(Number);
const [k, l, m, n, d] = lines;

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
2
3
4
12
```

Expected output:

```
12
```
**Test 2**

Input:

```
2
3
4
5
24
```

Expected output:

```
17
```

