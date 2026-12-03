# Plus One

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: arrays, maths · Category: Maths Geometry

> Converting digits to one big number versus the safe digit by digit carry walk from the end of the array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/plus-one  
Code editor: https://algorithmxlr8.io/solve-dsa/plus-one

## 1. Problem Statement

**Problem Summary:** digits is an array representing a large integer, one digit per array position, most significant digit first. Add one to this integer and return the new digit array.

![](../images/plus-one/1786173454769-463644201.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | digits, an array where each value is a single digit from 0 to 9, with no leading zero except when the number itself is 0. |
| Output | A new digit array representing the original number plus one. |
| Constraint | The number can be very large, larger than what a normal integer type can hold, so the digits must be handled one at a time. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Carry propagation from the last digit backward, the same idea used in manual addition on paper. |
| Difficulty | Beginner |
| Tags | Arrays, Maths |
| Interview Focus | Handling the carry correctly when many trailing digits are 9, including the case where a brand new digit must be added at the front. |

---

## 3. Understand the Problem

Adding one to a number written digit by digit works exactly like adding one on paper. Only the last digit changes at first. It only affects the digit before it when that last digit was a 9 and rolls over to 0.

> **Think of a car odometer made of separate digit wheels. Adding one usually only turns the last wheel. But when a wheel is already at 9, it rolls back to 0 and pushes the wheel next to it forward by one, and this can keep happening all the way to the front.**
> 
> Analogy: An Odometer Rolling Over

![](../images/plus-one/1786173455468-267174311.png)

*The last digit is a 9, adding one makes it roll over to 0 with a carry*

---

## 4. Understand with Examples

### Example: digits equal to 1, 2, 3

| Step | Result |
|---|---|
| Add one to the last digit, 3 becomes 4 | no carry needed |
| Answer | 1, 2, 4 |

### Example: digits equal to 1, 2, 9

| Step | Result |
|---|---|
| Last digit 9 plus 1 becomes 10 | write 0, carry 1 to the previous digit |
| Previous digit 2 plus carry 1 becomes 3 | no further carry |
| Answer | 1, 3, 0 |

### Edge case: digits equal to 9, 9, 9

Every digit is a 9, so the carry travels all the way through and a brand new digit, 1, must be added at the very front. The answer becomes 1, 0, 0, 0.

---

## 5. How Should We Think?

This problem is simply digit by digit addition, exactly the way it is taught by hand, just written as code.

> 💡 **How Should We Think?**
> 
> Observation 1: Only the last digit changes at first, and it only affects the digit before it if a carry is produced.  
>   
> Observation 2: A carry is produced only when a digit becomes 10 after adding one, which only happens when that digit was 9.  
>   
> Observation 3: In the worst case, every digit is 9, and the carry must move through the entire array, needing one brand new digit at the very front.  
>   
> Observation 4: Working from the last digit backward, using a simple loop, naturally matches how carries move in normal addition.

![](../images/plus-one/1786173456233-770083901.png)

*Carry keeps moving left only while digits are 9*

Seeing this as the same carry process used in manual addition makes the digit by digit solution the natural choice, rather than converting the whole array into one large number.

---

## 6. Brute Force Solution

Read the digits as one big number, add one to that number, then split the result back into digits.

### Step by step algorithm

- Build a number by combining every digit in order.
- Add 1 to that number.
- Convert the new number back into a list of its digits.

![](../images/plus-one/1786173457070-169957956.png)

*Brute force, treat digits as one big number*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> plusOne(vector<int>& digits) {
    string numStr;
    for (int d : digits) numStr += ('0' + d);
    long long number = stoll(numStr) + 1;         // works only while the number fits in a long long
    string resultStr = to_string(number);
    vector<int> result;
    for (char c : resultStr) result.push_back(c - '0');
    return result;
}

int main() {
    vector<int> digits = {1, 2, 9};
    vector<int> result = plusOne(digits);
    for (int d : result) cout << d << " ";
    return 0;
}
```

**java**

```java
public class Main {
    int[] plusOne(int[] digits) {
        StringBuilder sb = new StringBuilder();
        for (int d : digits) sb.append(d);
        long number = Long.parseLong(sb.toString()) + 1;   // works only while the number fits in a long
        String resultStr = String.valueOf(number);
        int[] result = new int[resultStr.length()];
        for (int i = 0; i < resultStr.length(); i++) {
            result[i] = resultStr.charAt(i) - '0';
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] result = solution.plusOne(new int[]{1, 2, 9});
        for (int d : result) System.out.print(d + " ");
    }
}
```

**python**

```python
def plus_one(digits):
    number_str = "".join(str(d) for d in digits)
    number = int(number_str) + 1              # Python handles very large numbers natively
    return [int(c) for c in str(number)]


if __name__ == "__main__":
    print(plus_one([1, 2, 9]))
```

### Why the code is written this way

- Combining digits into one number reuses normal addition instead of writing custom carry logic.
- Splitting the result string back into digits gives the answer in the same shape as the input.
- In C++ and Java, this approach is limited by how large a number the long or long long type can hold, which is a real limitation for very long digit arrays.

---

## 7. Analyze the Brute Force

This gives the correct answer for numbers that fit inside the chosen integer type.

> **Note**
> 
> **Time:** O(n), to build the number and to split it back into digits.  
> **Space:** O(n), for the string representations used along the way.

**Limitation:** in C++ and Java, this fails for digit arrays longer than what a long or long long can safely hold, since the number would overflow. Python does not have this problem, but the same digit by digit approach is still the more general and safer solution across all languages.

---

## 8. Optimize the Solution

> 💡 **Why Digit By Digit Is Safer**
> 
> Why converting to one big number is risky: a digit array can represent a number far larger than any fixed size integer type can store, so building that number directly can overflow in C++ and Java.  
>   
> What changes: process digits directly from the end, adding the carry as we go, without ever forming the whole number at once.

Start from the last digit. Add one to it. If it becomes 10, set it to 0 and move to the digit before it, carrying the extra one. If it does not become 10, stop immediately since there is nothing left to carry. If the loop finishes because every digit was a 9, insert a new 1 at the very front.

---

## 9. Optimized Solution

Only the digits actually affected by the carry are touched, everything before the first non 9 digit from the end stays exactly the same.

### Dry run for digits equal to 9, 9, 9

| Index | Digit Before | Action | Digit After |
|---|---|---|---|
| 2 | 9 | becomes 10, write 0, carry 1 | 0 |
| 1 | 9 | becomes 10, write 0, carry 1 | 0 |
| 0 | 9 | becomes 10, write 0, carry 1 | 0 |
| new front | none | carry still 1 after the loop, insert 1 at the front | final answer 1, 0, 0, 0 |

![](../images/plus-one/1786173458701-564697801.png)

*All nines case, carry travels through every digit*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> plusOne(vector<int>& digits) {
    for (int i = (int)digits.size() - 1; i >= 0; i--) {
        if (digits[i] < 9) {
            digits[i]++;                 // no carry needed, we are done
            return digits;
        }
        digits[i] = 0;                   // this digit was 9, it rolls over to 0
    }
    digits.insert(digits.begin(), 1);    // carry survived past the first digit
    return digits;
}

int main() {
    vector<int> digits = {9, 9, 9};
    vector<int> result = plusOne(digits);
    for (int d : result) cout << d << " ";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int[] plusOne(int[] digits) {
        for (int i = digits.length - 1; i >= 0; i--) {
            if (digits[i] < 9) {
                digits[i]++;               // no carry needed, we are done
                return digits;
            }
            digits[i] = 0;                 // this digit was 9, it rolls over to 0
        }
        int[] result = new int[digits.length + 1];
        result[0] = 1;                     // carry survived past the first digit
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] result = solution.plusOne(new int[]{9, 9, 9});
        for (int d : result) System.out.print(d + " ");
    }
}
```

**python**

```python
def plus_one(digits):
    for i in range(len(digits) - 1, -1, -1):
        if digits[i] < 9:
            digits[i] += 1              # no carry needed, we are done
            return digits
        digits[i] = 0                   # this digit was 9, it rolls over to 0
    return [1] + digits                 # carry survived past the first digit


if __name__ == "__main__":
    print(plus_one([9, 9, 9]))
```

### Why This Works

Adding one can only ever change the digits from the end up to the first digit that is not 9. That digit simply increases by one, and everything before it stays untouched. The only special situation is when every digit is a 9, in which case a brand new digit must be added at the front, exactly as an odometer would grow an extra wheel.

> **Note**
> 
> **Time:** O(n) in the worst case, though usually much faster since carries rarely travel through the whole array.  
> **Space:** O(1) extra space, or O(n) only in the rare all nines case, where a new array must be returned.

---

## 10. Complexity Comparison

![](../images/plus-one/1786173459667-726611972.png)

*Digit by digit carry handling is safer for very large numbers*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Convert to one big number | O(n) | O(n) | Can overflow in C++ and Java for long digit arrays, not fully safe. |
| Digit by digit carry | O(n) | O(1) usually | This is the expected solution, safe for digit arrays of any length. |

---

## 11. Key Takeaways

This problem is a simple but classic exercise in manual carry handling, the same idea used in addition, multiplication, and other big number problems asked in interviews.

### Common Mistakes

- Converting the digits into a fixed size integer type, which silently breaks for very large inputs.
- Forgetting the all nines case, where a brand new digit must be inserted at the front.
- Continuing the loop even after a digit that does not need a carry, which wastes time without changing the answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single digit 9 | Becomes two digits, 1 and 0. |
| No 9 at all, such as 1, 2, 3 | Only the last digit changes. |
| All digits are 9 | Every digit becomes 0 and a new 1 is added at the front. |

### Interview Tips

Mention early that treating the digits as one big number can overflow for long inputs in languages like C++ and Java, and that the digit by digit carry approach is the general and safe solution in every language.

> **Note**
> 
> If the interviewer asks **"what if we had to subtract one instead"**, think: the same backward loop works, but now borrowing happens whenever a digit is 0 instead of carrying when it is 9.

### Interview Follow-up Questions

- How would you add two arbitrary digit arrays together, not just add one?
- How would you handle a request to subtract one instead of adding one?
- What changes if the digits array could represent a negative number with a sign?

### Pattern Connections

- Add Binary and Multiply Strings, which use the exact same carry propagation idea for different number bases and operations.
- Any problem representing a huge number as a digit array, where normal fixed size integer types are not large enough.

> **Note**
> 
> Brute force: O(n) time, O(n) space, and unsafe for very large inputs in fixed size integer types. Optimized: O(n) time worst case, O(1) extra space in most cases.

---

## 12. Final Summary

- **Pattern:** carry propagation from the last digit backward, the same process used in manual addition.
- **Core Idea:** only digits affected by a carry ever change, and the carry only continues past a digit that was already a 9.
- **Time:** O(n) for both solutions in the worst case.
- **Space:** O(n) for the big number conversion, O(1) extra space in most cases for the digit by digit approach.
- **Most Important Observation:** a digit array can represent numbers far larger than any fixed size integer type, so digit by digit handling is the safe general solution.
- **Interview Difficulty:** easy overall, the all nines edge case is the detail that is easy to miss.
- **One line memory trick:** add one to the last digit, carry left through every 9, add a new digit at the front if the carry survives.

---

# Practice in the code editor

## Problem

You are given a large integer represented as an integer array digits, where each digits[i] is the i-th digit of the integer. The digits are ordered from most significant to least significant in left-to-right order. The large integer does not contain any leading 0's.

Increment the large integer by one and return the resulting array of digits.

Adding one works like addition by hand: add 1 to the last digit, and whenever a digit becomes 10, write 0 there and carry 1 into the digit to its left. If the carry goes past the first digit (for example when every digit is 9), the result has one more digit than the input and starts with 1. The number can have up to 100 digits, so it does not fit in a built-in integer type.

Input format: The first line contains an integer n, the number of digits. The second line contains the n digits separated by spaces, most significant first.

Output format: Print the digits of the result, most significant first, separated by single spaces.

## Examples

**Example 1**

```
Input:  digits = [1,2,3]
Output: [1,2,4]
```

The array represents the integer 123. Incrementing by one gives 123 + 1 = 124. Thus, the result should be [1,2,4].
**Example 2**

```
Input:  digits = [4,3,2,1]
Output: [4,3,2,2]
```

The array represents the integer 4321. Incrementing by one gives 4321 + 1 = 4322. Thus, the result should be [4,3,2,2].
**Example 3**

```
Input:  digits = [9]
Output: [1,0]
```

The array represents the integer 9. Incrementing by one gives 9 + 1 = 10. Thus, the result should be [1,0].

## Constraints

- `1 <= digits.length <= 100`
- `0 <= digits[i] <= 9`
- `digits does not contain any leading 0's`

## Hints

<details><summary>Hint 1</summary>

Start from the last digit.

</details>

<details><summary>Hint 2</summary>

A 9 becomes 0 and carries 1 to the left.

</details>

<details><summary>Hint 3</summary>

If every digit was 9, put a 1 in front.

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
1 2 3
```

Expected output:

```
1 2 4
```

