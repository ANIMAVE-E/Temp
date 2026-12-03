# Short Encoding of Words

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, string · Category: Tries

> Brute force to optimized: pairwise suffix checks versus suffix removal from a hash set (a reversed-trie equivalent).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/short-encoding-of-words  
Code editor: https://algorithmxlr8.io/solve-dsa/short-encoding-of-words

## 1. Problem Statement

**Problem Summary:** A valid encoding of an array of words is a reference string s and an array of indices such that for each index, the substring of s starting there up to the next hash mark equals the word (the encoding stores each word followed by a hash mark, and shares suffixes). Return the length of the shortest possible reference string s.

![](../images/short-encoding-of-words/1785428926875-64604324.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | words array of distinct strings |
| Output | The minimum length of a valid encoding string |
| Key Insight | A word that is a suffix of another word does not need its own separate entry |
| Constraints | Up to 2000 words, each up to 7 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Shared suffixes reduce the encoding" | Reversing each word turns suffix-sharing into prefix-sharing, a natural trie fit |
| "Only words that are NOT a suffix of any other word need an entry" | A reversed trie: a word survives only if its reversed node has no children (nothing extends it further) |

---

## 3. Understand the Problem

If word A is a suffix of word B (like "me" is a suffix of "time"), then encoding B alone (as "time#") already covers A, since A appears as the tail of B followed by the hash mark. So only words that are NOT a suffix of any other word need their own entry, each contributing its length plus one (for the hash mark).

> **Analogy: Keeping Only the Longest Version of Overlapping Nicknames**
> 
> Picture a list of nicknames where some are just the tail end of others (like "me" being the end of "time"). Keeping only the nicknames that are not merely the ending of some longer one in the list avoids storing redundant shorter entries.

![](../images/short-encoding-of-words/1785428928670-548973819.png)

*A word that is a suffix of another word does not need its own entry in the encoding*

---

## 4. Understand with Examples

### Example: words = ["time", "me", "bell"]

"me" is a suffix of "time", so it is dropped. "time" and "bell" remain, each getting a hash mark: "time#bell#", length 10.

### Example: words = ["t"]

Single word "t" needs its own entry: "t#", length 2.

---

## 5. How Should We Think?

Before checking every word against every other word for the suffix relationship directly, notice that reversing every word turns "is a suffix of" into "is a prefix of", which is exactly what a trie is built to detect efficiently.

> 💡 **Building the Intuition**
> 
> Observation 1: A word needs no entry if some OTHER word ends with it (it is a suffix of that other word).  
>   
> Observation 2: Reversing each word converts the suffix relationship into a prefix relationship: "me" reversed is "em", and "time" reversed is "emit", and "em" is a prefix of "emit".  
>   
> Observation 3: Inserting all reversed words into a trie, a word's reversed form is a proper prefix of another's exactly when its trie node still has children after all insertions.  
>   
> Observation 4: Only reversed words landing on a trie node with NO children (nothing extends past it) represent words that need their own entry; sum their (length plus one) for the answer.

This leads to inserting every reversed word into a trie, then summing (length plus one) only for words whose reversed trie node has no children.

---

## 6. Brute Force Solution

For each word, check directly whether it is a suffix of any other word in the list; if so, it does not need its own entry.

**python**

```python
def minimum_length_encoding_brute(words):
    words = list(set(words))
    total = 0
    for i, w in enumerate(words):
        needed = True
        for j, other in enumerate(words):
            if i != j and other.endswith(w) and len(other) > len(w):    # w is a suffix of a longer word
                needed = False
                break
        if needed:
            total += len(w) + 1
    return total
```

**java**

```java
// Conceptually: for each word, scan every OTHER word directly checking
// String.endsWith to see if the current word is a suffix of a longer one.
// Correct, but O(n^2 times average word length) pairwise comparisons.
```

**cpp**

```cpp
// Conceptually: for each word, scan every OTHER word directly checking
// suffix membership via string comparison. Correct, but O(n^2 times
// average word length) pairwise comparisons.
```

### Why the code is written this way

- Directly checking suffix membership pairwise implements the definition simply.
- This costs O(n squared times average length), wasteful since a reversed trie detects all suffix relationships in one shared structure.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared times average word length) for pairwise suffix checks.  
> **Space:** O(n) for the deduplicated word set.

**Limitation:** a reversed trie converts every pairwise suffix check into shared prefix structure built once, checked via each word's node having children or not.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Insert every word REVERSED into a trie (or equivalently, remove from a hash set of words every proper suffix of another word by checking word.slice(i) for i from 1 to end). A word contributes to the answer only if it is not a proper suffix of any other word in the set, meaning nothing "extends past" it. Sum (length plus one) over exactly those survivors.

Remove from the word set every proper suffix of every word (equivalent to checking reversed-trie children), then sum (length plus one) over the words that remain.

---

## 9. Optimized Solution

### Dry run

| Word | Its proper suffixes removed from the set |
|---|---|
| time | ime, me, e |
| me | (already removed as a suffix of time) |
| bell | ell, ll, l |

Remaining in the set: time, bell, each contributing length plus one: 5 + 5 = 10.

**python**

```python
def minimum_length_encoding(words):
    word_set = set(words)
    for w in words:
        for i in range(1, len(w)):
            word_set.discard(w[i:])                        # remove every proper suffix
    return sum(len(w) + 1 for w in word_set)                # survivors contribute length+1 each
```

**java**

```java
import java.util.*;

public class Main {
    static int minimumLengthEncoding(String[] words) {
        Set<String> wordSet = new HashSet<>(Arrays.asList(words));
        for (String w : words) {
            for (int i = 1; i < w.length(); i++) wordSet.remove(w.substring(i));  // remove every proper suffix
        }
        int total = 0;
        for (String w : wordSet) total += w.length() + 1;          // survivors contribute length+1 each
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minimumLengthEncoding(vector<string>& words) {
    unordered_set<string> wordSet(words.begin(), words.end());
    for (auto& w : words) {
        for (int i = 1; i < (int)w.size(); i++) wordSet.erase(w.substr(i));     // remove every proper suffix
    }
    int total = 0;
    for (auto& w : wordSet) total += w.size() + 1;              // survivors contribute length+1 each
    return total;
}
```

### Why This Works

Removing every proper suffix of every word from the set leaves exactly the words that are not a suffix of any other word (equivalently, the words whose reversed form has no trie children), each of which must contribute its own hash-mark-terminated entry to the reference string, giving the minimum total length.

> **Time and Space Complexity**
> 
> **Time:** O(total characters squared) worst case for substring extraction and hashing (or O(total characters) with a true reversed trie).  
> **Space:** O(total characters) for the set or trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Pairwise suffix check | O(n squared times avg length) | O(n) | Correct, but redundant comparisons. |
| Suffix removal via hash set / reversed trie | O(total characters), roughly | O(total characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Short Encoding of Words is a classic reversed-trie (or suffix-removal) technique: converting a suffix relationship into a prefix relationship makes it trie-friendly.

### Common Mistakes

- Checking suffixes without first deduplicating the word list, causing a word to spuriously remove itself.
- Forgetting the plus one for the hash mark when summing surviving word lengths.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All words are suffixes of one single longest word | Only that one longest word contributes to the encoding. |
| No word is a suffix of any other | Every word contributes its own length plus one. |

### Interview Tips

Explicitly stating "reversing the words turns this suffix problem into a prefix problem, which a trie naturally solves" demonstrates the key transformation insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"share suffixes to minimize a combined representation"**, think: reverse the strings and use a trie (or suffix removal via a hash set) to find prefix relationships.

### Interview Follow-up Questions

- How would you reconstruct the actual encoding string and index array, not just its length?

### Pattern Connections

- Replace Words and Longest Word in Dictionary, other trie-based dictionary problems.

> **Complexity Summary**
> 
> The pairwise suffix check approach costs O(n squared times average length); the suffix-removal (reversed trie) approach costs roughly O(total characters), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** reverse suffix relationships into prefix relationships via a trie (or equivalent suffix removal from a hash set).
- **Core Idea:** a word needs no entry if it is a proper suffix of another word in the list.
- **Time:** O(n squared times average length) for the brute force, roughly O(total characters) for the optimized approach.
- **Space:** O(total characters) for both.
- **Most Important Observation:** reversing words turns this into a familiar prefix-sharing problem.
- **Interview Difficulty:** a clean medium-level trie/suffix problem.
- **One line memory trick:** reverse it, then it is just prefixes.

---

# Practice in the code editor

## Problem

A valid encoding of an array of words is any reference string s and array of indices indices such that:
- words.length == indices.length
- The reference string s ends with the '#' character.
- For each index indices[i], the substring of s starting from indices[i] and up to (but not including) the next '#' character is equal to words[i].

Given an array of words, return the length of the shortest reference string s possible of any valid encoding of words.

Words can share space in s. If a word is a suffix of another word (for example "me" is a suffix of "time"), it can point into the entry of the longer word and needs no entry of its own. Every word that is not a suffix of some other word needs its own entry, which costs its length plus 1 for the terminating '#'. A word that appears more than once only needs to be stored once. The answer is therefore the sum of (length + 1) over the distinct words that are not a proper suffix of any other word.

Input format: The first line contains an integer n, the number of words. Each of the next n lines contains one word.

Output format: Print a single integer, the length of the shortest reference string.

## Examples

**Example 1**

```
Input:  words = ["time", "me", "bell"]
Output: 10
```

A valid encoding is s = "time#bell#" with indices = [0, 2, 5]. The substring from index 0 to the next '#' is "time", from index 2 it is "me" and from index 5 it is "bell". "me" is a suffix of "time" so it shares that entry, and the total length is 5 + 5 = 10.
**Example 2**

```
Input:  words = ["t"]
Output: 2
```

The only valid encoding is s = "t#" with indices = [0], of length 2.

## Constraints

- `1 <= words.length <= 2000`
- `1 <= words[i].length <= 7`
- `words[i] consists of only lowercase letters`

## Hints

<details><summary>Hint 1</summary>

A word needs no entry if it is a proper suffix of another word.

</details>

<details><summary>Hint 2</summary>

Remove every proper suffix of every word from a hash set of words.

</details>

<details><summary>Hint 3</summary>

Sum (length plus one) over the words that remain.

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
time
me
bell
```

Expected output:

```
10
```

