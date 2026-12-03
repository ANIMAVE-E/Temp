# Erase First or Second Letter

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: Strings, Combinatorics, Greedy · Category: CF combinatorics

> Count the distinct non-empty strings reachable by repeatedly removing the first or second character of a string.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1917b-erase-first-or-second-letter  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1917b-erase-first-or-second-letter

## 1. Problem Statement

Given a string s, repeatedly remove either its first character or its second character, in any order, any number of times, including zero times. Count how many distinct non-empty strings can be produced this way.

![Repeatedly trimming from the front two positions](../images/cf-1917b-erase-first-or-second-letter/1786228514458-662067437.png)

*Repeatedly trimming from the front two positions*

| Field | Detail |
|---|---|
| Problem Summary | Count the distinct non-empty strings reachable by repeatedly removing the first or second character of the current string. |
| Input | n, the length of s, followed by the string s of lowercase letters, across multiple test cases. |
| Output | For each test case, one integer, the count of distinct reachable non-empty strings. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 10^5, sum of n over all test cases at most 2*10^5. |
| Requirements | The original string itself counts, since applying zero operations is allowed. The empty string never counts. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Represent every reachable string with a compact state, then count distinct outcomes using a running distinct-character tally. |
| Difficulty | Medium |
| Tags | Strings, Combinatorics, Greedy, Prefix Scan |
| Interview Focus | Spotting the hidden structure of reachable strings instead of simulating an exponential search space. |

---

## 3. Understand the Problem

At each step there are two choices: drop the very first character, or keep the first character but drop the one right after it. After any sequence of such moves, the resulting string always looks like one leftover leading character, glued to some untouched suffix of the original string. That leftover leading character can come from anywhere before the suffix starts, which is the key structural fact that makes counting possible without simulating every path.

> **A Simple Way to Picture This**
> 
> Imagine reading the string with one finger held at some position as a bookmark, and everything from the bookmark onward stays intact as a tail. Before running the removals you also get to pick, from all the letters that came before the bookmark, exactly one of them to keep as a single leading letter glued onto that tail. Different choices of that one leading letter can give the same combined string if the letters happen to match.

---

## 4. Understand with Examples

### Example: s = aaaaa

Every character is the same letter, so no matter which leading letter is kept before a given tail, the resulting string looks identical. For each possible tail length, there is exactly one distinct string, giving 5 total, one for each length from 1 to 5.

![All characters equal, so only length matters](../images/cf-1917b-erase-first-or-second-letter/1786228516267-755971468.png)

*All characters equal, so only length matters*

### Example: s = ababa

Here the letters alternate between a and b. For a tail starting right after position b (rest-start), the leading letter can be chosen from any earlier position, and since both a and b appear among those earlier positions, two different distinct strings become possible for that tail length. Summing this over every tail length gives 9.

![Alternating letters create more distinct combinations](../images/cf-1917b-erase-first-or-second-letter/1786228518015-455109890.png)

*Alternating letters create more distinct combinations*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Removing the first character never changes the tail identity, it just shifts which character becomes the new leading one.  
>   
> Observation 2: Removing the second character keeps the same leading character but shrinks the tail by one from the front.  
>   
> Observation 3: Because of this, every reachable string is exactly one leading character taken from some earlier position, followed by a fixed suffix starting at some later position.  
>   
> Observation 4: For a suffix that starts at position b, the leading character can be any of the first b characters of the string, so the number of distinct strings for that suffix equals the number of distinct letters among the first b characters.

![Every reachable string is one leading letter plus a fixed suffix](../images/cf-1917b-erase-first-or-second-letter/1786228519967-341630445.png)

*Every reachable string is one leading letter plus a fixed suffix*

This means the whole problem reduces to scanning the string once, and for every prefix length, counting how many distinct letters have appeared so far, then summing all of those counts.

---

## 6. Brute Force Solution

The most direct way to solve this is to simulate the process exactly as described, generating every reachable string layer by layer and collecting them in a set to avoid duplicates.

### Step by step algorithm

- Start with a set containing just the original string s.
- Repeatedly take every string currently in the frontier and apply both possible removals to it.
- Add any newly produced non-empty string to the overall collected set.
- Stop once a full round produces nothing new.
- The answer is the size of the collected set.

![Layer by layer simulation collecting every result](../images/cf-1917b-erase-first-or-second-letter/1786228521635-451687692.png)

*Layer by layer simulation collecting every result*

**python**

```python
def count_distinct(s):
    # brute force: BFS over all reachable strings by simulating both operations
    seen = {s}
    frontier = {s}
    while frontier:
        nxt = set()
        for cur in frontier:
            if len(cur) >= 1:
                a = cur[1:]                 # remove the first character
                if a:
                    nxt.add(a)
            if len(cur) >= 2:
                b = cur[0] + cur[2:]         # remove the second character
                if b:
                    nxt.add(b)
        nxt -= seen
        seen |= nxt
        frontier = nxt
    return len(seen)


t = int(input())
for _ in range(t):
    n = int(input())
    s = input().strip()
    print(count_distinct(s))
```

**java**

```java
import java.util.*;

public class Main {
    static int countDistinct(String s) {
        // brute force: BFS over all reachable strings (small n only, this is O(2^n) in the worst case)
        Set<String> seen = new HashSet<>();
        seen.add(s);
        Set<String> frontier = new HashSet<>();
        frontier.add(s);
        while (!frontier.isEmpty()) {
            Set<String> nxt = new HashSet<>();
            for (String cur : frontier) {
                if (cur.length() >= 1) {
                    String a = cur.substring(1);
                    if (!a.isEmpty()) nxt.add(a);
                }
                if (cur.length() >= 2) {
                    String b = cur.charAt(0) + cur.substring(2);
                    if (!b.isEmpty()) nxt.add(b);
                }
            }
            nxt.removeAll(seen);
            seen.addAll(nxt);
            frontier = nxt;
        }
        return seen.size();
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            String s = sc.next();
            sb.append(countDistinct(s)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countDistinct(string s) {
    // brute force: BFS over all reachable strings (small n only)
    set<string> seen;
    seen.insert(s);
    set<string> frontier;
    frontier.insert(s);
    while (!frontier.empty()) {
        set<string> nxt;
        for (auto& cur : frontier) {
            if (cur.size() >= 1) {
                string a = cur.substr(1);
                if (!a.empty()) nxt.insert(a);
            }
            if (cur.size() >= 2) {
                string b = cur.substr(0, 1) + cur.substr(2);
                if (!b.empty()) nxt.insert(b);
            }
        }
        set<string> fresh;
        for (auto& x : nxt) if (!seen.count(x)) fresh.insert(x);
        for (auto& x : fresh) seen.insert(x);
        frontier = fresh;
    }
    return (int)seen.size();
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; string s;
        cin >> n >> s;
        cout << countDistinct(s) << "\n";
    }
}
```

### Why the code is written this way

- A set is used throughout so identical strings reached through different removal sequences are only counted once.
- The frontier only contains strings discovered in the previous round, so already processed strings are never expanded again.
- This approach mirrors the problem statement literally, which makes it easy to trust for small inputs, but its string count can grow exponentially with n.

---

## 7. Analyze the Brute Force

This solution works because it exhaustively simulates every removal sequence, so no reachable string can be missed. Using a set also guarantees duplicates are automatically collapsed.

> **Time and Space Complexity**
> 
> Time: exponential in the worst case, since the number of distinct strings itself can be close to O(n^2), and each one may be rebuilt multiple times before being deduplicated.  
> Space: O(n^2) in the worst case, to store every distinct string produced.

Limitation: this approach only works for very small n. With n up to 10^5, storing and comparing full strings for every reachable state is far too slow and memory heavy.

---

## 8. Optimize the Solution

The key insight is that every reachable string has a very specific shape, one leading character taken from before some position b, followed by the fixed suffix starting at b. That means the strings never need to be built explicitly, only counted using the number of distinct letters available for each choice of b.

- Scan the string once from left to right.
- Maintain a running set of which letters have appeared so far.
- At each position, treat the current prefix as ending the choices for the leading character, and add the size of the running distinct-letter set to the total.
- After the scan finishes, the total is the final answer.

---

## 9. Optimized Solution

### Dry run for s = ababa

Position 1 sees 'a', distinct count becomes 1, total becomes 1. Position 2 sees 'b', distinct count becomes 2, total becomes 3. Position 3 sees 'a' again, distinct count stays 2, total becomes 5. Position 4 sees 'b' again, distinct count stays 2, total becomes 7. Position 5 sees 'a' again, distinct count stays 2, total becomes 9. Final answer is 9.

### Why This Works

Every prefix length b corresponds to exactly one possible tail, the suffix starting right after that prefix, and the number of distinct strings using that tail is exactly the number of distinct letters seen in the prefix. Summing across every prefix length covers every possible tail exactly once, giving the full count with no overcounting.

![One pass tracking distinct letters and accumulating the total](../images/cf-1917b-erase-first-or-second-letter/1786228523537-78001629.png)

*One pass tracking distinct letters and accumulating the total*

### Code walkthrough

**python**

```python
def count_distinct(s):
    seen = set()
    total = 0
    for ch in s:
        seen.add(ch)                # track every character type seen so far
        total += len(seen)          # add the current distinct-character count
    return total


t = int(input())
for _ in range(t):
    n = int(input())
    s = input().strip()
    print(count_distinct(s))
```

**java**

```java
import java.util.*;

public class Main {
    static long countDistinct(String s) {
        Set<Character> seen = new HashSet<>();
        long total = 0;
        for (char ch : s.toCharArray()) {
            seen.add(ch);                 // track every character type seen so far
            total += seen.size();         // add the current distinct-character count
        }
        return total;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            String s = sc.next();
            sb.append(countDistinct(s)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countDistinct(const string& s) {
    bool seen[26] = {false};
    int distinctCount = 0;
    long long total = 0;
    for (char ch : s) {
        int idx = ch - 'a';
        if (!seen[idx]) {
            seen[idx] = true;
            distinctCount++;             // a brand new character type appeared
        }
        total += distinctCount;          // add the current distinct-character count
    }
    return total;
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; string s;
        cin >> n >> s;
        cout << countDistinct(s) << "\n";
    }
}
```

---

## 10. Further Optimization (If Possible)

This solution already runs in a single linear pass with constant work per character, since the alphabet only has 26 letters. There is nothing meaningful left to optimize.

> **Further Optimization**
> 
> Using a fixed size boolean array of 26 slots instead of a general purpose set for tracking seen letters avoids hashing overhead entirely.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | Exponential, only viable for tiny n | O(n^2) strings stored | Use only to explain the problem out loud, never as the real answer. |
| Optimized | O(n) per test case | O(1) extra space beyond the input, since the alphabet is fixed size | This is the version to present in an interview. |

---

## 12. Key Takeaways

The hardest part of this problem is realizing that reachable strings collapse into a simple leading-character-plus-suffix shape. Once that structure is clear, the counting itself is a one line running tally.

### Common Mistakes

- Trying to simulate every removal sequence directly, which is far too slow for the given constraints.
- Forgetting that the original string itself, with zero operations applied, is one of the valid results.
- Counting the same leading character twice at a given prefix length instead of using a distinct-letter set.

### Edge Cases

| Case | Behavior |
|---|---|
| n = 1 | Only the single character itself is reachable, answer is 1. |
| All characters identical | Only one distinct string per length exists, so the answer equals n. |
| All characters distinct | Every prefix adds its full length to the distinct-letter count, giving the maximum possible total. |

### Interview Tips

Walk through a tiny example by hand first, listing the reachable strings, before jumping to the formula. Interviewers want to see the structural insight, not just the final one-liner.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says count distinct outcomes of repeatedly trimming from the front of a string, think about what shape the final string always takes, rather than simulating every path.

### Interview Follow up Questions

- How would you adapt this if removals could also happen from the back of the string?
- Can you prove that every pair of prefix length and leading letter choice is actually reachable?
- How would the answer change if the alphabet were much larger than 26 letters?

### Pattern Connections

- Similar to counting distinct subsequences problems that use a running seen-so-far state.
- Related to prefix based counting techniques seen in distinct substrings and sliding window distinct count problems.

> **Complexity Summary**
> 
> Brute force is exponential time and quadratic space, the optimized approach is O(n) time and O(1) extra space.

---

## 13. Final Summary

- Pattern: reduce reachable strings to a leading character plus a fixed suffix, then count with a running distinct tally.
- Core Idea: for each prefix length, the number of new distinct strings equals the number of distinct letters seen so far in that prefix.
- Time: O(n) per test case.
- Space: O(1) extra space, since the alphabet is fixed size.
- Most Important Observation: any reachable string is exactly one earlier character glued onto a fixed suffix.
- Interview Difficulty: Medium.
- Memory Trick: one leading letter, one untouched tail, sum the running distinct-letter count.

---

# Practice in the code editor

## Problem

You are given a string s of length n. You may apply the following two operations any number of times, in any order:
- remove the first character of s;
- remove the second character of s.

Each operation is applied to the current string, so after a removal the remaining characters shift and a different character becomes first or second. The second operation needs the string to have at least two characters.

Count how many distinct non-empty strings can be obtained by applying some sequence of these operations to s (applying no operation at all is allowed, so s itself always counts). Two strings are distinct if they differ as strings, regardless of how they were produced.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains an integer n, the length of the string, and the second contains the string s of n lowercase English letters.

Output format: For each test case print one line with a single integer, the number of distinct non-empty strings that can be obtained.

## Examples

**Example 1**

```
Input:  t = 1
n = 3, s = "abc"
Output: 6
```

From "abc" we can get "bc" (remove the first character) and "ac" (remove the second). From "bc" we get "c" and "b", and from "ac" we get "c" and "a". The distinct non-empty strings are abc, bc, ac, a, b and c, so the answer is 6.
**Example 2**

```
Input:  t = 5
n = 5, s = "aaaaa"
n = 1, s = "z"
n = 5, s = "ababa"
n = 14, s = "bcdaaaabcdaaaa"
n = 20, s = "abcdefghijklmnopqrst"
Output: 5
1
9
50
210
```

For "aaaaa" every obtainable string is a run of a, of length 1 to 5, giving 5 strings. For "z" only "z" itself can be obtained. The other answers are 9, 50 and 210.
**Example 3**

```
Input:  t = 1
n = 1, s = "q"
Output: 1
```

No operation can produce a different non-empty string, so only "q" counts.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^5`
- `s consists of lowercase English letters`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Every reachable string ends up as one leading character glued to a fixed suffix of the original string.

</details>

<details><summary>Hint 2</summary>

For a suffix starting at position b, the leading character can be any of the first b characters.

</details>

<details><summary>Hint 3</summary>

Track a running set of distinct letters seen so far while scanning left to right, and sum its size at every position.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Read t test cases. For each, read n and the string s.
    // Count the distinct non-empty strings reachable by repeatedly
    // removing the first or second character of the current string.
    // TODO: implement
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Read t test cases. For each, read n and the string s.
        // Count the distinct non-empty strings reachable by repeatedly
        // removing the first or second character of the current string.
        // TODO: implement
    }
}
```

**python**

```python
def solve():
    # Read t test cases. For each, read n and the string s.
    # Count the distinct non-empty strings reachable by repeatedly
    # removing the first or second character of the current string.
    # TODO: implement
    pass


solve()
```

**javascript**

```javascript
// Read t test cases. For each, read n and the string s.
// Count the distinct non-empty strings reachable by repeatedly
// removing the first or second character of the current string.
// TODO: implement
```

## Sample test cases

**Test 1**

Input:

```
5
5
aaaaa
1
z
5
ababa
14
bcdaaaabcdaaaa
20
abcdefghijklmnopqrst
```

Expected output:

```
5
1
9
50
210
```

