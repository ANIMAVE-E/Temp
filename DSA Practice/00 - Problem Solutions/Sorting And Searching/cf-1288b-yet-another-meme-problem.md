# Yet Another Meme Problem

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: sorting, math, number-theory · Category: Sorting And Searching

> Count pairs a and b, within given limits, where a times b plus a plus b equals a and b written side by side, by simplifying the equation algebraically to a pure condition on b.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1288b-yet-another-meme-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1288b-yet-another-meme-problem

## Problem Statement

Given 2 integers A and B, count the number of pairs of integers a and b, with a between 1 and A and b between 1 and B, such that a times b, plus a, plus b, equals the number formed by writing a and b next to each other, with neither containing a leading zero.

![Writing a and b side by side and comparing that result against a times b plus a plus b reveals which pairs satisfy the required equation.](../images/cf-1288b-yet-another-meme-problem/1786389356794-281748768.png)

*Writing a and b side by side and comparing that result against a times b plus a plus b reveals which pairs satisfy the required equation.*

| Field | Detail |
|---|---|
| Problem Summary | Count pairs a and b, within given limits, where a times b plus a plus b equals a and b written side by side as 1 number. |
| Input | The upper limits A for a and B for b. |
| Output | The total count of valid pairs. |
| Constraints | A and B can be large enough that checking every possible pair directly is far too slow. |
| Requirements | Both a and b must be positive integers within their respective limits, and neither may have a leading 0 in its digit representation. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Algebraic equation simplification, recognizing that writing a and b side by side can be expressed as a times a power of 10 plus b, and that simplifying the given equation using this fact removes a from the condition entirely. |
| Difficulty | Intermediate |
| Tags | Sorting, Math, Number Theory |
| Interview Focus | Recognizing that a concatenation of 2 numbers has a precise algebraic form, and using that to simplify a seemingly complicated equation down to a simple condition on b alone. |

---

## Understand the Problem

Writing a and b side by side is the same as multiplying a by a power of 10 matching the number of digits in b, then adding b. Substituting this into the given equation and simplifying shows that a cancels out completely, leaving a condition purely about b, specifically that b plus 1 must be a power of 10. This means b itself must be a number made entirely of the digit 9 repeated, such as 9, 99, or 999, and whenever b takes 1 of these values, every possible value of a from 1 up to A satisfies the equation.

> **A Simple Way to Picture This**
> 
> Picture the equation collapsing down so that a never actually matters, and only certain very special values of b, those made entirely of nines, ever make the equation true at all.

---

## Understand with Examples

### Example: A equals 1, B equals 9

The only value of b within the limit of 9 that is made entirely of nines is 9 itself. Since every value of a works whenever b equals 9, and a is limited to just 1, exactly 1 pair, a equals 1 and b equals 9, satisfies the equation.

![Only b equal to 9 works within this limit, and pairing it with the single allowed value of a gives exactly 1 valid pair.](../images/cf-1288b-yet-another-meme-problem/1786389359547-423300325.png)

*Only b equal to 9 works within this limit, and pairing it with the single allowed value of a gives exactly 1 valid pair.*

### Example: A equals 3, B equals 99

Within the limit of 99, both 9 and 99 are made entirely of nines, giving 2 valid values of b. Since every value of a from 1 to 3 works with each of these, the total count is 3 times 2, giving 6 valid pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: writing a and b side by side algebraically equals a multiplied by a power of 10 matching b's digit count, plus b itself.  
>   
> Observation 2: substituting this into the given equation and simplifying causes every term involving a to cancel out entirely.  
>   
> Observation 3: what remains is a condition purely on b, specifically that b plus 1 must be an exact power of 10.  
>   
> Observation 4: this means b must be 1 of the numbers 9, 99, 999, and so on, each made entirely of the digit 9.  
>   
> Observation 5: since a never actually appears in the simplified condition, every allowed value of a pairs successfully with every valid value of b.

![The equation simplifies down to a pure condition on b, and every valid b pairs with every possible a.](../images/cf-1288b-yet-another-meme-problem/1786389361375-951165237.png)

*The equation simplifies down to a pure condition on b, and every valid b pairs with every possible a.*

This turns the problem into counting how many numbers made entirely of nines fit within the limit for b, then multiplying that count by the limit for a.

---

## Brute Force Solution

A brute force approach might try every possible pair of a and b directly, constructing the concatenated number for each pair and checking whether it matches the given equation.

### Step by step algorithm

- Try every possible value of a from 1 up to A.
- For each value of a, try every possible value of b from 1 up to B.
- For each pair, construct the number formed by writing a and b side by side.
- Check whether a times b, plus a, plus b, equals this constructed number.
- Count every pair that satisfies the equation.

![Checking every possible pair of a and b directly repeats far more work than recognizing which values of b could ever work at all.](../images/cf-1288b-yet-another-meme-problem/1786389364217-308169601.png)

*Checking every possible pair of a and b directly repeats far more work than recognizing which values of b could ever work at all.*

**python**

```python
def brute_force(A, B):
    count = 0

    for a in range(1, A + 1):
        for b in range(1, B + 1):
            concatenated = int(str(a) + str(b))
            if a * b + a + b == concatenated:
                count += 1

    return count
```

**java**

```java
static long bruteForce(int A, int B) {
    // Try every possible pair of a and b directly, checking the
    // concatenation equation for each one.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int A, int B) {
    // Try every possible pair of a and b directly, checking the
    // concatenation equation for each one.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible pair is checked directly, guaranteeing correctness by exhaustive comparison.
- Constructing the concatenated number explicitly matches the problem's own definition exactly.
- This approach works correctly on tiny limits, but the number of pairs grows with the product of A and B, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible pair of a and b means the number of pairs checked grows with the product of A and B, which becomes completely impractical once either limit approaches the actual problem's guaranteed scale of up to 1 billion.

> **Time and Space Complexity**
> 
> Time: O(A times B), from checking every possible pair directly.  
> Space: O(1) additional space beyond the running count.

This motivates simplifying the equation algebraically first, revealing that only a small, specific set of values for b ever need to be considered at all.

---

## Optimize the Solution

Count how many numbers made entirely of the digit 9, such as 9, 99, and 999, fit within the limit for b, then multiply that count by the limit for a, since every allowed value of a pairs successfully with every such value of b.

![Counting how many all nines numbers fit within the limit for b, then multiplying by the limit for a, replaces checking every possible pair.](../images/cf-1288b-yet-another-meme-problem/1786389365965-448993905.png)

*Counting how many all nines numbers fit within the limit for b, then multiplying by the limit for a, replaces checking every possible pair.*

- Start with a candidate value of 9, and a running count of 0.
- While the candidate value does not exceed the limit for b, increase the running count by 1.
- Extend the candidate value by appending another 9 digit, growing it by a factor of 10 plus 9.
- Repeat until the candidate value exceeds the limit for b.
- Multiply the final running count by the limit for a to get the total number of valid pairs.

---

## Optimized Solution

### Dry run for A equals 3, B equals 99

Starting with the candidate value 9, it fits within the limit of 99, so the count becomes 1, and the candidate grows to 99. That also fits within the limit, so the count becomes 2, and the candidate grows to 999, which exceeds 99, stopping the search. The final count of 2 is multiplied by the limit for a, 3, giving 6 total valid pairs, matching the earlier worked example.

### Why This Works

Since the given equation simplifies algebraically to a condition purely on b, specifically that b plus 1 must be an exact power of 10, every value of b satisfying this is 1 of the numbers made entirely of the digit 9, and there are only as many of these as fit within the limit for b, since they grow by roughly a factor of 10 each time. Because a cancels out of the simplified condition entirely, every allowed value of a from 1 up to the limit pairs successfully with each such value of b, making the total count a simple multiplication.

### Code walkthrough

**python**

```python
def solve(A, B):
    count = 0
    v = 9
    while v <= B:
        count += 1
        v = v * 10 + 9

    return A * count
```

**java**

```java
static long solve(long A, long B) {
    long count = 0;
    long v = 9;
    while (v <= B) {
        count++;
        v = v * 10 + 9;
    }
    return A * count;
}
```

**cpp**

```cpp
long long solve(long long A, long long B) {
    long long count = 0;
    long long v = 9;
    while (v <= B) {
        count++;
        v = v * 10 + 9;
    }
    return A * count;
}
```

---

## Further Optimization (If Possible)

Since there are only about as many numbers made entirely of nines as there are digits in B, the counting loop runs a small, essentially constant number of times regardless of how large B actually is, so this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The number of all nines values below any reasonable limit is inherently tiny, growing only with the number of digits, so this approach is already about as fast as possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(A times B) | O(1) additional space | Correct but completely impractical at the actual problem's guaranteed scale. |
| All nines counting with direct multiplication | O(the number of digits in B) | O(1) additional space | The expected and correct approach, built directly from the simplified equation. |

---

## Key Takeaways

The core idea is that the given equation simplifies algebraically to a condition purely on b, requiring it to be made entirely of the digit 9, and since a cancels out entirely, the final answer is simply the count of such values of b multiplied by the limit for a.

### Common Mistakes

- Attempting to check every pair directly instead of simplifying the equation algebraically first.
- Forgetting that a cancels out of the simplified condition, and mistakenly trying to constrain it further.
- Miscounting how many all nines values fit within the limit for b, off by 1 in either direction.
- Using an integer type too small to hold the final multiplied result at the actual problem's largest scale.

### Edge Cases

| Case | Detail |
|---|---|
| B smaller than 9 | Correctly results in 0 valid values of b, and therefore 0 total pairs. |
| A equal to 1 | Correctly results in exactly as many pairs as there are valid values of b. |
| Both A and B at their largest allowed values | Correctly handled by the same counting and multiplication, staying within a 64 bit result. |
| B exactly equal to an all nines value | Correctly counted as valid, since the limit is inclusive. |

### Interview Tips

This problem rewards translating a concatenation operation into its precise algebraic form before attempting any search, since that translation is often what reveals a simple underlying condition. Clearly explaining why a cancels out of the simplified equation entirely demonstrates careful, confident algebraic manipulation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the equation instead required a times b equals the concatenation, think about how the same substitution approach would lead to a different, though still simplifiable, condition.  
>   
> If they say what if leading zeroes were allowed in b, think about how the set of valid values for b would need to be reconsidered entirely.  
>   
> If they say can you list every valid pair explicitly for small limits, think about how directly enumerating the all nines values already constructs every valid b.

### Interview Follow up Questions

- How would this approach change if the equation instead involved a times b equalling the concatenation, rather than a times b plus a plus b?
- What would change if leading zeroes were allowed in the numbers involved?
- Can you generalize this approach to concatenating 3 numbers together instead of 2?
- How would you verify this simplification is correct without relying on a brute force check for small cases?

### Pattern Connections

- Algebraic equation simplification, a powerful technique for collapsing a seemingly complex condition down to something directly countable.
- Expressing concatenation as a formula, a foundational trick for many digit and number construction problems.
- Recognizing when a variable cancels out entirely, a valuable insight for avoiding unnecessary casework.

> **Complexity Summary**
> 
> The all nines counting with direct multiplication approach runs in O(the number of digits in B) time, using O(1) additional space.

---

## Final Summary

- Pattern: algebraic equation simplification revealing a pure condition on 1 variable.
- Core Idea: the equation simplifies so that a cancels out entirely, requiring only that b plus 1 be an exact power of 10.
- Time: O(the number of digits in B), from counting all nines values.
- Space: O(1) additional space beyond the running count.
- Most Important Observation: every allowed value of a pairs successfully with every valid value of b, since a never actually constrains the equation.
- Interview Difficulty: intermediate, since the algebraic simplification takes real insight even though the final counting is simple.
- One line memory trick: only values of b made entirely of nines ever work, and every a pairs with each of them.

---

# Practice in the code editor

## Problem

You are given two integers A and B. Count the number of pairs (a, b) such that 1 <= a <= A, 1 <= b <= B, and the equation a * b + a + b = conc(a, b) holds.

Here conc(a, b) is the number obtained by writing the decimal digits of b right after the digits of a. For example, conc(12, 23) = 1223 and conc(100, 11) = 10011. The numbers a and b have no leading zeroes.

Since conc(a, b) = a * 10^d + b, where d is the number of digits of b, the equation simplifies to b + 1 = 10^d, so it holds exactly when b consists only of nines (9, 99, 999, ...), for any a. The answer can be larger than 32 bit integers can hold.

Input format: a single line with two integers A and B.

Output format: print a single integer, the number of suitable pairs (a, b).

## Examples

**Example 1**

```
Input:  A = 1, B = 9
Output: 1
```

The only pair is (1, 9): 1 * 9 + 1 + 9 = 19 = conc(1, 9).
**Example 2**

```
Input:  A = 3, B = 99
Output: 6
```

b can be 9 or 99, and a can be 1, 2 or 3, so there are 2 * 3 = 6 pairs. For example 2 * 99 + 2 + 99 = 299 = conc(2, 99).
**Example 3**

```
Input:  A = 1, B = 8
Output: 0
```

No b from 1 to 8 consists only of nines, so there are no pairs.

## Constraints

- `1 <= A, B <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Express writing a and b side by side as a times a power of 10 plus b.

</details>

<details><summary>Hint 2</summary>

Substitute this into the equation and simplify; a cancels out entirely.

</details>

<details><summary>Hint 3</summary>

b must be a number made entirely of the digit 9, such as 9, 99, or 999.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long A, B;
    cin >> A >> B;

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
        long A = sc.nextLong();
        long B = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    A, B = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [A, B] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1 9
```

Expected output:

```
1
```

