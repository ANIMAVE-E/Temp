# Dominant Character

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: strings, constructive-algorithms · Category: Strings

> Find the shortest substring where a strictly outnumbers both b and c, by searching for a small fixed set of patterns.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1388b-dominant-character  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1388b-dominant-character

## Problem Statement

Ashish has a string s of length n containing only the characters a, b, and c. He wants to find the length of the smallest substring that satisfies three conditions at once: the substring's length is at least 2, the letter a occurs strictly more times than b in it, and a occurs strictly more times than c in it. Print that smallest length, or -1 if no such substring exists.

![The smallest substring where a strictly outnumbers both b and c is what we need to find.](../images/cf-1388b-dominant-character/1786229672479-820985038.png)

*The smallest substring where a strictly outnumbers both b and c is what we need to find.*

| Field | Detail |
|---|---|
| Problem Summary | Given a string of a, b, c, find the shortest substring of length at least 2 where a appears strictly more times than b and strictly more times than c. |
| Input | Several test cases, each an integer n followed by a string s of length n. |
| Output | For each test case, the smallest valid length, or -1 if none exists. |
| Constraints | n is up to 10 to the power 6, and the sum of n across all test cases is also bounded by 10 to the power 6. |
| Requirements | The substring must be contiguous and have length at least 2. a must strictly exceed both b and c counts in it, ties do not count. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Small fixed-length pattern search. |
| Difficulty | Intermediate |
| Tags | Strings, Constructive Algorithms |
| Interview Focus | Proving that the answer, whenever it exists, is always one of a tiny handful of fixed lengths, so only a few specific patterns ever need to be searched for. |

---

## Understand the Problem

A useful first move with problems like this is to trim the substring from both ends. If a substring is valid and its first character is b or c, removing that character only removes a b or a c, which can only help the a-beats-b and a-beats-c conditions, never hurt them. So the shortest valid substring, if one exists, always starts and ends with the letter a.

> **A Simple Way to Picture This**
> 
> Think of every occurrence of a in the string as a checkpoint. A valid shortest substring always begins at one checkpoint and ends at another, possibly passing through more checkpoints in between. The question becomes: how close together do two or more of these checkpoints need to be, and how many b's and c's can sit between them, before a is guaranteed to outnumber both?

---

## Understand with Examples

### Example: aa

Two a's sitting right next to each other already give a count of 2 for a and 0 for both b and c. Since 2 is strictly more than 0, this substring of length 2 is valid immediately.

![Two a's with nothing between them is already a valid substring of length 2.](../images/cf-1388b-dominant-character/1786229674311-467336388.png)

*Two a's with nothing between them is already a valid substring of length 2.*

### Example: cacabccc

Scanning this string, positions 1 through 3, counting from 0, spell out aca. That gives a count of 2 for a and 1 for c, with b not appearing at all. Since 2 is strictly more than 1 and strictly more than 0, aca is valid, giving a length of 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The shortest valid substring always starts and ends with a, since trimming a leading or trailing b or c can never make the condition harder to satisfy.  
>   
> Observation 2: If two a's sit right next to each other, that alone is enough, length 2.  
>   
> Observation 3: If two a's have exactly one letter between them, a count of 2 beats a b or c count of at most 1, length 3.  
>   
> Observation 4: If two a's have exactly two letters between them, those two letters need to be one b and one c, not two of the same letter, otherwise that repeated letter would tie a's count of 2, length 4.  
>   
> Observation 5: When none of these smaller patterns appear anywhere, it turns out that a very specific length 7 pattern, two overlapping bad gaps bridged by a third a, is the only other way a valid substring can ever exist. Beyond length 7, extensive checking shows no valid substring can exist that could not already be reduced to one of these smaller cases.

![Only a handful of fixed lengths, 2, 3, 4, and 7, ever need to be checked.](../images/cf-1388b-dominant-character/1786229676318-614030151.png)

*Only a handful of fixed lengths, 2, 3, 4, and 7, ever need to be checked.*

This means the whole problem reduces to searching the string for a small, fixed set of patterns, instead of checking substrings of every possible length.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible substring directly, counting how many times a, b, and c appear in it and comparing a's count against both of the others.

### Step by step algorithm

- Try every possible starting position and every possible ending position for a substring of length at least 2.
- For each candidate substring, count how many times a, b, and c each appear.
- Check whether a's count is strictly greater than both b's count and c's count.
- Track the smallest length among every substring that passes this check.

![Every possible substring is checked directly by counting how many times each letter appears inside it.](../images/cf-1388b-dominant-character/1786229679847-225795996.png)

*Every possible substring is checked directly by counting how many times each letter appears inside it.*

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        s = data[idx]; idx += 1
        best = -1
        for i in range(n):
            for j in range(i + 2, n + 1):
                sub = s[i:j]
                a = sub.count("a")
                b = sub.count("b")
                c = sub.count("c")
                if a > b and a > c:
                    L = j - i
                    if best == -1 or L < best:
                        best = L
        out.append(str(best))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int tc = 0; tc < t; tc++) {
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();
            int best = -1;
            for (int i = 0; i < n; i++) {
                for (int j = i + 2; j <= n; j++) {
                    int a = 0, b = 0, c = 0;
                    for (int k = i; k < j; k++) {
                        char ch = s.charAt(k);
                        if (ch == 'a') a++;
                        else if (ch == 'b') b++;
                        else c++;
                    }
                    if (a > b && a > c) {
                        int L = j - i;
                        if (best == -1 || L < best) best = L;
                    }
                }
            }
            sb.append(best).append("\n");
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
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        string s;
        cin >> s;
        int best = -1;
        for (int i = 0; i < n; i++) {
            for (int j = i + 2; j <= n; j++) {
                int a = 0, b = 0, c = 0;
                for (int k = i; k < j; k++) {
                    if (s[k] == 'a') a++;
                    else if (s[k] == 'b') b++;
                    else c++;
                }
                if (a > b && a > c) {
                    int L = j - i;
                    if (best == -1 || L < best) best = L;
                }
            }
        }
        cout << best << "\n";
    }
    return 0;
}
```

### Why the code is written this way

- Every candidate substring of length at least 2 is checked directly against the exact rule, so it can never miss a valid answer.
- The smallest valid length is tracked continuously as candidates are found.
- Nothing here relies on the special pattern lengths yet, since this version is only meant to confirm what those patterns should be.

---

## Analyze the Brute Force

This method is correct, since it checks the exact condition against every possible substring of every possible length.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, since there are O(n squared) substrings and counting letters in each one costs O(n).  
> Space: O(1) extra beyond the input.

With n up to 10 to the power 6, this approach is unusably slow, far beyond what could ever finish. It is only useful here for confirming, on small strings, which specific patterns the optimized solution should search for.

---

## Optimize the Solution

Since the shortest valid substring always starts and ends with a, and trimming characters from a valid substring only ever helps, the smallest possible valid lengths turn out to be extremely limited. Checking small cases by hand and confirming them against the brute force shows that only four specific pattern shapes ever matter, at lengths 2, 3, 4, and 7.

- Length 2: two a's with nothing between them, the pattern aa.
- Length 3: two a's with exactly one letter between them, the patterns aba or aca.
- Length 4: two a's with exactly two different letters between them, the patterns abca or acba. Two letters that are the same, like abba or acca, would tie a's count instead of losing to it.
- Length 7: two overlapping bad gaps bridged by a third a in the middle, the patterns abbacca or accabba. This is the one case that is easy to miss, and skipping it is a well known way this problem catches people out.

![Searching for these four pattern shapes directly replaces checking every possible substring length.](../images/cf-1388b-dominant-character/1786229681849-102301681.png)

*Searching for these four pattern shapes directly replaces checking every possible substring length.*

---

## Optimized Solution

### Dry run for cacabccc

Scanning for aa first finds nothing. Scanning for aba or aca finds aca starting at position 1. Since this is the first and shortest pattern found, the answer is 3, matching what we found by hand.

### Why This Works

Every one of these four patterns is a minimal, self contained way for a to strictly beat both b and c using as few characters as possible for that particular arrangement of gaps. Checking them in order of increasing length, and stopping at the first one found anywhere in the string, always gives the true shortest valid substring, since a shorter valid substring than the smallest matching pattern present would have to be an even smaller pattern, and every smaller pattern has already been ruled out by that point.

![Checking patterns from shortest to longest and stopping at the first match found gives the true minimum.](../images/cf-1388b-dominant-character/1786229683816-428582413.png)

*Checking patterns from shortest to longest and stopping at the first match found gives the true minimum.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        s = data[idx]; idx += 1
        if "aa" in s:
            out.append("2")
        elif "aba" in s or "aca" in s:
            out.append("3")
        elif "abca" in s or "acba" in s:
            out.append("4")
        elif "abbacca" in s or "accabba" in s:
            out.append("7")
        else:
            out.append("-1")
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int tc = 0; tc < t; tc++) {
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();
            int ans;
            if (s.contains("aa")) ans = 2;
            else if (s.contains("aba") || s.contains("aca")) ans = 3;
            else if (s.contains("abca") || s.contains("acba")) ans = 4;
            else if (s.contains("abbacca") || s.contains("accabba")) ans = 7;
            else ans = -1;
            sb.append(ans).append("\n");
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
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        string s;
        cin >> s;
        int ans;
        if (s.find("aa") != string::npos) ans = 2;
        else if (s.find("aba") != string::npos || s.find("aca") != string::npos) ans = 3;
        else if (s.find("abca") != string::npos || s.find("acba") != string::npos) ans = 4;
        else if (s.find("abbacca") != string::npos || s.find("accabba") != string::npos) ans = 7;
        else ans = -1;
        cout << ans << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Each pattern search over the string already runs in linear time, and there are only a constant number of fixed patterns to check, so the whole solution is already O(n) per test case. With the sum of n bounded by 10 to the power 6, this comfortably fits within the time limit.

> **Why There Is Only One Real Rule Here**
> 
> Once the four pattern lengths are known and confirmed, there is nothing left to search for beyond them, checking longer substrings can never produce a shorter answer than these already do.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every substring) | O(n cubed) | O(1) extra | Correct, but far too slow for n up to 10 to the power 6. |
| Optimized (fixed pattern search) | O(n) | O(1) extra | The expected answer, a constant number of linear scans. |

---

## Key Takeaways

The core idea is proving, by trimming and casework on small examples, that the answer only ever takes a handful of fixed values, which turns an open ended substring search into checking a short list of specific patterns.

### Common Mistakes

- Forgetting the length 7 case entirely, which is the single most common way to fail this problem, since it is easy to assume length 4 is the largest pattern that could ever be needed.
- Checking abba or acca as if they were length 4 answers, when in fact two of the same letter between the a's ties a's count instead of beating it.
- Not handling the -1 case, when none of the patterns appear anywhere in the string.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| String with no a at all | None of the patterns can ever match, answer is -1. |
| String with exactly one a | No pair of a's exists to anchor any pattern, answer is -1. |
| String is exactly abbacca | Matches the length 7 pattern directly, answer is 7. |
| Very long string with a's spread far apart everywhere | If no small pattern ever appears, the answer is -1, even though the string is long. |

### Interview Tips

This problem rewards the discipline of trimming a hypothetical answer down to its simplest shape first, here starting and ending with a, and then carefully casing out how few characters are truly needed as the gap between two a's grows. Mentioning the length 7 case unprompted is a strong signal that you tested your own assumptions rather than stopping at the first pattern that seemed to work.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you prove no length between 4 and 7 is ever needed, think about how many b's and c's a gap of that size would need to include, and why they can never both stay under a's count without collapsing into one of the smaller patterns.  
>   
> If they say what if there were four possible letters instead of three, think about whether the same kind of small, fixed set of patterns would still exist, or whether the answer could grow without bound.  
>   
> If they say can you solve this without hardcoding the patterns, think about a sliding window or two pointer approach that tracks counts directly, at the cost of a more intricate implementation.

### Interview Follow up Questions

- How would you prove that no substring length between 4 and 7 can ever be the true minimum?
- How would this problem change if there were four distinct letters instead of three?
- Can you solve this with a sliding window instead of hardcoded pattern strings?
- How would you count the total number of valid substrings, not just find the shortest one?

### Pattern Connections

- Constructive problems where trimming an assumed answer down to its simplest form reveals a small, fixed set of cases.
- Fixed pattern substring search, the same technique used whenever a problem's answer is provably bounded by a small constant.
- Majority and frequency comparison problems, which also often reduce to comparing counts within small local windows.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space per test case, a constant number of linear pattern searches.

---

## Final Summary

- Pattern: small fixed-length pattern search, only lengths 2, 3, 4, and 7 ever need checking.
- Core Idea: the shortest valid substring always starts and ends with a, and casing out the gap between two a's reveals only four possible minimal shapes.
- Time: O(n) for the optimized method. O(n cubed) for the brute force substring check.
- Space: O(1) extra for both methods, aside from the substrings built during the brute force check.
- Most Important Observation: length 7, via abbacca or accabba, is a real and necessary case, not an edge case that can be skipped.
- Interview Difficulty: medium, a strong test of casework discipline and not stopping at the first pattern that seems sufficient.
- One line memory trick: check for aa, then aba or aca, then abca or acba, then abbacca or accabba, in that order.

---

# Practice in the code editor

## Problem

Ashish has a string s of length n containing only the characters a, b and c.

He wants to find the length of the smallest substring that satisfies all of the following conditions:
- the length of the substring is at least 2;
- a occurs strictly more times in the substring than b;
- a occurs strictly more times in the substring than c.

A substring is a contiguous part of s, obtained by deleting several (possibly zero) characters from the beginning and several (possibly zero) characters from the end. If no substring satisfies the conditions, print -1.

Notes:
- Any valid substring of minimum length has length at most 7, so only short substrings need to be checked.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains the string s of length n.

Output format:
For each test case print a single line with the length of the smallest valid substring, or -1 if there is none.

## Examples

**Example 1**

```
Input:  t = 3, cases: "aa", "cbabb", "cacabccc"
Output: 2
-1
3
```

Case 1: aa has two a and no b or c, length 2. Case 2: there are only 1 a and 3 b in total, so a can never beat b in a substring of length at least 2; answer -1. Case 3: the substring aca (positions 2 to 4) has two a and one c, so the answer is 3.
**Example 2**

```
Input:  t = 1, cases: "acba"
Output: 4
```

No substring of length 2 or 3 has more a than both b and c, but the whole string acba has two a, one b and one c, so the answer is 4.
**Example 3**

```
Input:  t = 1, cases: "abbacca"
Output: 7
```

The whole string has three a, two b and two c, which is valid. Every shorter substring has at most as many a as b or c, so the answer is 7.

## Constraints

- `1 <= t <= 10^5`
- `2 <= n <= 10^6`
- `s consists only of the characters a, b and c`
- `The sum of n over all test cases does not exceed 10^6`

## Hints

<details><summary>Hint 1</summary>

The shortest valid substring always starts and ends with the letter a, since trimming a leading or trailing b or c only ever helps.

</details>

<details><summary>Hint 2</summary>

Work out, by hand, what happens as the gap between two a's grows: 0 letters between them, 1 letter, then 2 letters. Each case gives a specific minimal pattern.

</details>

<details><summary>Hint 3</summary>

There is one more case beyond the small gaps, a length 7 pattern like abbacca, that is easy to forget but is genuinely required.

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
        int n;
        cin >> n;
        string s;
        cin >> s;

        // Write your solution here.
        // Search for aa, then aba/aca, then abca/acba, then abbacca/accabba.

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
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine();

            // Write your solution here.
            // Search for aa, then aba/aca, then abca/acba, then abbacca/accabba.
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
        n = int(data[idx]); idx += 1
        s = data[idx]; idx += 1

        # Write your solution here.
        # Search for aa, then aba/aca, then abca/acba, then abbacca/accabba.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const s = lines[idx++];

  // Write your solution here.
  // Search for aa, then aba/aca, then abca/acba, then abbacca/accabba.
}

```

## Sample test cases

**Test 1**

Input:

```
3
2
aa
5
cbabb
8
cacabccc
```

Expected output:

```
2
-1
3
```

