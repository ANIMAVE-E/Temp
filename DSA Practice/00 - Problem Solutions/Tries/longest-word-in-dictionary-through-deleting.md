# Longest Word in Dictionary through Deleting

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: two pointers, string, sorting · Category: Tries

> Brute force to optimized: tracking the best answer via direct comparisons versus sorting by priority and returning the first match.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-word-in-dictionary-through-deleting  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-word-in-dictionary-through-deleting

## 1. Problem Statement

**Problem Summary:** Given a string s and an array of strings dictionary, find the longest word in dictionary that can be formed by deleting some (possibly zero) characters of s while keeping the remaining characters in order. If multiple words tie for longest, return the lexicographically smallest one; if none can be formed, return an empty string.

![](../images/longest-word-in-dictionary-through-deleting/1785429436578-479788227.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, dictionary array |
| Output | The longest dictionary word that is a subsequence of s, ties broken by smaller lexicographic order |
| Key Insight | "Formable by deleting characters from s" is exactly the definition of a subsequence |
| Constraints | Up to 1000 dictionary words, s and words up to 1000 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Formed by deleting some characters, keeping relative order" | A classic subsequence check, done with two pointers in linear time per word |
| "Longest, ties broken lexicographically smallest" | Sorting the dictionary by (length descending, then lexicographic ascending) lets the FIRST valid subsequence found already be the answer |

---

## 3. Understand the Problem

A word can be formed by deleting characters from s exactly when that word is a SUBSEQUENCE of s (its characters appear in s in the same relative order, not necessarily contiguously). Checking this for one word against s takes a simple two-pointer linear scan.

> **Analogy: Finding the Longest Name Hidden Inside a Longer Phrase**
> 
> Picture checking whether a short name's letters appear, in order, somewhere within a longer phrase (skipping over any other letters freely). Scanning the phrase once while trying to match the name's letters in sequence checks this directly.

![](../images/longest-word-in-dictionary-through-deleting/1785429438529-946512496.png)

*A word formable by deleting characters from s is exactly a subsequence of s*

---

## 4. Understand with Examples

### Example: s = "abpcplea", dictionary = ["ale", "apple", "monkey", "plea"]

Result: "apple". "apple" and "ale" and "plea" are all subsequences of s, but "apple" is the longest.

### Example: s = "abpcplea", dictionary = ["a", "b", "c"]

Result: "a". All three single-character words are subsequences (each of length 1), so the lexicographically smallest, "a", wins.

---

## 5. How Should We Think?

Before checking every single dictionary word against s and then comparing candidates for the tie-breaking rule at the end, notice that SORTING the dictionary first by the exact priority order needed (longest first, then lexicographically smallest) means the first word found to be a valid subsequence is IMMEDIATELY the final answer.

> 💡 **Building the Intuition**
> 
> Observation 1: Checking whether a word is a subsequence of s is a standard two-pointer linear scan, independent for each word.  
>   
> Observation 2: The answer must be chosen by two criteria in priority order, longest length first, then smallest lexicographic order among ties.  
>   
> Observation 3: Sorting the dictionary array itself by exactly that priority (descending length, then ascending lexicographic order) means candidates are already visited in the exact order the final answer would be picked.  
>   
> Observation 4: The first word in that sorted order which passes the subsequence check is guaranteed to be the correct final answer, since no later word could ever outrank it.

This leads to sorting the dictionary by (length descending, then lexicographic ascending), then returning the first word that passes the subsequence check.

---

## 6. Brute Force Solution

Check every dictionary word against s for the subsequence property, tracking the best answer found so far by directly comparing length and lexicographic order each time.

**python**

```python
def is_subsequence(w, s):
    i = 0
    for c in s:
        if i < len(w) and w[i] == c:
            i += 1
    return i == len(w)

def find_longest_word_brute(s, dictionary):
    best = ''
    for w in dictionary:
        if is_subsequence(w, s):
            if len(w) > len(best) or (len(w) == len(best) and w < best):    # compare each candidate directly
                best = w
    return best
```

**java**

```java
// Conceptually: check every dictionary word against s via a two-pointer
// subsequence test, updating a running best answer by directly comparing
// length then lexicographic order each time a valid word is found.
// Correct, and actually already efficient given the constraints.
```

### Why the code is written this way

- Checking every word directly and tracking a running best answer implements the definition clearly.
- This is already efficient for the given constraints; sorting first is a clean alternative that simplifies the tie-breaking logic into "return the first match".

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(number of words times (s length plus word length)) for all subsequence checks and comparisons.  
> **Space:** O(1) extra beyond the output.

**Limitation:** sorting the dictionary by the exact priority order needed simplifies "track the best so far" into "return the first valid match", avoiding repeated comparisons.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Sort the dictionary array by a custom comparator: longer words come first; among equal lengths, lexicographically smaller words come first. Then scan the sorted dictionary in order, returning the FIRST word that is a subsequence of s. Since the sort order already matches the exact priority used to pick the final answer, the first match found requires no further comparison against other candidates.

Sort the dictionary by (length descending, then lexicographic ascending); return the first word that passes the subsequence check.

---

## 9. Optimized Solution

### Dry run (sorted dictionary by length descending, then lex ascending: apple, monkey, plea, ale)

| Word (in sorted order) | Subsequence of s? | Action |
|---|---|---|
| apple | yes | FIRST match found, return immediately |

**python**

```python
def find_longest_word(s, dictionary):
    dictionary.sort(key=lambda w: (-len(w), w))              # sort by length desc, then lex asc
    for w in dictionary:
        if is_subsequence(w, s):
            return w                                              # first match is the final answer
    return ''
```

**java**

```java
import java.util.*;

public class Main {
    static String findLongestWord(String s, List<String> dictionary) {
        dictionary.sort((a, b) -> a.length() != b.length() ? b.length() - a.length() : a.compareTo(b));  // sort by length desc, then lex asc
        for (String w : dictionary) {
            if (isSubsequence(w, s)) return w;                       // first match is the final answer
        }
        return "";
    }

    static boolean isSubsequence(String w, String s) {
        int i = 0;
        for (char c : s.toCharArray()) {
            if (i < w.length() && w.charAt(i) == c) i++;
        }
        return i == w.length();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isSubsequence(const string& w, const string& s) {
    size_t i = 0;
    for (char c : s) {
        if (i < w.size() && w[i] == c) i++;
    }
    return i == w.size();
}

string findLongestWord(string s, vector<string>& dictionary) {
    sort(dictionary.begin(), dictionary.end(), [](const string& a, const string& b) {
        if (a.size() != b.size()) return a.size() > b.size();          // longer first
        return a < b;                                                    // then lex smaller first
    });
    for (auto& w : dictionary) {
        if (isSubsequence(w, s)) return w;                                // first match is the final answer
    }
    return "";
}
```

### Why This Works

Since the dictionary is sorted in EXACTLY the priority order the answer must satisfy (longest first, then lexicographically smallest among ties), the very first word encountered during the scan that passes the subsequence check is guaranteed to outrank every later word in the sorted order, making it the correct final answer without needing further comparisons.

> **Time and Space Complexity**
> 
> **Time:** O(number of words times log(number of words)) to sort, plus O(number of words times (s length plus word length)) for subsequence checks.  
> **Space:** O(number of words) for the sort, O(1) extra otherwise.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Track best answer via direct comparisons | O(n times (s length plus word length)) | O(1) extra | Correct and already efficient. |
| Sort by priority, return first match | O(n log n plus n times (s length plus word length)) | O(n) | Cleaner logic via sorting first. |

---

## 11. Key Takeaways

Longest Word in Dictionary through Deleting combines a straightforward subsequence check with a clean sort-by-priority trick that eliminates manual tie-breaking comparisons.

### Common Mistakes

- Getting the sort comparator direction backward (ascending length instead of descending, or descending lexicographic order instead of ascending).
- Forgetting that "deleting characters" means checking for a subsequence, not requiring the word to be a contiguous substring.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No dictionary word is a subsequence of s | Return an empty string. |
| Multiple words of the same maximum length are all valid subsequences | Return the lexicographically smallest among them. |

### Interview Tips

Explicitly stating "deleting characters while keeping order is exactly the subsequence definition" immediately connects this problem to a very familiar two-pointer technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"form a word by deleting characters from a string, keeping relative order"**, think: check for a subsequence via two pointers.

### Interview Follow-up Questions

- How would you solve this if there were many queries against the SAME string s, using preprocessing to speed up repeated subsequence checks?

### Pattern Connections

- Is Subsequence, the foundational two-pointer subsequence-check problem.

> **Complexity Summary**
> 
> Both approaches cost roughly O(n times (s length plus word length)) for the subsequence checks; sorting first (O(n log n) additional) simplifies the tie-breaking logic into "return the first match".

---

## 12. Final Summary

- **Pattern:** subsequence check via two pointers, combined with sort-by-priority to simplify tie-breaking.
- **Core Idea:** "formed by deleting characters, keeping order" is exactly the subsequence definition.
- **Time:** O(n times (s length plus word length)) for both approaches, plus O(n log n) if sorting first.
- **Space:** O(1) extra for direct comparison, O(n) if sorting.
- **Most Important Observation:** sorting by the exact tie-breaking priority turns "track the best" into "return the first match".
- **Interview Difficulty:** a clean, quick subsequence-check problem.
- **One line memory trick:** subsequence check, sorted by longest-then-smallest first.

---

# Practice in the code editor

## Problem

Given a string s and a string array dictionary, return the longest string in the dictionary that can be formed by deleting some of the given string characters. If there is more than one possible result, return the longest word with the smallest lexicographical order. If there is no possible result, return the empty string.

A word can be formed from s by deleting characters exactly when it is a subsequence of s: you delete zero or more characters of s without changing the relative order of the remaining characters, and what remains must spell the word exactly. For example, "ale" can be formed from "abpcplea" by keeping a, l and e in that order, while "monkey" cannot be formed because s has no "m".

Choosing the answer:
- A longer word always beats a shorter word.
- Among the formable words of the maximum length, the lexicographically smallest one is returned.
- Each dictionary word is checked against the whole of s on its own, so characters of s can be reused by different dictionary words.

Input format: The first line contains the string s. The second line contains an integer n, the size of the dictionary. Each of the next n lines contains one dictionary word.

Output format: Print the answer on a single line. If no dictionary word can be formed, print an empty line.

## Examples

**Example 1**

```
Input:  s = "abpcplea", dictionary = ["ale","apple","monkey","plea"]
Output: "apple"
```

"ale", "apple" and "plea" are all subsequences of "abpcplea", while "monkey" is not. Among the formable words, "apple" is the longest with length 5.
**Example 2**

```
Input:  s = "abpcplea", dictionary = ["a","b","c"]
Output: "a"
```

All three words can be formed and all have length 1. The tie is broken by lexicographical order, so "a" is returned.

## Constraints

- `1 <= s.length <= 1000`
- `1 <= dictionary.length <= 1000`
- `1 <= dictionary[i].length <= 1000`
- `s and dictionary[i] consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Checking if a word can be formed by deleting characters from s is a subsequence check.

</details>

<details><summary>Hint 2</summary>

Sort the dictionary by length descending, then lexicographically ascending.

</details>

<details><summary>Hint 3</summary>

Return the first word in that order which is a subsequence of s.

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
abpcplea
4
ale
apple
monkey
plea
```

Expected output:

```
apple
```

