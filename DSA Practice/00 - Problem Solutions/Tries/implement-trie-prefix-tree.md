# Implement Trie (Prefix Tree)

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, design, string · Category: Tries

> Brute force to optimized: a flat set of words versus a trie sharing common prefixes as a single path.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/implement-trie-prefix-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/implement-trie-prefix-tree

## 1. Problem Statement

**Problem Summary:** Implement a Trie (prefix tree) with insert(word) (insert a word), search(word) (return whether the exact word was inserted), and startsWith(prefix) (return whether any inserted word starts with this prefix).

![](../images/implement-trie-prefix-tree/1785428325189-273177884.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of insert, search, startsWith calls |
| Output | search/startsWith return booleans |
| Goal | O(word length) per operation, independent of the number of words stored |
| Constraints | Up to 3*10^4 calls, words up to 2000 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Prefix tree" explicitly named | A tree where each node represents one character position, shared across all words with the same prefix |
| "Insert, exact search, prefix search" | Each node needs children (by next character) and an end-of-word marker |

---

## 3. Understand the Problem

Words sharing a common prefix can share the same path of nodes in the tree, one node per character. An "end of word" marker at a node distinguishes "prefix seen" from "an actual complete word ends here."

> **Analogy: A Branching Signpost Tree for Words**
> 
> Picture a branching signpost system where each fork represents one letter, and words sharing a beginning share the same forks. Following a word letter by letter down this branching path either leads to a "complete word" marker or simply confirms the prefix exists without necessarily being a full word itself.

![](../images/implement-trie-prefix-tree/1785428327665-301862247.png)

*Words sharing a prefix share the same path of nodes; an end-of-word flag marks complete words*

---

## 4. Understand with Examples

### Example: insert("apple"), search("apple"), search("app"), startsWith("app"), insert("app"), search("app")

Results: null, true, false, true, null, true. "app" is a prefix but not inserted as a word until the second insert.

---

## 5. How Should We Think?

Before storing all words in a flat list or set (which supports exact search but requires scanning everything for prefix queries), notice that a tree where each node represents one character position, shared across words with common prefixes, answers BOTH search and startsWith in O(word length).

> 💡 **Building the Intuition**
> 
> Observation 1: insert(word) walks the tree one character at a time, creating new nodes only where the path does not already exist, then marks the final node as "end of word."  
>   
> Observation 2: search(word) walks the same path; if it cannot complete the full path, the word was never inserted; if it completes the path, the word exists only if the final node is marked "end of word."  
>   
> Observation 3: startsWith(prefix) is nearly identical to search, but does NOT require the final node to be marked as end of word, just that the path exists.  
>   
> Observation 4: Since each operation only ever walks a path of length equal to the word/prefix, none of these operations depend on the total number of words stored.

This leads to a tree of character nodes: insert walks/creates the path and marks the end; search walks the path and checks the end marker; startsWith walks the path only.

---

## 6. Brute Force Solution

Store all inserted words in a set. search() is then an O(1) set lookup, but startsWith() requires scanning every stored word to check if any begins with the prefix.

**python**

```python
class TrieBrute:
    def __init__(self):
        self.words = set()

    def insert(self, word):
        self.words.add(word)

    def search(self, word):
        return word in self.words

    def starts_with(self, prefix):
        return any(w.startswith(prefix) for w in self.words)   # scan ALL words
```

**java**

```java
// Conceptually: store all words in a set; search() is O(1), but
// startsWith() requires scanning every stored word to check for a
// matching prefix, costing O(total words times prefix length).
```

### Why the code is written this way

- A set gives O(1) exact-word search directly.
- startsWith requires scanning every word, costing O(total words times prefix length), independent of how many words actually share the prefix.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(word length) for insert/search, O(total words times prefix length) for startsWith.  
> **Space:** O(total characters across all words).

**Limitation:** a trie answers startsWith in O(prefix length), independent of the number of stored words, by sharing prefix paths directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a tree where each node represents a character position, with children keyed by the next character. insert() walks/creates this path, marking the final node as end-of-word. search() walks the same path and checks the end marker. startsWith() walks the path without requiring the end marker, since only prefix existence matters.

Maintain a root trie node. insert/search/startsWith all walk character by character, creating nodes as needed (insert only) or failing early if a character is missing (search/startsWith).

---

## 9. Optimized Solution

### Dry run for insert("apple"), then search("app")

| Call | Path walked | Result |
|---|---|---|
| insert("apple") | creates a-p-p-l-e, marks e as end | - |
| search("app") | walks a-p-p, but this node is NOT marked end | false |

**python**

```python
class Trie:
    def __init__(self):
        self.children = {}
        self.is_end = False

    def insert(self, word):
        node = self
        for c in word:
            if c not in node.children:
                node.children[c] = Trie()               # create nodes only as needed
            node = node.children[c]
        node.is_end = True

    def search(self, word):
        node = self
        for c in word:
            if c not in node.children:
                return False
            node = node.children[c]
        return node.is_end                                # must be a complete word

    def starts_with(self, prefix):
        node = self
        for c in prefix:
            if c not in node.children:
                return False
            node = node.children[c]
        return True                                          # just needs the path to exist
```

**java**

```java
import java.util.*;

class Trie {
    Map<Character, Trie> children = new HashMap<>();
    boolean isEnd = false;

    void insert(String word) {
        Trie node = this;
        for (char c : word.toCharArray()) {
            node = node.children.computeIfAbsent(c, k -> new Trie());   // create as needed
        }
        node.isEnd = true;
    }

    boolean search(String word) {
        Trie node = this;
        for (char c : word.toCharArray()) {
            if (!node.children.containsKey(c)) return false;
            node = node.children.get(c);
        }
        return node.isEnd;                                                // must be a complete word
    }

    boolean startsWith(String prefix) {
        Trie node = this;
        for (char c : prefix.toCharArray()) {
            if (!node.children.containsKey(c)) return false;
            node = node.children.get(c);
        }
        return true;                                                        // just needs the path to exist
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Trie {
public:
    unordered_map<char, Trie*> children;
    bool isEnd = false;

    void insert(string word) {
        Trie* node = this;
        for (char c : word) {
            if (!node->children.count(c)) node->children[c] = new Trie();    // create as needed
            node = node->children[c];
        }
        node->isEnd = true;
    }

    bool search(string word) {
        Trie* node = this;
        for (char c : word) {
            if (!node->children.count(c)) return false;
            node = node->children[c];
        }
        return node->isEnd;                                                    // must be a complete word
    }

    bool startsWith(string prefix) {
        Trie* node = this;
        for (char c : prefix) {
            if (!node->children.count(c)) return false;
            node = node->children[c];
        }
        return true;                                                            // just needs the path to exist
    }
};
```

### Why This Works

Since words sharing a prefix follow the SAME path in the trie, checking prefix existence only ever requires walking that one path, independent of how many words (or how many OTHER words) were inserted. The end-of-word marker correctly distinguishes "this exact word was inserted" from "this is merely a prefix of some longer inserted word."

> **Time and Space Complexity**
> 
> **Time:** O(word/prefix length) for all three operations.  
> **Space:** O(total characters across all UNIQUE prefixes, shared where possible).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Set of words | O(1) search, O(total words times length) startsWith | O(total characters) | Correct, but slow prefix queries. |
| Trie (prefix tree) | O(length) for all operations | O(total unique prefix characters) | The expected, standard solution. |

---

## 11. Key Takeaways

Implement Trie (Prefix Tree) is the foundational data structure for all prefix-based string problems, sharing common prefixes as a single path.

### Common Mistakes

- Forgetting the end-of-word marker, causing search() to incorrectly return true for mere prefixes.
- Confusing search() (needs the end marker) with startsWith() (does not).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty string operations | Handled correctly since the loop simply does not execute. |
| Searching for a word that is only ever a prefix of another | Correctly returns false via the end-of-word check. |

### Interview Tips

Explicitly stating the end-of-word marker's purpose (distinguishing "prefix exists" from "exact word exists") clarifies the key subtlety of this structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"efficient prefix-based storage and lookup"**, think: a trie, sharing common prefixes as one path, with an end-of-word marker.

### Interview Follow-up Questions

- How would you also support deletion of a word?
- How would you extend this to support wildcard search (Design Add and Search Words Data Structure)?

### Pattern Connections

- Every trie-based problem in this category builds directly on this foundational structure.

> **Complexity Summary**
> 
> A flat set costs O(1) for search but O(n) for prefix queries; a trie costs O(length) for all operations, the standard foundational solution.

---

## 12. Final Summary

- **Pattern:** a trie (prefix tree), sharing common prefixes as a single path of character nodes.
- **Core Idea:** insert creates the path and marks the end; search checks the path plus the end marker; startsWith checks only the path.
- **Time:** O(1)/O(n) for a flat set, O(length) for all operations in a trie.
- **Space:** O(total characters) for both, but a trie shares common prefixes.
- **Most Important Observation:** shared prefixes mean prefix queries cost only O(prefix length), independent of the number of stored words.
- **Interview Difficulty:** a foundational, must-know data structure for string problems.
- **One line memory trick:** one node per character, shared prefixes, end-of-word marker.

---

# Practice in the code editor

## Problem

A trie (pronounced as "try") or prefix tree is a tree data structure used to efficiently store and retrieve keys in a dataset of strings. There are various applications of this data structure, such as autocomplete and spellchecker.

Implement the Trie class:
- Trie() initializes the trie object.
- void insert(String word) inserts the string word into the trie.
- boolean search(String word) returns true if the string word is in the trie (that is, it was inserted before), and false otherwise.
- boolean startsWith(String prefix) returns true if there is a previously inserted string word that has the prefix prefix, and false otherwise.

Notes:
- search only matches whole inserted words. A string that is only a prefix of an inserted word is not found by search until it is inserted itself.
- Every inserted word is a prefix of itself, so startsWith(word) is true for any inserted word.
- Inserting the same word twice has no extra effect.

Input format: the first line contains an integer q, the number of operations. Each of the next q lines contains one operation: insert w, search w or startsWith p, where w and p are lowercase strings.

Output format: print one line for every operation, in order. An insert prints null, and search and startsWith print true or false.

## Examples

**Example 1**

```
Input:  ["insert apple","search apple","search app","startsWith app","insert app","search app"]
Output: [null,true,false,true,null,true]
```

insert("apple") prints null.
search("apple") is true.
search("app") is false: "app" is only a prefix of "apple" so far.
startsWith("app") is true.
insert("app") prints null.
search("app") is now true.

## Constraints

- `1 <= word.length, prefix.length <= 2000`
- `word and prefix consist only of lowercase English letters`
- `At most 3 * 10^4 calls in total will be made to insert, search and startsWith`

## Hints

<details><summary>Hint 1</summary>

Each trie node has children keyed by the next character, plus an end-of-word flag.

</details>

<details><summary>Hint 2</summary>

insert creates nodes as needed and marks the final node.

</details>

<details><summary>Hint 3</summary>

search requires the end-of-word flag; startsWith only requires the path to exist.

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
6
insert apple
search apple
search app
startsWith app
insert app
search app
```

Expected output:

```
null
true
false
true
null
true
```

