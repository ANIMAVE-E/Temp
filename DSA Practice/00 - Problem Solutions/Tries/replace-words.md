# Replace Words

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, string · Category: Tries

> Brute force to optimized: checking every root per word versus building a trie once and walking each word to find the shortest matching root.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/replace-words  
Code editor: https://algorithmxlr8.io/solve-dsa/replace-words

## 1. Problem Statement

**Problem Summary:** Given a dictionary of root words and a sentence, replace every word in the sentence that has a root in the dictionary as a prefix with that root. If a word has multiple matching roots, use the SHORTEST one. Words without a matching root remain unchanged.

![](../images/replace-words/1785428509364-568700900.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | dictionary (root words), sentence |
| Output | The sentence with words replaced by their shortest matching root |
| Goal | Find the shortest matching prefix efficiently, using a trie or prefix-checking |
| Constraints | Up to 1000 roots, sentence up to 10^6 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Replace with the shortest matching prefix from a dictionary" | A trie of roots lets each word be checked against all its prefixes in one walk, stopping at the first (shortest) match |
| Many roots, many words to check | Building the trie once and reusing it for every word avoids redundant work |

---

## 3. Understand the Problem

For each word in the sentence, the task is to find the SHORTEST root in the dictionary that is a prefix of that word. Since a shorter match should always win over a longer one when both exist, checking prefixes from shortest to longest (via a trie walk, stopping at the first end-of-root marker) directly gives the answer.

> **Analogy: Autocorrecting Words to Their Shortest Recognized Root Form**
> 
> Picture a spell-checker that recognizes certain short "root" words, and wants to shorten any longer word starting with a recognized root down to that root, always preferring the SHORTEST recognized root if multiple could apply. Walking through the word letter by letter and stopping as soon as a recognized root is completed gives exactly this shortest match.

![](../images/replace-words/1785428511115-865863778.png)

*A trie walk through the word's letters stops at the first end-of-root marker, giving the shortest matching root*

---

## 4. Understand with Examples

### Example: dictionary = ["cat", "bat", "rat"], sentence = "the cattle was rattled by the battery"

Result: "the cat was rat by the bat". "cattle" becomes "cat", "rattled" becomes "rat", "battery" becomes "bat".

---

## 5. How Should We Think?

Before checking every root in the dictionary against every word directly, notice that building a trie of all roots ONCE, then walking each word through it letter by letter, finds the shortest matching root in one pass, stopping as soon as an end-of-root marker is reached.

> 💡 **Building the Intuition**
> 
> Observation 1: Building a trie from all dictionary roots takes O(total characters in dictionary) once, upfront.  
>   
> Observation 2: For each word in the sentence, walking it letter by letter down the trie, stopping the MOMENT an end-of-root marker is encountered, directly gives the shortest matching root (since shorter roots are necessarily encountered before longer ones along the same path).  
>   
> Observation 3: If the walk runs out of trie path before finding an end marker, or the word ends first, no root matches, and the word is left unchanged.  
>   
> Observation 4: This processes each word in O(word length), independent of how many roots exist in the dictionary.

This leads to building a trie of all roots once, then for each word in the sentence, walking it through the trie and replacing it with the root found at the first end-of-root marker encountered (or leaving it unchanged if none is found).

---

## 6. Brute Force Solution

For each word, check every root in the dictionary directly to see if it is a prefix, tracking the shortest matching root found.

**python**

```python
def replace_words_brute(dictionary, sentence):
    def shortest_root(word):
        best = None
        for root in dictionary:                          # check EVERY root, every word
            if word.startswith(root) and (best is None or len(root) < len(best)):
                best = root
        return best if best else word
    return ' '.join(shortest_root(w) for w in sentence.split())
```

**java**

```java
// Conceptually: for each word, check every root in the dictionary
// directly for a prefix match, tracking the shortest one found. Correct,
// but costs O(sentence words * dictionary size * word length).
```

### Why the code is written this way

- Checking every root against every word directly implements the definition, guaranteed correct.
- This costs O(sentence words times dictionary size times word length), unnecessary once a trie shares the dictionary structure across all word checks.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(sentence words times dictionary size times word length).  
> **Space:** O(total dictionary characters).

**Limitation:** a trie built once from the dictionary lets each word be checked in O(word length), independent of dictionary size.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a trie from all dictionary roots once. For each word in the sentence, walk it through the trie letter by letter; the moment an end-of-root marker is reached, that prefix is the shortest matching root, so stop and use it. If the walk exhausts the trie path or the word without finding a marker, the word has no matching root and stays unchanged.

Build the trie once. For each word, walk through the trie, returning the prefix at the first end-of-root marker found, or the original word if none is found.

---

## 9. Optimized Solution

### Dry run for "cattle" against roots "cat", "bat", "rat"

| Step | Trie path | End marker? |
|---|---|---|
| c | c | no |
| ca | c-a | no |
| cat | c-a-t | YES, stop here |
| (never reaches "cattle" fully) | - | - |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False

def replace_words(dictionary, sentence):
    root = TrieNode()
    for word in dictionary:                             # build the trie ONCE
        node = root
        for c in word:
            node = node.children.setdefault(c, TrieNode())
        node.is_end = True

    def shortest_root(word):
        node = root
        for i, c in enumerate(word):
            if c not in node.children:
                return word                                # no matching root
            node = node.children[c]
            if node.is_end:
                return word[:i + 1]                          # shortest match found, stop here
        return word

    return ' '.join(shortest_root(w) for w in sentence.split())
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

public class Main {
    static String replaceWords(List<String> dictionary, String sentence) {
        TrieNode root = new TrieNode();
        for (String word : dictionary) {                        // build the trie ONCE
            TrieNode node = root;
            for (char c : word.toCharArray()) node = node.children.computeIfAbsent(c, k -> new TrieNode());
            node.isEnd = true;
        }
        StringBuilder result = new StringBuilder();
        for (String w : sentence.split(" ")) {
            TrieNode node = root;
            String replacement = w;
            for (int i = 0; i < w.length(); i++) {
                char c = w.charAt(i);
                if (!node.children.containsKey(c)) break;             // no matching root
                node = node.children.get(c);
                if (node.isEnd) { replacement = w.substring(0, i + 1); break; }  // shortest match, stop
            }
            if (result.length() > 0) result.append(' ');
            result.append(replacement);
        }
        return result.toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; bool isEnd = false; };

string replaceWords(vector<string>& dictionary, string sentence) {
    TrieNode* root = new TrieNode();
    for (auto& word : dictionary) {                                 // build the trie ONCE
        TrieNode* node = root;
        for (char c : word) {
            if (!node->children.count(c)) node->children[c] = new TrieNode();
            node = node->children[c];
        }
        node->isEnd = true;
    }
    stringstream ss(sentence);
    string w, result;
    while (ss >> w) {
        TrieNode* node = root;
        string replacement = w;
        for (int i = 0; i < (int)w.size(); i++) {
            if (!node->children.count(w[i])) break;                     // no matching root
            node = node->children[w[i]];
            if (node->isEnd) { replacement = w.substr(0, i + 1); break; }   // shortest match, stop
        }
        if (!result.empty()) result += ' ';
        result += replacement;
    }
    return result;
}
```

### Why This Works

Since the trie shares all roots' prefixes in a single structure, walking a word letter by letter naturally encounters SHORTER roots before longer ones along the same path (a shorter root's end marker is closer to the trie root). Stopping at the very first end marker found therefore correctly identifies the shortest matching root, without needing to compare against every possible root explicitly.

> **Time and Space Complexity**
> 
> **Time:** O(total dictionary characters) to build, O(sentence length) to process, independent of dictionary size per word.  
> **Space:** O(total dictionary characters) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every root per word | O(words times roots times length) | O(total dictionary characters) | Correct, but redundant across words. |
| Trie built once, walked per word | O(dictionary chars + sentence length) | O(total dictionary characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Replace Words is a direct, practical application of a trie: build once from the dictionary, then answer many "shortest matching prefix" queries efficiently, one word at a time.

### Common Mistakes

- Forgetting to stop at the FIRST end marker found, potentially finding a longer (not shortest) matching root instead.
- Rebuilding the trie (or rescanning the dictionary) for every word instead of building it once upfront.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A word with no matching root at all | Left unchanged in the output. |
| A word that IS itself exactly a root | Replaced with itself (the root matches immediately). |

### Interview Tips

Explicitly stating "the trie naturally encounters shorter roots before longer ones on the same path, so stopping at the first end marker gives the shortest match" clarifies the correctness argument clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"replace with the shortest matching prefix from a dictionary"**, think: build a trie once, walk each word, stop at the first end-of-root marker.

### Interview Follow-up Questions

- How would you handle Unicode or case-insensitive matching?

### Pattern Connections

- Longest Word in Dictionary through Deleting and other trie-based prefix-matching problems.

> **Complexity Summary**
> 
> Checking every root per word costs O(words times roots times length); building the trie once and walking each word costs O(dictionary characters + sentence length), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** build a trie once from the dictionary, then walk each word through it to find the shortest matching prefix.
- **Core Idea:** stop at the FIRST end-of-root marker encountered while walking a word; that is the shortest matching root.
- **Time:** O(words times roots times length) for the brute force, O(dictionary chars + sentence length) for the trie approach.
- **Space:** O(total dictionary characters) for both.
- **Most Important Observation:** a trie naturally encounters shorter roots before longer ones along the same path, making "stop at the first match" correct.
- **Interview Difficulty:** a practical, accessible trie application problem.
- **One line memory trick:** build the trie once; stop at the first end-of-root marker while walking each word.

---

# Practice in the code editor

## Problem

In English, we have a concept called root, which can be followed by some other word to form another longer word; let's call this word a derivative. For example, when the root "help" is followed by the word "ful", we can form a derivative "helpful".

Given a dictionary consisting of many roots and a sentence consisting of words separated by spaces, replace all the derivatives in the sentence with the root forming it. If a derivative can be replaced by more than one root, replace it with the root that has the shortest length.

Return the sentence after the replacement.

A word is replaced by a root when the root is a prefix of the word (a word that is exactly equal to a root stays the same). Words that do not start with any root are left unchanged. The words keep their order and are still separated by single spaces. A trie built from the roots lets you find the shortest matching root of each word quickly.

Input format: the first line contains an integer n, the number of roots. Each of the next n lines contains one root. The last line contains the sentence.

Output format: print the sentence after all replacements, with words separated by single spaces.

## Examples

**Example 1**

```
Input:  dictionary = ["cat","bat","rat"], sentence = "the cattle was rattled by the battery"
Output: the cat was rat by the bat
```

"cattle" starts with the root "cat", "rattled" starts with "rat" and "battery" starts with "bat", so they are replaced. "the", "was" and "by" start with no root and stay the same.

## Constraints

- `1 <= dictionary.length <= 1000`
- `1 <= dictionary[i].length <= 100`
- `dictionary[i] consists of only lower-case letters`
- `1 <= sentence.length <= 10^6`
- `sentence consists of only lower-case letters and spaces`
- `The number of words in sentence is in the range [1, 1000]`
- `The length of each word in sentence is in the range [1, 1000]`
- `Every two consecutive words in sentence will be separated by exactly one space`
- `sentence does not have leading or trailing spaces`

## Hints

<details><summary>Hint 1</summary>

Build a trie from all dictionary roots once.

</details>

<details><summary>Hint 2</summary>

Walk each word through the trie letter by letter.

</details>

<details><summary>Hint 3</summary>

Stop at the first end-of-root marker found; that is the shortest match.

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
cat
bat
rat
the cattle was rattled by the battery
```

Expected output:

```
the cat was rat by the bat
```

