# Unique Palindromes

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, constructive-algorithms · Category: Strings

> Construct a string matching exact palindrome-count checkpoints, using the fact that palindrome counts grow by at most 1 per character.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1336e-unique-palindromes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1336e-unique-palindromes

## Problem Statement

Let p(t) be the number of distinct palindromic substrings of a string t, counting each distinct palindrome only once even if it appears many times. Let p(s, m) mean p applied to the first m characters of s. You are given an integer n and k conditions, each a pair of a prefix length x and a required count c, meaning p(s, x) must equal c. Build a string s of length n, made of lowercase letters, satisfying every condition at once, or report that no such string exists.

![Every condition fixes exactly how many distinct palindromic substrings must exist inside a specific prefix of the string.](../images/cf-1336e-unique-palindromes/1786229869770-757750163.png)

*Every condition fixes exactly how many distinct palindromic substrings must exist inside a specific prefix of the string.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a string of length n where specific prefixes have exactly the required number of distinct palindromic substrings, or report impossibility. |
| Input | Several test cases, each with n, k, then k prefix lengths in increasing order ending at n, then k required counts in non-decreasing order. |
| Output | For each test case, YES with a valid string, or NO if impossible. |
| Constraints | n is up to 2 times 10 to the power 5, k is at most 20, the sum of n across all test cases is bounded by 2 times 10 to the power 5. |
| Requirements | Prefix lengths are strictly increasing and the last one always equals n. Required counts are non-decreasing and each at least 3. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive string building using a growth-by-at-most-one theorem about palindromic substrings. |
| Difficulty | Advanced |
| Tags | Strings, Constructive Algorithms |
| Interview Focus | Discovering the surprising fact that appending one character to any string can only ever add zero or exactly one brand new distinct palindromic substring, then using that fact to build a string on demand. |

---

## Understand the Problem

Rather than trying to count palindromic substrings of an arbitrary string, this problem is really about building one, character by character, while precisely controlling how many new distinct palindromes appear at each step. The key question becomes, for any string being built one character at a time, how much can the count of distinct palindromic substrings possibly jump when a single new character is appended.

> **A Simple Way to Picture This**
> 
> Picture building the string one letter at a time, keeping a running tally of every distinct palindrome discovered so far. Every time you add a letter, at most one brand new palindrome can appear, never two or more at once. If you imagine two new palindromes appearing at the same step, the shorter one would always have to be a prefix and suffix of the longer one, which means the shorter one must have already existed earlier in the string, contradicting the idea that it was new.

---

## Understand with Examples

### Example: abcabc, cycling through 3 letters

Building this string one letter at a time, a gives the palindrome a, b gives the new palindrome b, c gives the new palindrome c, and every letter after that only ever repeats a, b, or c, without ever forming a longer palindrome, since a period-3 pattern using 3 distinct letters never lines up symmetrically. So the count stays fixed at 3 forever, no matter how long the cycling continues.

![Cycling through 3 distinct letters keeps the palindrome count fixed after the first three characters.](../images/cf-1336e-unique-palindromes/1786229871527-549644399.png)

*Cycling through 3 distinct letters keeps the palindrome count fixed after the first three characters.*

### Example: aaaa, repeating one letter

Building this string one letter at a time, a gives the palindrome a, the second a gives the new palindrome aa, the third a gives the new palindrome aaa, and the fourth a gives the new palindrome aaaa. Every single step adds exactly one brand new palindrome, since a longer run of the same repeated letter is always a new distinct string.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Adding one character to any string increases its count of distinct palindromic substrings by either 0 or exactly 1, never more, since any two brand new palindromes appearing at once would force the shorter one to already have existed.  
>   
> Observation 2: Repeating the very same character over and over always adds exactly 1 new palindrome every single step, since every new run length is a genuinely new palindrome.  
>   
> Observation 3: Cycling through 3 distinct letters in a fixed rotation adds exactly 1 new palindrome for each of the first 3 letters, then adds 0 new palindromes forever afterward, since the rotation never accidentally lines up into a longer palindrome.  
>   
> Observation 4: Combining these two building blocks, a run of one repeated letter for controlled growth, and a rotation of letters for controlled stillness, lets us hit any target count within the possible range at any target prefix length.

![Repeating one letter grows the count every step, while cycling through several letters holds the count perfectly still.](../images/cf-1336e-unique-palindromes/1786229873104-204992435.png)

*Repeating one letter grows the count every step, while cycling through several letters holds the count perfectly still.*

This means the whole problem reduces to checking that each condition's required growth is actually achievable within the available room, then building the string directly using these two controlled building blocks.

---

## Brute Force Solution

A more roundabout way to solve this is to try building candidate strings and directly counting their distinct palindromic substrings by checking every single substring, to confirm whether a given construction actually satisfies every condition.

### Step by step algorithm

- Build a candidate string using some construction strategy.
- For each condition, take the required prefix and check every one of its substrings directly, collecting every distinct one that reads the same forward and backward.
- Compare the count of distinct palindromic substrings found against the required value for that condition.
- If every condition matches, the candidate is valid.

![Every substring of every required prefix is checked directly to count how many distinct palindromes actually appear.](../images/cf-1336e-unique-palindromes/1786229874755-193270512.png)

*Every substring of every required prefix is checked directly to count how many distinct palindromes actually appear.*

**python**

```python
def count_palindromes(t):
    pals = set()
    n = len(t)
    for i in range(n):
        for j in range(i, n):
            w = t[i:j + 1]
            if w == w[::-1]:
                pals.add(w)
    return len(pals)


def check(s, xs, cs):
    for x, c in zip(xs, cs):
        if count_palindromes(s[:x]) != c:
            return False
    return True
```

**java**

```java
// Conceptual only, checking every substring of every prefix directly is
// far too slow to use as an actual construction strategy for large n.
```

### Why the code is written this way

- Every substring of a prefix is examined directly, exactly matching the definition of p from the problem statement.
- A set naturally collapses duplicate occurrences of the same palindrome down to one, matching the requirement that each distinct palindrome counts only once.
- This check is only meant to confirm correctness of a candidate string, not to actually search for one, since searching this way would be far too slow.

---

## Analyze the Brute Force

This checking method is correct, since it directly counts every distinct palindromic substring using the literal definition given in the problem.

> **Time and Space Complexity**
> 
> Time: O(n cubed) to check a single candidate string, since there are O(n squared) substrings, each needing an O(n) comparison and hashing into a set.  
> Space: O(n squared) in the worst case, to store every distinct palindromic substring found.

With n up to 2 times 10 to the power 5, this is only useful for verifying small hand-built examples, not for actually searching for or constructing a valid string at the real problem size.

---

## Optimize the Solution

First check feasibility: the very first condition needs its required count between 3 and its prefix length, and every later condition's growth in count must not exceed its growth in length. Then build the string directly, one condition at a time, using a run of a repeated letter to force exact growth, followed by a rotation of 3 letters to hold the count still for the remaining room in that condition.

- Check that the first required count is at least 3 and at most the first prefix length, otherwise the answer is immediately NO.
- For the first block, append the needed number of repeated first-letter characters to reach the first required count, then fill the rest of that prefix by cycling through 3 letters.
- For every later condition, compute how much the count needs to grow and how much room is available. If the needed growth exceeds the available room, the answer is NO.
- Otherwise, append that many copies of a brand new letter, unused anywhere earlier, to force exactly that much growth, then fill the remaining room in that block by continuing the letter rotation.

---

## Optimized Solution

### Dry run for n = 10, conditions x = 5, 10 and c = 5, 6

The first condition needs count 5 within a prefix of length 5. Since 5 is between 3 and 5, this is feasible. Append 2 repeated a characters to grow the count from 0 up through the needed value, then fill the remaining 3 positions of this block by cycling a, b, c. The second condition needs the count to grow from 5 to 6, a growth of 1, within a room of 5 more characters, which fits easily. Append 1 copy of a brand new letter, then fill the remaining 4 positions by continuing the letter rotation. The resulting string satisfies both conditions exactly.

### Why This Works

Since growth per character is always exactly 0 or 1, hitting any target count within a given amount of room is always possible as long as the required growth does not exceed the room available, achieved by using exactly that many growth-producing characters, repeats of a fresh or already-growing letter, followed by filling every remaining position with a rotation that produces zero further growth. Using a brand new letter for each condition's growth phase, and continuing the same rotation without resetting it between conditions, avoids ever accidentally creating an unwanted extra palindrome at the boundary between blocks.

![Combining a controlled-growth run with a zero-growth rotation, one condition at a time, builds a string satisfying every requirement exactly.](../images/cf-1336e-unique-palindromes/1786229876295-635669431.png)

*Combining a controlled-growth run with a zero-growth rotation, one condition at a time, builds a string satisfying every requirement exactly.*

### Code walkthrough

**python**

```python
def solve(n, k, xs, cs):
    if cs[0] < 3 or cs[0] > xs[0]:
        return None
    s = []
    cur = "a"
    for _ in range(cs[0] - 3):
        s.append("a")
    for _ in range(cs[0] - 3, xs[0]):
        s.append(cur)
        cur = chr(ord(cur) + 1)
        if cur == "d":
            cur = "a"
    for j in range(1, k):
        dx = xs[j] - xs[j - 1]
        dc = cs[j] - cs[j - 1]
        if dc > dx:
            return None
        new_letter = chr(ord("c") + j)
        for _ in range(dc):
            s.append(new_letter)
        for _ in range(dc, dx):
            s.append(cur)
            cur = chr(ord(cur) + 1)
            if cur == "d":
                cur = "a"
    return "".join(s)
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder out = new StringBuilder();
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int k = Integer.parseInt(st.nextToken());
            int[] x = new int[k];
            int[] c = new int[k];
            st = new StringTokenizer(sc.nextLine());
            for (int i = 0; i < k; i++) x[i] = Integer.parseInt(st.nextToken());
            st = new StringTokenizer(sc.nextLine());
            for (int i = 0; i < k; i++) c[i] = Integer.parseInt(st.nextToken());
            if (c[0] < 3 || c[0] > x[0]) { out.append("NO\n"); continue; }
            StringBuilder s = new StringBuilder();
            char cur = 'a';
            for (int i = 0; i < c[0] - 3; i++) s.append('a');
            for (int i = c[0] - 3; i < x[0]; i++) {
                s.append(cur);
                cur++;
                if (cur == 'd') cur = 'a';
            }
            boolean good = true;
            for (int j = 1; j < k; j++) {
                int dx = x[j] - x[j - 1];
                int dc = c[j] - c[j - 1];
                if (dc > dx) { good = false; break; }
                char newLetter = (char) ('c' + j);
                for (int i = 0; i < dc; i++) s.append(newLetter);
                for (int i = dc; i < dx; i++) {
                    s.append(cur);
                    cur++;
                    if (cur == 'd') cur = 'a';
                }
            }
            if (good) out.append("YES\n").append(s).append("\n");
            else out.append("NO\n");
        }
        System.out.print(out);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, k;
        cin >> n >> k;
        vector<int> x(k), c(k);
        for (int i = 0; i < k; i++) cin >> x[i];
        for (int i = 0; i < k; i++) cin >> c[i];
        if (c[0] < 3 || c[0] > x[0]) { cout << "NO\n"; continue; }
        string s;
        char cur = 'a';
        for (int i = 0; i < c[0] - 3; i++) s.push_back('a');
        for (int i = c[0] - 3; i < x[0]; i++) {
            s.push_back(cur);
            cur++;
            if (cur == 'd') cur = 'a';
        }
        bool good = true;
        for (int j = 1; j < k; j++) {
            int dx = x[j] - x[j - 1];
            int dc = c[j] - c[j - 1];
            if (dc > dx) { good = false; break; }
            for (int i = 0; i < dc; i++) s.push_back('c' + j);
            for (int i = dc; i < dx; i++) {
                s.push_back(cur);
                cur++;
                if (cur == 'd') cur = 'a';
            }
        }
        if (good) cout << "YES\n" << s << "\n";
        else cout << "NO\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Building the string this way touches every position exactly once, giving O(n) time per test case, which is already the minimum possible since the answer itself has n characters that must all be produced. The feasibility check is also a single O(k) pass over the given conditions.

> **Why There Is Only One Real Rule Here**
> 
> Once the growth-by-zero-or-one fact is established, the construction becomes mechanical, alternate between a controlled-growth run and a zero-growth rotation, with nothing left to optimize beyond building the string in a single pass.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build and check candidates) | O(n cubed) just to verify one candidate | O(n squared) | Only useful for verifying small hand-built examples, not for real construction. |
| Optimized (growth-controlled construction) | O(n) per test case | O(n) | The expected answer, a single linear pass to build and verify feasibility. |

---

## Key Takeaways

The core idea is the surprising fact that a string's distinct palindromic substring count can only ever grow by 0 or 1 with each new character, which turns an intimidating construction problem into carefully alternating between two simple, fully controllable building blocks.

### Common Mistakes

- Forgetting to check that the very first condition's count is at least 3, which is impossible to satisfy for very short prefixes.
- Resetting the letter rotation back to the very start after every condition, instead of continuing it from wherever it left off, which can accidentally create unwanted extra palindromes at block boundaries.
- Reusing the same brand new letter across different conditions instead of picking a genuinely fresh one each time, which can break the exact growth control the construction relies on.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| First condition's count is exactly 3 | No repeated leading letter is needed at all, the block is pure rotation from the very start. |
| First condition's count equals its prefix length | The block is almost entirely a repeated letter, with just enough rotation at the end to reach exactly 3 distinct single-character palindromes. |
| A later condition needs zero growth | No new letter is appended for that block, it is filled entirely by continuing the rotation. |
| A later condition needs more growth than its available room allows | Immediately impossible, answer is NO. |

### Interview Tips

This problem rewards discovering and trusting a non-obvious structural fact, that palindrome counts grow by at most 1 per character, before attempting any construction. Explaining the contradiction argument behind that fact clearly, and then showing how it directly suggests two simple, controllable building blocks, demonstrates strong constructive problem solving instincts.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you prove the zero-or-one growth fact rigorously, think about assuming two new palindromes appear at once and showing the shorter one must already have existed as a prefix and suffix of the longer one.  
>   
> If they say what if the alphabet had only 2 letters instead of 26, think about whether a 3-letter rotation for zero growth would still be possible, or whether zero growth becomes much harder to sustain.  
>   
> If they say can you also minimize the number of distinct letters used, think about how few letters the growth blocks and rotation could actually share while still avoiding accidental extra palindromes.

### Interview Follow up Questions

- Can you prove rigorously why one added character can increase the palindrome count by at most 1?
- How would the construction change with a smaller alphabet, say only 4 or 5 letters available?
- How would you construct a string that hits a target count using the fewest distinct letters possible?
- Can you extend this to also control the total length of palindromic substrings, not just their count?

### Pattern Connections

- Constructive problems that hinge on discovering an exact bound on how much a quantity can change with one small operation.
- Palindromic tree, or eertree, structure, which formalizes exactly this zero-or-one growth fact as its core building principle.
- Building strings from controllable blocks, a pattern seen in many construction problems where alternating between two simple, well understood pieces satisfies a complex overall requirement.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time per test case, building the string in a single pass using controlled-growth runs and zero-growth rotations.

---

## Final Summary

- Pattern: constructive string building using a growth-by-at-most-one theorem about palindromic substrings.
- Core Idea: appending a character can only ever add 0 or exactly 1 new distinct palindrome, so growth can be precisely controlled using a repeated-letter run for growth and a 3-letter rotation for stillness.
- Time: O(n) per test case for the optimized method. O(n cubed) just to verify a single candidate for the brute force check.
- Space: O(n) for the optimized method, O(n squared) in the worst case for the brute force verification.
- Most Important Observation: the zero-or-one growth fact is provable by a simple contradiction argument and is the single key that unlocks the entire construction.
- Interview Difficulty: hard, a strong test of discovering and trusting a non-obvious structural theorem before attempting any construction.
- One line memory trick: repeat a letter to grow the count, rotate through letters to freeze it.

---

# Practice in the code editor

## Problem

A palindrome is a string that reads the same backward as forward. For a string t, let p(t) be the number of unique palindromic substrings of t, that is the number of distinct strings that are palindromes and occur in t as a substring (a contiguous part). For example, p("aaa") = 3 (a, aa and aaa) and p("abc") = 3 (a, b and c).

You are given an integer n and k conditions. The i-th condition is a pair (x_i, c_i): the prefix of length x_i of the string must contain exactly c_i unique palindromic substrings, that is p(s[1..x_i]) = c_i.

Construct a string s of length n consisting of lowercase Latin letters that satisfies all k conditions, or report that no such string exists.

A string of length x can never have more than x unique palindromic substrings, and appending one character adds at most one new palindrome. So no string exists if c_1 > x_1, or if c_i - c_(i-1) > x_i - x_(i-1) for some i >= 2. Otherwise a string exists.

Codeforces accepts any valid string. This judge expects one fixed string, built like this:
- Use the cyclic sequence a, b, c, a, b, c, ... and take its characters in order whenever a filler character is needed.
- The first x_1 characters are c_1 - 3 copies of the letter a, followed by x_1 - c_1 + 3 filler characters (so the filler starts with a, b, c).
- For each i >= 2, append c_i - c_(i-1) copies of a new letter (d for i = 2, e for i = 3, and so on), then x_i - x_(i-1) - (c_i - c_(i-1)) filler characters, continuing the cyclic sequence where it stopped.

Input format: the first line contains an integer t, the number of test cases. Each test case takes three lines: the first contains n and k, the second contains x_1, x_2, ..., x_k, and the third contains c_1, c_2, ..., c_k.

Output format: for each test case print NO if no valid string exists. Otherwise print YES on one line and the string s on the next line.

## Examples

**Example 1**

```
Input:  t = 1, n = 10, k = 2, x = [5,10], c = [5,6]
Output: YES
aaabcdabca
```

The first 5 characters are 5 - 3 = 2 copies of a followed by the filler a, b, c, giving aaabc with palindromes a, aa, aaa, b, c (5 of them). The second condition needs 1 new palindrome in 5 more characters: one d, then the filler continues with a, b, c, a. The result aaabcdabca has exactly 6 unique palindromic substrings.
**Example 2**

```
Input:  t = 1, n = 4, k = 1, x = [4], c = [5]
Output: NO
```

A string of length 4 has at most 4 unique palindromic substrings, so 5 is impossible.
**Example 3**

```
Input:  t = 1, n = 10, k = 3, x = [4,6,10], c = [4,5,8]
Output: YES
aabcdaeeeb
```

First aabc (4 palindromes). Then one d and the filler a give aabcda (5 palindromes). Then three e and the filler b give aabcdaeeeb, which adds e, ee and eee for a total of 8.

## Constraints

- `1 <= t <= 10^4`
- `3 <= n <= 2 * 10^5`
- `1 <= k <= 20`
- `3 <= x_1 < x_2 < ... < x_k = n`
- `3 <= c_1 <= c_2 <= ... <= c_k <= min(10^9, n(n + 1)/2)`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Appending one character to any string increases its count of distinct palindromic substrings by exactly 0 or 1, never more.

</details>

<details><summary>Hint 2</summary>

Repeating the same letter forces growth of exactly 1 every step. Cycling through 3 distinct letters forces growth of exactly 0 after the first few characters.

</details>

<details><summary>Hint 3</summary>

Check that each condition's required growth does not exceed its available room, then build using a growth run followed by a rotation for each condition.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, k;
        cin >> n >> k;
        vector<int> x(k), c(k);
        for (int i = 0; i < k; i++) cin >> x[i];
        for (int i = 0; i < k; i++) cin >> c[i];

        // Write your solution here.
        // Check c[0] is between 3 and x[0], then build using growth runs and a 3-letter rotation.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        for (int tc = 0; tc < t; tc++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int k = Integer.parseInt(st.nextToken());
            int[] x = new int[k];
            int[] c = new int[k];
            st = new StringTokenizer(sc.nextLine());
            for (int i = 0; i < k; i++) x[i] = Integer.parseInt(st.nextToken());
            st = new StringTokenizer(sc.nextLine());
            for (int i = 0; i < k; i++) c[i] = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Check c[0] is between 3 and x[0], then build using growth runs and a 3-letter rotation.
        }
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t = int(data[idx]); idx += 1
    for _ in range(t):
        n, k = map(int, data[idx].split()); idx += 1
        xs = list(map(int, data[idx].split())); idx += 1
        cs = list(map(int, data[idx].split())); idx += 1

        # Write your solution here.
        # Check cs[0] is between 3 and xs[0], then build using growth runs and a 3-letter rotation.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const xs = lines[idx++].split(' ').map(Number);
  const cs = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Check cs[0] is between 3 and xs[0], then build using growth runs and a 3-letter rotation.
}

```

## Sample test cases

**Test 1**

Input:

```
1
10 2
5 10
5 6
```

Expected output:

```
YES
aaabcdabca
```
**Test 2**

Input:

```
1
3 1
3
3
```

Expected output:

```
YES
abc
```
**Test 3**

Input:

```
1
4 2
3 4
3 3
```

Expected output:

```
YES
abca
```
**Test 4**

Input:

```
1
4 2
3 4
3 4
```

Expected output:

```
YES
abcd
```
**Test 5**

Input:

```
1
4 1
4
5
```

Expected output:

```
NO
```
**Test 6**

Input:

```
1
10 3
4 6 10
4 5 8
```

Expected output:

```
YES
aabcdaeeeb
```
**Test 7**

Input:

```
1
10 4
4 6 7 10
4 5 7 8
```

Expected output:

```
NO
```

