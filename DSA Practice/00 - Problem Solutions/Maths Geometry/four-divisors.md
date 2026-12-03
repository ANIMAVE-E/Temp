# Four Divisors

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: math, number theory, arrays · Category: Maths Geometry

> Brute force to optimized: testing every possible divisor versus pairing divisors up to the square root with an early exit.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/four-divisors  
Code editor: https://algorithmxlr8.io/solve-dsa/four-divisors

## 1. Problem Statement

**Problem Summary:** For every number in the array that has exactly four divisors, add up those four divisors. Return the grand total, or 0 if no number qualifies.

| Aspect | Detail |
|---|---|
| Input | An array nums of up to 10^4 values, each between 1 and 10^5 |
| Output | The sum of all divisors of the values that have exactly four divisors |
| Key Insight | Divisors pair up as d and x / d, so scanning d up to sqrt(x) finds all of them |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Exactly four divisors" | Count divisors with the square root trick |
| Many independent numbers | Handle each value on its own and add the results |
| Values up to 10^5 | sqrt(10^5) is about 316, so a per number scan is cheap |

---

## 3. Understand the Problem

Each number is handled on its own. For a value x we need two things: how many divisors it has and their sum. If the count is exactly 4, the sum goes into the answer; otherwise x contributes nothing. Duplicates count separately, so [21,21] contributes 32 twice.

> **Analogy: Arranging Chairs in Rectangles**
> 
> The divisors of x are the side lengths of every rectangle you can make with x chairs. Each rectangle has a short side and a long side, and the short side is never longer than sqrt(x). So you only need to try short sides up to sqrt(x), and each one tells you the long side for free.

---

## 4. Understand with Examples

### Example: nums = [21,4,7]

21 = 1 * 21 = 3 * 7 gives the four divisors 1, 3, 7, 21 with sum 32. 4 has divisors 1, 2, 4 and 7 has 1, 7, so neither counts. The answer is 32.

### Example: nums = [8,6]

8 = 1 * 8 = 2 * 4 gives 1, 2, 4, 8 with sum 15. 6 = 1 * 6 = 2 * 3 gives 1, 2, 3, 6 with sum 12. The answer is 27.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If d divides x, then x / d divides x too, and one of the two is at most sqrt(x).  
>   
> Observation 2: When d * d = x the pair collapses to one divisor, which is why perfect squares have an odd count and can never have exactly four.  
>   
> Observation 3: A number has exactly four divisors only when it is p * q for two different primes or p^3 for a prime p, so the scan can stop as soon as a fifth divisor appears.

So for each value we scan d up to sqrt(x), collect divisors in pairs, and break out early once the count passes four.

---

## 6. Brute Force Solution

For each value x, try every d from 1 to x and keep the ones that divide x. If exactly four divisors were found, add their sum to the answer.

**python**

```python
def sum_four_divisors(nums):
    total = 0
    for x in nums:
        divs = [d for d in range(1, x + 1) if x % d == 0]
        if len(divs) == 4:
            total += sum(divs)
    return total
```

**java**

```java
class Solution {
    public int sumFourDivisors(int[] nums) {
        int total = 0;
        for (int x : nums) {
            int count = 0, sum = 0;
            for (int d = 1; d <= x; d++) {
                if (x % d == 0) {
                    count++;
                    sum += d;
                }
            }
            if (count == 4) total += sum;
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int sumFourDivisors(vector<int>& nums) {
        int total = 0;
        for (int x : nums) {
            int count = 0, sum = 0;
            for (int d = 1; d <= x; d++) {
                if (x % d == 0) {
                    count++;
                    sum += d;
                }
            }
            if (count == 4) total += sum;
        }
        return total;
    }
};
```

### Why the code is written this way

- Every divisor of x lies between 1 and x, so the scan cannot miss one.
- The count and the sum are collected in the same loop.
- Only values with a count of exactly four add to the total.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * M) where M is the largest value, up to 10^4 * 10^5 = 10^9 steps.  
> **Space:** O(1) extra (the Python version keeps a short list per value).

**Limitation:** it tests every number up to x even though every divisor above sqrt(x) is just x / d for some small d. That wastes almost all the work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Only scan d while d * d <= x. Each time d divides x we get the pair d and x / d at once: add 2 to the count and both values to the sum, or add 1 and d alone when d * d = x. As soon as the count goes above 4 the value cannot qualify, so break. Each value now costs at most about 316 steps.

Pairing divisors up to the square root, with an early exit, gives O(n * sqrt(M)).

---

## 9. Optimized Solution

### Dry run for nums = [21,4,7]

| x | d | Divisor pair found | count | sum |
|---|---|---|---|---|
| 21 | 1 | 1 and 21 | 2 | 22 |
| 21 | 2 | none | 2 | 22 |
| 21 | 3 | 3 and 7 | 4 | 32 |
| 21 | 4 | none, then 5 * 5 > 21 stops | 4 | 32, added, total 32 |
| 4 | 1 | 1 and 4 | 2 | 5 |
| 4 | 2 | 2 alone (2 * 2 = 4) | 3 | 7, skipped |
| 7 | 1 | 1 and 7 | 2 | 8 |
| 7 | 2 | none, then 3 * 3 > 7 stops | 2 | 8, skipped |
| Answer |  |  |  | 32 |

**python**

```python
def sum_four_divisors(nums):
    total = 0
    for x in nums:
        count, s = 0, 0
        d = 1
        while d * d <= x:
            if x % d == 0:
                other = x // d
                if other == d:
                    count += 1
                    s += d
                else:
                    count += 2
                    s += d + other
                if count > 4:
                    break
            d += 1
        if count == 4:
            total += s
    return total
```

**java**

```java
class Solution {
    public int sumFourDivisors(int[] nums) {
        int total = 0;
        for (int x : nums) {
            int count = 0, sum = 0;
            for (int d = 1; d * d <= x; d++) {
                if (x % d != 0) continue;
                int other = x / d;
                if (other == d) {
                    count += 1;
                    sum += d;
                } else {
                    count += 2;
                    sum += d + other;
                }
                if (count > 4) break;
            }
            if (count == 4) total += sum;
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int sumFourDivisors(vector<int>& nums) {
        int total = 0;
        for (int x : nums) {
            int count = 0, sum = 0;
            for (int d = 1; d * d <= x; d++) {
                if (x % d != 0) continue;
                int other = x / d;
                if (other == d) {
                    count += 1;
                    sum += d;
                } else {
                    count += 2;
                    sum += d + other;
                }
                if (count > 4) break;
            }
            if (count == 4) total += sum;
        }
        return total;
    }
};
```

### Why This Works

Every divisor d of x has the partner x / d, and the smaller of the two is at most sqrt(x). So scanning d from 1 while d * d <= x meets every pair exactly once, and adding both members (or one when they coincide) lists every divisor exactly once. Breaking when the count exceeds four is safe because the count can only grow. Values whose final count is four add their divisor sum; all others add nothing.

> **Time and Space Complexity**
> 
> **Time:** O(n * sqrt(M)), about 10^4 * 316 steps in the worst case.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Test every d up to x | O(n * M) | O(1) | Too slow for the limits. |
| Pair divisors up to sqrt(x) | O(n * sqrt(M)) | O(1) | Recommended. |
| Sieve the divisor counts and sums up to M | O(M log M + n) | O(M) | Good when there are very many queries. |

---

## 11. Key Takeaways

Divisors always come in pairs around the square root. Scanning up to sqrt(x) and taking both members of each pair is the standard way to list, count or sum the divisors of a number.

### Common Mistakes

- Adding sqrt(x) twice for perfect squares, which turns 4 = 2 * 2 into four divisors.
- Forgetting that 1 and x are divisors too.
- Treating duplicates in nums as one value instead of counting each occurrence.
- Scanning up to x instead of sqrt(x).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x = 1 | One divisor, contributes nothing. |
| x is a prime | Two divisors, contributes nothing. |
| x = p^3, such as 8 or 27 | Four divisors 1, p, p^2, p^3, contributes 15 or 40. |
| x is a perfect square, such as 16 or 49 | An odd number of divisors, never four. |

### Interview Tips

Mention the shape of numbers with exactly four divisors, p * q or p^3. It shows you understand why the early exit is safe and is a natural opening for a faster sieve based follow up.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"answer many queries quickly"**, think: precompute the divisor count and divisor sum of every number up to 10^5 with a sieve, then answer each value in O(1).

### Interview Follow-up Questions

- How would you precompute divisor counts and sums for every number up to 10^5?
- How would you use the p * q or p^3 characterization directly?
- How would you count the divisors of a number up to 10^12?

### Pattern Connections

- Count Primes (sieve over all values up to a bound).
- Bulb Switcher (parity of the divisor count).
- Perfect Number (sum of divisors with the square root trick).

> **Complexity Summary**
> 
> Testing every divisor is O(n * M); pairing divisors up to the square root is O(n * sqrt(M)) with O(1) space.

---

## 12. Final Summary

- **Pattern:** number theory, divisor pairs.
- **Scan:** d from 1 while d * d <= x, take d and x / d.
- **Early exit:** stop when the count passes 4.
- **Time:** O(n * sqrt(M)); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an integer array nums, return the sum of divisors of the integers in that array that have exactly four divisors. If there is no such integer in the array, return 0.

A divisor of x is a positive integer d such that x is divisible by d. Each value with exactly four divisors adds the sum of all four of its divisors to the answer, and a value that appears several times in nums is counted once for every occurrence.

Input format: the first line is n. The second line has the n values of nums.

Output format: a single integer, the total sum of divisors over all values that have exactly four divisors.

## Examples

**Example 1**

```
Input:  nums = [21,4,7]
Output: 32
```

21 has 4 divisors: 1, 3, 7, 21
4 has 3 divisors: 1, 2, 4
7 has 2 divisors: 1, 7
The answer is the sum of divisors of 21 only.
**Example 2**

```
Input:  nums = [21,21]
Output: 64
```

Each 21 has the four divisors 1, 3, 7 and 21 with sum 32, so the answer is 32 + 32 = 64.
**Example 3**

```
Input:  nums = [1,2,3,4,5]
Output: 0
```

None of these numbers has exactly four divisors.

## Constraints

- `1 <= nums.length <= 10^4`
- `1 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Divisors come in pairs d and x / d, and one member of every pair is at most sqrt(x).

</details>

<details><summary>Hint 2</summary>

Loop d from 1 while d * d <= x, and add both d and x / d (only once when they are equal).

</details>

<details><summary>Hint 3</summary>

Stop early as soon as more than four divisors have been found.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
21 4 7
```

Expected output:

```
32
```
**Test 2**

Input:

```
2
21 21
```

Expected output:

```
64
```
**Test 3**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
0
```

