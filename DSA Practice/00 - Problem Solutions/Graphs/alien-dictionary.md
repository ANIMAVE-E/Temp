# Alien Dictionary

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, topological sort, string · Category: Graphs

> Brute force to optimized: comparing every pair of words versus extracting constraints from adjacent pairs and topologically sorting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/alien-dictionary  
Code editor: https://algorithmxlr8.io/solve-dsa/alien-dictionary

## 1. Problem Statement

**Problem Summary:** Given a list of words sorted lexicographically according to the rules of an unknown alien alphabet, derive a valid ordering of the letters in that alien alphabet, or return an empty string if no valid ordering is possible (invalid input or a contradiction).

![](../images/alien-dictionary/1785435902178-968612409.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | words (sorted per the unknown alphabet) |
| Output | A valid letter ordering, or empty string if impossible |
| Key Insight | Comparing each ADJACENT pair of words reveals a direct ordering constraint between exactly one pair of letters (their first difference); build a graph from these constraints and topologically sort it |
| Constraints | Up to 100 words |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Derive an ordering from a list of items already sorted by some unknown rule" | Extract pairwise ordering constraints (as directed graph edges), then topologically sort them |

---

## 3. Understand the Problem

Comparing two ADJACENT words in the sorted list, their FIRST differing character directly reveals that the letter from the earlier word must come before the letter from the later word in the alien alphabet (a directed edge). Comparing NON-adjacent words provides no NEW information beyond what is already implied by the chain of adjacent comparisons. Collecting all such edges from every adjacent pair and running a topological sort (Kahn's algorithm) produces a valid letter ordering, or reveals impossibility if a cycle exists.

> **Analogy: Reconstructing an Unknown Alphabet's Order From a Sorted Phone Book**
> 
> Picture a phone book sorted according to some UNKNOWN alphabet ordering. Comparing each pair of adjacent names, their first point of difference reveals exactly one letter-ordering fact (which letter comes first). Collecting all these facts and arranging them consistently reconstructs the entire unknown alphabet's order, or reveals a contradiction if the facts conflict.

![](../images/alien-dictionary/1785435904381-805233658.png)

*Each adjacent word pair's first differing character reveals a direct ordering edge between two letters*

---

## 4. Understand with Examples

### Example: words = ["wrt","wrf","er","ett","rftt"]

Result: "wertf".

### Example: words = ["z","x","z"]

Result: "" (z comes before x from the first pair, but x before z is implied later, a contradiction, empty result).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every letter appearing anywhere in the input becomes a node in a directed graph, regardless of whether any ordering constraint involves it yet.  
>   
> Observation 2: For each ADJACENT pair of words, find their FIRST differing character position; the letter from the earlier word must precede the letter from the later word, an edge in the graph. If NO differing character is found and the earlier word is LONGER than the later word, this is an invalid input (a longer word cannot correctly sort before its own prefix), return empty immediately.  
>   
> Observation 3: Running Kahn's algorithm (BFS via in-degrees) on this graph produces a valid ordering of ALL letters, or reveals that some letters never get processed (a cycle, meaning contradictory constraints), which correctly signals impossibility.  
>   
> Observation 4: The final ordering must include every letter that appeared anywhere in the input, not just those directly involved in an ordering constraint.

This leads to extracting ordering edges from adjacent word pairs, then running Kahn's algorithm (topological sort) over all letters.

---

## 6. Brute Force Solution

Compare EVERY pair of words (not just adjacent ones) to extract ordering constraints, redundantly re-deriving information already implied by adjacent comparisons.

**python**

```python
def alien_order_brute(words):
    edges = set()
    letters = set(c for w in words for c in w)
    for i in range(len(words)):
        for j in range(i + 1, len(words)):                     # compare EVERY pair, not just adjacent
            w1, w2 = words[i], words[j]
            min_len = min(len(w1), len(w2))
            for k in range(min_len):
                if w1[k] != w2[k]:
                    edges.add((w1[k], w2[k]))
                    break
    # ... build graph from edges and topologically sort (same as optimized)
    return edges  # conceptually continues into the same topological sort as below
```

**java**

```java
// Conceptually: compare EVERY pair of words (not just adjacent ones) to
// extract ordering constraints. Correct in principle (adjacent pairs
// already imply everything non-adjacent pairs would reveal), but this
// redundantly re-derives already-implied information, costing O(words^2
// times word length) instead of O(words times word length).
```

### Why the code is written this way

- Comparing every pair of words directly extracts ordering constraints thoroughly.
- This is redundant: since words are sorted, ADJACENT comparisons already imply every ordering fact that non-adjacent comparisons would reveal, making the extra comparisons unnecessary work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(words squared times word length).  
> **Space:** O(distinct letter pairs) for the edge set.

**Limitation:** comparing only ADJACENT word pairs (not every pair) extracts the exact same complete set of ordering constraints, at a fraction of the cost.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Collect every distinct letter appearing in any word as a graph node. For each ADJACENT pair of words, find their first differing character; add a directed edge from the earlier word's letter to the later word's letter (if not already present, to avoid double-counting in-degree), and increment the target letter's in-degree. If no differing character exists and the earlier word is longer, return an empty string immediately (invalid). After processing all adjacent pairs, run Kahn's algorithm: seed a queue with every zero-in-degree letter, process it, appending it to the result and decrementing its neighbors' in-degrees, enqueueing any that reach zero. If the final result includes every letter, return it; otherwise, return an empty string (a cycle exists).

Extract ordering edges from adjacent word pairs only, then run Kahn's algorithm over all letters.

---

## 9. Optimized Solution

### Dry run for words = ["wrt","wrf","er","ett","rftt"]

| Adjacent pair | First difference | Edge added |
|---|---|---|
| wrt, wrf | t vs f | t before f |
| wrf, er | w vs e | w before e |
| er, ett | r vs t | r before t |
| ett, rftt | e vs r | e before r |

**python**

```python
def alien_order(words):
    adj = {c: set() for w in words for c in w}
    indeg = {c: 0 for c in adj}
    for i in range(len(words) - 1):
        w1, w2 = words[i], words[i + 1]                        # only ADJACENT pairs
        min_len = min(len(w1), len(w2))
        found = False
        for j in range(min_len):
            if w1[j] != w2[j]:
                if w2[j] not in adj[w1[j]]:
                    adj[w1[j]].add(w2[j])
                    indeg[w2[j]] += 1
                found = True
                break
        if not found and len(w1) > len(w2):
            return ''                                              # invalid: longer word sorts before its prefix
    queue = [c for c in indeg if indeg[c] == 0]
    result = []
    while queue:
        u = queue.pop(0)
        result.append(u)
        for v in adj[u]:
            indeg[v] -= 1
            if indeg[v] == 0:
                queue.append(v)
    return ''.join(result) if len(result) == len(indeg) else ''
```

**java**

```java
// Conceptually identical to Python: build the graph and in-degree map
// from ADJACENT word pairs only, then run Kahn's algorithm (BFS via
// in-degrees), returning the result if it includes every letter,
// otherwise an empty string.
```

### Why This Works

Since the input words are ALREADY sorted by the alien alphabet, comparing only ADJACENT pairs extracts every distinct ordering fact implied by the entire sorted list (a non-adjacent pair's ordering is always transitively implied by the chain of adjacent comparisons between them); running Kahn's algorithm on the resulting graph correctly produces a valid topological order respecting every extracted constraint, or reveals a cycle (contradictory constraints) if not every letter can be processed, correctly signaling an impossible/invalid input.

> **Time and Space Complexity**
> 
> **Time:** O(total characters across all words).  
> **Space:** O(distinct letters plus edges) for the graph.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare every pair of words directly | O(words squared times length) | O(letter pairs) | Correct, but redundant. |
| Compare only adjacent pairs, then topological sort | O(total characters) | O(letters plus edges) | The expected, efficient solution. |

---

## 11. Key Takeaways

Alien Dictionary combines two ideas cleanly: extracting ordering constraints from ADJACENT sorted-list comparisons only, then a standard topological sort to resolve them.

### Common Mistakes

- Comparing every pair of words instead of just adjacent ones, wasting effort on already-implied information.
- Forgetting the special invalid case: if a word is a PREFIX of, but comes AFTER, a longer version of itself, no valid ordering can exist.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A word appears before a longer version of itself with no other difference | Invalid, correctly returns an empty string. |
| Contradictory ordering constraints (a cycle) | Kahn's algorithm fails to process all letters, correctly returning an empty string. |

### Interview Tips

Explicitly stating "only adjacent pairs need to be compared, since sorting already implies everything else transitively" demonstrates recognizing the key efficiency insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"derive an ordering rule from a list already sorted by that unknown rule"**, think: extract pairwise constraints from adjacent comparisons, then topologically sort.

### Interview Follow-up Questions

- How would you detect and report specifically WHICH letters are involved in a contradiction, not just that one exists?

### Pattern Connections

- Course Schedule and Course Schedule II, both direct applications of the same topological sort technique.

> **Complexity Summary**
> 
> The all-pairs comparison approach costs O(words squared times length); the adjacent-pairs-only approach costs O(total characters), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** extract pairwise ordering constraints from adjacent sorted-list comparisons, then topologically sort.
- **Core Idea:** the first differing character between adjacent words reveals exactly one directed ordering edge; only adjacent pairs are needed.
- **Time:** O(words squared times length) for the brute force, O(total characters) for the optimized approach.
- **Space:** O(letter pairs) for the brute force, O(letters plus edges) for the optimized approach.
- **Most Important Observation:** adjacent comparisons alone capture every ordering constraint implied by the full sorted list.
- **Interview Difficulty:** a hard, classic combination of comparison-extraction and topological sort.
- **One line memory trick:** adjacent pairs give edges; topological sort gives the order.

---

# Practice in the code editor

## Problem

There is a new alien language that uses the English alphabet. However, the order of the letters is unknown to you.

You are given a list of strings words from the alien language's dictionary. Now it is claimed that the strings in words are sorted lexicographically by the rules of this new language.

If this claim is incorrect, and the given arrangement of strings in words cannot correspond to any order of letters, return "". Otherwise, return a string of the unique letters in the new alien language sorted in lexicographically increasing order by the new language's rules.

Lexicographic order works as in a normal dictionary: two words are compared at the first position where they differ, and the word whose letter comes first in the alphabet is the smaller one. If one word is a prefix of the other, the shorter word is smaller. So:

- Each pair of adjacent words gives at most one rule "letter x comes before letter y", taken from their first differing position.
- A word followed directly by one of its own proper prefixes (for example "abc" before "ab") makes the claim impossible, and the answer is "".
- Rules that contradict each other (for example z before x and x before z) also make the answer "".

The answer must contain every letter that appears anywhere in words exactly once, and no other letters.

On LeetCode any valid order is accepted when several exist. The tests on this judge are built so that either no order exists or the order of all the letters is fully determined, so the expected output is unique.

Input format: the first line contains an integer n, the number of words. Each of the next n lines contains one word.

Output format: print the letters in alien order as one string with no spaces. If no valid order exists, print an empty line.

## Examples

**Example 1**

```
Input:  words = ["wrt","wrf","er","ett","rftt"]
Output: "wertf"
```

Comparing adjacent words: wrt and wrf give t before f; wrf and er give w before e; er and ett give r before t; ett and rftt give e before r. Chaining the rules gives w < e < r < t < f, so the answer is wertf.
**Example 2**

```
Input:  words = ["z","x","z"]
Output: 
```

z then x gives z before x, but x then z gives x before z. The rules contradict each other, so no order exists and an empty line is printed.

## Constraints

- `1 <= words.length <= 100`
- `1 <= words[i].length <= 100`
- `words[i] consists of only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Compare only ADJACENT word pairs to extract ordering edges.

</details>

<details><summary>Hint 2</summary>

The first differing character reveals a directed edge between two letters.

</details>

<details><summary>Hint 3</summary>

Run Kahn's algorithm (topological sort); if not every letter is processed, return empty.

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
wrt
wrf
er
ett
rftt
```

Expected output:

```
wertf
```

