# Sum of Digits in Base K

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, number bases · Category: Maths Geometry

> Brute force to optimized: building the base k string and then summing its characters versus summing remainders directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-digits-in-base-k  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-digits-in-base-k

## 1. Problem Statement

**Problem Summary:** Write n in base k and add up its digits, giving the result in base 10.

| Aspect | Detail |
|---|---|
| Input | n in base 10 and a base k between 2 and 10 |
| Output | Sum of the base k digits of n |
| Key Insight | n % k is the last base k digit and n / k removes it |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Convert to base k" | Repeated division by k |
| "Sum of digits" | Accumulate n % k |
| Small n | Any approach is fast; the clean one avoids strings |

---

## 3. Understand the Problem

In base 10, the last digit of a number is n % 10 and n / 10 drops it. The same holds in any base k: n % k is the last digit in base k and n / k drops it. So we can read off the digits of n in base k from right to left and add them up as we go.

> **Analogy: Packing Items Into Boxes**
> 
> Packing n items into boxes of size k leaves n % k loose items, which is the last digit. The boxes are then packed into crates of k boxes, and the loose boxes give the next digit. Adding up the loose counts at every level is the digit sum.

---

## 4. Understand with Examples

### Example: n = 34, k = 6

34 % 6 = 4, 34 / 6 = 5. 5 % 6 = 5, 5 / 6 = 0. Digits 5 and 4 sum to 9.

### Example: n = 100, k = 2

100 in binary is 1100100, which has three 1 digits, so the sum is 3.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Base conversion produces digits from least to most significant.  
>   
> Observation 2: We only need their sum, so the order does not matter.  
>   
> Observation 3: No string is needed; we can add each remainder immediately.

This gives a three line loop that reads each base k digit once and keeps a running total, with no string at all.

---

## 6. Brute Force Solution

Convert n to a base k string by collecting remainders, reverse it to get the normal written form, then add up the digit characters.

**python**

```python
def sum_base(n, k):
    digits = []
    while n > 0:
        digits.append(str(n % k))
        n //= k
    written = "".join(reversed(digits))
    return sum(int(ch) for ch in written)
```

**java**

```java
class Solution {
    public int sumBase(int n, int k) {
        String written = Integer.toString(n, k);
        int sum = 0;
        for (char ch : written.toCharArray()) sum += ch - '0';
        return sum;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int sumBase(int n, int k) {
        string written;
        while (n > 0) {
            written.push_back('0' + n % k);
            n /= k;
        }
        reverse(written.begin(), written.end());
        int sum = 0;
        for (char ch : written) sum += ch - '0';
        return sum;
    }
};
```

### Why the code is written this way

- The loop produces the base k digits from right to left.
- Reversing gives the human readable base k number.
- The final loop sums the digits.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(log_k n).  
> **Space:** O(log_k n) for the string.

**Limitation:** the string and the reversal are unnecessary, because the sum does not depend on digit order.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Add each remainder straight into the answer instead of storing it: while n > 0, sum += n % k and n /= k.

Summing remainders directly removes the string and the reversal.

---

## 9. Optimized Solution

### Dry run for n = 34, k = 6

| n | n % k | sum | n / k |
|---|---|---|---|
| 34 | 4 | 4 | 5 |
| 5 | 5 | 9 | 0 |
| 0 |  | answer 9 |  |

**python**

```python
def sum_base(n, k):
    total = 0
    while n > 0:
        total += n % k
        n //= k
    return total
```

**java**

```java
class Solution {
    public int sumBase(int n, int k) {
        int total = 0;
        while (n > 0) {
            total += n % k;
            n /= k;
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
    int sumBase(int n, int k) {
        int total = 0;
        while (n > 0) {
            total += n % k;
            n /= k;
        }
        return total;
    }
};
```

### Why This Works

Writing n = q * k + r with 0 <= r < k shows that r is the last base k digit and q holds the remaining digits. Repeating on q visits every digit exactly once, so adding each r gives the digit sum.

> **Time and Space Complexity**
> 
> **Time:** O(log_k n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Build the base k string | O(log_k n) | O(log_k n) | Readable, slightly wasteful. |
| Sum remainders | O(log_k n) | O(1) | Recommended. |

---

## 11. Key Takeaways

Repeated division by the base peels digits off a number in any base. It is the same loop used for reversing integers and counting digits.

### Common Mistakes

- Summing the base 10 digits of n instead of the base k digits.
- Stopping the loop at n > k instead of n > 0, which drops the leading digit.
- Reversing the digits when only the sum is needed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 10 | The ordinary digit sum of n. |
| n smaller than k | n is a single digit, so the answer is n. |
| k = 2 | The number of 1 bits in n. |

### Interview Tips

Point out that for k = 2 this is the popcount of n. Linking a new problem to a known one shows good pattern recognition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return the number in base k as a string"**, think: collect the same remainders and reverse them at the end.

### Interview Follow-up Questions

- How would you convert from base k back to base 10?
- How would you support bases above 10 with letters for digits?
- How would you convert to base -2?

### Pattern Connections

- Convert to Base -2 (division with a negative base).
- Number of 1 Bits (k = 2).
- Add Digits (repeated digit sums).

> **Complexity Summary**
> 
> Both versions take O(log_k n) time; summing remainders needs O(1) space.

---

## 12. Final Summary

- **Pattern:** base conversion by repeated division.
- **Digit:** n % k.
- **Next:** n = n / k.
- **Time:** O(log_k n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an integer n (in base 10) and a base k, return the sum of the digits of n after converting n from base 10 to base k.

After converting, each digit should be interpreted as a base 10 number, and the sum should be returned in base 10.

Input format: one line with n and k.

Output format: a single integer, the sum of the base k digits of n.

## Examples

**Example 1**

```
Input:  n = 34, k = 6
Output: 9
```

34 (base 10) expressed in base 6 is 54. 5 + 4 = 9.
**Example 2**

```
Input:  n = 10, k = 10
Output: 1
```

n is already in base 10. 1 + 0 = 1.

## Constraints

- `1 <= n <= 100`
- `2 <= k <= 10`

## Hints

<details><summary>Hint 1</summary>

The last digit of n in base k is n % k.

</details>

<details><summary>Hint 2</summary>

Dividing n by k removes that last digit.

</details>

<details><summary>Hint 3</summary>

Repeat until n becomes 0 and add up the digits.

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
34 6
```

Expected output:

```
9
```
**Test 2**

Input:

```
10 10
```

Expected output:

```
1
```

