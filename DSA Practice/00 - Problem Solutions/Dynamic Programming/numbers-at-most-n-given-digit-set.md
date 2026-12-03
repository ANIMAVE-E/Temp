# Numbers At Most N Given Digit Set

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: math, digit dp, counting, strings · Category: Dynamic Programming

> Brute force to optimized: generating every number made of the allowed digits versus a digit by digit count over the decimal representation of n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/numbers-at-most-n-given-digit-set  
Code editor: https://algorithmxlr8.io/solve-dsa/numbers-at-most-n-given-digit-set

## 1. Problem Statement

**Problem Summary:** Count the positive integers up to n whose every digit belongs to a given set of non zero digits, each usable any number of times.

| Aspect | Detail |
|---|---|
| Input | Up to 9 distinct digits from 1 to 9, and n up to 10^9 |
| Output | How many positive integers <= n use only those digits |
| Key Insight | Shorter numbers are always valid; for equal length, count digit by digit while matching the prefix of n |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Numbers less than or equal to n" built from digits | Digit DP: compare digit by digit with n |
| Digits can repeat freely | m choices per position, so m^len numbers of each length |
| n up to 10^9 | Enumerating answers can mean hundreds of millions of numbers; count instead |

---

## 3. Understand the Problem

Let n have L digits and let m be the number of allowed digits. Every number with 1 to L - 1 digits is smaller than n, and with length i there are m^i of them because each position can be any allowed digit (no zero is allowed, so there are no leading zero issues). For numbers with exactly L digits we compare against n from the left. At position i, if we put an allowed digit smaller than n[i] while all earlier digits equal n's, the number is already smaller than n and the remaining L - i - 1 positions are free: that gives m^(L - i - 1) numbers per smaller digit. If n[i] itself is allowed we continue matching; if it is not, nothing else of length L can stay tied with n, so we stop. If we match all L digits, n itself is writable and counts once.

> **Analogy: A Combination Lock With a Limit**
> 
> A lock only has some digits printed on each wheel, and you want every code up to a limit code. Shorter codes all fit. For full length codes, once a wheel shows a digit smaller than the limit's digit, the wheels after it can show anything. Only while every wheel so far exactly equals the limit do you have to keep checking.

---

## 4. Understand with Examples

### Example: digits = ["1","3","5","7"], n = 100

L = 3, m = 4. Shorter numbers: 4 + 16 = 20. Position 0 of n is '1': no allowed digit is smaller, and '1' is allowed, so continue. Position 1 is '0': none smaller and '0' is not allowed, stop. Total 20.

### Example: digits = ["1","4","9"], n = 1000000000

L = 10, m = 3. Shorter numbers: 3 + 9 + ... + 3^9 = 29523. Position 0 '1': none smaller, allowed. Position 1 '0': none smaller, not allowed, stop. Total 29523.

### Example: digits = ["7"], n = 8

L = 1: no shorter numbers. Position 0 is '8': one allowed digit (7) is smaller, giving 1 * 7^0 = 1. '8' is not allowed, stop. Total 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: No digit is 0, so every length i string of allowed digits is a valid i digit number.  
>   
> Observation 2: A number with fewer digits than n is always smaller than n.  
>   
> Observation 3: Two numbers of the same length compare like strings: the first differing digit decides.  
>   
> Observation 4: At most L <= 10 positions are processed, each with at most 9 digits to compare.

Add m + m^2 + ... + m^(L - 1), then walk n's digits, adding (count of smaller allowed digits) * m^(remaining positions) and stopping at the first digit of n that is not allowed. Add 1 if the walk finishes.

---

## 6. Brute Force Solution

Generate every number that uses only the allowed digits, starting from the single digits and extending each number x by appending a digit d to form x * 10 + d. Count every generated number that is at most n, and stop extending a number once it exceeds n, since appending more digits only makes it bigger.

**python**

```python
def at_most_n_given_digit_set(digits, n):
    ds = [int(d) for d in digits]
    count = 0
    stack = list(ds)
    while stack:
        x = stack.pop()
        if x > n:
            continue
        count += 1
        for d in ds:
            stack.append(x * 10 + d)
    return count
```

**java**

```java
import java.util.*;

class Solution {
    public int atMostNGivenDigitSet(String[] digits, int n) {
        Deque<Long> stack = new ArrayDeque<>();
        for (String d : digits) stack.push((long) (d.charAt(0) - '0'));
        int count = 0;
        while (!stack.isEmpty()) {
            long x = stack.pop();
            if (x > n) continue;
            count++;
            for (String d : digits) stack.push(x * 10 + (d.charAt(0) - '0'));
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int atMostNGivenDigitSet(vector<string>& digits, int n) {
        vector<long long> stack;
        for (auto& d : digits) stack.push_back(d[0] - '0');
        int count = 0;
        while (!stack.empty()) {
            long long x = stack.back();
            stack.pop_back();
            if (x > n) continue;
            count++;
            for (auto& d : digits) stack.push_back(x * 10 + (d[0] - '0'));
        }
        return count;
    }
};
```

### Why the code is written this way

- Every number made of allowed digits is reached exactly once, by appending its digits one at a time.
- Once x > n, every extension is larger still, so pruning there is safe.
- 64 bit values avoid overflow, since x * 10 + d can pass 2^31 when n is near 10^9.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(answer * m): the answer can reach about 4.4 * 10^8 (all nine digits with n = 10^9).  
> **Space:** O(L * m) for the stack, where L is the number of digits of n.

**Limitation:** it visits every valid number one by one. With many allowed digits and a large n, that is hundreds of millions of numbers.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> We never need the numbers themselves, only how many there are. Split them by length. Lengths below L contribute m^i each. For length exactly L, the numbers that are at most n are counted by the first position where they differ from n: if the first i digits equal n's and digit i is smaller, the rest are free, giving (number of allowed digits below n[i]) * m^(L - i - 1). We may only continue to position i + 1 if n[i] is itself allowed. If every digit of n is allowed, n itself is the one number that never differs, so add 1.

A digit by digit pass over n counts all valid numbers in O(L * m) time with no enumeration.

---

## 9. Optimized Solution

### Dry run for digits = ["1","3","5"], n = 353

| Step | Digit of n | Allowed digits smaller | Added | Total |
|---|---|---|---|---|
| Lengths 1 and 2 |  |  | 3^1 + 3^2 = 12 | 12 |
| Position 0 | 3 | 1 (count 1) | 1 * 3^2 = 9 | 21 |
| Position 1 | 5 | 1, 3 (count 2) | 2 * 3^1 = 6 | 27 |
| Position 2 | 3 | 1 (count 1) | 1 * 3^0 = 1 | 28 |
| All digits of n allowed |  |  | n itself: 1 | 29 |

**python**

```python
def at_most_n_given_digit_set(digits, n):
    s = str(n)
    L, m = len(s), len(digits)
    total = sum(m ** i for i in range(1, L))
    for i, ch in enumerate(s):
        smaller = sum(1 for d in digits if d < ch)
        total += smaller * m ** (L - i - 1)
        if ch not in digits:
            return total
    return total + 1
```

**java**

```java
class Solution {
    public int atMostNGivenDigitSet(String[] digits, int n) {
        String s = String.valueOf(n);
        int len = s.length(), m = digits.length;
        long total = 0, power = 1;
        for (int i = 1; i < len; i++) {
            power *= m;
            total += power;
        }
        for (int i = 0; i < len; i++) {
            char c = s.charAt(i);
            long rest = 1;
            for (int t = 0; t < len - i - 1; t++) rest *= m;
            int smaller = 0;
            boolean same = false;
            for (String d : digits) {
                if (d.charAt(0) < c) smaller++;
                else if (d.charAt(0) == c) same = true;
            }
            total += smaller * rest;
            if (!same) return (int) total;
        }
        return (int) (total + 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int atMostNGivenDigitSet(vector<string>& digits, int n) {
        string s = to_string(n);
        int len = s.size(), m = digits.size();
        long long total = 0, power = 1;
        for (int i = 1; i < len; i++) {
            power *= m;
            total += power;
        }
        for (int i = 0; i < len; i++) {
            char c = s[i];
            long long rest = 1;
            for (int t = 0; t < len - i - 1; t++) rest *= m;
            int smaller = 0;
            bool same = false;
            for (auto& d : digits) {
                if (d[0] < c) smaller++;
                else if (d[0] == c) same = true;
            }
            total += smaller * rest;
            if (!same) return (int) total;
        }
        return (int) (total + 1);
    }
};
```

### Why This Works

Every valid number x <= n falls into exactly one class. Either x is shorter than n, and all m^i strings of each shorter length i are valid and smaller. Or x has length L, and then either x equals n or there is a first position i where x and n differ, with x[i] < n[i] and x matching n before i. That class requires the prefix n[0..i - 1] to consist of allowed digits, which is why the walk stops at the first digit of n that is not allowed, and leaves m^(L - i - 1) free choices after position i. Summing the classes counts every valid number exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(L * m) with L <= 10 digits of n and m <= 9 allowed digits, effectively O(log n).  
> **Space:** O(L) for the string form of n.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every valid number | O(answer * m) | O(L * m) | Only for small answers. |
| Digit by digit counting | O(L * m) | O(L) | Recommended. |
| General digit DP with a tight flag | O(L * m) | O(L) | Same idea, written as a memoized recursion. |

---

## 11. Key Takeaways

"Count numbers up to n with a digit property" is a digit DP. Count everything shorter than n directly, then walk n's digits while staying tight to its prefix, adding free choices whenever you go below n's digit.

### Common Mistakes

- Forgetting to stop when a digit of n is not in the set, which counts numbers that are not tied to n's prefix.
- Forgetting the final + 1 for n itself when all of its digits are allowed.
- Counting numbers with fewer digits only for length L - 1 instead of every length from 1 to L - 1.
- Comparing digits as characters against numbers in languages where that silently converts.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every allowed digit is greater than n | Answer 0. |
| n is made only of allowed digits | n itself is counted, the + 1 case. |
| n = 10^9 | The walk stops at the second digit '0', so only shorter numbers count. |
| Single digit set {9} and n = 999999999 | 9, 99, ..., 999999999: answer 9. |

### Interview Tips

Explain the two parts separately: shorter numbers by a geometric sum, then equal length numbers by walking the digits of n. Doing a small example like n = 353 on the board makes the stop and the final + 1 easy to justify.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the digit set may contain 0"**, think: shorter numbers can no longer start with 0, so count them as (m - 1) * m^(i - 1), and the first digit of an L digit number cannot be 0 either.

### Interview Follow-up Questions

- What changes if digits may include 0?
- How would you count numbers in a range [lo, hi] instead of up to n?
- How would you count numbers up to n with no repeated digits?

### Pattern Connections

- Count Numbers with Unique Digits (counting by length).
- Number of Digit One (digit by digit counting against n).
- Numbers With Repeated Digits (digit DP with a tight prefix).

> **Complexity Summary**
> 
> Enumeration is proportional to the answer, up to about 4 * 10^8; digit by digit counting is O(L * m), about 90 steps.

---

## 12. Final Summary

- **Pattern:** digit DP.
- **Shorter numbers:** m + m^2 + ... + m^(L - 1).
- **Same length:** smaller digits times m^(remaining), stop when n's digit is not allowed, + 1 if all match.
- **Time:** O(L * m); **Space:** O(L).

---

# Practice in the code editor

## Problem

Given an array of digits which is sorted in non-decreasing order. You can write numbers using each digits[i] as many times as we want. For example, if digits = ['1','3','5'], we may write numbers such as '13', '551', and '1351315'.

Return the number of positive integers that can be generated that are less than or equal to a given integer n.

Every digit of a generated number must come from digits, and a digit may be used any number of times, including zero times.

Input format: the first line is m, the number of digits. The second line has the m digits separated by spaces. The third line is n.

Output format: a single integer, the count of positive integers at most n that can be written using only the given digits.

## Examples

**Example 1**

```
Input:  digits = ["1","3","5","7"], n = 100
Output: 20
```

The 20 numbers that can be written are: 1, 3, 5, 7, 11, 13, 15, 17, 31, 33, 35, 37, 51, 53, 55, 57, 71, 73, 75, 77.
**Example 2**

```
Input:  digits = ["1","4","9"], n = 1000000000
Output: 29523
```

We can write 3 one digit numbers, 9 two digit numbers, 27 three digit numbers, 81 four digit numbers, 243 five digit numbers, 729 six digit numbers, 2187 seven digit numbers, 6561 eight digit numbers, and 19683 nine digit numbers. In total, this is 29523 integers that can be written using the digits array.
**Example 3**

```
Input:  digits = ["7"], n = 8
Output: 1
```

Only the number 7 can be written and it is at most 8.

## Constraints

- `1 <= digits.length <= 9`
- `digits[i].length == 1`
- `digits[i] is a digit from '1' to '9'.`
- `All the values in digits are unique.`
- `digits is sorted in non-decreasing order.`
- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Let L be the number of digits of n. Every number with fewer than L digits is automatically smaller than n. How many are there?

</details>

<details><summary>Hint 2</summary>

For numbers with exactly L digits, walk through n from the most significant digit. At position i, any allowed digit smaller than n[i] lets the remaining L - i - 1 positions be anything.

</details>

<details><summary>Hint 3</summary>

If n[i] itself is an allowed digit, keep matching and move to the next position; otherwise stop. If you match every digit, n itself counts once more.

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
4
1 3 5 7
100
```

Expected output:

```
20
```
**Test 2**

Input:

```
3
1 4 9
1000000000
```

Expected output:

```
29523
```
**Test 3**

Input:

```
1
7
8
```

Expected output:

```
1
```

