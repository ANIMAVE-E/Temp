# Perfect Number

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: math · Category: Coding Foundations

> Brute force to optimized: checking every integer up to num versus a square-root-bounded search that discovers both divisors of a pair at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/perfect-number  
Code editor: https://algorithmxlr8.io/solve-dsa/perfect-number

## 1. Problem Statement

**Problem Summary:** Given a positive integer num, return true if it is a perfect number, that is, if the sum of all its positive divisors, excluding num itself, equals num, and false otherwise.

![](../images/perfect-number/1785399787476-785849740.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | num, a positive integer |
| Output | true if num equals the sum of its proper divisors, false otherwise |
| Goal | Decide this without listing every integer from 1 up to num minus 1 |
| Constraints | 1 <= num <= 100000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every divisor of num pairs with a partner divisor | Search only up to the square root of num, discovering both divisors in a pair at once |
| The check is a single sum comparison | A simple accumulator, no need to store the divisors themselves |

---

## 3. Understand the Problem

Given num, add up every positive integer that divides it evenly, other than num itself, and check whether that sum equals num.

> **Analogy: A Number That Exactly Equals the Sum of Its Own Parts**
> 
> Picture splitting a number into every smaller piece that evenly divides it, then checking whether those pieces, added back together, exactly rebuild the original number, no more, no less.

![](../images/perfect-number/1785399789832-819088837.png)

*Divisors come in pairs: i and num / i are found together*

---

## 4. Understand with Examples

### Example: num = 28

The proper divisors of 28 are 1, 2, 4, 7, and 14, and 1 + 2 + 4 + 7 + 14 = 28, so the answer is true.

### Example: num = 7

7 is prime, so its only proper divisor is 1, and 1 does not equal 7, so the answer is false.

### Edge case: num = 1

1 has no proper divisors other than itself to exclude, so the sum of proper divisors is 0, not equal to 1, and the answer is false.

---

## 5. How Should We Think?

Before summing every integer up to num minus 1, notice that divisors of num always come in pairs that multiply back to num.

> 💡 **Building the Intuition**
> 
> Observation 1: If i divides num evenly, then num divided by i is also a divisor, and the two are found together the moment i is found.  
>   
> Observation 2: Once i exceeds the square root of num, its pair partner num divided by i would be smaller than i, meaning that pair has already been discovered from the smaller side.  
>   
> Observation 3: Searching i only from 2 up to the square root of num, and adding both i and its partner whenever they differ, finds every proper divisor without ever checking values past the square root.  
>   
> Observation 4: Starting the running sum at 1 accounts for the divisor 1 up front, since every number greater than 1 is divisible by 1.

This leads directly to a square-root-bounded search that discovers both divisors of a pair in a single check.

---

## 6. Brute Force Solution

Check every integer from 1 up to num minus 1, adding it to a running sum whenever it divides num evenly, then compare the sum to num.

### Step by step algorithm

- Start a running sum at 0.
- For every i from 1 to num minus 1, if num mod i is 0, add i to the sum.
- Compare the final sum to num.

![](../images/perfect-number/1785399791359-619931403.png)

*Brute force flow: check every candidate divisor individually*

**python**

```python
def is_perfect_number(num):
    if num <= 1:
        return False
    total = 0
    for i in range(1, num):                 # every candidate from 1 to num - 1
        if num % i == 0:
            total += i
    return total == num
```

**java**

```java
public class Main {
    static boolean isPerfectNumber(int num) {
        if (num <= 1) return false;
        long total = 0;
        for (int i = 1; i < num; i++) {          // every candidate from 1 to num - 1
            if (num % i == 0) total += i;
        }
        return total == num;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPerfectNumber(long long num) {
    if (num <= 1) return false;
    long long total = 0;
    for (long long i = 1; i < num; i++) {         // every candidate from 1 to num - 1
        if (num % i == 0) total += i;
    }
    return total == num;
}
```

### Why the code is written this way

- Every integer up to num minus 1 is checked individually, with no shortcuts.
- The running sum accumulates every divisor found, in the order they are discovered.

---

## 7. Analyze the Brute Force

### Dry run for num = 28

| i | Divides 28? | Running sum |
|---|---|---|
| 1 | yes | 1 |
| 2 | yes | 3 |
| 4 | yes | 7 |
| 7 | yes | 14 |
| 14 | yes | 28 |

> **Time and Space Complexity**
> 
> **Time:** O(num), checking every integer up to num minus 1.  
> **Space:** O(1).

**Limitation:** for large num (up to 100000000), checking every single integer is far too slow, even though most divisors are discoverable in pairs well before num is reached.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every integer is wasteful: any divisor i greater than the square root of num always has a smaller partner divisor, num divided by i, that would already have been found earlier.  
>   
> What does searching only up to the square root capture: every divisor pair, since one member of each pair is always at most the square root of num.  
>   
> What about the case where i equals num divided by i: that happens only when num is a perfect square, and that shared value must be added only once, not twice.  
>   
> The core idea: search i from 2 up to the square root of num, adding both i and num divided by i whenever they differ, starting the sum at 1 to account for that divisor up front.

Loop i from 2 while i times i is at most num. Whenever num mod i is 0, add i to the running sum, and also add num divided by i, unless the two are equal. Start the sum at 1 to include that divisor without a separate check.

---

## 9. Optimized Solution

### Dry run for num = 28

| i | i * i <= 28? | num % i == 0? | Added |
|---|---|---|---|
| 2 | yes | yes | 2 and 14 |
| 3 | yes | no | nothing |
| 4 | yes | yes | 4 and 7 |
| 5 | yes (25<=28) | no | nothing |
| 6 | no (36 > 28) | loop ends | - |

![](../images/perfect-number/1785399792850-424719112.png)

*Optimized flow: search only up to the square root, both divisors of a pair found together*

**python**

```python
def is_perfect_number(num):
    if num <= 1:
        return False
    total = 1                                # 1 always divides num (for num > 1)
    i = 2
    while i * i <= num:
        if num % i == 0:
            total += i
            if i != num // i:
                total += num // i            # the pair partner, unless it's the same value
        i += 1
    return total == num
```

**java**

```java
public class Main {
    static boolean isPerfectNumber(int num) {
        if (num <= 1) return false;
        long total = 1;                          // 1 always divides num (for num > 1)
        for (long i = 2; i * i <= num; i++) {
            if (num % i == 0) {
                total += i;
                if (i != num / i) total += num / i;  // the pair partner, unless it's the same value
            }
        }
        return total == num;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPerfectNumber(long long num) {
    if (num <= 1) return false;
    long long total = 1;                         // 1 always divides num (for num > 1)
    for (long long i = 2; i * i <= num; i++) {
        if (num % i == 0) {
            total += i;
            if (i != num / i) total += num / i;      // the pair partner, unless it's the same value
        }
    }
    return total == num;
}
```

### Why This Works

Every divisor of num greater than its square root has a partner smaller than the square root, so scanning only up to the square root and adding both members of each pair discovers every proper divisor. The only care needed is not double-counting the square root itself when num is a perfect square.

> **Time and Space Complexity**
> 
> **Time:** O(square root of num), a genuine complexity class improvement.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every integer) | O(num) | O(1) | Correct, but far too slow for num near its upper constraint. |
| Optimized (search up to the square root) | O(square root of num) | O(1) | The expected answer, discovers every divisor pair with a bounded search. |

---

## 11. Key Takeaways

Perfect Number is a direct application of the classic divisor-pair trick: any divisor search only ever needs to check up to the square root, since every divisor beyond that point has already been found through its smaller partner.

### Common Mistakes

- Forgetting to special-case num = 1, which has no proper divisors and is not perfect.
- Double-counting the square root divisor when num is a perfect square.
- Searching all the way up to num instead of stopping at its square root.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num = 1 | false, no proper divisors exist. |
| num is prime | false, its only proper divisor is 1. |

### Interview Tips

Mentioning the divisor-pair symmetry, and why the search bound is the square root rather than num itself, is usually the fastest way to demonstrate the key optimization.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every integer up to num"**, think: divisors come in pairs, search only up to the square root.

### Interview Follow-up Questions

- How would you list all perfect numbers up to a given limit efficiently?
- Why is checking i * i <= num safer than computing the square root directly with floating point?

### Pattern Connections

- Any divisor-finding or primality-testing problem that searches only up to the square root of the number.

> **Complexity Summary**
> 
> The brute force runs in O(num) time; the optimized square-root search runs in O(square root of num) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** square-root-bounded divisor search, exploiting the pairing between i and num divided by i.
- **Core Idea:** every divisor beyond the square root has a smaller partner already found, so the search never needs to go past it.
- **Time:** O(num) for the brute force, O(square root of num) for the optimized search.
- **Space:** O(1) for both.
- **Most Important Observation:** divisors always come in pairs that multiply to num, one member of every pair is at most the square root.
- **Interview Difficulty:** straightforward once the square-root bound and the perfect-square edge case are both recognized.
- **One line memory trick:** divisors come in pairs, so only search up to the square root.

---

# Practice in the code editor

## Problem

A perfect number is a positive integer that is equal to the sum of its positive divisors, excluding the number itself. A divisor of an integer x is an integer that can divide x evenly.

Given an integer n, return true if n is a perfect number, otherwise return false.

Only the positive divisors smaller than n are added. The number 1 has no such divisor, so its sum is 0 and 1 is not a perfect number. The perfect numbers within the allowed range are 6, 28, 496, 8128 and 33550336.

Input format: A single line containing the integer n.

Output format: Print true if n is a perfect number, otherwise print false.

## Examples

**Example 1**

```
Input:  num = 28
Output: true
```

28 = 1 + 2 + 4 + 7 + 14. 1, 2, 4, 7, and 14 are all divisors of 28.
**Example 2**

```
Input:  num = 7
Output: false
```

7 is prime, so its only divisor smaller than itself is 1, and 1 != 7.
**Example 3**

```
Input:  num = 496
Output: true
```

The divisors of 496 below 496 are 1, 2, 4, 8, 16, 31, 62, 124 and 248, and they add up to 496.

## Constraints

- `1 <= num <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Divisors of num come in pairs, i and num divided by i.

</details>

<details><summary>Hint 2</summary>

Search i only from 2 up to the square root of num.

</details>

<details><summary>Hint 3</summary>

Be careful not to double-count when i equals num divided by i (num is a perfect square).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long num;
    cin >> num;

    // Write your solution here.
    // Print "true" if num is a perfect number, otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long num = sc.nextLong();

        // Write your solution here.
        // Print "true" if num is a perfect number, otherwise print "false".
    }
}

```

**python**

```python
def main():
    num = int(input())

    # Write your solution here.
    # Print "true" if num is a perfect number, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const num = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print "true" if num is a perfect number, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
28
```

Expected output:

```
true
```
**Test 2**

Input:

```
7
```

Expected output:

```
false
```

