# Number of Matching Subsequences

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: hash-table, strings, two-pointers · Category: Hash Tables

> Brute force to optimized: rescanning s per word versus bucketing words by their next needed character.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-matching-subsequences  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-matching-subsequences

## 1. Problem Statement

Given a string **s** and an array of strings **words**, count how many words in the array are subsequences of s.

![](../images/number-of-matching-subsequences/1784886459993-401771558.png)

*Bucket every word by the character it is waiting for; advance them all in one shared pass over s*

| Aspect | Detail |
|---|---|
| Input | s, a string, and words, an array of strings |
| Output | The count of words that are subsequences of s |
| Goal | Count this efficiently, without rescanning s from scratch for every word |
| Constraints | 1 <= s.length <= 50000, 1 <= words.length <= 5000, 1 <= words[i].length <= 50, s and every word consist only of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Many independent "is this a subsequence of s" checks against the same s | Invert the loop order: scan s once, advance all relevant words together |
| Each word only cares about its own next needed character at any moment | Bucket words by their next needed character, using a hash map from character to waiting words |
| words.length up to 5000, s.length up to 50000 | Rescanning s per word is too slow; a single shared scan over s is the target |

---

## 3. Understand the Problem

Given a string **s** and an array of strings **words**, count how many words in the array are subsequences of s.

> **Analogy: Checking Many Shopping Lists Against One Long Aisle at Once**
> 
> Like walking down one long store aisle a single time while simultaneously checking off items from many different shopping lists at once, rather than walking the entire aisle separately for every single list.

![](../images/number-of-matching-subsequences/1784728882595-583313827.png)

*Count how many words can be found, in order, as subsequences of s*

---

## 4. Understand with Examples

### Example: s = "abcde", words = ["a", "bb", "acd", "ace"]

| Word | Is it a subsequence of "abcde" | Why |
|---|---|---|
| "a" | yes | The single character "a" appears in s, satisfying a subsequence of length 1 trivially |
| "bb" | no, only one "b" exists in s | A subsequence needs two separate "b" characters in order, but s contains only one "b" total |
| "acd" | yes | a, c, and d each appear in s in that relative order, even though they are not contiguous |
| "ace" | yes | a, c, and e each appear in s in that relative order, skipping over b and d |

### Example: s = "dsahjpjauf", words = ["ahjpjau", "ja", "ahbwzgqnuk", "tnmlanowax"]

| Step | Result | Why |
|---|---|---|
| "ahjpjau" and "ja" are both found as subsequences | the other two are not | Every character of "ahjpjau" and "ja" appears in s in the correct relative order, while the other two words each contain at least one character missing from s or out of order |
| Answer | 2 | Exactly 2 of the 4 words qualify as subsequences of s |

### Edge case: words = ["a"], s = "a"

The single word matches s exactly, so it counts as a valid subsequence, giving **1**.

---

## 5. How Should We Think?

Before checking each word against s independently, notice that every one of those checks scans the same string s, and doing that scan once per word throws away an obvious opportunity: many words could be advanced together during a single shared pass.

> 💡 **Building the Intuition**
> 
> Observation 1: The standard two-pointer subsequence check for one word only ever cares about one thing at any moment: what is the very next character this word still needs to find?  
>   
> Observation 2: If many words are being checked at once, at any given point in s, several of them might all be waiting for the same next character, meaning a single character of s can potentially advance multiple words simultaneously, not just one.  
>   
> Observation 3: Grouping words by "the character they are currently waiting for", using a hash map from character to a list of waiting words each tracked by its current position, makes this simultaneous advancement mechanical: whenever that character is reached in s, every word currently in its bucket gets to advance by one position at once.  
>   
> Observation 4: After a word advances, it either becomes fully matched, if it just consumed its last character, or moves into a different bucket, for whichever character it needs next, ready to be advanced again whenever that character is later reached in s.  
>   
> Whenever many independent linear scans need to run over the exact same sequence, look for a way to flip the loop order: scan the shared sequence once, and let each item currently "waiting" on the current position advance together, instead of repeating the shared scan once per item.

This turns "scan s once per word" into "scan s exactly once, total", with every word's own progress tracked lazily through hash map buckets instead of through its own dedicated pass.

---

## 6. Brute Force Solution

For every word independently, check whether it is a subsequence of s using the standard two pointer scan, rescanning s from the beginning for every single word.

### Step by step algorithm

- For every word, use two pointers to check whether it appears in s in order.
- Count how many words pass this check.

**python**

```python
def num_matching_subseq(s, words):
    def is_subsequence(word):
        i = 0
        for ch in s:                                             # rescans all of s for every single word
            if i < len(word) and word[i] == ch:
                i += 1
        return i == len(word)

    return sum(1 for word in words if is_subsequence(word))


if __name__ == "__main__":
    print(num_matching_subseq("abcde", ["a", "bb", "acd", "ace"]))
```

**java**

```java
import java.util.*;

public class Main {
    int numMatchingSubseq(String s, String[] words) {
        int count = 0;
        for (String word : words) {
            int i = 0;
            for (char ch : s.toCharArray()) {                          // rescans all of s for every single word
                if (i < word.length() && word.charAt(i) == ch) i++;
            }
            if (i == word.length()) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numMatchingSubseq("abcde", new String[]{"a", "bb", "acd", "ace"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numMatchingSubseq(string s, vector<string>& words) {
    int count = 0;
    for (string& word : words) {
        int i = 0;
        for (char ch : s) {                                           // rescans all of s for every single word
            if (i < (int)word.size() && word[i] == ch) i++;
        }
        if (i == (int)word.size()) count++;
    }
    return count;
}

int main() {
    string s = "abcde";
    vector<string> words = {"a", "bb", "acd", "ace"};
    cout << numMatchingSubseq(s, words) << endl;
    return 0;
}
```

### Why the code is written this way

- is_subsequence scans every character of s unconditionally, even after the word has already been fully matched, since stopping early would need an extra check that saves little for typically short words.
- The bounds check before comparing prevents an out-of-bounds access into word once its pointer has already reached the end.
- The final check confirms every character of word was matched in order, not just some prefix of it, since reaching the end of s without the pointer catching up means the word was never fully found.

---

## 7. Analyze the Brute Force

Every word is correctly checked as a subsequence of s using the standard two pointer scan, so the count is correct.

> **Time and Space Complexity**
> 
> **Time:** O(number of words times length of s), rescanning s completely for every word.  
> **Space:** O(1) extra, not counting the words themselves.

**Limitation:** rescanning s from scratch for every word wastes the opportunity to advance many words together during a single pass over s.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's waste is structural: it repeats the exact same walk through s, once per word, even though most of that walk is identical work between different words, just checking against the same characters over and over. The fix does not speed up any single word's check, a subsequence check is already inherently linear, it instead shares the single walk through s across every word simultaneously. Grouping words by the one piece of information that actually matters at any moment, which character each is currently waiting for, turns the walk through s into a dispatch mechanism: at each character of s, every word waiting for exactly that character gets advanced together, for free, as a side effect of the single shared scan, rather than needing its own dedicated scan.

Group every word by the very next character it still needs to match, using a hash map from character to a list of (word, position) pairs currently waiting on that character. Scan s exactly once, character by character. At each character of s, take every word currently waiting for that exact character, advance its position by one, and either move it into the bucket for whatever character it needs next, or count it as fully matched if its position has reached the end of the word. This lets a single pass over s advance every word simultaneously, instead of one word at a time.

---

## 9. Optimized Solution

Bucket words by the next character each one is waiting for, and advance every waiting word together as s is scanned once.

### Dry run for s = "abcde", words = ["a", "acd"]

| Character of s | Words advanced | Result | Why |
|---|---|---|---|
| a | "a" (waiting for a) and "acd" (waiting for a) both advance | "a" is now fully matched, count it. "acd" now waits for c | Both words happened to be waiting for the same character "a" at this point, so a single character of s advances both of them in one step |
| b | no word is currently waiting for b | nothing advances | Neither remaining word needs a "b" next, so this character of s is simply skipped over for both of them |
| c | "acd" (waiting for c) advances | "acd" now waits for d | "acd" was moved into the "c" bucket after its previous advance, so it is picked up and advanced again here |
| d | "acd" (waiting for d) advances | "acd" is now fully matched, count it | This is the last character "acd" needed, so reaching it here completes the match |

![](../images/number-of-matching-subsequences/1784728884086-235433442.png)

*Optimized: bucket words by their next needed character, advance them all in one pass over s*

**python**

```python
def num_matching_subseq(s, words):
    waiting = {}                                              # character to list of (word, position) waiting for it
    for word in words:
        first_char = word[0]
        waiting.setdefault(first_char, []).append((word, 0))

    count = 0
    for ch in s:
        current_waiters = waiting.get(ch, [])
        waiting[ch] = []                                            # this bucket is being processed, clear it
        for word, pos in current_waiters:
            pos += 1
            if pos == len(word):
                count += 1                                              # this word has been fully matched
            else:
                next_char = word[pos]
                waiting.setdefault(next_char, []).append((word, pos))     # move to the bucket for its next character
    return count


if __name__ == "__main__":
    print(num_matching_subseq("abcde", ["a", "bb", "acd", "ace"]))
```

**java**

```java
import java.util.*;

public class Main {
    int numMatchingSubseq(String s, String[] words) {
        Map<Character, List<int[]>> waiting = new HashMap<>();          // maps char to list of [wordIndex, position]
        for (int w = 0; w < words.length; w++) {
            char firstChar = words[w].charAt(0);
            waiting.computeIfAbsent(firstChar, k -> new ArrayList<>()).add(new int[]{w, 0});
        }
        int count = 0;
        for (char ch : s.toCharArray()) {
            List<int[]> currentWaiters = waiting.getOrDefault(ch, new ArrayList<>());
            waiting.put(ch, new ArrayList<>());                             // this bucket is being processed, clear it
            for (int[] pair : currentWaiters) {
                int w = pair[0], pos = pair[1] + 1;
                if (pos == words[w].length()) {
                    count++;                                                     // this word has been fully matched
                } else {
                    char nextChar = words[w].charAt(pos);
                    waiting.computeIfAbsent(nextChar, k -> new ArrayList<>()).add(new int[]{w, pos});  // move to next bucket
                }
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numMatchingSubseq("abcde", new String[]{"a", "bb", "acd", "ace"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numMatchingSubseq(string s, vector<string>& words) {
    unordered_map<char, vector<pair<int, int>>> waiting;                 // maps char to list of (wordIndex, position)
    for (int w = 0; w < (int)words.size(); w++) {
        waiting[words[w][0]].push_back({w, 0});
    }
    int count = 0;
    for (char ch : s) {
        auto currentWaiters = waiting[ch];
        waiting[ch].clear();                                                // this bucket is being processed, clear it
        for (auto& [w, pos] : currentWaiters) {
            int newPos = pos + 1;
            if (newPos == (int)words[w].size()) {
                count++;                                                        // this word has been fully matched
            } else {
                waiting[words[w][newPos]].push_back({w, newPos});                 // move to the bucket for its next char
            }
        }
    }
    return count;
}

int main() {
    string s = "abcde";
    vector<string> words = {"a", "bb", "acd", "ace"};
    cout << numMatchingSubseq(s, words) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(length of s plus total characters across all words), since every character of every word is examined at most once overall.  
> **Space:** O(total characters across all words), for the waiting buckets.

### Why This Works

Every word is, at any given moment, waiting for exactly one specific character, the next one it still needs; placing it into the bucket for that character means it will automatically be found and advanced the next time that character is encountered while scanning s, with no separate lookup or search needed. Since s is scanned exactly once from start to end, and every word's position only ever moves forward, each word is guaranteed to be advanced through every one of its own characters in the correct order, exactly reproducing what an individual two-pointer scan would have done, just interleaved with every other word's progress instead of run separately.

| Bucket key | Meaning |
|---|---|
| A character c | Every word currently waiting for its next character to be c |
| A word reaching its own final position | Fully matched; counted and removed from further consideration |

### Code walkthrough

- Every word starts in the bucket for its own first character, since before any of s has been scanned, that first character is what every word is waiting for.
- The current character's bucket is read and immediately cleared before processing its contents, so its stored list can be safely reused for whatever new words are later routed there.
- Advancing a word's position by 1 and checking whether it now equals the word's length distinguishes "fully matched" from "needs to move to a new bucket" in a single comparison.
- A word that has not yet finished is re-inserted into the bucket for its new next character, ready to be picked up again whenever that character is later encountered in s.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan s per word) | O(words times length of s) | O(1) extra | Every word independently rescans the entirety of s from the beginning |
| Optimized (bucket by next needed character) | O(length of s plus total word characters) | O(total word characters) | s is scanned exactly once; every character of every word is examined at most once overall, across the whole run |

---

## 11. Key Takeaways

The key insight is inverting the usual "for each word, scan s" loop order into "scan s once, advance all waiting words together", a pattern useful whenever many independent linear scans over the same sequence can be merged into a single shared pass.

### Common mistakes

- Clearing a character's waiting bucket before finishing processing its current contents in a way that loses entries, when a word can never re-enter the very bucket it was just read from in the same step, since its next needed character always differs from the one just matched.
- Forgetting to handle duplicate words in the input, though the bucket approach naturally handles them correctly since each occurrence is tracked as its own independent waiting entry, not deduplicated by value.
- Advancing a word's position without checking whether it has reached the word's full length, which would silently continue tracking an already-fully-matched word as if it still needed more characters.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A word longer than s | Can never be fully matched and simply never gets counted, since it will always still be waiting for some character once s is exhausted |
| An empty words array | Trivially returns a count of 0, since there is nothing to bucket or advance at all |

### Interview tips

- Describe the bucket approach as "flipping the loop order": instead of iterating words in the outer loop and s in the inner loop, s becomes the outer loop and the currently relevant words become the inner one, which is the single sentence that captures the whole optimization.

> **If The Interviewer Says This, Think This**
> 
> "Check many words or patterns against the same shared sequence" points toward flipping the loop order: scan the shared sequence once, and advance every currently-relevant item together, instead of rescanning per item.

### Interview Follow-up Questions

- How would you handle this if s were extremely long and arrived as a live stream, one character at a time? The bucket-based approach adapts directly, since it already processes s character by character; just feed streamed characters in as they arrive instead of iterating a stored string.
- What if words could be added or removed dynamically between queries on the same s? Newly added words would need their own bucket entry inserted at their first character; removed words would need to be found and removed from whichever bucket they currently occupy, requiring a way to locate a word's current bucket directly.
- How would you extend this to count the longest word that is a subsequence, rather than just how many words qualify? Track each word's own length alongside its progress, and update a running maximum whenever a word becomes fully matched, instead of just incrementing a count.

### Pattern Connections

- Same "flip the loop order to share one pass across many items" insight as event-driven simulation techniques and any "many watchers on one shared timeline" style problem.
- Same "bucket by the next required key" philosophy as Word Pattern's bijection maps, though applied here to positions within words rather than to whole values.
- Same underlying two-pointer subsequence check as Is Subsequence, just run for many words simultaneously instead of one at a time.

> **Complexity Summary**
> 
> Brute force: O(words times length of s) time, O(1) extra space.  
> Optimized (bucket by next needed character): O(length of s plus total word characters) time, O(total word characters) space.

---

## 12. Final Summary

- **Pattern:** Bucket words by their next needed character, advancing all waiting words together during a single scan of s
- **Core Idea:** Instead of rescanning s once per word, scan s exactly once and let every word waiting for the current character advance simultaneously, tracked via hash map buckets
- **Time:** O(length of s plus total word characters)
- **Space:** O(total word characters), for the waiting buckets
- **Most Important Observation:** Many independent linear scans over the same sequence can often be merged into a single shared pass by grouping items by what they are each currently waiting for
- **Interview Difficulty:** Hard
- **One-line memory trick:** Flip the loop: scan s once, let waiting words hop forward together

---

# Practice in the code editor

## Problem

Given a string s and an array of strings words, return the number of words[i] that is a subsequence of s.

A subsequence of a string is a new string generated from the original string with some characters (can be none) deleted without changing the relative order of the remaining characters.

- For example, "ace" is a subsequence of "abcde".

Each word is checked on its own, and each entry of words is counted separately: if the same word appears twice in words and is a subsequence of s, it adds 2 to the answer. A word longer than s can never be a subsequence of it, and a word that needs a character more times than s contains it is not a subsequence either.

Input format: The first line contains the string s. The second line contains an integer n, the number of words. The third line contains the n words, separated by single spaces.

Output format: Print a single integer: how many entries of words are subsequences of s.

## Examples

**Example 1**

```
Input:  s = "abcde", words = ["a","bb","acd","ace"]
Output: 3
```

There are three strings in words that are a subsequence of s: "a", "acd", "ace". "bb" is not, because it needs two b's in order and s contains only one.

## Constraints

- `1 <= s.length <= 5 * 10^4`
- `1 <= words.length <= 5000`
- `1 <= words[i].length <= 50`
- `s and words[i] consist of only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Checking each word against s independently, one character at a time, works but re-scans s from scratch for every single word.

</details>

<details><summary>Hint 2</summary>

Instead, think of every word as being 'in progress', waiting for its next needed character. Group all in-progress words by the specific character they are each currently waiting for.

</details>

<details><summary>Hint 3</summary>

Scan s just once, character by character; at each character, advance every word that was waiting for exactly that character (each such word either finishes, if it just needed its last character, or moves to waiting for its next character), then re-group them accordingly for the next character of s.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    int n;
    cin >> n;
    vector<string> words(n);
    for (int i = 0; i < n; i++) cin >> words[i];

    // Write your solution here.
    // Print how many of the words are a subsequence of s.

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
        int n = sc.nextInt();
        String[] words = new String[n];
        for (int i = 0; i < n; i++) words[i] = sc.next();

        // Write your solution here.
        // Print how many of the words are a subsequence of s.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    n = int(input())
    words = input().split()

    # Write your solution here.
    # Print how many of the words are a subsequence of s.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const n = parseInt(data[1]);
const words = data[2].split(/\s+/);

// Write your solution here.
// Print how many of the words are a subsequence of s.

```

## Sample test cases

**Test 1**

Input:

```
abcde
4
a bb acd ace
```

Expected output:

```
3
```

