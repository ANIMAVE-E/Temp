# Roman to Integer

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: strings, math · Category: Strings

> Brute force to optimized: a hardcoded list of subtractive pairs versus a uniform right to left comparison rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/roman-to-integer  
Code editor: https://algorithmxlr8.io/solve-dsa/roman-to-integer

## 1. Problem Statement

**Problem Summary:** Given a string s representing a Roman numeral, convert it to its integer value. Roman numerals normally add symbol values together, except when a smaller value symbol appears directly before a larger one, in which case it is subtracted instead.

![](../images/roman-to-integer/1784800211553-815260557.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Convert a Roman numeral string s into its integer value, handling subtractive pairs correctly. |
| Input | s, a valid Roman numeral string using symbols I, V, X, L, C, D, M. |
| Output | A single integer, the value the Roman numeral represents. |
| Constraints | 1 <= s.length <= 15, s is guaranteed to be a valid Roman numeral in the range 1 to 3999. |
| Requirements | A smaller value symbol placed directly before a larger one always signals subtraction, not addition. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A right to left scan, comparing each symbol to the largest value seen so far, rather than a hardcoded list of subtractive pairs. |
| Difficulty | Beginner |
| Tags | Strings, Math |
| Interview Focus | Recognizing that "smaller before larger means subtract" is the true general rule, not just a property of six specific memorized pairs. |

---

## 3. Understand the Problem

Given a string **s** representing a Roman numeral, convert it to its integer value. Roman numerals normally add symbol values together, except when a smaller value symbol appears directly before a larger one, in which case it is subtracted instead.

> **Analogy: Reading an Old Clock Face**
> 
> Like reading Roman numerals on an old clock face, where most symbols are simply added together left to right, but a few specific pairings, like IV instead of IIII, use a smaller numeral placed just before a larger one to signal subtraction.

![](../images/roman-to-integer/1784707997933-981971551.png)

*Each symbol adds its value, except a smaller value placed before a larger one subtracts*

---

## 4. Understand with Examples

### Example: s = "III"

| Step | Result | Why |
|---|---|---|
| Three "I" symbols, each worth 1, simply added together | 1 + 1 + 1 | no symbol here is smaller than one appearing after it, so nothing subtracts |
| Answer | 3 | a plain sum of three ones |

### Example: s = "LVIII"

| Step | Result | Why |
|---|---|---|
| L is 50, V is 5, then three I symbols each worth 1 | 50 + 5 + 1 + 1 + 1 | every symbol here is at least as large as the one that follows it, so everything adds |
| Answer | 58 | a plain sum of all five symbol values |

### Edge case: s = "MCMXCIV"

This uses three subtractive pairs at once, CM (900), XC (90), and IV (4), alongside a plain M (1000), giving 1000 + 900 + 90 + 4, or **1994**.

---

## 5. How Should We Think?

It helps to ask what actually makes a pair like IV subtractive, rather than treating it as one of a fixed list of exceptions to memorize.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force hardcodes exactly six known subtractive pairs and checks the string against that fixed list, which works, but treats subtraction as a set of memorized exceptions rather than identifying the actual rule behind it.  
>   
> Observation 2: The real rule is simpler and fully general: a smaller value symbol placed directly before a larger one always signals subtraction, no matter which two specific symbols are involved, not just the six commonly listed pairs.  
>   
> Observation 3: Reading the string from right to left turns that rule into a single running comparison, since scanning backward means the symbol just processed is always available as a running "largest value seen so far" to compare the current symbol against.  
>   
> Observation 4: Any symbol smaller than that running largest value must be a subtractive symbol relative to whatever comes after it, and any symbol at least as large simply adds and becomes the new largest, confirmed by tracing s equal to "MCMXCIV" right to left through to the correct total, 1994.

Recognizing that "smaller before larger means subtract" is a single general rule, not a fixed list of exceptions, is what replaces a hardcoded lookup table with one uniform right to left comparison.

---

## 6. Brute Force Solution

Keep a fixed list of exactly the six known subtractive two character pairs (IV, IX, XL, XC, CD, CM) and their values. At every position, first check whether the next two characters exactly match one of these six special pairs; if so, add that pair's value and skip ahead two characters. Otherwise, add the single current symbol's value and move ahead one character.

### Step by step algorithm

- At each position, check the next two characters against the fixed list of six subtractive pairs.
- If they match one of the six pairs, add that pair's value and advance two positions.
- Otherwise, add the current single symbol's value and advance one position.

**python**

```python
def roman_to_int(s):
    pairs = {"IV": 4, "IX": 9, "XL": 40, "XC": 90, "CD": 400, "CM": 900}
    singles = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}
    total = 0
    i = 0
    while i < len(s):
        if s[i:i + 2] in pairs:                                  # check against the fixed list of 6 special pairs
            total += pairs[s[i:i + 2]]
            i += 2
        else:
            total += singles[s[i]]
            i += 1
    return total


if __name__ == "__main__":
    s = "MCMXCIV"
    print(roman_to_int(s))
```

**java**

```java
import java.util.*;

public class Main {
    int romanToInt(String s) {
        Map<String, Integer> pairs = new HashMap<>();
        pairs.put("IV", 4); pairs.put("IX", 9); pairs.put("XL", 40);
        pairs.put("XC", 90); pairs.put("CD", 400); pairs.put("CM", 900);
        Map<Character, Integer> singles = new HashMap<>();
        singles.put('I', 1); singles.put('V', 5); singles.put('X', 10);
        singles.put('L', 50); singles.put('C', 100); singles.put('D', 500); singles.put('M', 1000);
        int total = 0;
        int i = 0;
        while (i < s.length()) {
            if (i + 1 < s.length() && pairs.containsKey(s.substring(i, i + 2))) { // check against the 6 special pairs
                total += pairs.get(s.substring(i, i + 2));
                i += 2;
            } else {
                total += singles.get(s.charAt(i));
                i++;
            }
        }
        return total;
    }

    public static void main(String[] args) {
        String s = "MCMXCIV";
        Main solution = new Main();
        System.out.println(solution.romanToInt(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int romanToInt(string s) {
    unordered_map<string, int> pairs = {{"IV",4},{"IX",9},{"XL",40},{"XC",90},{"CD",400},{"CM",900}};
    unordered_map<char, int> singles = {{'I',1},{'V',5},{'X',10},{'L',50},{'C',100},{'D',500},{'M',1000}};
    int total = 0;
    int i = 0;
    while (i < (int)s.size()) {
        if (i + 1 < (int)s.size() && pairs.count(s.substr(i, 2))) {   // check against the 6 special pairs
            total += pairs[s.substr(i, 2)];
            i += 2;
        } else {
            total += singles[s[i]];
            i++;
        }
    }
    return total;
}

int main() {
    string s = "MCMXCIV";
    cout << romanToInt(s) << endl;
    return 0;
}
```

### Why the code is written this way

- The six subtractive pairs are checked first at every position, since they must be consumed as a unit of two characters, not one at a time.
- Falling through to the single symbol lookup handles every other position, where no special pairing applies.
- The position advances by either one or two characters depending on which branch is taken, ensuring every character is consumed exactly once overall.

---

## 7. Analyze the Brute Force

Every valid Roman numeral is built from either a single symbol or one of exactly six known subtractive pairs, so checking against this fixed list correctly handles every case.

> **Time and Space Complexity**
> 
> **Time:** O(n), since checking against 6 fixed pairs is constant work per position.  
> **Space:** O(1), for the two small fixed lookup tables.

**Limitation:** hardcoding exactly six special two character pairs is fragile and does not reveal the actual underlying rule (a smaller value symbol appearing before a larger one always means subtract), which generalizes more cleanly than a fixed list of exceptions.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is fragile: it treats subtraction as a property of six specific memorized symbol pairs, rather than a general comparison rule.  
>   
> What the underlying rule actually is: any symbol smaller than the one immediately following it is subtracted, and this is true regardless of which two specific symbols are involved.  
>   
> What reading right to left unlocks: scanning backward means the previously processed symbol is always exactly the comparison point needed, no lookahead or special pairing logic required.  
>   
> The core idea: compare each symbol, scanned right to left, against the largest value seen so far, subtracting when smaller and adding (while updating that largest value) otherwise.

Scan the string from right to left instead, keeping track of the largest symbol value seen so far (which is always the previous symbol, since scanning backward). For each new symbol, if its value is smaller than that running largest value, it must be a subtractive symbol, so subtract it; otherwise add it, and update the running largest value. This single uniform rule replaces the need for any hardcoded list of special pairs.

---

## 9. Optimized Solution

Scan right to left, comparing each symbol to the largest one seen so far.

### Dry run for s = "MCMXCIV"

| Symbol (right to left) | Value | Largest seen so far | Action | Running total |
|---|---|---|---|---|
| V | 5 | 0 (start) | add, update largest to 5 | 5 |
| I | 1 | 5 | smaller than largest, subtract | 4 |
| C | 100 | 5 | larger, add, update largest to 100 | 104 |
| X | 10 | 100 | smaller than largest, subtract | 94 |
| M | 1000 | 100 | larger, add, update largest to 1000 | 1094 |
| C | 100 | 1000 | smaller than largest, subtract | 994 |
| M | 1000 | 1000 | equal, add | 1994 |

![](../images/roman-to-integer/1784707999309-521374322.png)

*Optimized: scan right to left, subtracting whenever a symbol is smaller than the largest seen so far*

**python**

```python
def roman_to_int(s):
    values = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}
    total = 0
    largest_so_far = 0
    for ch in reversed(s):
        value = values[ch]
        if value < largest_so_far:
            total -= value                                       # this symbol comes before something larger
        else:
            total += value
            largest_so_far = value
    return total


if __name__ == "__main__":
    s = "MCMXCIV"
    print(roman_to_int(s))
```

**java**

```java
import java.util.*;

public class Main {
    int romanToInt(String s) {
        Map<Character, Integer> values = new HashMap<>();
        values.put('I', 1); values.put('V', 5); values.put('X', 10);
        values.put('L', 50); values.put('C', 100); values.put('D', 500); values.put('M', 1000);
        int total = 0;
        int largestSoFar = 0;
        for (int i = s.length() - 1; i >= 0; i--) {
            int value = values.get(s.charAt(i));
            if (value < largestSoFar) {
                total -= value;                                        // this symbol comes before something larger
            } else {
                total += value;
                largestSoFar = value;
            }
        }
        return total;
    }

    public static void main(String[] args) {
        String s = "MCMXCIV";
        Main solution = new Main();
        System.out.println(solution.romanToInt(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int romanToInt(string s) {
    unordered_map<char, int> values = {{'I',1},{'V',5},{'X',10},{'L',50},{'C',100},{'D',500},{'M',1000}};
    int total = 0;
    int largestSoFar = 0;
    for (int i = (int)s.size() - 1; i >= 0; i--) {
        int value = values[s[i]];
        if (value < largestSoFar) {
            total -= value;                                          // this symbol comes before something larger
        } else {
            total += value;
            largestSoFar = value;
        }
    }
    return total;
}

int main() {
    string s = "MCMXCIV";
    cout << romanToInt(s) << endl;
    return 0;
}
```

### Why This Works

This works because scanning right to left guarantees that, at the moment any symbol is examined, the running largest value is exactly the value of the symbol that follows it in the original string, so comparing against it correctly reproduces the "smaller before larger means subtract" rule for every position, without needing to look ahead.

| Case | What Happens | Result |
|---|---|---|
| The current symbol is smaller than the running largest value | Its value is subtracted from the total | A subtractive pair, of any two symbols, not just the six memorized ones, is correctly handled |
| The current symbol is at least as large as the running largest value | Its value is added, and it becomes the new largest value going forward | Every plain, non subtractive symbol correctly contributes its full value |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass through the string.  
> **Space:** O(1), a single fixed size lookup table of 7 symbol values.

---

## 10. Complexity Comparison

| Solution | Time | Space | Generalizes Cleanly | Interview Recommendation |
|---|---|---|---|---|
| Brute force (hardcoded 6 pairs) | O(n) | O(1) | No, relies on memorizing exactly six special cases | Correct, but fragile and easy to misremember. |
| Optimized (right to left comparison) | O(n) | O(1) | Yes, one uniform rule handles every case | The expected answer, cleaner and less error prone. |

---

## 11. Key Takeaways

Both approaches run in linear time, but the right to left comparison uniformly captures the actual rule behind Roman numeral subtraction, rather than memorizing six special case pairs, making it less error prone and easier to extend if the symbol set ever changed.

### Common Mistakes

- Scanning left to right while trying to look ahead for subtractive pairs, which is more error prone than the clean right to left comparison against a running largest value.
- Forgetting to update the running largest value after adding a symbol, which breaks the comparison for every symbol that follows.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single symbol string | Trivially returns that symbol's own value. |
| A string with no subtractive pairs at all, like "III" or "LVIII" | Every symbol is simply added. |

### Interview Tips

Explain the right to left insight clearly: reading backward means the previous symbol processed is always the correct comparison point for deciding whether the current symbol should add or subtract.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid hardcoding the six special pairs"**, think: scan right to left, comparing each symbol to the largest one seen so far.  
> If the interviewer says **"why does scanning backward help"**, think: the previously processed symbol is always exactly the correct comparison point for the current one.  
> If the interviewer says **"what about the reverse problem, integer to Roman"**, think: greedily subtract the largest possible symbol or pair value repeatedly, the mirror image of this problem.

### Interview Follow-up Questions

- Why does comparing each symbol to the largest value seen so far correctly capture the subtraction rule?
- How would you solve the reverse problem, converting an integer back into a Roman numeral?
- How would you validate whether a given string is even a well formed Roman numeral in the first place?
- Why is it safe to assume the input is always a valid Roman numeral in this problem, and what would break if it were not?
- How would this approach change if Roman numerals allowed more than one smaller symbol before a larger one, forming triple or longer subtractive sequences?

### Pattern Connections

- Next Permutation, whose right to left scan for the descending suffix is a similar instinct: reading backward exposes structure that a forward scan would need to look ahead for.
- Longest Common Prefix, whose single running candidate replaced a fixed set of pairwise comparisons, the same idea applied here to a running largest value replacing a fixed list of special pairs.
- Any problem involving positional rules based on comparing a value to its neighbor, where scanning in the direction that makes the neighbor already known (often right to left) simplifies the comparison.

> **Complexity Summary**
> 
> Brute force (hardcoded pairs): O(n) time, O(1) space. Optimized (right to left comparison): O(n) time, O(1) space, with a simpler and more general rule.

---

## 12. Final Summary

- **Pattern:** a right to left scan, comparing each symbol to the largest value seen so far, rather than a hardcoded list of subtractive pairs.
- **Core Idea:** a symbol smaller than the one that follows it always signals subtraction, and scanning right to left makes "the symbol that follows it" always immediately available as a running largest value.
- **Time:** O(n) for both approaches.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** Roman numeral subtraction is one general comparison rule, not six special cases to memorize.
- **Interview Difficulty:** both solutions are simple to code; explaining why the right to left version generalizes better is the detail that shows real understanding.
- **One line memory trick:** scan backward, subtract when smaller than the largest seen so far, add and update otherwise.

---

# Practice in the code editor

## Problem

Roman numerals are represented by seven different symbols: I, V, X, L, C, D and M.

Symbol values:
- I = 1
- V = 5
- X = 10
- L = 50
- C = 100
- D = 500
- M = 1000

For example, 2 is written as II in Roman numeral, just two ones added together. 12 is written as XII, which is simply X + II. The number 27 is written as XXVII, which is XX + V + II.

Roman numerals are usually written largest to smallest from left to right. However, the numeral for four is not IIII. Instead, the number four is written as IV. Because the one is before the five we subtract it making four. The same principle applies to the number nine, which is written as IX. There are six instances where subtraction is used:
- I can be placed before V (5) and X (10) to make 4 and 9.
- X can be placed before L (50) and C (100) to make 40 and 90.
- C can be placed before D (500) and M (1000) to make 400 and 900.

Given a roman numeral, convert it to an integer. A simple rule covers all cases: add the value of each symbol, except subtract it when it is smaller than the symbol right after it.

Input format: a single line containing the Roman numeral s.

Output format: print the integer value of s.

## Examples

**Example 1**

```
Input:  s = "III"
Output: 3
```

III = 1 + 1 + 1 = 3.
**Example 2**

```
Input:  s = "LVIII"
Output: 58
```

L = 50, V = 5, III = 3, so the total is 58.
**Example 3**

```
Input:  s = "MCMXCIV"
Output: 1994
```

M = 1000, CM = 900, XC = 90 and IV = 4, so the total is 1994.

## Constraints

- `1 <= s.length <= 15`
- `s contains only the characters ('I', 'V', 'X', 'L', 'C', 'D', 'M')`
- `It is guaranteed that s is a valid roman numeral in the range [1, 3999]`

## Hints

<details><summary>Hint 1</summary>

Every symbol has a fixed value; the only tricky part is knowing when a symbol should be subtracted instead of added.

</details>

<details><summary>Hint 2</summary>

Scanning from right to left makes the subtractive rule easy to detect: a symbol should be subtracted exactly when it is smaller than the symbol immediately to its right.

</details>

<details><summary>Hint 3</summary>

Keep a running total and the value of the previously processed symbol (the one to the current symbol's right); compare each new symbol against it to decide whether to add or subtract.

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
    // Print the integer value of the Roman numeral s.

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
        // Print the integer value of the Roman numeral s.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the integer value of the Roman numeral s.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the integer value of the Roman numeral s.

```

## Sample test cases

**Test 1**

Input:

```
III
```

Expected output:

```
3
```
**Test 2**

Input:

```
LVIII
```

Expected output:

```
58
```
**Test 3**

Input:

```
MCMXCIV
```

Expected output:

```
1994
```

