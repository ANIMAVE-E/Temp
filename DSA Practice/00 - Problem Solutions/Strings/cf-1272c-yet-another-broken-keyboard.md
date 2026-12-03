# Yet Another Broken Keyboard

Difficulty: **Beginner** · Level 1 · 11 min read · Tags: Strings, Two Pointers, Implementation, Codeforces · Category: Strings

> Counting typeable substrings by splitting a string into maximal runs of allowed characters and summing a small triangular number formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1272c-yet-another-broken-keyboard  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1272c-yet-another-broken-keyboard

## Problem Statement

## Problem Statement

You are given a string s of n lowercase letters, and a broken keyboard that only has k of the 26 letters still working. A substring counts as typeable only if every character in it comes from the working set of letters.

Count how many of the n(n+1)/2 substrings of s are typeable.

| Constraint | Value |
|---|---|
| Length of s | 1 to 2 times 10^5 |
| Working letters k | 1 to 26 |
| Substrings to consider | every contiguous piece of s |

> **Note**
> 
> A substring only needs to avoid broken letters for its own characters, positions outside the substring do not matter at all.

## Pattern Detection

## Pattern Detection

Counting how many substrings satisfy a per character condition, where a single bad character disqualifies every substring that touches it, is a classic sign to look at maximal runs of good characters instead of checking each substring individually.

![Why forbidden characters split the string into independent pieces](../images/cf-1272c-yet-another-broken-keyboard/1786229308575-290901657.png)

*A broken letter acts like a wall. No typeable substring can cross it.*

- A single disallowed character in the middle of a candidate substring instantly disqualifies it, so typeable substrings can only exist entirely within a stretch of allowed characters.
- Splitting a string into maximal runs by some yes or no property on each character is one of the most common groundwork steps in string counting problems.

## Understand the Problem

## Understand the Problem

![Splitting a string at a forbidden character](../images/cf-1272c-yet-another-broken-keyboard/1786229311978-966872367.png)

*One broken letter in the middle splits the string into two separately typeable pieces.*

Mark each character of s as either allowed or not, based on the working key set. The allowed characters then form maximal runs, stretches of consecutive positions that are all allowed, with a not allowed character or the ends of the string on either side.

Every typeable substring lies completely inside exactly one of these runs, since stepping outside a run means passing through a broken character. Inside a run of length L, every one of its contiguous pieces is automatically typeable, and there are L(L+1)/2 of them.

> **Note**
> 
> The answer is just the sum of L(L+1)/2 over every maximal run of allowed characters.

## Understand with Examples

## Understand with Examples

Take s = "abacaba" with working letters a and b.

![Splitting abacaba into typeable runs](../images/cf-1272c-yet-another-broken-keyboard/1786229314067-713692208.png)

*The broken c at position 4 splits the string into two runs of length 3 each.*

- Position 4 holds c, which is not on the working keyboard, so it cannot appear in any typeable substring.
- This leaves two runs: positions 1 through 3, spelling aba, and positions 5 through 7, also spelling aba, each of length 3.
- Each run of length 3 contributes 3 times 4 divided by 2, which is 6 typeable substrings.

Total: 6 plus 6 equals 12, matching the official answer.

The third example, s = "aaaaaaa" with only b working, has zero allowed characters anywhere, so there are no runs at all and the answer is 0.

## How Should We Think?

## How Should We Think?

Since every typeable substring is confined to a single run, and every contiguous piece inside a run of allowed characters is automatically typeable, the whole problem reduces to finding run lengths and applying the same small formula to each one.

> 💡 **Think about it**
> 
> A run of length L has L choices for where it starts and, for each start, a choice of how far to extend, giving the familiar L(L+1)/2 count of substrings within a segment of length L. Does the position of the run inside the larger string change this count at all?

- Scan the string once, tracking how long the current run of allowed characters is.
- Whenever the run ends, either because a disallowed character appears or the string itself ends, add that run's contribution to a running total and start counting a fresh run.

## Brute Force Solution

## Brute Force Solution

Check every possible substring directly, scanning its characters to confirm they are all allowed.

![Checking each substring one at a time](../images/cf-1272c-yet-another-broken-keyboard/1786229316298-466965634.png)

*Every start and end pair is checked directly against the allowed letter set.*

**python**

```python
def brute_force(s, allowed):
    n = len(s)
    count = 0
    for a in range(n):
        for b in range(a, n):
            if all(ch in allowed for ch in s[a:b + 1]):
                count += 1
    return count
```

This checks every one of the n(n+1)/2 substrings, and for many of them it also rescans overlapping characters again and again.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Number of substrings | O(n^2) |
| Work to validate one substring | up to O(n) |
| Total time | up to O(n^3), or O(n^2) with a running check |

> **Why this fails at scale**
> 
> With n up to 2 times 10^5, even the friendlier O(n^2) version is far too slow. The real fix is to stop treating each substring independently and instead process the string once.

## Optimize the Solution

## Optimize the Solution

Walk through the string once, keeping a running length of the current allowed run. Every time the run breaks, whether from a disallowed character or reaching the end of the string, fold that run's L(L+1)/2 substrings into the answer.

![The single pass run counting approach](../images/cf-1272c-yet-another-broken-keyboard/1786229318395-96942089.png)

*One pass through the string, extending or closing off the current run as each character is read.*

- Store the working letters in a fast lookup structure, such as a boolean array of size 26, so checking one character is O(1).
- Keep a counter for the current run length, resetting it to 0 whenever a disallowed character appears.
- Add the current run length's contribution to the answer both when a run breaks and once more after the scan finishes, to account for a run that reaches all the way to the end of the string.

## Optimized Solution

## Optimized Solution

A single left to right pass with O(1) work per character.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    string s;
    cin >> s;
    vector<bool> allowed(26, false);
    for (int i = 0; i < k; i++) {
        char c;
        cin >> c;
        allowed[c - 'a'] = true;
    }

    long long answer = 0;
    long long run = 0;
    for (char c : s) {
        if (allowed[c - 'a']) {
            run++;
        } else {
            answer += run * (run + 1) / 2;
            run = 0;
        }
    }
    answer += run * (run + 1) / 2;

    cout << answer << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        String s = sc.next();
        boolean[] allowed = new boolean[26];
        for (int i = 0; i < k; i++) {
            String letter = sc.next();
            allowed[letter.charAt(0) - 'a'] = true;
        }

        long answer = 0;
        long run = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (allowed[c - 'a']) {
                run++;
            } else {
                answer += run * (run + 1) / 2;
                run = 0;
            }
        }
        answer += run * (run + 1) / 2;

        System.out.println(answer);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    n, k = int(data[idx]), int(data[idx + 1])
    idx += 2
    s = data[idx]; idx += 1
    allowed = set(data[idx:idx + k])

    answer = 0
    run = 0
    for c in s:
        if c in allowed:
            run += 1
        else:
            answer += run * (run + 1) // 2
            run = 0
    answer += run * (run + 1) // 2

    print(answer)

main()
```

Every character is looked at exactly once, and the running total only ever does constant work per character.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

A single O(n) pass with O(1) work per character is already as fast as this problem can get, since every character of the input has to be looked at at least once just to read it.

The only remaining care is arithmetic size. With n up to 2 times 10^5, a single run could have length up to 2 times 10^5, and L(L+1)/2 for that run is roughly 2 times 10^10, which overflows a 32 bit integer. Use a 64 bit type for the running total and for the run length calculation.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 2*10^5? |
|---|---|---|---|
| Brute force substring check | O(n^2) to O(n^3) | O(1) | No, too slow |
| Single pass run counting | O(n) | O(1) beyond the input | Yes |

Recognizing that a single bad character walls off every substring crossing it turns a quadratic or cubic substring check into one linear scan.

## Key Takeaways

## Key Takeaways

- When a single bad element disqualifies every substring or subarray crossing it, split the sequence into maximal runs of good elements first.
- A contiguous segment of length L contains exactly L(L+1)/2 non empty contiguous pieces, a formula worth having ready any time counting substrings or subarrays comes up.
- Summing a small closed form over maximal runs is a common way to turn an O(n^2) counting problem into O(n).
- Watch for overflow whenever a quantity close to n gets squared, even implicitly through a formula like L(L+1)/2.

## Final Summary

## Final Summary

A typeable substring can never include a broken letter, so every typeable substring lives entirely inside one maximal run of allowed characters. A run of length L contributes L(L+1)/2 substrings on its own, independent of every other run.

One pass through the string, tracking the current run length and folding its contribution into the answer whenever the run ends, solves the whole problem in O(n) time with O(1) extra space.

---

The pattern to remember is that a single disqualifying element splits a sequence into independent pieces, and counting within each piece separately is almost always simpler than reasoning about the whole sequence at once.

---

# Practice in the code editor

## Problem

Norge found a string s = s_1 s_2 ... s_n consisting of n lowercase Latin letters. To practise typing, he decided to type all substrings of s, all n * (n + 1) / 2 of them.

A substring of s is a non-empty string s[a..b] = s_a s_{a+1} ... s_b with 1 <= a <= b <= n. Substrings are counted by their positions, so two equal substrings that start at different positions are counted separately. For example, "auto" and "ton" are substrings of "automaton".

Shortly after starting, Norge realized that his keyboard is broken: he can use only k of the 26 Latin letters, namely c_1, c_2, ..., c_k. A substring can be typed only if every one of its letters is among these k letters.

Find how many substrings of s Norge can still type with his broken keyboard. Note that the answer can be larger than what fits in a 32 bit integer.

Input format: the first line contains two integers n and k. The second line contains the string s of length n. The third line contains k distinct lowercase Latin letters c_1, c_2, ..., c_k separated by spaces.

Output format: print a single integer, the number of substrings of s that consist only of the available letters.

## Examples

**Example 1**

```
Input:  s = "abacaba", letters = [a,b]
Output: 12
```

The letter 'c' cannot be typed, so it splits s into the blocks "aba" (positions 1 to 3) and "aba" (positions 5 to 7). A block of length 3 has 3 * 4 / 2 = 6 substrings, so the answer is 6 + 6 = 12: s[1..1], s[2..2], s[3..3], s[1..2], s[2..3], s[1..3] and the same six positions in the second block.
**Example 2**

```
Input:  s = "abcde", letters = [a,c,e]
Output: 3
```

Only the single letter substrings "a", "c" and "e" can be typed, because every longer substring contains 'b' or 'd'.
**Example 3**

```
Input:  s = "aaaaa", letters = [a]
Output: 15
```

Every substring can be typed, and a string of length 5 has 5 * 6 / 2 = 15 substrings.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= k <= 26`
- `s consists of n lowercase Latin letters`
- `c_1, ..., c_k are distinct lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

A substring is only typeable if every character inside it is allowed, so a single disallowed character rules out every substring that touches it.

</details>

<details><summary>Hint 2</summary>

Split the string into maximal runs of allowed characters using the disallowed characters as separators.

</details>

<details><summary>Hint 3</summary>

A run of length L contains exactly L(L+1)/2 non empty contiguous pieces, and all of them are typeable.

</details>

<details><summary>Hint 4</summary>

Scan the string once, tracking the current run length, and add each run's contribution to the answer as soon as it ends.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    string s;
    cin >> s;
    vector<char> letters(k);
    for (auto &c : letters) cin >> c;
    // TODO: mark which letters are allowed, scan s once tracking run
    // lengths of allowed characters, and sum L*(L+1)/2 for each run.
    cout << 0 << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        String s = sc.next();
        for (int i = 0; i < k; i++) sc.next();
        // TODO: mark which letters are allowed, scan s once tracking run
        // lengths of allowed characters, and sum L*(L+1)/2 for each run.
        System.out.println(0);
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    n, k = int(data[idx]), int(data[idx + 1])
    idx += 2
    s = data[idx]; idx += 1
    letters = data[idx:idx + k]
    # TODO: mark which letters are allowed, scan s once tracking run
    # lengths of allowed characters, and sum L*(L+1)//2 for each run.
    print(0)

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/);
let idx = 0;
const n = Number(lines[idx++]), k = Number(lines[idx++]);
const s = lines[idx++];
const letters = lines.slice(idx, idx + k);
// TODO: mark which letters are allowed, scan s once tracking run
// lengths of allowed characters, and sum L*(L+1)/2 for each run.
console.log(0);

```

## Sample test cases

**Test 1**

Input:

```
7 2
abacaba
a b
```

Expected output:

```
12
```

