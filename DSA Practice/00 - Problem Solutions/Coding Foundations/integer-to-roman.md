# Integer to Roman

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: math, greedy · Category: Coding Foundations

> Brute force to optimized: greedily subtracting from a sorted list of denominations versus precomputed lookup tables for each of the four digit places.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/integer-to-roman  
Code editor: https://algorithmxlr8.io/solve-dsa/integer-to-roman

## 1. Problem Statement

**Problem Summary:** Given an integer num, convert it to its Roman numeral representation, using the standard subtractive notation (such as IV for 4 and IX for 9).

![](../images/integer-to-roman/1785400040174-140148829.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | num, an integer |
| Output | The Roman numeral string representing num |
| Goal | Build the string directly, without an unbounded loop over every denomination for every digit |
| Constraints | 1 <= num <= 3999 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A fixed, small set of Roman numeral symbols and values | A greedy match against a sorted list of denominations, largest first |
| Each of the four digit places (thousands, hundreds, tens, units) has exactly 10 possible Roman representations | Precomputed lookup tables, one per digit place, turning the problem into 4 direct lookups |

---

## 3. Understand the Problem

Given num, produce the Roman numeral string that represents it, following the standard convention where certain combinations, like IV or IX, subtract a smaller symbol placed before a larger one.

> **Analogy: Making Exact Change With a Fixed Set of Coin Values**
> 
> Picture making change for an amount using a fixed set of coin denominations, some of which represent "subtractive" combinations (like a 9-cent coin, avoiding nine 1-cent coins); always use the largest denomination that still fits, then repeat with what remains.

![](../images/integer-to-roman/1785400042054-298489289.png)

*Roman numerals as a set of denominations, largest first, some subtractive*

---

## 4. Understand with Examples

### Example: num = 3

3 is simply three I symbols in a row: III.

### Example: num = 58

58 breaks down as 50 (L) + 8 (VIII), giving LVIII.

### Example: num = 1994

1994 breaks down as 1000 (M) + 900 (CM) + 90 (XC) + 4 (IV), giving MCMXCIV.

---

## 5. How Should We Think?

Before looping through every denomination for every digit, notice that Roman numerals are actually built independently, one digit place at a time.

> 💡 **Building the Intuition**
> 
> Observation 1: The greedy approach, always subtracting the largest denomination that fits, works correctly because the chosen set of 13 values and symbols (including the subtractive ones like CM and IV) was specifically designed to make greedy subtraction always produce the correct, standard representation.  
>   
> Observation 2: Each of the four digit places, thousands, hundreds, tens, and units, only ever has 10 possible values (0 through 9), and each one maps to a fixed, known Roman substring.  
>   
> Observation 3: Since these four digit places never interact with each other, thousands only ever contributes M's, hundreds only ever contributes from a fixed list of 10 substrings, and so on, the whole numeral can be built by handling each place independently and concatenating the results.  
>   
> Observation 4: This turns an iterative greedy search into 4 fixed table lookups, with no loop needed at all.

This leads to two valid strategies: greedily subtract from a sorted list of 13 denominations, or split num into its four digit places and look up each one directly.

---

## 6. Brute Force Solution

Walk through a fixed list of value-symbol pairs, from largest to smallest, and while num is still at least the current value, append the symbol and subtract the value.

### Step by step algorithm

- Store 13 (value, symbol) pairs in decreasing order: 1000/M, 900/CM, 500/D, 400/CD, 100/C, 90/XC, 50/L, 40/XL, 10/X, 9/IX, 5/V, 4/IV, 1/I.
- For each pair, while num is at least that value, append the symbol to the result and subtract the value from num.
- Move to the next pair once num is smaller than the current value.
- Return the result once num reaches 0.

![](../images/integer-to-roman/1785400043576-258246085.png)

*Brute force flow: greedily subtract the largest fitting denomination, repeating as needed*

**python**

```python
def int_to_roman(num):
    values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1]
    symbols = ['M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I']
    result = []
    for value, symbol in zip(values, symbols):
        while num >= value:               # repeat this denomination as many times as it fits
            result.append(symbol)
            num -= value
    return ''.join(result)
```

**java**

```java
public class Main {
    static String intToRoman(int num) {
        int[] values = {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1};
        String[] symbols = {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"};
        StringBuilder result = new StringBuilder();
        for (int i = 0; i < values.length; i++) {
            while (num >= values[i]) {         // repeat this denomination as many times as it fits
                result.append(symbols[i]);
                num -= values[i];
            }
        }
        return result.toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string intToRoman(int num) {
    vector<int> values = {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1};
    vector<string> symbols = {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"};
    string result;
    for (size_t i = 0; i < values.size(); i++) {
        while (num >= values[i]) {              // repeat this denomination as many times as it fits
            result += symbols[i];
            num -= values[i];
        }
    }
    return result;
}
```

### Why the code is written this way

- The 13 denominations are listed strictly largest to smallest, including the subtractive combinations, so the greedy choice at each step is always correct.
- The inner while loop handles a denomination being used more than once in a row, such as III needing the value 1 three times.

---

## 7. Analyze the Brute Force

### Dry run for num = 1994

| Denomination tried | num before | Appended | num after |
|---|---|---|---|
| 1000 / M | 1994 | M | 994 |
| 900 / CM | 994 | CM | 94 |
| 90 / XC | 94 | XC | 4 |
| 4 / IV | 4 | IV | 0 |

> **Time and Space Complexity**
> 
> **Time:** O(1), since num is bounded by 3999 and at most a small constant number of symbols can ever be appended.  
> **Space:** O(1) beyond the fixed-size output string.

**Limitation:** the algorithm is already fast in practice, but it re-walks the denomination list and repeats a while loop for every single digit place, when each digit place actually only ever needs one direct answer out of 10 possibilities.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the greedy loop is not truly necessary: the thousands, hundreds, tens, and units digits of num never interact with each other in the final Roman string, each contributes its own independent, fixed chunk.  
>   
> What are all the possible chunks: for hundreds, tens, and units, there are only 10 possible digit values, 0 through 9, each with one fixed, known Roman substring (for example, hundreds digit 9 always contributes CM).  
>   
> What about thousands: since num never exceeds 3999, the thousands digit is 0 through 3, contributing 0 to 3 M symbols.  
>   
> The core idea: precompute the 10 possible substrings for each digit place, then simply look up and concatenate the substring for each of num's four digits directly, no loop required.

Precompute 4 lookup tables, one for thousands (only 4 entries needed), and one each for hundreds, tens, and units (10 entries each). Extract each digit of num with division and modulo, look up its corresponding substring in the matching table, and concatenate all four results.

---

## 9. Optimized Solution

### Dry run for num = 1994

| Digit place | Value | Table lookup |
|---|---|---|
| Thousands | 1 | thousands[1] = "M" |
| Hundreds | 9 | hundreds[9] = "CM" |
| Tens | 9 | tens[9] = "XC" |
| Units | 4 | units[4] = "IV" |

![](../images/integer-to-roman/1785400044986-557319463.png)

*Optimized flow: one direct table lookup per digit place, no loop*

**python**

```python
def int_to_roman(num):
    thousands = ['', 'M', 'MM', 'MMM']
    hundreds = ['', 'C', 'CC', 'CCC', 'CD', 'D', 'DC', 'DCC', 'DCCC', 'CM']
    tens = ['', 'X', 'XX', 'XXX', 'XL', 'L', 'LX', 'LXX', 'LXXX', 'XC']
    units = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX']

    return (thousands[num // 1000]              # one direct lookup per digit place
            + hundreds[(num // 100) % 10]
            + tens[(num // 10) % 10]
            + units[num % 10])
```

**java**

```java
public class Main {
    static String intToRoman(int num) {
        String[] thousands = {"", "M", "MM", "MMM"};
        String[] hundreds = {"", "C", "CC", "CCC", "CD", "D", "DC", "DCC", "DCCC", "CM"};
        String[] tens = {"", "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC"};
        String[] units = {"", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"};

        return thousands[num / 1000]                 // one direct lookup per digit place
             + hundreds[(num / 100) % 10]
             + tens[(num / 10) % 10]
             + units[num % 10];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string intToRoman(int num) {
    vector<string> thousands = {"", "M", "MM", "MMM"};
    vector<string> hundreds = {"", "C", "CC", "CCC", "CD", "D", "DC", "DCC", "DCCC", "CM"};
    vector<string> tens = {"", "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC"};
    vector<string> units = {"", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"};

    return thousands[num / 1000]                     // one direct lookup per digit place
         + hundreds[(num / 100) % 10]
         + tens[(num / 10) % 10]
         + units[num % 10];
}
```

### Why This Works

Because the four digit places of a number under 4000 never interact in Roman numeral notation, thousands only ever produces M repeated up to 3 times, and each of hundreds, tens, and units maps to exactly one of 10 known substrings, precomputing those substrings and looking each one up directly reproduces the exact same result as the greedy approach, without any loop.

> **Time and Space Complexity**
> 
> **Time:** O(1), exactly 4 lookups and a concatenation, regardless of num.  
> **Space:** O(1) beyond the fixed-size lookup tables.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (greedy denomination subtraction) | O(1), bounded number of symbols | O(1) | Correct and standard, easy to explain and remember. |
| Optimized (digit-place lookup tables) | O(1), exactly 4 lookups | O(1) | Slightly more elegant, avoids any loop, same asymptotic class. |

---

## 11. Key Takeaways

Integer to Roman has two equally valid solutions: greedy subtraction against a carefully chosen list of denominations, or direct lookup tables per digit place. Both rely on the same underlying fact, that the subtractive Roman notation was designed so the greedy approach always produces the standard, correct representation.

### Common Mistakes

- Forgetting the subtractive combinations (CM, CD, XC, XL, IX, IV) and only using the 7 basic symbols, which would produce non-standard results like "VIIII" instead of "IX."
- Ordering the denominations incorrectly, the greedy approach only works when they are strictly decreasing.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num = 1 | The single symbol "I". |
| num = 3999 | The maximum representable value, "MMMCMXCIX". |

### Interview Tips

Mentioning both strategies, and explaining why the greedy approach is correct only because the denomination set already encodes the subtractive rules, shows a deeper understanding than just reciting the standard solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid a loop entirely"**, think: precompute the 10 possible substrings for each digit place and look them up directly.

### Interview Follow-up Questions

- How would you extend either approach to support numbers larger than 3999, where standard Roman numerals do not have a defined representation?
- Can you prove why the greedy approach always produces the correct, standard subtractive form for this specific set of denominations?

### Pattern Connections

- Roman to Integer, the reverse conversion, which relies on the same subtractive-pair structure.
- Any problem that decomposes a bounded number into independent digit places, each mapped through a small precomputed lookup table.

> **Complexity Summary**
> 
> Both the greedy denomination approach and the digit-place lookup approach run in O(1) time and space, since num is bounded by 3999.

---

## 12. Final Summary

- **Pattern:** greedy denomination matching, or equivalently, independent per-digit-place lookup tables.
- **Core Idea:** the subtractive Roman denominations (CM, CD, XC, XL, IX, IV) make greedy subtraction always produce the correct standard form; each digit place can also be looked up independently.
- **Time:** O(1) for both approaches, since num is bounded.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** the four digit places of a number under 4000 never interact in Roman numeral notation, letting each be looked up independently.
- **Interview Difficulty:** straightforward once the subtractive denomination set is known; a common one to have memorized in advance.
- **One line memory trick:** greedily subtract the largest fitting denomination from a list that already encodes the subtractive rules.

---

# Practice in the code editor

## Problem

Seven different symbols represent Roman numerals with the following values:
- I = 1
- V = 5
- X = 10
- L = 50
- C = 100
- D = 500
- M = 1000

Roman numerals are formed by appending the conversions of decimal place values from highest to lowest. Converting a decimal place value into a Roman numeral has the following rules:
- If the value does not start with 4 or 9, select the symbol of the maximal value that can be subtracted from the input, append that symbol to the result, subtract its value, and convert the remainder to a Roman numeral.
- If the value starts with 4 or 9 use the subtractive form representing one symbol subtracted from the following symbol, for example, 4 is 1 (I) less than 5 (V): IV and 9 is 1 (I) less than 10 (X): IX. Only the following subtractive forms are used: 4 (IV), 9 (IX), 40 (XL), 90 (XC), 400 (CD) and 900 (CM).
- Only powers of 10 (I, X, C, M) can be appended consecutively at most 3 times to represent multiples of 10. You cannot append 5 (V), 50 (L), or 500 (D) multiple times. If you need to append a symbol 4 times use the subtractive form.

Given an integer, convert it to a Roman numeral.

Input format: a single integer num.

Output format: print the Roman numeral as a string of uppercase letters.

## Examples

**Example 1**

```
Input:  num = 1994
Output: "MCMXCIV"
```

1000 = M
 900 = CM
  90 = XC
   4 = IV
**Example 2**

```
Input:  num = 58
Output: "LVIII"
```

50 = L
 8 = VIII
**Example 3**

```
Input:  num = 3999
Output: "MMMCMXCIX"
```

3000 = MMM
 900 = CM
  90 = XC
   9 = IX

## Constraints

- `1 <= num <= 3999`

## Hints

<details><summary>Hint 1</summary>

List the 13 Roman denominations, including the subtractive ones (CM, CD, XC, XL, IX, IV), from largest to smallest.

</details>

<details><summary>Hint 2</summary>

Greedily append the largest denomination that still fits, subtracting it, and repeat.

</details>

<details><summary>Hint 3</summary>

Alternatively, precompute the 10 possible Roman substrings for each of the hundreds, tens, and units digits, and look each one up directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int num;
    cin >> num;

    // Write your solution here.
    // Print the Roman numeral representation of num.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int num = sc.nextInt();

        // Write your solution here.
        // Print the Roman numeral representation of num.
    }
}

```

**python**

```python
def main():
    num = int(input())

    # Write your solution here.
    # Print the Roman numeral representation of num.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const num = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print the Roman numeral representation of num.

```

## Sample test cases

**Test 1**

Input:

```
3
```

Expected output:

```
III
```
**Test 2**

Input:

```
1994
```

Expected output:

```
MCMXCIV
```

