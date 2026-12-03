# Word Ladder

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, bfs, string · Category: Graphs

> Brute force to optimized: comparing each word against every other word directly versus BFS generating letter variations on the fly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/word-ladder  
Code editor: https://algorithmxlr8.io/solve-dsa/word-ladder

## 1. Problem Statement

**Problem Summary:** Given beginWord, endWord, and a wordList, a transformation sequence changes one letter at a time, with every intermediate word required to be in wordList. Return the length of the SHORTEST such transformation sequence from beginWord to endWord (counting all words in the sequence), or 0 if no such sequence exists.

![](../images/word-ladder/1785435810366-663906021.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | beginWord, endWord, wordList |
| Output | Length of the shortest transformation sequence (word count), or 0 |
| Key Insight | Treat each word as a graph node with an implicit edge to every word differing by exactly one letter; the answer is exactly the BFS shortest path length |
| Constraints | Up to 5000 words in wordList |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Shortest sequence of one-letter-at-a-time transformations" | An implicit graph where words are nodes and one-letter-different words are connected; BFS finds the shortest path length directly |

---

## 3. Understand the Problem

Model every valid word as a node in an implicit graph, with an edge connecting two words whenever they differ by EXACTLY one letter. The shortest transformation sequence from beginWord to endWord is then exactly the shortest path between these two nodes in this graph, found via standard BFS (since all edges have equal "weight" of one step).

> **Analogy: Finding the Fewest Single-Letter Edits to Turn One Word Into Another, Only Passing Through Valid Dictionary Words**
> 
> Picture a word game where each move changes exactly one letter, and every intermediate result must be a real dictionary word. Finding the fewest moves to go from a starting word to a target word is exactly a shortest-path search through a graph where dictionary words are connected whenever they differ by a single letter.

![](../images/word-ladder/1785435812714-553505561.png)

*Each word is a node; an edge connects words differing by one letter; the answer is the BFS shortest path*

---

## 4. Understand with Examples

### Example: beginWord="hit", endWord="cog", wordList=["hot","dot","dog","lot","log","cog"]

Result: 5 (the sequence hit -> hot -> dot -> dog -> cog has 5 words).

### Example: beginWord="hit", endWord="cog", wordList=["hot","dot","dog","lot","log"]

Result: 0 ("cog" is not in the wordList, so it can never be reached).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If endWord is not even present in wordList, no valid transformation sequence can ever reach it, so the answer is immediately 0.  
>   
> Observation 2: Since every "step" in a transformation sequence has equal cost (changing exactly one letter), a standard BFS (not a weighted shortest-path algorithm) correctly finds the shortest sequence length.  
>   
> Observation 3: From the current word, generating EVERY possible one-letter variation (25 alternate letters at each of the word's positions) and checking each against a hash set of remaining valid words directly finds all "neighboring" words in the implicit graph, without ever needing to compare against every word in the list directly.  
>   
> Observation 4: Removing a word from the set once it has been used as a BFS neighbor (visited) prevents revisiting it and keeps the search correctly bounded.

This leads to a standard BFS, generating letter variations directly at each step instead of comparing against every wordList entry.

---

## 6. Brute Force Solution

For each word processed in the BFS, compare it directly against EVERY other remaining word in wordList to check if they differ by exactly one letter.

**python**

```python
def differs_by_one(a, b):
    if len(a) != len(b):
        return False
    diff = sum(1 for x, y in zip(a, b) if x != y)
    return diff == 1

def ladder_length_brute(begin_word, end_word, word_list):
    if end_word not in word_list:
        return 0
    word_set = set(word_list)
    queue = [begin_word]
    word_set.discard(begin_word)
    level = 1
    while queue:
        next_queue = []
        for word in queue:
            if word == end_word:
                return level
            for other in list(word_set):                        # compare against EVERY remaining word
                if differs_by_one(word, other):
                    next_queue.append(other)
                    word_set.discard(other)
        queue = next_queue
        level += 1
    return 0
```

**java**

```java
// Conceptually: for each word processed in the BFS, compare it
// directly against EVERY remaining word in the word list to check if
// they differ by exactly one letter. Correct, but this costs O(word
// list size squared times word length) overall, wasteful compared to
// directly generating letter variations.
```

### Why the code is written this way

- Comparing directly against every remaining word finds valid neighbors clearly.
- This costs O(word list size squared times word length) overall, since every word potentially compares against every other; directly generating letter variations reduces each word's neighbor search to O(word length times alphabet size).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(word list size squared times word length).  
> **Space:** O(word list size) for the set.

**Limitation:** generating every possible one-letter variation directly (25 alternatives per position) and checking each against a hash set in O(1) avoids comparing against every other word individually.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> If endWord is not in the word set, return 0 immediately. Otherwise, seed a BFS queue with beginWord, removing it from the set. Process the queue level by level (each level representing one additional transformation step): for the current word, if it equals endWord, return the current level. Otherwise, for every position in the word, try every one of the 25 OTHER possible letters, forming a candidate word; if that candidate is in the remaining word set, remove it (mark visited) and add it to the next level's queue. Increment the level after each round; if the queue empties without reaching endWord, return 0.

Use BFS, generating all possible one-letter variations at each position directly, checking each against a hash set in O(1).

---

## 9. Optimized Solution

### Dry run for beginWord="hit", endWord="cog"

| BFS level | Words reached |
|---|---|
| 1 | hit |
| 2 | hot |
| 3 | dot, lot |
| 4 | dog, log |
| 5 | cog, MATCH, return 5 |

**python**

```python
def ladder_length(begin_word, end_word, word_list):
    word_set = set(word_list)
    if end_word not in word_set:
        return 0
    queue = [begin_word]
    word_set.discard(begin_word)
    level = 1
    while queue:
        next_queue = []
        for word in queue:
            if word == end_word:
                return level
            for i in range(len(word)):
                for c in 'abcdefghijklmnopqrstuvwxyz':
                    if c == word[i]:
                        continue
                    candidate = word[:i] + c + word[i+1:]           # generate the variation directly
                    if candidate in word_set:
                        word_set.discard(candidate)
                        next_queue.append(candidate)
        queue = next_queue
        level += 1
    return 0
```

**java**

```java
import java.util.*;

public class Main {
    static int ladderLength(String beginWord, String endWord, List<String> wordList) {
        Set<String> wordSet = new HashSet<>(wordList);
        if (!wordSet.contains(endWord)) return 0;
        Queue<String> queue = new LinkedList<>();
        queue.add(beginWord);
        wordSet.remove(beginWord);
        int level = 1;
        while (!queue.isEmpty()) {
            int size = queue.size();
            for (int k = 0; k < size; k++) {
                String word = queue.poll();
                if (word.equals(endWord)) return level;
                char[] chars = word.toCharArray();
                for (int i = 0; i < chars.length; i++) {
                    char original = chars[i];
                    for (char c = 'a'; c <= 'z'; c++) {
                        if (c == original) continue;
                        chars[i] = c;
                        String candidate = new String(chars);           // generate the variation directly
                        if (wordSet.contains(candidate)) {
                            wordSet.remove(candidate);
                            queue.add(candidate);
                        }
                    }
                    chars[i] = original;
                }
            }
            level++;
        }
        return 0;
    }
}
```

**cpp**

```cpp
int ladderLength(string beginWord, string endWord, vector<string>& wordList) {
    unordered_set<string> wordSet(wordList.begin(), wordList.end());
    if (!wordSet.count(endWord)) return 0;
    queue<string> q;
    q.push(beginWord);
    wordSet.erase(beginWord);
    int level = 1;
    while (!q.empty()) {
        int size = q.size();
        for (int k = 0; k < size; k++) {
            string word = q.front(); q.pop();
            if (word == endWord) return level;
            for (int i = 0; i < (int)word.size(); i++) {
                char original = word[i];
                for (char c = 'a'; c <= 'z'; c++) {
                    if (c == original) continue;
                    word[i] = c;                                            // generate the variation directly
                    if (wordSet.count(word)) {
                        wordSet.erase(word);
                        q.push(word);
                    }
                }
                word[i] = original;
            }
        }
        level++;
    }
    return 0;
}
```

### Why This Works

Generating every possible one-letter variation directly (25 alternate letters at each position) and checking each against a hash set is equivalent to finding every valid neighbor in the implicit graph, but in O(word length times alphabet size) rather than comparing against every other word individually; removing a word from the set once used (marking it visited) ensures BFS never revisits it, and processing the queue level by level correctly finds the SHORTEST transformation sequence, since BFS guarantees the first time a target is reached is via the minimum number of steps.

> **Time and Space Complexity**
> 
> **Time:** O(word list size times word length times alphabet size).  
> **Space:** O(word list size) for the set and queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare each word against every other word directly | O(word list size squared times length) | O(word list size) | Correct, but far slower for large word lists. |
| BFS generating letter variations directly | O(word list size times length times 26) | O(word list size) | The expected, efficient solution. |

---

## 11. Key Takeaways

Word Ladder is a classic "implicit graph" BFS problem: nodes and edges are never explicitly built, but generated on the fly via letter substitution.

### Common Mistakes

- Comparing each word against every other word in the list directly, instead of generating letter variations, causing unnecessary slowdown for large word lists.
- Forgetting to remove used words from the set, allowing them to be revisited and potentially causing incorrect results or infinite loops.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| endWord is not in wordList | Returns 0 immediately, since it can never be reached. |
| beginWord equals endWord | Correctly returns 1, requiring no actual transformation, though this scenario is unusual given problem constraints. |

### Interview Tips

Explicitly stating "generate letter variations directly instead of comparing against every word" demonstrates the key efficiency insight distinguishing a strong solution from a slow one.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"shortest sequence of one-letter-at-a-time word transformations"**, think: BFS over an implicit graph, generating letter variations directly.

### Interview Follow-up Questions

- How would you also return ALL shortest transformation sequences (Word Ladder II), not just the length of one?

### Pattern Connections

- Word Ladder II and Open the Lock, other implicit-graph BFS problems generating neighbors on the fly.

> **Complexity Summary**
> 
> The pairwise comparison approach costs O(word list size squared times length); the letter-generation BFS approach costs O(word list size times length times 26), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** BFS over an implicit graph, generating neighbors (letter variations) on the fly.
- **Core Idea:** words are nodes, connected by an edge when differing by exactly one letter; the answer is the BFS shortest path length.
- **Time:** O(word list size squared times length) for the brute force, O(word list size times length times 26) for the BFS approach.
- **Space:** O(word list size) for both.
- **Most Important Observation:** generating letter variations directly avoids comparing against every other word explicitly.
- **Interview Difficulty:** a very frequently asked, classic hard-tier implicit-graph BFS problem.
- **One line memory trick:** BFS, generating letter swaps as neighbors.

---

# Practice in the code editor

## Problem

A transformation sequence from word beginWord to word endWord using a dictionary wordList is a sequence of words beginWord -> s1 -> s2 -> ... -> sk such that:
- Every adjacent pair of words differs by a single letter.
- Every si for 1 <= i <= k is in wordList. Note that beginWord does not need to be in wordList.
- sk == endWord

Given two words, beginWord and endWord, and a dictionary wordList, return the number of words in the shortest transformation sequence from beginWord to endWord, or 0 if no such sequence exists.

The count includes both beginWord and endWord. If endWord is not in wordList, no sequence can end there and the answer is 0.

Input format: the first line contains beginWord. The second line contains endWord. The third line contains the integer n, the number of words in wordList. Each of the next n lines contains one word of wordList.

Output format: print a single integer, the number of words in the shortest transformation sequence, or 0 if none exists.

## Examples

**Example 1**

```
Input:  beginWord = "hit", endWord = "cog", wordList = ["hot","dot","dog","lot","log","cog"]
Output: 5
```

One shortest transformation sequence is "hit" -> "hot" -> "dot" -> "dog" -> "cog", which is 5 words long.
**Example 2**

```
Input:  beginWord = "hit", endWord = "cog", wordList = ["hot","dot","dog","lot","log"]
Output: 0
```

The endWord "cog" is not in wordList, therefore there is no valid transformation sequence.

## Constraints

- `1 <= beginWord.length <= 10`
- `endWord.length == beginWord.length`
- `1 <= wordList.length <= 5000`
- `wordList[i].length == beginWord.length`
- `beginWord, endWord, and wordList[i] consist of lowercase English letters`
- `beginWord != endWord`
- `All the words in wordList are unique`

## Hints

<details><summary>Hint 1</summary>

Model words as graph nodes; edges connect words differing by one letter.

</details>

<details><summary>Hint 2</summary>

Use BFS, generating all 25 letter variations at each position directly.

</details>

<details><summary>Hint 3</summary>

Remove used words from the set to avoid revisiting them.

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
hit
cog
6
hot
dot
dog
lot
log
cog
```

Expected output:

```
5
```

