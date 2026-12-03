# Self Dividing Numbers

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: math · Category: Coding Foundations

> Brute force to optimized: converting each number to a string to inspect its digits versus extracting digits directly with modulo and integer division.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/self-dividing-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/self-dividing-numbers

## 1. Problem Statement

**Problem Summary:** A self-dividing number is a number that is divisible by every digit it contains, and contains no zero digit (since dividing by zero is undefined). Given two integers left and right, return a list of every self-dividing number in the range from left to right, inclusive.

![](../images/self-dividing-numbers/1785399915671-170882127.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | left, right |
| Output | Every self-dividing number between left and right, inclusive, in increasing order |
| Goal | Check each number's digits directly, without unnecessary conversions |
| Constraints | 1 <= left <= right <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Each number must be checked digit by digit | Digit extraction using modulo and integer division |
| A zero digit always disqualifies a number | An explicit early rejection the moment a zero digit appears |

---

## 3. Understand the Problem

For every number from left to right, check whether it is divisible by each of its own digits, and contains no digit equal to 0, collecting every number that passes.

> **Analogy: A Number That Is Perfectly Divided by Its Own Pieces**
> 
> Picture breaking a number down into its individual digits, and checking whether the whole number can be evenly split by each piece on its own, with any zero piece immediately disqualifying it, since nothing can be divided by zero.

![](../images/self-dividing-numbers/1785399917352-696547374.png)

*Every digit must be nonzero and must divide the number evenly*

---

## 4. Understand with Examples

### Example: left = 1, right = 22

The self-dividing numbers in this range are 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 15, 22. Note that 10 is excluded, since it contains a 0 digit.

### Example: left = 47, right = 85

The self-dividing numbers in this range are 48, 55, 66, 77.

### Edge case: a number containing a repeated digit

Every occurrence of a digit is checked the same way, a repeated digit does not need special handling, since checking it twice gives the same true or false result both times.

---

## 5. How Should We Think?

Before converting each number to a string to inspect its digits, notice that digits can be pulled directly from a number using ordinary arithmetic.

> 💡 **Building the Intuition**
> 
> Observation 1: The last digit of a number is always that number modulo 10.  
>   
> Observation 2: Removing the last digit is always integer division by 10.  
>   
> Observation 3: Repeating these two steps visits every digit exactly once, from last to first, with no need to know how many digits the number has in advance.  
>   
> Observation 4: The moment a digit is 0, or does not divide the original number evenly, that number can be rejected immediately, no need to check its remaining digits.

This leads to checking each candidate number by peeling off digits arithmetically, rather than converting to a string and back.

---

## 6. Brute Force Solution

For every number in the range, convert it to a string, convert each character back into a digit, and check that digit against the original number.

### Step by step algorithm

- For every num from left to right, convert num to a string.
- For each character in that string, convert it back to an integer digit.
- If the digit is 0, or num is not divisible by it, reject num.
- If every digit passes, add num to the result list.

![](../images/self-dividing-numbers/1785399918783-656405353.png)

*Brute force flow: convert to a string, then convert each character back to a digit*

**python**

```python
def self_dividing_numbers(left, right):
    result = []
    for num in range(left, right + 1):
        ok = True
        for ch in str(num):                  # convert to a string, then inspect each character
            digit = int(ch)
            if digit == 0 or num % digit != 0:
                ok = False
                break
        if ok:
            result.append(num)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> selfDividingNumbers(int left, int right) {
        List<Integer> result = new ArrayList<>();
        for (int num = left; num <= right; num++) {
            boolean ok = true;
            for (char ch : String.valueOf(num).toCharArray()) {  // convert to a string, then inspect each character
                int digit = ch - '0';
                if (digit == 0 || num % digit != 0) { ok = false; break; }
            }
            if (ok) result.add(num);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> selfDividingNumbers(int left, int right) {
    vector<int> result;
    for (int num = left; num <= right; num++) {
        bool ok = true;
        for (char ch : to_string(num)) {           // convert to a string, then inspect each character
            int digit = ch - '0';
            if (digit == 0 || num % digit != 0) { ok = false; break; }
        }
        if (ok) result.push_back(num);
    }
    return result;
}
```

### Why the code is written this way

- Converting num to a string makes each digit directly readable as a character, at the cost of an allocation for every single candidate number.
- Each character is converted back to an integer digit before the divisibility check can be applied.

---

## 7. Analyze the Brute Force

### Dry run for num = 128

| Character | Digit | Divides 128? |
|---|---|---|
| '1' | 1 | yes |
| '2' | 2 | yes |
| '8' | 8 | yes (128 / 8 = 16) |

> **Time and Space Complexity**
> 
> **Time:** O((right minus left) times the number of digits), with a string conversion for every candidate.  
> **Space:** O(number of digits) per candidate, for the temporary string.

**Limitation:** the string conversion and character-to-digit conversion are both unnecessary overhead, digits can be read directly from a number with ordinary arithmetic.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the string conversion is unnecessary: a number's last digit is always available directly as num modulo 10, no conversion needed.  
>   
> How to move to the next digit: integer division by 10 removes the last digit, revealing the next one.  
>   
> How to know when every digit has been checked: the process naturally stops once the number has been divided down to 0.  
>   
> The core idea: peel digits off arithmetically with modulo and integer division, checking and discarding each one, instead of converting to and from a string.

For each candidate number, repeatedly take its value modulo 10 to get the last digit, check that digit against the original number, then integer-divide by 10 to remove it, continuing until nothing remains.

---

## 9. Optimized Solution

### Dry run for num = 128

| Remaining value | Last digit (%% 10) | Divides 128? | Next remaining value (// 10) |
|---|---|---|---|
| 128 | 8 | yes | 12 |
| 12 | 2 | yes | 1 |
| 1 | 1 | yes | 0 (stop) |

![](../images/self-dividing-numbers/1785399920190-772414550.png)

*Optimized flow: peel off digits arithmetically, no string conversion*

**python**

```python
def self_dividing_numbers(left, right):
    result = []
    for num in range(left, right + 1):
        n, ok = num, True
        while n > 0:
            digit = n % 10                        # last digit, no string needed
            if digit == 0 or num % digit != 0:
                ok = False
                break
            n //= 10                                # remove that digit
        if ok:
            result.append(num)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> selfDividingNumbers(int left, int right) {
        List<Integer> result = new ArrayList<>();
        for (int num = left; num <= right; num++) {
            int n = num;
            boolean ok = true;
            while (n > 0) {
                int digit = n % 10;                   // last digit, no string needed
                if (digit == 0 || num % digit != 0) { ok = false; break; }
                n /= 10;                                 // remove that digit
            }
            if (ok) result.add(num);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> selfDividingNumbers(int left, int right) {
    vector<int> result;
    for (int num = left; num <= right; num++) {
        int n = num;
        bool ok = true;
        while (n > 0) {
            int digit = n % 10;                       // last digit, no string needed
            if (digit == 0 || num % digit != 0) { ok = false; break; }
            n /= 10;                                     // remove that digit
        }
        if (ok) result.push_back(num);
    }
    return result;
}
```

### Why This Works

Modulo 10 always isolates a number's last digit, and integer division by 10 always removes it, so repeating those two operations visits every digit exactly once, from last to first, without ever needing a string representation.

> **Time and Space Complexity**
> 
> **Time:** O((right minus left) times the number of digits), the same order as the brute force, but with cheaper constant-factor work per digit.  
> **Space:** O(1) extra per candidate, no temporary string allocated.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (string conversion per digit) | O(range times digits) | O(digits) per candidate | Correct and clear, but allocates a string for every candidate. |
| Optimized (arithmetic digit extraction) | O(range times digits) | O(1) per candidate | Slightly cleaner and avoids unnecessary allocation, same asymptotic class. |

---

## 11. Key Takeaways

Self Dividing Numbers is a straightforward digit-extraction exercise: the only real decision is whether to read digits through a string or directly with modulo and integer division, the latter being the more idiomatic, allocation-free approach.

### Common Mistakes

- Forgetting that a 0 digit always disqualifies a number, since division by zero is undefined.
- Checking the digit against the wrong value, remember it is the ORIGINAL num that must be divisible by each digit, not the shrinking remainder.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| left equals right | The result is either that single number, or an empty list. |
| A number contains a 0 digit | It is always excluded, regardless of its other digits. |

### Interview Tips

Mentioning that the check must be against the original number, not the digit-by-digit shrinking value, heads off a subtle and easy-to-make bug before it happens.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid converting to a string"**, think: modulo 10 for the last digit, integer division by 10 to remove it.

### Interview Follow-up Questions

- How would you count self-dividing numbers in a range without materializing the full list?
- How does this digit-extraction technique generalize to checking other digit-based properties, like digit sums or palindromic numbers?

### Pattern Connections

- Any digit-manipulation problem that extracts digits with modulo and integer division instead of string conversion.

> **Complexity Summary**
> 
> Both versions run in O((right minus left) times the number of digits) time; the optimized version uses O(1) extra space per candidate instead of allocating a string.

---

## 12. Final Summary

- **Pattern:** arithmetic digit extraction using modulo and integer division.
- **Core Idea:** peel off and check each digit directly with num modulo 10 and integer division by 10, instead of converting to and from a string.
- **Time:** O(range times digits) for both versions.
- **Space:** O(digits) per candidate for the brute force, O(1) for the optimized version.
- **Most Important Observation:** a zero digit always disqualifies a number immediately, and every digit must divide the ORIGINAL number, not a shrinking remainder.
- **Interview Difficulty:** straightforward; the main value is writing clean, allocation-free digit extraction.
- **One line memory trick:** modulo 10 for the digit, integer divide by 10 to move on.

---

# Practice in the code editor

## Problem

A self-dividing number is a number that is divisible by every digit it contains.

For example, 128 is a self-dividing number because 128 % 1 == 0, 128 % 2 == 0, and 128 % 8 == 0.

A self-dividing number is not allowed to contain the digit zero, so numbers such as 10, 20 or 101 are never self-dividing. Every number from 1 to 9 is self-dividing, because it is divisible by its only digit, itself. A digit that occurs several times only has to divide the number once (for example 22 is self-dividing).

Given two integers left and right, return a list of all the self-dividing numbers in the range [left, right] (both ends inclusive), in increasing order.

Input format: A single line containing two integers left and right separated by a space.

Output format: Print every self-dividing number in [left, right] in increasing order on one line, separated by single spaces. If there is no self-dividing number in the range, print an empty line.

## Examples

**Example 1**

```
Input:  left = 1, right = 22
Output: [1,2,3,4,5,6,7,8,9,11,12,15,22]
```

1 to 9 are all self-dividing. 10 and 20 contain a zero. 11 is divisible by 1, 12 by 1 and 2, 15 by 1 and 5, 22 by 2. Numbers such as 13 (not divisible by 3), 14 (not divisible by 4) or 21 (not divisible by 2) are excluded.
**Example 2**

```
Input:  left = 47, right = 85
Output: [48,55,66,77]
```

48 is divisible by 4 and 8, and 55, 66 and 77 are divisible by their repeated digit. No other number in the range qualifies.
**Example 3**

```
Input:  left = 10, right = 10
Output: 
```

The only number in the range is 10, which contains the digit 0, so the list is empty and an empty line is printed.

## Constraints

- `1 <= left <= right <= 10^4`

## Hints

<details><summary>Hint 1</summary>

A number's last digit is always that number modulo 10.

</details>

<details><summary>Hint 2</summary>

Integer division by 10 removes the last digit, revealing the next one.

</details>

<details><summary>Hint 3</summary>

Any digit equal to 0 immediately disqualifies the number.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int left, right;
    cin >> left >> right;

    // Write your solution here.
    // Print every self-dividing number from left to right, space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int left = sc.nextInt(), right = sc.nextInt();

        // Write your solution here.
        // Print every self-dividing number from left to right, space-separated.
    }
}

```

**python**

```python
def main():
    left, right = map(int, input().split())

    # Write your solution here.
    # Print every self-dividing number from left to right, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [left, right] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);

// Write your solution here.
// Print every self-dividing number from left to right, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
1 22
```

Expected output:

```
1 2 3 4 5 6 7 8 9 11 12 15 22
```
**Test 2**

Input:

```
47 85
```

Expected output:

```
48 55 66 77
```

