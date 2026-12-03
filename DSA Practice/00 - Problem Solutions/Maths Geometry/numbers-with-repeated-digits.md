# Numbers With Repeated Digits

Difficulty: **Advanced** · Level 2 · 12 min read · Tags: math, digit-dp · Category: Maths Geometry

> Brute force to optimized: checking every number directly versus combinatorially counting the complement (all-unique-digit numbers) and subtracting from n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/numbers-with-repeated-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/numbers-with-repeated-digits

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, return the count of numbers in the range [1, n] that have at least one repeated digit.

![](../images/numbers-with-repeated-digits/1785407013525-83081021.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, a positive integer |
| Output | The count of numbers from 1 to n with at least one repeated digit |
| Goal | Count this using combinatorics, without checking every number individually |
| Constraints | 1 <= n <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "At least one repeated digit" is awkward to count directly | Count the COMPLEMENT instead: numbers with all unique digits, then subtract from n |
| Counting all-unique-digit numbers up to n is a classic digit-by-digit combinatorics problem | Handle shorter lengths with a direct permutation formula, and the same length as n digit by digit |

---

## 3. Understand the Problem

Count how many numbers between 1 and n (inclusive) have some digit appearing more than once (for example, 22, 121, or 3223).

> **Analogy: Counting License Plates With a Repeated Digit**
> 
> Picture counting how many license plate numbers up to some maximum value contain at least one repeated digit. It turns out easier to count the OPPOSITE, plates where every digit is different, and subtract that count from the total.

![](../images/numbers-with-repeated-digits/1785407015573-829706086.png)

*Counting the complement (all-unique-digit numbers) is the easier direction*

---

## 4. Understand with Examples

### Example: n = 20

Only the number 11 (between 1 and 20) has a repeated digit, so the answer is 1.

### Example: n = 1000

262 numbers between 1 and 1000 have at least one repeated digit (1000 itself has three 0s, a repeat).

---

## 5. How Should We Think?

Before trying to directly count numbers WITH a repeated digit, notice it is far easier to count numbers WITHOUT any repeat, and subtract that count from n.

> 💡 **Building the Intuition**
> 
> Observation 1: The count of numbers with at least one repeat, plus the count of numbers with all unique digits, together account for every number from 1 to n, so one can be derived from the other by subtracting from n.  
>   
> Observation 2: Counting all-unique-digit numbers SHORTER than n's digit length is a direct permutation calculation: choose a nonzero first digit (9 choices), then choose each subsequent digit from whatever remains unused.  
>   
> Observation 3: Counting all-unique-digit numbers with the SAME digit length as n, but not exceeding n, requires walking n's own digits one at a time, at each position counting how many valid (smaller, unused) digits could go there while keeping every digit before it fixed to match n exactly.  
>   
> Observation 4: If n itself has all unique digits, it must be counted too, as the final valid number matching n exactly.

This leads to computing the count of all-unique-digit numbers up to n using permutation formulas (for shorter lengths) and a digit-by-digit walk (for the same length as n), then subtracting that count from n.

---

## 6. Brute Force Solution

Check every number from 1 to n directly, testing whether its digits contain a repeat.

### Step by step algorithm

- For every number from 1 to n, extract its digits.
- Check whether any digit appears more than once.
- Count every number where a repeat is found.

![](../images/numbers-with-repeated-digits/1785407017529-935264132.png)

*Brute force flow: check every number from 1 to n directly for a repeated digit*

**python**

```python
def num_dup_digits_at_most_n(n):
    count = 0
    for num in range(1, n + 1):              # check every number directly
        s = str(num)
        if len(set(s)) < len(s):
            count += 1
    return count
```

**java**

```java
public class Main {
    static int numDupDigitsAtMostN(int n) {
        int count = 0;
        for (int num = 1; num <= n; num++) {         // check every number directly
            String s = String.valueOf(num);
            java.util.Set<Character> seen = new java.util.HashSet<>();
            boolean hasDup = false;
            for (char c : s.toCharArray()) {
                if (!seen.add(c)) { hasDup = true; break; }
            }
            if (hasDup) count++;
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numDupDigitsAtMostN(int n) {
    int count = 0;
    for (int num = 1; num <= n; num++) {              // check every number directly
        string s = to_string(num);
        set<char> seen(s.begin(), s.end());
        if ((int)seen.size() < (int)s.size()) count++;
    }
    return count;
}
```

### Why the code is written this way

- Every number from 1 to n is individually converted to its digits and checked for a repeat.
- With n up to a billion, this direct enumeration becomes completely impractical.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times digits of n), checking every number individually.  
> **Space:** O(digits of n) per check.

**Limitation:** with n up to a billion, iterating over every single number is far too slow; a purely combinatorial approach is required.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why counting "has a repeat" directly is hard: there is no simple combinatorial formula for this condition directly.  
>   
> What is easier to count: numbers with ALL UNIQUE digits, since choosing digits one at a time with no repeats is a standard permutation count.  
>   
> How to count unique-digit numbers shorter than n: for each shorter length, choose a nonzero first digit (9 options), then choose the remaining digits as a permutation of the remaining 9 digits.  
>   
> How to count unique-digit numbers the SAME length as n, but not exceeding it: walk n's digits one position at a time; at each position, count how many smaller, still-unused digits could be placed there (with the digits before it fixed to match n), permuting the remaining positions freely; stop early the moment n itself repeats a digit.  
>   
> The core idea: compute the total count of unique-digit numbers up to n combinatorially, then the answer is n minus that count.

Sum the count of all-unique-digit numbers for every digit-length shorter than n's using direct permutation formulas. Then walk n's own digits one at a time, at each position counting valid smaller unused digits (permuting the remaining positions), stopping early if n repeats a digit itself, and add 1 if n's own digits are all unique. Subtract this total from n for the final answer.

---

## 9. Optimized Solution

### Dry run for n = 20

| Step | Computation | Running unique-digit count |
|---|---|---|
| 1-digit numbers (1-9) | 9 numbers, all trivially unique | 9 |
| 2-digit numbers up to 20 | first digit 1: second digit 0 (1 choice, since second digit 2 would be checking 1_ up to 20 specifically) | +11 (numbers 10-19 all unique except none excluded, plus 20 itself) |
| Total unique up to 20 | - | 19 |
| Answer | 20 - 19 | 1 |

![](../images/numbers-with-repeated-digits/1785407019477-614891249.png)

*Optimized flow: count unique-digit numbers combinatorially, subtract from n*

**python**

```python
def num_dup_digits_at_most_n(n):
    def perm(n_val, k):
        result = 1
        for i in range(k):
            result *= (n_val - i)
        return result

    s = str(n)
    L = len(s)
    count_unique = 0
    for length in range(1, L):
        count_unique += 9 * perm(9, length - 1)         # shorter lengths: direct permutation formula

    used = [False] * 10
    for i, ch in enumerate(s):
        d = int(ch)
        start = 1 if i == 0 else 0
        for x in range(start, d):
            if used[x]:
                continue
            count_unique += perm(9 - i, L - i - 1)          # valid smaller digit at this position
        if used[d]:
            break                                              # n itself repeats a digit; stop early
        used[d] = True
        if i == L - 1:
            count_unique += 1                                  # n itself has all unique digits

    return n - count_unique
```

**java**

```java
public class Main {
    static int perm(int n, int k) {
        int result = 1;
        for (int i = 0; i < k; i++) result *= (n - i);
        return result;
    }

    static int numDupDigitsAtMostN(int n) {
        String s = String.valueOf(n);
        int L = s.length();
        int countUnique = 0;
        for (int len = 1; len < L; len++) countUnique += 9 * perm(9, len - 1);  // shorter lengths

        boolean[] used = new boolean[10];
        for (int i = 0; i < L; i++) {
            int d = s.charAt(i) - '0';
            int start = i == 0 ? 1 : 0;
            for (int x = start; x < d; x++) {
                if (used[x]) continue;
                countUnique += perm(9 - i, L - i - 1);        // valid smaller digit at this position
            }
            if (used[d]) break;                                    // n repeats a digit; stop early
            used[d] = true;
            if (i == L - 1) countUnique += 1;                       // n itself is all unique
        }
        return n - countUnique;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int perm(int n, int k) {
    int result = 1;
    for (int i = 0; i < k; i++) result *= (n - i);
    return result;
}

int numDupDigitsAtMostN(int n) {
    string s = to_string(n);
    int L = s.size();
    int countUnique = 0;
    for (int len = 1; len < L; len++) countUnique += 9 * perm(9, len - 1);   // shorter lengths

    vector<bool> used(10, false);
    for (int i = 0; i < L; i++) {
        int d = s[i] - '0';
        int start = i == 0 ? 1 : 0;
        for (int x = start; x < d; x++) {
            if (used[x]) continue;
            countUnique += perm(9 - i, L - i - 1);            // valid smaller digit at this position
        }
        if (used[d]) break;                                        // n repeats a digit; stop early
        used[d] = true;
        if (i == L - 1) countUnique += 1;                           // n itself is all unique
    }
    return n - countUnique;
}
```

### Why This Works

Every number from 1 to n either has all unique digits or has a repeat, so counting the unique-digit ones combinatorially and subtracting from n gives exactly the repeat count. Shorter-length numbers are counted with a direct permutation formula (choose a nonzero first digit, then permute the rest). Numbers with the same length as n are counted by walking its digits, at each position counting smaller unused digits that could legally appear there while everything before stays fixed to match n, correctly enumerating every unique-digit number up to and including n itself.

> **Time and Space Complexity**
> 
> **Time:** O(digits of n), a small constant number of positions to walk through.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every number directly) | O(n times digits of n) | O(digits of n) | Correct, but completely impractical for n up to a billion. |
| Optimized (combinatorial counting of the complement) | O(digits of n) | O(1) | The expected answer, essentially instantaneous regardless of n. |

---

## 11. Key Takeaways

This is a classic "count the complement" problem: directly counting numbers with a repeated digit is awkward, but counting all-unique-digit numbers has a clean combinatorial structure, computed with permutation formulas for shorter lengths and a digit-by-digit walk for numbers matching n's own length.

### Common Mistakes

- Allowing a leading zero when counting the first digit of a number, which is never valid.
- Forgetting to stop early once n itself is found to repeat a digit while walking its digits.
- Forgetting to add 1 for n itself when its own digits happen to all be unique.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n has fewer than 10 digits and is small | Very few or zero numbers may have a repeat, since short numbers with all unique digits are common. |
| n itself repeats a digit (like 1000) | The digit-walk stops as soon as that repeat position is reached. |

### Interview Tips

Stating the complement strategy explicitly, "count all-unique-digit numbers, then subtract from n," is the key reframing that turns an awkward direct count into a clean combinatorial one.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n can be up to a billion, how do you avoid checking every number"**, think: count the complement (all-unique-digit numbers) combinatorially, then subtract from n.

### Interview Follow-up Questions

- How would you count numbers with EXACTLY one repeated digit, rather than at least one?
- How does this digit-by-digit counting technique generalize to other "digit DP" style counting problems?

### Pattern Connections

- Digit DP, a broader technique for counting numbers up to n satisfying some digit-based property, walking digits one position at a time.
- Any "count the complement" problem where the opposite condition is easier to count directly.

> **Complexity Summary**
> 
> The brute force runs in O(n times digits of n) time. The optimized combinatorial approach runs in O(digits of n) time and O(1) space, independent of n's actual size.

---

## 12. Final Summary

- **Pattern:** counting the complement (all-unique-digit numbers) combinatorially, using permutations and a digit-by-digit walk.
- **Core Idea:** the answer is n minus the count of all-unique-digit numbers up to n, computed with direct permutation formulas for shorter lengths and a careful digit walk for numbers matching n's own length.
- **Time:** O(n times digits of n) for the brute force, O(digits of n) for the optimized approach.
- **Space:** O(digits of n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** counting the complement (unique digits) combinatorially is far easier than counting "has a repeat" directly.
- **Interview Difficulty:** a classic digit-DP-style counting problem; the digit-walk logic requires careful, precise bookkeeping.
- **One line memory trick:** n minus the count of all-unique-digit numbers up to n.

---

# Practice in the code editor

## Problem

Given an integer n, return the number of positive integers in the range [1, n] that have at least 1 repeated digit.

A number has a repeated digit when some decimal digit appears two or more times in its usual decimal form, written without leading zeros. For example, 11, 101 and 1231 each have a repeated digit, while 10, 123 and 9876 do not. The two equal digits do not need to be next to each other.

Both ends of the range are included, so n itself is counted when it has a repeated digit. Since n can be as large as 10^9, checking every number one by one is too slow; a common approach counts the numbers in [1, n] whose digits are all distinct and subtracts that count from n.

Input format: A single line containing the integer n.

Output format: Print a single integer, the count of numbers in [1, n] with at least one repeated digit.

## Examples

**Example 1**

```
Input:  n = 20
Output: 1
```

The only positive number (<= 20) with at least 1 repeated digit is 11.
**Example 2**

```
Input:  n = 100
Output: 10
```

The positive numbers (<= 100) with at least 1 repeated digit are 11, 22, 33, 44, 55, 66, 77, 88, 99, and 100.
**Example 3**

```
Input:  n = 1000
Output: 262
```

From 1 to 999 there are 9 one-digit, 81 two-digit and 648 three-digit numbers with all distinct digits, 738 in total, and 1000 has a repeated 0. So 1000 - 738 = 262 numbers have a repeated digit.

## Constraints

- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

It is easier to count numbers with ALL UNIQUE digits, then subtract from n.

</details>

<details><summary>Hint 2</summary>

For shorter digit lengths, use a direct permutation formula (choose a nonzero first digit, then permute the rest).

</details>

<details><summary>Hint 3</summary>

For the same digit length as n, walk its digits one position at a time, counting valid smaller unused digits at each position.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print the count of numbers from 1 to n with at least one repeated digit.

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

        // Write your solution here.
        // Print the count of numbers from 1 to n with at least one repeated digit.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the count of numbers from 1 to n with at least one repeated digit.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print the count of numbers from 1 to n with at least one repeated digit.

```

## Sample test cases

**Test 1**

Input:

```
20
```

Expected output:

```
1
```
**Test 2**

Input:

```
1000
```

Expected output:

```
262
```

