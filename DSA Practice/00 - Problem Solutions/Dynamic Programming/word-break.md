# Word Break

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic programming, strings · Category: Dynamic Programming

> Brute force to optimized: trying every split recursively versus a prefix DP that marks which prefixes can be built from dictionary words.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/word-break  
Code editor: https://algorithmxlr8.io/solve-dsa/word-break

## 1. Problem Statement

**Problem Summary:** Given a string s and a dictionary of words, decide whether s can be split into a sequence of one or more dictionary words. A word may be used any number of times.

| Aspect | Detail |
|---|---|
| Input | A string s and a list of dictionary words |
| Output | true if s can be segmented completely into dictionary words, otherwise false |
| Key Insight | A prefix of s can be built exactly when some shorter buildable prefix is followed by a dictionary word, so build the answer prefix by prefix |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Can the whole string be split into pieces from a list" | Prefix dynamic programming over positions in the string |
| The same smaller prefix gets checked again and again by different split choices | Overlapping subproblems, so memoise or tabulate |
| Words can be reused any number of times | Unbounded choice at every position, like coin change on strings |

---

## 3. Understand the Problem

We walk from left to right. At every position we ask one question: can the part of the string before this position be written as dictionary words? The empty prefix is always fine. A longer prefix works if it ends with a dictionary word and the part before that word also works. Once we know the answer for every prefix, the answer for the whole string is just the answer for the longest prefix.

> **Analogy: Laying Floor Tiles**
> 
> Imagine covering a long hallway with tiles of fixed lengths from a catalogue. You can only stand on a spot if the floor up to that spot is fully covered. From every spot you can stand on, try placing each tile. If you can eventually stand at the very end of the hallway, the floor can be covered.

---

## 4. Understand with Examples

### Example: s = "leetcode", wordDict = ["leet", "code"]

true. The prefix "leet" is a word, and from there "code" is a word that reaches the end.

### Example: s = "applepenapple", wordDict = ["apple", "pen"]

true. Split as "apple" + "pen" + "apple". The word "apple" is reused.

### Example: s = "catsandog", wordDict = ["cats", "dog", "sand", "and", "cat"]

false. "cats" + "and" and "cat" + "sand" both leave "og", which is not a word, and no other split works.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Whether the rest of the string can be split depends only on WHERE we are, not on which words we used to get there.  
>   
> Observation 2: So many different split sequences lead to the same position and repeat the same work.  
>   
> Observation 3: If dp[i] means the first i characters can be split, then dp[i] is true when some j < i has dp[j] true and s[j..i) is a dictionary word.

This turns an exponential search over split sequences into a simple table over n + 1 positions.

---

## 6. Brute Force Solution

Recursively try every dictionary word that matches at the current start position, and recurse on what remains. Return true as soon as one path reaches the end of the string.

**python**

```python
def word_break(s, word_dict):
    words = set(word_dict)

    def can(start):
        if start == len(s):
            return True
        for end in range(start + 1, len(s) + 1):
            if s[start:end] in words and can(end):
                return True
        return False

    return can(0)
```

**java**

```java
import java.util.*;

class Solution {
    private Set<String> words;
    private String s;

    public boolean wordBreak(String s, List<String> wordDict) {
        this.s = s;
        this.words = new HashSet<>(wordDict);
        return can(0);
    }

    private boolean can(int start) {
        if (start == s.length()) return true;
        for (int end = start + 1; end <= s.length(); end++) {
            if (words.contains(s.substring(start, end)) && can(end)) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    unordered_set<string> words;
    string s;
    bool can(int start) {
        if (start == (int)s.size()) return true;
        for (int end = start + 1; end <= (int)s.size(); end++) {
            if (words.count(s.substr(start, end - start)) && can(end)) return true;
        }
        return false;
    }
public:
    bool wordBreak(string str, vector<string>& wordDict) {
        s = str;
        words = unordered_set<string>(wordDict.begin(), wordDict.end());
        return can(0);
    }
};
```

### Why the code is written this way

- Putting the words in a set makes each "is this a word" check fast.
- Every start position tries every possible end, which is exactly the list of split choices.
- Without remembering results, the same start position is solved many times, for example on inputs like "aaaa...ab".

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n) in the worst case, because every position can either be a cut or not.  
> **Space:** O(n) for the recursion depth.

**Limitation:** the same suffix is re-checked from many different paths. Remembering the answer for each start position removes all of that repeated work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Notice that can(start) only depends on start. Store it. Even simpler, build it bottom-up: dp[0] = true for the empty prefix. For each i from 1 to n, look at every j < i. If dp[j] is true and s[j..i) is a word, set dp[i] = true and stop looking. To skip useless checks, only try lengths up to the longest dictionary word.

A one-dimensional boolean DP over prefixes answers the question in polynomial time.

---

## 9. Optimized Solution

### Dry run for s = "leetcode", wordDict = ["leet", "code"]

| i (prefix length) | Prefix | Reason | dp[i] |
|---|---|---|---|
| 0 | "" | Empty prefix | true |
| 1 to 3 | "l", "le", "lee" | No dictionary word ends here | false |
| 4 | "leet" | dp[0] is true and "leet" is a word | true |
| 5 to 7 | "leetc" ... "leetcod" | No valid word ends here | false |
| 8 | "leetcode" | dp[4] is true and "code" is a word | true |

**python**

```python
def word_break(s, word_dict):
    words = set(word_dict)
    longest = max(map(len, words))
    dp = [False] * (len(s) + 1)
    dp[0] = True
    for i in range(1, len(s) + 1):
        for j in range(max(0, i - longest), i):
            if dp[j] and s[j:i] in words:
                dp[i] = True
                break
    return dp[len(s)]
```

**java**

```java
import java.util.*;

class Solution {
    public boolean wordBreak(String s, List<String> wordDict) {
        Set<String> words = new HashSet<>(wordDict);
        int longest = 0;
        for (String w : wordDict) longest = Math.max(longest, w.length());
        boolean[] dp = new boolean[s.length() + 1];
        dp[0] = true;
        for (int i = 1; i <= s.length(); i++) {
            for (int j = Math.max(0, i - longest); j < i; j++) {
                if (dp[j] && words.contains(s.substring(j, i))) {
                    dp[i] = true;
                    break;
                }
            }
        }
        return dp[s.length()];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool wordBreak(string s, vector<string>& wordDict) {
        unordered_set<string> words(wordDict.begin(), wordDict.end());
        int longest = 0;
        for (auto& w : wordDict) longest = max(longest, (int)w.size());
        int n = s.size();
        vector<bool> dp(n + 1, false);
        dp[0] = true;
        for (int i = 1; i <= n; i++) {
            for (int j = max(0, i - longest); j < i; j++) {
                if (dp[j] && words.count(s.substr(j, i - j))) {
                    dp[i] = true;
                    break;
                }
            }
        }
        return dp[n];
    }
};
```

### Why This Works

dp[i] is true exactly when the first i characters can be split. The empty prefix is trivially splittable. A non-empty prefix can be split only if its LAST word starts at some j where the prefix before j can already be split, and the loop checks every such j. So by the time we reach i = n, dp[n] is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n * L) substring checks, where L is the length of the longest word (each check costs O(L), giving O(n * L^2) character work).  
> **Space:** O(n) for the dp array plus O(total dictionary size) for the set.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion over every split | O(2^n) | O(n) | Explain it first, then point out the repeated work. |
| Recursion with memo on start index | O(n * L^2) | O(n) | Good, same idea top-down. |
| Bottom-up prefix DP | O(n * L^2) | O(n) | Recommended: simple, iterative, no recursion limits. |

---

## 11. Key Takeaways

Word Break is the classic "can a prefix be built" DP. The state is a position in the string, the transition tries every dictionary word that could end there, and the answer is the state at the end.

### Common Mistakes

- Forgetting dp[0] = true, which makes every answer false.
- Trying every j from 0 instead of limiting to the longest word, which is slower on long strings.
- Using a list instead of a set for the dictionary, making each lookup O(dictionary size).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The whole string is one dictionary word | true, from dp[0] with one word. |
| A word is a prefix of another ("cat" and "cats") | Both choices are tried; the DP keeps whichever leads further. |
| No dictionary word appears in s at all | false, every dp[i] for i > 0 stays false. |

### Interview Tips

Say the recurrence out loud before coding: dp[i] is true if some earlier dp[j] is true and s[j..i) is a word. Interviewers want to hear the state and the transition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return all possible sentences"**, think: this becomes Word Break II. Use the same prefix reachability to prune, then backtrack with memoisation to build the sentences.

### Interview Follow-up Questions

- How would you return every valid segmentation (Word Break II)?
- How would a Trie of the dictionary speed up the inner loop?
- What changes if each word can be used at most once?

### Pattern Connections

- Coin Change (unbounded choices at each step).
- Decode Ways (count the ways to split a string instead of checking if one exists).
- Concatenated Words (run Word Break for each word against the others).

> **Complexity Summary**
> 
> Plain recursion is exponential; memoised recursion and the bottom-up prefix DP both run in O(n * L^2) time with O(n) extra space.

---

## 12. Final Summary

- **Pattern:** prefix DP on a string.
- **State:** dp[i] = the first i characters can be split into words.
- **Transition:** dp[i] = OR over j of (dp[j] and s[j..i) is a word).
- **Time:** O(n * L^2) with the longest-word limit; **Space:** O(n).

---

# Practice in the code editor

## Problem

Given a string s and a dictionary of strings wordDict, return true if s can be segmented into a space-separated sequence of one or more dictionary words.

Note that the same word in the dictionary may be reused multiple times in the segmentation.

The segmentation must use the whole of s: every character belongs to exactly one word, the words appear in the same order as in s, and each of them must be a word of wordDict.

Input format: the first line contains the string s. The second line contains the integer n, the number of dictionary words. The third line contains the n words of wordDict separated by single spaces.

Output format: print true if s can be segmented, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "leetcode", wordDict = ["leet","code"]
Output: true
```

Return true because "leetcode" can be segmented as "leet code".
**Example 2**

```
Input:  s = "applepenapple", wordDict = ["apple","pen"]
Output: true
```

Return true because "applepenapple" can be segmented as "apple pen apple". Note that you are allowed to reuse a dictionary word.
**Example 3**

```
Input:  s = "catsandog", wordDict = ["cats","dog","sand","and","cat"]
Output: false
```

Both "cats" and "cat sand" can start the segmentation, but the remaining "og" can never be formed from dictionary words.

## Constraints

- `1 <= s.length <= 300`
- `1 <= wordDict.length <= 1000`
- `1 <= wordDict[i].length <= 20`
- `s and wordDict[i] consist of only lowercase English letters`
- `All the strings of wordDict are unique`

## Hints

<details><summary>Hint 1</summary>

dp[i] means the first i characters can be split.

</details>

<details><summary>Hint 2</summary>

dp[i] is true if some dp[j] is true and s[j..i) is a word.

</details>

<details><summary>Hint 3</summary>

dp[0] is true for the empty prefix.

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
leetcode
2
leet code
```

Expected output:

```
true
```

