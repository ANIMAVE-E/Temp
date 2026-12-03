# String Matching in an Array

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings · Category: Strings

> Brute force to optimized: checking every pair of words versus sorting by length to skip impossible comparisons.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/string-matching-in-an-array  
Code editor: https://algorithmxlr8.io/solve-dsa/string-matching-in-an-array

## 1. Problem Statement

**Problem Summary:** Given an array of strings words, return every string in it that is a substring of some other string in the same array.

![](../images/string-matching-in-an-array/1784802167034-593263500.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return every word in words that appears as a substring of some other word in the same array. |
| Input | words, an array of k strings, no duplicates unless the problem states otherwise. |
| Output | A list of every word that is a substring of some other word, in any order. |
| Constraints | 1 <= words.length <= 100, all strings consist of lowercase English letters, distinct words are guaranteed. |
| Requirements | A word only qualifies if it is found inside a genuinely different other word, never itself. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort by length first, then only compare each word against strictly longer ones, pruning away comparisons that could never succeed. |
| Difficulty | Intermediate |
| Tags | Strings |
| Interview Focus | Recognizing that a word can only ever be a substring of a strictly longer word, which rules out a large fraction of possible pairwise comparisons immediately. |

---

## 3. Understand the Problem

Given an array of strings **words**, return every string in it that is a substring of some other string in the same array.

> **Analogy: Finding Nicknames Hidden Inside Full Names**
> 
> Like scanning a list of names for any shorter entry that turns out to be hidden somewhere inside a longer entry on the very same list, the way "as" hides inside "mass".

![](../images/string-matching-in-an-array/1784708876235-158686403.png)

*Report every word that appears somewhere inside a different, longer word in the array*

---

## 4. Understand with Examples

### Example: words = ["mass", "as", "hero", "superhero"]

| Step | Result | Why |
|---|---|---|
| "as" is found inside "mass" | "as" qualifies | "mass" contains the exact letters a, s consecutively |
| "hero" is found inside "superhero" | "hero" qualifies | "superhero" contains the exact letters h, e, r, o consecutively |
| Answer | ["as", "hero"] | these are the only two words hidden inside some other word in the array |

### Example: words = ["leetcode", "et", "code"]

| Step | Result | Why |
|---|---|---|
| "et" is found inside "leetcode" | "et" qualifies | "leetcode" contains the letters e, t consecutively |
| "code" is found inside "leetcode" | "code" qualifies | "leetcode" contains the letters c, o, d, e consecutively |
| Answer | ["et", "code"] | both shorter words are hidden inside the one longer word |

### Edge case: words = ["blue", "green", "bu"]

None of these three words is hidden inside any of the others, so the answer is an **empty list**.

---

## 5. How Should We Think?

It helps to ask which pairwise comparisons are guaranteed to fail before a single character is even checked.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force compares every word against every other word in both directions, but a word can never be a substring of another word that is the same length or shorter, so a large share of these comparisons are doomed from the start.  
>   
> Observation 2: Three Sum already showed that sorting by a simple, cheap to compute property before doing the more expensive per-pair work eliminates a whole class of guaranteed failures up front.  
>   
> Observation 3: Here that cheap property is simply string length; sorting all words by length once means every word only ever needs to be checked against words later in that order, which are guaranteed to be at least as long, cutting out every comparison against a word too short to ever contain it.  
>   
> Observation 4: Tracing words equal to ["mass", "as", "hero", "superhero"] confirms it, once sorted by length, "as" is found inside "mass", "hero" is found inside "superhero", "mass" is checked against "superhero" but does not match, and "superhero" itself has nothing longer left to compare against at all, giving the correct final answer, ["as", "hero"], with far fewer wasted comparisons.

Recognizing that sorting by length first removes every comparison that could never succeed is what turns an all pairs, both directions search into a much smaller, one directional set of comparisons.

---

## 6. Brute Force Solution

Compare every string against every other string in the array directly, checking whether one is a substring of the other.

### Step by step algorithm

- For every string in the array, compare it against every other string.
- If it is found as a substring of any other string, record it as a match.

**python**

```python
def string_matching(words):
    result = []
    for i in range(len(words)):
        for j in range(len(words)):                             # compare against every other word
            if i != j and words[i] in words[j]:
                result.append(words[i])
                break
    return result


if __name__ == "__main__":
    words = ["mass", "as", "hero", "superhero"]
    print(string_matching(words))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> stringMatching(String[] words) {
        List<String> result = new ArrayList<>();
        for (int i = 0; i < words.length; i++) {
            for (int j = 0; j < words.length; j++) {                    // compare against every other word
                if (i != j && words[j].contains(words[i])) {
                    result.add(words[i]);
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        String[] words = {"mass", "as", "hero", "superhero"};
        Main solution = new Main();
        System.out.println(solution.stringMatching(words));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> stringMatching(vector<string>& words) {
    vector<string> result;
    for (int i = 0; i < (int)words.size(); i++) {
        for (int j = 0; j < (int)words.size(); j++) {                 // compare against every other word
            if (i != j && words[j].find(words[i]) != string::npos) {
                result.push_back(words[i]);
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<string> words = {"mass", "as", "hero", "superhero"};
    vector<string> result = stringMatching(words);
    for (auto& w : result) cout << w << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every ordered pair of distinct indices is checked, so no possible substring relationship between two different words is ever missed.
- The inner loop breaks immediately once a match is found for the current word, avoiding duplicate entries for the same qualifying word.
- This checks both directions independently for every pair, since a substring relationship is not symmetric, one word containing the other does not imply the reverse.

---

## 7. Analyze the Brute Force

Every pair of words is directly checked, so every genuine substring relationship in the array is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(k squared times L squared) in the worst case, comparing every pair of the k words, each substring check costing up to O(L squared) with a naive comparison, where L is the maximum word length.  
> **Space:** O(k), for the result list.

**Limitation:** a shorter word can never be a substring of a word that is the same length or shorter, so many of these pairwise checks are guaranteed to fail before any character is even compared, and are worth skipping entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it spends real comparison time on pairs that are mathematically guaranteed to fail, any pair where the "container" word is not strictly longer than the candidate.  
>   
> What sorting by length fixes directly: once every word is ordered from shortest to longest, each word only ever needs to be checked against the words that come after it, which are guaranteed to be at least as long.  
>   
> What is still needed on top of that: within those remaining, viable comparisons, an actual substring check is still required, since being longer does not guarantee containment.  
>   
> The core idea: sort once by length, then only compare each word against strictly longer ones, cutting out every comparison that length alone already rules out.

Since a word can only ever be a substring of a strictly longer word, first sort all the words by length. Then, for each word, only check it against words that come later in this sorted order, which are guaranteed to be at least as long, cutting out every comparison against words that could never possibly contain it.

---

## 9. Optimized Solution

Sort by length first, then only compare each word against strictly longer (or equal length, then skip identical duplicates) words.

### Dry run for words = ["mass", "as", "hero", "superhero"]

| Step | Result |
|---|---|
| Sort by length (stable, so ties keep their original relative order) | "as" (2), "mass" (4), "hero" (4), "superhero" (9) |
| Check "as" against later words: "mass", "hero", "superhero" | found inside "mass", qualifies |
| Check "mass" against later words: "hero", "superhero" | not found inside either, does not qualify |
| Check "hero" against the later word: "superhero" | found inside "superhero", qualifies |
| "superhero" has no strictly longer word left to compare against at all | does not qualify |

![](../images/string-matching-in-an-array/1784708877737-731830938.png)

*Optimized: sort by length first, only checking each word against strictly longer ones*

**python**

```python
def string_matching(words):
    sorted_words = sorted(words, key=len)                    # shortest words first
    result = []
    for i in range(len(sorted_words)):
        for j in range(i + 1, len(sorted_words)):                # only compare against strictly longer words
            if sorted_words[i] in sorted_words[j]:
                result.append(sorted_words[i])
                break
    return result


if __name__ == "__main__":
    words = ["mass", "as", "hero", "superhero"]
    print(string_matching(words))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> stringMatching(String[] words) {
        String[] sortedWords = words.clone();
        Arrays.sort(sortedWords, Comparator.comparingInt(String::length));   // shortest words first
        List<String> result = new ArrayList<>();
        for (int i = 0; i < sortedWords.length; i++) {
            for (int j = i + 1; j < sortedWords.length; j++) {              // only compare against strictly longer words
                if (sortedWords[j].contains(sortedWords[i])) {
                    result.add(sortedWords[i]);
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        String[] words = {"mass", "as", "hero", "superhero"};
        Main solution = new Main();
        System.out.println(solution.stringMatching(words));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> stringMatching(vector<string>& words) {
    vector<string> sortedWords = words;
    stable_sort(sortedWords.begin(), sortedWords.end(), [](const string& a, const string& b) {
        return a.size() < b.size();                                       // shortest words first
    });
    vector<string> result;
    for (int i = 0; i < (int)sortedWords.size(); i++) {
        for (int j = i + 1; j < (int)sortedWords.size(); j++) {              // only compare against strictly longer
            if (sortedWords[j].find(sortedWords[i]) != string::npos) {
                result.push_back(sortedWords[i]);
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<string> words = {"mass", "as", "hero", "superhero"};
    vector<string> result = stringMatching(words);
    for (auto& w : result) cout << w << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because sorting by length guarantees that every word appearing later in the order is at least as long as the current one, so restricting comparisons to only those later words never skips a genuine substring relationship, it only ever skips comparisons that were mathematically impossible to succeed in the first place.

| Case | What Happens | Result |
|---|---|---|
| A word is found inside some strictly longer word that comes after it in the sorted order | It is recorded as a match and the inner loop stops early | Every genuine substring relationship is still correctly detected |
| A word is not found inside any of the strictly longer words after it | It is correctly left out of the result | No comparison against a shorter or equal length word was ever wasted checking this |

> **Time and Space Complexity**
> 
> **Time:** O(k log k) for the sort, plus O(k squared times L) for the remaining comparisons, a meaningful reduction in wasted comparisons versus checking every pair in both directions.  
> **Space:** O(k), for the sorted copy and the result list.

---

## 10. Complexity Comparison

| Solution | Time | Space | Comparisons Pruned | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every pair, both directions) | O(k squared times L squared) | O(k) | None, every ordered pair is tried | Correct, but wastes effort on comparisons guaranteed to fail. |
| Optimized (sort by length, one direction) | O(k log k) plus O(k squared times L) | O(k) | Every comparison against an equal or shorter word | The expected answer, a simple length-based pruning step. |

---

## 11. Key Takeaways

Sorting by a simple, cheap to compute property (length) before doing more expensive pairwise work (a substring search) is a common trick for pruning away comparisons that could never possibly succeed, without needing a more advanced data structure.

### Common Mistakes

- Comparing every word against every other word in both directions, doubling the work when only checking shorter words against longer ones is needed.
- Forgetting to break out of the inner loop once a match is found, causing the same qualifying word to be added to the result more than once.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Duplicate words in the array | One copy is technically a substring of the identical other copy, depending on how the problem intends to handle exact duplicates. |
| No word being a substring of any other | Correctly returns an empty list. |

### Interview Tips

Mention that for a very large number of very long strings, more advanced structures like a suffix automaton or the Aho-Corasick algorithm could reduce the substring checking cost further, though that level of machinery is well beyond what this problem, marked easy, actually calls for.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every pair in both directions"**, think: sort by length first, then only compare each word against strictly longer ones.  
> If the interviewer says **"what if there are many very long strings"**, think: a suffix automaton or Aho-Corasick could reduce the substring search cost further, though it is likely overkill here.  
> If the interviewer says **"what about duplicate words"**, think: clarify whether an exact duplicate should count as a substring of its identical twin before writing any code.

### Interview Follow-up Questions

- Why does sorting by length guarantee that no genuine substring relationship is ever missed by this pruning?
- How would you further speed up the substring checks themselves using Aho-Corasick or a suffix structure?
- How would you adapt this approach to find pairs of words that are anagrams of substrings of each other, rather than exact substrings?
- How would this approach change if the array could contain many duplicate words?
- How would you count the total number of qualifying substring relationships, rather than just listing the words involved?

### Pattern Connections

- Three Sum, whose "sort first, then only compare in one direction" strategy is the exact same pruning instinct applied here to word length instead of numeric value.
- Group Anagrams, which also uses a cheap precomputed property (a canonical signature) to avoid expensive pairwise comparisons entirely.
- Any all pairs comparison problem, where sorting by a simple, cheap property first can eliminate a large share of comparisons that are guaranteed to fail.

> **Complexity Summary**
> 
> Brute force: O(k squared times L squared) time, O(k) space. Optimized: O(k log k) time for sorting plus O(k squared times L) time for the pruned comparisons, O(k) space.

---

## 12. Final Summary

- **Pattern:** sort by length first, then only compare each word against strictly longer ones, pruning away comparisons that could never succeed.
- **Core Idea:** a word can only ever be a substring of a strictly longer word, so sorting by length once and comparing only in that one direction removes every comparison that length alone already rules out.
- **Time:** O(k squared times L squared) for the brute force, O(k log k) plus O(k squared times L) for the optimized approach.
- **Space:** O(k) for both approaches.
- **Most Important Observation:** sorting by a cheap, easily comparable property before expensive pairwise work is a general way to prune away guaranteed failures without needing new data structures.
- **Interview Difficulty:** the length based pruning idea is simple and standard; recognizing it as an instance of a broader "sort first to prune impossible pairs" pattern shows extra depth.
- **One line memory trick:** sort by length, then only ever check a word against something strictly longer.

---

# Practice in the code editor

## Problem

Given an array of strings words, return all strings in words that are a substring of another word.

A substring is a contiguous sequence of characters within a string. A word qualifies if it appears somewhere inside at least one other, different word of the array. Since all words are unique, a word never counts as a substring of itself. Each qualifying word is reported once, even if it is contained in several other words.

On LeetCode the answer may be returned in any order. On this site the order is fixed: print the qualifying words in the same order in which they appear in the input. If no word qualifies, the output is empty.

Input format: The first line contains the integer n, the number of words. The second line contains the n words separated by spaces.

Output format: Print the qualifying words on one line, separated by single spaces, in their input order.

## Examples

**Example 1**

```
Input:  words = ["mass","as","hero","superhero"]
Output: ["as","hero"]
```

"as" is a substring of "mass" and "hero" is a substring of "superhero". They are printed in input order.
**Example 2**

```
Input:  words = ["leetcode","et","code"]
Output: ["et","code"]
```

"et" and "code" are both substrings of "leetcode".

## Constraints

- `1 <= words.length <= 100`
- `1 <= words[i].length <= 30`
- `words[i] contains only lowercase English letters`
- `All the strings of words are unique`

## Hints

<details><summary>Hint 1</summary>

Since the array is small, comparing every word against every other word directly is fast enough here.

</details>

<details><summary>Hint 2</summary>

For each word, check whether it appears as a substring inside any of the OTHER words in the array.

</details>

<details><summary>Hint 3</summary>

The moment a word is found to be a substring of some other word, it belongs in the answer; there's no need to keep checking the remaining words for it.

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
    // Print every word that is a substring of some other word in the array,
    // space-separated, in their original relative order.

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
        // Print every word that is a substring of some other word in the array,
        // space-separated, in their original relative order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    words = input().split()

    # Write your solution here.
    # Print every word that is a substring of some other word in the array,
    # space-separated, in their original relative order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const words = data[1].split(/\s+/);

// Write your solution here.
// Print every word that is a substring of some other word in the array,
// space-separated, in their original relative order.

```

## Sample test cases

**Test 1**

Input:

```
4
mass as hero superhero
```

Expected output:

```
as hero
```
**Test 2**

Input:

```
3
leetcode et code
```

Expected output:

```
et code
```

