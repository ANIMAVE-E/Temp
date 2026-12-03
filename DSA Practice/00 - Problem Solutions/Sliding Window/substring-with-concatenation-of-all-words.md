# Substring with Concatenation of All Words

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rebuilding a word-frequency map per start versus a word-level sliding window with exact frequency matching, run per alignment phase.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/substring-with-concatenation-of-all-words  
Code editor: https://algorithmxlr8.io/solve-dsa/substring-with-concatenation-of-all-words

## 1. Problem Statement

Given a string **s** and an array of strings **words**, all of the same length, return all the starting indices of substrings in s that are a concatenation of every word in words exactly once, in any order, with no extra characters in between.

![](../images/substring-with-concatenation-of-all-words/1785008954310-798265966.png)

*Slide a word-level window; find every starting index where every word is used exactly once*

| Aspect | Detail |
|---|---|
| Input | A string s, and an array words of strings, all having the same fixed length |
| Output | All starting indices in s where a substring is exactly a concatenation of every word in words, each used exactly once, in any order |
| Goal | Find all such indices without checking every possible substring position and re-validating it from scratch |
| Constraints | 1 <= s.length <= 10^4; 1 <= words.length <= 5000; 1 <= words[i].length <= 30; words[i] consists of lowercase English letters; all words[i] have the same length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| All words have the same FIXED length | Treat each word-sized chunk of s as a single "super-character", enabling a word-level sliding window instead of a character-level one |
| Every word must be used EXACTLY once (a multiset match) | Track a frequency map of words in the window, exactly like Permutation in String's character-frequency matching, but one level up |
| A valid match could start at any character offset, not just multiples of word length | Run the word-level sliding window separately for each of the wordLen possible starting offsets |

---

## 3. Understand the Problem

Given a string s and a list of equal-length words, find every starting index in s where the characters starting there form an exact back-to-back concatenation of all the words, each used exactly once, in any order.

> **Analogy: A Word-Search Puzzle With Fixed-Length Tiles**
> 
> Like laying down a strip of fixed-length letter tiles (the words, in any order, used exactly once each) directly against a long ribbon of text, and finding every position along the ribbon where the tiles line up perfectly with no gaps or overlaps and no leftover tiles unused.

![](../images/substring-with-concatenation-of-all-words/1785008956139-185677755.png)

*Different starting offsets can never share word boundaries, so each offset needs its own independent window*

---

## 4. Understand with Examples

### Example: s = "barfoothefoobarman", words = ["foo", "bar"]

| Step | Result | Why |
|---|---|---|
| At index 0: "bar" + "foo" = "barfoo", using both words exactly once | Match at index 0 | The substring "barfoo" starting at index 0 uses both words |
| At index 9: "foo" + "bar" = "foobar", using both words exactly once | Match at index 9 | The substring "foobar" starting at index 9 uses both words, in the other order |
| Answer | [0, 9] | These are the only two starting indices where a valid concatenation occurs |

### Example: s = "wordgoodgoodgoodbestword", words = ["word","good","best","word"]

| Step | Result | Why |
|---|---|---|
| words requires "word" TWICE, but no substring provides two separate, non-overlapping "word" chunks alongside "good","good","best" | No valid concatenation exists | The required multiset of words can never be exactly matched anywhere in s |
| Answer | [] | No starting index produces a valid full concatenation of every required word |

---

## 5. How Should We Think?

Before checking every possible substring position from scratch, notice that every word has the same fixed length, which means whole words, not individual characters, can be treated as the unit the window works over.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every word has the same length, any valid match is a sequence of exactly len(words) word-sized chunks placed back to back, with no gaps.  
>   
> Observation 2: This becomes exactly the "at most/exactly k of each kind" frequency-matching technique from Permutation in String, just applied to whole words instead of individual characters.  
>   
> Observation 3: A valid match's starting index must fall on one of wordLen possible "phases" (offset 0, 1, ..., wordLen-1), since word boundaries can never straddle across different phases. Each phase needs its own completely independent word-level sliding window.  
>   
> Observation 4: Within a single phase, slide a window word-chunk by word-chunk, tracking a frequency map of words currently inside it; when a chunk isn't a needed word at all, the window must reset entirely, since no match can span across it; when a word's count exceeds what's needed, shrink from the left (word-chunk by word-chunk) until it's back in bounds; when exactly len(words) words are held, record the window's start as a match.  
>   
> Recognizing the fixed word length as a reason to operate one level up, on whole words rather than characters, is what turns an apparently expensive multi-string matching problem into a linear, word-level sliding window.

This is Permutation in String's exact-frequency-matching sliding window technique, generalized to whole words and run independently across every possible word-alignment phase.

---

## 6. Brute Force Solution

For every possible starting index, slice out each word-sized chunk directly and check whether the multiset of chunks exactly matches the required words.

### Step by step algorithm

- For every possible starting index (where a full concatenation could still fit), slice out numWords consecutive word-sized chunks.
- Track a frequency map of chunks seen so far at this starting index; abandon immediately if a chunk isn't needed at all, or if any chunk's count exceeds what's required.

**python**

```python
def find_substring(s, words):
    word_len = len(words[0])
    num_words = len(words)
    total_len = word_len * num_words
    n = len(s)
    need = {}
    for w in words:
        need[w] = need.get(w, 0) + 1
    result = []
    for start in range(n - total_len + 1):
        seen = {}
        ok = True
        for i in range(num_words):
            piece = s[start + i * word_len: start + (i + 1) * word_len]      # slice out the i-th word-sized chunk directly
            if piece not in need:
                ok = False
                break
            seen[piece] = seen.get(piece, 0) + 1
            if seen[piece] > need[piece]:
                ok = False
                break
        if ok:
            result.append(start)
    return result


if __name__ == "__main__":
    print(find_substring("barfoothefoobarman", ["foo", "bar"]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> findSubstring(String s, String[] words) {
        int wordLen = words[0].length();
        int numWords = words.length;
        int totalLen = wordLen * numWords;
        int n = s.length();
        Map<String, Integer> need = new HashMap<>();
        for (String w : words) need.merge(w, 1, Integer::sum);
        List<Integer> result = new ArrayList<>();
        for (int start = 0; start + totalLen <= n; start++) {
            Map<String, Integer> seen = new HashMap<>();
            boolean ok = true;
            for (int i = 0; i < numWords; i++) {
                String piece = s.substring(start + i * wordLen, start + (i + 1) * wordLen);   // slice out the i-th word-sized chunk directly
                if (!need.containsKey(piece)) { ok = false; break; }
                seen.merge(piece, 1, Integer::sum);
                if (seen.get(piece) > need.get(piece)) { ok = false; break; }
            }
            if (ok) result.add(start);
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findSubstring("barfoothefoobarman", new String[]{"foo", "bar"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findSubstring(string s, vector<string>& words) {
    int wordLen = (int)words[0].size();
    int numWords = (int)words.size();
    int totalLen = wordLen * numWords;
    int n = (int)s.size();
    unordered_map<string,int> need;
    for (auto& w : words) need[w]++;
    vector<int> result;
    for (int start = 0; start + totalLen <= n; start++) {
        unordered_map<string,int> seen;
        bool ok = true;
        for (int i = 0; i < numWords; i++) {
            string piece = s.substr(start + i * wordLen, wordLen);                          // slice out the i-th word-sized chunk directly
            if (!need.count(piece)) { ok = false; break; }
            if (++seen[piece] > need[piece]) { ok = false; break; }
        }
        if (ok) result.push_back(start);
    }
    return result;
}

int main() {
    string s = "barfoothefoobarman";
    vector<string> words = {"foo", "bar"};
    vector<int> res = findSubstring(s, words);
    for (int x : res) cout << x << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh frequency map is built for every starting index, since each independent check needs its own word-count tracking.
- The inner loop breaks immediately once a chunk is found that isn't needed, or that exceeds its required count, since neither can ever be fixed by continuing.
- Only starting indices where a full concatenation could even fit (start + totalLen <= n) are checked at all.

---

## 7. Analyze the Brute Force

Every possible starting index is checked directly by slicing and validating its word chunks, so every correct match is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * numWords * wordLen) in the worst case, since each of roughly n starting indices slices and checks up to numWords chunks, each of length wordLen.  
> **Space:** O(numWords) for the frequency maps.

**Limitation:** resumming the frequency map from scratch for every starting index ignores that shifting the starting index by one word-length only changes a single leaving and a single entering word chunk, which can be tracked incrementally instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds its word-frequency map from scratch at every starting index. Instead, run one sliding window per possible alignment phase (offset 0 through wordLen - 1). Within each phase, slide the window forward one whole word-chunk at a time, maintaining a running frequency map: add the entering chunk, and if a chunk that isn't needed at all appears, reset the window entirely (since no match can span across a completely foreign chunk); if a needed chunk's count exceeds its requirement, shrink from the left one word-chunk at a time; whenever the window holds exactly numWords words, record its start as a match and shrink by one word-chunk to keep sliding.

For each of the wordLen possible phases, maintain a window over word-chunks (not characters) with a running frequency map. Grow by adding the entering chunk. Reset the window entirely on an unneeded chunk. Shrink from the left, one word-chunk at a time, whenever a chunk's count exceeds its requirement. Record a match whenever the window holds exactly numWords words, then shrink by one to continue sliding.

---

## 9. Optimized Solution

Run a word-level sliding window independently for each possible alignment phase, tracking a running frequency map of word-chunks.

### Dry run for s = "barfoothefoobarman", words = ["foo","bar"] (wordLen=3, numWords=2), phase offset=0

| right (chunk start) | Chunk | Action | left | count |
|---|---|---|---|---|
| 0 | "bar" | Needed; count becomes 1 | 0 | 1 |
| 3 | "foo" | Needed; count becomes 2 -> matches numWords=2, record left=0 as a match, then shrink by 1 chunk | 3 | 1 |
| 6 | "the" | Not a needed word at all; reset the whole window | 9 | 0 |
| 9 | "foo" | Needed; count becomes 1 | 9 | 1 |
| 12 | "bar" | Needed; count becomes 2 -> matches numWords=2, record left=9 as a match, then shrink by 1 chunk | 12 | 1 |
| 15 | "man" | Not a needed word at all; reset the whole window | 18 | 0 |

> **Other phases**
> 
> Phase offset=1 and offset=2 produce no matches at all here, since every 3-character chunk starting at those offsets (e.g. "arf", "oot", "hef", ...) is not one of the needed words. Combining all phases gives the final result [0, 9].

**python**

```python
def find_substring(s, words):
    word_len = len(words[0])
    num_words = len(words)
    n = len(s)
    need = {}
    for w in words:
        need[w] = need.get(w, 0) + 1
    result = []
    for offset in range(word_len):                                          # try every possible word-boundary alignment
        left = offset
        count = 0
        window = {}
        right = offset
        while right + word_len <= n:
            piece = s[right:right + word_len]
            if piece in need:
                window[piece] = window.get(piece, 0) + 1
                count += 1
                while window[piece] > need[piece]:                          # too many of this word, shrink from the left
                    left_piece = s[left:left + word_len]
                    window[left_piece] -= 1
                    left += word_len
                    count -= 1
                if count == num_words:                                      # every word matched exactly, record this start
                    result.append(left)
                    left_piece = s[left:left + word_len]
                    window[left_piece] -= 1
                    left += word_len
                    count -= 1
            else:
                window.clear()                                              # a totally foreign word breaks any alignment through it
                count = 0
                left = right + word_len
            right += word_len
    return result


if __name__ == "__main__":
    print(find_substring("barfoothefoobarman", ["foo", "bar"]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> findSubstring(String s, String[] wordsArr) {
        int wordLen = wordsArr[0].length();
        int numWords = wordsArr.length;
        int n = s.length();
        Map<String, Integer> need = new HashMap<>();
        for (String w : wordsArr) need.merge(w, 1, Integer::sum);
        List<Integer> result = new ArrayList<>();
        for (int offset = 0; offset < wordLen; offset++) {                        // try every possible word-boundary alignment
            int left = offset;
            int count = 0;
            Map<String, Integer> window = new HashMap<>();
            for (int right = offset; right + wordLen <= n; right += wordLen) {
                String piece = s.substring(right, right + wordLen);
                if (need.containsKey(piece)) {
                    window.merge(piece, 1, Integer::sum);
                    count++;
                    while (window.get(piece) > need.get(piece)) {                   // too many of this word, shrink from the left
                        String leftPiece = s.substring(left, left + wordLen);
                        window.merge(leftPiece, -1, Integer::sum);
                        left += wordLen;
                        count--;
                    }
                    if (count == numWords) {                                        // every word matched exactly, record this start
                        result.add(left);
                        String leftPiece = s.substring(left, left + wordLen);
                        window.merge(leftPiece, -1, Integer::sum);
                        left += wordLen;
                        count--;
                    }
                } else {
                    window.clear();                                                  // a totally foreign word breaks any alignment through it
                    count = 0;
                    left = right + wordLen;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findSubstring("barfoothefoobarman", new String[]{"foo", "bar"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findSubstring(string s, vector<string>& wordsArr) {
    int wordLen = (int)wordsArr[0].size();
    int numWords = (int)wordsArr.size();
    int n = (int)s.size();
    unordered_map<string,int> need;
    for (auto& w : wordsArr) need[w]++;
    vector<int> result;
    for (int offset = 0; offset < wordLen; offset++) {                         // try every possible word-boundary alignment
        int left = offset;
        int count = 0;
        unordered_map<string,int> window;
        for (int right = offset; right + wordLen <= n; right += wordLen) {
            string piece = s.substr(right, wordLen);
            if (need.count(piece)) {
                window[piece]++;
                count++;
                while (window[piece] > need[piece]) {                            // too many of this word, shrink from the left
                    string leftPiece = s.substr(left, wordLen);
                    window[leftPiece]--;
                    left += wordLen;
                    count--;
                }
                if (count == numWords) {                                          // every word matched exactly, record this start
                    result.push_back(left);
                    string leftPiece = s.substr(left, wordLen);
                    window[leftPiece]--;
                    left += wordLen;
                    count--;
                }
            } else {
                window.clear();                                                    // a totally foreign word breaks any alignment through it
                count = 0;
                left = right + wordLen;
            }
        }
    }
    return result;
}

int main() {
    string s = "barfoothefoobarman";
    vector<string> words = {"foo", "bar"};
    vector<int> res = findSubstring(s, words);
    for (int x : res) cout << x << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * wordLen) total across all phases combined, since each phase scans roughly n/wordLen chunks in O(wordLen) each (for the substring slice), and there are wordLen phases.  
> **Space:** O(numWords) for the frequency maps.

### Why This Works

Since every word has the same fixed length, any valid concatenation match must align its word boundaries with one of exactly wordLen possible "phases" relative to the start of s; running an independent word-level sliding window per phase, using the same exact-frequency-matching technique as Permutation in String but one level up (on whole words instead of characters), guarantees every valid match is found exactly once, in whichever phase it aligns with.

| Case | What happens |
|---|---|
| Chunk is not one of the needed words at all | No match can span across it; reset the window completely and continue from just after it |
| Chunk is needed, but its count would exceed the requirement | Shrink from the left, one word-chunk at a time, until it's back in bounds |
| Window holds exactly numWords words, matching every requirement exactly | Record the window's start as a match, then shrink by one chunk to keep sliding |

### Code walkthrough

- The outer loop over offset ensures every possible word-boundary alignment is checked, since a match can never span across chunks from two different phases.
- window.clear() on an unneeded chunk is essential, since a completely foreign word chunk invalidates every match candidate that would span across it, not just the ones ending exactly there.
- Recording a match and then shrinking by exactly one word-chunk (rather than resetting entirely) allows overlapping matches within the same phase to still be found.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rebuild frequency map per start) | O(n * numWords * wordLen) | O(numWords) | Each starting index independently rebuilds and validates its own word-frequency map |
| Optimized (word-level sliding window per phase) | O(n * wordLen) | O(numWords) | Each of the wordLen phases slides its window in one linear pass over its own chunks |

---

## 11. Key Takeaways

Recognizing that a fixed word length lets whole words be treated as the sliding window's unit, and that valid matches can only align to one of wordLen phases, generalizes the exact-frequency-matching technique from Permutation in String up to the word level.

### Common mistakes

- Forgetting to run a separate window for every possible phase (offset), which misses valid matches that don't align to a multiple of wordLen from the very start of s.
- Shrinking the window by only part of a word-chunk instead of a full chunk at a time, which breaks the word-alignment invariant.
- Not fully resetting the window (map, count, and left pointer) upon encountering a completely unneeded chunk, which can let stale counts leak into a match that shouldn't be valid.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| words contains duplicate words | The frequency map correctly requires that many copies, and the window logic already handles multiset matching, not just set membership |
| s is exactly as long as the total concatenation length | At most one starting index (0) can ever match |
| No valid concatenation exists anywhere in s | The result is an empty list, which the algorithm naturally produces without any special-casing |

### Interview tips

- Explicitly connect this problem to Permutation in String before coding, framing it as "the same exact-frequency-matching window, but one level up on whole words, across every possible alignment phase", since this framing demonstrates pattern-recognition rather than treating it as an unrelated hard problem.

> **If The Interviewer Says This, Think This**
> 
> "Find substrings that are an exact concatenation of a list of equal-length words, in any order" points toward a word-level sliding window with exact frequency matching, run independently across every possible word-alignment phase.

### Interview Follow-up Questions

- What if the words could have different lengths? The whole word-level windowing technique breaks down, since there's no longer a fixed chunk size to slide by; a substantially different approach (e.g., trie-based matching) would be needed.
- How would you optimize further if words contains many duplicates? Deduplicating words into a frequency map upfront (already done here via `need`) avoids redundant work regardless of how many duplicates exist.
- What's the point of running wordLen separate phases instead of one single character-level window? A single character-level window can't guarantee word-chunk alignment; two windows a single phase apart could otherwise "false match" by combining fragments of two different words.

### Pattern Connections

- A direct generalization of Permutation in String's exact-frequency-matching sliding window, applied to whole words instead of characters, and run across every possible alignment phase.

> **Complexity Summary**
> 
> Brute force: O(n * numWords * wordLen) time, O(numWords) space.  
> Optimized (word-level sliding window per phase): O(n * wordLen) time, O(numWords) space.

---

## 12. Final Summary

- **Pattern:** Word-level variable/fixed-size sliding window with exact frequency matching, run across every possible word-alignment phase
- **Core Idea:** Treat each word-sized chunk as a unit; slide word-chunk by word-chunk, matching the required word multiset exactly, once per alignment phase
- **Time:** O(n * wordLen)
- **Space:** O(numWords)
- **Most Important Observation:** A fixed word length means valid matches can only align to one of wordLen phases, and each phase needs its own independent word-level window
- **Interview Difficulty:** Hard
- **One-line memory trick:** Permutation in String, but on whole words, run once per starting phase

---

# Practice in the code editor

## Problem

You are given a string s and an array of strings words. All the strings of words are of the same length.

A concatenated string is a string that exactly contains all the strings of any permutation of words concatenated.
- For example, if words = ["ab","cd","ef"], then "abcdef", "abefcd", "cdabef", "cdefab", "efabcd", and "efcdab" are all concatenated strings. "acdbef" is not a concatenated string because it is not the concatenation of any permutation of words.

Return the starting indices of all the concatenated substrings in s. Indices are 0-based. If words contains the same string more than once, a concatenated substring must contain it exactly that many times. Matches may overlap.

On LeetCode the indices may be returned in any order. On this site they must be printed in ascending order, and when there is no match the text (none) is printed instead.

Input format: The first line contains the string s. The second line contains m, the number of words. The third line contains the m words separated by spaces.

Output format: Print all starting indices in ascending order on one line, separated by single spaces, or print (none) if there are none.

## Examples

**Example 1**

```
Input:  s = "barfoothefoobarman", words = ["foo","bar"]
Output: [0,9]
```

The substring starting at 0 is "barfoo", the concatenation of ["bar","foo"]. The substring starting at 9 is "foobar", the concatenation of ["foo","bar"].
**Example 2**

```
Input:  s = "wordgoodgoodgoodbestword", words = ["word","good","best","word"]
Output: (none)
```

A match must contain "word" twice plus "good" and "best" once each, a substring of length 16. No such substring exists in s, so (none) is printed.
**Example 3**

```
Input:  s = "barfoofoobarthefoobarman", words = ["bar","foo","the"]
Output: [6,9,12]
```

The substrings starting at 6, 9 and 12 are "foobarthe", "barthefoo" and "thefoobar", each a permutation of the three words.

## Constraints

- `1 <= s.length <= 10^4`
- `1 <= words.length <= 5000`
- `1 <= words[i].length <= 30`
- `s and words[i] consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Since every word has the same fixed length, treat each word-sized chunk of s as a single unit instead of working character by character.

</details>

<details><summary>Hint 2</summary>

A valid match's starting index must align to one of exactly wordLen possible phases; run an independent word-level sliding window for each phase.

</details>

<details><summary>Hint 3</summary>

Within a phase, track a frequency map of word-chunks in the window: reset entirely on an unneeded chunk, shrink on an over-count, and record a match when the window holds every word exactly once.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    int numWords;
    cin >> numWords;
    vector<string> words(numWords);
    for (int i = 0; i < numWords; i++) cin >> words[i];

    // Write your solution here.
    // Print every starting index (space-separated, ascending order) where a
    // substring of s is an exact concatenation of every word in words used
    // exactly once, in any order. If there are none, print "(none)".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        int numWords = sc.nextInt();
        String[] words = new String[numWords];
        for (int i = 0; i < numWords; i++) words[i] = sc.next();

        // Write your solution here.
        // Print every starting index (space-separated, ascending order) where a
        // substring of s is an exact concatenation of every word in words used
        // exactly once, in any order. If there are none, print "(none)".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    num_words = int(input())
    words = input().split()

    # Write your solution here.
    # Print every starting index (space-separated, ascending order) where a
    # substring of s is an exact concatenation of every word in words used
    # exactly once, in any order. If there are none, print "(none)".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const numWords = parseInt(data[1]);
const words = data[2].split(' ');

// Write your solution here.
// Print every starting index (space-separated, ascending order) where a
// substring of s is an exact concatenation of every word in words used
// exactly once, in any order. If there are none, print "(none)".

```

## Sample test cases

**Test 1**

Input:

```
barfoothefoobarman
2
foo bar
```

Expected output:

```
0 9
```
**Test 2**

Input:

```
wordgoodgoodgoodbestword
4
word good best word
```

Expected output:

```
(none)
```
**Test 3**

Input:

```
barfoofoobarthefoobarman
3
bar foo the
```

Expected output:

```
6 9 12
```

