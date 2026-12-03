# Longest Word in Dictionary

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, sorting, string · Category: Tries

> Brute force to optimized: checking every prefix of every word versus sorting and verifying only the immediate prefix per word.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-word-in-dictionary  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-word-in-dictionary

## 1. Problem Statement

**Problem Summary:** Given an array of strings words, return the longest word that can be built one character at a time by other words in words, meaning every prefix of that word (of every length) must also exist in words. If there are multiple such longest words, return the lexicographically smallest one; if none qualify, return an empty string.

![](../images/longest-word-in-dictionary/1785428417346-772144155.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | words, an array of strings |
| Output | The longest word buildable one character at a time from other words in the list |
| Goal | Sort first, then a single pass verifying each word's immediate prefix was already confirmed |
| Constraints | Up to 1000 words, up to 30 characters each |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every prefix must also be present" | Sorting words (which orders shorter prefixes before longer words) lets a single pass check only the IMMEDIATE prefix, not every prefix |
| A trie could also solve this, but sorting is simpler here | Sorting exploits that a valid word's immediate prefix must ALSO be valid, which was already verified earlier in sorted order |

---

## 3. Understand the Problem

A word qualifies only if ALL of its prefixes (length 1, 2, 3, ..., full length) are also present in words. Sorting words lexicographically means any word's (length-1) prefix, if present at all, will have been processed BEFORE the word itself, so checking just that immediate prefix (rather than all prefixes from scratch) suffices, as long as a "confirmed buildable" set is maintained.

> **Analogy: Building LEGO Towers Where Each New Brick Requires the Shorter Tower to Already Be Confirmed Stable**
> 
> Picture building word-towers one letter at a time, where adding a new letter is only allowed if the tower one letter shorter has ALREADY been confirmed as buildable itself. Processing potential towers from shortest to longest, and checking only the immediately preceding, one-shorter tower, correctly builds up which towers are ultimately valid.

![](../images/longest-word-in-dictionary/1785428419125-287168119.png)

*Sorting ensures a word's immediate prefix is processed first; checking just that prefix against a confirmed set suffices*

---

## 4. Understand with Examples

### Example: words = ["w", "wo", "wor", "worl", "world"]

Result: "world". Every prefix of "world" (w, wo, wor, worl) is present in words.

---

## 5. How Should We Think?

Before checking every prefix of every word from scratch, notice that sorting words lexicographically guarantees a word's immediate (length-1) prefix, IF it is buildable, will already have been confirmed in an earlier iteration, so only that single immediate prefix needs checking, not the full chain.

> 💡 **Building the Intuition**
> 
> Observation 1: A word is buildable if and only if its immediate prefix (itself one character shorter) is ALSO buildable, recursively down to the empty string (trivially buildable).  
>   
> Observation 2: Sorting words lexicographically ensures that if a word's immediate prefix exists in the list at all, it will be processed BEFORE the word itself (since it is lexicographically smaller, being a prefix).  
>   
> Observation 3: Maintaining a "confirmed buildable" set, initialized with the empty string, lets each word be checked in O(1) against just its immediate prefix, rather than re-verifying the entire chain.  
>   
> Observation 4: If a word's immediate prefix is confirmed, the word itself becomes confirmed too, and its length is compared against the current longest answer.

This leads to sorting words, then a single pass: for each word, check if its immediate prefix is in the confirmed set; if so, add the word to the set and update the answer if it is longer (or tied but lexicographically smaller, handled naturally by sort order).

---

## 6. Brute Force Solution

For each word, check whether every one of its prefixes exists in the words list, tracking the longest word that fully qualifies.

**python**

```python
def longest_word_brute(words):
    word_set = set(words)
    best = ''
    for w in words:
        if all(w[:i] in word_set for i in range(1, len(w) + 1)):    # check EVERY prefix
            if len(w) > len(best) or (len(w) == len(best) and w < best):
                best = w
    return best
```

**java**

```java
// Conceptually: for each word, check that every one of its prefixes
// (length 1 through full length) exists in a set of all words, tracking
// the longest fully-qualifying word. Correct, but costs O(n * L^2) for
// checking every prefix of every word.
```

### Why the code is written this way

- Checking every prefix of every word directly implements the definition, guaranteed correct.
- This costs O(n times L squared) (L being max word length), re-verifying the same prefixes repeatedly across different words.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times L squared).  
> **Space:** O(n times L) for the word set.

**Limitation:** sorting first lets each word be checked in O(1) against just its immediate prefix, achieving O(n log n) total instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Sort words lexicographically. Maintain a "confirmed buildable" set, starting with just the empty string. For each word in sorted order, check if its immediate (length-1) prefix is already in this set; if so, the word itself becomes confirmed, added to the set, and compared against the current best answer.

Sort words. For each word, check if word[:-1] is in the confirmed set; if so, add word to the set and update the best answer if longer (sorting handles the lexicographic tie-break naturally, since shorter/equal-length ties are processed in lexicographic order).

---

## 9. Optimized Solution

### Dry run for words = ["w", "wo", "wor", "worl", "world"] (already sorted)

| Word | Immediate prefix | Confirmed? | Best so far |
|---|---|---|---|
| w | "" | yes (empty string) | "w" |
| wo | "w" | yes | "wo" |
| wor | "wo" | yes | "wor" |
| worl | "wor" | yes | "worl" |
| world | "worl" | yes | "world" |

**python**

```python
def longest_word(words):
    words.sort()                                            # ensures immediate prefixes come first
    built = {''}
    result = ''
    for w in words:
        if w[:-1] in built:                                    # check just the IMMEDIATE prefix
            built.add(w)
            if len(w) > len(result):
                result = w
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static String longestWord(String[] words) {
        Arrays.sort(words);                                        // ensures immediate prefixes come first
        Set<String> built = new HashSet<>();
        built.add("");
        String result = "";
        for (String w : words) {
            if (built.contains(w.substring(0, w.length() - 1))) {     // check just the IMMEDIATE prefix
                built.add(w);
                if (w.length() > result.length()) result = w;
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestWord(vector<string>& words) {
    sort(words.begin(), words.end());                              // ensures immediate prefixes come first
    unordered_set<string> built = {""};
    string result = "";
    for (auto& w : words) {
        if (built.count(w.substr(0, w.size() - 1))) {                  // check just the IMMEDIATE prefix
            built.insert(w);
            if (w.size() > result.size()) result = w;
        }
    }
    return result;
}
```

### Why This Works

Sorting guarantees that any word's immediate prefix, if it exists in words at all, is processed strictly before the word itself (since it is lexicographically smaller). This means checking whether that immediate prefix has ALREADY been confirmed buildable (transitively verifying its own full prefix chain, already done in earlier iterations) is exactly equivalent to checking the word's entire prefix chain, but in O(1) rather than re-verifying it from scratch.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(n times L) for the confirmed set.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every prefix of every word | O(n times L squared) | O(n times L) | Correct, but re-verifies shared prefix chains repeatedly. |
| Sort, check only the immediate prefix | O(n log n) | O(n times L) | The expected, efficient solution. |

---

## 11. Key Takeaways

Longest Word in Dictionary is a clean example of sorting to convert a "verify the entire chain" problem into a "verify just the immediate predecessor" problem.

### Common Mistakes

- Forgetting to seed the confirmed set with the empty string, breaking the base case for single-character words.
- Not handling the tie-break correctly (sorting naturally gives lexicographic order for equal-length ties if processed carefully).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No word has all its prefixes present | Returns an empty string. |
| Multiple words of the same maximum qualifying length | The lexicographically smallest is returned (guaranteed by processing in sorted order and only updating on strictly greater length). |

### Interview Tips

Explicitly stating "sorting ensures the immediate prefix is always processed first, so we only need O(1) verification per word" clarifies the key insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"every prefix must also be present in the list"**, think: sort first, then verify only the immediate prefix against a running confirmed set.

### Interview Follow-up Questions

- How would you solve this using a Trie instead, and how would the complexity compare?

### Pattern Connections

- Longest Word in Dictionary through Deleting, a related but distinct trie/two-pointer problem.

> **Complexity Summary**
> 
> Checking every prefix of every word costs O(n times L squared) time; sorting and checking only the immediate prefix costs O(n log n) time, both using O(n times L) space.

---

## 12. Final Summary

- **Pattern:** sort first to guarantee immediate prefixes are processed before their extensions, then verify in O(1) per word.
- **Core Idea:** maintain a confirmed-buildable set (seeded with the empty string); a word qualifies iff its immediate prefix is already confirmed.
- **Time:** O(n times L squared) for checking every prefix, O(n log n) for the sort-based approach.
- **Space:** O(n times L) for both.
- **Most Important Observation:** sorting converts "verify the full prefix chain" into "verify just the immediate predecessor," since that predecessor's own chain was already verified earlier.
- **Interview Difficulty:** an accessible problem rewarding recognition of the sort-based simplification.
- **One line memory trick:** sort words; a word qualifies iff its immediate prefix is already confirmed.

---

# Practice in the code editor

## Problem

Given an array of strings words representing an English dictionary, return the longest word in words that can be built one character at a time by other words in words.

A word can be built one character at a time when it can be reached by starting from a one letter word of the dictionary and repeatedly adding a single character to the end, so that every intermediate word is also in words. Equivalently, every proper prefix of the word (every prefix shorter than the word itself) must appear in words. For example, "apple" qualifies only if "a", "ap", "app" and "appl" are all in words. A word of length 1 has no proper prefixes, so it can always be built.

If there is more than one possible answer, return the longest word with the smallest lexicographical order. If there is no answer, return the empty string.

Input format: The first line contains an integer n, the number of words. Each of the next n lines contains one word.

Output format: Print the answer word on a single line. If there is no answer, print an empty line.

## Examples

**Example 1**

```
Input:  words = ["w","wo","wor","worl","world"]
Output: "world"
```

The word "world" can be built one character at a time: "w", "wo", "wor" and "worl" are all in words. It is the longest such word.
**Example 2**

```
Input:  words = ["a","banana","app","appl","ap","apply","apple"]
Output: "apple"
```

Both "apply" and "apple" can be built from other words in the dictionary, since "a", "ap", "app" and "appl" are present. They have the same length, and "apple" is lexicographically smaller than "apply". The word "banana" is longer but cannot be built, because "b" is not in words.

## Constraints

- `1 <= words.length <= 1000`
- `1 <= words[i].length <= 30`
- `words[i] consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Sort words lexicographically first.

</details>

<details><summary>Hint 2</summary>

Maintain a confirmed-buildable set, seeded with the empty string.

</details>

<details><summary>Hint 3</summary>

A word qualifies iff its immediate (length-1) prefix is already confirmed.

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
5
w
wo
wor
worl
world
```

Expected output:

```
world
```

