# Stream of Characters

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: trie, design, string · Category: Tries

> Brute force to optimized: checking every word directly per query versus a reversed trie walked backward through the stream.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/stream-of-characters  
Code editor: https://algorithmxlr8.io/solve-dsa/stream-of-characters

## 1. Problem Statement

**Problem Summary:** Design a StreamChecker that is initialized with a dictionary of words, and supports query(letter), which is called once per streaming character, returning true if some suffix of the stream so far (ending at the most recent character) forms a complete word from the dictionary.

![](../images/stream-of-characters/1785429273711-215675325.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Constructor | Takes a words dictionary |
| query(letter) | Appends letter to the stream, returns true if any suffix of the stream ending here is a dictionary word |
| Goal | Efficiently check stream-ending suffixes using a trie built from REVERSED words |
| Constraints | Up to 2000 total query calls, words up to 200 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Does the stream so far END WITH any dictionary word?" | Checking a SUFFIX is naturally done by reversing both the words and the direction of the walk, turning it into a prefix check |
| "Stream arrives one character at a time, repeated queries" | Buffer the stream and walk BACKWARD from the newest character through a reversed-word trie on each query |

---

## 3. Understand the Problem

Since checking "does the stream end with word W" is the same as checking "does the REVERSED stream START with reversed W", building a trie from all words REVERSED lets each query walk backward through the buffered stream (from its most recently added character toward older ones) exactly like a normal forward trie prefix walk, stopping successfully the moment an end-of-word marker is reached.

> **Analogy: Checking If a Recording Ends With a Known Jingle, By Playing It Backward**
> 
> Picture checking whether a live audio stream just ended with one of several short known jingles. Instead of comparing the tail of the recording against each jingle from its start, playing both the jingles and the recent recording BACKWARD turns "ends with" into "starts with", a natural trie prefix check.

![](../images/stream-of-characters/1785429275488-158031396.png)

*Reverse the words into a trie; walk the stream backward from its newest character to check for a stream-ending match*

---

## 4. Understand with Examples

### Example: words = ["cd", "f", "kl"], stream = a, b, c, d, e, f, k, l

Results per query: [false,false,false,true,false,true,false,true]. After 'd' the stream ends in "cd", a match. After 'f' the stream ends in just "f", a match. After 'l' the stream ends in "kl", a match.

---

## 5. How Should We Think?

Before re-scanning the ENTIRE dictionary against the stream's tail from scratch on every single query (which would be wasteful given up to 2000 queries), notice that reversing the problem direction (reversed words, backward walk) turns "does it end with a dictionary word" into the exact same well-known trie-prefix-walk technique used everywhere else.

> 💡 **Building the Intuition**
> 
> Observation 1: "The stream ends with word W" is logically identical to "the REVERSE of the stream starts with the REVERSE of W".  
>   
> Observation 2: Building a trie from all words reversed, ONCE, at construction time, lets any suffix check become a standard forward trie walk, just walking through the buffered stream from its newest character backward instead of from its oldest character forward.  
>   
> Observation 3: Each query only needs to append the new letter to a buffer, then walk the reversed trie starting from the buffer's current end, moving toward its start, stopping the instant an end-of-word marker is reached (a match) or a missing trie child is hit (no match).  
>   
> Observation 4: The buffer never needs to be trimmed for correctness (though it could be, since only the longest word's length worth of recent characters can ever matter), since the backward walk naturally stops early once no further match is possible.

This leads to building a reversed trie from words once, then walking backward through the buffered stream on each query, stopping at the first end-of-word marker reached.

---

## 6. Brute Force Solution

Keep the full stream in a buffer. On each query, check directly whether the stream's tail ends with any dictionary word, by comparing suffixes one word at a time.

**python**

```python
class StreamCheckerBrute:
    def __init__(self, words):
        self.words = words
        self.stream = ''

    def query(self, letter):
        self.stream += letter
        for w in self.words:
            if self.stream.endswith(w):                 # check directly against EVERY word
                return True
        return False
```

**java**

```java
// Conceptually: append each new letter to a growing string, then on
// every query check String.endsWith against EVERY dictionary word
// directly. Correct, but re-checks the full dictionary from scratch on
// every single query, without sharing any structure between words.
```

**cpp**

```cpp
// Conceptually: append each new letter to a growing string, then on
// every query check ends-with directly against EVERY dictionary word.
// Correct, but re-checks the full dictionary from scratch on every
// single query, without sharing any structure between words.
```

### Why the code is written this way

- Checking endsWith against every word directly implements the definition simply.
- This costs O(number of words times word length) per query, wasteful since a reversed trie lets one backward walk check all words sharing a reversed prefix simultaneously.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(number of words times average word length) per query.  
> **Space:** O(total stream length) for the buffer.

**Limitation:** a reversed trie shares work across words with common reversed prefixes and stops the backward walk early once no match is possible.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> At construction, reverse every word and insert it into a trie, marking end-of-word nodes exactly as usual. On each query, append the new letter to a buffer, then walk the reversed trie starting from the buffer's LAST character, moving backward (toward earlier characters) one step per trie level. Return true the instant an end-of-word marker is reached; return false if the walk runs out of matching trie children before that.

Build a reversed-word trie once; each query walks backward through the buffered stream via that trie, stopping at the first end-of-word marker or missing child.

---

## 9. Optimized Solution

### Dry run (words reversed: "dc", "f", "lk") for stream ...c,d

| Step | Character read backward | Trie path | End marker? |
|---|---|---|---|
| 1 | d (newest) | d | no |
| 2 | c | d-c | YES, matches reversed "dc" = "cd", return true |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False

class StreamChecker:
    def __init__(self, words):
        self.root = TrieNode()
        self.stream = []
        for w in words:
            node = self.root
            for c in reversed(w):                          # insert word REVERSED
                node = node.children.setdefault(c, TrieNode())
            node.is_end = True

    def query(self, letter):
        self.stream.append(letter)
        node = self.root
        for c in reversed(self.stream):                     # walk BACKWARD from the newest character
            if c not in node.children:
                return False
            node = node.children[c]
            if node.is_end:
                return True
        return False
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

class StreamChecker {
    TrieNode root = new TrieNode();
    List<Character> stream = new ArrayList<>();

    StreamChecker(String[] words) {
        for (String w : words) {
            TrieNode node = root;
            for (int i = w.length() - 1; i >= 0; i--) {          // insert word REVERSED
                char c = w.charAt(i);
                node = node.children.computeIfAbsent(c, k -> new TrieNode());
            }
            node.isEnd = true;
        }
    }

    boolean query(char letter) {
        stream.add(letter);
        TrieNode node = root;
        for (int i = stream.size() - 1; i >= 0; i--) {          // walk BACKWARD from the newest character
            char c = stream.get(i);
            if (!node.children.containsKey(c)) return false;
            node = node.children.get(c);
            if (node.isEnd) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; bool isEnd = false; };

class StreamChecker {
public:
    TrieNode* root = new TrieNode();
    vector<char> stream;

    StreamChecker(vector<string>& words) {
        for (auto& w : words) {
            TrieNode* node = root;
            for (int i = (int)w.size() - 1; i >= 0; i--) {        // insert word REVERSED
                char c = w[i];
                if (!node->children.count(c)) node->children[c] = new TrieNode();
                node = node->children[c];
            }
            node->isEnd = true;
        }
    }

    bool query(char letter) {
        stream.push_back(letter);
        TrieNode* node = root;
        for (int i = (int)stream.size() - 1; i >= 0; i--) {       // walk BACKWARD from the newest character
            char c = stream[i];
            if (!node->children.count(c)) return false;
            node = node->children[c];
            if (node->isEnd) return true;
        }
        return false;
    }
};
```

### Why This Works

Since a trie built from reversed words checks "does this suffix, read backward, form a prefix of a reversed word" exactly, walking backward from the stream's current end recreates a normal forward trie prefix walk over the reversed characters, correctly detecting whenever the stream's tail exactly forms one of the original words, and stopping early the moment no dictionary word could possibly match any further back.

> **Time and Space Complexity**
> 
> **Time:** O(total word characters) to build, O(longest word length) per query.  
> **Space:** O(total word characters) for the trie, O(total stream length) for the buffer.

---

## 10. Complexity Comparison

| Solution | Time (per query) | Space | Interview Recommendation |
|---|---|---|---|
| Check endsWith against every word directly | O(number of words times length) | O(stream length) | Correct, but repeats full dictionary scans. |
| Reversed trie, backward walk | O(longest word length) | O(total word characters plus stream length) | The expected, efficient solution. |

---

## 11. Key Takeaways

Stream of Characters is the canonical "check a suffix" trie problem, solved by reversing the direction of both construction and query to reduce it to a familiar prefix walk.

### Common Mistakes

- Forgetting to reverse the words when building the trie (checking prefixes of the original words instead of suffixes of the stream).
- Walking the buffered stream FORWARD instead of backward during a query, which checks the wrong end of the stream entirely.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-character word in the dictionary | Matches on the very query that streams that character. |
| No word ever matches any stream suffix | Every query returns false. |

### Interview Tips

Explicitly stating "reversing turns a suffix check into a prefix check, which a trie already handles well" demonstrates the key transformation insight for this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"check if a stream ends with any word from a dictionary"**, think: reverse the words into a trie, then walk the stream backward from its newest character.

### Interview Follow-up Questions

- How would you bound the buffer size to only the longest word's length, to avoid unbounded memory growth over a very long stream?

### Pattern Connections

- Implement Trie and Short Encoding of Words, other reversed/suffix-oriented trie problems.

> **Complexity Summary**
> 
> The direct endsWith check costs O(number of words times length) per query; the reversed-trie backward walk costs O(longest word length) per query, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** reverse the direction of both construction and query to turn a suffix check into a prefix check.
- **Core Idea:** a trie built from reversed words, walked backward from the stream's newest character, detects stream-ending matches efficiently.
- **Time:** O(number of words times length) per query for the brute force, O(longest word length) per query for the trie approach.
- **Space:** O(stream length) for the brute force, O(total word characters plus stream length) for the trie approach.
- **Most Important Observation:** reversing both sides converts an unfamiliar suffix problem into a familiar prefix problem.
- **Interview Difficulty:** a clean trie-design problem with a clever direction-reversal trick.
- **One line memory trick:** reverse the words, walk the stream backward.

---

# Practice in the code editor

## Problem

Design an algorithm that accepts a stream of characters and checks if a suffix of these characters is a string of a given array of strings words.

For example, if words = ["abc", "xyz"] and the stream added the four characters (one by one) 'a', 'x', 'y', and 'z', your algorithm should detect that the suffix "xyz" of the characters "axyz" matches "xyz" from words.

Implement the StreamChecker class:
- StreamChecker(String[] words) Initializes the object with the strings array words.
- boolean query(char letter) Accepts a new character from the stream and returns true if any non-empty suffix from the stream forms a word that is in words, and false otherwise.

The stream keeps every letter queried so far, in order, so a word can be completed by letters that arrived in earlier queries. Only suffixes count: the matching word must end exactly at the letter just added.

Input format: The first line contains n, the number of words. Each of the next n lines contains one word. The next line contains m, the number of queries. Each of the next m lines contains one lowercase letter, the argument of a query call, in the order the calls are made.

Output format: Print m lines. Line i is true or false, the result of the i-th query.

## Examples

**Example 1**

```
Input:  words = ["cd","f","kl"], queries = ["a","b","c","d","e","f","k","l"]
Output: [false,false,false,true,false,true,false,true]
```

After a, ab and abc no suffix is a word. After abcd the suffix cd is a word, so true. After abcde nothing matches. After abcdef the suffix f is a word, so true. After abcdefk nothing matches. After abcdefkl the suffix kl is a word, so true.

## Constraints

- `1 <= words.length <= 2000`
- `1 <= words[i].length <= 200`
- `words[i] consists of lowercase English letters`
- `letter is a lowercase English letter`
- `At most 4 * 10^4 calls will be made to query`

## Hints

<details><summary>Hint 1</summary>

Reverse every word and insert it into a trie at construction.

</details>

<details><summary>Hint 2</summary>

On each query, append the letter and walk the trie backward through the buffered stream.

</details>

<details><summary>Hint 3</summary>

Return true the instant an end-of-word marker is reached.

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
cd
f
kl
8
a
b
c
d
e
f
k
l
```

Expected output:

```
false
false
false
true
false
true
false
true
```

