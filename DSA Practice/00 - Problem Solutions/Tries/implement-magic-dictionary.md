# Implement Magic Dictionary

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: trie, design, string · Category: Tries

> Brute force to optimized: direct same-length comparison with a difference counter, and a trie-DFS generalization for scale.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/implement-magic-dictionary  
Code editor: https://algorithmxlr8.io/solve-dsa/implement-magic-dictionary

## 1. Problem Statement

**Problem Summary:** Design a MagicDictionary supporting buildDict(dictionary), which stores a list of words, and search(searchWord), which returns true if changing EXACTLY one character of searchWord results in a word present in the dictionary.

![](../images/implement-magic-dictionary/1785429353733-62575953.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| buildDict(dictionary) | Stores the list of distinct words |
| search(searchWord) | Returns true if some dictionary word has EXACTLY one differing character from searchWord (same length required) |
| Goal | Efficiently check for a same-length dictionary word differing in exactly one position |
| Constraints | Up to 100 dictionary words and up to 100 search calls, words up to 100 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Change EXACTLY one character to match a dictionary word" | A linear scan comparing character-by-character with a difference counter directly solves this within the given small constraints |
| "Words can share structure" | A trie plus DFS that permits exactly one mismatch along the walk generalizes this technique for larger inputs |

---

## 3. Understand the Problem

For a dictionary word to be a valid match, it must have the SAME LENGTH as searchWord, and comparing them position by position must reveal EXACTLY one differing character (not zero, since that would mean no change was made, and not more than one).

> **Analogy: Spotting a Word That Is One Typo Away**
> 
> Picture scanning a small list of known words to see if any one of them is exactly one typo (one substituted letter) away from a given word. Same length is required, and comparing letter by letter while counting mismatches immediately reveals whether exactly one differs.

![](../images/implement-magic-dictionary/1785429355520-656208796.png)

*Same length required; count differing positions; exactly one means a valid match*

---

## 4. Understand with Examples

### Example: dictionary = ["hello", "leetcode"]

search("hello")=false (identical, zero differences, not a match). search("hhllo")=true (differs from "hello" at exactly one position). search("hell")=false (wrong length). search("leetcoded")=false (wrong length).

---

## 5. How Should We Think?

Given the small constraints (at most 100 words, each at most 100 characters, at most 100 search calls), a direct linear scan comparing searchWord against each same-length dictionary word, counting differing positions, is simple, correct, and efficient enough.

> 💡 **Building the Intuition**
> 
> Observation 1: Any dictionary word with a DIFFERENT length than searchWord can immediately be skipped, since changing one character never changes a string's length.  
>   
> Observation 2: For same-length words, counting the number of positions where the two strings differ tells us immediately whether exactly one substitution would suffice.  
>   
> Observation 3: If that count is exactly one, searchWord is one character-substitution away from that dictionary word, a valid match.  
>   
> Observation 4: If NO dictionary word achieves exactly one differing position, no valid match exists.

This leads to a straightforward same-length filter plus a differing-position counter per candidate word, matching if the count is exactly one for any word.

---

## 6. Brute Force Solution

For every dictionary word of the same length as searchWord, count differing character positions directly and check if the count equals exactly one.

**python**

```python
class MagicDictionaryBrute:
    def __init__(self):
        self.words = []

    def build_dict(self, dictionary):
        self.words = dictionary

    def search(self, search_word):
        for w in self.words:
            if len(w) != len(search_word):
                continue
            diff = sum(1 for a, b in zip(w, search_word) if a != b)     # count differing positions
            if diff == 1:
                return True
        return False
```

**java**

```java
// Conceptually: for every same-length dictionary word, count differing
// positions directly using a loop, checking for a count of exactly one.
// Correct and simple, efficient enough for the given small constraints.
```

### Why the code is written this way

- Comparing directly against every same-length word implements the definition clearly.
- Given the small constraints, this direct approach is already efficient in practice; a trie-based DFS with one allowed mismatch generalizes this for much larger inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(number of words times word length) per search.  
> **Space:** O(total dictionary characters).

**Limitation:** for much larger dictionaries, a trie with a DFS allowing exactly one mismatch along the walk shares common prefixes across words, avoiding a full linear scan per search.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a trie from all dictionary words. For search, perform a DFS over the trie in step with searchWord's characters, tracking how many mismatches have been used so far (0 or 1). At each step, if the current searchWord character matches a trie child, continue along that child with the SAME mismatch count. If it does not match, try continuing along a DIFFERENT child ONLY if no mismatch has been used yet (using up the one allowed substitution). Succeed if the DFS ever reaches the end of searchWord at a trie node marked end-of-word, having used EXACTLY one mismatch (not zero).

For larger inputs, a trie plus DFS tracking one allowed mismatch generalizes the same idea while sharing structure across dictionary words.

---

## 9. Optimized Solution

### Dry run for search("hhllo") against dictionary word "hello"

| Position | searchWord char | Dictionary char | Mismatch used? |
|---|---|---|---|
| 0 | h | h | no |
| 1 | h | e | YES, uses the one allowed mismatch |
| 2 | l | l | no |
| 3 | l | l | no |
| 4 | o | o | no, reaches end with exactly 1 mismatch used: MATCH |

**python**

```python
class MagicDictionary:
    def __init__(self):
        self.words = []

    def build_dict(self, dictionary):
        self.words = dictionary                                    # simple storage; small constraints allow direct scan

    def search(self, search_word):
        for w in self.words:
            if len(w) != len(search_word):
                continue
            diff = 0
            for a, b in zip(w, search_word):
                if a != b:
                    diff += 1
                    if diff > 1:
                        break                                          # early exit: too many mismatches
            if diff == 1:
                return True
        return False
```

**java**

```java
import java.util.*;

class MagicDictionary {
    List<String> words = new ArrayList<>();

    void buildDict(String[] dictionary) {
        words = Arrays.asList(dictionary);
    }

    boolean search(String searchWord) {
        for (String w : words) {
            if (w.length() != searchWord.length()) continue;
            int diff = 0;
            for (int i = 0; i < w.length(); i++) {
                if (w.charAt(i) != searchWord.charAt(i)) {
                    diff++;
                    if (diff > 1) break;                                  // early exit: too many mismatches
                }
            }
            if (diff == 1) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MagicDictionary {
public:
    vector<string> words;

    void buildDict(vector<string>& dictionary) {
        words = dictionary;
    }

    bool search(string searchWord) {
        for (auto& w : words) {
            if (w.size() != searchWord.size()) continue;
            int diff = 0;
            for (int i = 0; i < (int)w.size(); i++) {
                if (w[i] != searchWord[i]) {
                    diff++;
                    if (diff > 1) break;                                  // early exit: too many mismatches
                }
            }
            if (diff == 1) return true;
        }
        return false;
    }
};
```

### Why This Works

Filtering to same-length words first is necessary since a single character substitution can never change a string's length. Counting differing positions directly and checking for exactly one correctly captures the "change exactly one character" requirement: zero differences means searchWord is already in the dictionary (not a valid match), and more than one difference means no single substitution suffices.

> **Time and Space Complexity**
> 
> **Time:** O(number of words times word length) per search.  
> **Space:** O(total dictionary characters).

---

## 10. Complexity Comparison

| Solution | Time (per search) | Space | Interview Recommendation |
|---|---|---|---|
| Direct scan, count differences | O(number of words times length) | O(total characters) | Simple and sufficient for these constraints. |
| Trie plus DFS with one allowed mismatch | O(word length times alphabet size) typical | O(total characters) | Better for much larger dictionaries. |

---

## 11. Key Takeaways

Implement Magic Dictionary rewards recognizing that "exactly one differing character" is simply counted directly for these constraints, with a trie-based DFS as a natural generalization for larger inputs.

### Common Mistakes

- Returning true when a dictionary word is IDENTICAL to searchWord (zero differences), which is not a valid "exactly one change" match.
- Forgetting to filter by length first, potentially comparing strings of different lengths incorrectly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| searchWord exactly equals a dictionary word | Not a match, since zero characters differ. |
| No dictionary word shares searchWord's length | Immediately no match possible. |

### Interview Tips

Explicitly stating "same length required, then count differing positions, exactly one needed" clarifies the exact matching condition precisely.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"change exactly one character to match a dictionary entry"**, think: same length filter plus a differing-position counter, or a trie DFS tracking one allowed mismatch for scale.

### Interview Follow-up Questions

- How would you extend this to allow up to k character changes instead of exactly one?

### Pattern Connections

- Design Add and Search Words Data Structure, another trie-plus-DFS design problem.

> **Complexity Summary**
> 
> The direct scan approach costs O(number of words times length) per search, entirely sufficient for these constraints; a trie-based DFS with one allowed mismatch generalizes better for larger dictionaries.

---

## 12. Final Summary

- **Pattern:** same-length filter plus a differing-position counter (or a trie DFS with one allowed mismatch at scale).
- **Core Idea:** exactly one differing character means a valid one-substitution match; zero or more than one does not.
- **Time:** O(number of words times length) per search.
- **Space:** O(total dictionary characters).
- **Most Important Observation:** filtering by length first avoids meaningless comparisons.
- **Interview Difficulty:** a straightforward design problem given its small constraints.
- **One line memory trick:** same length, count differences, exactly one wins.

---

# Practice in the code editor

## Problem

Design a data structure that is initialized with a list of different words. Provided a string, you should determine if you can change exactly one character in this string to match any word in the data structure.

Implement the MagicDictionary class:
- MagicDictionary() initializes the object.
- void buildDict(String[] dictionary) sets the data structure with an array of distinct strings dictionary.
- bool search(String searchWord) returns true if you can change exactly one character in searchWord to match any string in the data structure, otherwise returns false.

Notes:
- The change must be exactly one character: a word that is already in the dictionary does not match itself, because that would need zero changes.
- A character can only be replaced, never inserted or deleted, so only dictionary words with the same length as searchWord can match.
- The replacement character must differ from the original one, and it is enough that some dictionary word matches.

Input format: the first line contains an integer n, the number of dictionary words. Each of the next n lines contains one dictionary word; buildDict is called once with these words. The next line contains an integer m, the number of searches, and each of the next m lines contains one searchWord.

Output format: print the result of each search on its own line, true or false, in the order of the searches.

## Examples

**Example 1**

```
Input:  dictionary = ["hello","leetcode"], searches = ["hello","hhllo","hell","leetcoded"]
Output: [false,true,false,false]
```

search("hello") is false: the word is in the dictionary, but changing exactly one of its characters can never give "hello" again.
search("hhllo") is true: changing the second character to 'e' gives "hello".
search("hell") is false: no dictionary word has length 4.
search("leetcoded") is false: no dictionary word has length 9.

## Constraints

- `1 <= dictionary.length <= 100`
- `1 <= dictionary[i].length <= 100`
- `dictionary[i] consists of only lower-case English letters`
- `All the strings in dictionary are distinct`
- `1 <= searchWord.length <= 100`
- `searchWord consists of only lower-case English letters`
- `buildDict will be called only once before search`
- `At most 100 calls will be made to search`

## Hints

<details><summary>Hint 1</summary>

Filter to dictionary words of the same length as searchWord.

</details>

<details><summary>Hint 2</summary>

Count differing character positions directly.

</details>

<details><summary>Hint 3</summary>

A match requires the count to be exactly one, not zero and not more.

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
2
hello
leetcode
4
hello
hhllo
hell
leetcoded
```

Expected output:

```
false
true
false
false
```

