# Design Search Autocomplete System

Difficulty: **Advanced** · Level 1 · 12 min read · Tags: design, trie, heap, string · Category: Data Structure Design

> Brute force to optimized: a flat map rescanned on every keystroke versus a Trie caching sentence counts at every node along each insertion path.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-search-autocomplete-system  
Code editor: https://algorithmxlr8.io/solve-dsa/design-search-autocomplete-system

## 1. Problem Statement

**Problem Summary:** Design a search autocomplete system, initialized with historical sentences and their hot degrees (how many times each was searched). Implement input(c): if c is a lowercase letter or space, append it to the currently typed sentence and return the top 3 historical sentences that start with the currently typed prefix, sorted by hot degree descending (ties broken lexicographically ascending); if c is "#", the current sentence is finished, its hot degree is incremented by 1 (or it is added as new with degree 1), the typed sentence resets, and an empty list is returned.

![](../images/design-search-autocomplete-system/1785418806430-166710506.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | Constructor: sentences[], times[]. Then a sequence of input(c) calls, one character at a time |
| Output | Top 3 matching sentences by hot degree (ties by lexicographic order), or [] after "#" |
| Goal | Answer each keystroke's query efficiently, without rescanning every historical sentence |
| Constraints | Up to 100 initial sentences, up to 5000 input() calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Prefix-based lookup across many stored strings, queried incrementally character by character" | A Trie, the standard structure for prefix-based string queries |
| "Top-k matches by a score, at every prefix" | Cache each Trie node with the counts of every complete sentence passing through it, avoiding a full rescan per keystroke |

---

## 3. Understand the Problem

As the user types character by character, each new character narrows the "currently typed prefix," and the system must instantly report the top 3 known sentences matching that (growing) prefix. Since typing happens one character at a time, the system should ideally NOT need to re-examine every historical sentence on every single keystroke.

> **Analogy: A Search Box Suggesting Popular Past Searches**
> 
> Picture typing into a search box, and after every letter, the box instantly suggests the 3 most popular past searches starting with what you have typed so far. As you type each new letter, only searches matching so far need re-considering, not the entire search history from scratch.

![](../images/design-search-autocomplete-system/1785418808670-563528701.png)

*A Trie over historical sentences, with each node caching the counts of sentences passing through it*

---

## 4. Understand with Examples

### Example: sentences = ["i love you","island","iroman","i love leetcode"], times = [5,3,2,2]

| input(c) | Result |
|---|---|
| input('i') | ["i love you","island","i love leetcode"] |
| input(' ') | ["i love you","i love leetcode"] |
| input('a') | [] (no sentence starts with "i a") |
| input('#') | [] (finishes and records "i a" as a new sentence with degree 1) |

---

## 5. How Should We Think?

Before scanning every historical sentence on every single keystroke to check for a prefix match, notice that a Trie naturally represents shared prefixes as shared paths, and if each Trie node CACHES the counts of every complete sentence passing through it, each keystroke only needs to walk one more character down the Trie and read off that node's cached top matches directly.

> 💡 **Building the Intuition**
> 
> Observation 1: A Trie organizes strings so that all strings sharing a prefix share the same path down to that prefix's node, making "which sentences start with X" naturally correspond to "everything reachable from X's Trie node."  
>   
> Observation 2: If every Trie node stores a small map of {complete sentence: hot degree} for every sentence that PASSES THROUGH it (not just ends there), then finding the top 3 matches for any prefix is just reading that node's stored map directly, no traversal needed at query time.  
>   
> Observation 3: Since input() is called one character at a time, maintaining a "current Trie node" pointer that advances by exactly one child link per call means each keystroke does O(1) work to move, plus O(entries at that node log entries) to sort and pick the top 3.  
>   
> Observation 4: On "#", the currently typed sentence is inserted (or its count incremented) into the Trie along its entire path, updating every node's cached map along the way, and the "current node" pointer resets to the Trie root for the next sentence.

This leads to a Trie where each node caches {sentence: count} for every sentence passing through it, maintaining a "current node" pointer that advances one step per input(c) call, reading off the top 3 from that node's cache directly.

---

## 6. Brute Force Solution

Maintain a flat map from sentence to its hot degree. On every input(c) call, scan ALL sentences in this map to find those starting with the currently typed prefix, sort matches, and return the top 3.

### Step by step algorithm

- Maintain a flat hash map from sentence to hot degree, initialized from the constructor arguments.
- On input(c) with c not "#", append c to the current typed string; scan the ENTIRE map for sentences starting with this prefix.
- Sort matches by degree descending, then lexicographically; return the top 3.
- On input('#'), increment (or insert) the current sentence's count in the map, reset the typed string, and return [].

**python**

```python
class AutocompleteSystemBrute:
    def __init__(self, sentences, times):
        self.counts = dict(zip(sentences, times))
        self.cur = ''

    def input(self, c):
        if c == '#':
            self.counts[self.cur] = self.counts.get(self.cur, 0) + 1
            self.cur = ''
            return []
        self.cur += c
        matches = [(s, cnt) for s, cnt in self.counts.items() if s.startswith(self.cur)]  # scan ALL sentences
        matches.sort(key=lambda x: (-x[1], x[0]))
        return [s for s, _ in matches[:3]]
```

**java**

```java
import java.util.*;

class AutocompleteSystemBrute {
    Map<String, Integer> counts = new HashMap<>();
    StringBuilder cur = new StringBuilder();

    AutocompleteSystemBrute(String[] sentences, int[] times) {
        for (int i = 0; i < sentences.length; i++) counts.put(sentences[i], times[i]);
    }

    List<String> input(char c) {
        if (c == '#') {
            counts.merge(cur.toString(), 1, Integer::sum);
            cur.setLength(0);
            return new ArrayList<>();
        }
        cur.append(c);
        String prefix = cur.toString();
        List<Map.Entry<String, Integer>> matches = new ArrayList<>();
        for (Map.Entry<String, Integer> e : counts.entrySet()) {          // scan ALL sentences
            if (e.getKey().startsWith(prefix)) matches.add(e);
        }
        matches.sort((a, b) -> !a.getValue().equals(b.getValue()) ? b.getValue() - a.getValue() : a.getKey().compareTo(b.getKey()));
        List<String> result = new ArrayList<>();
        for (int i = 0; i < Math.min(3, matches.size()); i++) result.add(matches.get(i).getKey());
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class AutocompleteSystemBrute {
public:
    unordered_map<string,int> counts;
    string cur;

    AutocompleteSystemBrute(vector<string>& sentences, vector<int>& times) {
        for (int i = 0; i < (int)sentences.size(); i++) counts[sentences[i]] = times[i];
    }

    vector<string> input(char c) {
        if (c == '#') {
            counts[cur]++;
            cur.clear();
            return {};
        }
        cur += c;
        vector<pair<string,int>> matches;
        for (auto& [s, cnt] : counts) {                                    // scan ALL sentences
            if (s.substr(0, cur.size()) == cur) matches.push_back({s, cnt});
        }
        sort(matches.begin(), matches.end(), [](auto& a, auto& b) {
            return a.second != b.second ? a.second > b.second : a.first < b.first;
        });
        vector<string> result;
        for (int i = 0; i < min(3, (int)matches.size()); i++) result.push_back(matches[i].first);
        return result;
    }
};
```

### Why the code is written this way

- A flat map plus a full scan per keystroke directly implements the definition, correctly checking every sentence's prefix match.
- Rescanning ALL sentences on EVERY keystroke wastes work, especially as the historical sentence collection grows large.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(total sentences times average sentence length) per input(c) call, for the full scan and comparison.  
> **Space:** O(total sentences times average length).

**Limitation:** a Trie, with each node caching the sentences passing through it, lets each keystroke do O(1) traversal plus a sort over only the ALREADY-NARROWED candidates at that node, avoiding any full rescan.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full rescanning is wasteful: as more characters are typed, the set of matching sentences only ever SHRINKS (or stays the same), never grows, so re-checking sentences that already stopped matching is unnecessary repeated work.  
>   
> The Trie-with-cached-counts design: build a Trie over all historical sentences; at EVERY node along a sentence's path (not just its terminal node), record that sentence's current hot degree in that node's local map.  
>   
> Why this speeds up queries: the "current Trie node" pointer, maintained across successive input(c) calls, always represents exactly the currently typed prefix's node; its cached map already contains precisely the sentences matching that prefix, with no need to filter anything else.  
>   
> The core idea: cache prefix-matching sentences directly at each Trie node during insertion, so each keystroke's query becomes reading and sorting only the relevant node's small cached map.

Build a Trie where every node caches {sentence: count} for every sentence passing through it (updated at insertion time along the whole path). Maintain a current-node pointer, advancing by one child link per input(c) call (or null if no branch exists); read the top 3 from the current node's cache. On "#", insert (or increment) the finished sentence along its full path and reset to the root.

---

## 9. Optimized Solution

### Dry run for sentences=["i love you","island","iroman","i love leetcode"], times=[5,3,2,2]

| input(c) | Trie node reached | Cached sentences at that node | Result |
|---|---|---|---|
| 'i' | node for prefix "i" | {i love you:5, island:3, iroman:2, i love leetcode:2} | ["i love you","island","i love leetcode"] |
| ' ' | node for prefix "i " | {i love you:5, i love leetcode:2} | ["i love you","i love leetcode"] |
| 'a' | no child "a" exists at "i a" node -> null | none | [] |

![](../images/design-search-autocomplete-system/1785418811938-299456212.png)

*Each keystroke advances the current Trie node by one; its cached map is read and sorted directly*

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.counts = {}                          # sentence -> count, for every sentence through this node

class AutocompleteSystem:
    def __init__(self, sentences, times):
        self.root = TrieNode()
        self.cur = ''
        self.node = self.root
        for s, t in zip(sentences, times):
            self._add(s, t)

    def _add(self, s, delta):
        node = self.root
        node.counts[s] = node.counts.get(s, 0) + delta
        for ch in s:
            node = node.children.setdefault(ch, TrieNode())
            node.counts[s] = node.counts.get(s, 0) + delta       # cache at EVERY node along the path

    def input(self, c):
        if c == '#':
            self._add(self.cur, 1)
            self.cur = ''
            self.node = self.root
            return []
        self.cur += c
        if self.node is not None:
            self.node = self.node.children.get(c)                 # advance by one character
        if self.node is None:
            return []
        matches = sorted(self.node.counts.items(), key=lambda x: (-x[1], x[0]))
        return [s for s, _ in matches[:3]]
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    Map<String, Integer> counts = new HashMap<>();    // sentence -> count, for every sentence through this node
}

class AutocompleteSystem {
    TrieNode root = new TrieNode();
    TrieNode node = root;
    StringBuilder cur = new StringBuilder();

    AutocompleteSystem(String[] sentences, int[] times) {
        for (int i = 0; i < sentences.length; i++) add(sentences[i], times[i]);
    }

    void add(String s, int delta) {
        TrieNode n = root;
        n.counts.merge(s, delta, Integer::sum);
        for (char ch : s.toCharArray()) {
            n = n.children.computeIfAbsent(ch, k -> new TrieNode());
            n.counts.merge(s, delta, Integer::sum);                 // cache at EVERY node along the path
        }
    }

    List<String> input(char c) {
        if (c == '#') {
            add(cur.toString(), 1);
            cur.setLength(0);
            node = root;
            return new ArrayList<>();
        }
        cur.append(c);
        if (node != null) node = node.children.get(c);               // advance by one character
        if (node == null) return new ArrayList<>();
        List<Map.Entry<String, Integer>> matches = new ArrayList<>(node.counts.entrySet());
        matches.sort((a, b) -> !a.getValue().equals(b.getValue()) ? b.getValue() - a.getValue() : a.getKey().compareTo(b.getKey()));
        List<String> result = new ArrayList<>();
        for (int i = 0; i < Math.min(3, matches.size()); i++) result.add(matches.get(i).getKey());
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode {
    unordered_map<char, TrieNode*> children;
    unordered_map<string,int> counts;                 // sentence -> count, for every sentence through this node
};

class AutocompleteSystem {
public:
    TrieNode* root = new TrieNode();
    TrieNode* node = root;
    string cur;

    AutocompleteSystem(vector<string>& sentences, vector<int>& times) {
        for (int i = 0; i < (int)sentences.size(); i++) add(sentences[i], times[i]);
    }

    void add(const string& s, int delta) {
        TrieNode* n = root;
        n->counts[s] += delta;
        for (char ch : s) {
            if (!n->children.count(ch)) n->children[ch] = new TrieNode();
            n = n->children[ch];
            n->counts[s] += delta;                                    // cache at EVERY node along the path
        }
    }

    vector<string> input(char c) {
        if (c == '#') {
            add(cur, 1);
            cur.clear();
            node = root;
            return {};
        }
        cur += c;
        if (node != nullptr) {
            auto it = node->children.find(c);
            node = (it != node->children.end()) ? it->second : nullptr;   // advance by one character
        }
        if (node == nullptr) return {};
        vector<pair<string,int>> matches(node->counts.begin(), node->counts.end());
        sort(matches.begin(), matches.end(), [](auto& a, auto& b) {
            return a.second != b.second ? a.second > b.second : a.first < b.first;
        });
        vector<string> result;
        for (int i = 0; i < min(3, (int)matches.size()); i++) result.push_back(matches[i].first);
        return result;
    }
};
```

### Why This Works

Since every sentence is inserted along its ENTIRE Trie path (not just at its terminal node), each node's cached map exactly reflects every historical sentence sharing that node's prefix, along with its up-to-date hot degree. Maintaining a "current node" pointer that advances one child link per keystroke means each input(c) call does only O(1) traversal work, plus sorting the (typically small) set of already-matching candidates cached at that specific node, correctly reproducing the same result as a full rescan but without ever re-examining non-matching sentences.

> **Time and Space Complexity**
> 
> **Time:** O(sentence length) total for insertion (spread across "#" calls), O(m log m) per input(c) call, m being the number of sentences sharing the current prefix (typically small).  
> **Space:** O(total characters across all sentences times average matching count per node) for the Trie and its cached maps.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Flat map, full rescan per keystroke | O(total sentences times length) per call | O(total sentences times length) | Correct, but rescans everything on every keystroke. |
| Trie with cached counts per node | O(m log m) per call, m = matches at that node | O(total chars times average matches per node) | The expected, standard autocomplete design. |

---

## 11. Key Takeaways

Design Search Autocomplete System is the canonical Trie-based prefix-query design problem, showing how caching relevant data directly AT each Trie node avoids full rescans on every incremental query.

### Common Mistakes

- Only recording a sentence at its FINAL Trie node instead of at every node along its path, breaking the ability to answer prefix queries directly from intermediate nodes.
- Forgetting to handle the "current node became null" case (no sentence shares this prefix), which must persist as null until the next "#" resets it.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Typing a prefix that matches no historical sentence at all | Returns [] for that and all subsequent characters until the next "#". |
| Finishing a brand new sentence never seen before | It is added with hot degree 1, becoming a candidate for future queries. |

### Interview Tips

Explicitly stating "cache the relevant sentences AT each Trie node during insertion, not just search on demand" is the key insight that turns a rescan-per-keystroke design into an efficient one.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"prefix-based lookup queried incrementally, one character at a time"**, think: a Trie with cached results at each node, and a pointer that advances one step per query.

### Interview Follow-up Questions

- How would you bound memory if the historical sentence collection grows very large (e.g., evicting rarely used cached entries)?
- How would you support deleting a historical sentence from the system?

### Pattern Connections

- Implement Trie (Prefix Tree), the foundational structure this problem builds upon.
- Any "incremental prefix query, top-k by score" design problem, solvable via a Trie with per-node cached rankings.

> **Complexity Summary**
> 
> The flat-map rescan approach costs O(total sentences times length) per keystroke; the Trie-with-cached-counts approach costs O(m log m) per keystroke, m being only the sentences actually sharing the current prefix, the standard efficient design.

---

## 12. Final Summary

- **Pattern:** a Trie caching relevant sentence data at every node along each sentence's path, enabling O(1) traversal per keystroke.
- **Core Idea:** maintain a current-node pointer advancing one character per input(c) call; read and sort that node's cached {sentence: count} map for the top 3.
- **Time:** O(total sentences times length) per call for the flat-map rescan, O(m log m) per call for the Trie approach.
- **Space:** O(total sentences times length) versus O(total chars times average matches per node).
- **Most Important Observation:** caching matching sentences directly at each Trie node during insertion avoids ever rescanning non-matching sentences at query time.
- **Interview Difficulty:** a well-known, moderately hard Trie-based design problem, foundational to real autocomplete systems.
- **One line memory trick:** a Trie caching sentence counts at every node; advance one node per keystroke, read its cache.

---

# Practice in the code editor

## Problem

Design a search autocomplete system for a search engine. Users may input a sentence (at least one word and end with a special character '#').

You are given a string array sentences and an integer array times both of length n where sentences[i] is a previously typed sentence and times[i] is the corresponding number of times the sentence was typed. For each input character except '#', return the top 3 historical hot sentences that have the same prefix as the part of the sentence already typed.

Here are the specific rules:
- The hot degree for a sentence is defined as the number of times a user typed the exactly same sentence before.
- The returned top 3 hot sentences should be sorted by hot degree (The first is the hottest one). If several sentences have the same hot degree, use ASCII code order (smaller one appears first).
- If less than 3 hot sentences exist, return as many as you can.
- When the input is a special character, it means the sentence ends, and in this case, you need to return an empty list.

Implement the AutocompleteSystem class:
- AutocompleteSystem(String[] sentences, int[] times) Initializes the object with the sentences and times arrays.
- List input(char c) This indicates that the user typed the character c. It returns an empty array [] if c == '#' and stores the inputted sentence in the system (its hot degree goes up by 1, or it is added with hot degree 1 if it is new). Otherwise it returns the top 3 historical hot sentences that have the same prefix as the part of the sentence already typed. If there are fewer than 3 matches, return them all.

After a '#', the typed text is cleared and the next character starts a new sentence. Once the typed prefix matches no sentence, every further character of that sentence also returns an empty list. In ASCII order a space comes before every lowercase letter.

Input format: the first line contains n. Each of the next n lines contains one historical sentence and its count, written as sentence|times (the sentence, a pipe character, then the integer). The next line contains q, the number of input calls. Each of the next q lines contains the typed character: a lowercase letter, the word SPACE for a space character, or the hash character for the end of the sentence.

Output format: print one line per input call, in order. The line contains the returned sentences in rank order joined by the pipe character |, or is empty when the returned list is empty (always the case for the end of sentence character).

## Examples

**Example 1**

```
Input:  sentences = ["i love you","island","iroman","i love leetcode"], times = [5,3,2,2], inputs = ['i', ' ', 'a', '#']
Output: i love you|island|i love leetcode
i love you|i love leetcode


```

input('i') returns "i love you" (5), "island" (3) and "i love leetcode" (2). There are four sentences with prefix "i"; "iroman" and "i love leetcode" have the same hot degree, and since ' ' has ASCII code 32 and 'r' has ASCII code 114, "i love leetcode" comes first and "iroman" is cut off as the fourth. input(' ') returns "i love you" and "i love leetcode", the only sentences with prefix "i ". input('a') returns nothing because no sentence starts with "i a", so the line is empty. input('#') ends the sentence, stores "i a" with hot degree 1 and prints an empty line.

## Constraints

- `n == sentences.length`
- `n == times.length`
- `1 <= n <= 100`
- `1 <= sentences[i].length <= 100`
- `1 <= times[i] <= 50`
- `c is a lowercase English letter, a hash '#', or space ' '.`
- `Each tested sentence will be a sequence of characters c that end with the character '#'.`
- `Each tested sentence will have a length in the range [1, 200].`
- `The words in each input sentence are separated by single spaces.`
- `At most 5000 calls will be made to input.`

## Hints

<details><summary>Hint 1</summary>

Build a Trie over all historical sentences.

</details>

<details><summary>Hint 2</summary>

At every node along a sentence's path, cache {sentence: hot degree}.

</details>

<details><summary>Hint 3</summary>

Maintain a current-node pointer, advancing one character per input(c) call; read that node's cache for the top 3.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    cin.ignore();

    // Write your solution here.
    // Print each input() result as a pipe-separated list on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // Print each input() result as a pipe-separated list on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print each input() result as a pipe-separated list on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print each input() result as a pipe-separated list on its own line.

```

## Sample test cases

**Test 1**

Input:

```
4
i love you|5
island|3
iroman|2
i love leetcode|2
4
i
SPACE
a
#
```

Expected output:

```
i love you|island|i love leetcode
i love you|i love leetcode


```

