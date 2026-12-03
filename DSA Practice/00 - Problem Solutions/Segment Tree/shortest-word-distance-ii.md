# Shortest Word Distance II

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: design, hash-table, two-pointers · Category: Segment Tree

> Brute force to optimized: re-scanning the whole array on every query versus precomputing per-word index lists once and merging them per query.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-word-distance-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-word-distance-ii

## 1. Problem Statement

**Problem Summary:** Design a class initialized with an array of words, wordsDict, that supports repeated shortest(word1, word2) calls, each returning the shortest distance between any occurrence of word1 and any occurrence of word2 in wordsDict. word1 and word2 may be different for each call.

![](../images/shortest-word-distance-ii/1785408333069-995250009.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | wordsDict (once), then repeated shortest(word1, word2) calls |
| Output | The shortest distance for every shortest() call |
| Goal | Answer repeated queries quickly, without re-scanning the whole array each time |
| Constraints | 1 <= wordsDict.length <= 30000; up to 5000 calls to shortest |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The SAME array is queried repeatedly, with DIFFERENT word pairs each time | Precompute once (indices per word), reuse across every query |
| The shortest distance between two sorted lists of positions | A two-pointer merge finds it directly, without checking every pair |

---

## 3. Understand the Problem

Given a fixed array of words, answer many queries, each asking for the shortest distance between any occurrence of one word and any occurrence of another.

> **Analogy: Repeatedly Finding the Closest Pair of Two Kinds of Landmarks on a Fixed Map**
> 
> Picture a fixed map with landmarks of many different types, and repeatedly being asked, for two DIFFERENT types each time, how close together their nearest instances are. Since the map itself never changes, it pays to organize landmark positions by type once, rather than re-scanning the whole map for every question.

![](../images/shortest-word-distance-ii/1785408334850-805345714.png)

*Precompute every word's occurrence list once; reuse it for every query*

---

## 4. Understand with Examples

### Example: wordsDict = ["practice","makes","perfect","coding","makes"]

shortest("coding","practice") is 3 (indices 3 and 0); shortest("makes","coding") is 1 (indices 1 or 4, and 3, closest pair distance 1).

---

## 5. How Should We Think?

Before re-scanning the entire array for every query, notice that precomputing each word's list of occurrence indices, just once, lets every later query work directly from those lists.

> 💡 **Building the Intuition**
> 
> Observation 1: Since the same wordsDict is queried repeatedly, scanning it fresh for every shortest() call repeats the same work across many queries.  
>   
> Observation 2: Precomputing a map from each word to its sorted list of occurrence indices, once, up front, gives instant access to any word's positions for every later query.  
>   
> Observation 3: Given two sorted lists of positions (for word1 and word2), the shortest distance between any pair can be found with a two-pointer merge, always advancing whichever pointer points to the smaller position, in O(occurrences) instead of checking every pair.  
>   
> Observation 4: This turns each query into work proportional only to how often the two specific words appear, not the size of the whole array.

This leads to precomputing an index map once at construction time, then answering each shortest() query with a two-pointer merge over the two words' index lists.

---

## 6. Brute Force Solution

On every shortest() call, scan the entire array directly, tracking the most recent position of each word and updating the best distance whenever the other word is seen.

### Step by step algorithm

- For every shortest(word1, word2) call, scan wordsDict from the beginning.
- Track the most recent index of word1 and word2 seen so far.
- Whenever either word is seen, if the other has also been seen, update the best distance.

**python**

```python
class WordDistance:
    def __init__(self, words_dict):
        self.words = words_dict

    def shortest(self, word1, word2):
        idx1 = idx2 = -1
        best = float('inf')
        for i, w in enumerate(self.words):        # scan the entire array every call
            if w == word1:
                idx1 = i
            elif w == word2:
                idx2 = i
            if idx1 != -1 and idx2 != -1:
                best = min(best, abs(idx1 - idx2))
        return best
```

**java**

```java
public class WordDistance {
    String[] words;

    WordDistance(String[] wordsDict) {
        words = wordsDict;
    }

    int shortest(String word1, String word2) {
        int idx1 = -1, idx2 = -1, best = Integer.MAX_VALUE;
        for (int i = 0; i < words.length; i++) {         // scan the entire array every call
            if (words[i].equals(word1)) idx1 = i;
            else if (words[i].equals(word2)) idx2 = i;
            if (idx1 != -1 && idx2 != -1) best = Math.min(best, Math.abs(idx1 - idx2));
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class WordDistance {
public:
    vector<string> words;

    WordDistance(vector<string>& wordsDict) : words(wordsDict) {}

    int shortest(string word1, string word2) {
        int idx1 = -1, idx2 = -1, best = INT_MAX;
        for (int i = 0; i < (int)words.size(); i++) {         // scan the entire array every call
            if (words[i] == word1) idx1 = i;
            else if (words[i] == word2) idx2 = i;
            if (idx1 != -1 && idx2 != -1) best = min(best, abs(idx1 - idx2));
        }
        return best;
    }
};
```

### Why the code is written this way

- Every query re-scans the entire wordsDict array from the beginning, regardless of which two words are being asked about.
- This repeats essentially the same scanning work, over and over, across every one of up to 5000 queries.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per shortest() call, where n is the array length; O(q times n) across q queries.  
> **Space:** O(1) extra beyond the stored array.

**Limitation:** re-scanning the entire array for every query is wasteful, since the array never changes; precomputing occurrence positions once would let each query work only with the relevant words' positions.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-scanning every query is wasteful: the array is fixed once constructed, so the position of every word can be precomputed a single time and reused for every future query.  
>   
> What to precompute: a map from each distinct word to its sorted list of occurrence indices, built once during construction.  
>   
> How to answer a query efficiently: given the two words' sorted index lists, a two-pointer merge finds the closest pair of positions in time proportional to how often each word occurs, not the whole array's length.  
>   
> The core idea: precompute an index map once; answer each shortest() query with a two-pointer merge over the two relevant index lists.

During construction, build a map from each word to its sorted list of occurrence indices in wordsDict. On shortest(word1, word2), retrieve both words' index lists and merge them with two pointers: repeatedly compare the current positions, update the best distance, and advance whichever pointer holds the smaller position.

---

## 9. Optimized Solution

### Dry run for shortest("makes", "coding")

| Index lists | Two-pointer walk | Best distance |
|---|---|---|
| makes: [1,4], coding: [3] | compare 1 vs 3: distance 2; advance makes pointer (1 < 3) | 2 |
| compare 4 vs 3 | distance 1; advance coding pointer (3 < 4), list exhausted | 1 (final answer) |

![](../images/shortest-word-distance-ii/1785408337805-917905485.png)

*Optimized flow: precomputed index lists, two-pointer merge per query*

**python**

```python
from collections import defaultdict

class WordDistance:
    def __init__(self, words_dict):
        self.index = defaultdict(list)
        for i, w in enumerate(words_dict):
            self.index[w].append(i)                # precompute once, at construction

    def shortest(self, word1, word2):
        a, b = self.index[word1], self.index[word2]
        i = j = 0
        best = float('inf')
        while i < len(a) and j < len(b):           # two-pointer merge over the index lists
            best = min(best, abs(a[i] - b[j]))
            if a[i] < b[j]:
                i += 1
            else:
                j += 1
        return best
```

**java**

```java
import java.util.*;

public class WordDistance {
    Map<String, List<Integer>> index = new HashMap<>();

    WordDistance(String[] wordsDict) {
        for (int i = 0; i < wordsDict.length; i++) {
            index.computeIfAbsent(wordsDict[i], k -> new ArrayList<>()).add(i);   // precompute once
        }
    }

    int shortest(String word1, String word2) {
        List<Integer> a = index.get(word1), b = index.get(word2);
        int i = 0, j = 0, best = Integer.MAX_VALUE;
        while (i < a.size() && j < b.size()) {         // two-pointer merge over the index lists
            best = Math.min(best, Math.abs(a.get(i) - b.get(j)));
            if (a.get(i) < b.get(j)) i++; else j++;
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class WordDistance {
public:
    unordered_map<string, vector<int>> index;

    WordDistance(vector<string>& wordsDict) {
        for (int i = 0; i < (int)wordsDict.size(); i++) {
            index[wordsDict[i]].push_back(i);           // precompute once
        }
    }

    int shortest(string word1, string word2) {
        auto& a = index[word1];
        auto& b = index[word2];
        int i = 0, j = 0, best = INT_MAX;
        while (i < (int)a.size() && j < (int)b.size()) {   // two-pointer merge over the index lists
            best = min(best, abs(a[i] - b[j]));
            if (a[i] < b[j]) i++; else j++;
        }
        return best;
    }
};
```

### Why This Works

Since each word's index list is already sorted (built by scanning left to right once), a two-pointer merge correctly finds the closest pair of positions across the two lists: advancing the pointer at the smaller position always moves toward a potentially closer pair, without ever needing to check every combination of the two words' occurrences.

> **Time and Space Complexity**
> 
> **Time:** O(n) once, at construction, to build the index map; O(occurrences of word1 plus occurrences of word2) per shortest() call.  
> **Space:** O(n) for the index map.

---

## 10. Complexity Comparison

| Solution | Construction | Per shortest() call | Interview Recommendation |
|---|---|---|---|
| Brute force (re-scan every query) | O(1) | O(n) | Fine for very few queries, but slow for many repeated ones. |
| Optimized (precomputed index map, two-pointer merge) | O(n) | O(occurrences of the two words) | The expected answer, amortizes the scan cost across all queries. |

---

## 11. Key Takeaways

Shortest Word Distance II is a direct lesson in amortizing repeated-query costs: precompute once at construction, and let every later query work only with the relevant precomputed data, here via a two-pointer merge over sorted occurrence lists.

### Common Mistakes

- Re-scanning the array on every query instead of precomputing occurrence indices once.
- Using a nested loop over both index lists (checking every pair) instead of a linear two-pointer merge.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Repeated queries for the same word pair | Each still runs the same fast two-pointer merge, since results are not otherwise cached. |
| A word appearing only once | Its index list has a single entry, and the merge still works correctly. |

### Interview Tips

Explicitly contrasting this with a single-query version of the problem, "here the SAME array is queried repeatedly, so precomputing once pays off," demonstrates recognizing the amortization opportunity.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"this will be called many times"**, think: precompute per-word index lists once, and merge them per query instead of rescanning.

### Interview Follow-up Questions

- How would this change if wordsDict could be updated between queries?
- How would you extend this to find the shortest distance among three or more distinct words?

### Pattern Connections

- Shortest Word Distance and Shortest Word Distance III, related simpler and trickier variants of the same problem.
- Any "precompute once, answer many queries fast" design problem.

> **Complexity Summary**
> 
> The brute force runs each shortest() call in O(n) time. The optimized approach spends O(n) once at construction, then O(occurrences) per call. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** precompute per-word occurrence indices once; answer each query with a two-pointer merge.
- **Core Idea:** build a map from word to sorted occurrence indices at construction; for each query, merge the two relevant index lists to find the closest pair in linear time relative to their occurrences.
- **Time:** O(n) per call for the brute force, O(n) once plus O(occurrences) per call for the optimized approach.
- **Space:** O(1) extra for the brute force, O(n) for the optimized index map.
- **Most Important Observation:** since the same array is queried repeatedly, precomputing once at construction amortizes the cost across every future query.
- **Interview Difficulty:** a standard "precompute once, query fast" design problem.
- **One line memory trick:** precompute index lists once, two-pointer merge per query.

---

# Practice in the code editor

## Problem

Design a data structure that will be initialized with a string array, and then it should answer queries of the shortest distance between two different strings from the array.

Implement the WordDistance class:
- WordDistance(String[] wordsDict) initializes the object with the strings array wordsDict.
- int shortest(String word1, String word2) returns the shortest distance between word1 and word2 in the array wordsDict.

The distance between positions i and j of wordsDict is |i - j|. A word can occur several times in wordsDict, and shortest returns the minimum of |i - j| over every index i with wordsDict[i] == word1 and every index j with wordsDict[j] == word2. Both words are guaranteed to be present and to be different. Since shortest is called many times on the same array, it pays to preprocess the positions of every word.

Input format: The first line contains an integer n. The second line contains the n words of wordsDict separated by single spaces. The third line contains an integer q, the number of calls to shortest. Each of the next q lines contains word1 and word2 separated by a space.

Output format: Print q lines. Line i contains the result of the i-th call to shortest.

## Examples

**Example 1**

```
Input:  wordsDict = ["practice","makes","perfect","coding","makes"], queries = [["coding","practice"],["makes","coding"]]
Output: [3,1]
```

coding is at index 3 and practice is at index 0, so the first answer is 3. makes is at indices 1 and 4 and coding is at index 3, so the second answer is min(|1 - 3|, |4 - 3|) = 1.

## Constraints

- `1 <= wordsDict.length <= 3 * 10^4`
- `1 <= wordsDict[i].length <= 10`
- `wordsDict[i] consists of lowercase English letters`
- `word1 and word2 are in wordsDict`
- `word1 != word2`
- `At most 5000 calls will be made to shortest`

## Hints

<details><summary>Hint 1</summary>

Precompute a map from each word to its sorted list of occurrence indices, once.

</details>

<details><summary>Hint 2</summary>

For each query, merge the two words' index lists with two pointers.

</details>

<details><summary>Hint 3</summary>

Always advance whichever pointer currently holds the smaller index.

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
    for (auto& w : words) cin >> w;
    int q;
    cin >> q;

    // Write your solution here.
    // Precompute index lists, then for each of q "word1 word2" queries,
    // print the shortest distance.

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
        int q = sc.nextInt();

        // Write your solution here.
        // Precompute index lists, then for each of q "word1 word2" queries,
        // print the shortest distance.
    }
}

```

**python**

```python
def main():
    n = int(input())
    words = input().split()
    q = int(input())

    # Write your solution here.
    # Precompute index lists, then for each of q "word1 word2" queries,
    # print the shortest distance.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const words = data[idx++].split(/\s+/);
const q = parseInt(data[idx++]);

// Write your solution here.
// Precompute index lists, then for each of q "word1 word2" queries,
// print the shortest distance.

```

## Sample test cases

**Test 1**

Input:

```
5
practice makes perfect coding makes
2
coding practice
makes coding
```

Expected output:

```
3
1
```

