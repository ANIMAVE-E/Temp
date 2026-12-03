# Palindromic Twist

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, constructive-algorithms · Category: Strings

> Check whether shifting every letter by one step can produce a palindrome, using a single pass over mirrored letter gaps.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1200b-palindromic-twist  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1200b-palindromic-twist

## Problem Statement

You are given a string s of n lowercase Latin letters, where n is even. Every single letter must be changed, either to the previous letter in the alphabet or to the next one. The letter a only has the option to become b, and the letter z only has the option to become y. Every other letter can go either way. Decide whether it is possible to change every letter this way so that the resulting string becomes a palindrome.

![Every letter shifts by exactly one step, up or down the alphabet, and the result must read the same both ways.](../images/cf-1200b-palindromic-twist/1786229097353-971701576.png)

*Every letter shifts by exactly one step, up or down the alphabet, and the result must read the same both ways.*

| Field | Detail |
|---|---|
| Problem Summary | Given a string of even length, shift every letter by exactly one position in the alphabet (up or down), and decide if the result can be made a palindrome. |
| Input | An integer n, then a string of n lowercase Latin letters, n is even. |
| Output | YES if the string can become a palindrome, NO otherwise. |
| Constraints | n is between 2 and 100, and is always even. |
| Requirements | Every letter must change, no letter is allowed to stay the same. Letter a can only move to b, letter z can only move to y. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pairwise mirrored comparison with a small fixed difference check. |
| Difficulty | Beginner |
| Tags | Strings, Constructive Algorithms |
| Interview Focus | Turning a question about shifting letters into a simple arithmetic condition on the distance between mirrored letters. |

---

## Understand the Problem

A palindrome needs the letter at position i to end up equal to the letter at its mirrored position, counting from the other end. Since both of those letters shift by exactly one step, up or down, the question for each mirrored pair becomes: is there some combination of an up or down shift for each of the two letters that makes them land on the same final letter?

> **A Simple Way to Picture This**
> 
> Picture each letter as a point on a number line, a is 0, b is 1, all the way to z at 25. Shifting a letter moves its point one step left or right. For two mirrored letters to meet at the same final point, the gap between their starting points has to be something that two single steps, one from each side, can close. A gap of 0 closes if both letters step the same direction. A gap of 2 closes if the smaller one steps up and the larger one steps down. Any other gap can never close.

---

## Understand with Examples

### Example: a and c

The letters a and c sit 2 apart on the alphabet. Moving a up to b and moving c down to b lands both of them on the exact same letter, b. So this pair can always be matched.

![A gap of 2 between mirrored letters always closes, the smaller one steps up and the larger one steps down.](../images/cf-1200b-palindromic-twist/1786229100109-323624216.png)

*A gap of 2 between mirrored letters always closes, the smaller one steps up and the larger one steps down.*

### Example: a and b

The letters a and b sit only 1 apart. Letter a must move to b, since that is its only option. Letter b can move to a or to c. Neither a nor c ever equals b, the only place a can land. So this pair can never be matched, no matter which direction b chooses.

![A gap of 1 between mirrored letters can never close, since each side only moves by exactly one step.](../images/cf-1200b-palindromic-twist/1786229102769-531332275.png)

*A gap of 1 between mirrored letters can never close, since each side only moves by exactly one step.*

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Only pairs of mirrored positions matter, position i and position n minus 1 minus i, since a palindrome only compares letters in pairs like this.  
>   
> Observation 2: Each letter in a pair moves by exactly one step, so the final gap between the pair can only shrink or grow by at most 2 compared to the starting gap.  
>   
> Observation 3: For the two letters to end up equal, the starting gap between them has to be exactly 0, matched by moving both the same direction, or exactly 2, matched by moving the smaller one up and the larger one down.  
>   
> Observation 4: Any other starting gap, like 1 or 3 or more, can never be closed by two single steps, no matter which directions are chosen.

![Every mirrored pair only needs its letter gap checked against 0 or 2.](../images/cf-1200b-palindromic-twist/1786229105284-760667532.png)

*Every mirrored pair only needs its letter gap checked against 0 or 2.*

This means the whole problem reduces to checking every mirrored pair once, with no need to actually try out different shift directions.

---

## Brute Force Solution

A more roundabout way to solve this is to actually try every possible combination of up or down shifts across the whole string, build the resulting string for each combination, and check whether any of them turns out to be a palindrome.

### Step by step algorithm

- Generate every possible way to assign an up or down shift to each of the n letters, respecting that a can only go up and z can only go down.
- For each combination, build the resulting shifted string.
- Check whether that resulting string reads the same forward and backward.
- If any combination produces a palindrome, the answer is YES, otherwise it is NO.

![Every possible combination of shift directions is tried, and each resulting string is checked for being a palindrome.](../images/cf-1200b-palindromic-twist/1786229107502-323854490.png)

*Every possible combination of shift directions is tried, and each resulting string is checked for being a palindrome.*

**python**

```python
def can_palindrome(s):
    n = len(s)
    # try every combination of shifts using bitmask over n positions
    for mask in range(1 << n):
        chars = []
        valid = True
        for i, c in enumerate(s):
            code = ord(c) - ord('a')
            up = (mask >> i) & 1
            if code == 0 and not up:
                valid = False
                break
            if code == 25 and up:
                valid = False
                break
            chars.append(chr(ord('a') + code + (1 if up else -1)))
        if not valid:
            continue
        t = "".join(chars)
        if t == t[::-1]:
            return True
    return False


def main():
    T = int(input())
    for _ in range(T):
        n = int(input())
        s = input()
        print("YES" if can_palindrome(s) else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canPalindrome(String s) {
        int n = s.length();
        for (int mask = 0; mask < (1 << n); mask++) {
            char[] chars = new char[n];
            boolean valid = true;
            for (int i = 0; i < n; i++) {
                int code = s.charAt(i) - 'a';
                boolean up = ((mask >> i) & 1) == 1;
                if (code == 0 && !up) { valid = false; break; }
                if (code == 25 && up) { valid = false; break; }
                chars[i] = (char) ('a' + code + (up ? 1 : -1));
            }
            if (!valid) continue;
            String t = new String(chars);
            if (t.equals(new StringBuilder(t).reverse().toString())) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int T = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int t = 0; t < T; t++) {
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();
            sb.append(canPalindrome(s) ? "YES" : "NO").append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canPalindrome(const string &s) {
    int n = s.size();
    for (int mask = 0; mask < (1 << n); mask++) {
        string t(n, ' ');
        bool valid = true;
        for (int i = 0; i < n; i++) {
            int code = s[i] - 'a';
            bool up = (mask >> i) & 1;
            if (code == 0 && !up) { valid = false; break; }
            if (code == 25 && up) { valid = false; break; }
            t[i] = 'a' + code + (up ? 1 : -1);
        }
        if (!valid) continue;
        string rev = t;
        reverse(rev.begin(), rev.end());
        if (t == rev) return true;
    }
    return false;
}

int main() {
    int T;
    cin >> T;
    while (T--) {
        int n;
        cin >> n;
        string s;
        cin >> s;
        cout << (canPalindrome(s) ? "YES" : "NO") << "\n";
    }
    return 0;
}
```

### Why the code is written this way

- Every combination of shift directions is represented as a bitmask, one bit per letter, so every possibility is covered exactly once.
- The boundary rule for a and z is enforced while building each candidate string, so invalid combinations are skipped.
- The palindrome check compares the built string against its own reverse directly.

---

## Analyze the Brute Force

This method is correct, since it genuinely tries every possible combination of shifts and checks the exact palindrome condition on each resulting string.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n) per string, since there are 2 to the power n combinations and building and checking each one costs O(n).  
> Space: O(n) for the string being built.

With n up to 100, 2 to the power n is astronomically large, far beyond anything that could ever finish. This approach only makes sense as a way to confirm the pattern on tiny strings, not as a real solution.

---

## Optimize the Solution

Instead of trying every combination, check each mirrored pair of positions on its own. A pair can always be matched if its two letters are already the same, or if they sit exactly 2 apart in the alphabet. Any other gap makes the whole string impossible to turn into a palindrome.

- Walk through the first half of the string, pairing position i with position n minus 1 minus i.
- For each pair, compute the absolute difference between the two letters' alphabet positions.
- If that difference is not 0 and not 2, the answer is immediately NO.
- If every pair passes this check, the answer is YES.

---

## Optimized Solution

### Dry run for ac

The only pair here is position 0 and position 1, holding a and c. Their alphabet positions are 0 and 2, a difference of 2. Since 2 is one of the allowed gaps, this pair passes, and since it is the only pair, the answer is YES.

### Why This Works

Each letter in a pair can only move by exactly one step, so the two letters can only end up equal if their starting gap is something that two opposite or matching single steps can close. A gap of 0 closes by moving both letters the same direction. A gap of 2 closes by moving the smaller letter up and the larger letter down. No other gap can ever be closed this way, since the total change across both letters is always exactly 0 or exactly 2 in size, never anything in between or beyond.

![Checking every mirrored pair's letter gap against 0 or 2 replaces trying every combination of shifts.](../images/cf-1200b-palindromic-twist/1786229109667-534910506.png)

*Checking every mirrored pair's letter gap against 0 or 2 replaces trying every combination of shifts.*

### Code walkthrough

**python**

```python
def main():
    T = int(input())
    for _ in range(T):
        n = int(input())
        s = input()
        ok = True
        for i in range(n // 2):
            diff = abs(ord(s[i]) - ord(s[n - 1 - i]))
            if diff != 0 and diff != 2:
                ok = False
                break
        print("YES" if ok else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int T = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int t = 0; t < T; t++) {
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();
            boolean ok = true;
            for (int i = 0; i < n / 2; i++) {
                int diff = Math.abs(s.charAt(i) - s.charAt(n - 1 - i));
                if (diff != 0 && diff != 2) { ok = false; break; }
            }
            sb.append(ok ? "YES" : "NO").append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int T;
    cin >> T;
    while (T--) {
        int n;
        cin >> n;
        string s;
        cin >> s;
        bool ok = true;
        for (int i = 0; i < n / 2; i++) {
            int diff = abs(s[i] - s[n - 1 - i]);
            if (diff != 0 && diff != 2) { ok = false; break; }
        }
        cout << (ok ? "YES" : "NO") << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized method already checks each mirrored pair exactly once and stops the instant one fails, so there is no algorithmic work left to remove. This is already the fastest possible way to solve this problem, since every letter has to be looked at at least once.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem comes down to one arithmetic check per pair, is the letter gap 0 or 2. There is nothing left to simplify, the single pass over pairs is already the simplest correct method.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every shift combination) | O(2 to the power n times n) | O(n) | Correct, but completely infeasible for n up to 100. |
| Optimized (mirrored pair gap check) | O(n) | O(1) extra | The expected answer, one pass over the mirrored pairs. |

---

## Key Takeaways

The core idea is translating a question about which direction each letter should shift into a simple arithmetic fact about the distance between mirrored letters, since only a gap of 0 or 2 can ever be closed by two single steps.

### Common Mistakes

- Trying to actually decide a specific direction for every letter, instead of realizing only the gap between mirrored letters matters.
- Forgetting that a gap of 0 is also allowed, not just a gap of 2, since two letters can shift the same direction and remain equal.
- Overlooking the a and z boundary rule when reasoning about brute force, though it turns out not to matter at all for the final formula.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 2 with matching letters, like aa | Gap is 0, always passes, answer is YES. |
| n = 2 with a gap of exactly 2, like ac | Passes, answer is YES. |
| n = 2 with a gap of 1, like ab | Fails, answer is NO. |
| A pair straddling the alphabet edge, like a and c near the start, or x and z near the end | Still just checked by the same gap rule, the edge letters do not change the formula. |

### Interview Tips

This problem rewards recognizing that a seemingly complicated constructive question, choosing a direction for every letter, collapses into checking a single fixed condition on each mirrored pair. Stating the two allowed gap values clearly, and explaining why no other gap can ever work, shows a clear understanding of the underlying arithmetic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if letters could shift by more than one step, think about how the allowed gap values would change, since the reachable difference range grows with the shift size.  
>   
> If they say what if n were odd, think about the middle letter, which would need to pair with itself and could never satisfy the always must change rule, making the answer always NO.  
>   
> If they say can you also construct one valid shifted palindrome, think about picking a consistent direction for each pair once you know the gap is 0 or 2.

### Interview Follow up Questions

- How would the answer change if letters were allowed to shift by up to two steps instead of exactly one?
- Can you construct one actual palindrome string that the shifts could produce, not just decide yes or no?
- What would happen to this problem if n were allowed to be odd?
- How would you count the number of distinct palindromes reachable this way, instead of just checking if one exists?

### Pattern Connections

- Two pointer palindrome checks, which also compare positions from opposite ends of a string.
- Problems that reduce a search over many combinations down to an independent check per pair.
- Alphabet distance problems, where letters are treated as numbers on a line to reason about reachable shifts.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, checking each mirrored pair exactly once.

---

## Final Summary

- Pattern: pairwise mirrored comparison with a fixed allowed gap of 0 or 2.
- Core Idea: two letters that each shift by one step can only end up equal if they start 0 or 2 apart in the alphabet.
- Time: O(n) for the optimized method. O(2 to the power n times n) for the brute force shift search.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: only the gap between mirrored letters matters, the actual shift directions never need to be decided explicitly.
- Interview Difficulty: easy, a clean example of turning a constructive search into a direct arithmetic check.
- One line memory trick: a gap of 0 or 2 always closes, anything else never does.

---

# Practice in the code editor

## Problem

You are given a string s consisting of n lowercase Latin letters, where n is even.

For each position i (1  'd', 'o' -> 'p', 'd' -> 'e', 'e' -> 'd', 'f' -> 'e', 'o' -> 'p', 'r' -> 'q', 'c' -> 'b', 'e' -> 'f', 's' -> 't').

A string is a palindrome if it reads the same from left to right and from right to left. Check whether it is possible to make s a palindrome by applying these changes to every position. Each input contains several strings, and each of them must be solved separately.

Input format: The first line contains an integer T, the number of strings. Then 2T lines follow, two lines per string: the first line of the pair contains the even integer n, and the second line contains the string s of n lowercase Latin letters.

Output format: For each string print YES if it can be transformed into a palindrome and NO otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  T = 2, strings = ["ac", "ab"]
Output: YES
NO
```

For "ac", change 'a' to 'b' and 'c' to 'b' to get the palindrome "bb". For "ab", 'a' must become 'b' and 'b' must become 'a' or 'c', giving "ba" or "bc", and neither is a palindrome.
**Example 2**

```
Input:  T = 1, strings = ["codeforces"]
Output: NO
```

The first letter 'c' can become 'b' or 'd', and the last letter 's' can become 'r' or 't'. These sets never share a letter, so the first and last positions can never be equal.
**Example 3**

```
Input:  T = 1, strings = ["acca"]
Output: YES
```

Change both 'a' to 'b' and both 'c' to 'b' (or both to 'd') to get "bbbb" or "bddb", which are palindromes.

## Constraints

- `1 <= T <= 50`
- `2 <= n <= 100`
- `n is even`
- `s consists of exactly n lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

Only the mirrored pairs, position i and position n minus 1 minus i, matter for a palindrome.

</details>

<details><summary>Hint 2</summary>

Each letter in a pair shifts by exactly one step, so the pair can only end up equal if the gap between them is 0 or 2.

</details>

<details><summary>Hint 3</summary>

Check every mirrored pair once. If any pair has a gap other than 0 or 2, the answer is NO.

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
        int n;
        cin >> n;
        string s;
        cin >> s;

        // Write your solution here.
        // Check every mirrored pair's letter gap against 0 or 2.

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
        int T = Integer.parseInt(sc.nextLine().trim());
        for (int t = 0; t < T; t++) {
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();

            // Write your solution here.
            // Check every mirrored pair's letter gap against 0 or 2.
        }
    }
}

```

**python**

```python
def main():
    T = int(input())
    for _ in range(T):
        n = int(input())
        s = input()

        # Write your solution here.
        # Check every mirrored pair's letter gap against 0 or 2.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const T = parseInt(lines[idx++]);
for (let t = 0; t < T; t++) {
  const n = parseInt(lines[idx++]);
  const s = lines[idx++];

  // Write your solution here.
  // Check every mirrored pair's letter gap against 0 or 2.
}

```

## Sample test cases

**Test 1**

Input:

```
2
2
ac
2
ab
```

Expected output:

```
YES
NO
```

