# Decode Ways

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, dynamic-programming · Category: Dynamic Programming

> Recursively trying every split versus dynamic programming that combines valid one and two digit endings.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/decode-ways  
Code editor: https://algorithmxlr8.io/solve-dsa/decode-ways

## 1. Problem Statement

**Problem Summary:** A message containing letters from A to Z can be encoded into digits using the mapping A equal to 1, up through Z equal to 26. Given a string s of digits, return the number of ways it can be decoded back into letters.

![](../images/decode-ways/1786175586231-415434219.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, a string containing only digits. |
| Output | An integer, the total number of distinct ways s can be decoded into a sequence of letters. |
| Constraint | A leading zero on its own, or a two digit group greater than 26, is never a valid letter code. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming over string prefixes, where each position's decode count combines contributions from a valid one digit ending and a valid two digit ending. |
| Difficulty | Intermediate |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Correctly handling the digit 0, which can never stand alone, and correctly bounding two digit groups between 10 and 26. |

---

## 3. Understand the Problem

At each point while reading the digit string, a decision is being made, take just the current digit as one letter, or take it together with the next digit as a two digit letter, when that combination is valid. Different sequences of these decisions can lead to different total decodings.

> **Imagine reading a coded telegram where most letters are a single digit, but some, from J through Z, use exactly two digits. At certain points along the message, more than one valid reading is possible depending on whether the next digit is grouped alone or together with the one after it, and every distinct valid reading counts as a separate decoding.**
> 
> Analogy: Reading A Coded Message Where Some Letters Take One Digit And Some Take Two

![](../images/decode-ways/1786175586897-709997776.png)

*The same digit string can be split into single or double digit letters in more than one valid way*

---

## 4. Understand with Examples

### Example: s equal to 12

| Step | Result |
|---|---|
| Decode as 1, 2, giving A, B | one way |
| Decode as 12, giving L | another way |
| Answer | 2 |

### Example: s equal to 226

| Step | Result |
|---|---|
| Decode as 2, 2, 6, giving B, B, F | one way |
| Decode as 22, 6, giving V, F | another way |
| Decode as 2, 26, giving B, Z | another way |
| Answer | 3 |

### Edge case: s containing a lone 0 not preceded correctly, such as 06

A 0 can never stand alone as a valid letter code, and here it also cannot combine validly with what comes before it, so the answer is 0, meaning no valid decoding exists at all.

---

## 5. How Should We Think?

Trying every possible way to split the digits directly repeats a lot of the same sub counting. Building up the total number of ways position by position removes this repetition.

> 💡 **How Should We Think?**
> 
> Observation 1: Define the number of ways to decode the prefix ending at a given position, with the empty prefix having exactly 1 way, the trivial way of decoding nothing at all.  
>   
> Observation 2: The count at any position can include the count from one position earlier, but only if the single digit right before it is not 0, since 0 alone is never a valid letter.  
>   
> Observation 3: The count at any position can also include the count from two positions earlier, but only if the two digit group ending here forms a number between 10 and 26 inclusive.  
>   
> Observation 4: Adding these two possible contributions together, when they are valid, gives the total number of ways to decode the prefix ending at the current position.

![](../images/decode-ways/1786175587629-620663077.png)

*Each position's count combines valid one digit and two digit endings from earlier positions*

Building up decode counts one position at a time, reusing already computed smaller results, is what avoids the repeated work of trying every split directly.

---

## 6. Brute Force Solution

Try every possible way to split the digit string into one and two digit pieces, and count only the splits where every single piece is a valid letter code.

### Step by step algorithm

- Starting from the beginning of the string, try taking one digit as the next piece, if it is not 0.
- Also try taking two digits as the next piece, if that two digit number is between 10 and 26.
- Recursively count decodings for the remaining suffix after each valid choice, and add these counts together.

![](../images/decode-ways/1786175588263-143618591.png)

*Brute force, try every possible one and two digit split and validate each piece*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countWays(string& s, int start) {
    if (start == (int)s.size()) return 1;
    if (s[start] == '0') return 0;
    int ways = countWays(s, start + 1);                          // take one digit
    if (start + 1 < (int)s.size()) {
        int twoDigit = stoi(s.substr(start, 2));
        if (twoDigit >= 10 && twoDigit <= 26) {
            ways += countWays(s, start + 2);                       // take two digits
        }
    }
    return ways;
}

int numDecodings(string s) {
    return countWays(s, 0);
}

int main() {
    cout << numDecodings("226") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int countWays(String s, int start) {
        if (start == s.length()) return 1;
        if (s.charAt(start) == '0') return 0;
        int ways = countWays(s, start + 1);                        // take one digit
        if (start + 1 < s.length()) {
            int twoDigit = Integer.parseInt(s.substring(start, start + 2));
            if (twoDigit >= 10 && twoDigit <= 26) {
                ways += countWays(s, start + 2);                     // take two digits
            }
        }
        return ways;
    }

    int numDecodings(String s) {
        return countWays(s, 0);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numDecodings("226"));
    }
}
```

**python**

```python
def count_ways(s, start):
    if start == len(s):
        return 1
    if s[start] == '0':
        return 0
    ways = count_ways(s, start + 1)             # take one digit
    if start + 1 < len(s):
        two_digit = int(s[start:start + 2])
        if 10 <= two_digit <= 26:
            ways += count_ways(s, start + 2)     # take two digits
    return ways


def num_decodings(s):
    return count_ways(s, 0)


if __name__ == "__main__":
    print(num_decodings("226"))
```

### Why the code is written this way

- Both a one digit and a two digit choice are tried at every position, since either can be valid depending on the actual digits present.
- Returning 0 immediately whenever the current digit is 0 correctly reflects that 0 can never begin a valid single digit letter.

---

## 7. Analyze the Brute Force

This correctly counts every valid decoding, since it explores every legal one digit and two digit choice at each position.

> **Note**
> 
> **Time:** O of 2 to the power n in the worst case, without memoization, since each position can branch into two recursive calls.  
> **Space:** O(n), for the recursion depth.

**Limitation:** the same starting positions are recomputed repeatedly across different branches of the recursion, since many different earlier choices lead back to the same remaining suffix.

---

## 8. Optimize the Solution

> 💡 **Why Dynamic Programming Avoids Redoing The Same Counts**
> 
> Why repeated recursive calls happen: the number of ways to decode a given suffix does not depend on how the string before it was decoded, only on the suffix itself, so recomputing it every time it is reached again wastes effort.  
>   
> What changes: build up the number of decode ways for every prefix from left to right, using only already computed results for one and two positions earlier, instead of recursing freely.

Create an array where position i holds the number of ways to decode the first i digits, with position 0 set to 1 for the empty prefix. For each position i from 1 up to the length of s, add the count from position i minus 1 if the digit right before position i is not 0, and add the count from position i minus 2 if the two digits ending at position i form a number between 10 and 26.

---

## 9. Optimized Solution

Each position's decode count is computed exactly once, directly from the two smaller counts it actually depends on.

### Dry run for s equal to 226

| Position | One Digit Contribution | Two Digit Contribution | Total Ways |
|---|---|---|---|
| 1, digit 2 | from position 0, since 2 is not 0 | not applicable, only one digit so far | 1 |
| 2, digits 22 | from position 1, since 2 is not 0 | from position 0, since 22 is between 10 and 26 | 2 |
| 3, digits 226 | from position 2, since 6 is not 0 | from position 1, since 26 is between 10 and 26 | 3 |

![](../images/decode-ways/1786175588897-464376664.png)

*Each position's count is built from the one and two digit endings that are actually valid there*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numDecodings(string s) {
    int n = (int)s.size();
    vector<int> ways(n + 1, 0);
    ways[0] = 1;                              // one way to decode the empty prefix
    for (int i = 1; i <= n; i++) {
        if (s[i - 1] != '0') {
            ways[i] += ways[i - 1];             // take the single digit right before position i
        }
        if (i >= 2) {
            int twoDigit = stoi(s.substr(i - 2, 2));
            if (twoDigit >= 10 && twoDigit <= 26) {
                ways[i] += ways[i - 2];          // take the two digits ending at position i
            }
        }
    }
    return ways[n];
}

int main() {
    cout << numDecodings("226") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int numDecodings(String s) {
        int n = s.length();
        int[] ways = new int[n + 1];
        ways[0] = 1;                              // one way to decode the empty prefix
        for (int i = 1; i <= n; i++) {
            if (s.charAt(i - 1) != '0') {
                ways[i] += ways[i - 1];             // take the single digit right before position i
            }
            if (i >= 2) {
                int twoDigit = Integer.parseInt(s.substring(i - 2, i));
                if (twoDigit >= 10 && twoDigit <= 26) {
                    ways[i] += ways[i - 2];          // take the two digits ending at position i
                }
            }
        }
        return ways[n];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numDecodings("226"));
    }
}
```

**python**

```python
def num_decodings(s):
    n = len(s)
    ways = [0] * (n + 1)
    ways[0] = 1                          # one way to decode the empty prefix
    for i in range(1, n + 1):
        if s[i - 1] != '0':
            ways[i] += ways[i - 1]        # take the single digit right before position i
        if i >= 2:
            two_digit = int(s[i - 2:i])
            if 10 <= two_digit <= 26:
                ways[i] += ways[i - 2]     # take the two digits ending at position i
    return ways[n]


if __name__ == "__main__":
    print(num_decodings("226"))
```

### Why This Works

Every valid decoding of the prefix ending at position i must end with either a single valid digit or a valid two digit group, and these two cases are mutually exclusive and cover every possibility. Adding the decode counts from the corresponding earlier positions, only when each ending is actually valid, correctly accumulates every distinct decoding without ever double counting or missing one.

> **Note**
> 
> **Time:** O(n), a single pass building up the ways array.  
> **Space:** O(n), for the ways array, though it can be reduced to O(1) since only the two most recent values are ever needed.

---

## 10. Complexity Comparison

![](../images/decode-ways/1786175590013-596755361.png)

*Dynamic programming reuses smaller results instead of recomputing them for every branch*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try every split | O of 2 to the power n | O(n) | Correct but exponential without memoization. |
| Dynamic programming over positions | O(n) | O(n), reducible to O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is closely related to counting paths using steps of size one or two, such as the classic Climbing Stairs problem, just with an added validity condition on which steps are actually allowed at each position.

### Common Mistakes

- Forgetting that a lone 0 is never a valid single digit letter, which breaks that entire branch of decoding.
- Checking the two digit group without ensuring it falls strictly between 10 and 26, missing the upper or lower bound.
- Not initializing the empty prefix count to 1, which would incorrectly make every other count come out to 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| String starting with 0 | No valid decoding exists at all, the answer is 0. |
| String consisting entirely of the digit 1 or 2 repeated | Many valid decodings exist, similar to a Fibonacci style count. |
| A 0 following a digit greater than 2, such as 30 | Invalid, since 30 cannot form a valid two digit letter and 0 cannot stand alone. |

### Interview Tips

Point out the resemblance to Climbing Stairs early, since interviewers appreciate seeing that connection made, then carefully layer on the extra validity conditions specific to this problem.

> **Note**
> 
> If the interviewer asks **"can you reduce the space to O(1)"**, think: only the two most recently computed counts are ever needed at any point, so they can be tracked with two variables instead of a full array.

### Interview Follow-up Questions

- How would you also return one example of a valid decoding, not just the total count?
- How would this change if letters could also be encoded using three digit groups?
- Can you reduce the space usage of this solution to constant extra space?

### Pattern Connections

- Climbing Stairs, whose one and two step counting idea this problem directly extends with validity conditions.
- Decode Ways II, a harder variant that also allows a wildcard character representing any digit.

> **Note**
> 
> Brute force: O of 2 to the power n time, O(n) space. Optimized: O(n) time, O(n) space, reducible to O(1).

---

## 12. Final Summary

- **Pattern:** dynamic programming over string prefixes, combining valid one digit and two digit endings.
- **Core Idea:** the decode count at each position is the sum of the counts from one and two positions earlier, whichever endings are actually valid there.
- **Time:** O of 2 to the power n for the brute force, O(n) for the optimized version.
- **Space:** O(n) for both, though the optimized version can be reduced to O(1).
- **Most Important Observation:** this problem is Climbing Stairs with an added validity check on which step sizes are legal at each position.
- **Interview Difficulty:** medium, correctly handling the digit 0 and the two digit bounds is what separates a correct solution from a buggy one.
- **One line memory trick:** add the previous count if this digit is not zero, add the count from two back if the last two digits form 10 through 26.

---

# Practice in the code editor

## Problem

You have intercepted a secret message encoded as a string of numbers. The message is decoded via the following mapping:

- "1" -> 'A'
- "2" -> 'B'
- ...
- "25" -> 'Y'
- "26" -> 'Z'

However, while decoding the message, you realize that there are many different ways you can decode the message because some codes are contained in other codes ("2" and "5" vs "25").

For example, "11106" can be decoded into:
- "AAJF" with the grouping (1, 1, 10, 6)
- "KJF" with the grouping (11, 10, 6)
- The grouping (1, 11, 06) is invalid because "06" is not a valid code (only "6" is valid).

Note: there may be strings that are impossible to decode. A group can never start with 0, so a 0 must always be the second digit of 10 or 20.

Given a string s containing only digits, return the number of ways to decode it. If the entire string cannot be decoded in any valid way, return 0.

The test cases are generated so that the answer fits in a 32 bit integer.

Input format: one line containing the digit string s.

Output format: print a single integer, the number of ways to decode s.

## Examples

**Example 1**

```
Input:  s = "12"
Output: 2
```

"12" could be decoded as "AB" (1 2) or "L" (12).
**Example 2**

```
Input:  s = "226"
Output: 3
```

"226" could be decoded as "BZ" (2 26), "VF" (22 6), or "BBF" (2 2 6).
**Example 3**

```
Input:  s = "06"
Output: 0
```

"06" cannot be mapped to "F" because of the leading zero ("6" is different from "06"). In this case, the string is not a valid encoding, so return 0.

## Constraints

- `1 <= s.length <= 100`
- `s contains only digits and may contain leading zero(s).`

## Hints

<details><summary>Hint 1</summary>

dp[i] = number of ways to decode the first i digits.

</details>

<details><summary>Hint 2</summary>

A single digit 1-9 adds dp[i - 1].

</details>

<details><summary>Hint 3</summary>

A two-digit number 10-26 adds dp[i - 2].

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
12
```

Expected output:

```
2
```

