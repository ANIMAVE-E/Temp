# Design Add and Search Words Data Structure

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: trie, design, dfs · Category: Tries

> Brute force to optimized: comparing against every stored word directly versus a trie with DFS wildcard search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-add-and-search-words-data-structure  
Code editor: https://algorithmxlr8.io/solve-dsa/design-add-and-search-words-data-structure

## 1. Problem Statement

**Problem Summary:** Design a data structure supporting addWord(word), which adds a word, and search(word), which returns true if there is any previously added word that matches, where the search word may contain "." characters that match any single letter.

![](../images/design-add-and-search-words-data-structure/1785429008645-12833795.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| addWord(word) | Inserts word into the structure |
| search(word) | Returns true if some added word matches, treating "." as a wildcard for any single character |
| Goal | Support both operations efficiently using a trie plus DFS for wildcard matching |
| Constraints | Up to 10^4 total addWord calls, words up to 25 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Add a word" then "search with exact or wildcard characters" | A standard trie for storage, with DFS/backtracking for search to handle the wildcard branching |
| "." matches any single character | When a wildcard is hit during the trie walk, recursively try every child instead of just one |

---

## 3. Understand the Problem

addWord behaves exactly like a normal trie insert. search behaves like a normal trie walk EXCEPT whenever a "." is encountered, the search must try every child at that trie node (via recursion), returning true if any of those branches eventually leads to a complete match.

> **Analogy: Checking a Filled Crossword Blank Against Every Possible Letter**
> 
> Picture searching a dictionary trie for a word where some letters are blanked out. At every blank, every possible letter branch must be tried, continuing the search down each branch to see if any leads to a complete valid word.

![](../images/design-add-and-search-words-data-structure/1785429010419-706217390.png)

*When "." is encountered during search, DFS branches into every child at that level*

---

## 4. Understand with Examples

### Example: addWord("bad"), addWord("dad"), addWord("mad")

search("pad")=false, search("bad")=true, search(".ad")=true, search("b..")=true.

---

## 5. How Should We Think?

Before comparing the search word against every stored word individually, notice that a trie already shares common prefixes across stored words, and a wildcard character just means "branch into every child here" rather than following one fixed path.

> 💡 **Building the Intuition**
> 
> Observation 1: addWord is a completely standard trie insertion, no different from any other trie problem.  
>   
> Observation 2: search walks the trie one character at a time, following the matching child exactly as usual, UNLESS the current search character is ".".  
>   
> Observation 3: On ".", instead of following one specific child, recursively try EVERY child of the current node, and succeed if ANY of those recursive attempts succeeds.  
>   
> Observation 4: The recursion bottoms out successfully only when the full search word has been consumed AND the current trie node is marked as an end-of-word.

This leads to a standard trie for storage, with a recursive DFS search function that branches into every child whenever the search word has a "." at the current position.

---

## 6. Brute Force Solution

Store every added word in a plain list. For search, compare the search word against every stored word directly, character by character, treating "." as matching anything.

**python**

```python
class WordDictionaryBrute:
    def __init__(self):
        self.words = []

    def add_word(self, word):
        self.words.append(word)

    def search(self, word):
        for w in self.words:
            if len(w) != len(word):
                continue
            if all(c1 == '.' or c1 == c2 for c1, c2 in zip(word, w)):    # compare directly
                return True
        return False
```

**java**

```java
// Conceptually: keep all added words in a list. For search, compare the
// search word against EVERY stored word directly, character by character,
// treating '.' as a wildcard. Correct, but costs O(number of words times
// word length) per search, with no sharing of common prefixes.
```

### Why the code is written this way

- Comparing against every stored word directly implements the definition simply.
- This wastes time re-checking similar prefixes across many stored words, something a trie naturally shares.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(number of words times word length) per search.  
> **Space:** O(total characters stored).

**Limitation:** a trie plus DFS search shares common prefixes across all stored words and only branches (rather than fully restarting) at wildcard positions.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Store words in a trie, exactly as usual for addWord. For search, write a recursive DFS function taking the current trie node and current search position. If the current search character is a normal letter, follow that one child (or fail if absent). If it is ".", recursively try every child of the current node. Succeed at the end of the recursion only if the search word is fully consumed and the current node is marked end-of-word.

Use a standard trie for storage; search via DFS that follows one child normally, or branches into all children at a wildcard.

---

## 9. Optimized Solution

### Dry run for search(".ad")

| Position | Character | Action |
|---|---|---|
| 0 | . | Branch into every child of root: b, d, m |
| 1 (via b) | a | Follow child a |
| 2 (via b-a) | d | Follow child d, reaches end of word: MATCH found, return true |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False

class WordDictionary:
    def __init__(self):
        self.root = TrieNode()

    def add_word(self, word):
        node = self.root
        for c in word:
            node = node.children.setdefault(c, TrieNode())
        node.is_end = True

    def search(self, word):
        def dfs(node, i):
            if i == len(word):
                return node.is_end
            c = word[i]
            if c == '.':
                return any(dfs(child, i + 1) for child in node.children.values())  # branch into ALL children
            if c not in node.children:
                return False
            return dfs(node.children[c], i + 1)
        return dfs(self.root, 0)
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

class WordDictionary {
    TrieNode root = new TrieNode();

    void addWord(String word) {
        TrieNode node = root;
        for (char c : word.toCharArray()) node = node.children.computeIfAbsent(c, k -> new TrieNode());
        node.isEnd = true;
    }

    boolean search(String word) {
        return dfs(root, word, 0);
    }

    private boolean dfs(TrieNode node, String word, int i) {
        if (i == word.length()) return node.isEnd;
        char c = word.charAt(i);
        if (c == '.') {
            for (TrieNode child : node.children.values()) {                 // branch into ALL children
                if (dfs(child, word, i + 1)) return true;
            }
            return false;
        }
        if (!node.children.containsKey(c)) return false;
        return dfs(node.children.get(c), word, i + 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; bool isEnd = false; };

class WordDictionary {
public:
    TrieNode* root = new TrieNode();

    void addWord(string word) {
        TrieNode* node = root;
        for (char c : word) {
            if (!node->children.count(c)) node->children[c] = new TrieNode();
            node = node->children[c];
        }
        node->isEnd = true;
    }

    bool search(string word) {
        return dfs(root, word, 0);
    }

    bool dfs(TrieNode* node, const string& word, int i) {
        if (i == (int)word.size()) return node->isEnd;
        char c = word[i];
        if (c == '.') {
            for (auto& [ch, child] : node->children) {                     // branch into ALL children
                if (dfs(child, word, i + 1)) return true;
            }
            return false;
        }
        if (!node->children.count(c)) return false;
        return dfs(node->children[c], word, i + 1);
    }
};
```

### Why This Works

The trie shares common prefixes across all added words automatically, so a normal character follows exactly one path just like a plain trie search. A wildcard character simply means "try every branch here," and since the recursion only reports success at a true end-of-word after consuming the entire search word, every possible combination of concrete letters standing in for the wildcards is implicitly explored without ever materializing them.

> **Time and Space Complexity**
> 
> **Time:** O(26 raised to the number of wildcards times word length) worst case per search, O(word length) with no wildcards.  
> **Space:** O(total characters stored).

---

## 10. Complexity Comparison

| Solution | Time (per search) | Space | Interview Recommendation |
|---|---|---|---|
| List of words, direct comparison | O(number of words times length) | O(total characters) | Correct, but does not share prefixes. |
| Trie plus DFS wildcard search | O(26^wildcards times length) worst case | O(total characters) | The expected, standard solution. |

---

## 11. Key Takeaways

Design Add and Search Words Data Structure is the canonical trie-plus-wildcard-DFS problem: normal trie insertion, and a recursive search that branches at every wildcard.

### Common Mistakes

- Forgetting to check node.isEnd (not just that the recursion reached the end of the search word) at the base case.
- Iterating a trie node's children incorrectly, or forgetting to return true as soon as ANY branch under a wildcard succeeds.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| search word is all wildcards, e.g. "..." | Matches any added word of that exact length. |
| search word longer than any added word | Returns false, since no trie path reaches that depth. |

### Interview Tips

Explicitly stating "a wildcard means try every child recursively, a normal character means follow exactly one child" clarifies the core recursive structure immediately.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"support a wildcard character matching any single letter during search"**, think: trie plus DFS that branches into every child at a wildcard position.

### Interview Follow-up Questions

- How would you support a wildcard that matches any SEQUENCE of characters (like "*"), not just a single character?

### Pattern Connections

- Implement Trie and Word Search II, other trie-plus-DFS problems.

> **Complexity Summary**
> 
> The list-comparison approach costs O(number of words times length) per search; the trie-plus-DFS approach costs O(word length) with no wildcards, degrading only with the number of wildcard characters present, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** trie for storage, DFS with branching for wildcard search.
- **Core Idea:** a normal character follows exactly one trie child; a wildcard recursively tries every child.
- **Time:** O(number of words times length) per search for the brute force, O(word length) typical (worse with many wildcards) for the trie approach.
- **Space:** O(total characters stored) for both.
- **Most Important Observation:** a wildcard is simply "branch into every child here," implemented via straightforward recursion.
- **Interview Difficulty:** a standard, frequently asked trie-plus-DFS design problem.
- **One line memory trick:** normal trie insert, DFS search that branches on dot.

---

# Practice in the code editor

## Problem

Design a data structure that supports adding new words and finding if a string matches any previously added string.

Implement the WordDictionary class:
- WordDictionary() Initializes the object.
- void addWord(word) Adds word to the data structure, it can be matched later.
- bool search(word) Returns true if there is any string in the data structure that matches word or false otherwise. word may contain dots '.' where dots can be matched with any letter.

A match must cover the whole word: the stored word and the searched word must have the same length, and every non dot character must be equal at the same position. A prefix of a stored word does not match. Adding the same word twice has no extra effect.

Input format: the first line contains n, the number of operations. Each of the next n lines is one operation: add word, or search word.

Output format: for every search operation print true or false on its own line, in order. add prints nothing.

## Examples

**Example 1**

```
Input:  operations = [add("bad"), add("dad"), add("mad"), search("pad"), search("bad"), search(".ad"), search("b..")]
Output: [false,true,true,true]
```

After adding "bad", "dad" and "mad": search("pad") is false because no stored word starts with p. search("bad") is true, an exact match. search(".ad") is true because the dot matches b, d or m. search("b..") is true because "bad" starts with b and has length 3.

## Constraints

- `1 <= word.length <= 25`
- `word in addWord consists of lowercase English letters.`
- `word in search consist of '.' or lowercase English letters.`
- `There will be at most 2 dots in word for search queries.`
- `At most 10^4 calls will be made to addWord and search.`

## Hints

<details><summary>Hint 1</summary>

addWord is a standard trie insertion.

</details>

<details><summary>Hint 2</summary>

search walks the trie, but a "." branches into every child at that node.

</details>

<details><summary>Hint 3</summary>

Return true only if some branch fully consumes the word at a true end-of-word node.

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
7
add bad
add dad
add mad
search pad
search bad
search .ad
search b..
```

Expected output:

```
false
true
true
true
```

