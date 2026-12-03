# Binary Period

Difficulty: **Beginner** · Level 2 · 12 min read · Tags: Strings, Constructive Algorithms, Codeforces · Category: Strings

> A constructive string problem where recognizing the best achievable period upfront replaces any need to search or simulate.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1354b-binary-period  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1354b-binary-period

## Problem Statement

## Problem Statement

A string s has period k if every character matches the character k positions later, for the smallest positive k that works. For example, 0101 has period 2, 0000 has period 1, and 0011 has period 4, since no shorter k satisfies the matching rule.

Given a binary string t, build a binary string s such that t is a subsequence of s, the length of s is at most twice the length of t, and among every string satisfying these two conditions, s has the smallest possible period.

| Constraint | Value |
|---|---|
| Length of t | 1 to 100 |
| Test cases | up to 100 |
| Alphabet | 0 and 1 only |

> **Note**
> 
> Multiple valid answers are accepted for a test case, any string that meets all three requirements and has the smallest achievable period is fine.

## Pattern Detection

## Pattern Detection

Period 1 means every character is identical. Since t itself already has a fixed set of characters, a period 1 string can only ever contain t as a subsequence if t itself uses only one character.

![What period means with a few examples](../images/cf-1354b-binary-period/1786229469081-912247534.png)

*Smaller periods repeat more often. Period 1 is a single repeated character, period 2 alternates, and so on.*

- Whenever a problem asks for the smallest possible value of some property under a containment or coverage constraint, check the absolute best case first, here period 1, before assuming a general construction is needed.
- A binary string with both 0s and 1s in it can never be a subsequence of a string built from only one repeated character, which immediately rules out period 1 whenever t is mixed.

## Understand the Problem

## Understand the Problem

![Splitting into the two cases](../images/cf-1354b-binary-period/1786229471419-839062580.png)

*A string using only one character caps out at period 1. Anything with both characters needs at least period 2.*

If t is made of a single repeated character, t itself already satisfies every requirement, its length is at most twice its own length trivially, and its period is 1, the smallest period any string can have.

If t contains both 0 and 1, no period 1 string can ever contain it as a subsequence, since a period 1 string only ever has one distinct character. So the best achievable period in this case is 2, and the task becomes finding a period 2 string of length at most twice t's length that contains t as a subsequence.

> **Note**
> 
> A period 2 string is just an alternating pattern, 0101... or 1010..., repeated as many times as needed.

## Understand with Examples

## Understand with Examples

Take t = 110 from the official examples, which contains both characters.

![Matching 110 inside the alternating string 1010](../images/cf-1354b-binary-period/1786229473361-112072643.png)

*1010 contains 1, 1, 0 in that order, at positions 1, 3, and 4.*

- Build s by alternating starting with t's own first character: 1, 0, 1, 0, giving 1010, which has length 4, exactly twice the length of t.
- Match t's first character, 1, against s's first character, 1.
- Match t's second character, 1, against the next 1 in s, which is at position 3.
- Match t's third character, 0, against the next 0 in s, which is at position 4.

All three characters of t matched in order, so t is a subsequence of s, and s has period 2, matching the official answer for this case.

Compare with t = 00, which uses only one character. Here s = t = 00 already works directly, with period 1, no alternating construction needed.

## How Should We Think?

## How Should We Think?

Once period 1 is ruled out for a mixed string, commit to building an alternating string and check that it always has room to fit t as a subsequence within twice the length.

![Why twice the length is always enough](../images/cf-1354b-binary-period/1786229475197-156233208.png)

*Any two consecutive positions in an alternating string cover both possible characters.*

> 💡 **Think about it**
> 
> Walk through the alternating string left to right with a pointer, and for each character of t in turn, advance the pointer until it lands on a match. Since every pair of consecutive positions in an alternating string contains one 0 and one 1, how many positions of s could matching a single character of t possibly cost in the worst case?

Each character of t costs at most 2 positions of s to locate, since the very next 2 positions are guaranteed to include both possible characters. With n characters in t, the alternating string never needs to be longer than 2n, which matches the length limit exactly.

## Brute Force Solution

## Brute Force Solution

Try increasing candidate periods one at a time, and for each one check whether some string with that period, of length at most twice t, contains t as a subsequence.

![Searching upward through candidate periods](../images/cf-1354b-binary-period/1786229477102-940949650.png)

*Start from the smallest period and stop at the first one that actually works.*

**python**

```python
def is_subsequence(t, s):
    j = 0
    for ch in s:
        if j < len(t) and t[j] == ch:
            j += 1
    return j == len(t)

def brute_force(t):
    n = len(t)
    # try period 1
    for c in "01":
        s = c * n
        if is_subsequence(t, s):
            return s
    # try period 2
    for start in "01":
        s = "".join(start if i % 2 == 0 else str(1 - int(start)) for i in range(2 * n))
        if is_subsequence(t, s):
            return s
    return None  # not needed, period 2 always works when period 1 fails
```

This checks the two smallest possible periods directly against the subsequence condition, which is enough to confirm which case applies, but it is not yet obvious this always succeeds without reasoning about it first.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Candidate periods checked | at most 2 |
| Candidate strings per period | 2 |
| Subsequence check cost | O(n) |

> **Why this step still matters**
> 
> This particular brute force is not slow, since only two periods ever need checking. The real value of working through it is confirming exactly why period 2 always succeeds once period 1 fails, which turns this from a guess into a proven construction.

## Optimize the Solution

## Optimize the Solution

Skip the checking step entirely, since the two cases are fully decided just by looking at t's own characters.

- Scan t once to see whether it contains both 0 and 1.
- If it uses only one character, output t itself.
- Otherwise, output an alternating string of length exactly twice the length of t, starting with t's first character.

> **Note**
> 
> No matching step is needed in the final solution, since the earlier reasoning already guarantees that this specific alternating string, of exactly this length, always contains t as a subsequence.

## Optimized Solution

## Optimized Solution

![The final decision, in one step](../images/cf-1354b-binary-period/1786229479180-905556299.png)

*One character check decides everything, no simulation needed.*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int T;
    scanf("%d", &T);
    while (T--) {
        char buf[105];
        scanf("%s", buf);
        string t(buf);
        int n = t.size();

        bool hasZero = false, hasOne = false;
        for (char c : t) {
            if (c == '0') hasZero = true;
            else hasOne = true;
        }

        if (!hasZero || !hasOne) {
            printf("%s\n", t.c_str());
        } else {
            string s(2 * n, ' ');
            for (int i = 0; i < 2 * n; i++) {
                s[i] = (i % 2 == 0) ? t[0] : (t[0] == '0' ? '1' : '0');
            }
            printf("%s\n", s.c_str());
        }
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int T = sc.nextInt();
        StringBuilder out = new StringBuilder();
        while (T-- > 0) {
            String t = sc.next();
            int n = t.length();

            boolean hasZero = t.indexOf('0') >= 0;
            boolean hasOne = t.indexOf('1') >= 0;

            if (!hasZero || !hasOne) {
                out.append(t).append("\n");
            } else {
                char first = t.charAt(0);
                char other = (first == '0') ? '1' : '0';
                StringBuilder s = new StringBuilder();
                for (int i = 0; i < 2 * n; i++) {
                    s.append(i % 2 == 0 ? first : other);
                }
                out.append(s).append("\n");
            }
        }
        System.out.print(out);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    T = int(data[0])
    out = []
    for i in range(1, T + 1):
        t = data[i]
        n = len(t)
        has_zero = "0" in t
        has_one = "1" in t

        if not has_zero or not has_one:
            out.append(t)
        else:
            other = "1" if t[0] == "0" else "0"
            s = "".join(t[0] if i % 2 == 0 else other for i in range(2 * n))
            out.append(s)

    print("\n".join(out))

main()
```

Each test case does O(n) work to check the characters and O(n) work to build the alternating string when needed, both trivially fast.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

With t capped at length 100 and at most 100 test cases, this already runs instantly. There is no meaningful further speedup to chase here, the entire solution is a single linear scan plus, at most, a single linear construction.

The one thing worth double checking in an implementation is building the alternating string efficiently, appending characters directly rather than repeatedly concatenating strings in a loop, which matters more as a good habit for larger constraints than for this specific problem's small limits.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for the given limits? |
|---|---|---|---|
| Brute force period search with subsequence checks | O(n) | O(n) | Yes, but does unnecessary checking |
| Direct one character check plus construction | O(n) | O(n) | Yes, and skips the checking entirely |

Both approaches are fast here given the small limits, but the direct construction is the one that generalizes cleanly, since it relies on a proven guarantee rather than a check that happens to pass.

## Key Takeaways

## Key Takeaways

- When asked for the smallest achievable value of some property, check whether the absolute best case, here period 1, is even reachable before building anything more complex.
- A string using only one distinct character can only ever be a subsequence of another single character string, a useful fact whenever period 1 or a similarly uniform structure comes up.
- An alternating two character pattern guarantees that any needed character shows up within the next two positions, a handy fact for proving subsequence containment bounds.
- Proving a construction works in general is more valuable than checking it against a handful of cases, since the proof is what lets you skip the checking step entirely in the final solution.

## Final Summary

## Final Summary

If t uses only one character, t itself is already the best possible answer, with period 1. Otherwise, the smallest achievable period is 2, and an alternating string of length exactly twice t, starting with t's own first character, is guaranteed to contain t as a subsequence.

That guarantee comes from the fact that any two consecutive positions of an alternating string contain both possible characters, so each character of t costs at most two positions of the alternating string to match, keeping the total length within the 2n limit.

---

The broader habit worth keeping is to check the absolute best case for a minimization target first, rule it out cleanly when it fails, and then prove the next best case works in general rather than testing it case by case.

---

# Practice in the code editor

## Problem

Say that a string s has period k if s_i = s_(i+k) for all i from 1 to |s| - k (|s| is the length of s) and k is the minimum positive integer with this property.

Some examples: for s = "0101" the period is k = 2, for s = "0000" the period is k = 1, for s = "010" the period is k = 2, and for s = "0011" the period is k = 4.

You are given a string t consisting only of 0s and 1s, and you need to find a string s such that:
- s consists only of 0s and 1s;
- the length of s does not exceed 2 * |t|;
- t is a subsequence of s (t can be obtained from s by deleting zero or more characters without changing the order of the rest);
- s has the smallest possible period among all strings that meet the three conditions above.

If t consists of one repeated character, t itself has period 1 and is optimal. Otherwise the smallest possible period is 2, achieved by an alternating string.

Codeforces accepts any valid s. This judge expects one fixed answer: if all characters of t are equal, print t itself; otherwise print the pair (t_1, the other digit) repeated |t| times, a string of length 2 * |t| that starts with t_1.

Input format: the first line contains an integer T, the number of test cases. Each of the next T lines contains one string t.

Output format: for each test case print one line with the string s.

## Examples

**Example 1**

```
Input:  T = 1, t = "0110"
Output: 01010101
```

t contains both digits, so the answer alternates starting with 0: 01 repeated 4 times gives 01010101, which has period 2 and contains 0110 as a subsequence.
**Example 2**

```
Input:  T = 1, t = "10101"
Output: 1010101010
```

t contains both digits and starts with 1, so the answer is 10 repeated 5 times: 1010101010.
**Example 3**

```
Input:  T = 1, t = "0000000"
Output: 0000000
```

All characters are equal, so t itself has period 1 and is printed unchanged.

## Constraints

- `1 <= T <= 100`
- `1 <= |t| <= 100`
- `t consists only of the characters 0 and 1`

## Hints

<details><summary>Hint 1</summary>

Check whether t uses only one distinct character first, that case is the easiest and gives the smallest possible period, 1.

</details>

<details><summary>Hint 2</summary>

If t has both 0 and 1, period 1 is impossible, so figure out the next smallest period to aim for.

</details>

<details><summary>Hint 3</summary>

An alternating string guarantees that both characters appear within any 2 consecutive positions.

</details>

<details><summary>Hint 4</summary>

Use that guarantee to argue that an alternating string of length exactly twice t always contains t as a subsequence.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int T;
    cin >> T;
    while (T--) {
        string t;
        cin >> t;
        // TODO: if t uses only one character, print t. Otherwise print an
        // alternating string of length 2 * t.size(), starting with t[0].
        cout << t << "\n";
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int T = sc.nextInt();
        while (T-- > 0) {
            String t = sc.next();
            // TODO: if t uses only one character, print t. Otherwise print an
            // alternating string of length 2 * t.length(), starting with t.charAt(0).
            System.out.println(t);
        }
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    T = int(data[0])
    out = []
    for i in range(1, T + 1):
        t = data[i]
        # TODO: if t uses only one character, output t. Otherwise output an
        # alternating string of length 2 * len(t), starting with t[0].
        out.append(t)
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/);
let idx = 0;
const T = Number(lines[idx++]);
const out = [];
for (let i = 0; i < T; i++) {
  const t = lines[idx++];
  // TODO: if t uses only one character, output t. Otherwise output an
  // alternating string of length 2 * t.length, starting with t[0].
  out.push(t);
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
4
00
01
111
110
```

Expected output:

```
00
0101
111
101010
```

