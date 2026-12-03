# Reverse Integer

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: math · Category: Dsa Foundation

> Brute force to optimized: string reversal and reparse versus peeling off digits with pure arithmetic and an incremental overflow check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-integer  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-integer

## 1. Problem Statement

**Problem Summary:** Given a signed 32 bit integer x, reverse the order of its digits. If the reversed number falls outside the range a signed 32 bit integer can hold, return 0 instead.

![](../images/reverse-integer/1784794092529-392755324.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given a signed 32 bit integer x, reverse its digits and return the result, or 0 if the reversed value would not fit in a signed 32 bit integer. |
| Input | x, a signed 32 bit integer. |
| Output | A single integer, the digit-reversed value of x, or 0 on overflow. |
| Constraints | -2^31 <= x <= 2^31 minus 1, the standard signed 32 bit integer range. |
| Requirements | This is a pure computation with a single numeric answer, there is no array to mutate; the overflow check is itself part of the correctness requirement, not an optional extra. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Digit by digit arithmetic manipulation using modulo and integer division, paired with a proactive overflow check performed before the risky operation, not after. |
| Difficulty | Intermediate |
| Tags | Math |
| Interview Focus | Recognizing that digit manipulation can be done with pure arithmetic instead of string conversion, and knowing how to check for overflow before it happens in a fixed width integer type. |

---

## 3. Understand the Problem

Given a signed 32 bit integer **x**, reverse the order of its digits. If the reversed number falls outside the range a signed 32 bit integer can hold, return 0 instead.

> **Analogy: Reading a Number Backwards Off a Ticket**
> 
> Picture a numbered ticket read backwards, digit by digit, ignoring the minus sign until the very end if there is one. The tricky part is that the ticket booth only accepts numbers up to a certain size, so if the backwards reading turns out to be too large, or too negative, to fit, it has to be rejected entirely.

![](../images/reverse-integer/1784647938044-899157774.png)

*Reverse the digits, but reject the result if it does not fit in a signed 32 bit integer*

---

## 4. Understand with Examples

### Example: x = 123

| Step | Result |
|---|---|
| Reverse the digits | 321 |

321 fits comfortably in a signed 32 bit integer, so the answer is **321**.

### Example: x = -123

| Step | Result |
|---|---|
| Reverse the digits, keeping the sign | -321 |

### Edge case: x = 1534236469

| Step | Result |
|---|---|
| Reverse the digits | 9646324351 |
| Does it fit in a signed 32 bit integer? | No, it is far larger than 2147483647 |

Since the reversed number overflows the allowed range, the answer is **0**.

---

## 5. How Should We Think?

Reversing digits sounds like a text manipulation task, but it is worth checking how much of it can be reframed as pure arithmetic instead, and what that reframing means for handling overflow correctly.

> 💡 **How Should We Think?**
> 
> Observation 1: A number's last digit can be read directly using modulo 10, and that same digit can be removed from the number using integer division by 10, with no need to ever convert anything to a string.  
>   
> Observation 2: Rebuilding the reversed number by computing result times 10 plus the new digit is the arithmetic mirror of how a positional number is written out, each step shifts everything already collected one place to the left before adding the newest digit.  
>   
> Observation 3: The real difficulty here is not the reversal itself, it is that the reversed value might not fit back into a signed 32 bit integer, and that overflow must be caught before it happens, not after, since in a genuinely fixed width type the value could already have silently wrapped around by the time it is checked.  
>   
> Observation 4: The check result greater than INT_MAX minus digit, all divided by 10, is derived by rearranging the very operation about to be performed, result times 10 plus digit greater than INT_MAX, solved for result, so the overflow is caught before the multiplication and addition ever run.

That reframing, from string reversal to arithmetic peeling, and from checking overflow after the fact to preventing it before the fact, is what turns a simple looking problem into a genuine test of numeric safety.

---

## 6. Brute Force Solution

Record the sign of the number separately, convert its absolute value to a string, reverse that string, and parse it back into a number. Reapply the sign, then check whether the result still fits inside the signed 32 bit integer range.

### Step by step algorithm

- Note whether the original number was negative, and take its absolute value.
- Convert that absolute value to a string and reverse the string.
- Parse the reversed string back into a number.
- Reapply the original sign.
- If the result falls outside the signed 32 bit integer range, return 0, otherwise return the result.

![](../images/reverse-integer/1784647940077-919992299.png)

*Brute force flow: convert to a string, reverse it, parse it back, then check the range*

**python**

```python
INT_MAX = 2**31 - 1
INT_MIN = -2**31

def reverse(x):
    sign = -1 if x < 0 else 1
    digits = str(abs(x))[::-1]                   # convert to a string and reverse it
    reversed_x = sign * int(digits)                 # parse back into a number, reapply the sign
    if reversed_x < INT_MIN or reversed_x > INT_MAX:
        return 0                                     # outside the signed 32 bit integer range
    return reversed_x


if __name__ == "__main__":
    x = 123
    print(reverse(x))
```

**java**

```java
import java.util.*;

public class Main {
    int reverse(int x) {
        boolean negative = x < 0;
        String digits = new StringBuilder(String.valueOf(Math.abs((long) x))).reverse().toString();
        long reversedX = Long.parseLong(digits);          // parse back into a number, as a wider type first
        if (negative) {
            reversedX = -reversedX;                          // reapply the sign
        }
        if (reversedX < Integer.MIN_VALUE || reversedX > Integer.MAX_VALUE) {
            return 0;                                          // outside the signed 32 bit integer range
        }
        return (int) reversedX;
    }

    public static void main(String[] args) {
        int x = 123;
        Main solution = new Main();
        System.out.println(solution.reverse(x));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int reverse(int x) {
    bool negative = x < 0;
    string digits = to_string(abs((long long) x));
    std::reverse(digits.begin(), digits.end());          // reverse the digit string
    long long reversedX = stoll(digits);                  // parse back into a wider type first
    if (negative) {
        reversedX = -reversedX;                              // reapply the sign
    }
    if (reversedX < INT_MIN || reversedX > INT_MAX) {
        return 0;                                              // outside the signed 32 bit integer range
    }
    return (int) reversedX;
}

int main() {
    int x = 123;
    cout << reverse(x) << endl;
    return 0;
}
```

### Why the code is written this way

- The sign is stripped off and recorded before any string work happens, so the digit reversal only ever has to deal with a plain, non negative sequence of digits.
- The parsed result is stored in a wider type than the original 32 bit integer, since the reversed value could temporarily exceed the 32 bit range before the final check rejects it.
- The range check happens only once, at the very end, after the full reversed value already exists, since this version has a wider type available to safely hold that intermediate value.

---

## 7. Analyze the Brute Force

This is correct, since reversing the string representation of a number produces exactly the same digits in reverse order, and the final range check correctly rejects anything too large or too small.

> **Time and Space Complexity**
> 
> **Time:** O(log x), proportional to the number of digits in x.  
> **Space:** O(log x), for the string built to hold and reverse the digits.

**Limitation:** converting the number to a string and back is not strictly necessary, the digits can be peeled off and reassembled directly using ordinary arithmetic, avoiding the extra string entirely. Doing this also requires checking for overflow one digit at a time, since in a fixed width integer type, the overflow could otherwise happen silently before it can even be detected.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the string based version works but is wasteful: it allocates a string purely to reverse the order of digits, when modulo and division can read and remove digits directly from the number itself.  
>   
> What is genuinely different about doing this with plain, fixed width arithmetic: there is no wider type to safely hold an intermediate overflow, so the overflow must be predicted and caught before the operation that would cause it, not detected afterward.  
>   
> Can the range check be done in advance: yes, by rearranging the multiply-and-add step algebraically, the maximum safe value of result before adding one more digit can be computed directly.  
>   
> Can digit extraction and result construction happen without ever building a string: yes, modulo 10 reads the last digit and integer division by 10 removes it, while result times 10 plus digit rebuilds the number one digit at a time.  
>   
> The core idea: peel digits off with modulo and division, check the overflow condition before every single multiply-and-add step, and build the result directly with no string ever created.

Peel off the last digit of the number using modulo 10, and remove it from the number using integer division by 10. Build the reversed result by shifting it left one decimal place and adding in the new digit, checking before every single addition whether doing so would push the result past the maximum allowed value.

---

## 9. Optimized Solution

Peel off digits one at a time using modulo and division, checking the overflow condition before every step, and rebuild the result directly with pure arithmetic.

### Dry run for x = 123

| Step | Digit peeled | Remaining x | Result so far | Why |
|---|---|---|---|---|
| 1 | 3 | 12 | 3 | The last digit of 123 is 3, peeled off with modulo 10, and result starts at 0 times 10 plus 3. |
| 2 | 2 | 1 | 32 | The next digit is 2, and the result shifts left, becoming 3 times 10 plus 2. |
| 3 | 1 | 0 | 321 | The final digit is 1, and the result shifts left one more time, becoming 32 times 10 plus 1. |

![](../images/reverse-integer/1784647941894-720568384.png)

*Optimized flow: peel off one digit at a time, checking for overflow before building the result*

**python**

```python
INT_MAX = 2**31 - 1
INT_MIN = -2**31

def reverse(x):
    sign = -1 if x < 0 else 1
    x = abs(x)
    result = 0
    while x != 0:
        digit = x % 10                              # peel off the last digit
        x //= 10                                     # drop that digit from the remaining number
        if result > (INT_MAX - digit) // 10:
            return 0                                    # this digit would push the result out of range
        result = result * 10 + digit                  # shift the result left and add the new digit
    return sign * result


if __name__ == "__main__":
    x = 123
    print(reverse(x))
```

**java**

```java
import java.util.*;

public class Main {
    int reverse(int x) {
        int sign = x < 0 ? -1 : 1;
        x = Math.abs(x);
        int result = 0;
        while (x != 0) {
            int digit = x % 10;                               // peel off the last digit
            x /= 10;                                            // drop that digit from the remaining number
            if (result > (Integer.MAX_VALUE - digit) / 10) {
                return 0;                                         // this digit would push the result out of range
            }
            result = result * 10 + digit;                       // shift the result left and add the new digit
        }
        return sign * result;
    }

    public static void main(String[] args) {
        int x = 123;
        Main solution = new Main();
        System.out.println(solution.reverse(x));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int reverse(int x) {
    int sign = x < 0 ? -1 : 1;
    x = abs(x);
    int result = 0;
    while (x != 0) {
        int digit = x % 10;                                 // peel off the last digit
        x /= 10;                                              // drop that digit from the remaining number
        if (result > (INT_MAX - digit) / 10) {
            return 0;                                           // this digit would push the result out of range
        }
        result = result * 10 + digit;                         // shift the result left and add the new digit
    }
    return sign * result;
}

int main() {
    int x = 123;
    cout << reverse(x) << endl;
    return 0;
}
```

### Why This Works

This works because modulo 10 always isolates exactly the last digit of a positive integer, and integer division by 10 always removes exactly that same digit, so the entire number is consumed one digit at a time with nothing lost or duplicated. Rebuilding via result times 10 plus digit reconstructs the reversed number in exactly the order the digits were peeled off, and checking result greater than INT_MAX minus digit, divided by 10, before that multiply-and-add step guarantees the overflow is caught before it can ever actually occur.

| Case | What Happens | Result |
|---|---|---|
| The next multiply-and-add step would stay within the signed 32 bit range | The overflow check passes and result is updated to result times 10 plus digit | The reversal continues correctly toward the final answer |
| The next multiply-and-add step would exceed the signed 32 bit range | The overflow check catches this before the operation runs, and 0 is returned immediately | The function never actually performs an operation that could silently overflow |

> **Time and Space Complexity**
> 
> **Time:** O(log x), the same order as the brute force, since every digit is still visited exactly once.  
> **Space:** O(1) extra space, no string is ever built, this is the real floor for this problem, since every digit must be examined at least once but no extra memory beyond a few variables is ever needed.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (string reversal and reparse) | O(log x) | O(log x), for the digit string | Not applicable, a single numeric answer with no ordering requirement | Correct, and simpler to write, but relies on a wider intermediate type to detect overflow after the fact. |
| Optimized (peel digits with arithmetic, check overflow first) | O(log x) | O(1) extra, no string is ever built | Not applicable, a single numeric answer with no ordering requirement | The stronger answer, works safely even with only the fixed width type available, and uses no extra memory. |

---

## 11. Key Takeaways

Whenever a problem can be solved by converting to a string, it is worth checking whether the same digit by digit logic can be done with plain arithmetic instead, using modulo to read a digit and integer division to remove it. The overflow check here is just as important as the reversal itself, and must happen before the risky operation, not after.

### Common Mistakes

- Checking for overflow only after multiplying and adding, in a fixed width integer type this can already have silently wrapped around by then.
- Forgetting to handle the negative sign separately before working with the digits.
- Not considering that a valid looking reversed number can still be far too large to fit in a signed 32 bit integer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A number ending in one or more zeroes, like 120 | Its reversal naturally drops those leading zeroes, becoming 21. |
| A number whose reversal overflows the signed 32 bit range in either direction | Must return 0. |

### Interview Tips

Explicitly asking whether the environment uses fixed width integers, and proactively mentioning the overflow check before it is asked about, shows an understanding that this problem is really about safe arithmetic, not just digit manipulation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid converting to a string"**, think: peel digits with modulo 10 and integer division by 10.  
> If the interviewer says **"what if the environment only has fixed width integers"**, think: check the overflow condition before the multiply-and-add step, by rearranging the operation algebraically.  
> If the interviewer says **"what should overflow return"**, think: this problem specifically defines that as 0, always confirm the expected sentinel value with the interviewer.

### Interview Follow-up Questions

- Why must an overflow check happen before the risky operation instead of after, specifically in a fixed width integer type?
- How would you derive the overflow check condition from scratch, starting from the operation you are trying to protect?
- Can you adapt this same digit peeling technique to reverse only a portion of a number's digits?
- How would this approach change in a language where integers can grow arbitrarily large, with no fixed width overflow to worry about?
- How would you check whether a number is a palindrome using this same modulo and division technique, without ever reversing the whole number?

### Pattern Connections

- String to Integer (atoi), which reuses this same overflow-before-the-operation checking technique in a different parsing context.
- Palindrome Number, which can reuse this exact digit peeling technique to reverse half the digits and compare, without a separate reversal step.
- Any problem that processes a number one digit at a time using modulo and division, a technique that reappears constantly in math based problems.
- Fixed width arithmetic safety in general, where predicting an operation's result algebraically before performing it is the standard way to guard against silent overflow.

> **Complexity Summary**
> 
> Both the string based approach and the arithmetic approach run in O(log x) time, proportional to the number of digits. The string based version needs O(log x) extra space for the string, while the arithmetic version needs only O(1) extra space, the real floor for this problem.

---

## 12. Final Summary

- **Pattern:** digit by digit arithmetic manipulation using modulo and integer division, paired with a proactive overflow check performed before the risky operation, not after.
- **Core Idea:** peel off digits with modulo 10 and integer division by 10, rebuild the reversed value with result times 10 plus digit, and check the algebraically rearranged overflow condition before every single multiply-and-add step.
- **Time:** O(log x) for both the brute force and the optimized version, proportional to the number of digits.
- **Space:** O(log x) for the brute force, to hold the digit string; O(1) extra for the optimized arithmetic version.
- **Most Important Observation:** in a fixed width integer type, overflow must be predicted and prevented before an operation runs, not detected after it has already silently occurred.
- **Interview Difficulty:** easy to write the string based version; deriving and applying the pre-emptive overflow check correctly is what shows real understanding of numeric safety.
- **One line memory trick:** peel with modulo and division, rebuild with times 10 plus digit, check overflow before, not after.

---

# Practice in the code editor

## Problem

Given a signed 32-bit integer x, return x with its digits reversed. If reversing x causes the value to go outside the signed 32-bit integer range [-2^31, 2^31 - 1], then return 0.

Assume the environment does not allow you to store 64-bit integers (signed or unsigned).

The sign stays in front: reversing -123 gives -321. Trailing zeros of x become leading zeros of the reversed number and disappear, so 120 becomes 21, and 0 stays 0. The input itself is always inside the 32-bit range, but its reversal may not be: for example 1534236469 reversed is 9646324351, which is larger than 2^31 - 1 = 2147483647, so the answer is 0. Check for overflow before each step that multiplies the result by 10 and adds the next digit.

Input format: a single line containing the integer x.

Output format: print the reversed integer, or 0 if it does not fit in a signed 32-bit integer.

## Examples

**Example 1**

```
Input:  x = 123
Output: 321
```

The digits 1, 2, 3 read backwards give 321.
**Example 2**

```
Input:  x = -123
Output: -321
```

The sign is kept and the digits are reversed, giving -321.
**Example 3**

```
Input:  x = 1534236469
Output: 0
```

The reversed value 9646324351 is greater than 2^31 - 1 = 2147483647, which overflows a signed 32-bit integer, so the answer is 0.

## Constraints

- `-2^31 <= x <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

You can build the reversed number digit by digit, repeatedly taking the last digit of what remains of x and appending it to a growing result.

</details>

<details><summary>Hint 2</summary>

Work with the absolute value of x throughout, and re-apply the original sign at the very end.

</details>

<details><summary>Hint 3</summary>

Check for overflow against the signed 32-bit range only after the number has been fully reversed, since intermediate overflow during construction needs a wider working type or an early-exit check.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x;
    cin >> x;

    // Write your solution here.
    // Print x with its digits reversed, or 0 if the reversed value would
    // overflow the signed 32-bit integer range.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long x = sc.nextLong();

        // Write your solution here.
        // Print x with its digits reversed, or 0 if the reversed value would
        // overflow the signed 32-bit integer range.
    }
}

```

**python**

```python
def main():
    x = int(input())

    # Write your solution here.
    # Print x with its digits reversed, or 0 if the reversed value would
    # overflow the signed 32-bit integer range.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const x = parseInt(data[0]);

// Write your solution here.
// Print x with its digits reversed, or 0 if the reversed value would
// overflow the signed 32-bit integer range.

```

## Sample test cases

**Test 1**

Input:

```
123
```

Expected output:

```
321
```
**Test 2**

Input:

```
-123
```

Expected output:

```
-321
```
**Test 3**

Input:

```
120
```

Expected output:

```
21
```

