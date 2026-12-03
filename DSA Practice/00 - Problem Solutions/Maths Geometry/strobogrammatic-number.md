# Strobogrammatic Number

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: two-pointers, string, math · Category: Maths Geometry

> Brute force to optimized: constructing the fully rotated string and comparing it versus a two-pointer check that verifies rotated digit pairs directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/strobogrammatic-number  
Code editor: https://algorithmxlr8.io/solve-dsa/strobogrammatic-number

## 1. Problem Statement

**Problem Summary:** Given a string num representing an integer, return true if num is strobogrammatic, meaning it looks the same when rotated 180 degrees (looked at upside down).

![](../images/strobogrammatic-number/1785406453980-906576286.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | num, a digit string |
| Output | true if num looks the same rotated 180 degrees, false otherwise |
| Goal | Check this directly from the digit pairing rules, without literally rendering a rotated string |
| Constraints | 1 <= num.length <= 50; num consists of digits, possibly with a leading zero |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only specific digits (0, 1, 6, 8, 9) survive a 180-degree rotation into a valid digit | A fixed lookup table mapping each digit to what it becomes when rotated |
| A rotated string reverses the order of characters as well as rotating each one | A two-pointer check from both ends inward, verifying rotated pairs match |

---

## 3. Understand the Problem

Determine whether flipping num upside down (rotating the whole string 180 degrees) produces the exact same string back.

> **Analogy: Checking a Number Printed on Both Sides of a Coin**
> 
> Picture a number stamped on a coin, and turning the coin upside down to see if it reads the exact same number. Only some digits (0, 1, 6, 8, 9) even remain readable digits when flipped, and 6 becomes 9 (and vice versa) rather than staying the same.

![](../images/strobogrammatic-number/1785406455869-885536330.png)

*Only 0, 1, 6, 8, 9 survive a 180-degree rotation, and 6 and 9 swap with each other*

---

## 4. Understand with Examples

### Example: num = "69"

Rotated 180 degrees, "69" becomes "69" again: the 6 becomes a 9 and moves to the other end, and the 9 becomes a 6 and moves to the first end, reproducing the original string.

### Example: num = "962"

The digit 2 has no valid rotated form, so the string cannot be strobogrammatic.

---

## 5. How Should We Think?

Before literally constructing the rotated string and comparing it to the original, notice that checking digit pairs directly, from both ends inward, avoids ever building a new string.

> 💡 **Building the Intuition**
> 
> Observation 1: Rotating the whole string 180 degrees both rotates each individual digit AND reverses their order (the last digit becomes the first, rotated).  
>   
> Observation 2: This means the digit at position i must, when rotated, equal the ORIGINAL digit at the mirrored position from the end.  
>   
> Observation 3: A lookup table mapping each valid digit to its rotated form (0 to 0, 1 to 1, 6 to 9, 8 to 8, 9 to 6) makes each individual check O(1).  
>   
> Observation 4: Walking two pointers inward from both ends, checking this pairing at each step, verifies the whole string without ever constructing a rotated copy.

This leads to a two-pointer check from both ends of the string, verifying at each step that the digit pairing matches the rotation rules.

---

## 6. Brute Force Solution

Construct the fully rotated string by rotating and reversing every digit, then compare it directly to the original.

### Step by step algorithm

- For each digit in num, look up its rotated equivalent (or fail if it has none).
- Reverse the order of the rotated digits to build the fully rotated string.
- Compare the rotated string to the original num.

![](../images/strobogrammatic-number/1785406457590-73100340.png)

*Brute force flow: build the entire rotated string, then compare it to the original*

**python**

```python
def is_strobogrammatic(num):
    pairs = {'0': '0', '1': '1', '6': '9', '8': '8', '9': '6'}
    rotated = []
    for ch in num:
        if ch not in pairs:
            return False
        rotated.append(pairs[ch])
    rotated.reverse()                        # build the entire rotated string
    return ''.join(rotated) == num
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isStrobogrammatic(String num) {
        Map<Character, Character> pairs = Map.of('0','0','1','1','6','9','8','8','9','6');
        StringBuilder rotated = new StringBuilder();
        for (char ch : num.toCharArray()) {
            if (!pairs.containsKey(ch)) return false;
            rotated.append(pairs.get(ch));
        }
        rotated.reverse();                         // build the entire rotated string
        return rotated.toString().equals(num);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isStrobogrammatic(string num) {
    unordered_map<char,char> pairs = {{'0','0'},{'1','1'},{'6','9'},{'8','8'},{'9','6'}};
    string rotated;
    for (char ch : num) {
        if (!pairs.count(ch)) return false;
        rotated += pairs[ch];
    }
    reverse(rotated.begin(), rotated.end());     // build the entire rotated string
    return rotated == num;
}
```

### Why the code is written this way

- Every digit is individually rotated and collected, then the whole collected sequence is reversed to represent the physical 180-degree flip.
- The fully rotated string is materialized before being compared to the original.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), where n is the string length.  
> **Space:** O(n), for the constructed rotated string.

**Limitation:** building an entirely new string just to compare it to the original uses extra space that a direct two-pointer comparison would avoid.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why constructing the rotated string is unnecessary: the comparison being performed is really just checking, for each position, whether the digit there rotates into the digit at the mirrored position, which can be checked directly without ever materializing a new string.  
>   
> What the two-pointer check verifies: starting from both ends and moving inward, at each step, the left digit's rotated form must equal the right digit.  
>   
> The core idea: walk two pointers inward from both ends, checking the pairing rule directly at each step, with no extra string built.

Use two pointers, one starting at the beginning and one at the end of num. At each step, look up the left digit's rotated form and check it against the right digit; if it does not match (or the left digit has no valid rotated form), return false immediately. Move both pointers inward and repeat until they meet or cross.

---

## 9. Optimized Solution

### Dry run for num = "69"

| Left pointer | Right pointer | Check | Result |
|---|---|---|---|
| 0 ('6') | 1 ('9') | rotated('6') = '9', matches num[1] = '9' | continue |
| pointers cross | - | - | all pairs matched, return true |

![](../images/strobogrammatic-number/1785406459327-354202946.png)

*Optimized flow: check rotated digit pairs directly from both ends, no new string built*

**python**

```python
def is_strobogrammatic(num):
    pairs = {'0': '0', '1': '1', '6': '9', '8': '8', '9': '6'}
    l, r = 0, len(num) - 1
    while l <= r:
        if num[l] not in pairs or pairs[num[l]] != num[r]:   # check the pairing directly
            return False
        l += 1
        r -= 1
    return True
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isStrobogrammatic(String num) {
        Map<Character, Character> pairs = Map.of('0','0','1','1','6','9','8','8','9','6');
        int l = 0, r = num.length() - 1;
        while (l <= r) {
            char left = num.charAt(l), right = num.charAt(r);
            if (!pairs.containsKey(left) || pairs.get(left) != right) return false;  // check the pairing
            l++; r--;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isStrobogrammatic(string num) {
    unordered_map<char,char> pairs = {{'0','0'},{'1','1'},{'6','9'},{'8','8'},{'9','6'}};
    int l = 0, r = num.size() - 1;
    while (l <= r) {
        if (!pairs.count(num[l]) || pairs[num[l]] != num[r]) return false;   // check the pairing directly
        l++; r--;
    }
    return true;
}
```

### Why This Works

Since a 180-degree rotation both rotates each digit and reverses the string's order, checking the digit at position i against the rotated digit at the mirrored position from the end, moving inward from both ends, verifies exactly the same condition a full rotate-and-compare would, without ever constructing a new string.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build the rotated string) | O(n) | O(n) | Correct, but uses avoidable extra space. |
| Optimized (two-pointer pairing check) | O(n) | O(1) | The expected answer, same time, less space. |

---

## 11. Key Takeaways

This problem is a straightforward two-pointer check once the rotation-pair lookup table is known; the only real insight is recognizing that a full rotation combines digit-level rotation with string-level reversal, both handled together by comparing from opposite ends inward.

### Common Mistakes

- Forgetting that 6 and 9 rotate into EACH OTHER, not into themselves.
- Not rejecting digits like 2, 3, 4, 5, 7, which have no valid rotated form at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-digit string like "0", "1", or "8" | true, these digits rotate into themselves. |
| An odd-length string with a non-self-rotating middle digit (like 6 or 9) | false, the middle digit must rotate into itself when centered. |

### Interview Tips

Stating the rotation lookup table explicitly, and noting that a full rotation reverses order as well as rotating digits, clarifies why the two-pointer approach correctly mirrors a true 180-degree flip.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid building the rotated string"**, think: check the pairing directly with two pointers moving inward from both ends.

### Interview Follow-up Questions

- How would you generate all strobogrammatic numbers of a given length, rather than just checking one?
- How would this check change if uppercase letters that also look rotationally symmetric (like the digit-letter mappings in some variants) were included?

### Pattern Connections

- Valid Palindrome and other two-pointer symmetric-check problems, though here the check is a rotation mapping instead of plain equality.

> **Complexity Summary**
> 
> Both approaches run in O(n) time; the brute force uses O(n) space to build the rotated string, while the optimized two-pointer check uses O(1) extra space.

---

## 12. Final Summary

- **Pattern:** two-pointer symmetric check using a rotation-pair lookup table.
- **Core Idea:** check each digit against its rotated form at the mirrored position, from both ends inward, without ever constructing a rotated copy of the string.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force, O(1) for the optimized two-pointer check.
- **Most Important Observation:** a 180-degree rotation both rotates individual digits and reverses their order, both handled at once by comparing from opposite ends.
- **Interview Difficulty:** straightforward once the rotation lookup table is known.
- **One line memory trick:** two pointers inward, checking that each digit rotates into its mirrored partner.

---

# Practice in the code editor

## Problem

Given a string num which represents an integer, return true if num is a strobogrammatic number, and false otherwise.

A strobogrammatic number is a number that looks the same when rotated 180 degrees (looked at upside down).

When a digit is rotated by 180 degrees: 0 stays 0, 1 stays 1, 8 stays 8, 6 becomes 9, and 9 becomes 6. The digits 2, 3, 4, 5 and 7 do not form a valid digit when rotated, so any number containing them is not strobogrammatic. Rotating the whole number also reverses the order of its digits, so for every position i, the digit at i rotated must equal the digit at the mirrored position from the end. For a number with an odd length, the middle digit must map to itself (0, 1 or 8).

Input format: A single line containing the string num.

Output format: Print true if num is strobogrammatic, otherwise print false.

## Examples

**Example 1**

```
Input:  num = "69"
Output: true
```

Rotating 69 by 180 degrees turns the 9 into 6 and the 6 into 9 and swaps their positions, giving 69 again.
**Example 2**

```
Input:  num = "88"
Output: true
```

8 maps to itself, so 88 rotated is still 88.
**Example 3**

```
Input:  num = "962"
Output: false
```

The digit 2 is not valid after rotation, so 962 cannot look the same upside down.

## Constraints

- `1 <= num.length <= 50`
- `num consists of only digits`
- `num does not contain any leading zeros except for zero itself`

## Hints

<details><summary>Hint 1</summary>

Only the digits 0, 1, 6, 8, 9 have a valid rotated form; 6 and 9 rotate into each other.

</details>

<details><summary>Hint 2</summary>

A rotation both rotates each digit and reverses the string's order.

</details>

<details><summary>Hint 3</summary>

Check the pairing from both ends inward, with two pointers, instead of building a new string.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string num;
    cin >> num;

    // Write your solution here.
    // Print "true" if num is strobogrammatic, otherwise "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String num = sc.next();

        // Write your solution here.
        // Print "true" if num is strobogrammatic, otherwise "false".
    }
}

```

**python**

```python
def main():
    num = input().strip()

    # Write your solution here.
    # Print "true" if num is strobogrammatic, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const num = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print "true" if num is strobogrammatic, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
69
```

Expected output:

```
true
```
**Test 2**

Input:

```
962
```

Expected output:

```
false
```

