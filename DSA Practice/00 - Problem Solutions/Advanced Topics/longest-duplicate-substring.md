# Longest Duplicate Substring

Difficulty: **Advanced** · Level 1 · 13 min read · Tags: binary-search, rolling-hash, string · Category: Advanced Topics

> Brute force to optimized: checking every length with direct substring comparison versus binary searching the length and testing each with a rolling hash.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-duplicate-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-duplicate-substring

## 1. Problem Statement

**Problem Summary:** Given a string s of lowercase letters, return the longest substring that occurs at least twice in s (at different starting positions), or an empty string if no substring repeats.

![](../images/longest-duplicate-substring/1785406331930-624290536.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a lowercase string |
| Output | The longest substring appearing at least twice, or an empty string |
| Goal | Find this efficiently, since checking every possible substring pair directly is far too slow |
| Constraints | 2 <= s.length <= 30000; s consists of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| If a duplicate substring of length L exists, a duplicate of every SHORTER length also exists (a substring of it) | A monotonic property, meaning binary search on the length is possible |
| For a fixed length, checking every substring of that length for a repeat needs to be fast | A rolling hash (Rabin-Karp), computing each substring's hash in O(1) as the window slides |

---

## 3. Understand the Problem

Find the single longest substring of s that appears in at least two different places (their starting positions must differ, though the substrings themselves could technically overlap).

> **Analogy: Finding the Longest Repeated Phrase in a Long Text**
> 
> Picture searching a long document for the longest phrase that appears more than once anywhere in it, whether the two occurrences are close together or far apart.

![](../images/longest-duplicate-substring/1785406333731-284189655.png)

*If a length-L duplicate exists, shorter duplicates exist too, enabling binary search*

---

## 4. Understand with Examples

### Example: s = "banana"

The substring "ana" appears twice (at index 1 and index 3), and is the longest such repeated substring.

### Example: s = "abcd"

No substring of any length repeats, so the answer is an empty string.

---

## 5. How Should We Think?

Before comparing every pair of substrings directly, notice that the existence of a duplicate substring is a MONOTONIC property in its length: if a duplicate of length L exists, a duplicate of any shorter length also exists (just take a piece of it).

> 💡 **Building the Intuition**
> 
> Observation 1: The question "does a duplicate substring of length L exist" has a yes/no answer that flips at most once as L increases, from "yes" for all small L up to some maximum, to "no" beyond it.  
>   
> Observation 2: This monotonic structure means binary search can find the largest L for which the answer is "yes," instead of checking every length one at a time.  
>   
> Observation 3: For a fixed length L, checking every substring of that length for a duplicate can be done efficiently with a rolling hash, computing each substring's hash incrementally in O(1) per position instead of re-hashing from scratch.  
>   
> Observation 4: Because hash collisions are possible (different substrings occasionally hashing to the same value), any hash match found must be verified by comparing the actual substrings before accepting it.

This leads to binary searching the answer's length, and for each candidate length, using a rolling hash to check in O(n) whether some substring of that length repeats.

---

## 6. Brute Force Solution

Try candidate lengths from longest to shortest, and for each length, directly compare every substring of that length against every other, stopping at the first length where a duplicate is found.

### Step by step algorithm

- For length L from n minus 1 down to 1, check every pair of substrings of length L for equality.
- The first length where any pair matches gives the answer.
- If no length has any matching pair, the answer is an empty string.

![](../images/longest-duplicate-substring/1785406335199-734646847.png)

*Brute force flow: for each length, directly compare every pair of substrings*

**python**

```python
def longest_dup_substring(s):
    n = len(s)
    for length in range(n - 1, 0, -1):              # try longest length first
        seen = set()
        for start in range(n - length + 1):
            sub = s[start:start + length]
            if sub in seen:                              # direct string comparison via a set
                return sub
            seen.add(sub)
    return ''
```

**java**

```java
import java.util.*;

public class Main {
    static String longestDupSubstring(String s) {
        int n = s.length();
        for (int length = n - 1; length >= 1; length--) {   // try longest length first
            Set<String> seen = new HashSet<>();
            for (int start = 0; start + length <= n; start++) {
                String sub = s.substring(start, start + length);
                if (!seen.add(sub)) return sub;                  // direct string comparison via a set
            }
        }
        return "";
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestDupSubstring(string s) {
    int n = s.size();
    for (int length = n - 1; length >= 1; length--) {       // try longest length first
        unordered_set<string> seen;
        for (int start = 0; start + length <= n; start++) {
            string sub = s.substr(start, length);
            if (!seen.insert(sub).second) return sub;             // direct string comparison via a set
        }
    }
    return "";
}
```

### Why the code is written this way

- Every candidate length is checked completely, from longest to shortest, stopping only once a duplicate is actually found.
- Substrings are compared directly (via a set of full strings), which itself costs O(length) per insertion or comparison.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n cubed) in the worst case, up to n lengths, each needing O(n) substrings compared at O(n) cost per substring.  
> **Space:** O(n squared), storing many substrings, each up to length n.

**Limitation:** comparing full substrings directly, and checking every length one at a time from the top, is far too slow for strings up to 30000 characters; both the per-substring cost and the number of lengths checked need to shrink.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every length linearly, and comparing full substrings, is wasteful: the yes/no answer for "does a duplicate of length L exist" is monotonic in L, so binary search finds the boundary far faster than checking every length; and comparing SUBSTRINGS directly costs O(length) each, when a HASH comparison can be O(1).  
>   
> What replaces full substring comparison: a rolling hash (Rabin-Karp), where sliding the window by one position updates the hash in O(1), instead of re-hashing (or re-comparing) the whole substring.  
>   
> How to handle hash collisions safely: whenever two substrings' hashes match, verify they are ACTUALLY equal before accepting the match, since different substrings can rarely collide to the same hash value.  
>   
> The core idea: binary search the candidate length; for each candidate, slide a rolling hash across the string once, checking a hash-based set for repeats (verified against collisions), to test that length in O(n).

Binary search on the duplicate length L, from 1 to n minus 1. For each candidate L, compute a rolling hash for every length-L substring in a single O(n) pass, checking a hashmap for a repeated hash value (verifying the actual substrings match, to rule out collisions). If a duplicate is found at length L, remember it and try a longer length; otherwise, try a shorter one.

---

## 9. Optimized Solution

### Dry run for s = "banana"

| Candidate length tried | Duplicate found? | Next step |
|---|---|---|
| 3 | yes, "ana" at indices 1 and 3 | try a longer length |
| 4 or 5 | no | shrink back down |
| Converged at 3 | - | answer: "ana" |

![](../images/longest-duplicate-substring/1785406336570-139375191.png)

*Optimized flow: binary search the length, verify with a rolling hash each time*

**python**

```python
def longest_dup_substring(s):
    n = len(s)
    nums = [ord(c) - 97 for c in s]
    MOD = (1 << 61) - 1
    BASE = 26

    def search(length):
        h = 0
        power = 1
        for i in range(length):
            h = (h * BASE + nums[i]) % MOD
            if i < length - 1:
                power = (power * BASE) % MOD
        seen = {h: [0]}
        for start in range(1, n - length + 1):
            h = (h - nums[start - 1] * power) % MOD              # remove the leaving character
            h = (h * BASE + nums[start + length - 1]) % MOD        # add the entering character
            if h in seen:
                for idx in seen[h]:
                    if s[idx:idx + length] == s[start:start + length]:    # verify against collisions
                        return start
                seen[h].append(start)
            else:
                seen[h] = [start]
        return -1

    lo, hi = 1, n - 1
    result_start, result_len = -1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        idx = search(mid)
        if idx != -1:
            result_start, result_len = idx, mid
            lo = mid + 1                          # this length works, try longer
        else:
            hi = mid - 1                            # try shorter
    return s[result_start:result_start + result_len] if result_len > 0 else ''
```

**java**

```java
import java.util.*;

public class Main {
    static int n;
    static long[] nums;
    static final long MOD = (1L << 61) - 1;
    static final long BASE = 26;

    static int search(String s, int length) {
        long h = 0, power = 1;
        for (int i = 0; i < length; i++) {
            h = (h * BASE + nums[i]) % MOD;
            if (i < length - 1) power = (power * BASE) % MOD;
        }
        Map<Long, List<Integer>> seen = new HashMap<>();
        seen.computeIfAbsent(h, k -> new ArrayList<>()).add(0);
        for (int start = 1; start + length <= n; start++) {
            h = ((h - nums[start - 1] * power) % MOD + MOD) % MOD;   // remove leaving character
            h = (h * BASE + nums[start + length - 1]) % MOD;           // add entering character
            if (seen.containsKey(h)) {
                for (int idx : seen.get(h)) {
                    if (s.substring(idx, idx + length).equals(s.substring(start, start + length))) return start;  // verify
                }
                seen.get(h).add(start);
            } else {
                seen.computeIfAbsent(h, k -> new ArrayList<>()).add(start);
            }
        }
        return -1;
    }

    static String longestDupSubstring(String s) {
        n = s.length();
        nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = s.charAt(i) - 'a';
        int lo = 1, hi = n - 1, resStart = -1, resLen = 0;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            int idx = search(s, mid);
            if (idx != -1) { resStart = idx; resLen = mid; lo = mid + 1; }   // works, try longer
            else hi = mid - 1;                                                   // try shorter
        }
        return resLen > 0 ? s.substring(resStart, resStart + resLen) : "";
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const long long MOD = (1LL << 61) - 1;
const long long BASE = 26;

int search(const string& s, vector<long long>& nums, int length) {
    int n = s.size();
    long long h = 0, power = 1;
    for (int i = 0; i < length; i++) {
        h = (h * BASE + nums[i]) % MOD;
        if (i < length - 1) power = (power * BASE) % MOD;
    }
    unordered_map<long long, vector<int>> seen;
    seen[h].push_back(0);
    for (int start = 1; start + length <= n; start++) {
        h = ((h - nums[start - 1] * power) % MOD + MOD) % MOD;     // remove leaving character
        h = (h * BASE + nums[start + length - 1]) % MOD;             // add entering character
        auto it = seen.find(h);
        if (it != seen.end()) {
            for (int idx : it->second) {
                if (s.compare(idx, length, s, start, length) == 0) return start;   // verify
            }
            it->second.push_back(start);
        } else {
            seen[h].push_back(start);
        }
    }
    return -1;
}

string longestDupSubstring(string s) {
    int n = s.size();
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) nums[i] = s[i] - 'a';
    int lo = 1, hi = n - 1, resStart = -1, resLen = 0;
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        int idx = search(s, nums, mid);
        if (idx != -1) { resStart = idx; resLen = mid; lo = mid + 1; }   // works, try longer
        else hi = mid - 1;                                                   // try shorter
    }
    return resLen > 0 ? s.substr(resStart, resLen) : "";
}
```

### Why This Works

Binary search correctly narrows in on the longest working length because the property is monotonic: any length shorter than a working length also works. For each candidate length, the rolling hash lets every substring's hash be computed in O(1) from the previous one, so the entire length is tested in O(n); verifying actual equality on a hash match guards against the rare case of two different substrings colliding to the same hash value.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) expected, a binary search over O(log n) lengths, each tested in O(n) with the rolling hash.  
> **Space:** O(n) for the hash map at each tested length.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every length, compare full substrings) | O(n cubed) | O(n squared) | Correct, but far too slow for the given constraints. |
| Optimized (binary search length, rolling hash per length) | O(n log n) expected | O(n) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

This is a textbook combination of two techniques: binary searching a monotonic property (the existence of a duplicate at a given length) and a rolling hash (Rabin-Karp) to test each candidate length efficiently, with collision verification to keep the result correct.

### Common Mistakes

- Forgetting to verify an actual substring match on a hash collision, which can silently produce a wrong (too-long or nonexistent) answer.
- Recomputing each substring's hash from scratch instead of updating it incrementally as the window slides.
- Using a single hash modulus that is too small, or a hashing scheme prone to frequent collisions on adversarial inputs.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No substring repeats at all | Returns an empty string. |
| The entire string is one repeated character | The longest duplicate substring is nearly the whole string. |

### Interview Tips

Explicitly stating the monotonic property first, "if a duplicate of length L exists, shorter duplicates exist too", is the key justification for binary search, and mentioning collision verification shows awareness of a subtle correctness pitfall.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"checking every length is slow"**, think: the existence of a duplicate is monotonic in length, binary search it.  
> If the interviewer says **"how do you avoid comparing full substrings"**, think: a rolling hash, verified against collisions on a match.

### Interview Follow-up Questions

- How would you extend this to find ALL longest duplicate substrings, not just one?
- Why is verifying against a hash collision necessary, and what could go wrong without it?
- How does a suffix array or suffix automaton solve this same problem, and how does it compare to the rolling hash approach?

### Pattern Connections

- Any "binary search on a monotonic yes/no property" problem, a broader binary search variant beyond simple value search.
- Rabin-Karp string matching, the rolling hash technique reused directly here.

> **Complexity Summary**
> 
> The brute force runs in O(n cubed) time and O(n squared) space. The optimized binary-search-plus-rolling-hash approach runs in O(n log n) expected time and O(n) space.

---

## 12. Final Summary

- **Pattern:** binary search on a monotonic property (duplicate existence at a given length), tested with a rolling hash.
- **Core Idea:** binary search the longest length at which a duplicate substring exists; test each candidate length in O(n) using a rolling hash, verifying any hash match against actual substring equality.
- **Time:** O(n cubed) for the brute force, O(n log n) expected for the optimized approach.
- **Space:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** duplicate existence is monotonic in substring length, enabling binary search instead of checking every length.
- **Interview Difficulty:** a well-known hard problem; correctly combining binary search, rolling hash updates, and collision verification is the full challenge.
- **One line memory trick:** binary search the length, Rabin-Karp hash to test it, verify on any match.

---

# Practice in the code editor

## Problem

Given a string s, consider all duplicated substrings: (contiguous) substrings of s that occur 2 or more times. The occurrences may overlap.

Return any duplicated substring that has the longest possible length. If s does not have a duplicated substring, the answer is "".

For example, in "banana" the substring "ana" occurs at index 1 and at index 3, sharing one character, and no longer substring repeats.

Input format: One line containing the string s.

Output format: Print the longest duplicated substring. If no substring occurs twice, print nothing (an empty output).

## Examples

**Example 1**

```
Input:  s = "banana"
Output: "ana"
```

"ana" occurs starting at index 1 and at index 3. The only longer candidates, such as "anan" or "banan", occur once, so the answer is "ana".
**Example 2**

```
Input:  s = "abcd"
Output: ""
```

All four characters are different, so no substring occurs twice and the output is empty.
**Example 3**

```
Input:  s = "aaaaa"
Output: "aaaa"
```

"aaaa" occurs starting at index 0 and at index 1 (the occurrences overlap). The whole string occurs only once.

## Constraints

- `2 <= s.length <= 3 * 10^4`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

The existence of a duplicate substring of length L is monotonic: binary search the longest working L.

</details>

<details><summary>Hint 2</summary>

For a fixed length, use a rolling hash (Rabin-Karp) to check every substring of that length in O(n).

</details>

<details><summary>Hint 3</summary>

Always verify an actual substring match on a hash collision before accepting it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print the longest substring of s that appears at least twice.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();

        // Write your solution here.
        // Print the longest substring of s that appears at least twice.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the longest substring of s that appears at least twice.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the longest substring of s that appears at least twice.

```

## Sample test cases

**Test 1**

Input:

```
banana
```

Expected output:

```
ana
```
**Test 2**

Input:

```
abcd
```

Expected output:

```

```

