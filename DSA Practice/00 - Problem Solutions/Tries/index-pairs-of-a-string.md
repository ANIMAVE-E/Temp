# Index Pairs of a String

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, string · Category: Tries

> Brute force to optimized: every substring against a hash set versus a trie of words walked from every starting index.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/index-pairs-of-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/index-pairs-of-a-string

## 1. Problem Statement

**Problem Summary:** Given a string text and an array of strings words, return an array of all index pairs [i, j] (sorted) such that the substring text[i..j] (inclusive) equals one of the words.

![](../images/index-pairs-of-a-string/1785428851632-569357455.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | text, words |
| Output | Sorted list of [start, end] index pairs where text's substring matches a word exactly |
| Goal | Use a trie of words to efficiently find all matches starting at every position in text |
| Constraints | text and words up to 100 characters/count each |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find all occurrences of any word from a dictionary within a text" | A trie of words lets each starting position in text be checked against ALL words sharing a prefix in one walk |
| Small constraints (up to 100) | A trie-per-start-index approach is efficient enough without needing more advanced multi-pattern matching (like Aho-Corasick) |

---

## 3. Understand the Problem

For every starting index in text, walking a trie built from words finds every word that matches starting exactly there, recording an index pair whenever an end-of-word marker is reached during the walk.

> **Analogy: Checking Every Starting Point Along a Wall for Any Known Graffiti Tag**
> 
> Picture scanning every possible starting point along a wall of text for any of several known short tags, using a shared reference trie of tags to check efficiently from each position, rather than comparing the wall text against each tag individually every time.

![](../images/index-pairs-of-a-string/1785428853416-296587157.png)

*From each starting index in text, walk the trie as far as matches allow, recording every end-of-word marker reached*

---

## 4. Understand with Examples

### Example: text = "thestoryofleetcodeandme", words = ["story", "fleet", "leetcode"]

Result: [[3,7],[9,13],[10,17]], the index pairs where each word appears exactly.

---

## 5. How Should We Think?

Before comparing every substring of text against every word individually, notice that building a trie from words ONCE, then walking it from every starting index in text, checks ALL words sharing a prefix simultaneously in a single walk per starting position.

> 💡 **Building the Intuition**
> 
> Observation 1: Building a trie from all words takes O(total word characters) once, upfront.  
>   
> Observation 2: For each starting index i in text, walking the trie character by character (following text[i], text[i+1], ...) checks every word sharing a prefix with this substring simultaneously.  
>   
> Observation 3: Whenever this walk reaches an end-of-word marker at some position j, [i, j] is a valid match, recorded immediately.  
>   
> Observation 4: The walk continues as long as the trie has a matching child, naturally stopping early once no word could possibly match further, bounding each starting position's work by the length of the longest matching word.

This leads to building a trie from words once, then for each starting index in text, walking the trie and recording an index pair at every end-of-word marker reached along the way.

---

## 6. Brute Force Solution

Try every possible substring of text directly, checking each against a hash set of words for an exact match.

**python**

```python
def index_pairs_brute(text, words):
    word_set = set(words)
    result = []
    n = len(text)
    for i in range(n):
        for j in range(i, n):                          # try every substring directly
            if text[i:j+1] in word_set:
                result.append([i, j])
    return result
```

**java**

```java
// Conceptually: try every substring of text directly, checking each
// against a hash set of words. Correct, but costs O(n^2) substring
// extractions plus hashing, independent of how many words actually share
// prefixes with each starting position.
```

### Why the code is written this way

- Checking every substring directly against a hash set implements the definition simply.
- This costs O(n squared) substring extractions and hashing, wasteful since a trie can share matching work across common prefixes.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared times average substring length) for extraction and hashing.  
> **Space:** O(total word characters) for the set.

**Limitation:** a trie built once from words, walked from every starting index in text, bounds each starting position's work by the longest matching word length rather than scanning full substrings redundantly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a trie from all words once. For each starting index i in text, walk the trie following text[i], text[i+1], ..., stopping when the trie has no matching child. Whenever the walk passes through an end-of-word marker, record the corresponding [i, j] pair. This naturally checks every word sharing a prefix with the current position in one combined walk, rather than testing each word separately.

Build the trie once from words. For each starting index in text, walk the trie, recording matches at every end-of-word marker reached, stopping early when no further match is possible.

---

## 9. Optimized Solution

### Dry run for starting index 3 ("story...")

| Step | Trie path | End marker? |
|---|---|---|
| s | s | no |
| st | s-t | no |
| sto | s-t-o | no |
| stor | s-t-o-r | no |
| story | s-t-o-r-y | YES, record [3,7] |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False

def index_pairs(text, words):
    root = TrieNode()
    for w in words:                                       # build the trie ONCE
        node = root
        for c in w:
            node = node.children.setdefault(c, TrieNode())
        node.is_end = True

    result = []
    n = len(text)
    for i in range(n):
        node = root
        for j in range(i, n):
            c = text[j]
            if c not in node.children:
                break                                        # no further match possible
            node = node.children[c]
            if node.is_end:
                result.append([i, j])                          # record every match found
    return result
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

public class Main {
    static List<int[]> indexPairs(String text, String[] words) {
        TrieNode root = new TrieNode();
        for (String w : words) {                                  // build the trie ONCE
            TrieNode node = root;
            for (char c : w.toCharArray()) node = node.children.computeIfAbsent(c, k -> new TrieNode());
            node.isEnd = true;
        }
        List<int[]> result = new ArrayList<>();
        int n = text.length();
        for (int i = 0; i < n; i++) {
            TrieNode node = root;
            for (int j = i; j < n; j++) {
                char c = text.charAt(j);
                if (!node.children.containsKey(c)) break;             // no further match possible
                node = node.children.get(c);
                if (node.isEnd) result.add(new int[]{i, j});             // record every match found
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

struct TrieNode { unordered_map<char, TrieNode*> children; bool isEnd = false; };

vector<vector<int>> indexPairs(string text, vector<string>& words) {
    TrieNode* root = new TrieNode();
    for (auto& w : words) {                                       // build the trie ONCE
        TrieNode* node = root;
        for (char c : w) {
            if (!node->children.count(c)) node->children[c] = new TrieNode();
            node = node->children[c];
        }
        node->isEnd = true;
    }
    vector<vector<int>> result;
    int n = text.size();
    for (int i = 0; i < n; i++) {
        TrieNode* node = root;
        for (int j = i; j < n; j++) {
            char c = text[j];
            if (!node->children.count(c)) break;                        // no further match possible
            node = node->children[c];
            if (node->isEnd) result.push_back({i, j});                     // record every match found
        }
    }
    return result;
}
```

### Why This Works

Since all words sharing a prefix are represented along the same trie path, walking from a given starting index i checks every possibly-matching word simultaneously: the walk naturally stops the moment no word could match any further (missing trie child), and correctly records every match (every end-of-word marker reached) along the way, without redundant substring extraction or per-word comparison.

> **Time and Space Complexity**
> 
> **Time:** O(total word characters) to build, O(n times longest word length) to process text.  
> **Space:** O(total word characters) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every substring against a hash set | O(n squared times avg length) | O(total word characters) | Correct, but redundant substring work. |
| Trie built once, walked per start index | O(n times longest word length) | O(total word characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Index Pairs of a String is a direct application of the trie-walk technique for multi-pattern matching, sharing work across words with common prefixes.

### Common Mistakes

- Forgetting to break out of the inner walk once no trie child matches, wasting time continuing an already-doomed walk.
- Not recording ALL matches along a walk (a longer word could contain a shorter word as a prefix, both potentially matching).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No word ever appears in text | Returns an empty list. |
| One word is a prefix of another, both matching at the same start | Both are recorded as separate valid pairs. |

### Interview Tips

Explicitly stating "the trie lets us check all words sharing a prefix in one walk per starting index" clarifies the efficiency gain over per-word substring checks.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find all occurrences of any word from a dictionary in a text"**, think: a trie of words, walked from every starting position in the text.

### Interview Follow-up Questions

- How would you use the Aho-Corasick algorithm to solve this in a single linear pass over text, regardless of word count?

### Pattern Connections

- Replace Words and other trie-walk-per-position problems.

> **Complexity Summary**
> 
> The substring-against-hash-set approach costs O(n squared times average length); the trie-walk approach costs O(n times longest word length), the standard efficient solution for this problem's constraints.

---

## 12. Final Summary

- **Pattern:** build a trie of words once, walk it from every starting index in text.
- **Core Idea:** from each starting position, walk the trie as far as matches allow, recording an index pair at every end-of-word marker reached.
- **Time:** O(n squared times average length) for the brute force, O(n times longest word length) for the trie approach.
- **Space:** O(total word characters) for both.
- **Most Important Observation:** a trie checks all words sharing a prefix simultaneously in one walk, rather than testing each word separately.
- **Interview Difficulty:** a practical trie-walk application problem.
- **One line memory trick:** build the trie once; walk from every start index, recording matches at every end-of-word marker.

---

# Practice in the code editor

## Problem

Given a string text and an array of strings words, return an array of all index pairs [i, j] so that the substring text[i...j] is in words.

Return the pairs [i, j] in sorted order (i.e., sort them by their first coordinate, and in case of ties sort them by their second coordinate).

Notes:
- text[i...j] includes both ends, so a word of length L that starts at index i gives the pair [i, i + L - 1]. Indices are 0-based.
- Matches may overlap, and one word may match at several positions.
- Two different words may match starting at the same index, which gives several pairs with the same first coordinate.

Input format: the first line contains the string text. The second line contains an integer n, the number of words. Each of the next n lines contains one word.

Output format: print each pair on its own line as two integers i and j separated by a space, in the sorted order described above.

## Examples

**Example 1**

```
Input:  text = "thestoryofleetcodeandme", words = ["story","fleet","leetcode"]
Output: [[3,7],[9,13],[10,17]]
```

"story" occurs at text[3...7], "fleet" at text[9...13] and "leetcode" at text[10...17]. Sorted by start index this gives [3,7], [9,13], [10,17].

## Constraints

- `1 <= text.length <= 100`
- `1 <= words.length <= 20`
- `1 <= words[i].length <= 50`
- `text and words[i] consist of lowercase English letters`
- `All the strings of words are unique`

## Hints

<details><summary>Hint 1</summary>

Build a trie from all words once.

</details>

<details><summary>Hint 2</summary>

From each starting index in text, walk the trie as far as matches allow.

</details>

<details><summary>Hint 3</summary>

Record an index pair at every end-of-word marker reached.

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
thestoryofleetcodeandme
3
story
fleet
leetcode
```

Expected output:

```
3 7
9 13
10 17
```

