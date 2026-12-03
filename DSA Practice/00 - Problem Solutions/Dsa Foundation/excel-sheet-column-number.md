# Excel Sheet Column Number

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, strings · Category: Dsa Foundation

> Brute force to optimized: recomputing each base-26 power from scratch versus folding letters in left to right with a running shift-and-add.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/excel-sheet-column-number  
Code editor: https://algorithmxlr8.io/solve-dsa/excel-sheet-column-number

## 1. Problem Statement

**Problem Summary:** Given a string columnTitle representing an Excel style column heading, where A is 1, B is 2, and so on up to Z being 26, then AA, AB, and onward, return the corresponding column number.

![](../images/excel-sheet-column-number/1784794362120-577179435.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given a base-26 style column title with A worth 1 through Z worth 26, convert it to the equivalent column number. |
| Input | columnTitle, a string of uppercase English letters. |
| Output | A single integer, the column number the title represents. |
| Constraints | 1 <= columnTitle.length <= 7, columnTitle consists only of uppercase English letters, the result fits in a signed 32 bit integer. |
| Requirements | This is a pure computation with a single numeric answer, there is no array to mutate and no output ordering beyond the one returned number. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Positional number system evaluation, reading digits left to right and folding each one in with a shift-and-add step, applied to a base 26 system that happens to have no zero digit. |
| Difficulty | Intermediate |
| Tags | Math, Strings |
| Interview Focus | Recognizing this as an ordinary base conversion, and specifically identifying the one wrinkle that makes it different from base 10, there is no digit worth zero. |

---

## 3. Understand the Problem

Given a string **columnTitle** representing an Excel style column heading, where A is 1, B is 2, and so on up to Z being 26, then AA, AB, and onward, return the corresponding column number.

> **Analogy: A Number System With No Zero**
> 
> This is an ordinary base 26 number system, almost identical to how digits combine in base 10, except there is no digit worth zero, the smallest digit, A, is already worth 1. That single difference is exactly what causes the sequence to go Z, then AA, rather than needing a placeholder the way base 10 rolls from 9 to 10.

![](../images/excel-sheet-column-number/1784648173561-449861357.png)

*Each letter has a value from 1 to 26, weighted by its position like a base 26 number*

---

## 4. Understand with Examples

### Example: columnTitle = "A"

| Step | Result |
|---|---|
| A is worth | 1 |

### Example: columnTitle = "AB"

| Position | Letter | Value | Weight |
|---|---|---|---|
| Leftmost | A | 1 | 26^1 = 26 |
| Rightmost | B | 2 | 26^0 = 1 |

1 times 26, plus 2 times 1, gives **28**.

### Example: columnTitle = "ZY"

| Position | Letter | Value | Weight |
|---|---|---|---|
| Leftmost | Z | 26 | 26^1 = 26 |
| Rightmost | Y | 25 | 26^0 = 1 |

26 times 26, plus 25 times 1, gives **701**.

---

## 5. How Should We Think?

This looks like a brand new kind of math problem, but it is worth checking how closely it matches the shift-and-rebuild idea already used for peeling and reconstructing digits in Reverse Integer.

> 💡 **How Should We Think?**
> 
> Observation 1: Computing 26 raised to a position's power from scratch every single time repeats an enormous amount of multiplication that was already implicit in the calculation for the position right before it.  
>   
> Observation 2: Reading the title from left to right instead of right to left changes the shape of the problem entirely, each new letter can be folded directly into a running result by multiplying the existing result by 26, then adding the new letter's value, the exact same shift-and-add idea used to read an ordinary base 10 number, or to rebuild a value one digit at a time as in Reverse Integer.  
>   
> Observation 3: Testing this against "AB" confirms it, reading A first gives a running result of 1, then folding in B gives 1 times 26 plus 2, which is 28, matching the position-weighted calculation directly.  
>   
> Observation 4: The one genuine wrinkle this number system has that base 10 does not is that there is no digit worth zero, A is already worth 1, which is exactly why the sequence rolls from Z straight into AA, instead of needing a placeholder the way base 10 rolls from 9 into 10.

Naming this explicitly as a base conversion, with a shift-and-add left to right scan and one missing zero digit, turns an unfamiliar Excel quirk into a direct application of a technique already understood.

---

## 6. Brute Force Solution

Read the title from right to left. For every position, compute how much that position is worth, 26 raised to the power of its distance from the rightmost character, by multiplying 26 by itself that many times from scratch, then multiply by the letter's own value and add it to a running total.

### Step by step algorithm

- Loop over every position i, counting from the rightmost character of the title, starting at 0.
- Find the value of the letter at that position, A is 1, B is 2, and so on.
- Compute 26 raised to the power of i by multiplying 26 by itself i times.
- Multiply the letter's value by that power, and add it to a running total.

![](../images/excel-sheet-column-number/1784648175675-857445810.png)

*Brute force flow: recompute the base 26 power from scratch for every position*

**python**

```python
def title_to_number(column_title):
    n = len(column_title)
    total = 0
    for i in range(n):                            # i counts positions from the right, starting at 0
        letter_value = ord(column_title[n - 1 - i]) - ord('A') + 1
        power = 1
        for _ in range(i):
            power *= 26                              # recompute 26 to the power of i from scratch
        total += letter_value * power
    return total


if __name__ == "__main__":
    column_title = "ZY"
    print(title_to_number(column_title))
```

**java**

```java
import java.util.*;

public class Main {
    int titleToNumber(String columnTitle) {
        int n = columnTitle.length();
        long total = 0;
        for (int i = 0; i < n; i++) {                    // i counts positions from the right, starting at 0
            int letterValue = columnTitle.charAt(n - 1 - i) - 'A' + 1;
            long power = 1;
            for (int k = 0; k < i; k++) {
                power *= 26;                                // recompute 26 to the power of i from scratch
            }
            total += letterValue * power;
        }
        return (int) total;
    }

    public static void main(String[] args) {
        String columnTitle = "ZY";
        Main solution = new Main();
        System.out.println(solution.titleToNumber(columnTitle));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int titleToNumber(string columnTitle) {
    int n = columnTitle.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {                     // i counts positions from the right, starting at 0
        int letterValue = columnTitle[n - 1 - i] - 'A' + 1;
        long long power = 1;
        for (int k = 0; k < i; k++) {
            power *= 26;                                 // recompute 26 to the power of i from scratch
        }
        total += letterValue * power;
    }
    return (int) total;
}

int main() {
    string columnTitle = "ZY";
    cout << titleToNumber(columnTitle) << endl;
    return 0;
}
```

### Why the code is written this way

- The outer loop counts positions from the right, starting at 0, so that the exponent i directly matches how many places in from the right that position is.
- A fresh inner loop recomputes 26 to the power of i from nothing for every single position, with no memory of the power computed for the position right before it.
- Each letter's contribution, its value times its positional weight, is added independently into the running total, mirroring the definition of a positional number system directly.

---

## 7. Analyze the Brute Force

This is correct, since every letter is weighted by exactly the right power of 26 for its position, and all the weighted values are summed together.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since computing 26 to the power of i from scratch takes O(i) time, and this is repeated for every one of the n positions.  
> **Space:** O(1) extra space.

**Limitation:** recomputing each power of 26 from nothing, every single time, repeats a huge amount of multiplication that was already implicitly done for the previous position. Reading the title from the other direction, left to right, lets each new letter be folded directly into a running result using just one multiplication and one addition, without ever computing a power explicitly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recomputing each power works but is wasteful: 26 to the power of i is built completely from scratch for every position, even though the power for position i is just 26 times the power for position i minus 1.  
>   
> What is the actual relationship between reading direction and the calculation: reading right to left forces you to know how far a digit is from the end before you can weight it, but reading left to right lets each digit be folded in immediately, since its correct weight is simply "everything read so far, shifted over by one base position".  
>   
> Can this shift-and-add idea be reused from elsewhere: yes, it is exactly the same technique used to rebuild a number one digit at a time in Reverse Integer, just applied left to right here instead of digit by digit from a peeled value.  
>   
> Does the missing zero digit change anything about this technique: no, since A is worth 1, adding the letter's value directly after shifting still produces the correct positional value, the technique itself does not depend on whether the smallest digit is 0 or 1.  
>   
> The core idea: read the title left to right, and for every letter, multiply the running result by 26 and add the letter's value directly.

Read the title from left to right instead. Keep a running result, and for every new letter, first shift the existing result one place to the left in base 26, by multiplying it by 26, then add the new letter's value directly. This is the same idea used to read an ordinary base 10 number left to right, one digit at a time.

---

## 9. Optimized Solution

Read the title left to right, shifting the running result by the base and adding each new letter directly.

### Dry run for columnTitle = "ZY"

| Letter read | Result before | Computation | Result after | Why |
|---|---|---|---|---|
| Z | 0 | 0 times 26, plus 26 | 26 | The first letter simply becomes the initial result, since shifting 0 by any amount is still 0. |
| Y | 26 | 26 times 26, plus 25 | 701 | The existing result is shifted one place over in base 26, then the new letter's value is folded in directly. |

![](../images/excel-sheet-column-number/1784648177352-889747893.png)

*Optimized flow: shift the result left in base 26 and add each new letter directly*

**python**

```python
def title_to_number(column_title):
    result = 0
    for ch in column_title:                       # read the title from left to right
        letter_value = ord(ch) - ord('A') + 1
        result = result * 26 + letter_value          # shift left in base 26, add this letter directly
    return result


if __name__ == "__main__":
    column_title = "ZY"
    print(title_to_number(column_title))
```

**java**

```java
import java.util.*;

public class Main {
    int titleToNumber(String columnTitle) {
        int result = 0;
        for (char ch : columnTitle.toCharArray()) {       // read the title from left to right
            int letterValue = ch - 'A' + 1;
            result = result * 26 + letterValue;              // shift left in base 26, add this letter directly
        }
        return result;
    }

    public static void main(String[] args) {
        String columnTitle = "ZY";
        Main solution = new Main();
        System.out.println(solution.titleToNumber(columnTitle));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int titleToNumber(string columnTitle) {
    int result = 0;
    for (char ch : columnTitle) {                       // read the title from left to right
        int letterValue = ch - 'A' + 1;
        result = result * 26 + letterValue;                // shift left in base 26, add this letter directly
    }
    return result;
}

int main() {
    string columnTitle = "ZY";
    cout << titleToNumber(columnTitle) << endl;
    return 0;
}
```

### Why This Works

This works because a positional number is defined exactly this way, each digit already read so far represents a value that becomes one base position more significant the moment a new digit is appended, which is precisely what multiplying by 26 accomplishes; adding the new letter's value directly then places it correctly as the new least significant position. Since this reproduces the exact same weighted sum as the brute force definition, just computed incrementally, the two approaches always agree.

| Case | What Happens | Result |
|---|---|---|
| The very first letter is read | The running result, starting at 0, is shifted, which changes nothing, then the letter's value is added | The result correctly becomes just that first letter's value |
| Every subsequent letter is read | The running result is shifted one base position over, then the new letter's value is added | The result correctly reflects every letter read so far, weighted exactly as the positional definition requires |

> **Time and Space Complexity**
> 
> **Time:** O(n), a genuine complexity class improvement, every letter is folded in with a single multiplication and addition.  
> **Space:** O(1) extra space, this is the real floor for this problem, since every letter must still be read at least once.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recompute each power of 26 from scratch) | O(n squared) | O(1) extra | Not applicable, a single numeric answer with no ordering requirement | Correct, but repeats a huge amount of multiplication already implicit in earlier positions. |
| Optimized (shift left in base 26, add each letter) | O(n) | O(1) extra | Not applicable, a single numeric answer with no ordering requirement | The clear best answer, folds every letter in with one multiply and one add. |

---

## 11. Key Takeaways

This is the classic pattern for evaluating any positional number system left to right, shift the running result by the base, then add the next digit, avoiding ever computing a power of the base explicitly. The exact same idea works for base 10, base 2, or, as here, a base 26 system that happens to have no zero digit.

### Common Mistakes

- Forgetting that A is worth 1, not 0, which is what makes this different from an ordinary base 26 positional system.
- Recomputing a power of 26 from scratch for every position instead of folding letters in from left to right.
- Mixing up which end of the string is the most significant position.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single letter title, like "Z" | Simply that letter's own value, 26. |
| A title made entirely of Z characters, like "ZZ" | Represents the largest possible value for that length. |

### Interview Tips

Naming this out loud as a base conversion problem, and explicitly noting that it lacks a zero digit compared to an ordinary positional system, shows a clear understanding of exactly why Excel columns count the way they do, past Z straight into AA.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid computing powers explicitly"**, think: read left to right, shift the running result by the base, add the new digit directly.  
> If the interviewer says **"how is this different from an ordinary base conversion"**, think: this base has no digit worth zero, A already equals 1.  
> If the interviewer says **"can you reverse this, converting a number back to a title"**, think: repeatedly take the value modulo 26, adjusting for the missing zero digit, then divide, similar in spirit to Reverse Integer's digit peeling.

### Interview Follow-up Questions

- Why does reading left to right allow a positional number to be evaluated without ever computing an explicit power of the base?
- How would you write the reverse function, Excel Sheet Column Title, converting a number back into its column title?
- How does the missing zero digit specifically complicate converting a number back into a title, compared to converting a title into a number?
- Can you generalize this shift-and-add evaluation to an arbitrary base and an arbitrary set of digit values?
- How would you validate that a given string is a syntactically valid Excel column title before converting it?

### Pattern Connections

- Reverse Integer, whose result times 10 plus digit shift-and-add step is exactly the same technique used here with a different base.
- String to Integer (atoi), which also folds digits into a running result left to right, though for base 10 rather than base 26.
- Any positional number system conversion, binary, hexadecimal, or otherwise, which reduces to the same shift-by-the-base, add-the-digit loop.
- Excel Sheet Column Title, the natural reverse of this problem, which requires handling the missing zero digit in the opposite direction.

> **Complexity Summary**
> 
> The brute force approach recomputes each power of 26 from scratch, giving O(n squared) time and O(1) space. The left to right accumulation approach folds in each letter with a single multiply and add, giving O(n) time, a genuine complexity class improvement, with the same O(1) space.

---

## 12. Final Summary

- **Pattern:** positional number system evaluation, reading digits left to right and folding each one in with a shift-and-add step, applied to a base 26 system that happens to have no zero digit.
- **Core Idea:** read the title left to right, and for every letter, multiply the running result by 26 and add the letter's value directly, the same shift-and-add idea used to rebuild a number in Reverse Integer, just applied in a different base and a different reading direction.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(1) extra for both versions.
- **Most Important Observation:** reading a positional number left to right lets every digit be folded in immediately with a shift and an add, with no need to ever compute an explicit power of the base.
- **Interview Difficulty:** easy to write the brute force version; recognizing this as an ordinary base conversion with one missing digit is what shows real understanding.
- **One line memory trick:** result equals result times 26 plus the letter's value, read left to right, no zero digit.

---

# Practice in the code editor

## Problem

Given a string columnTitle that represents the column title as appears in an Excel sheet, return its corresponding column number.

For example:
- A -> 1
- B -> 2
- C -> 3
- ...
- Z -> 26
- AA -> 27
- AB -> 28
- ...

The title works like a base 26 number whose digits are the letters A = 1 through Z = 26, with no digit for zero. Reading from left to right, each new letter multiplies the value so far by 26 and adds the letter's value.

Input format: a single line with the string columnTitle.

Output format: print a single integer, the column number.

## Examples

**Example 1**

```
Input:  columnTitle = "A"
Output: 1
```

A is the first column.
**Example 2**

```
Input:  columnTitle = "AB"
Output: 28
```

A is 1 and B is 2, so AB = 1 * 26 + 2 = 28.
**Example 3**

```
Input:  columnTitle = "ZY"
Output: 701
```

Z is 26 and Y is 25, so ZY = 26 * 26 + 25 = 701.

## Constraints

- `1 <= columnTitle.length <= 7`
- `columnTitle consists only of uppercase English letters`
- `columnTitle is in the range ["A", "FXSHRXW"]`

## Hints

<details><summary>Hint 1</summary>

This is a base-26 number system, but unlike ordinary base conversions, there is no digit representing zero; A always means 1 in whatever place it appears, not 0.

</details>

<details><summary>Hint 2</summary>

Process the string from left to right, and at each character, multiply the running total by 26 before adding that character's value.

</details>

<details><summary>Hint 3</summary>

A character's value is its position in the alphabet, A = 1 through Z = 26, found by subtracting the character code of 'A' minus 1 (or 64) from its own character code.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string columnTitle;
    cin >> columnTitle;

    // Write your solution here.
    // Print the column number that columnTitle corresponds to (A = 1, B = 2,
    // ..., Z = 26, AA = 27, ...).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String columnTitle = sc.next();

        // Write your solution here.
        // Print the column number that columnTitle corresponds to (A = 1, B = 2,
        // ..., Z = 26, AA = 27, ...).
    }
}

```

**python**

```python
def main():
    column_title = input().strip()

    # Write your solution here.
    # Print the column number that column_title corresponds to (A = 1, B = 2,
    # ..., Z = 26, AA = 27, ...).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const columnTitle = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the column number that columnTitle corresponds to (A = 1, B = 2,
// ..., Z = 26, AA = 27, ...).

```

## Sample test cases

**Test 1**

Input:

```
A
```

Expected output:

```
1
```
**Test 2**

Input:

```
AB
```

Expected output:

```
28
```
**Test 3**

Input:

```
ZY
```

Expected output:

```
701
```

