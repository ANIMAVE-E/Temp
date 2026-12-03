# Diverse Substring

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, constructive-algorithms · Category: Strings

> Find any diverse substring using a single scan for differing neighbors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1223b-diverse-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1223b-diverse-substring

## Problem Statement

You are given a string s made of n lowercase Latin letters. A substring is any continuous stretch of letters from s. Call a string of length L diverse if no single letter appears strictly more than L over 2 times in it. Find any diverse substring of s, or report that none exists. You do not need to find the longest or shortest one, any valid diverse substring is accepted.

![A diverse substring never lets one letter take up more than half of it.](../images/cf-1223b-diverse-substring/1786229081066-132343909.png)

*A diverse substring never lets one letter take up more than half of it.*

| Field | Detail |
|---|---|
| Problem Summary | Given a string of lowercase letters, find any contiguous substring where no letter appears more than half the substring's length. Report NO if none exists. |
| Input | An integer n, then a string of n lowercase Latin letters. |
| Output | YES and any diverse substring, or NO if none exists. |
| Constraints | n is between 1 and 1000. |
| Requirements | The substring must be contiguous. Any valid diverse substring is accepted, it does not need to be the longest or shortest. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two-character window check. |
| Difficulty | Beginner |
| Tags | Strings, Constructive Algorithms |
| Interview Focus | Realizing that the smallest possible diverse substring, length 2 with two different letters, already answers the whole question. |

---

## Understand the Problem

A substring of length 2 with two different letters is automatically diverse, since each letter appears exactly once and 1 is not more than 2 over 2, which is 1. So the question quietly becomes much smaller than it first looks: does the string contain any two neighboring letters that differ?

> **A Simple Way to Picture This**
> 
> Walk along the string comparing each letter to the one right after it. The moment you find a spot where they are different, you already have your answer, those two letters form a diverse substring on their own. If every single neighboring pair is the same letter, the whole string is just one letter repeated, and no diverse substring can ever exist.

---

## Understand with Examples

### Example: codeforces

Looking at the very first two letters, c and o, they are different from each other. That alone is enough, co is a diverse substring of length 2, since c appears once and o appears once, and neither exceeds 2 over 2, which is 1.

![The first differing neighboring pair, c and o, already forms a diverse substring.](../images/cf-1223b-diverse-substring/1786229083381-395194228.png)

*The first differing neighboring pair, c and o, already forms a diverse substring.*

### Example: aaaaa

Every letter here is a. Comparing any letter to its neighbor always gives a matched pair, a and a. Since the entire string is one repeated letter, no substring of any length can ever avoid having that letter appear more than half the time. The answer is NO.

![A string of one repeated letter can never contain a diverse substring.](../images/cf-1223b-diverse-substring/1786229085760-624470418.png)

*A string of one repeated letter can never contain a diverse substring.*

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The shortest possible diverse string has length 2, since length 1 always fails, one letter appearing once out of one is always more than 1 over 2.  
>   
> Observation 2: A length 2 substring is diverse exactly when its two letters are different.  
>   
> Observation 3: If any two neighboring letters in s differ, we immediately have a valid answer and can stop looking.  
>   
> Observation 4: If no two neighboring letters ever differ, every letter in the string is identical, and no substring of any length can be diverse.

![A single left to right scan for one differing neighboring pair decides the whole answer.](../images/cf-1223b-diverse-substring/1786229088549-936188375.png)

*A single left to right scan for one differing neighboring pair decides the whole answer.*

This means the whole problem reduces to a single scan, comparing each letter only to the one right after it.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible substring directly, counting how many times each letter appears inside it and comparing the largest count against half the substring's length.

### Step by step algorithm

- Try every possible starting position and every possible ending position for a substring.
- For each candidate substring, count how many times each letter appears inside it.
- Check whether the largest of those counts is more than half the substring's length.
- The first substring that passes this check is a valid diverse substring.

![Every possible substring is checked directly by counting letter frequencies inside it.](../images/cf-1223b-diverse-substring/1786229091372-938075138.png)

*Every possible substring is checked directly by counting letter frequencies inside it.*

**python**

```python
def main():
    n = int(input())
    s = input()
    for i in range(n):
        for j in range(i + 1, n + 1):
            sub = s[i:j]
            L = len(sub)
            counts = {}
            for ch in sub:
                counts[ch] = counts.get(ch, 0) + 1
            if max(counts.values()) * 2 <= L:
                print("YES")
                print(sub)
                return
    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        String s = sc.nextLine();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j <= n; j++) {
                String sub = s.substring(i, j);
                int L = sub.length();
                int[] counts = new int[26];
                for (char c : sub.toCharArray()) counts[c - 'a']++;
                int mx = 0;
                for (int c : counts) mx = Math.max(mx, c);
                if (mx * 2 <= L) {
                    System.out.println("YES");
                    System.out.println(sub);
                    return;
                }
            }
        }
        System.out.println("NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j <= n; j++) {
            string sub = s.substr(i, j - i);
            int L = sub.size();
            int counts[26] = {0};
            for (char c : sub) counts[c - 'a']++;
            int mx = *max_element(counts, counts + 26);
            if (mx * 2 <= L) {
                cout << "YES\n" << sub << "\n";
                return 0;
            }
        }
    }
    cout << "NO\n";
    return 0;
}
```

### Why the code is written this way

- Every candidate substring is checked directly against the exact diversity rule, so it can never miss a valid answer.
- The frequency count uses a fresh table for every substring, since a different substring can have a completely different letter distribution.
- The search stops the moment a valid substring is found, since any valid answer is accepted.

---

## Analyze the Brute Force

This method is correct, since it checks the exact diversity condition against every possible substring before giving up.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, since there are O(n squared) substrings and counting letters in each one costs O(n).  
> Space: O(1) extra beyond the input, aside from the small fixed size frequency table.

With n up to 1000, this cubic approach can run into tens of millions to billions of character operations in the worst case, which is far too slow. It also does a lot of repeated counting work that a much smaller check can avoid entirely.

---

## Optimize the Solution

Since any two neighboring letters that differ already form a diverse substring on their own, we never need to look at anything longer than length 2. Scan the string once, and the moment two neighboring letters differ, stop and report them.

- Walk through the string from left to right, stopping one letter before the end.
- Compare each letter to the letter directly after it.
- The moment they differ, those two letters are the answer.
- If the scan finishes with no differing pair found, the string is made of one repeated letter, so report NO.

---

## Optimized Solution

### Dry run for codeforces

Position 0 holds c and position 1 holds o. They differ immediately, so the scan stops right away and reports co as the diverse substring, matching what we found by hand.

### Why This Works

A length 2 substring with two different letters is diverse by definition, since neither letter can appear more than once in it, and 1 is never more than 2 over 2. So finding the very first differing neighboring pair is guaranteed to produce a valid, diverse substring the instant one exists anywhere in the string. If no such pair exists, every letter in the string is identical, which makes every possible substring fail the diversity rule.

![The scan stops at the first differing neighboring pair, and that pair alone is diverse.](../images/cf-1223b-diverse-substring/1786229094078-493610824.png)

*The scan stops at the first differing neighboring pair, and that pair alone is diverse.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    s = input()
    for i in range(n - 1):
        if s[i] != s[i + 1]:
            print("YES")
            print(s[i] + s[i + 1])
            return
    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        String s = sc.nextLine();
        for (int i = 0; i < n - 1; i++) {
            if (s.charAt(i) != s.charAt(i + 1)) {
                System.out.println("YES");
                System.out.println("" + s.charAt(i) + s.charAt(i + 1));
                return;
            }
        }
        System.out.println("NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;
    for (int i = 0; i + 1 < n; i++) {
        if (s[i] != s[i + 1]) {
            cout << "YES\n" << s[i] << s[i + 1] << "\n";
            return 0;
        }
    }
    cout << "NO\n";
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized method already looks at each letter a constant number of times and stops the instant it finds an answer, so there is no algorithmic work left to remove. This is already the fastest possible way to solve this problem, since even reading the string itself takes O(n) time.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem collapses to a single yes or no question, does any neighboring pair of letters differ. There is nothing left to combine or simplify, the single pass check is already the simplest correct method.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every substring) | O(n cubed) | O(1) extra | Correct, but far too slow for n up to 1000. |
| Optimized (adjacent pair scan) | O(n) | O(1) extra | The expected answer, a single clean pass through the string. |

---

## Key Takeaways

The core idea is realizing that the smallest possible diverse substring, length 2 with two different letters, is enough to answer the whole question, so there is never a need to look at longer substrings.

### Common Mistakes

- Searching over every possible substring length instead of realizing length 2 is always enough whenever a diverse substring exists at all.
- Forgetting the NO case, when the entire string is one repeated letter and no diverse substring can exist.
- Miscounting the diversity rule, the limit is strictly more than L over 2, not more than or equal to it.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | A single letter, no neighboring pair exists to compare, answer is NO. |
| Entire string is one repeated letter | No neighboring pair ever differs, answer is NO. |
| First two letters already differ | The scan finds the answer immediately at the very first comparison. |
| Only the last two letters differ | The scan checks every earlier pair first, then finds the answer at the end. |

### Interview Tips

This problem rewards noticing that the problem's own definition of diverse, more than half the length, is easiest to satisfy at the smallest possible length. Once you see that length 2 with two different letters always works, the rest is a simple linear scan.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you find the longest diverse substring instead, think about why that is a much harder problem, since it needs tracking frequency counts over a growing window rather than just comparing neighbors.  
>   
> If they say what if the alphabet only had two letters, think about whether the same neighboring pair logic still applies, it does, since the argument never depended on how many distinct letters exist.  
>   
> If they say can you do this without extra space, think about scanning the input string in place without building any new substrings until the very last step.

### Interview Follow up Questions

- How would you find the longest diverse substring instead of any diverse substring?
- How would you count the total number of diverse substrings in the string?
- What is the smallest possible diverse substring length, and why can the answer never need to check anything longer?
- How would the solution change if the string could contain uppercase and lowercase letters as distinct characters?

### Pattern Connections

- Any problem where checking the smallest possible instance of a structure is enough to answer a broader existence question.
- Neighboring pair scans, the same technique used in run length and local comparison problems.
- Constructive problems where building one small, provably valid answer is easier than searching for an optimal one.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass that stops the moment it finds a differing neighboring pair.

---

## Final Summary

- Pattern: two-character window check, no need to examine longer substrings.
- Core Idea: any two neighboring letters that differ already form a diverse substring, so scan for the first such pair.
- Time: O(n) for the optimized method. O(n cubed) for the brute force substring check.
- Space: O(1) extra for the optimized method, O(1) extra for the brute force method as well, aside from the substrings themselves.
- Most Important Observation: the smallest possible diverse string, length 2, is always enough whenever any diverse substring exists at all.
- Interview Difficulty: easy, a clean example of shrinking a search space down to its smallest meaningful case.
- One line memory trick: two different neighbors are already diverse.

---

# Practice in the code editor

## Problem

You are given a string s consisting of n lowercase Latin letters. A substring of s is a contiguous segment of letters of s. For example, "defor" is a substring of "codeforces", while "fors" is not. The length of a substring is the number of letters in it.

A string of length L is called diverse if no letter appears in it strictly more than L / 2 times. For example, "abc" and "iltlml" are diverse, while "aab" and "zz" are not.

Find any diverse substring of s or report that there is none. It is not required to maximize or minimize its length.

Codeforces accepts any diverse substring, but this judge compares your output with one fixed answer, so print exactly this one: the two-letter substring s_i s_{i+1} for the smallest i with s_i != s_{i+1}. Such a pair is always diverse, since each of its letters appears once. If all letters of s are equal, every substring consists of one repeated letter, so no diverse substring exists.

Input format: The first line contains an integer n. The second line contains the string s of n lowercase Latin letters.

Output format: Print NO if there is no diverse substring. Otherwise print YES on the first line and the substring on the second line.

## Examples

**Example 1**

```
Input:  n = 10, s = "codeforces"
Output: YES
co
```

The first two letters 'c' and 'o' differ, so "co" is the first pair of different adjacent letters. Each letter appears once, which is not more than 2 / 2 = 1.
**Example 2**

```
Input:  n = 5, s = "aaaaa"
Output: NO
```

Every substring consists only of the letter 'a', which appears L times, more than L / 2, so no substring is diverse.
**Example 3**

```
Input:  n = 6, s = "aabbcc"
Output: YES
ab
```

s_1 = s_2 = 'a', and the first pair of different adjacent letters is s_2 s_3 = "ab".

## Constraints

- `1 <= n <= 1000`
- `s consists of exactly n lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

A substring of length 2 with two different letters is always diverse, since neither letter can appear more than once.

</details>

<details><summary>Hint 2</summary>

Scan the string once, comparing each letter to the one right after it.

</details>

<details><summary>Hint 3</summary>

The moment two neighboring letters differ, print them as the answer. If none ever differ, the whole string is one repeated letter, print NO.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;

    // Write your solution here.
    // Scan for the first pair of neighboring letters that differ.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        String s = sc.nextLine();

        // Write your solution here.
        // Scan for the first pair of neighboring letters that differ.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input()

    # Write your solution here.
    # Scan for the first pair of neighboring letters that differ.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1];

// Write your solution here.
// Scan for the first pair of neighboring letters that differ.

```

## Sample test cases

**Test 1**

Input:

```
10
codeforces
```

Expected output:

```
YES
co
```
**Test 2**

Input:

```
5
aaaaa
```

Expected output:

```
NO
```

