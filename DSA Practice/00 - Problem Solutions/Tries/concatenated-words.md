# Concatenated Words

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: trie, dynamic programming, string · Category: Tries

> Brute force to optimized: unmemoized recursive splitting versus a trie-shared word-break dynamic programming approach.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/concatenated-words  
Code editor: https://algorithmxlr8.io/solve-dsa/concatenated-words

## 1. Problem Statement

**Problem Summary:** Given an array of distinct words, return all words in the array that are concatenated words, meaning a word that can be entirely formed by concatenating at least two shorter words from the same array.

![](../images/concatenated-words/1785429809198-54449033.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | words array of distinct strings |
| Output | All words that can be split into two or more other words from the same list |
| Key Insight | This is a word-break problem per word, using the OTHER words as the dictionary, requiring at least two pieces |
| Constraints | Up to 10^4 words, total characters up to 6*10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Can this word be split into other words from the list?" | The classic word-break dynamic programming pattern, checking splittability via a reachability array |
| "Many words share prefixes with each other" | A trie built from all words lets the word-break DP walk trie paths instead of re-hashing every substring, sharing work across all check points |

---

## 3. Understand the Problem

A word is concatenated exactly when its characters can be partitioned into two or more pieces, each of which is itself a word present in the array (the same word used as a whole is not itself a valid single "piece" since at least two pieces are required). This is precisely the word-break problem, applied independently to each word using the full word list as the dictionary.

> **Analogy: Checking If a Long Compound Name Is Built From Shorter Names on a Roster**
> 
> Picture checking whether a long compound name is entirely built by joining two or more shorter names already present on a roster. Marking which prefix lengths of the compound name are reachable using roster names, moving left to right, answers whether the FULL compound name is reachable using at least two names.

![](../images/concatenated-words/1785429811026-324998257.png)

*A word is concatenated if it splits into two or more pieces, each a word from the same list*

---

## 4. Understand with Examples

### Example: words = ["cat", "cats", "catsdogcats", "dog", "dogcatsdog", "hippopotamuses", "rat", "ratcatdogcat"]

Result: ["catsdogcats","dogcatsdog","ratcatdogcat"]. "catsdogcats" splits into "cats"+"dog"+"cats". "dogcatsdog" splits into "dog"+"cats"+"dog". "ratcatdogcat" splits into "rat"+"cat"+"dog"+"cat".

---

## 5. How Should We Think?

Before recursively trying every possible way to split each word into pieces (an exponential search without memoization), notice that this is exactly the classic word-break dynamic programming problem: a boolean reachability array over prefix lengths, filled in using a dictionary of the OTHER words.

> 💡 **Building the Intuition**
> 
> Observation 1: A word of length n can be checked for splittability using a boolean array dp of size n+1, where dp[i] means the prefix of length i is reachable via some sequence of dictionary words.  
>   
> Observation 2: dp[0] is trivially true (an empty prefix needs no pieces). For each reachable dp[i], checking every dictionary word starting at position i extends reachability to dp[i + word length] if that substring matches a dictionary word.  
>   
> Observation 3: The word matches the "at least two pieces" requirement automatically, AS LONG AS the single piece spanning the ENTIRE word (from position 0 to n) is excluded from counting as a valid completion by itself.  
>   
> Observation 4: Building a TRIE from all words lets each dp[i] extend to matches directly by walking the trie forward from position i, rather than re-slicing and re-hashing every possible substring starting there, sharing structure across all the different starting points and words checked.

This leads to building a trie from all words once, then running a word-break style DP per word (walking the trie from each reachable prefix length), excluding the whole-word-as-one-piece case.

---

## 6. Brute Force Solution

For each word, recursively try every way to split it into pieces, checking each piece against a hash set of words, without memoization.

**python**

```python
def can_form_brute(word, word_set):
    def backtrack(start, pieces_used):
        if start == len(word):
            return pieces_used >= 2
        for end in range(start + 1, len(word) + 1):
            piece = word[start:end]
            if piece in word_set:
                if backtrack(end, pieces_used + 1):        # try every possible split point
                    return True
        return False
    return backtrack(0, 0)
```

**java**

```java
// Conceptually: recursively try every possible split point for each word,
// checking each candidate piece against a hash set, without memoization.
// Correct, but exponential in the worst case since overlapping
// sub-problems (the same starting position) are recomputed repeatedly.
```

### Why the code is written this way

- Recursively trying every split point directly implements the definition.
- Without memoization, the same starting position gets recomputed repeatedly across different branches, costing exponential time in the worst case.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to word length) worst case per word without memoization.  
> **Space:** O(word length) recursion depth.

**Limitation:** a word-break DP over prefix reachability, combined with a shared trie for prefix matching, brings this down to a low-order polynomial per word.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a trie from ALL words once. For each word, run a word-break DP: dp[0] = true. For each i where dp[i] is true, walk the trie starting at position i, character by character; whenever the walk passes an end-of-word marker at some position j, set dp[j] = true (UNLESS i is 0 and j is the very end of the word, which would mean using the entire word as a single piece, not allowed). The word is concatenated exactly when dp[word length] ends up true.

Build a shared trie once; run a word-break DP per word using trie walks, excluding the single whole-word piece case.

---

## 9. Optimized Solution

### Dry run for "catdog" using dictionary {"cat","dog"}

| dp index reached | Trie walk from there | New dp index set |
|---|---|---|
| dp[0] = true | Walk "cat", hits end-of-word at position 3 (not the whole word since word length is 6) | dp[3] = true |
| dp[3] = true | Walk "dog" from position 3, hits end-of-word at position 6 | dp[6] = true, MATCH (dp[word length] is true) |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False

def build_trie(words):
    root = TrieNode()
    for w in words:
        node = root
        for c in w:
            node = node.children.setdefault(c, TrieNode())
        node.is_end = True
    return root

def can_form(word, root):
    n = len(word)
    dp = [False] * (n + 1)
    dp[0] = True
    for i in range(n):
        if not dp[i]:
            continue
        node = root
        for j in range(i, n):
            c = word[j]
            if c not in node.children:
                break                                            # no further match possible from here
            node = node.children[c]
            if node.is_end and not (i == 0 and j == n - 1):        # exclude the whole word as one piece
                dp[j + 1] = True
    return dp[n]

def find_all_concatenated_words(words):
    root = build_trie(words)
    return [w for w in words if can_form(w, root)]
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

public class Main {
    static TrieNode buildTrie(List<String> words) {
        TrieNode root = new TrieNode();
        for (String w : words) {
            TrieNode node = root;
            for (char c : w.toCharArray()) node = node.children.computeIfAbsent(c, k -> new TrieNode());
            node.isEnd = true;
        }
        return root;
    }

    static boolean canForm(String word, TrieNode root) {
        int n = word.length();
        boolean[] dp = new boolean[n + 1];
        dp[0] = true;
        for (int i = 0; i < n; i++) {
            if (!dp[i]) continue;
            TrieNode node = root;
            for (int j = i; j < n; j++) {
                char c = word.charAt(j);
                if (!node.children.containsKey(c)) break;              // no further match possible
                node = node.children.get(c);
                if (node.isEnd && !(i == 0 && j == n - 1)) dp[j + 1] = true;  // exclude whole word as one piece
            }
        }
        return dp[n];
    }

    static List<String> findAllConcatenatedWords(List<String> words) {
        TrieNode root = buildTrie(words);
        List<String> result = new ArrayList<>();
        for (String w : words) if (canForm(w, root)) result.add(w);
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; bool isEnd = false; };

TrieNode* buildTrie(vector<string>& words) {
    TrieNode* root = new TrieNode();
    for (auto& w : words) {
        TrieNode* node = root;
        for (char c : w) {
            if (!node->children.count(c)) node->children[c] = new TrieNode();
            node = node->children[c];
        }
        node->isEnd = true;
    }
    return root;
}

bool canForm(const string& word, TrieNode* root) {
    int n = word.size();
    vector<bool> dp(n + 1, false);
    dp[0] = true;
    for (int i = 0; i < n; i++) {
        if (!dp[i]) continue;
        TrieNode* node = root;
        for (int j = i; j < n; j++) {
            char c = word[j];
            if (!node->children.count(c)) break;                       // no further match possible
            node = node->children[c];
            if (node->isEnd && !(i == 0 && j == n - 1)) dp[j + 1] = true;   // exclude whole word as one piece
        }
    }
    return dp[n];
}

vector<string> findAllConcatenatedWords(vector<string>& words) {
    TrieNode* root = buildTrie(words);
    vector<string> result;
    for (auto& w : words) if (canForm(w, root)) result.push_back(w);
    return result;
}
```

### Why This Works

The dp array correctly tracks every prefix length reachable via some sequence of dictionary words, and building it via trie walks (rather than re-slicing and re-hashing substrings) shares the character-matching work across every different starting position and word checked. Excluding the case where a single piece spans the ENTIRE word correctly enforces the "at least two pieces" requirement, since only genuinely SHORTER intermediate pieces are allowed to mark dp positions before the very end.

> **Time and Space Complexity**
> 
> **Time:** O(total characters times average word length) considering all words and their trie walks.  
> **Space:** O(total characters) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive split without memoization | O(2^word length) worst case per word | O(word length) | Correct, but exponential and impractical at scale. |
| Trie plus word-break DP | O(total characters times avg word length) | O(total characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Concatenated Words combines the classic word-break dynamic programming pattern with a shared trie, applied independently to every word in the list using the rest of the list as its dictionary.

### Common Mistakes

- Forgetting to exclude the whole word as a single piece, which would incorrectly mark every word as "concatenated" from itself.
- Rebuilding a fresh dictionary structure per word instead of sharing one trie built once from all words.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A word cannot be split into any combination of other words | It is excluded from the result. |
| An empty string is present in the word list | It contributes no valid pieces and cannot itself be a concatenated word. |

### Interview Tips

Explicitly stating "this is word-break, applied per word, using the rest of the list as the dictionary, with at least two pieces required" connects this problem immediately to a very well known pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can this string be built by joining other strings from the same list"**, think: word-break dynamic programming, using a shared trie for efficient prefix matching.

### Interview Follow-up Questions

- How would you also RECONSTRUCT one valid split (the actual list of pieces), not just determine whether a word is concatenated?

### Pattern Connections

- Word Break and Word Break II, the foundational versions of this same dynamic programming pattern.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^word length) worst case per word; the trie plus word-break DP approach costs roughly O(total characters times average word length), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** word-break dynamic programming, applied per word, sharing a single trie across the whole word list.
- **Core Idea:** a word is concatenated exactly when its prefix-reachability array reaches the full length using at least two dictionary pieces.
- **Time:** O(2^word length) per word for the brute force, O(total characters times average word length) for the trie-DP approach.
- **Space:** O(word length) for the brute force, O(total characters) for the trie-DP approach.
- **Most Important Observation:** excluding the whole-word-as-one-piece case is the only twist distinguishing this from plain word-break.
- **Interview Difficulty:** a hard word-break variant combined with trie-based prefix matching.
- **One line memory trick:** word-break per word, excluding the single whole-word piece.

---

# Practice in the code editor

## Problem

Given an array of strings words (without duplicates), return all the concatenated words in the given list of words.

A concatenated word is defined as a string that is comprised entirely of at least two shorter words (not necessarily distinct) in the given array.

For example, if the list contains "cat" and "dog", then "catdogcat" is a concatenated word because it is "cat" + "dog" + "cat". The same shorter word may be used several times, but a word can not be built from itself alone.

LeetCode accepts the answer in any order. This judge checks one fixed order: print the concatenated words in the same order as they appear in the input.

Input format: the first line contains n. Each of the next n lines contains one word.

Output format: print every concatenated word on its own line, in input order. If there are none, print nothing.

## Examples

**Example 1**

```
Input:  words = ["cat","cats","catsdogcats","dog","dogcatsdog","hippopotamuses","rat","ratcatdogcat"]
Output: ["catsdogcats","dogcatsdog","ratcatdogcat"]
```

"catsdogcats" can be concatenated by "cats", "dog" and "cats". "dogcatsdog" can be concatenated by "dog", "cats" and "dog". "ratcatdogcat" can be concatenated by "rat", "cat", "dog" and "cat". "hippopotamuses" can not be split into other words of the list.

## Constraints

- `1 <= words.length <= 10^4`
- `1 <= words[i].length <= 30`
- `words[i] consists of only lowercase English letters.`
- `All the strings of words are unique.`
- `1 <= sum(words[i].length) <= 10^5`

## Hints

<details><summary>Hint 1</summary>

This is word-break, applied per word, using the rest of the list as the dictionary.

</details>

<details><summary>Hint 2</summary>

Build one trie from all words to share prefix-matching work.

</details>

<details><summary>Hint 3</summary>

Exclude the single piece spanning the entire word from counting as a valid completion.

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
8
cat
cats
catsdogcats
dog
dogcatsdog
hippopotamuses
rat
ratcatdogcat
```

Expected output:

```
catsdogcats
dogcatsdog
ratcatdogcat
```

