# String to Integer (atoi)

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: strings, math · Category: Dsa Foundation

> Brute force to optimized: accumulating into a wider type and clamping at the end versus checking for overflow before every single digit.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/string-to-integer-atoi  
Code editor: https://algorithmxlr8.io/solve-dsa/string-to-integer-atoi

## 1. Problem Statement

**Problem Summary:** Implement a function that converts a string s into a signed 32 bit integer, following the same rules a real number parser would: skip any leading whitespace, allow one optional plus or minus sign, read digits until a non digit character appears, and clamp the final result to fit within the signed 32 bit integer range.

![](../images/string-to-integer-atoi/1784794248672-802871374.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given a string s, parse it as a signed integer following whitespace-sign-digits-stop rules, clamping the result to the signed 32 bit integer range. |
| Input | A string s, which may contain leading whitespace, an optional sign, digits, and trailing non digit characters. |
| Output | A single signed 32 bit integer, clamped to INT_MIN or INT_MAX if the parsed value would otherwise overflow. |
| Constraints | 0 <= s.length <= 200, s consists of English letters, digits, spaces, and the characters plus, minus, and period. |
| Requirements | This is a pure parsing computation with a single numeric answer; correctly clamping on overflow, in either direction, is itself part of the correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | String parsing with a strict rule sequence, whitespace, then sign, then digits, then stop, combined with an overflow check that must stay correct no matter how many digit characters the input contains. |
| Difficulty | Intermediate |
| Tags | Strings, Math |
| Interview Focus | Recognizing that widening the accumulator type only moves the overflow boundary further away, it does not remove the need for a genuine per digit overflow check. |

---

## 3. Understand the Problem

Implement a function that converts a string **s** into a signed 32 bit integer, following the same rules a real number parser would: skip any leading whitespace, allow one optional plus or minus sign, read digits until a non digit character appears, and clamp the final result to fit within the signed 32 bit integer range.

> **Analogy: A Cashier Reading a Handwritten Amount**
> 
> Picture a cashier reading a handwritten amount that might have extra spaces before it, an optional sign, and possibly some stray text after the number, like "42 dollars please". The cashier reads past the spaces, notes the sign if there is one, reads digits for as long as they make sense, and stops the moment something that is not a digit shows up.

![](../images/string-to-integer-atoi/1784648064849-134080205.png)

*Skip whitespace, read an optional sign, read digits, then clamp to range*

---

## 4. Understand with Examples

### Example: s = "42"

| Step | Result |
|---|---|
| Read the digits | 42 |

### Example: s = "   -42"

| Step | Result |
|---|---|
| Skip the leading spaces, read the minus sign, then the digits | -42 |

### Edge case: s = "99999999999"

| Step | Result |
|---|---|
| Read digits, which grow far larger than 2147483647 | Clamped to 2147483647 |

Since the parsed value would overflow the signed 32 bit integer range, the result is clamped to the maximum allowed value.

---

## 5. How Should We Think?

This problem sits right next to Reverse Integer in the sheet, and it is worth checking exactly how far that same overflow-safety idea carries over, and where the two problems genuinely differ.

> 💡 **How Should We Think?**
> 
> Observation 1: Both problems parse digits and must guard against a signed 32 bit overflow, but this problem's input is a string that could contain any number of digit characters, not a value already bounded to 32 bits.  
>   
> Observation 2: A tempting fix is to accumulate into a wider type, like a 64 bit integer, and clamp only once at the very end, but this only pushes the overflow boundary further away, it does not remove it, since a string with enough digit characters can eventually overflow even a 64 bit accumulator too.  
>   
> Observation 3: Testing a concrete case, a string of eleven nines, shows the value actually exceeds the signed 32 bit range after only ten digits are read, well before the string ends, so continuing to accumulate the remaining characters is both unsafe and unnecessary.  
>   
> Observation 4: The fix is to reuse Reverse Integer's exact same before-the-operation overflow check, applied one digit at a time, which stays correct no matter how many digit characters remain in the string.

That comparison, string of unbounded length versus already-bounded integer, is exactly what tells you a wider accumulator type is not actually a safe fix here, only a delay of the same problem.

---

## 6. Brute Force Solution

Skip any leading whitespace, note an optional sign, and read every following digit into a wider type, like a 64 bit integer, so nothing overflows while the digits are still being read. Apply the sign, and only at the very end, clamp the result if it falls outside the signed 32 bit integer range.

### Step by step algorithm

- Skip past any leading whitespace characters.
- Read an optional plus or minus sign.
- Read every following digit character, accumulating them into a wider integer type.
- Apply the sign to the accumulated value.
- Clamp the final value to the signed 32 bit integer range before returning it.

![](../images/string-to-integer-atoi/1784648066607-117317049.png)

*Brute force flow: accumulate into a wider type, then clamp only at the very end*

**python**

```python
import re

INT_MAX = 2**31 - 1
INT_MIN = -2**31

def my_atoi(s):
    s = s.lstrip()                                  # skip leading whitespace
    match = re.match(r'^[+-]?\d+', s)                 # grab a valid sign followed by digits, if any
    if not match:
        return 0                                       # no valid number found at the start
    value = int(match.group())                        # Python integers have no fixed width, so this is exact
    if value < INT_MIN:
        return INT_MIN                                   # clamp to the smallest allowed value
    if value > INT_MAX:
        return INT_MAX                                   # clamp to the largest allowed value
    return value


if __name__ == "__main__":
    s = "   -42"
    print(my_atoi(s))
```

**java**

```java
import java.util.*;

public class Main {
    int myAtoi(String s) {
        int i = 0, n = s.length();
        while (i < n && s.charAt(i) == ' ') {
            i++;                                              // skip leading whitespace
        }
        int sign = 1;
        if (i < n && (s.charAt(i) == '+' || s.charAt(i) == '-')) {
            if (s.charAt(i) == '-') {
                sign = -1;
            }
            i++;
        }
        long value = 0;                                     // use a wider type so digits do not overflow while reading
        while (i < n && Character.isDigit(s.charAt(i))) {
            value = value * 10 + (s.charAt(i) - '0');
            i++;
        }
        value *= sign;
        if (value < Integer.MIN_VALUE) {
            return Integer.MIN_VALUE;                            // clamp only after the whole number is parsed
        }
        if (value > Integer.MAX_VALUE) {
            return Integer.MAX_VALUE;
        }
        return (int) value;
    }

    public static void main(String[] args) {
        String s = "   -42";
        Main solution = new Main();
        System.out.println(solution.myAtoi(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int myAtoi(string s) {
    int i = 0, n = s.size();
    while (i < n && s[i] == ' ') {
        i++;                                                 // skip leading whitespace
    }
    int sign = 1;
    if (i < n && (s[i] == '+' || s[i] == '-')) {
        if (s[i] == '-') {
            sign = -1;
        }
        i++;
    }
    long long value = 0;                                  // use a wider type so digits do not overflow while reading
    while (i < n && isdigit(s[i])) {
        value = value * 10 + (s[i] - '0');
        i++;
    }
    value *= sign;
    if (value < INT_MIN) {
        return INT_MIN;                                        // clamp only after the whole number is parsed
    }
    if (value > INT_MAX) {
        return INT_MAX;
    }
    return (int) value;
}

int main() {
    string s = "   -42";
    cout << myAtoi(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Whitespace and the optional sign are each handled as their own small, self contained step, so the main digit reading loop can assume it starts exactly where the actual number begins.
- The accumulator is deliberately a wider type than the final signed 32 bit result, giving the digits room to accumulate past the 32 bit boundary temporarily before the clamp step decides what to do about it.
- The clamp check happens only once, after the loop, since this version is relying on the wider type to have safely held whatever value accumulated during the loop.

---

## 7. Analyze the Brute Force

This correctly parses the number and clamps it, since using a wider type while reading the digits means the value being accumulated cannot silently wrap around before the final clamp check runs.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass through the string.  
> **Space:** O(1) extra space beyond the accumulator itself.

**Limitation:** using a wider type only pushes the overflow problem to a larger boundary, it does not remove it. A string of enough digits, say thirty nines in a row, can still overflow even a 64 bit accumulator before the final clamp ever runs. The safe fix is to check for overflow after every single digit, using only ordinary 32 bit range arithmetic, and stop immediately the moment it would be exceeded.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the wider type version works for most inputs but is not truly safe: it assumes the input will never contain enough digit characters to overflow the wider accumulator, an assumption the problem does not actually guarantee.  
>   
> What stays the same as Reverse Integer: the underlying technique, check whether the next multiply-and-add step would exceed the allowed range, before performing it.  
>   
> What is different here: the input length itself is unbounded, so the check must run after every single digit, for as long as digits keep appearing, rather than just once for a value already known to fit in 32 bits.  
>   
> Can the same rearranged overflow condition be reused directly: yes, result greater than INT_MAX minus digit, divided by 10, applies here exactly as it did for Reverse Integer.  
>   
> The core idea: read digits one at a time, checking the overflow condition before every single addition, and stop and clamp immediately the moment it would be exceeded, regardless of how many digit characters remain.

Read digits one at a time, and before adding each new digit to the result, check whether doing so would push the result past the maximum allowed value. If it would, stop immediately and return the appropriate clamped boundary. This way the result is never allowed to exceed the signed 32 bit integer range at any point, no matter how many digit characters the input contains.

---

## 9. Optimized Solution

Read digits one at a time, checking before every single addition whether it would push the result out of range, and stop immediately with the correct clamped value the moment it would.

### Dry run for s = "99999999999" (11 nines)

| Digits processed | Result before this step | Overflow check | Why |
|---|---|---|---|
| 1 through 8 | grows from 0 up to 99999999 | No overflow at any of these steps | Each value stays well below the roughly 214748363 threshold, so every digit is safely added. |
| 9 | 99999999 | 99999999 is not greater than 214748363, safe | Still below the threshold, result becomes 999999999 after this digit. |
| 10 | 999999999 | 999999999 is greater than 214748363, overflow detected | Return 2147483647 (INT_MAX) immediately, the 11th digit is never even read. |

![](../images/string-to-integer-atoi/1784648068229-380398317.png)

*Optimized flow: check for overflow before adding every single digit*

**python**

```python
INT_MAX = 2**31 - 1
INT_MIN = -2**31

def my_atoi(s):
    i, n = 0, len(s)
    while i < n and s[i] == ' ':
        i += 1                                          # skip leading whitespace
    sign = 1
    if i < n and s[i] in '+-':
        if s[i] == '-':
            sign = -1
        i += 1
    result = 0
    while i < n and s[i].isdigit():
        digit = int(s[i])
        if result > (INT_MAX - digit) // 10:
            return INT_MAX if sign == 1 else INT_MIN         # this digit would overflow, clamp and stop right away
        result = result * 10 + digit
        i += 1
    return sign * result


if __name__ == "__main__":
    s = "   -42"
    print(my_atoi(s))
```

**java**

```java
import java.util.*;

public class Main {
    int myAtoi(String s) {
        int i = 0, n = s.length();
        while (i < n && s.charAt(i) == ' ') {
            i++;                                                 // skip leading whitespace
        }
        int sign = 1;
        if (i < n && (s.charAt(i) == '+' || s.charAt(i) == '-')) {
            if (s.charAt(i) == '-') {
                sign = -1;
            }
            i++;
        }
        int result = 0;
        while (i < n && Character.isDigit(s.charAt(i))) {
            int digit = s.charAt(i) - '0';
            if (result > (Integer.MAX_VALUE - digit) / 10) {
                return sign == 1 ? Integer.MAX_VALUE : Integer.MIN_VALUE;  // overflow, clamp and stop right away
            }
            result = result * 10 + digit;
            i++;
        }
        return sign * result;
    }

    public static void main(String[] args) {
        String s = "   -42";
        Main solution = new Main();
        System.out.println(solution.myAtoi(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int myAtoi(string s) {
    int i = 0, n = s.size();
    while (i < n && s[i] == ' ') {
        i++;                                                    // skip leading whitespace
    }
    int sign = 1;
    if (i < n && (s[i] == '+' || s[i] == '-')) {
        if (s[i] == '-') {
            sign = -1;
        }
        i++;
    }
    int result = 0;
    while (i < n && isdigit(s[i])) {
        int digit = s[i] - '0';
        if (result > (INT_MAX - digit) / 10) {
            return sign == 1 ? INT_MAX : INT_MIN;                   // overflow, clamp and stop right away
        }
        result = result * 10 + digit;
        i++;
    }
    return sign * result;
}

int main() {
    string s = "   -42";
    cout << myAtoi(s) << endl;
    return 0;
}
```

### Why This Works

This works because the overflow condition, result greater than INT_MAX minus digit, divided by 10, is derived directly from rearranging the operation it is protecting, result times 10 plus digit greater than INT_MAX, solved for result. Checking this before every single digit, rather than once at the end, means the loop can stop the instant a genuine overflow is detected, regardless of how many more digit characters the string might still contain.

| Case | What Happens | Result |
|---|---|---|
| The next digit would keep the result within the signed 32 bit range | The overflow check passes, and result is updated to result times 10 plus digit | Parsing continues correctly toward the final value |
| The next digit would push the result out of the signed 32 bit range | The overflow check catches this before the operation runs, and the correctly signed clamp value is returned immediately | The function never performs an operation that could overflow, and never wastes time reading digits that no longer matter |

> **Time and Space Complexity**
> 
> **Time:** O(n), the same order as the brute force, but with an early exit as soon as overflow is detected.  
> **Space:** O(1) extra space, and unlike the wider type version, this stays completely safe no matter how many digit characters the input contains, since the result is never allowed to grow past roughly the maximum allowed value at any point.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (accumulate into a wider type, clamp at the end) | O(n) | O(1) extra beyond the accumulator | Not applicable, a single numeric answer with no ordering requirement | Works for realistic inputs, but is only safe up to the width of the accumulator type, not truly correct for any length string. |
| Optimized (check overflow before every digit) | O(n), with an early exit on overflow | O(1) extra | Not applicable, a single numeric answer with no ordering requirement | The correct answer, stays safe regardless of how many digit characters the input contains. |

---

## 11. Key Takeaways

Parsing problems like this one are less about algorithmic complexity and more about carefully handling every edge case: whitespace, an optional sign, where digits stop, and what happens on overflow. Checking for overflow one digit at a time, rather than accumulating first and clamping later, is the only approach that stays correct no matter how long or extreme the input is.

### Common Mistakes

- Clamping only after fully accumulating the value, which can still overflow even a wide intermediate type on a long enough digit string.
- Forgetting that only ONE leading sign character is allowed, and that a sign appearing after some digits have already been read should stop the parse instead.
- Not stopping at the first non digit character, and instead trying to interpret the rest of the string.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string with no digits at all, like "words and 987" | Correctly returns 0, since no valid number starts at the very beginning. |
| A string that parses to a value far below the minimum allowed value | Should clamp to the smallest signed 32 bit integer instead of the largest. |

### Interview Tips

This problem is really a checklist of edge cases in disguise, listing them out loud, whitespace, sign, digit stop, and both overflow directions, before writing any code shows a methodical approach that interviewers specifically look for on this exact problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"is a wider accumulator type enough"**, think: no, it only moves the overflow boundary further away, a per digit check is the only fully correct fix.  
> If the interviewer says **"how is this related to Reverse Integer"**, think: the exact same before-the-operation overflow check, just applied to a string of unbounded length instead of an already-bounded integer.  
> If the interviewer says **"what happens after a valid number ends"**, think: stop reading immediately at the first non digit character, ignore everything after it.

### Interview Follow-up Questions

- Why does widening the accumulator type only delay, rather than eliminate, the overflow problem in this specific problem?
- How would you extend this parser to also handle a decimal point and produce a floating point result?
- Can you adapt this same before-the-operation overflow check to parsing a number in a different base, like hexadecimal?
- How would you validate that the input represents a properly formatted number before attempting to parse it at all?
- How would this approach change in a language whose native integer type can grow arbitrarily large, removing the need for any overflow check?

### Pattern Connections

- Reverse Integer, whose exact overflow-before-the-operation check is reused here, just applied across a string of unbounded length instead of a single bounded integer.
- Any string parsing problem with a strict rule sequence, skip, sign, read, stop, where naming each rule explicitly before coding avoids missing an edge case.
- Validate Number and similar strict format checking problems, which reuse this same character by character rule based scanning approach.
- Fixed width arithmetic safety in general, where an overflow check must be proven correct for inputs of any length, not just the lengths that happened to be tested.

> **Complexity Summary**
> 
> Both approaches run in O(n) time, one pass through the string. The wider type version uses O(1) extra space but is only safe up to the width of its accumulator type, while the digit by digit overflow checked version also uses O(1) extra space but stays correct for a string of any length, the real floor for this problem.

---

## 12. Final Summary

- **Pattern:** string parsing with a strict rule sequence, whitespace, then sign, then digits, then stop, combined with an overflow check that must stay correct no matter how many digit characters the input contains.
- **Core Idea:** reuse Reverse Integer's before-the-operation overflow check, applied one digit at a time, since a wider accumulator type only delays overflow rather than removing it for an input of unbounded length.
- **Time:** O(n) for both the brute force and the optimized version, with an early exit on overflow in the optimized one.
- **Space:** O(1) extra for both versions, though only the optimized version stays correct regardless of input length.
- **Most Important Observation:** widening an accumulator type is a false sense of safety when the input length itself is unbounded, only a genuine per step check is truly correct.
- **Interview Difficulty:** easy to write a version that passes typical test cases; recognizing why the wider-type version is not actually correct for all inputs is what shows real understanding.
- **One line memory trick:** same before-the-operation overflow check as Reverse Integer, just applied once per digit of a string with no length guarantee.

---

# Practice in the code editor

## Problem

Implement the myAtoi(string s) function, which converts a string to a 32-bit signed integer.

The algorithm for myAtoi(string s) is as follows:
- Whitespace: Ignore any leading whitespace (" ").
- Signedness: Determine the sign by checking if the next character is '-' or '+', assuming positivity if neither is present.
- Conversion: Read the integer by skipping leading zeros until a non-digit character is encountered or the end of the string is reached. If no digits were read, then the result is 0.
- Rounding: If the integer is out of the 32-bit signed integer range [-2^31, 2^31 - 1], then round the integer to remain in the range. Specifically, integers less than -2^31 should be rounded to -2^31, and integers greater than 2^31 - 1 should be rounded to 2^31 - 1.

Return the integer as the final result. Only one sign character is allowed and it must come directly before the digits; everything after the first non-digit character that follows is ignored. A string that starts with a letter, a dot, or a second sign gives 0.

Input format: A single line containing the string s exactly as given, including any leading spaces. The line may be empty.

Output format: Print the resulting integer.

## Examples

**Example 1**

```
Input:  s = "   -42"
Output: -42
```

The leading spaces are skipped, the '-' makes the number negative, and the digits 42 are read, giving -42.
**Example 2**

```
Input:  s = "4193 with words"
Output: 4193
```

The digits 4193 are read. Reading stops at the space after them, and the rest of the string is ignored.
**Example 3**

```
Input:  s = "-91283472332"
Output: -2147483648
```

The value -91283472332 is smaller than -2^31, so it is rounded to -2^31 = -2147483648.

## Constraints

- `0 <= s.length <= 200`
- `s consists of English letters (lower-case and upper-case), digits (0-9), ' ', '+', '-', and '.'`

## Hints

<details><summary>Hint 1</summary>

Process the string strictly in order: first skip spaces, then check for a sign, then read digits, stopping at the first character that breaks the pattern.

</details>

<details><summary>Hint 2</summary>

If the very first non-space character is not a sign or a digit, the answer is immediately 0 with no digits read at all.

</details>

<details><summary>Hint 3</summary>

Check for overflow against the 32-bit range as you build the number digit by digit, not only at the very end, since the raw value could otherwise grow arbitrarily large in some languages.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print the 32-bit signed integer that s converts to, following the
    // atoi rules: skip leading spaces, read an optional sign, read digits
    // until a non-digit, and clamp to the 32-bit signed range.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print the 32-bit signed integer that s converts to, following the
        // atoi rules: skip leading spaces, read an optional sign, read digits
        // until a non-digit, and clamp to the 32-bit signed range.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print the 32-bit signed integer that s converts to, following the
    # atoi rules: skip leading spaces, read an optional sign, read digits
    # until a non-digit, and clamp to the 32-bit signed range.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').replace(/\n$/, '');

// Write your solution here.
// Print the 32-bit signed integer that s converts to, following the
// atoi rules: skip leading spaces, read an optional sign, read digits
// until a non-digit, and clamp to the 32-bit signed range.

```

## Sample test cases

**Test 1**

Input:

```
42
```

Expected output:

```
42
```
**Test 2**

Input:

```
   -42
```

Expected output:

```
-42
```
**Test 3**

Input:

```
4193 with words
```

Expected output:

```
4193
```

