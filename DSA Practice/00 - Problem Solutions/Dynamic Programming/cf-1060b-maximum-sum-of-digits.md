# Maximum Sum of Digits

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, math, digit-sum · Category: Dynamic Programming

> Split n into 2 non negative integers summing to n such that the combined digit sum is maximized, using a greedy construction based on the largest all 9s number below n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1060b-maximum-sum-of-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1060b-maximum-sum-of-digits

## Problem Statement

Given a positive integer n, find 2 non negative integers a and b such that a plus b equals n and the sum of their digit sums, the sum of every individual digit in a plus the sum of every individual digit in b, is as large as possible. Print this largest possible digit sum total.

![Splitting n into a number made entirely of 9s and whatever remains avoids wasteful digit carrying, keeping every individual digit sum as large as possible.](../images/cf-1060b-maximum-sum-of-digits/1786305010637-181566264.png)

*Splitting n into a number made entirely of 9s and whatever remains avoids wasteful digit carrying, keeping every individual digit sum as large as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Split n into 2 non negative integers summing to n such that the combined digit sum of both parts is maximized. |
| Input | A single positive integer n. |
| Output | The largest possible combined digit sum achievable by any valid split. |
| Constraints | n up to 1000000000000, a large value requiring careful handling of digit based reasoning. |
| Requirements | Both parts must be non negative and must sum back exactly to n. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy digit construction, choosing the largest all 9s number below n as 1 part, since this avoids the digit carrying that normally wastes potential digit sum during addition. |
| Difficulty | Intermediate |
| Tags | Greedy, Math, Digit Sum |
| Interview Focus | Recognizing that adding 2 numbers together only ever loses digit sum whenever a carry occurs, so choosing a split that avoids as many carries as possible, by using a number made entirely of 9s, directly maximizes the combined digit sum. |

---

## Understand the Problem

Whenever 2 digits are added together and their sum reaches 10 or more, a carry occurs, and this carry always reduces the combined digit sum compared to what the 2 original digits contributed separately, since a carry effectively converts part of that sum into a higher place value digit instead. To maximize the combined digit sum of a and b, the best strategy is to choose a split where as few carries as possible occur during the addition, and the cleanest way to achieve this is to let 1 part be the largest possible number made entirely of the digit 9 that stays below n, since subtracting this from n produces the other part with minimal further carrying.

> **A Simple Way to Picture This**
> 
> Picture wanting to split a pile of coins into 2 smaller piles while keeping the total count of coin faces showing as high as possible. Choosing 1 pile to be an already maximally packed group, all showing the highest possible face value, and letting the leftover form the second pile, avoids wasting potential by unnecessarily merging faces together.

---

## Understand with Examples

### Example: n equals 35

The largest number made entirely of 9s that stays below 35 is 9 itself, a single digit number. Subtracting 9 from 35 gives 26 as the other part. The digit sum of 9 is 9, and the digit sum of 26 is 2 plus 6, which is 8, giving a combined total of 17, matching the expected output.

![Choosing 9 as one part and 26 as the remaining part avoids unnecessary digit carrying, achieving the maximum possible combined digit sum.](../images/cf-1060b-maximum-sum-of-digits/1786305013680-184825830.png)

*Choosing 9 as one part and 26 as the remaining part avoids unnecessary digit carrying, achieving the maximum possible combined digit sum.*

### Example: n equals 10000000000

The largest number made entirely of 9s that stays below 10000000000 is 9999999999, made up of exactly 10 nines. Subtracting this from 10000000000 gives exactly 1 as the other part. The digit sum of 9999999999 is 9 multiplied by 10, which is 90, and the digit sum of 1 is simply 1, giving a combined total of 91, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: whenever adding 2 digits produces a carry, some potential digit sum is effectively lost, since a 2 digit carry result contributes less combined digit value than if no carry had occurred.  
>   
> Observation 2: a number made entirely of the digit 9 already has the maximum possible digit sum for its length, so pairing it as 1 part of the split is a strong starting choice.  
>   
> Observation 3: choosing the largest such all 9s number that stays strictly below n, then letting the remaining leftover form the other part, minimizes how much further carrying needs to happen during the final addition back to n.  
>   
> Observation 4: computing the digit sums of these 2 specific parts and adding them together directly gives the maximum achievable combined digit sum.

![Choosing the largest all 9s number below n as one part, with the leftover forming the other, directly maximizes the combined digit sum.](../images/cf-1060b-maximum-sum-of-digits/1786305015752-668770744.png)

*Choosing the largest all 9s number below n as one part, with the leftover forming the other, directly maximizes the combined digit sum.*

This turns the whole problem into a simple greedy construction, finding the right power of 10 boundary, followed by straightforward digit sum computation on just 2 specific numbers.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every single possible way to split n into 2 non negative integers summing to it, computing the combined digit sum for every single split and tracking the largest one found.

### Step by step algorithm

- For every possible value of a from 0 up to n, compute b as n minus a.
- Compute the digit sum of a and the digit sum of b separately.
- Add these 2 digit sums together to get the combined total for this specific split.
- Track the largest combined total found across every single possible split.

![Directly checking every single possible split works correctly but examines an enormous number of splits unnecessarily, especially for very large values of n.](../images/cf-1060b-maximum-sum-of-digits/1786305018288-954874073.png)

*Directly checking every single possible split works correctly but examines an enormous number of splits unnecessarily, especially for very large values of n.*

**python**

```python
def digit_sum(x):
    return sum(int(d) for d in str(x))


def brute_force(n):
    best = 0
    for a in range(n + 1):
        b = n - a
        best = max(best, digit_sum(a) + digit_sum(b))
    return best
```

**java**

```java
static long bruteForce(long n) {
    // Directly try every single possible split of n, computing the
    // combined digit sum for each one.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(long long n) {
    // Directly try every single possible split of n, computing the
    // combined digit sum for each one.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible value of a, together with its corresponding b, is directly checked as a candidate split.
- The combined digit sum is computed fresh for every single candidate split.
- The largest combined total found across every candidate becomes the final answer.

---

## Analyze the Brute Force

This method is correct but far too slow, since checking every possible value of a directly requires iterating up to n itself, and with n allowed to reach up to 1000000000000, this becomes completely infeasible within any reasonable time limit.

> **Time and Space Complexity**
> 
> Time: O(n times the number of digits in n), entirely impractical for large n.  
> Space: O(1) beyond the loop itself.

The repeated full iteration over every possible split is the clear bottleneck, and recognizing that the optimal split always follows a specific, easily computable pattern avoids needing to check anywhere near this many candidates.

---

## Optimize the Solution

Find the largest number made entirely of the digit 9 that stays strictly below n, use it as 1 part of the split, compute the other part as the remaining leftover, then sum their individual digit sums directly.

- Find the largest power of 10 that is less than or equal to n.
- Subtract 1 from this power of 10 to get a number made entirely of the digit 9, this becomes 1 part of the split.
- Subtract this all 9s number from n to get the other part of the split.
- Compute the digit sum of each part separately and add them together for the final answer.

---

## Optimized Solution

### Dry run for n equals 35

The largest power of 10 that is at most 35 is 10 itself. Subtracting 1 gives 9, the all 9s part of the split. Subtracting 9 from 35 gives 26 as the other part. The digit sum of 9 is simply 9, and the digit sum of 26 is 2 plus 6, which is 8. Adding these together gives 9 plus 8, which is exactly 17, matching the expected output.

### Why This Works

Since a number made entirely of the digit 9 already achieves the maximum possible digit sum for its given number of digits, using it as 1 part of the split, chosen as large as possible while staying below n, ensures that part alone already contributes as much digit sum as it possibly can. Subtracting this from n produces the smallest possible remaining part, which by construction avoids introducing unnecessary additional digits or carrying beyond what is already unavoidable, making this split provably optimal among every possible way to divide n into 2 parts.

![Using the largest all 9s number below n as one part, with the small remaining leftover as the other, provably achieves the maximum combined digit sum.](../images/cf-1060b-maximum-sum-of-digits/1786305020307-22189659.png)

*Using the largest all 9s number below n as one part, with the small remaining leftover as the other, provably achieves the maximum combined digit sum.*

### Code walkthrough

**python**

```python
def digit_sum(x):
    return sum(int(d) for d in str(x))


def solve(n):
    power = 1
    while power * 10 <= n:
        power *= 10

    a = power - 1
    b = n - a
    return digit_sum(a) + digit_sum(b)
```

**java**

```java
static long solve(long n) {
    // Find the largest power of 10 at most n, subtract 1 to get the
    // all 9s part, compute the leftover, and sum their digit sums.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(long long n) {
    // Find the largest power of 10 at most n, subtract 1 to get the
    // all 9s part, compute the leftover, and sum their digit sums.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since finding the largest power of 10 at most n only requires a small number of multiplications proportional to the number of digits in n, and computing a digit sum only requires examining each digit once, this approach already runs in essentially constant time relative to the number of digits in n, far faster than what any approach iterating over actual values of a and b could ever achieve.

> **Why There Is Only One Real Rule Here**
> 
> Once the correct all 9s split point is identified, computing and adding the 2 digit sums directly is already the simplest possible way to arrive at the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every possible split) | O(n times digit count) | O(1) | Correct but far too slow for large values of n. |
| Optimized (greedy all 9s split) | O(number of digits in n) | O(1) | The expected answer, cleanly demonstrating a provably optimal greedy construction. |

---

## Key Takeaways

The core idea is that addition only ever loses digit sum through carrying, so choosing 1 part of the split to be the largest possible number made entirely of the digit 9 below n directly minimizes wasted carrying and maximizes the combined digit sum.

### Common Mistakes

- Attempting to brute force every possible split directly, which becomes far too slow for the largest allowed values of n.
- Choosing the wrong power of 10 boundary, either too large or too small, leading to a suboptimal split.
- Forgetting to handle the digit sum computation correctly for numbers with many digits, especially at the upper end of the allowed constraint range.
- Assuming any arbitrary split would work equally well, without recognizing the specific greedy structure that guarantees optimality.

### Edge Cases

| Case | Detail |
|---|---|
| n itself is already a power of 10 | The all 9s part becomes exactly 1 less than that power of 10, with the leftover part being exactly 1. |
| n is a small single digit number | The optimal split trivially uses that single digit as 1 part and 0 as the other, achieving the digit itself as the answer. |
| n is exactly 1 less than a power of 10, already made entirely of 9s | The optimal split can simply use n itself as 1 part and 0 as the other. |
| n at its maximum allowed constraint, up to 1000000000000 | The digit sum computation and power of 10 search must correctly handle numbers with up to 13 digits. |

### Interview Tips

This problem rewards recognizing the underlying reason digit sum is lost during addition, specifically carrying, and translating this insight directly into a simple, provably optimal greedy construction. Clearly explaining why a number made entirely of 9s is the ideal building block for 1 part of the split demonstrates strong mathematical reasoning applied cleanly to a digit manipulation problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the numbers were required to use a different base instead of base 10, think about how the same core idea would apply using the largest digit in that base instead of 9.  
>   
> If they say can you also output the actual values of a and b achieving the maximum, not just the digit sum, think about directly returning the all 9s part and the computed leftover part.  
>   
> If they say what if you needed to split n into more than 2 parts instead of exactly 2, think about how the greedy all 9s construction would need to be applied repeatedly or restructured for multiple parts.

### Interview Follow up Questions

- How would you also output the actual values of a and b that achieve the maximum digit sum, not just the total itself?
- What changes if the numbers were represented in a different base instead of base 10?
- Can you formally prove why the all 9s split is always optimal, rather than just observing it works on the given examples?
- How would this problem change if n needed to be split into more than 2 parts instead of exactly 2?

### Pattern Connections

- Greedy digit construction problems generally, where building a number out of the largest possible repeated digit often leads to an optimal or near optimal structure.
- Carry based reasoning in addition, a recurring theme in problems involving digit sums or digit manipulation during arithmetic operations.
- Power of 10 boundary identification, a common building block in many digit based number theory problems.

> **Complexity Summary**
> 
> The optimized method runs in O(number of digits in n) time, using O(1) additional space beyond the digit sum computation itself.

---

## Final Summary

- Pattern: greedy digit construction, using the largest all 9s number below n as one part of the split.
- Core Idea: addition only ever loses digit sum through carrying, so minimizing carrying by using an all 9s part maximizes the combined digit sum.
- Time: O(number of digits in n) for the optimized method, compared to O(n) for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: a number made entirely of the digit 9 already has the maximum possible digit sum for its length.
- Interview Difficulty: intermediate, requiring the specific carry based insight behind the greedy construction.
- One line memory trick: split n into the largest all 9s number below it, plus the small leftover, and sum their digit sums.

---

# Practice in the code editor

## Problem

You are given a positive integer n.

Let S(x) be the sum of the digits of x in base 10. For example, S(123) = 1 + 2 + 3 = 6 and S(0) = 0.

Find two integers a and b such that 0 <= a, b <= n, a + b = n and S(a) + S(b) is as large as possible among all such pairs. You only need to print this largest value, not the pair itself.

Note that n can be up to 10^12, so it does not fit into a 32-bit integer and trying every pair is too slow.

Input format: A single line containing the integer n.

Output format: Print a single integer, the largest possible value of S(a) + S(b).

## Examples

**Example 1**

```
Input:  n = 35
Output: 17
```

Choose a = 17 and b = 18. Then S(17) + S(18) = 1 + 7 + 1 + 8 = 17, and no other pair does better.
**Example 2**

```
Input:  n = 10000000000
Output: 91
```

Choose a = 5000000001 and b = 4999999999. Then S(a) + S(b) = 6 + 85 = 91.

## Constraints

- `1 <= n <= 10^12`

## Hints

<details><summary>Hint 1</summary>

Addition loses digit sum whenever a carry occurs.

</details>

<details><summary>Hint 2</summary>

Use the largest number made entirely of 9s that stays below n as one part.

</details>

<details><summary>Hint 3</summary>

The leftover after subtracting this from n forms the other part.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
    cin >> n;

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
        long n = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
35
```

Expected output:

```
17
```
**Test 2**

Input:

```
10000000000
```

Expected output:

```
91
```

