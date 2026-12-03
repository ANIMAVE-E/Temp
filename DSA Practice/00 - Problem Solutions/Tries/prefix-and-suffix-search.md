# Prefix and Suffix Search

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: trie, design, string · Category: Tries

> Brute force to optimized: scanning every word directly per query versus a combined suffix-separator-word trie.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/prefix-and-suffix-search  
Code editor: https://algorithmxlr8.io/solve-dsa/prefix-and-suffix-search

## 1. Problem Statement

**Problem Summary:** Design a WordFilter initialized with a list of words, supporting f(prefix, suffix), which returns the largest index of a word in the list that has BOTH the given prefix AND the given suffix; return -1 if no such word exists.

![](../images/prefix-and-suffix-search/1785429909975-637834601.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Constructor | Takes a words list |
| f(prefix, suffix) | Returns the largest index of a word matching both prefix and suffix, or -1 |
| Goal | Combine BOTH conditions into a single trie key so one trie walk answers each query |
| Constraints | Up to 15000 words, up to 7 characters each, up to 10^4 queries |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Match BOTH a prefix and a suffix simultaneously" | Neither condition alone maps to a single trie; combining suffix and word into one search key with a separator turns this into ONE prefix search |
| "Return the LARGEST matching index" | Storing (and overwriting with) the max index seen at every trie node as words are inserted in order answers this directly |

---

## 3. Understand the Problem

A trie naturally answers prefix questions, not suffix-plus-prefix questions. The key trick is inserting, for every word, EVERY combination of "some suffix of the word" concatenated with a separator character and then the FULL word, for each possible suffix. A query for f(prefix, suffix) becomes searching for suffix concatenated with the separator and then prefix, as a PREFIX of one of these inserted combo strings.

> **Analogy: A Card Catalog Indexed Both by Ending and Beginning**
> 
> Picture a card catalog where every book is filed multiple times: once for each way of describing it by "this ending, then the full title". Looking up "starts with X and ends with Y" becomes one single lookup of "Y then X" in this specially organized catalog.

![](../images/prefix-and-suffix-search/1785429911963-818375928.png)

*Insert suffix + separator + full word, for every suffix of every word, into one trie*

---

## 4. Understand with Examples

### Example: words = ["apple"], f("a", "e")

Result: 0. "apple" starts with "a" and ends with "e", the only word, index 0.

### Example: words = ["apple", "apply", "app"]

f("app","y")=1 ("apply"). f("app","le")=0 ("apple"). f("a","pp")=2 ("app", which both starts with "a" and ends with "pp").

---

## 5. How Should We Think?

Before scanning every word directly for each query (checking both startsWith and endsWith conditions one word at a time), notice that combining "suffix" and "word" into a SINGLE composite key at construction time reduces every future query to a single trie prefix search, answered efficiently regardless of dictionary size.

> 💡 **Building the Intuition**
> 
> Observation 1: A trie efficiently answers "does anything start with this exact prefix", but this problem needs BOTH a prefix and a suffix condition simultaneously.  
>   
> Observation 2: For a given word, inserting the combo string (some suffix of the word) plus a separator character plus the FULL word, for EVERY possible suffix (from the whole word down to the empty suffix), covers every possible suffix that could ever be queried against this word.  
>   
> Observation 3: A query f(prefix, suffix) becomes: does the string (suffix plus separator plus prefix) exist as a PREFIX of some inserted combo string? Walking the trie along this exact query string answers that directly.  
>   
> Observation 4: Storing (and always overwriting with) the largest word index seen at every trie node visited during insertion means that by the time all words are inserted, every trie node already holds the largest index among all words passing through it, answering the "largest matching index" requirement without extra bookkeeping at query time.

This leads to inserting, for every word, every suffix-plus-separator-plus-word combo into one shared trie (tracking the max index at each node), then answering each query with a single trie walk along suffix-plus-separator-plus-prefix.

---

## 6. Brute Force Solution

For each query, scan every word directly, checking both the prefix and suffix conditions, tracking the largest matching index found.

**python**

```python
class WordFilterBrute:
    def __init__(self, words):
        self.words = words

    def f(self, prefix, suffix):
        best = -1
        for idx, w in enumerate(self.words):
            if w.startswith(prefix) and w.endswith(suffix):    # check both conditions directly
                best = idx                                          # words list is scanned in order, so this naturally tracks the largest
        return best
```

**java**

```java
// Conceptually: for each query, scan every word directly, checking both
// String.startsWith and String.endsWith, tracking the largest index that
// satisfies both. Correct, but repeats a full O(n) scan per query.
```

**cpp**

```cpp
// Conceptually: for each query, scan every word directly, checking both
// a starts-with and an ends-with condition, tracking the largest index
// that satisfies both. Correct, but repeats a full O(n) scan per query.
```

### Why the code is written this way

- Checking both conditions directly against every word implements the definition simply.
- This costs O(number of words times word length) per query, wasteful for up to 10^4 queries against up to 15000 words; a combined trie answers each query in one walk.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(number of words times word length) per query.  
> **Space:** O(total characters).

**Limitation:** combining suffix and word into one composite trie key, tracking the max index per node, reduces every future query to a single trie walk.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> At construction, for each word at index idx, for every possible suffix (from the full word down to the empty string), build the combo string as suffix plus a separator character (one guaranteed not to appear in any word, like "#") plus the full word. Insert this combo string into a trie, and at EVERY node passed through during insertion, overwrite that node's stored index with idx (words are processed in increasing index order, so later overwrites correctly keep the largest index). For a query f(prefix, suffix), build the search string as suffix plus the separator plus prefix, and walk the trie along it; if the walk succeeds, return the final node's stored index, otherwise return -1.

Insert every suffix-plus-separator-plus-word combo into one trie, storing the max index per node; answer each query with one trie walk along suffix-plus-separator-plus-prefix.

---

## 9. Optimized Solution

### Dry run for words = ["apple"], query f("a","e")

| Suffixes of "apple" inserted (each as suffix + "#" + "apple") | Example combo string |
|---|---|
| "apple" | "apple#apple" |
| "pple" | "pple#apple" |
| "ple" | "ple#apple" |
| "le" | "le#apple" |
| "e" | "e#apple" |
| "" (empty) | "#apple" |

Query f("a","e") builds the search string "e#a", which is a prefix of the inserted combo "e#apple", so the walk succeeds and returns index 0.

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.index = -1

class WordFilter:
    def __init__(self, words):
        self.root = TrieNode()
        for idx, word in enumerate(words):
            n = len(word)
            for k in range(n + 1):
                combo = word[k:] + '#' + word                    # suffix + separator + full word
                node = self.root
                node.index = idx
                for c in combo:
                    node = node.children.setdefault(c, TrieNode())
                    node.index = idx                                    # overwrite with the LATEST (largest) index

    def f(self, prefix, suffix):
        combo = suffix + '#' + prefix                             # search key: suffix + separator + prefix
        node = self.root
        for c in combo:
            if c not in node.children:
                return -1
            node = node.children[c]
        return node.index
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    int index = -1;
}

class WordFilter {
    TrieNode root = new TrieNode();

    WordFilter(String[] words) {
        for (int idx = 0; idx < words.length; idx++) {
            String word = words[idx];
            int n = word.length();
            for (int k = 0; k <= n; k++) {
                String combo = word.substring(k) + '#' + word;         // suffix + separator + full word
                TrieNode node = root;
                node.index = idx;
                for (char c : combo.toCharArray()) {
                    node = node.children.computeIfAbsent(c, x -> new TrieNode());
                    node.index = idx;                                     // overwrite with the LATEST (largest) index
                }
            }
        }
    }

    int f(String prefix, String suffix) {
        String combo = suffix + '#' + prefix;                       // search key: suffix + separator + prefix
        TrieNode node = root;
        for (char c : combo.toCharArray()) {
            if (!node.children.containsKey(c)) return -1;
            node = node.children.get(c);
        }
        return node.index;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; int index = -1; };

class WordFilter {
public:
    TrieNode* root = new TrieNode();

    WordFilter(vector<string>& words) {
        for (int idx = 0; idx < (int)words.size(); idx++) {
            string word = words[idx];
            int n = word.size();
            for (int k = 0; k <= n; k++) {
                string combo = word.substr(k) + '#' + word;              // suffix + separator + full word
                TrieNode* node = root;
                node->index = idx;
                for (char c : combo) {
                    if (!node->children.count(c)) node->children[c] = new TrieNode();
                    node = node->children[c];
                    node->index = idx;                                       // overwrite with the LATEST (largest) index
                }
            }
        }
    }

    int f(string prefix, string suffix) {
        string combo = suffix + '#' + prefix;                          // search key: suffix + separator + prefix
        TrieNode* node = root;
        for (char c : combo) {
            if (!node->children.count(c)) return -1;
            node = node->children[c];
        }
        return node->index;
    }
};
```

### Why This Works

Every possible (suffix, prefix) pair a query could ask about a given word corresponds to exactly one of the suffix-plus-separator-plus-word combo strings inserted for that word, since every possible suffix of the word was covered during insertion. Because words are inserted in increasing index order and every visited node's stored index is unconditionally overwritten each time, by the end every node holds the LARGEST index among all words whose combo strings pass through it, so reading a node's stored index at query time directly yields the correct answer.

> **Time and Space Complexity**
> 
> **Time:** O(total characters squared) for construction (each word contributes suffixes of total length up to word length squared), O(prefix length plus suffix length) per query.  
> **Space:** O(total characters squared) for the trie.

---

## 10. Complexity Comparison

| Solution | Time (per query) | Space | Interview Recommendation |
|---|---|---|---|
| Scan every word directly per query | O(number of words times length) | O(total characters) | Correct, but repeats full scans for every query. |
| Combined suffix-separator-word trie | O(prefix length plus suffix length) | O(total characters squared) | The expected, efficient solution given small word lengths. |

---

## 11. Key Takeaways

Prefix and Suffix Search is the classic "combine two conditions into one trie key using a separator" technique, additionally using overwrite-in-order to track the largest matching index.

### Common Mistakes

- Using a separator character that could actually appear inside a word, corrupting the combo key's uniqueness.
- Forgetting to overwrite (not just conditionally update) the stored index at every visited node, which is what correctly captures "the largest index" given words are processed in order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No word matches both the prefix and suffix | Return -1. |
| prefix or suffix is an empty string | An empty prefix or suffix matches trivially against any word for that respective condition. |

### Interview Tips

Explicitly stating "combine both conditions into one search key with a separator, so one trie handles what would otherwise need two separate structures" demonstrates the core design insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"match on both a prefix and a suffix simultaneously"**, think: combine them into one composite trie key using a separator character.

### Interview Follow-up Questions

- How would this scale if word lengths were much larger, given the current approach's O(word length squared) construction cost per word?

### Pattern Connections

- Implement Trie and Design Add and Search Words Data Structure, other trie-design problems.

> **Complexity Summary**
> 
> The direct-scan approach costs O(number of words times length) per query; the combined trie approach costs O(prefix length plus suffix length) per query, the standard efficient solution given the small word-length constraints here.

---

## 12. Final Summary

- **Pattern:** combine two search conditions into one composite trie key using a separator character.
- **Core Idea:** insert suffix plus separator plus full word for every suffix of every word, tracking the max index per node.
- **Time:** O(number of words times length) per query for the brute force, O(prefix length plus suffix length) per query for the trie approach.
- **Space:** O(total characters) for the brute force, O(total characters squared) for the trie approach.
- **Most Important Observation:** a separator character lets one trie answer a two-condition query in a single walk.
- **Interview Difficulty:** a clever trie-design problem combining multiple ideas.
- **One line memory trick:** suffix, separator, word, all in one trie key.

---

# Practice in the code editor

## Problem

Design a special dictionary that searches the words in it by a prefix and a suffix.

Implement the WordFilter class:
- WordFilter(string[] words) Initializes the object with the words in the dictionary.
- f(string pref, string suff) Returns the index of the word in the dictionary which has the prefix pref and the suffix suff. If there is more than one valid index, return the largest of them. If there is no such word in the dictionary, return -1.

Words are indexed from 0 in the order they are given. A word has the prefix pref when its first pref.length characters are exactly pref, and it has the suffix suff when its last suff.length characters are exactly suff. The prefix and the suffix are checked independently, so they may overlap inside the word, and either of them may be the whole word. For example, "app" has the prefix "a" and the suffix "pp", and "apple" has both the prefix "apple" and the suffix "apple".

Because there can be up to 10^4 words and 10^4 calls to f, checking every word on every call may be too slow. Since every word has at most 7 letters, a common approach is to precompute all prefix and suffix pairs of every word, or to use a trie built over strings of the form suffix + '{' + word.

Input format: the first line contains n, the number of words. Each of the next n lines contains one word, from words[0] to words[n - 1]. The next line contains m, the number of calls to f. Each of the next m lines contains pref and suff separated by a single space.

Output format: for each call to f, in the given order, print the returned index (or -1) on its own line.

## Examples

**Example 1**

```
Input:  words = ["apple","apply","app"], queries = [["app","y"],["app","le"],["a","pp"]]
Output: [1,0,2]
```

f("app", "y"): only "apply" (index 1) starts with "app" and ends with "y", so the answer is 1. f("app", "le"): only "apple" (index 0) ends with "le", so the answer is 0. f("a", "pp"): all three words start with "a", but only "app" (index 2) ends with "pp", so the answer is 2.

## Constraints

- `1 <= words.length <= 10^4`
- `1 <= words[i].length <= 7`
- `1 <= pref.length, suff.length <= 7`
- `words[i], pref and suff consist of lowercase English letters only`
- `At most 10^4 calls will be made to the function f`

## Hints

<details><summary>Hint 1</summary>

Combine the prefix and suffix conditions into one composite key using a separator.

</details>

<details><summary>Hint 2</summary>

Insert suffix + separator + word for every suffix of every word into one trie.

</details>

<details><summary>Hint 3</summary>

Overwrite each visited node's stored index unconditionally, since words are processed in increasing index order.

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
3
apple
apply
app
3
app y
app le
a pp
```

Expected output:

```
1
0
2
```

