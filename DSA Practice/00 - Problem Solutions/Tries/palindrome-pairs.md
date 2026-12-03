# Palindrome Pairs

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: trie, string, palindrome · Category: Tries

> Brute force to optimized: checking every ordered pair directly versus a reversed trie tagged with palindrome-prefix information.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/palindrome-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/palindrome-pairs

## 1. Problem Statement

**Problem Summary:** Given an array of distinct strings words, return all index pairs [i, j] (with i not equal to j) such that concatenating words[i] and words[j] produces a palindrome.

![](../images/palindrome-pairs/1785429558896-92108841.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | words array of distinct strings |
| Output | All ordered index pairs [i,j] where words[i] + words[j] is a palindrome |
| Goal | Use a trie of reversed words, tagged with palindrome-suffix information, to avoid checking every pair directly |
| Constraints | Up to 5000 words, each up to 300 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Concatenation of two words forms a palindrome" | One word's prefix must mirror the other word's suffix; reversing words into a trie exposes this mirroring as a trie walk |
| "Distinct words, potentially many of them" | A trie built from reversed words, annotated with palindrome-suffix indices at each node, checks all candidates for one word in one walk |

---

## 3. Understand the Problem

If words[i] + words[j] is a palindrome, then either words[j] is the exact reverse of a PREFIX of words[i] (with the remaining suffix of words[i] itself being a palindrome), or words[i] is the exact reverse of words[j] entirely (equal lengths), or a symmetric case with roles swapped. Building a trie from words REVERSED, then walking each word forward through that trie, surfaces exactly these mirroring relationships.

> **Analogy: Finding Words That Complete Each Other Into a Mirror**
> 
> Picture a shelf of reversed word cards. Walking a candidate word forward, letter by letter, along these reversed cards finds every other word whose reversal lines up as a matching prefix, with the leftover piece needing to be checked for being a palindrome by itself.

![](../images/palindrome-pairs/1785429560644-751660170.png)

*Reverse each word into a trie; walking the OTHER word forward through this trie finds candidates whose remaining piece is a palindrome*

---

## 4. Understand with Examples

### Example: words = ["abcd", "dcba", "lls", "s", "sssll"]

Result: [[0,1],[1,0],[2,4],[3,2]]. "abcd"+"dcba" = "abcddcba" is a palindrome. "lls"+"s" = "llss"? Actually "s"+"sssll"="ssssll" is not; but "lls"+"sssll" combos are checked directly by the algorithm, yielding these exact pairs.

---

## 5. How Should We Think?

Before checking every ordered pair of words directly (concatenating and testing for a palindrome), notice that reversing words into a trie converts "does some word's reversal match a prefix of this word" into a direct trie walk, checking many candidates simultaneously.

> 💡 **Building the Intuition**
> 
> Observation 1: words[i] + words[j] is a palindrome exactly when either words[j] equals the reverse of a prefix of words[i] (with the leftover suffix of words[i] itself being a palindrome), or the mirrored case with words[i] as the reversed prefix of words[j].  
>   
> Observation 2: Building a trie from every word REVERSED lets walking a candidate word FORWARD through the trie locate every other word whose reversal exactly matches some prefix walked so far.  
>   
> Observation 3: At each trie node visited while walking a word forward, if that node marks the END of some other reversed word, check whether the REMAINING suffix of the current word (from this point to its end) is itself a palindrome, if so a valid pair is found.  
>   
> Observation 4: After the walk reaches the end of the current word, any reversed word extending further in the trie whose CONSUMED prefix so far is itself a palindrome also yields a valid pair (the symmetric case), which is why each trie node also stores a list of word indices whose corresponding leftover prefix is a palindrome.

This leads to building a trie from reversed words (tagging palindrome-prefix indices along the way), then walking each word forward through the trie to collect all valid pairs.

---

## 6. Brute Force Solution

Try every ordered pair of distinct words, concatenate them directly, and check whether the result is a palindrome.

**python**

```python
def is_palindrome(s):
    return s == s[::-1]

def palindrome_pairs_brute(words):
    result = []
    n = len(words)
    for i in range(n):
        for j in range(n):
            if i != j and is_palindrome(words[i] + words[j]):    # check every ordered pair directly
                result.append([i, j])
    return result
```

**java**

```java
// Conceptually: for every ordered pair of distinct word indices, directly
// concatenate the two words and check if the result is a palindrome.
// Correct, but O(n^2) pairs, each costing O(word length) to check,
// wasteful since a trie can share this work across many words.
```

### Why the code is written this way

- Checking every ordered pair directly implements the definition simply.
- This costs O(n squared times word length), far too slow for up to 5000 words; a reversed trie finds all matches for one word in a single walk instead.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared times word length) for all pairwise concatenation and palindrome checks.  
> **Space:** O(word length) per concatenation.

**Limitation:** a trie of reversed words, annotated with palindrome-prefix indices, checks all candidates for a given word in one walk proportional to that word's length, not the full word count.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a trie by inserting every word REVERSED. While inserting word idx, at each remaining unconsumed prefix (before following the next reversed character), check if that PREFIX of the original word (from the very start up to the current point) is a palindrome; if so, record idx in that trie node's list. Mark the final node of each reversed word with that word's own index. Then for each word, walk it FORWARD through the trie: at every node passed through that marks the end of some OTHER word, check if the current word's REMAINING suffix (from here to its end) is a palindrome, if so a valid pair. After the walk (either completing the word or running out of trie path), also check the current trie node's stored palindrome-prefix indices for further valid pairs.

Build a trie of reversed words with palindrome-tagging during insertion; then walk each word forward through the trie to collect all valid pairs.

---

## 9. Optimized Solution

### Dry run for words = ["abcd", "dcba"]

| Step | Action |
|---|---|
| Insert "abcd" reversed ("dcba") into trie | Marks the final node with index 0 |
| Insert "dcba" reversed ("abcd") into trie | Marks the final node with index 1 |
| Walk "abcd" forward through the trie | Follows a-b-c-d, reaching the node marked index 1 (from inserting "dcba" reversed); remaining suffix from this point is empty, trivially a palindrome: pair [0,1] found |
| Walk "dcba" forward | Symmetric: pair [1,0] found |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.index = -1
        self.palin_suffix_indices = []       # indices whose REMAINING prefix (start..i) is a palindrome

def is_pal_range(s, i, j):
    while i < j:
        if s[i] != s[j]:
            return False
        i += 1; j -= 1
    return True

def palindrome_pairs(words):
    root = TrieNode()
    for idx, word in enumerate(words):
        node = root
        for i in range(len(word) - 1, -1, -1):                 # insert REVERSED
            if is_pal_range(word, 0, i):
                node.palin_suffix_indices.append(idx)
            c = word[i]
            node = node.children.setdefault(c, TrieNode())
        node.index = idx
        node.palin_suffix_indices.append(idx)                    # empty remaining prefix is trivially a palindrome

    result = []
    for idx, word in enumerate(words):
        node = root
        broke = False
        for i in range(len(word)):
            if node.index >= 0 and node.index != idx and is_pal_range(word, i, len(word) - 1):
                result.append([idx, node.index])                    # matched an ending word, remainder is palindrome
            c = word[i]
            if c not in node.children:
                broke = True
                break
            node = node.children[c]
        if not broke:
            for j in node.palin_suffix_indices:
                if j != idx:
                    result.append([idx, j])                            # symmetric case via stored indices
    return result
```

**java**

```java
// Conceptually identical to the Python version: build a TrieNode class
// with children, an index field, and a palinSuffixIndices list. Insert
// each word reversed, tagging palindrome-prefix indices along the way.
// Then walk each word forward through the trie, checking remaining
// suffixes for the palindrome property and collecting valid pairs.
```

**cpp**

```cpp
// Conceptually identical to the Python version: build a TrieNode struct
// with children, an index field, and a palinSuffixIndices list. Insert
// each word reversed, tagging palindrome-prefix indices along the way.
// Then walk each word forward through the trie, checking remaining
// suffixes for the palindrome property and collecting valid pairs.
```

### Why This Works

Reversing words during trie construction means that walking a DIFFERENT word forward through the trie retraces exactly the reversed characters of some stored word, character for character; wherever this walk passes a node marking the end of another word, the remaining unconsumed suffix of the current word is exactly the piece that would need to be a palindrome for the concatenation to work out, which is checked directly. The stored palindrome-prefix lists handle the symmetric case where the current word runs out before the stored word does, but the consumed prefix (of the stored, longer reversed word) already forms a palindrome on its own.

> **Time and Space Complexity**
> 
> **Time:** O(total characters times average word length) for construction and querying (palindrome checks cost up to word length each).  
> **Space:** O(total characters) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every ordered pair directly | O(n squared times word length) | O(word length) | Correct, but far too slow for 5000 words. |
| Trie of reversed words with palindrome tagging | O(total characters times avg word length) | O(total characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Palindrome Pairs is one of the more advanced trie applications: reversing words to expose mirror relationships, tagged with palindrome-prefix bookkeeping during construction.

### Common Mistakes

- Forgetting the symmetric case (checking the trie node's stored palindrome-prefix indices after the main walk), missing valid pairs where the current word is shorter than the matched stored word.
- Double-counting a word paired with itself; explicitly excluding i equal to j is required.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An empty string is present in the words list | It pairs with every other palindrome word in the list, in both orders. |
| No two words can ever concatenate into a palindrome | Returns an empty list. |

### Interview Tips

Explicitly stating "reversing exposes the mirror relationship needed for a palindrome concatenation, and a trie finds all matches for one word in a single walk" demonstrates the key insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find all pairs of strings whose concatenation is a palindrome"**, think: a trie of reversed words, tagged with palindrome-prefix information, walked forward per word.

### Interview Follow-up Questions

- How would you solve this using a hash map of reversed words plus a palindrome-prefix precomputation instead of an explicit trie, achieving a similar complexity with a simpler structure?

### Pattern Connections

- Short Encoding of Words and Implement Trie, other reversed-trie techniques.

> **Complexity Summary**
> 
> The pairwise-check approach costs O(n squared times word length); the reversed-trie approach costs roughly O(total characters times average word length), the standard efficient solution for this hard trie problem.

---

## 12. Final Summary

- **Pattern:** a trie built from reversed words, annotated with palindrome-prefix indices, to expose mirror relationships.
- **Core Idea:** words[i] + words[j] is a palindrome exactly when one word's reversal matches a prefix of the other, with the leftover piece itself being a palindrome.
- **Time:** O(n squared times word length) for the brute force, O(total characters times average word length) for the trie approach.
- **Space:** O(word length) for the brute force, O(total characters) for the trie approach.
- **Most Important Observation:** reversing words converts palindrome-concatenation checks into a trie-walkable mirror relationship.
- **Interview Difficulty:** a hard, advanced trie application.
- **One line memory trick:** reverse into a trie, walk forward, check leftover pieces for palindromes.

---

# Practice in the code editor

## Problem

You are given a 0-indexed array of unique strings words.

A palindrome pair is a pair of integers (i, j) such that:
- 0 <= i, j < words.length,
- i != j, and
- words[i] + words[j] (the concatenation of the two strings) is a palindrome.

Return an array of all the palindrome pairs of words. The pair is ordered: (i, j) and (j, i) are different pairs, and each one is included only when its own concatenation is a palindrome. For example, "lls" + "sssll" = "llssssll" is a palindrome, but "sssll" + "lls" = "ssslllls" is not.

You must write an algorithm with O(sum of words[i].length) runtime complexity.

Input format: The first line contains an integer n, the number of words. Each of the next n lines contains one word.

Output format: Print every palindrome pair on its own line as two integers "i j" separated by a space. Print the pairs sorted by i in increasing order, and by j in increasing order when i is equal. If there are no palindrome pairs, print nothing.

## Examples

**Example 1**

```
Input:  words = ["abcd","dcba","lls","s","sssll"]
Output: [[0,1],[1,0],[2,4],[3,2]]
```

The palindromes are "abcddcba" (words[0] + words[1]), "dcbaabcd" (words[1] + words[0]), "llssssll" (words[2] + words[4]) and "slls" (words[3] + words[2]). Sorted by i and then j, the pairs are (0,1), (1,0), (2,4), (3,2).

## Constraints

- `1 <= words.length <= 5000`
- `0 <= words[i].length <= 300`
- `words[i] consists of lowercase English letters`
- `All the strings of words are unique`

## Hints

<details><summary>Hint 1</summary>

Build a trie from every word reversed.

</details>

<details><summary>Hint 2</summary>

Tag each trie node with indices whose consumed prefix is itself a palindrome.

</details>

<details><summary>Hint 3</summary>

Walk each word forward through the trie, checking remaining suffixes for the palindrome property.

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
abcd
dcba
lls
s
sssll
```

Expected output:

```
0 1
1 0
2 4
3 2
```

