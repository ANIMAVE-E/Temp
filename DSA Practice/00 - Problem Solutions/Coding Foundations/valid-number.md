# Valid Number

Difficulty: **Intermediate** · Level 3 · 12 min read · Tags: string, math · Category: Coding Foundations

> Brute force to optimized: splitting into mantissa and exponent substrings to validate separately versus a single pass over the string tracking a small set of state flags.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-number  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-number

## 1. Problem Statement

**Problem Summary:** Given a string s, return true if s is a valid number, and false otherwise. A valid number follows an optional sign, a decimal part (digits, digits followed by a dot, digits with a dot and more digits, or a dot followed by digits), and an optional exponent part (an "e" or "E", an optional sign, and required digits).

![](../images/valid-number/1785400197778-78027552.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a string |
| Output | true if s matches the valid number grammar, false otherwise |
| Goal | Validate every rule (signs, at most one dot, exponent requires digits) in a single pass |
| Constraints | 1 <= s.length <= 20; s consists of English letters, digits, "+", "-", and "." |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The string has a strict, describable shape (sign, digits, dot, exponent) | A grammar validation problem, best solved as a small state machine or by splitting into well-defined sub-parts |
| Many small, easy-to-miss edge cases (dot without digits, exponent without digits, sign in the wrong place) | A methodical, rule-by-rule check rather than a single hard-to-verify regular expression |

---

## 3. Understand the Problem

Given s, decide whether it matches the shape of a valid number: an optional leading sign, then a decimal portion (which must contain at least one digit, with at most one dot), optionally followed by an exponent marker (e or E), an optional sign, and at least one digit.

> **Analogy: Checking a Form Field Against a Strict Format**
> 
> Picture validating a numeric input field: a sign is allowed only at the very start (or right after "e"), a decimal point can appear at most once, and if an exponent marker appears, it absolutely must be followed by at least one digit, an "e" with nothing after it is not acceptable.

![](../images/valid-number/1785400199451-616700134.png)

*The valid number shape: optional sign, decimal part, optional exponent part*

---

## 4. Understand with Examples

### Valid examples: 2, 0089, -0.1, +3.14, 4., -.9, 2e10, -90E3, 3e+7, +6e-1, 53.5e93, -123.456e789

Each of these follows the grammar: a sign only at valid positions, at most one dot, and any exponent marker followed by at least one digit.

### Invalid examples: "abc", "1a", "1e", "e3", "99e2.5", "--6", "-+3", "95a54e53"

"1e" fails because the exponent has no digits after it; "99e2.5" fails because a dot cannot appear in the exponent part; "--6" and "-+3" fail because a sign can only appear at the very start or immediately after "e".

---

## 5. How Should We Think?

Before trying to match everything in one pass, notice the string cleanly splits into two independent pieces: the part before "e" (the decimal mantissa) and the part after it (the integer exponent), if an "e" is present at all.

> 💡 **Building the Intuition**
> 
> Observation 1: A valid number always has, at most, one "e" or "E", splitting it into a mantissa and an exponent, each with its own simpler grammar.  
>   
> Observation 2: The exponent part, if present, must be a plain optionally-signed integer, no dot allowed.  
>   
> Observation 3: The mantissa part must be a plain optionally-signed decimal, at most one dot, and at least one digit somewhere in it.  
>   
> Observation 4: Once these two smaller, well-defined checks exist, splitting on "e" and applying one check to each half solves the whole problem.

This leads to two valid strategies: split on "e" and validate the two halves with focused helper checks, or scan the whole string once, tracking a small set of flags (seen a digit, seen a dot, seen an exponent) and rejecting immediately the moment a rule is broken.

---

## 6. Brute Force Solution

Split the string on "e" or "E" if present, validate the part before it as a decimal number, and validate the part after it as a plain integer.

### Step by step algorithm

- Look for "e" or "E" in the string.
- If found, split into a mantissa (before) and an exponent (after); the exponent must be a non-empty, optionally-signed run of digits.
- If not found, the entire string is the mantissa.
- The mantissa must be a non-empty, optionally-signed run of digits, optionally containing a single dot, with at least one digit somewhere in it.

![](../images/valid-number/1785400200889-229650582.png)

*Brute force flow: split into mantissa and exponent, validate each independently*

**python**

```python
def is_digits(s):
    return len(s) > 0 and s.isdigit()

def is_valid_integer(s):
    if not s:
        return False
    i = 1 if s[0] in '+-' else 0
    return is_digits(s[i:])

def is_valid_decimal(s):
    if not s:
        return False
    i = 1 if s[0] in '+-' else 0
    rest = s[i:]
    if not rest:
        return False
    if '.' in rest:
        parts = rest.split('.')
        if len(parts) != 2:
            return False
        int_part, frac_part = parts
        if not int_part and not frac_part:                # a lone dot is not enough
            return False
        if int_part and not is_digits(int_part):
            return False
        if frac_part and not is_digits(frac_part):
            return False
        return True
    return is_digits(rest)

def is_number(s):
    lower = s.lower()
    if 'e' in lower:
        idx = lower.index('e')
        mantissa, exponent = s[:idx], s[idx + 1:]           # split into two independent parts
        return is_valid_decimal(mantissa) and is_valid_integer(exponent)
    return is_valid_decimal(s)
```

**java**

```java
public class Main {
    static boolean isDigits(String s) {
        if (s.isEmpty()) return false;
        for (char c : s.toCharArray()) if (!Character.isDigit(c)) return false;
        return true;
    }

    static boolean isValidInteger(String s) {
        if (s.isEmpty()) return false;
        int i = (s.charAt(0) == '+' || s.charAt(0) == '-') ? 1 : 0;
        return isDigits(s.substring(i));
    }

    static boolean isValidDecimal(String s) {
        if (s.isEmpty()) return false;
        int i = (s.charAt(0) == '+' || s.charAt(0) == '-') ? 1 : 0;
        String rest = s.substring(i);
        if (rest.isEmpty()) return false;
        if (rest.contains(".")) {
            String[] parts = rest.split("\\.", -1);
            if (parts.length != 2) return false;
            String intPart = parts[0], fracPart = parts[1];
            if (intPart.isEmpty() && fracPart.isEmpty()) return false;   // a lone dot is not enough
            if (!intPart.isEmpty() && !isDigits(intPart)) return false;
            if (!fracPart.isEmpty() && !isDigits(fracPart)) return false;
            return true;
        }
        return isDigits(rest);
    }

    static boolean isNumber(String s) {
        String lower = s.toLowerCase();
        int idx = lower.indexOf('e');
        if (idx != -1) {
            String mantissa = s.substring(0, idx), exponent = s.substring(idx + 1);  // split into two parts
            return isValidDecimal(mantissa) && isValidInteger(exponent);
        }
        return isValidDecimal(s);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isDigits(const string& s) {
    if (s.empty()) return false;
    for (char c : s) if (!isdigit((unsigned char)c)) return false;
    return true;
}

bool isValidInteger(const string& s) {
    if (s.empty()) return false;
    int i = (s[0] == '+' || s[0] == '-') ? 1 : 0;
    return isDigits(s.substr(i));
}

bool isValidDecimal(const string& s) {
    if (s.empty()) return false;
    int i = (s[0] == '+' || s[0] == '-') ? 1 : 0;
    string rest = s.substr(i);
    if (rest.empty()) return false;
    auto dot = rest.find('.');
    if (dot != string::npos) {
        string intPart = rest.substr(0, dot), fracPart = rest.substr(dot + 1);
        if (fracPart.find('.') != string::npos) return false;
        if (intPart.empty() && fracPart.empty()) return false;         // a lone dot is not enough
        if (!intPart.empty() && !isDigits(intPart)) return false;
        if (!fracPart.empty() && !isDigits(fracPart)) return false;
        return true;
    }
    return isDigits(rest);
}

bool isNumber(const string& s) {
    string lower = s;
    for (auto& c : lower) c = tolower(c);
    auto idx = lower.find('e');
    if (idx != string::npos) {
        string mantissa = s.substr(0, idx), exponent = s.substr(idx + 1);   // split into two parts
        return isValidDecimal(mantissa) && isValidInteger(exponent);
    }
    return isValidDecimal(s);
}
```

### Why the code is written this way

- Splitting on "e" first isolates two genuinely independent sub-grammars, each far simpler to validate on its own.
- is_valid_integer and is_valid_decimal are small, focused helpers, each responsible for exactly one part of the overall shape.
- Multiple string operations, find, split, substring, are used freely for clarity, at the cost of a few extra passes over short substrings.

---

## 7. Analyze the Brute Force

### Dry run for s = "3e+7"

| Step | Result |
|---|---|
| Find "e" | at index 1 |
| Mantissa | "3", a valid decimal (just digits) |
| Exponent | "+7", a valid signed integer |
| Both valid | true |

> **Time and Space Complexity**
> 
> **Time:** O(n), where n is the length of s, though several string operations (find, split, substring) each scan their own portion.  
> **Space:** O(n) for the substrings created during splitting.

**Limitation:** creating separate substrings for the mantissa and exponent, and further splitting the mantissa on a dot, does more allocation and re-scanning than strictly necessary, a single combined pass can validate everything with fixed extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why splitting into substrings is more work than needed: every rule (sign placement, at most one dot, exponent needs digits) can be checked while scanning the original string once, without ever materializing a smaller copy of it.  
>   
> What state needs to be tracked while scanning: whether a digit has been seen at all, whether a dot has been seen, whether an exponent marker has been seen, and whether a digit has been seen since the last exponent marker.  
>   
> How does each character update that state: a digit sets "seen a digit" (and "seen a digit after exponent" if an exponent has appeared); a sign is only valid at position 0 or immediately after an exponent marker; a dot is only valid if no dot and no exponent has been seen yet; an exponent marker is only valid if one has not already appeared and at least one digit has been seen before it.  
>   
> The core idea: walk the string once, carrying a handful of boolean flags, and reject immediately the moment any character breaks a rule, accepting only if a digit was seen overall and, if an exponent appeared, a digit was seen after it too.

Scan the string left to right exactly once, maintaining flags for whether a digit, a dot, and an exponent marker have been seen so far, and whether a digit has appeared since the most recent exponent marker. Reject immediately on any character that violates the rules for its position, and accept only if a digit was seen overall and, if an exponent appeared, a digit followed it.

---

## 9. Optimized Solution

### Dry run for s = "-90E3"

| Character | Rule applied | Flags after |
|---|---|---|
| '-' | sign, valid at position 0 | nothing else seen yet |
| '9', '0' | digits | seenDigit = true |
| 'E' | exponent marker, valid since a digit was already seen and no exponent seen yet | seenExp = true, seenDigitAfterExp reset to false |
| '3' | digit, after the exponent marker | seenDigitAfterExp = true |

![](../images/valid-number/1785400202317-163337893.png)

*Optimized flow: one pass, a handful of flags, reject the instant a rule breaks*

**python**

```python
def is_number(s):
    seen_digit = seen_dot = seen_exp = False
    seen_digit_after_exp = True                # true until an exponent marker actually appears
    for i, c in enumerate(s):
        if c.isdigit():
            seen_digit = True
            if seen_exp:
                seen_digit_after_exp = True
        elif c in '+-':
            if i > 0 and s[i - 1].lower() != 'e':          # sign only at start, or right after e/E
                return False
        elif c == '.':
            if seen_dot or seen_exp:                         # at most one dot, and never after an exponent
                return False
            seen_dot = True
        elif c in 'eE':
            if seen_exp or not seen_digit:                   # at most one exponent, and needs a digit before it
                return False
            seen_exp = True
            seen_digit_after_exp = False
        else:
            return False
    return seen_digit and seen_digit_after_exp
```

**java**

```java
public class Main {
    static boolean isNumber(String s) {
        boolean seenDigit = false, seenDot = false, seenExp = false;
        boolean seenDigitAfterExp = true;              // true until an exponent marker actually appears
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (Character.isDigit(c)) {
                seenDigit = true;
                if (seenExp) seenDigitAfterExp = true;
            } else if (c == '+' || c == '-') {
                if (i > 0 && Character.toLowerCase(s.charAt(i - 1)) != 'e') return false;  // sign placement
            } else if (c == '.') {
                if (seenDot || seenExp) return false;      // at most one dot, never after an exponent
                seenDot = true;
            } else if (c == 'e' || c == 'E') {
                if (seenExp || !seenDigit) return false;   // at most one exponent, needs a digit before it
                seenExp = true;
                seenDigitAfterExp = false;
            } else {
                return false;
            }
        }
        return seenDigit && seenDigitAfterExp;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isNumber(const string& s) {
    bool seenDigit = false, seenDot = false, seenExp = false;
    bool seenDigitAfterExp = true;                  // true until an exponent marker actually appears
    for (size_t i = 0; i < s.size(); i++) {
        char c = s[i];
        if (isdigit((unsigned char)c)) {
            seenDigit = true;
            if (seenExp) seenDigitAfterExp = true;
        } else if (c == '+' || c == '-') {
            if (i > 0 && tolower(s[i - 1]) != 'e') return false;   // sign placement
        } else if (c == '.') {
            if (seenDot || seenExp) return false;         // at most one dot, never after an exponent
            seenDot = true;
        } else if (c == 'e' || c == 'E') {
            if (seenExp || !seenDigit) return false;      // at most one exponent, needs a digit before it
            seenExp = true;
            seenDigitAfterExp = false;
        } else {
            return false;
        }
    }
    return seenDigit && seenDigitAfterExp;
}
```

### Why This Works

Each flag captures exactly the one piece of history needed to validate the next character: whether any digit has appeared at all, whether a dot has already been used, whether an exponent marker has already been used, and whether a digit has appeared since the most recent exponent marker. Checking a character against these flags, in order, enforces every rule of the grammar without ever needing to look backward or split the string into pieces.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over the string.  
> **Space:** O(1), just a handful of boolean flags.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (split into mantissa and exponent) | O(n) | O(n) for the substrings | Correct and easy to reason about, at the cost of extra allocations. |
| Optimized (single-pass state flags) | O(n) | O(1) | The expected answer, validates every rule in one pass with no extra allocation. |

---

## 11. Key Takeaways

Valid Number is fundamentally a grammar-checking problem: the key to a clean solution is identifying the small set of state (has a digit, dot, or exponent been seen, and has a digit followed the exponent) that fully determines whether each new character is acceptable.

### Common Mistakes

- Allowing a sign to appear anywhere, instead of only at the very start or immediately after an exponent marker.
- Forgetting that an exponent marker must be followed by at least one digit, "1e" alone is not valid.
- Allowing a dot to appear after an exponent marker, or more than once anywhere.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| "." alone | false, a dot with no digits anywhere is not a valid number. |
| "4." | true, digits followed by a trailing dot with nothing after it is valid. |
| ".9" | true, a leading dot followed by digits is valid. |

### Interview Tips

Walking through the full grammar out loud first, sign placement, dot rules, and exponent rules, before writing any code, is the best way to avoid missing one of this problem's many small edge cases.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid splitting the string"**, think: a single pass with a handful of boolean flags capturing exactly what has been seen so far.  
> If the interviewer says **"what breaks your solution"**, think: signs in the wrong position, more than one dot, or an exponent marker with no digit before or after it.

### Interview Follow-up Questions

- How would you extend this grammar to also accept a leading or trailing whitespace, as some numeric parsers do?
- Could this validation be expressed as a small deterministic finite automaton, and what would its states be?
- How would you adapt this to also parse out the numeric value, not just validate the format?

### Pattern Connections

- Any string-validation problem with a strict grammar, best solved with a small set of tracked flags in a single pass rather than a fragile all-in-one regular expression.

> **Complexity Summary**
> 
> Both approaches run in O(n) time. The brute force uses O(n) space for the split substrings; the single-pass state-flag version uses O(1) space.

---

## 12. Final Summary

- **Pattern:** grammar validation using a small set of state flags tracked across a single pass.
- **Core Idea:** track whether a digit, a dot, and an exponent marker have been seen, plus whether a digit has followed the most recent exponent marker, and reject the instant any character violates the rules implied by that state.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force's split substrings, O(1) for the single-pass version.
- **Most Important Observation:** a handful of boolean flags fully capture everything needed to validate the next character, no backward look or string splitting required.
- **Interview Difficulty:** the individual rules are simple, but there are many of them, correctness depends on not missing one.
- **One line memory trick:** one pass, four flags, sign only at the start or right after e.

---

# Practice in the code editor

## Problem

Given a string s, return whether s is a valid number.

For example, all the following are valid numbers: "2", "0089", "-0.1", "+3.14", "4.", "-.9", "2e10", "-90E3", "3e+7", "+6e-1", "53.5e93", "-123.456e789", while the following are not valid numbers: "abc", "1a", "1e", "e3", "99e2.5", "--6", "-+3", "95a54e53".

Formally, a valid number is defined using one of the following definitions:
- An integer number followed by an optional exponent.
- A decimal number followed by an optional exponent.

An integer number is defined with an optional sign '-' or '+' followed by digits.

A decimal number is defined with an optional sign '-' or '+' followed by one of the following definitions:
- Digits followed by a dot '.'.
- Digits followed by a dot '.' followed by digits.
- A dot '.' followed by digits.

An exponent is defined with an exponent notation 'e' or 'E' followed by an integer number.

The digits are defined as one or more digits.

Input format: a single line containing the string s.

Output format: print true if s is a valid number, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "2e10"
Output: true
```

2 is an integer number and e10 is a valid exponent (the notation e followed by the integer 10).
**Example 2**

```
Input:  s = "1e"
Output: false
```

The exponent notation e must be followed by an integer number, but nothing follows it.
**Example 3**

```
Input:  s = "99e2.5"
Output: false
```

The part after e must be an integer number, but 2.5 contains a dot.

## Constraints

- `1 <= s.length <= 20`
- `s consists of only English letters (both uppercase and lowercase), digits (0-9), plus '+', minus '-', or dot '.'`

## Hints

<details><summary>Hint 1</summary>

A sign is only valid at the very start of the string, or immediately after an "e"/"E".

</details>

<details><summary>Hint 2</summary>

At most one dot is allowed, and it cannot appear after an exponent marker.

</details>

<details><summary>Hint 3</summary>

An exponent marker requires at least one digit before it and at least one digit after it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print "true" if s is a valid number, otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();

        // Write your solution here.
        // Print "true" if s is a valid number, otherwise print "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print "true" if s is a valid number, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print "true" if s is a valid number, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
2e10
```

Expected output:

```
true
```
**Test 2**

Input:

```
1e
```

Expected output:

```
false
```

