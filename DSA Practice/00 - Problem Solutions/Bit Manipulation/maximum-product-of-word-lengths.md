# Maximum Product of Word Lengths

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: character by character comparison versus 26 bit letter masks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-product-of-word-lengths  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-product-of-word-lengths

## 1. Problem Statement

Given an array of strings, find the maximum possible value of the product of the lengths of two words that do not share any common letters.

![](../images/maximum-product-of-word-lengths/1784884155565-721773647.png)

*A 26-bit letter mask per word turns a character-by-character comparison into a single AND*

| Aspect | Detail |
|---|---|
| Input | words, an array of lowercase strings |
| Output | The maximum product of the lengths of two words that share no letters at all |
| Goal | Find this maximum efficiently, without an expensive character-by-character comparison per pair |
| Constraints | 2 <= words.length <= 1000, 1 <= words[i].length <= 1000, words[i] consists only of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only whether a letter appears matters, not order or count | A 26-bit letter-presence bitmask per word, since the alphabet is small and fixed |
| Need to test "share no letters" for many pairs quickly | A bitwise AND between two masks: a zero result means no shared letters, an O(1) check |
| n up to 1000, word length up to 1000 | Precomputing masks turns an expensive per-pair character comparison into an O(1) check per pair |

---

## 3. Understand the Problem

Given an array of strings, find the maximum possible value of the product of the lengths of two words that do not share any common letters.

> **Analogy: Pairing Two Non Overlapping Ingredient Lists**
> 
> Like pairing up two recipes that use completely different ingredients from each other, and picking the pair whose combined total ingredient count is as large as possible.

![](../images/maximum-product-of-word-lengths/1784727635912-771710265.png)

*Pick two words sharing no letters at all, maximizing the product of their lengths*

---

## 4. Understand with Examples

### Example: words = ["abcw", "baz", "foo", "bar", "xtfn", "abcdef"]

| Step | Result | Why |
|---|---|---|
| "abcw" and "xtfn" share no letters, both length 4 | product is 16 | Every letter in "abcw" (a, b, c, w) is completely absent from "xtfn" (x, t, f, n), so this pair is valid |
| No other valid pair beats this product | the best answer | Every other non-overlapping pair has a shorter combined length, producing a smaller product |
| Answer | 16 | 16 is the maximum product achievable from any non-overlapping pair |

### Example: words = ["a", "ab", "abc", "d", "cd", "bcd", "abcd"]

| Step | Result | Why |
|---|---|---|
| "ab" and "cd" share no letters, lengths 2 and 2 | product is 4 | "ab" only uses a and b, "cd" only uses c and d, with no overlap between the two letter sets |
| Answer | 4 | 4 is the largest product among all non-overlapping pairs in this list |

### Edge case: every word shares at least one letter with every other word

If no valid non overlapping pair exists at all, the answer is **0**.

---

## 5. How Should We Think?

Before comparing characters directly, notice that the actual question, "do these two words share any letter", never cares about a letter's position or how many times it repeats, only whether it appears at all.

> 💡 **Building the Intuition**
> 
> Observation 1: Comparing every character of one word against every character of another correctly detects a shared letter, but it repeats the same yes/no membership question over and over, once per character pair, when the true information needed per word is much smaller.  
>   
> Observation 2: Since the alphabet is fixed at 26 lowercase letters, each word can be summarized completely, for the purpose of "which letters are present", by a single 26-bit number: bit i set means letter i appears somewhere in the word.  
>   
> Observation 3: Two words share no common letter exactly when their two masks have no bit set in the same position, which is precisely what a bitwise AND detects: if mask1 AND mask2 equals 0, no letter is shared.  
>   
> Observation 4: Building each word's mask costs only as much as scanning that word once, and after that, checking any pair for a shared letter drops to a single O(1) integer AND, regardless of how long either word actually is.  
>   
> Whenever a problem only cares about which distinct elements from a small, fixed set are present, not their order or multiplicity, represent each group as a small bitmask and use AND or OR to test overlap in O(1).

This turns the expensive part of the problem, comparing two arbitrarily long words character by character, into a cheap fixed-size integer operation, leaving only the outer loop over pairs as the remaining cost.

---

## 6. Brute Force Solution

Check every pair of words directly, comparing every character of one word against every character of the other to detect any shared letter, and track the largest length product among pairs with no overlap.

### Step by step algorithm

- For every pair of words, compare every character of the first against every character of the second.
- If no character matches at all, they share no letters, so consider their length product as a candidate.
- Keep the largest such product found.

**python**

```python
def max_product(words):
    best = 0
    n = len(words)
    for i in range(n):
        for j in range(i + 1, n):
            shares_letter = False
            for ch1 in words[i]:                                   # compares every character against every other
                for ch2 in words[j]:
                    if ch1 == ch2:
                        shares_letter = True
                        break
                if shares_letter:
                    break
            if not shares_letter:
                best = max(best, len(words[i]) * len(words[j]))
    return best


if __name__ == "__main__":
    print(max_product(["abcw", "baz", "foo", "bar", "xtfn", "abcdef"]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxProduct(String[] words) {
        int best = 0;
        int n = words.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                boolean sharesLetter = false;
                for (char ch1 : words[i].toCharArray()) {                 // compares every character against every other
                    for (char ch2 : words[j].toCharArray()) {
                        if (ch1 == ch2) { sharesLetter = true; break; }
                    }
                    if (sharesLetter) break;
                }
                if (!sharesLetter) {
                    best = Math.max(best, words[i].length() * words[j].length());
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxProduct(new String[]{"abcw", "baz", "foo", "bar", "xtfn", "abcdef"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProduct(vector<string>& words) {
    int best = 0;
    int n = (int)words.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            bool sharesLetter = false;
            for (char ch1 : words[i]) {                                  // compares every character against every other
                for (char ch2 : words[j]) {
                    if (ch1 == ch2) { sharesLetter = true; break; }
                }
                if (sharesLetter) break;
            }
            if (!sharesLetter) {
                best = max(best, (int)words[i].size() * (int)words[j].size());
            }
        }
    }
    return best;
}

int main() {
    vector<string> words = {"abcw", "baz", "foo", "bar", "xtfn", "abcdef"};
    cout << maxProduct(words) << endl;
    return 0;
}
```

### Why the code is written this way

- Both inner character loops break immediately the moment any shared letter is found, avoiding any further unnecessary character comparisons once the pair is already known to be invalid.
- The length product is only computed and compared for pairs that pass the no-shared-letter check, since an overlapping pair can never contribute to the answer no matter how long it is.
- j starts at i + 1, so each unordered pair of words is checked exactly once instead of twice, and a word is never compared against itself.

---

## 7. Analyze the Brute Force

Every pair of words is directly checked for shared letters, so the true maximum length product among non overlapping pairs is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared times L squared), checking every pair with a nested character comparison, where L is the maximum word length.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** comparing every character of one word against every character of another is far more work than necessary, since each word only ever uses letters from a fixed 26 letter alphabet, which can be represented far more compactly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's true cost comes from repeatedly asking the same narrow question, "does this specific character appear in the other word", for every character in one word against every character in the other, for every pair of words. That question only ever has 26 possible distinct answers though, since the alphabet is fixed and small: a word either contains a given letter or it does not. Precomputing, once per word, exactly which of the 26 letters it contains collapses all of that repeated character-level questioning into a single small integer. Comparing two words for shared letters then becomes comparing two integers with a bitwise AND, an operation that takes the same constant time no matter how long the two original words were. The pairwise loop over all words still remains, since there is no way around checking candidate pairs, but the per-pair cost drops from proportional to both words' lengths down to a small constant.

Represent each word as a 26 bit mask, where bit i is set if letter i appears anywhere in that word. Two words share no common letter exactly when their masks AND together to 0, an O(1) check per pair instead of comparing every character combination.

---

## 9. Optimized Solution

Precompute a 26 bit letter mask for every word, then check pairs using a single AND operation.

### Dry run for words = ["abcw", "xtfn"]

| Word | Letters present | Bitmask | Why |
|---|---|---|---|
| "abcw" | a, b, c, w | bits a, b, c, w set | Each letter in the word sets exactly one corresponding bit, regardless of how many times that letter appears |
| "xtfn" | x, t, f, n | bits x, t, f, n set | None of these four letters overlap with a, b, c, or w, so this word's set bits occupy entirely different positions |

| Check | Result | Why |
|---|---|---|
| Mask of "abcw" AND mask of "xtfn" | no overlapping bits at all, result is 0 | A zero AND result means no bit position is set in both masks, which is exactly the definition of sharing no letters |
| No shared letters, so this pair is valid | product 4 times 4 equals 16 | Since the AND check passed, the length product can now be safely considered as a candidate for the maximum |

![](../images/maximum-product-of-word-lengths/1784727638170-21574590.png)

*Optimized: a 26 bit mask per word, ANDed together in O(1) to check for shared letters*

**python**

```python
def max_product(words):
    masks = []
    for word in words:
        mask = 0
        for ch in word:
            mask |= (1 << (ord(ch) - ord('a')))                    # set the bit for this letter
        masks.append(mask)

    best = 0
    n = len(words)
    for i in range(n):
        for j in range(i + 1, n):
            if masks[i] & masks[j] == 0:                              # O(1) check for any shared letter
                best = max(best, len(words[i]) * len(words[j]))
    return best


if __name__ == "__main__":
    print(max_product(["abcw", "baz", "foo", "bar", "xtfn", "abcdef"]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxProduct(String[] words) {
        int n = words.length;
        int[] masks = new int[n];
        for (int i = 0; i < n; i++) {
            int mask = 0;
            for (char ch : words[i].toCharArray()) {
                mask |= (1 << (ch - 'a'));                                    // set the bit for this letter
            }
            masks[i] = mask;
        }
        int best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if ((masks[i] & masks[j]) == 0) {                                // O(1) check for any shared letter
                    best = Math.max(best, words[i].length() * words[j].length());
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxProduct(new String[]{"abcw", "baz", "foo", "bar", "xtfn", "abcdef"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProduct(vector<string>& words) {
    int n = (int)words.size();
    vector<int> masks(n, 0);
    for (int i = 0; i < n; i++) {
        for (char ch : words[i]) {
            masks[i] |= (1 << (ch - 'a'));                                   // set the bit for this letter
        }
    }
    int best = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if ((masks[i] & masks[j]) == 0) {                                   // O(1) check for any shared letter
                best = max(best, (int)words[i].size() * (int)words[j].size());
            }
        }
    }
    return best;
}

int main() {
    vector<string> words = {"abcw", "baz", "foo", "bar", "xtfn", "abcdef"};
    cout << maxProduct(words) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for the pairwise check, plus O(total characters) to build the masks.  
> **Space:** O(n), for the array of masks.

### Why This Works

A bitmask AND is 0 exactly when no bit position is set in both operands, and since each word's bit position i is set precisely when letter i appears in that word, an AND of 0 between two words' masks is mathematically equivalent to those two words sharing no letter in common, not an approximation or heuristic, an exact restatement of the same fact in bitwise form.

| masks[i] & masks[j] | Meaning |
|---|---|
| 0 | The two words share no letter in common; every bit position is set in at most one of the two masks |
| Nonzero | At least one letter appears in both words, since some bit position is set in both masks |

### Code walkthrough

- mask |= (1 << (ord(ch) - ord('a'))) / mask |= (1 << (ch - 'a')) maps each lowercase letter to its own bit position from 0 (for 'a') to 25 (for 'z'), setting that bit regardless of whether the letter has already been seen in this word.
- Every word's mask is computed once, in a separate pass before the pairwise comparison loop begins, so the expensive per-character work happens exactly n times total, not once per pair.
- masks[i] & masks[j] == 0 replaces the entire nested character comparison from the brute force with a single machine-word bitwise operation.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (character-by-character comparison) | O(n squared times L squared) | O(1) | Every pair re-compares full words character by character, L being the maximum word length |
| Optimized (26-bit letter masks) | O(n squared) plus O(total characters) | O(n) | Masks are built once in a single pass; every pairwise check afterward is a constant-time AND |

---

## 11. Key Takeaways

Representing a small, fixed alphabet as a bitmask is a recurring technique whenever a problem only cares about which letters are present, not their order or count, since it collapses an expensive character by character comparison down to a single machine word operation.

### Common mistakes

- Rebuilding a word's letter mask inside the pairwise comparison loop instead of precomputing every word's mask once up front, which reintroduces repeated work the whole optimization was meant to eliminate.
- Confusing "shares no letters" (mask AND equals 0) with some other bitwise condition, like checking for equality or using OR instead of AND, which tests a completely different and incorrect property.
- Assuming a nonzero AND result means every letter is shared, when it actually only takes a single overlapping letter to make the AND nonzero, regardless of how many other letters differ.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Words with repeated letters | The bitmask naturally collapses to a single bit regardless of how many times a letter repeats, since OR-ing the same bit twice has no additional effect |
| No valid non-overlapping pair exists at all | The answer correctly stays 0, since best is only ever updated when a qualifying pair is found |

### Interview tips

- Mention that sorting words by length first and breaking early once a remaining candidate could not possibly beat the current best is a minor additional practical pruning on top of the bitmask check, useful for very large inputs.

> **If The Interviewer Says This, Think This**
> 
> "Two groups or words share no common element" (or the reverse, "share at least one") over a small fixed alphabet or category set signals representing each group as a bitmask and testing overlap with a single AND, instead of comparing elements directly.

### Interview Follow-up Questions

- How would you extend this to find the maximum product among any k mutually non-overlapping words, not just 2? A pairwise AND check no longer suffices directly; this typically needs a search or DP over combinations of masks, since mutual non-overlap among k groups is a stronger condition than any single pairwise check.
- What if the alphabet were much larger, say full Unicode, instead of just 26 lowercase letters? A single machine-word bitmask no longer fits; a bitset spanning multiple words, or falling back to a hash set per word, would be needed instead.
- Could you avoid the O(n squared) pairwise scan entirely? For this specific maximum-product goal, sorting words by length and applying early-termination pruning helps in practice, but no known technique removes the quadratic worst case entirely for arbitrary letter-overlap patterns.

### Pattern Connections

- Same "26-letter alphabet as a bitmask" technique also useful in anagram-adjacent problems and any "which letters appear" style membership check.
- Same "turn an expensive per-pair comparison into an O(1) bitwise check" idea as Maximum XOR of Two Numbers' bit trie, both replacing repeated raw comparisons with a precomputed compact representation.
- Same general "represent a small fixed-size set as an integer bitmask" idea reused broadly in subset-enumeration and bitmask dynamic programming problems.

> **Complexity Summary**
> 
> Brute force: O(n squared times L squared) time, O(1) space.  
> Optimized (26 bit letter masks): O(n squared) time plus O(total characters) preprocessing, O(n) space.

---

## 12. Final Summary

- **Pattern:** 26-bit letter-presence bitmask to test word-pair overlap in O(1)
- **Core Idea:** Represent each word as a bitmask of which letters it contains, then use a bitwise AND to test for any shared letter in constant time
- **Time:** O(n squared) plus O(total characters) to build the masks
- **Space:** O(n), for the array of masks
- **Most Important Observation:** Whenever only the presence of elements from a small, fixed set matters, not their order or count, a bitmask replaces expensive direct comparisons with O(1) bitwise operations
- **Interview Difficulty:** Medium to Hard
- **One-line memory trick:** One word, one bitmask; AND to zero means no shared letters

---

# Practice in the code editor

## Problem

Given a string array words, return the maximum value of length(word[i]) * length(word[j]) where the two words do not share common letters. If no such two words exist, return 0.

The two words must be at different indices i != j. Two words share a common letter when some letter of the alphabet appears in both of them, regardless of position or how many times it appears. For example, "abcw" and "xtfn" share no letter, while "abcw" and "baz" share "a" and "b".

Input format: The first line contains the integer n, the number of words. The second line contains the n words separated by single spaces.

Output format: Print a single integer, the maximum product, or 0 if no valid pair exists.

## Examples

**Example 1**

```
Input:  words = ["abcw","baz","foo","bar","xtfn","abcdef"]
Output: 16
```

The two words can be "abcw" and "xtfn". They share no letter and the product of their lengths is 4 * 4 = 16.
**Example 2**

```
Input:  words = ["a","aa","aaa","aaaa"]
Output: 0
```

No such pair of words: every word contains the letter a.

## Constraints

- `2 <= words.length <= 1000`
- `1 <= words[i].length <= 1000`
- `words[i] consists only of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Checking every pair of words for a shared letter by comparing characters directly works, but repeats the same character-set comparison many times.

</details>

<details><summary>Hint 2</summary>

Since there are only 26 lowercase letters, represent each word's set of letters as a single integer, one bit per letter, built once per word.

</details>

<details><summary>Hint 3</summary>

Two words share no letters exactly when the bitwise AND of their two bitmasks is 0, a single fast operation instead of a full character-by-character comparison.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> words(n);
    for (int i = 0; i < n; i++) cin >> words[i];

    // Write your solution here.
    // Print the maximum value of length(words[i]) * length(words[j]) among
    // all pairs of words that share no common letters, or 0 if none exist.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] words = new String[n];
        for (int i = 0; i < n; i++) words[i] = sc.next();

        // Write your solution here.
        // Print the maximum value of length(words[i]) * length(words[j]) among
        // all pairs of words that share no common letters, or 0 if none exist.
    }
}

```

**python**

```python
def main():
    n = int(input())
    words = input().split()

    # Write your solution here.
    # Print the maximum value of length(words[i]) * length(words[j]) among
    # all pairs of words that share no common letters, or 0 if none exist.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const words = data[1].split(/\s+/);

// Write your solution here.
// Print the maximum value of length(words[i]) * length(words[j]) among
// all pairs of words that share no common letters, or 0 if none exist.

```

## Sample test cases

**Test 1**

Input:

```
6
abcw baz foo bar xtfn abcdef
```

Expected output:

```
16
```
**Test 2**

Input:

```
4
a aa aaa aaaa
```

Expected output:

```
0
```

