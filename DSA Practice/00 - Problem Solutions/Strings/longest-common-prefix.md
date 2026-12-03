# Longest Common Prefix

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: strings · Category: Strings

> Brute force to optimized: comparing every pair of strings versus shrinking a running prefix candidate.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-common-prefix  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-common-prefix

## 1. Problem Statement

**Problem Summary:** Given an array of strings strs, find the longest string that is a prefix of every string in the array. If no common prefix exists at all, return an empty string.

![](../images/longest-common-prefix/1784800087595-704189578.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the longest string that is a prefix of every string in strs, or an empty string if none exists. |
| Input | strs, an array of n strings. |
| Output | A single string, the longest shared prefix, possibly empty. |
| Constraints | 1 <= strs.length <= 200, strings consist of lowercase English letters, lengths can vary widely. |
| Requirements | The result must be a prefix of every single string in the array, not just some of them. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A running prefix candidate, shrunk against each string in turn instead of comparing every pair directly. |
| Difficulty | Beginner |
| Tags | Strings |
| Interview Focus | Recognizing that any valid answer must in particular be a prefix of the first string, which removes the need to ever compare two other strings to each other. |

---

## 3. Understand the Problem

Given an array of strings **strs**, find the longest string that is a prefix of every string in the array. If no common prefix exists at all, return an empty string.

> **Analogy: The Shared Beginning of a Family's Names**
> 
> Like noticing that everyone in one family has names starting with the same first few letters. The common prefix is exactly how far that shared beginning extends before the names start to differ.

![](../images/longest-common-prefix/1784707993839-137246447.png)

*Find the longest starting sequence of characters shared by every string*

---

## 4. Understand with Examples

### Example: strs = ["flower", "flow", "flight"]

| Step | Result | Why |
|---|---|---|
| All three strings start with "fl" | but the fourth character differs (o, o, i) | flow and flower share f-l-o-w, but flight breaks the match at the third character already |
| Answer | "fl" | the longest sequence shared by every one of the three strings |

### Example: strs = ["dog", "racecar", "car"]

| Step | Result | Why |
|---|---|---|
| Even the first character differs across the strings | no common prefix exists at all | d, r, and c are all different starting letters |
| Answer | empty string | there is nothing shared by all three strings, not even one character |

### Edge case: strs = ["single"]

With only one string in the array, the entire string is trivially its own common prefix, so the answer is **"single"** itself.

---

## 5. How Should We Think?

It helps to ask whether every one of the n times n minus 1 pairwise comparisons the brute force performs is actually necessary.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force correctly finds the shared prefix length by comparing every pair of strings directly, but this repeats an enormous amount of redundant character-by-character comparison work.  
>   
> Observation 2: Whatever the final answer is, it must in particular be a prefix of the very first string in the array, since it has to be a prefix of every string, including that one.  
>   
> Observation 3: That means the first string alone can serve as a starting candidate, and every other string only ever needs to be compared against that single running candidate, never against each other directly, shrinking the candidate whenever it fails to match.  
>   
> Observation 4: Tracing strs equal to ["flower", "flow", "flight"] confirms it, the candidate shrinks monotonically from "flower" to "flow" to "fl" as each new string is checked, converging on the true longest shared prefix in a single linear pass.

Recognizing that the first string alone can act as a running candidate, checked once against every other string, is what replaces an all pairs comparison with a single linear pass.

---

## 6. Brute Force Solution

Compare every pair of strings directly, letter by letter, to find their shared prefix, and combine the results across every pair.

### Step by step algorithm

- For every pair of strings in the array, compare them character by character to find how far they agree.
- Track the shortest such shared prefix length found across every pair.
- Return the prefix of that shortest length.

**python**

```python
def longest_common_prefix(strs):
    if not strs:
        return ""
    shortest_match = len(strs[0])
    for i in range(len(strs)):                                # every string
        for j in range(len(strs)):                              # compared against every other string
            if i == j:
                continue
            k = 0
            while k < len(strs[i]) and k < len(strs[j]) and strs[i][k] == strs[j][k]:
                k += 1
            shortest_match = min(shortest_match, k)
    return strs[0][:shortest_match]


if __name__ == "__main__":
    strs = ["flower", "flow", "flight"]
    print(longest_common_prefix(strs))
```

**java**

```java
public class Main {
    String longestCommonPrefix(String[] strs) {
        if (strs.length == 0) return "";
        int shortestMatch = strs[0].length();
        for (int i = 0; i < strs.length; i++) {                    // every string
            for (int j = 0; j < strs.length; j++) {                  // compared against every other string
                if (i == j) continue;
                int k = 0;
                while (k < strs[i].length() && k < strs[j].length() && strs[i].charAt(k) == strs[j].charAt(k)) {
                    k++;
                }
                shortestMatch = Math.min(shortestMatch, k);
            }
        }
        return strs[0].substring(0, shortestMatch);
    }

    public static void main(String[] args) {
        String[] strs = {"flower", "flow", "flight"};
        Main solution = new Main();
        System.out.println(solution.longestCommonPrefix(strs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestCommonPrefix(vector<string>& strs) {
    if (strs.empty()) return "";
    int shortestMatch = (int)strs[0].size();
    for (int i = 0; i < (int)strs.size(); i++) {                 // every string
        for (int j = 0; j < (int)strs.size(); j++) {               // compared against every other string
            if (i == j) continue;
            int k = 0;
            while (k < (int)strs[i].size() && k < (int)strs[j].size() && strs[i][k] == strs[j][k]) {
                k++;
            }
            shortestMatch = min(shortestMatch, k);
        }
    }
    return strs[0].substr(0, shortestMatch);
}

int main() {
    vector<string> strs = {"flower", "flow", "flight"};
    cout << longestCommonPrefix(strs) << endl;
    return 0;
}
```

### Why the code is written this way

- Every ordered pair of distinct strings is compared, so no pairwise relationship in the array is missed.
- The shortest matching length found across all pairs is kept, since the true common prefix cannot be any longer than the shortest pairwise agreement found anywhere.
- The final prefix is sliced directly from the first string, using that shortest matching length as the cutoff.

---

## 7. Analyze the Brute Force

Every pair of strings is compared directly, so the true shared prefix length across the whole array is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared times m), comparing every pair of the n strings up to m characters each.  
> **Space:** O(1) extra, not counting the output.

**Limitation:** comparing every pair independently repeats a huge amount of redundant work. A prefix candidate can instead be maintained incrementally and simply narrowed down as each string is checked against it, one at a time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it treats every pair of strings as if it needed independent verification, when the correct answer is fully determined just by how far every OTHER string agrees with the first one.  
>   
> What a running candidate fixes directly: starting the candidate as the entire first string and comparing every remaining string only against that single candidate removes the need for any pairwise comparison between two other strings.  
>   
> What happens when a string does not match the current candidate: the candidate is shrunk from its end, one character at a time, until it does match, since the true answer can never be longer than what every string checked so far agrees on.  
>   
> The core idea: one running candidate, narrowed by each string in a single left to right pass over the array, replaces an all pairs comparison entirely.

Start with the first string as the current best guess at the common prefix. Then, for every remaining string, shrink that guess from the end until it actually is a prefix of the current string. By the time every string has been checked once, whatever remains is guaranteed to be the true longest common prefix.

---

## 9. Optimized Solution

Maintain a running prefix candidate, shrinking it against each string in a single pass through the array.

### Dry run for strs = ["flower", "flow", "flight"]

| String checked | Current prefix candidate | Action |
|---|---|---|
| flower (starting candidate) | flower | starting point |
| flow | flower | shrink to "flow", since "flower" is not a prefix of "flow" |
| flight | flow | shrink to "fl", since "flow" is not a prefix of "flight" |

![](../images/longest-common-prefix/1784707996260-688282030.png)

*Optimized: shrink a running prefix candidate against each string in turn*

**python**

```python
def longest_common_prefix(strs):
    if not strs:
        return ""
    prefix = strs[0]
    for s in strs[1:]:
        while not s.startswith(prefix):
            prefix = prefix[:-1]                                  # shrink the candidate by one character
            if prefix == "":
                return ""
    return prefix


if __name__ == "__main__":
    strs = ["flower", "flow", "flight"]
    print(longest_common_prefix(strs))
```

**java**

```java
public class Main {
    String longestCommonPrefix(String[] strs) {
        if (strs.length == 0) return "";
        String prefix = strs[0];
        for (int i = 1; i < strs.length; i++) {
            while (!strs[i].startsWith(prefix)) {
                prefix = prefix.substring(0, prefix.length() - 1);      // shrink the candidate by one character
                if (prefix.isEmpty()) return "";
            }
        }
        return prefix;
    }

    public static void main(String[] args) {
        String[] strs = {"flower", "flow", "flight"};
        Main solution = new Main();
        System.out.println(solution.longestCommonPrefix(strs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestCommonPrefix(vector<string>& strs) {
    if (strs.empty()) return "";
    string prefix = strs[0];
    for (int i = 1; i < (int)strs.size(); i++) {
        while (strs[i].find(prefix) != 0) {
            prefix = prefix.substr(0, prefix.size() - 1);            // shrink the candidate by one character
            if (prefix.empty()) return "";
        }
    }
    return prefix;
}

int main() {
    vector<string> strs = {"flower", "flow", "flight"};
    cout << longestCommonPrefix(strs) << endl;
    return 0;
}
```

### Why This Works

This works because the candidate only ever shrinks, never grows, so once every string in the array has been checked against it, the surviving candidate is by construction a prefix of every single string, and it cannot be any longer, since shrinking only ever happens when a genuine mismatch is found.

| Case | What Happens | Result |
|---|---|---|
| The current string already starts with the running candidate | No shrinking is needed, the candidate stays the same | The candidate remains valid for every string checked so far |
| The current string does not start with the running candidate | The candidate is shrunk one character at a time until it matches, or becomes empty | The candidate correctly narrows to the true shared prefix, or proves no common prefix exists |

> **Time and Space Complexity**
> 
> **Time:** O(n times m), where every string is compared against the shrinking prefix candidate at most once per character.  
> **Space:** O(1) extra, not counting the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Comparisons Made | Interview Recommendation |
|---|---|---|---|---|
| Brute force (compare every pair) | O(n squared times m) | O(1) extra | Every pair of strings compared directly | Correct, but repeats a large amount of redundant work. |
| Optimized (shrinking running candidate) | O(n times m) | O(1) extra | Every string compared once against a single running candidate | The expected answer, the standard prefix narrowing pattern. |

---

## 11. Key Takeaways

This is the standard "narrow a running candidate" pattern, which turns an all pairs comparison into a single linear pass, and the same shrinking idea works whether scanning strings horizontally like this or column by column across all strings at once.

### Common Mistakes

- Forgetting to handle the empty array input, which should immediately return an empty string.
- Not checking for the prefix candidate shrinking all the way to empty, which should stop early and return immediately rather than continuing to compare an empty string.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single string in the array | Trivially its own answer. |
| An array containing an empty string anywhere in it | Immediately forces the common prefix to be empty. |

### Interview Tips

Mention the alternative of scanning column by column across all strings at once (checking whether every string shares the same character at position 0, then position 1, and so on) as an equally valid approach with the same time complexity, useful when strings might be very long but share only a short prefix.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid comparing every pair"**, think: a single running candidate, shrunk against each string in turn.  
> If the interviewer says **"what if the strings are very long but share only a short prefix"**, think: scan column by column instead, stopping at the first mismatched column across all strings.  
> If the interviewer says **"what if the array is empty"**, think: return an empty string immediately, there is no string to anchor a candidate on.

### Interview Follow-up Questions

- Why is it sufficient to compare every other string only against the first one, rather than against each other?
- How would the column by column scanning approach compare in the best and worst case to the running candidate approach?
- How would you adapt this to find the longest common suffix instead of prefix?
- How would you solve this if the strings were provided one at a time in a stream, rather than all at once in an array?
- How would you find the longest common prefix shared by only some fixed fraction of the strings, rather than all of them?

### Pattern Connections

- Is Subsequence, whose forward only scan is a similarly simple linear technique for a string matching question.
- Valid Anagram, whose single pass counting replaced an all pairs style comparison with one running structure, the same instinct applied here to a candidate string instead of counts.
- Any "find what every item in a collection has in common" question, where checking every item against one running candidate is almost always cheaper than comparing every pair.

> **Complexity Summary**
> 
> Brute force: O(n squared times m) time, O(1) extra space. Optimized: O(n times m) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** a running prefix candidate, shrunk against each string in turn instead of comparing every pair directly.
- **Core Idea:** any valid common prefix must in particular be a prefix of the first string, so starting there and shrinking the candidate against every remaining string replaces an all pairs comparison with a single linear pass.
- **Time:** O(n squared times m) for the brute force, O(n times m) for the optimized approach.
- **Space:** O(1) extra for both approaches.
- **Most Important Observation:** the answer is fully determined by comparing every string to just one reference point, the first string, never to each other.
- **Interview Difficulty:** the running candidate idea is simple and standard; mentioning the column by column alternative and when it is preferable is what shows extra awareness.
- **One line memory trick:** start with the first string, shrink it against every other string until it fits.

---

# Practice in the code editor

## Problem

Write a function to find the longest common prefix string amongst an array of strings.

A prefix of a string is a substring that starts at its first character. The common prefix must be a prefix of every string in the array, and you want the longest such prefix. It can never be longer than the shortest string.

If there is no common prefix, return an empty string "". For example, among "dog", "racecar" and "car" the first letters already differ, so the answer is empty. If the array has a single string, the answer is that whole string.

Input format: The first line contains n, the number of strings. Each of the next n lines contains one string of strs (a line may be empty for an empty string).

Output format: Print the longest common prefix. If there is none, print an empty line.

## Examples

**Example 1**

```
Input:  strs = ["flower","flow","flight"]
Output: "fl"
```

All three strings start with "fl", but the third characters are 'o', 'o' and 'i', which differ. So the longest common prefix is "fl".
**Example 2**

```
Input:  strs = ["interspecies","interstellar","interstate"]
Output: "inters"
```

All three strings start with "inters", and the next characters 'p', 't' and 't' are not all equal.
**Example 3**

```
Input:  strs = ["abc","abcd","ab"]
Output: "ab"
```

The shortest string is "ab" and it is a prefix of the other two, so the answer is "ab".

## Constraints

- `1 <= strs.length <= 200`
- `0 <= strs[i].length <= 200`
- `strs[i] consists of only lowercase English letters if it is non-empty`

## Hints

<details><summary>Hint 1</summary>

Start by assuming the first string itself is the answer, then narrow it down by checking it against every other string.

</details>

<details><summary>Hint 2</summary>

For each subsequent string, shrink your current candidate prefix from the end, one character at a time, until it actually is a prefix of that string.

</details>

<details><summary>Hint 3</summary>

If the candidate prefix ever shrinks down to nothing, you can stop immediately: there is no common prefix at all.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> strs(n);
    for (int i = 0; i < n; i++) cin >> strs[i];

    // Write your solution here.
    // Print the longest common prefix among all strings in strs, or an
    // empty line if there is none.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] strs = new String[n];
        for (int i = 0; i < n; i++) strs[i] = sc.next();

        // Write your solution here.
        // Print the longest common prefix among all strings in strs, or an
        // empty line if there is none.
    }
}

```

**python**

```python
def main():
    n = int(input())
    strs = [input().strip() for _ in range(n)]

    # Write your solution here.
    # Print the longest common prefix among all strings in strs, or an
    # empty line if there is none.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const strs = data.slice(1, 1 + n);

// Write your solution here.
// Print the longest common prefix among all strings in strs, or an
// empty line if there is none.

```

## Sample test cases

**Test 1**

Input:

```
3
flower
flow
flight
```

Expected output:

```
fl
```
**Test 2**

Input:

```
3
interspecies
interstellar
interstate
```

Expected output:

```
inters
```
**Test 3**

Input:

```
1
single
```

Expected output:

```
single
```

