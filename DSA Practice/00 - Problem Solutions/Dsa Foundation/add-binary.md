# Add Binary

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: strings, math · Category: Dsa Foundation

> Brute force to optimized: integer conversion versus digit-by-digit addition with a running carry, safe for input of any length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/add-binary  
Code editor: https://algorithmxlr8.io/solve-dsa/add-binary

## 1. Problem Statement

**Problem Summary:** Given two binary strings a and b, return their sum, also as a binary string.

![](../images/add-binary/1784794659787-790108717.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given two binary strings a and b, compute their sum and return it as a binary string. |
| Input | a and b, each a non empty string of the characters 0 and 1. |
| Output | A single binary string, the sum of a and b. |
| Constraints | 1 <= a.length, b.length <= 10000, both strings contain only 0 and 1, and have no unnecessary leading zeroes except the string "0" itself. |
| Requirements | This is a pure computation with a single string output, there is no array to mutate; the input lengths are large enough that the approach must not silently depend on a native integer type being wide enough. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Digit by digit addition with a running carry, processed from the least significant end, the same technique used whenever numbers are represented as strings or linked lists instead of native integers. |
| Difficulty | Intermediate |
| Tags | Strings, Math |
| Interview Focus | Recognizing that converting to a native integer silently assumes the language can hold a number as large as the input represents, and that the general purpose fix is digit by digit addition with a carry. |

---

## 3. Understand the Problem

Given two binary strings **a** and **b**, return their sum, also as a binary string.

> **Analogy: Grade School Addition, Just With Two Digits Instead of Ten**
> 
> This is exactly the column by column addition learned in school, lining up two numbers by their rightmost digit and carrying into the next column whenever a column adds up to more than the base allows. The only difference here is that each column can only hold a 0 or a 1, so anything of value 2 or more immediately carries over.

![](../images/add-binary/1784656901466-224422011.png)

*Add two binary strings column by column, carrying between columns*

---

## 4. Understand with Examples

### Example: a = "11", b = "1"

| Step | Result |
|---|---|
| 11 in decimal is 3, 1 in decimal is 1 | 3 + 1 = 4 |
| 4 written in binary | 100 |

### Example: a = "1010", b = "1011"

| Step | Result |
|---|---|
| 1010 in decimal is 10, 1011 in decimal is 11 | 10 + 11 = 21 |
| 21 written in binary | 10101 |

### Edge case: a = "0", b = "0"

Both inputs are zero, so the sum is simply **"0"**.

---

## 5. How Should We Think?

Converting both strings to a number and adding them feels like the obvious approach, so it is worth checking exactly what that approach is quietly assuming.

> 💡 **How Should We Think?**
> 
> Observation 1: Converting each binary string to an integer, adding, and converting back gives the right answer, but only as long as the language's integer type is wide enough to hold the full value both inputs represent.  
>   
> Observation 2: Since the input strings can be up to 10000 characters long, the numeric value they represent can be astronomically larger than any native fixed width integer type could ever hold, so this assumption quietly fails for large enough input.  
>   
> Observation 3: Grade school column addition never actually needs the full numeric value at once, it only ever needs the two digits in the current column plus whatever carried in from the column before it.  
>   
> Observation 4: Applying that same column by column process directly to the two strings, from their rightmost characters inward, with an explicit carry variable, reproduces the correct sum without ever assuming any fixed width integer type is large enough.

That observation, that a native integer conversion silently assumes a size limit the problem does not actually guarantee, is exactly why this problem is normally asked as a digit by digit addition exercise, not an integer conversion exercise.

---

## 6. Brute Force Solution

Convert each binary string into an ordinary integer, add the two integers together using normal arithmetic, then convert that sum back into a binary string.

### Step by step algorithm

- Parse the first binary string into an integer.
- Parse the second binary string into an integer.
- Add the two integers together.
- Convert the resulting sum back into its binary string representation.

![](../images/add-binary/1784656903614-392873866.png)

*Brute force flow: convert both strings to integers, add, then convert back*

**python**

```python
def add_binary(a, b):
    x = int(a, 2)                              # convert the first binary string to an integer
    y = int(b, 2)                               # convert the second binary string to an integer
    return bin(x + y)[2:]                       # add them, then strip the leading "0b" marker


if __name__ == "__main__":
    a, b = "11", "1"
    print(add_binary(a, b))
```

**java**

```java
import java.util.*;

public class Main {
    String addBinary(String a, String b) {
        long x = Long.parseLong(a, 2);                 // convert the first binary string to an integer
        long y = Long.parseLong(b, 2);                 // convert the second binary string to an integer
        return Long.toBinaryString(x + y);              // add them, then format the sum back as binary
    }

    public static void main(String[] args) {
        String a = "11", b = "1";
        Main solution = new Main();
        System.out.println(solution.addBinary(a, b));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string addBinary(string a, string b) {
    long long x = stoll(a, nullptr, 2);             // convert the first binary string to an integer
    long long y = stoll(b, nullptr, 2);             // convert the second binary string to an integer
    long long sum = x + y;
    if (sum == 0) return "0";
    string result;
    while (sum > 0) {
        result += (char) ('0' + (sum % 2));            // peel off one binary digit at a time
        sum /= 2;
    }
    reverse(result.begin(), result.end());
    return result;
}

int main() {
    string a = "11", b = "1";
    cout << addBinary(a, b) << endl;
    return 0;
}
```

### Why the code is written this way

- Both strings are parsed using a built in base-2 parser, letting the language handle the digit weighting instead of writing that conversion by hand.
- The addition itself is a single native operation, relying entirely on the language's own integer arithmetic to produce the correct sum.
- Converting the sum back to a binary string reuses another built in formatter, keeping this version as short as possible, at the cost of depending on the integer type underneath it.

---

## 7. Analyze the Brute Force

This is correct, since converting to an integer, adding, and converting back preserves the exact numeric value throughout.

> **Time and Space Complexity**
> 
> **Time:** O(n), where n is the length of the longer string, for the two conversions and the final formatting.  
> **Space:** O(n), for the resulting string.

**Limitation:** this approach quietly depends on the language being able to hold a number as large as the input represents. Binary addition problems like this one are commonly used to test whether digit by digit addition can be done directly on the strings, the same way addition is done by hand, without ever needing to hold the full numeric value in a single variable.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the integer conversion version works for small inputs but is not truly general: it depends entirely on the language's integer type being wide enough, an assumption that silently breaks once the input strings get long enough.  
>   
> What grade school column addition actually needs at each step: just the two current digits and the carry from the previous column, never the full accumulated value.  
>   
> Can that column by column process be applied directly to the two strings: yes, starting from the rightmost character of each and moving inward, exactly mirrors how addition is done by hand.  
>   
> What happens once one string runs out of digits: the carry, and any remaining digits from the longer string, keep being processed exactly as before, simply treating the exhausted string as contributing 0 from then on.  
>   
> The core idea: walk both strings from right to left, adding the current digits plus the carry, keeping the last bit of that sum as the output digit and the rest as the new carry, continuing until both strings and the carry are exhausted.

Walk both strings from their last character toward the first, adding the two digits at the current position along with any carry from the previous column. The last bit of that sum is the digit for this column, and the rest carries into the next one. Continue until both strings, and any final carry, are exhausted.

---

## 9. Optimized Solution

Add the two binary strings column by column from the right, tracking a running carry, and continue until both strings and the carry are fully exhausted.

### Dry run for a = "11", b = "1"

| Step | Digit from a | Digit from b | Carry in | Total | Digit placed | Carry out |
|---|---|---|---|---|---|---|
| 1 | '1' | '1' | 0 | 2 | 0 | 1 |
| 2 | '1' | (none) | 1 | 2 | 0 | 1 |
| 3 | (none) | (none) | 1 | 1 | 1 | 0 |

Reading the placed digits from last to first gives **"100"**.

![](../images/add-binary/1784656905419-674206608.png)

*Optimized flow: add digit by digit from the right, carrying into the next column*

**python**

```python
def add_binary(a, b):
    i, j = len(a) - 1, len(b) - 1              # start at the last digit of each string
    carry = 0
    result = []
    while i >= 0 or j >= 0 or carry:
        total = carry
        if i >= 0:
            total += int(a[i])                     # add this digit from a, if any remain
            i -= 1
        if j >= 0:
            total += int(b[j])                     # add this digit from b, if any remain
            j -= 1
        result.append(str(total % 2))             # the digit that belongs in this column
        carry = total // 2                         # whatever carries into the next column
    return "".join(reversed(result))


if __name__ == "__main__":
    a, b = "11", "1"
    print(add_binary(a, b))
```

**java**

```java
import java.util.*;

public class Main {
    String addBinary(String a, String b) {
        int i = a.length() - 1, j = b.length() - 1;    // start at the last digit of each string
        int carry = 0;
        StringBuilder result = new StringBuilder();
        while (i >= 0 || j >= 0 || carry != 0) {
            int total = carry;
            if (i >= 0) {
                total += a.charAt(i) - '0';                // add this digit from a, if any remain
                i--;
            }
            if (j >= 0) {
                total += b.charAt(j) - '0';                 // add this digit from b, if any remain
                j--;
            }
            result.append(total % 2);                     // the digit that belongs in this column
            carry = total / 2;                             // whatever carries into the next column
        }
        return result.reverse().toString();
    }

    public static void main(String[] args) {
        String a = "11", b = "1";
        Main solution = new Main();
        System.out.println(solution.addBinary(a, b));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string addBinary(string a, string b) {
    int i = a.size() - 1, j = b.size() - 1;         // start at the last digit of each string
    int carry = 0;
    string result;
    while (i >= 0 || j >= 0 || carry) {
        int total = carry;
        if (i >= 0) {
            total += a[i] - '0';                        // add this digit from a, if any remain
            i--;
        }
        if (j >= 0) {
            total += b[j] - '0';                          // add this digit from b, if any remain
            j--;
        }
        result += (char) ('0' + total % 2);              // the digit that belongs in this column
        carry = total / 2;                                // whatever carries into the next column
    }
    reverse(result.begin(), result.end());
    return result;
}

int main() {
    string a = "11", b = "1";
    cout << addBinary(a, b) << endl;
    return 0;
}
```

### Why This Works

This works because binary addition, like any positional addition, is entirely defined by adding two digits plus an incoming carry at each column, producing an outgoing digit and a new carry, exactly the loop implemented here. Once one string is exhausted, its contribution to every remaining column is simply 0, which the loop reflects naturally by only adding a digit from a string that still has characters left; the loop only stops once both strings AND the carry are simultaneously exhausted, correctly capturing a final leftover carry as one more leading digit.

| Case | What Happens | Result |
|---|---|---|
| Both strings still have digits remaining at the current column | Both digits and the carry are added together | The correct total for this column is computed, split into a placed digit and a new carry |
| One string has been fully consumed, the other still has digits | Only the remaining string, plus the carry, contributes to the total | The longer string's remaining digits are correctly carried through unchanged, adjusted only by any active carry |
| Both strings are fully consumed, but a carry of 1 remains | The loop continues for exactly one more iteration since carry is truthy | That final carry becomes one more, most significant, digit in the result |

> **Time and Space Complexity**
> 
> **Time:** O(n), the same order as the brute force, where n is the length of the longer string.  
> **Space:** O(n), for the result string, this is the real floor for this problem, since a result of that length must always be produced, but no big integer conversion is ever needed, so it stays safe no matter how long the input strings are.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (convert to integer, add, convert back) | O(n) | O(n), for the resulting string | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | Works for small inputs, but silently depends on the language's integer type being wide enough. |
| Optimized (digit by digit addition with a carry) | O(n) | O(n), for the resulting string | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | The correct general answer, stays safe regardless of how long the input strings are. |

---

## 11. Key Takeaways

This is the classic digit by digit addition pattern, the same idea used whenever numbers are represented as strings or linked lists rather than native integers, since it never assumes the full value can fit in a single variable. Track a running carry, process from the least significant end, and stop once both inputs and the carry are exhausted.

### Common Mistakes

- Forgetting to keep processing after one string runs out of digits, the carry and the remaining string still need to be handled.
- Forgetting a final carry that is left over after both strings are fully consumed.
- Building the result in the wrong order and forgetting to reverse it at the end.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Both inputs are "0" | The result is "0". |
| The two strings have very different lengths | The shorter one runs out first while the longer one keeps contributing digits. |

### Interview Tips

Explicitly mentioning that converting to a native integer is unsafe for arbitrarily long input strings, and that the expected approach processes digit by digit with a carry, shows an understanding of exactly why this problem is usually asked in the first place.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if the input is too large for a native integer"**, think: process digit by digit with a running carry, exactly like grade school column addition.  
> If the interviewer says **"what happens when the strings have different lengths"**, think: keep going once a string is exhausted, treating its missing digits as 0, until the carry runs out too.  
> If the interviewer says **"can you avoid reversing the result at the end"**, think: prepend each digit instead of appending it, at the cost of a less efficient string operation in some languages.

### Interview Follow-up Questions

- Why does converting to a native integer silently fail for large enough binary strings, and how would you demonstrate that failure?
- How would you adapt this same digit by digit carry technique to add two numbers represented as linked lists instead of strings?
- Can you extend this approach to add two numbers in an arbitrary base, not just base 2?
- How would you modify this to also support binary subtraction, including a possible borrow instead of a carry?
- How would this approach change if the two input strings could also contain leading or trailing whitespace?

### Pattern Connections

- Multiply Strings, which reuses this exact same never-assume-a-native-integer-is-wide-enough philosophy for a harder operation, multiplication instead of addition.
- Add Two Numbers, the linked list version of this same digit by digit carry technique, where digits arrive one node at a time instead of one string character at a time.
- Any problem representing a number as a string or list specifically to avoid a native integer's size limit, where digit by digit processing with a carry is almost always the intended technique.
- Reverse Integer and String to Integer (atoi), which share the general theme of native integer types having limits that a careful solution must respect rather than assume away.

> **Complexity Summary**
> 
> Both approaches run in O(n) time, where n is the length of the longer string. The integer conversion approach uses O(n) space but depends on the language supporting numbers as large as the input represents. The digit by digit approach also uses O(n) space, the real floor for this problem, and stays safe for input of any length.

---

## 12. Final Summary

- **Pattern:** digit by digit addition with a running carry, processed from the least significant end, the same technique used whenever numbers are represented as strings or linked lists instead of native integers.
- **Core Idea:** grade school column addition never needs the full numeric value at once, only the current digits and the incoming carry, so walking both strings from right to left with an explicit carry variable reproduces the correct sum regardless of input length.
- **Time:** O(n) for both the brute force and the optimized version, where n is the length of the longer string.
- **Space:** O(n) for both versions, to hold the resulting string.
- **Most Important Observation:** converting to a native integer silently assumes a size limit the problem may not actually guarantee; digit by digit processing with a carry makes no such assumption.
- **Interview Difficulty:** easy to write the integer conversion version; recognizing and explaining why it is not truly general is what shows real understanding.
- **One line memory trick:** add right to left, digit plus digit plus carry, keep the last bit, carry the rest.

---

# Practice in the code editor

## Problem

Given two binary strings a and b, return their sum as a binary string.

Each string represents a non-negative integer written in base 2 with the most significant bit first. The strings can be up to 10^4 characters long, so the numbers can be far larger than any built-in integer type. Add them column by column from the right end, exactly like adding decimal numbers by hand: a column whose bits (plus the incoming carry) sum to 2 or 3 writes 0 or 1 and carries 1 into the next column. If a carry is left after the leftmost column, it becomes a new leading 1.

The two strings may have different lengths. The result must not contain leading zeros, except for the number zero itself, which is written as "0".

Input format: the first line contains the string a and the second line contains the string b.

Output format: print the binary sum of a and b on a single line.

## Examples

**Example 1**

```
Input:  a = "11", b = "1"
Output: "100"
```

11 in binary is 3 and 1 is 1. 3 + 1 = 4, which is 100 in binary.
**Example 2**

```
Input:  a = "1010", b = "1011"
Output: "10101"
```

1010 is 10 and 1011 is 11. 10 + 11 = 21, which is 10101 in binary.
**Example 3**

```
Input:  a = "1111", b = "1111"
Output: "11110"
```

1111 is 15, and 15 + 15 = 30, which is 11110 in binary. The final carry adds a fifth digit.

## Constraints

- `1 <= a.length, b.length <= 10^4`
- `a and b consist only of '0' or '1' characters`
- `Each string does not contain leading zeros except for the zero itself`

## Hints

<details><summary>Hint 1</summary>

Add the two binary strings the same way you would add two decimal numbers by hand: right to left, one digit at a time, tracking a carry.

</details>

<details><summary>Hint 2</summary>

At each position, sum the corresponding bit from each string (treating a missing bit, once one string runs out, as 0) plus the current carry.

</details>

<details><summary>Hint 3</summary>

The current position's result digit is that sum modulo 2, and the new carry is that sum divided by 2 (integer division). Don't forget to prepend one more digit if a carry remains after both strings are exhausted.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string a, b;
    cin >> a >> b;

    // Write your solution here.
    // Print the binary sum of a and b as a binary string.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String a = sc.next();
        String b = sc.next();

        // Write your solution here.
        // Print the binary sum of a and b as a binary string.
    }
}

```

**python**

```python
def main():
    a = input().strip()
    b = input().strip()

    # Write your solution here.
    # Print the binary sum of a and b as a binary string.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const a = data[0];
const b = data[1];

// Write your solution here.
// Print the binary sum of a and b as a binary string.

```

## Sample test cases

**Test 1**

Input:

```
11
1
```

Expected output:

```
100
```
**Test 2**

Input:

```
1010
1011
```

Expected output:

```
10101
```
**Test 3**

Input:

```
0
0
```

Expected output:

```
0
```

