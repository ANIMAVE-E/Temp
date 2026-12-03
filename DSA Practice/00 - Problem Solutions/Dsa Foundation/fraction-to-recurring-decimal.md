# Fraction to Recurring Decimal

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: math, hash-table · Category: Dsa Foundation

> Brute force to optimized: scanning every previous remainder versus a hash map that detects a repeating remainder with a single lookup.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/fraction-to-recurring-decimal  
Code editor: https://algorithmxlr8.io/solve-dsa/fraction-to-recurring-decimal

## 1. Problem Statement

**Problem Summary:** Given two integers numerator and denominator representing a fraction, return the fraction as a string. If the decimal part repeats forever, wrap only the repeating portion in parentheses.

![](../images/fraction-to-recurring-decimal/1784796233948-583280047.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given numerator and denominator, perform the division and return the result as a string, wrapping any infinitely repeating portion of the decimal in parentheses. |
| Input | numerator and denominator, both signed integers, denominator is never zero. |
| Output | A single string representing the exact decimal value, with a repeating part, if any, wrapped in parentheses. |
| Constraints | -2^31 <= numerator, denominator <= 2^31 minus 1, denominator is never 0. |
| Requirements | This is a pure computation with a single string output; correctly locating where the repeating block begins is itself part of the correctness requirement, not an optional refinement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | "Have I seen this before" cycle detection using a hash map, applied to the remainders produced during long division rather than to array values or list nodes. |
| Difficulty | Advanced |
| Tags | Math, Hash Table |
| Interview Focus | Recognizing that this is the same repeat detection idea already used for Happy Number, except the map must also remember WHERE a value was first seen, not just whether it was seen at all. |

---

## 3. Understand the Problem

Given two integers **numerator** and **denominator** representing a fraction, return the fraction as a string. If the decimal part repeats forever, wrap only the repeating portion in parentheses.

> **Analogy: Long Division on Paper, Watching for a Repeat**
> 
> This is ordinary long division, carried out one digit at a time, exactly as it is done by hand. The one extra thing to watch for is a remainder that has already shown up earlier in the division, since a repeated remainder means every digit from that point onward is guaranteed to repeat forever in exactly the same pattern.

![](../images/fraction-to-recurring-decimal/1784657310004-37919444.png)

*Do long division digit by digit, watching for a remainder that repeats*

---

## 4. Understand with Examples

### Example: numerator = 1, denominator = 2

1 divided by 2 is **"0.5"**, the division ends evenly.

### Example: numerator = 2, denominator = 1

2 divided by 1 is simply **"2"**, a whole number with no decimal part at all.

### Example: numerator = 4, denominator = 333

4 divided by 333 produces the digits 0, 1, 2 forever, giving **"0.(012)"**, with the entire repeating block wrapped in parentheses.

---

## 5. How Should We Think?

The long division itself is mechanical, the real question worth pausing on is exactly how to efficiently detect that a remainder has shown up before.

> 💡 **How Should We Think?**
> 
> Observation 1: Doing long division one digit at a time is the easy part, the genuine difficulty is deciding, as efficiently as possible, whether the current remainder has already appeared earlier in this same division.  
>   
> Observation 2: Scanning back through every previously seen remainder at each step is a linear search repeated over and over, the exact same shape of inefficiency already solved with a hash set for Happy Number's cycle detection.  
>   
> Observation 3: Unlike Happy Number, which only needed to know whether a value had been seen before, this problem also needs to know exactly where in the output that remainder's digit was produced, since that position is exactly where the opening parenthesis belongs.  
>   
> Observation 4: Testing 4 divided by 333 confirms it, storing each remainder's digit position the first time it appears, then checking a hash map directly for every new remainder, replaces the linear scan with a single direct lookup at every step.

That extra requirement, remembering WHERE a value was first seen, not just whether it was seen, is what turns a plain Happy-Number-style hash set into a hash map here.

---

## 6. Brute Force Solution

Perform long division one digit at a time, and after each step, scan back through every remainder seen so far to check whether the current remainder has already appeared. If it has, the repeating part starts exactly where that earlier remainder was seen.

### Step by step algorithm

- Handle the sign, and compute the whole number part and the first remainder directly.
- If the remainder is already zero, return the whole number part with no decimal point.
- Otherwise, repeatedly multiply the remainder by 10, take the next digit, and update the remainder.
- After each new remainder, scan back through every remainder produced so far to see if it repeats.
- If a repeat is found, wrap everything from that earlier position to the end in parentheses and stop.

![](../images/fraction-to-recurring-decimal/1784657311953-70146827.png)

*Brute force flow: scan back through every previous remainder after each new digit*

**python**

```python
def fraction_to_decimal(numerator, denominator):
    if numerator == 0:
        return "0"
    sign = "-" if (numerator < 0) != (denominator < 0) else ""
    numerator, denominator = abs(numerator), abs(denominator)
    integer_part = numerator // denominator
    remainder = numerator % denominator
    if remainder == 0:
        return sign + str(integer_part)                  # the division ends evenly, no decimal needed
    digits = []
    seen_remainders = []                                # every remainder seen so far, in the order seen
    while remainder != 0:
        position = -1
        for idx, seen in enumerate(seen_remainders):       # scan back through every remainder seen before
            if seen == remainder:
                position = idx
                break
        if position != -1:
            digits.insert(position, "(")                    # the repeating part starts right here
            digits.append(")")
            break
        seen_remainders.append(remainder)
        remainder *= 10
        digits.append(str(remainder // denominator))
        remainder %= denominator
    return sign + str(integer_part) + "." + "".join(digits)


if __name__ == "__main__":
    numerator, denominator = 4, 333
    print(fraction_to_decimal(numerator, denominator))
```

**java**

```java
import java.util.*;

public class Main {
    String fractionToDecimal(long numerator, long denominator) {
        if (numerator == 0) {
            return "0";
        }
        String sign = (numerator < 0) != (denominator < 0) ? "-" : "";
        numerator = Math.abs(numerator);
        denominator = Math.abs(denominator);
        long integerPart = numerator / denominator;
        long remainder = numerator % denominator;
        if (remainder == 0) {
            return sign + integerPart;                            // the division ends evenly, no decimal needed
        }
        List<Character> digits = new ArrayList<>();
        List<Long> seenRemainders = new ArrayList<>();          // every remainder seen so far, in the order seen
        while (remainder != 0) {
            int position = -1;
            for (int idx = 0; idx < seenRemainders.size(); idx++) {  // scan back through every remainder seen before
                if (seenRemainders.get(idx) == remainder) {
                    position = idx;
                    break;
                }
            }
            if (position != -1) {
                digits.add(position, '(');                            // the repeating part starts right here
                digits.add(')');
                break;
            }
            seenRemainders.add(remainder);
            remainder *= 10;
            digits.add((char) ('0' + remainder / denominator));
            remainder %= denominator;
        }
        StringBuilder sb = new StringBuilder();
        for (char c : digits) {
            sb.append(c);
        }
        return sign + integerPart + "." + sb;
    }

    public static void main(String[] args) {
        long numerator = 4, denominator = 333;
        Main solution = new Main();
        System.out.println(solution.fractionToDecimal(numerator, denominator));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string fractionToDecimal(long long numerator, long long denominator) {
    if (numerator == 0) {
        return "0";
    }
    string sign = (numerator < 0) != (denominator < 0) ? "-" : "";
    numerator = abs(numerator);
    denominator = abs(denominator);
    long long integerPart = numerator / denominator;
    long long remainder = numerator % denominator;
    if (remainder == 0) {
        return sign + to_string(integerPart);                       // the division ends evenly, no decimal needed
    }
    vector<char> digits;
    vector<long long> seenRemainders;                            // every remainder seen so far, in the order seen
    while (remainder != 0) {
        int position = -1;
        for (int idx = 0; idx < (int) seenRemainders.size(); idx++) {  // scan back through every remainder seen
            if (seenRemainders[idx] == remainder) {
                position = idx;
                break;
            }
        }
        if (position != -1) {
            digits.insert(digits.begin() + position, '(');            // the repeating part starts right here
            digits.push_back(')');
            break;
        }
        seenRemainders.push_back(remainder);
        remainder *= 10;
        digits.push_back('0' + remainder / denominator);
        remainder %= denominator;
    }
    return sign + to_string(integerPart) + "." + string(digits.begin(), digits.end());
}

int main() {
    long long numerator = 4, denominator = 333;
    cout << fractionToDecimal(numerator, denominator) << endl;
    return 0;
}
```

### Dry run for numerator = 4, denominator = 333

| Step | Remainder | Already seen? | Digit produced |
|---|---|---|---|
| 1 | 4 | No | 0 |
| 2 | 40 | No | 1 |
| 3 | 67 | No | 2 |
| 4 | 4 | Yes, seen at step 1 | wrap from there to the end |

The result is **"0.(012)"**.

---

## 7. Analyze the Brute Force

This is correct, since the division is carried out exactly as it would be done by hand, and a repeated remainder genuinely does guarantee the digits from that point will repeat forever.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), where n is the number of decimal digits produced, since every new remainder is compared against every remainder seen before it.  
> **Space:** O(n), for the list of remainders and digits.

**Limitation:** scanning back through every previous remainder, one at a time, repeats a check that could instead be answered instantly. Since only the exact remainder value matters, and not its neighbors, storing each remainder in a hash map alongside the digit position it first appeared at turns that scan into a single direct lookup.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the linear scan works but is wasteful: at every single step it re-checks every remainder ever seen before, even though only an exact match matters, never a partial or nearby one.  
>   
> What stays the same as Happy Number: the underlying "have I seen this exact value before" question, and the insight that a hash based structure answers that question in constant time instead of linear time.  
>   
> What is different here: the map must store WHERE each remainder's digit was produced, not just whether the remainder was seen, since that position is exactly where the opening parenthesis needs to go.  
>   
> Can a plain hash map answer both questions, has it been seen, and where, at once: yes, mapping remainder to digit position serves both purposes with a single data structure and a single lookup.  
>   
> The core idea: keep a hash map from remainder value to digit position; check it directly instead of scanning, and use the stored position to know exactly where to open the repeating group.

Keep a hash map from a remainder value to the digit position where it first appeared. After computing each new remainder, check the map directly instead of scanning a list. If the remainder is already a key in the map, the repeating part begins at the position stored there.

---

## 9. Optimized Solution

Keep a hash map from each remainder to the digit position where it first appeared, checking it directly instead of scanning a list at every step.

### Dry run for numerator = 4, denominator = 333

| Step | Remainder | Map lookup | Digit produced |
|---|---|---|---|
| 1 | 4 | Not in map, store 4 to position 0 | 0 |
| 2 | 40 | Not in map, store 40 to position 1 | 1 |
| 3 | 67 | Not in map, store 67 to position 2 | 2 |
| 4 | 4 | Found in map at position 0 | wrap from position 0 to the end |

The result is **"0.(012)"**, the same answer, reached with a direct lookup instead of a scan.

![](../images/fraction-to-recurring-decimal/1784657313928-467991881.png)

*Optimized flow: look up each remainder directly in a hash map instead of scanning*

**python**

```python
def fraction_to_decimal(numerator, denominator):
    if numerator == 0:
        return "0"
    sign = "-" if (numerator < 0) != (denominator < 0) else ""
    numerator, denominator = abs(numerator), abs(denominator)
    integer_part = numerator // denominator
    remainder = numerator % denominator
    if remainder == 0:
        return sign + str(integer_part)                  # the division ends evenly, no decimal needed
    digits = []
    seen = {}                                           # maps a remainder to where its digit first appeared
    while remainder != 0:
        if remainder in seen:
            position = seen[remainder]                      # this remainder has shown up before, right here
            digits.insert(position, "(")
            digits.append(")")
            break
        seen[remainder] = len(digits)
        remainder *= 10
        digits.append(str(remainder // denominator))
        remainder %= denominator
    return sign + str(integer_part) + "." + "".join(digits)


if __name__ == "__main__":
    numerator, denominator = 4, 333
    print(fraction_to_decimal(numerator, denominator))
```

**java**

```java
import java.util.*;

public class Main {
    String fractionToDecimal(long numerator, long denominator) {
        if (numerator == 0) {
            return "0";
        }
        String sign = (numerator < 0) != (denominator < 0) ? "-" : "";
        numerator = Math.abs(numerator);
        denominator = Math.abs(denominator);
        long integerPart = numerator / denominator;
        long remainder = numerator % denominator;
        if (remainder == 0) {
            return sign + integerPart;                            // the division ends evenly, no decimal needed
        }
        StringBuilder digits = new StringBuilder();
        Map<Long, Integer> seen = new HashMap<>();               // maps a remainder to where its digit first appeared
        while (remainder != 0) {
            if (seen.containsKey(remainder)) {
                int position = seen.get(remainder);                  // this remainder has shown up before, right here
                digits.insert(position, '(');
                digits.append(')');
                break;
            }
            seen.put(remainder, digits.length());
            remainder *= 10;
            digits.append(remainder / denominator);
            remainder %= denominator;
        }
        return sign + integerPart + "." + digits;
    }

    public static void main(String[] args) {
        long numerator = 4, denominator = 333;
        Main solution = new Main();
        System.out.println(solution.fractionToDecimal(numerator, denominator));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string fractionToDecimal(long long numerator, long long denominator) {
    if (numerator == 0) {
        return "0";
    }
    string sign = (numerator < 0) != (denominator < 0) ? "-" : "";
    numerator = abs(numerator);
    denominator = abs(denominator);
    long long integerPart = numerator / denominator;
    long long remainder = numerator % denominator;
    if (remainder == 0) {
        return sign + to_string(integerPart);                      // the division ends evenly, no decimal needed
    }
    string digits;
    unordered_map<long long, int> seen;                          // maps a remainder to where its digit first appeared
    while (remainder != 0) {
        if (seen.count(remainder)) {
            int position = seen[remainder];                          // this remainder has shown up before, right here
            digits.insert(digits.begin() + position, '(');
            digits += ')';
            break;
        }
        seen[remainder] = digits.size();
        remainder *= 10;
        digits += to_string(remainder / denominator);
        remainder %= denominator;
    }
    return sign + to_string(integerPart) + "." + digits;
}

int main() {
    long long numerator = 4, denominator = 333;
    cout << fractionToDecimal(numerator, denominator) << endl;
    return 0;
}
```

### Why This Works

This works because a hash map answers "has this exact remainder been seen, and if so, at what position" in one constant time operation, exactly the two pieces of information the brute force scan was recomputing from scratch at every single step. Since a remainder can only ever repeat an earlier remainder exactly, never approximately, an exact key lookup is both sufficient and correct for detecting the repeat.

| Case | What Happens | Result |
|---|---|---|
| The current remainder is not yet a key in the map | It is stored, paired with the digit position about to be produced | The division continues normally, one more digit produced |
| The current remainder already exists as a key in the map | The stored position tells exactly where the repeating block begins | An opening parenthesis is inserted there, a closing one is appended, and the division stops |

> **Time and Space Complexity**
> 
> **Time:** O(n), a genuine complexity class improvement, every remainder is checked with a single direct lookup instead of a scan.  
> **Space:** O(n), for the hash map, this is the real floor for this problem, since every distinct remainder that appears must be remembered somewhere to ever detect a repeat.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (linear scan through previous remainders) | O(n squared) | O(n), for the list of remainders and digits | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | Correct, but re-scans growing history at every single step. |
| Optimized (hash map from remainder to digit position) | O(n) | O(n), for the hash map | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | The correct general answer, a genuine complexity class improvement with a single direct lookup per step. |

---

## 11. Key Takeaways

This problem is a direct application of the "have I seen this before" pattern, the same idea behind detecting a cycle in general, just applied to the remainders produced during long division rather than to array values or list nodes. A hash map turns a linear scan through history into a single direct lookup, which is exactly what changes the complexity class here.

### Common Mistakes

- Forgetting to handle the sign correctly, especially when only one of the numerator or denominator is negative.
- Not special casing a numerator of zero, which should return "0" directly rather than running through the division logic.
- Inserting the opening parenthesis at the wrong position, it must go exactly where the repeating remainder was first seen, not at the very start of the decimal part.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A remainder of zero right after the first division | The fraction terminates with no repeating part at all. |
| A negative numerator or denominator, but never both | Should produce a negative sign in the result. |

### Interview Tips

Explicitly naming this as a cycle detection problem in disguise, spotting a repeated remainder during long division, is a strong way to connect it to a much more general pattern rather than treating it as a one off simulation problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid scanning the whole history each time"**, think: a hash map turns that repeated scan into a single direct lookup.  
> If the interviewer says **"how is this related to Happy Number"**, think: same "have I seen this before" cycle detection, but the map must also remember where, not just whether.  
> If the interviewer says **"where exactly does the repeating block start"**, think: exactly at the digit position stored for that remainder the first time it was seen.

### Interview Follow-up Questions

- Why must the map here store a position, while Happy Number's cycle detection only needed a plain set?
- How would you handle extremely large numerator and denominator values that risk overflow during the sign and absolute value handling?
- Can you determine the maximum possible length of the repeating block without simulating the whole division first?
- How would this approach change if you needed to detect repeats in a different positional base than 10?
- How would you adapt this to support fractions given as arbitrary precision numbers instead of fixed width integers?

### Pattern Connections

- Happy Number, whose cycle detection via a hash set is the direct ancestor of this problem's hash map based repeat detection.
- Linked List Cycle and similar structural cycle detection problems, which apply this same "have I seen this before" question to nodes instead of numeric remainders.
- Any long division or repeated-state simulation problem, where the set of possible states is finite and a repeat is therefore mathematically guaranteed eventually.
- Reverse Integer and String to Integer (atoi), which share this category's broader theme of careful sign handling and digit-by-digit construction.

> **Complexity Summary**
> 
> The linear scan approach runs in O(n squared) time and O(n) space, where n is the number of decimal digits produced. The hash map approach runs in O(n) time, a genuine complexity class improvement, using the same O(n) space, the real floor for this problem.

---

## 12. Final Summary

- **Pattern:** "have I seen this before" cycle detection using a hash map, applied to the remainders produced during long division rather than to array values or list nodes.
- **Core Idea:** a hash map from remainder value to digit position replaces a linear scan through history with a single direct lookup, and doubles as the answer to both "has this remainder repeated" and "where does the repeating block begin".
- **Time:** O(n squared) for the brute force, O(n) for the optimized version, where n is the number of decimal digits produced.
- **Space:** O(n) for both versions, to hold the remainders or the hash map.
- **Most Important Observation:** a repeat detection problem that also needs to know WHERE a value was first seen calls for a hash map, not just a hash set.
- **Interview Difficulty:** easy to write the long division simulation; recognizing this as a cycle detection problem and reaching for a hash map is what shows real understanding.
- **One line memory trick:** map each remainder to the digit position where it first appeared, check the map instead of scanning history.

---

# Practice in the code editor

## Problem

Given two integers representing the numerator and denominator of a fraction, return the fraction in string format.

If the fractional part is repeating, enclose the repeating part in parentheses.

It is guaranteed that the length of the answer string is less than 10^4 for all the given inputs.

The expected format is the standard one produced by long division:
- If the division is exact, print only the integer result with no decimal point, for example 2 or -3.
- Otherwise print the integer part, a dot, and the digits after the decimal point. The repeating block starts at the first remainder that appears again and is as short as possible, for example 0.58(3) or 0.(012).
- A negative result starts with a minus sign, for example -6.25. A result of zero is printed as 0 without a sign.

Use 64-bit arithmetic, because values such as -2^31 / -1 do not fit in a 32-bit integer.

Input format: a single line with two integers numerator and denominator separated by a space.

Output format: print the decimal string of numerator / denominator in the format above.

## Examples

**Example 1**

```
Input:  numerator = 1, denominator = 2
Output: "0.5"
```

1 / 2 = 0.5 exactly, so there is no repeating part.
**Example 2**

```
Input:  numerator = 4, denominator = 333
Output: "0.(012)"
```

Long division gives remainders 40, 67 and then 4 again, which was the starting remainder. The digits produced in between are 0, 1 and 2, so 4 / 333 = 0.012012012... and the block 012 repeats.
**Example 3**

```
Input:  numerator = 7, denominator = 12
Output: "0.58(3)"
```

7 / 12 = 0.58333... The digits 5 and 8 do not repeat. After them the remainder 4 keeps coming back and produces the digit 3 forever, so only 3 is in parentheses.

## Constraints

- `-2^31 <= numerator, denominator <= 2^31 - 1`
- `denominator != 0`

## Hints

<details><summary>Hint 1</summary>

Handle the sign separately: determine whether the result should be negative up front, then work with the absolute values of both numbers.

</details>

<details><summary>Hint 2</summary>

Compute the integer part with ordinary division, then perform long division on the remainder one digit at a time to build the fractional part, exactly like doing long division by hand.

</details>

<details><summary>Hint 3</summary>

A repeating decimal happens precisely when the same remainder reappears during that long division. Track every remainder you've seen and the position in the fractional string where it first appeared, so you know exactly where to insert the opening parenthesis once a repeat is detected.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long numerator, denominator;
    cin >> numerator >> denominator;

    // Write your solution here.
    // Print the fraction numerator/denominator as a decimal string, wrapping
    // any repeating part in parentheses.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long numerator = sc.nextLong();
        long denominator = sc.nextLong();

        // Write your solution here.
        // Print the fraction numerator/denominator as a decimal string, wrapping
        // any repeating part in parentheses.
    }
}

```

**python**

```python
def main():
    numerator, denominator = map(int, input().split())

    # Write your solution here.
    # Print the fraction numerator/denominator as a decimal string, wrapping
    # any repeating part in parentheses.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);
const [numerator, denominator] = data;

// Write your solution here.
// Print the fraction numerator/denominator as a decimal string, wrapping
// any repeating part in parentheses.

```

## Sample test cases

**Test 1**

Input:

```
1 2
```

Expected output:

```
0.5
```
**Test 2**

Input:

```
2 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
4 333
```

Expected output:

```
0.(012)
```

