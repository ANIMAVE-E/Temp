# Find Numbers with Even Number of Digits

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: arrays, math · Category: Dsa Intro Warmup

> Brute force to optimized: converting each number to a string versus counting digits with division or simple range checks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-numbers-with-even-number-of-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/find-numbers-with-even-number-of-digits

## 1. Problem Statement

**Problem Summary:** Count how many numbers in the array have an even number of decimal digits.

| Aspect | Detail |
|---|---|
| Input | An array nums of positive integers up to 10^5 |
| Output | How many of them have an even digit count |
| Key Insight | The digit count of x is how many times you can divide it by 10 before it reaches 0 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Number of digits" | Repeated division by 10, or log10 |
| Count the elements that satisfy a property | One pass with a counter |
| Small fixed value range | Digit counts can be read from simple ranges |

---

## 3. Understand the Problem

For each number we find how many digits it has and check whether that count is even. We add one to the answer for every number that passes. The whole problem is one loop plus a small digit counting helper.

> **Analogy: Counting Zeros on a Cheque**
> 
> To know how many digits an amount has, you could write it out and count the characters, or you could keep chopping off the last digit until nothing is left, counting each chop. Both give the same count; one needs paper, the other does not.

---

## 4. Understand with Examples

### Example: nums = [12,345,2,6,7896]

Digit counts are 2, 3, 1, 1, 4. The even ones are 2 and 4, so the answer is 2.

### Example: nums = [555,901,482,1771]

Digit counts are 3, 3, 3, 4. Only 1771 counts, so the answer is 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The digit count of x equals the length of str(x).  
>   
> Observation 2: It also equals the number of times we can do x = x / 10 before x becomes 0.  
>   
> Observation 3: With nums[i] <= 10^5, even digit counts happen only for 10..99, 1000..9999 and 100000.

Any of these works; the arithmetic version avoids building strings.

---

## 6. Brute Force Solution

Convert every number to a string, take its length, and count the numbers whose length is even.

**python**

```python
def find_numbers(nums):
    count = 0
    for x in nums:
        if len(str(x)) % 2 == 0:
            count += 1
    return count
```

**java**

```java
class Solution {
    public int findNumbers(int[] nums) {
        int count = 0;
        for (int x : nums) {
            if (String.valueOf(x).length() % 2 == 0) count++;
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
    int findNumbers(vector<int>& nums) {
        int count = 0;
        for (int x : nums) {
            if (to_string(x).size() % 2 == 0) count++;
        }
        return count;
    }
};
```

### Why the code is written this way

- The string form of a positive integer has exactly one character per digit.
- % 2 == 0 tests whether the length is even.
- Each conversion allocates a small temporary string.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * d), where d is the number of digits (at most 6).  
> **Space:** O(d) for each temporary string.

**Limitation:** it allocates a new string for every number just to read its length. Counting digits with arithmetic needs no memory at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Count digits by repeatedly dividing by 10: each division removes one digit. The number of divisions until the value hits 0 is the digit count. This uses O(1) memory and no allocations.

Arithmetic digit counting gives the same answer without creating strings.

---

## 9. Optimized Solution

### Dry run for nums = [12, 345, 7896]

| x | Divisions | Digits | Even? | count |
|---|---|---|---|---|
| 12 | 12 -> 1 -> 0 | 2 | yes | 1 |
| 345 | 345 -> 34 -> 3 -> 0 | 3 | no | 1 |
| 7896 | 7896 -> 789 -> 78 -> 7 -> 0 | 4 | yes | 2 |

**python**

```python
def find_numbers(nums):
    count = 0
    for x in nums:
        digits = 0
        while x > 0:
            digits += 1
            x //= 10
        if digits % 2 == 0:
            count += 1
    return count
```

**java**

```java
class Solution {
    public int findNumbers(int[] nums) {
        int count = 0;
        for (int x : nums) {
            int digits = 0;
            while (x > 0) {
                digits++;
                x /= 10;
            }
            if (digits % 2 == 0) count++;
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
    int findNumbers(vector<int>& nums) {
        int count = 0;
        for (int x : nums) {
            int digits = 0;
            while (x > 0) {
                digits++;
                x /= 10;
            }
            if (digits % 2 == 0) count++;
        }
        return count;
    }
};
```

### Why This Works

Integer division by 10 drops exactly the last digit, so a positive number with d digits reaches 0 after exactly d divisions. Every number is checked once, and the counter increases only when that d is even.

> **Time and Space Complexity**
> 
> **Time:** O(n * d) with d <= 6, effectively O(n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| String length | O(n * d) | O(d) per number | Fine and readable. |
| Divide by 10 | O(n * d) | O(1) | Recommended: no allocations. |
| Range checks | O(n) | O(1) | Fastest, but tied to the value limit. |

---

## 11. Key Takeaways

Counting digits by repeated division by 10 is a basic tool that shows up in many number problems: reversing numbers, checking palindromes and summing digits.

### Common Mistakes

- Treating 0 as having 0 digits (here values start at 1, but in general 0 has one digit).
- Using log10 with floating point and getting off by one at powers of 10.
- Counting numbers with an odd digit count by mistake.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single digit numbers | Odd digit count, not counted. |
| 100000 | 6 digits, counted. |
| Powers of ten such as 10 and 1000 | 2 and 4 digits, both counted. |

### Interview Tips

Offer the string solution for clarity, then the arithmetic one for efficiency. Mentioning the log10 pitfall shows awareness of floating point issues.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the numbers can be negative"**, think: count the digits of the absolute value, and remember the minus sign is not a digit.

### Interview Follow-up Questions

- How would you count digits of a number stored as a string with leading zeros?
- How would you sum the digits instead of counting them?
- Can you solve it with no loop per number using only comparisons?

### Pattern Connections

- Reverse Integer (peeling digits with % 10 and / 10).
- Add Digits (digit sums).
- Palindrome Number (comparing digits arithmetically).

> **Complexity Summary**
> 
> All versions run in linear time; the arithmetic version uses O(1) extra space.

---

## 12. Final Summary

- **Pattern:** digit counting.
- **Tool:** divide by 10 until zero.
- **Check:** digits % 2 == 0.
- **Time:** O(n * d); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an array nums of integers, return how many of them contain an even number of digits.

Count the digits of each number in its normal decimal form, without leading zeros. For example 12 has 2 digits (even) and 345 has 3 digits (odd).

Input format: the first line is n. The second line has the n integers of nums.

Output format: a single integer, how many numbers have an even number of digits.

## Examples

**Example 1**

```
Input:  nums = [12,345,2,6,7896]
Output: 2
```

12 has 2 digits (even), 345 has 3 (odd), 2 and 6 have 1 (odd) and 7896 has 4 (even). Only 12 and 7896 have an even number of digits.
**Example 2**

```
Input:  nums = [555,901,482,1771]
Output: 1
```

Only 1771 has an even number of digits.

## Constraints

- `1 <= nums.length <= 500`
- `1 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Count the digits of a number by dividing by 10 until it becomes 0.

</details>

<details><summary>Hint 2</summary>

Or convert it to a string and take the length.

</details>

<details><summary>Hint 3</summary>

Since nums[i] <= 10^5, a number has an even digit count exactly when it is in [10, 99], [1000, 9999] or equals 100000.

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
5
12 345 2 6 7896
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
555 901 482 1771
```

Expected output:

```
1
```

