# Nth Digit

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: math · Category: Maths Geometry

> Brute force to optimized: building the digit sequence one number at a time versus skipping whole digit-length groups arithmetically.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/nth-digit  
Code editor: https://algorithmxlr8.io/solve-dsa/nth-digit

## 1. Problem Statement

**Problem Summary:** Given an integer n, return the nth digit of the infinite sequence formed by writing positive integers in order: 1, 2, 3, 4, 5, 6, 7, 8, 9, 1, 0, 1, 1, 1, 2, and so on.

![](../images/nth-digit/1785406698515-436558580.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, a position in the infinite digit sequence |
| Output | The single digit at that position |
| Goal | Find it directly with arithmetic, without building the sequence digit by digit |
| Constraints | 1 <= n <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Numbers with the same digit count form a predictable, countable group | Group the sequence by digit-length (1-digit, 2-digit, 3-digit, ...), each contributing a known total digit count |
| n could be up to 2 billion, far too large to build the sequence directly | Skip entire digit-length groups arithmetically, instead of counting digit by digit |

---

## 3. Understand the Problem

Concatenating every positive integer in order (1, 2, 3, ..., 9, 10, 11, ...) forms an infinite string of digits. Find the single digit sitting at position n in that string.

> **Analogy: Finding a Specific Character on an Infinitely Long Numbered Scroll**
> 
> Picture an infinitely long scroll where someone has written out every counting number back to back with no spaces, 123456789101112..., and needing to find the exact character at a given position, without physically writing out billions of digits first.

![](../images/nth-digit/1785406700217-517288097.png)

*Numbers group by digit-length, each group contributing a known, countable number of digits*

---

## 4. Understand with Examples

### Example: n = 3

The sequence begins 1, 2, 3, ...; the 3rd digit is 3.

### Example: n = 11

The sequence is 1,2,3,4,5,6,7,8,9,1,0,1,1,... (from 10, then 11); the 11th digit (1-indexed) is 0, the second digit of the number 10.

---

## 5. How Should We Think?

Before building the sequence character by character, notice that numbers group naturally by how many digits they have, and each group's total digit contribution is easy to compute directly.

> 💡 **Building the Intuition**
> 
> Observation 1: There are 9 one-digit numbers (1 through 9), contributing 9 times 1 equals 9 digits total; 90 two-digit numbers (10 through 99), contributing 90 times 2 equals 180 digits; and in general, 9 times 10 to the power (digits minus 1) numbers with that many digits.  
>   
> Observation 2: Subtracting each group's total digit count from n, one group at a time, until n fits within the CURRENT group, identifies exactly which digit-length group the target digit falls into.  
>   
> Observation 3: Once the correct group is found, dividing the (adjusted) remaining n by the digit-length identifies exactly which number within that group contains the target digit.  
>   
> Observation 4: The remainder from that division identifies exactly which digit, within that specific number, is the answer.

This leads to arithmetically skipping whole digit-length groups, then directly computing the specific number and digit position within it.

---

## 6. Brute Force Solution

Build the digit sequence one number at a time, appending its digits, until reaching position n.

### Step by step algorithm

- Start building a string by appending "1", "2", "3", and so on.
- Stop appending once the string's length reaches or exceeds n.
- Return the character at position n minus 1 (0-indexed) in that string.

![](../images/nth-digit/1785406701791-323230234.png)

*Brute force flow: build the sequence one digit at a time until reaching position n*

**python**

```python
def find_nth_digit(n):
    digits = []
    num = 1
    while len(digits) < n:
        digits.extend(str(num))          # append this number's digits one at a time
        num += 1
    return digits[n - 1]
```

**java**

```java
public class Main {
    static char findNthDigit(int n) {
        StringBuilder sb = new StringBuilder();
        int num = 1;
        while (sb.length() < n) {
            sb.append(num);                   // append this number's digits one at a time
            num++;
        }
        return sb.charAt(n - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

char findNthDigit(int n) {
    string s;
    int num = 1;
    while ((int)s.size() < n) {
        s += to_string(num);                  // append this number's digits one at a time
        num++;
    }
    return s[n - 1];
}
```

### Why the code is written this way

- Numbers are appended one at a time, in order, exactly matching the sequence's own definition.
- The process continues until the built string is long enough to contain position n directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), potentially appending digits from roughly n divided by (average digit length) numbers.  
> **Space:** O(n), storing the entire built sequence up to position n.

**Limitation:** with n up to about 2 billion, both building and storing a sequence that long is completely impractical; the digit groups need to be skipped arithmetically instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why building the sequence is unnecessary: each digit-length group's total contribution (how many digits all its numbers add up to) can be computed directly, without listing a single number.  
>   
> How to find the right group: subtract each group's total digit count from n, moving to longer digit-length groups, until n fits within the group currently being considered.  
>   
> How to find the specific number: within that group, dividing the (by-now adjusted) n by the digit length identifies how many whole numbers into the group to skip.  
>   
> How to find the specific digit: the remainder identifies exactly which digit within that specific number is the answer.  
>   
> The core idea: skip entire digit-length groups arithmetically, then compute the exact number and digit position directly.

Track the current digit length (starting at 1), how many numbers exist at that length (starting at 9), and the first number at that length (starting at 1). While n exceeds the total digits contributed by the current length group, subtract that total from n and advance to the next length group. Once n fits within the current group, compute the exact number and digit index directly from n and the digit length.

---

## 9. Optimized Solution

### Dry run for n = 11

| Step | Digits, count, start | n after adjustment |
|---|---|---|
| Length 1: 9 numbers, 9 digits total | n = 11 > 9 | n -= 9, n = 2; move to length 2 |
| Length 2: 90 numbers, 180 digits total | n = 2 <= 180 | stop here, this is the right group |
| Compute the number | start (10) + (n-1)//digits = 10 + 0 = 10 | digit index (n-1) % digits = 1 |
| Result | "10"[1] | '0' |

![](../images/nth-digit/1785406703238-484991511.png)

*Optimized flow: skip whole digit-length groups, then compute the exact number and digit*

**python**

```python
def find_nth_digit(n):
    digits, count, start = 1, 9, 1
    while n > digits * count:                 # skip this whole digit-length group
        n -= digits * count
        digits += 1
        count *= 10
        start *= 10

    num = start + (n - 1) // digits             # the specific number containing the target digit
    idx = (n - 1) % digits                        # the specific digit within that number
    return str(num)[idx]
```

**java**

```java
public class Main {
    static char findNthDigit(int n) {
        int digits = 1;
        long count = 9, start = 1;
        while (n > digits * count) {                 // skip this whole digit-length group
            n -= digits * count;
            digits++;
            count *= 10;
            start *= 10;
        }
        long num = start + (n - 1) / digits;             // the specific number containing the target digit
        int idx = (n - 1) % digits;                        // the specific digit within that number
        return String.valueOf(num).charAt(idx);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

char findNthDigit(long long n) {
    long long digits = 1, count = 9, start = 1;
    while (n > digits * count) {                    // skip this whole digit-length group
        n -= digits * count;
        digits++;
        count *= 10;
        start *= 10;
    }
    long long num = start + (n - 1) / digits;             // the specific number containing the target digit
    int idx = (n - 1) % digits;                             // the specific digit within that number
    return to_string(num)[idx];
}
```

### Why This Works

Each digit-length group contributes exactly (digit count) times (how many numbers have that many digits) digits in total, a value computable directly without listing any numbers. Subtracting these totals one group at a time correctly locates which group the target digit falls into; within that group, integer division and modulo directly locate the specific number and digit position, since every number in the group contributes the same, fixed number of digits.

> **Time and Space Complexity**
> 
> **Time:** O(log n), since the number of digit-length groups grows logarithmically with n.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build the sequence digit by digit) | O(n) | O(n) | Correct, but completely impractical for large n. |
| Optimized (skip digit-length groups arithmetically) | O(log n) | O(1) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

Nth Digit is a pure arithmetic problem once the sequence is understood as a series of digit-length groups, each with a directly computable size; no digit ever needs to be materialized before the exact one requested is located.

### Common Mistakes

- Off-by-one errors converting between 1-indexed n and 0-indexed string positions.
- Forgetting to update "start" (the first number in each digit-length group) alongside "count" and "digits" as the loop advances.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 through 9 | Directly returns n itself, still within the 1-digit group. |
| n at the very start of a new digit-length group (like n = 10) | Correctly lands on the first digit of the first number in that new group. |

### Interview Tips

Explaining the digit-length grouping and its directly computable size up front, before diving into the arithmetic, shows the core insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n can be up to 2 billion, how do you avoid building the sequence"**, think: group numbers by digit length, and skip whole groups arithmetically.

### Interview Follow-up Questions

- How would this problem change if the sequence started counting from 0 instead of 1?
- How would you find the STARTING position of a given number n in this sequence, the reverse of this problem?

### Pattern Connections

- Any problem involving grouping numbers by digit-length and computing group sizes directly, a common number-theory technique.

> **Complexity Summary**
> 
> The brute force runs in O(n) time and space. The optimized group-skipping approach runs in O(log n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** grouping numbers by digit length, and skipping whole groups arithmetically.
- **Core Idea:** each digit-length group contributes a directly computable number of digits; subtract group totals from n until landing in the right group, then compute the exact number and digit position with division and modulo.
- **Time:** O(n) for the brute force, O(log n) for the optimized approach.
- **Space:** O(n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** every digit-length group's total digit contribution is computable directly, with no need to enumerate any numbers.
- **Interview Difficulty:** the arithmetic is straightforward once the digit-grouping insight is recognized; careful indexing is the main pitfall.
- **One line memory trick:** skip whole digit-length groups, then divide and mod to land on the exact digit.

---

# Practice in the code editor

## Problem

Given an integer n, return the nth digit of the infinite integer sequence [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, ...].

Imagine writing all positive integers one after another without any separators: 123456789101112131415... Digits are counted from 1. So the 1st digit is 1, the 9th digit is 9, the 10th digit is the 1 of the number 10, and the 11th digit is the 0 of the number 10. Return the single digit found at position n.

Because n can be as large as 2^31 - 1, the sequence cannot be built explicitly. There are 9 one-digit numbers, 90 two-digit numbers, 900 three-digit numbers and so on, which together contribute 9, 180, 2700, ... digits; use these counts to find which number contains the nth digit and which of its digits it is.

Input format: A single line containing the integer n.

Output format: Print a single digit: the nth digit of the sequence.

## Examples

**Example 1**

```
Input:  n = 3
Output: 3
```

The first nine digits of the sequence are the numbers 1 to 9 themselves, so the 3rd digit is 3.
**Example 2**

```
Input:  n = 11
Output: 0
```

The 11th digit of the sequence 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, ... is a 0, which is part of the number 10.
**Example 3**

```
Input:  n = 1000000000
Output: 1
```

The numbers with 1 to 8 digits use 788888889 digits in total. The remaining 211111111 digits fall among the 9 digit numbers starting at 100000000. Position 211111111 lands on the first digit of 100000000 + 23456790 = 123456790, which is 1.

## Constraints

- `1 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Numbers with the same digit count form a group with a directly computable total digit contribution.

</details>

<details><summary>Hint 2</summary>

Subtract each group's total from n until n fits within the current group.

</details>

<details><summary>Hint 3</summary>

Use division and modulo to find the exact number and digit position within that group.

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
    // Print the nth digit of the sequence 123456789101112...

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
        // Print the nth digit of the sequence 123456789101112...
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the nth digit of the sequence 123456789101112...


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print the nth digit of the sequence 123456789101112...

```

## Sample test cases

**Test 1**

Input:

```
3
```

Expected output:

```
3
```
**Test 2**

Input:

```
11
```

Expected output:

```
0
```

