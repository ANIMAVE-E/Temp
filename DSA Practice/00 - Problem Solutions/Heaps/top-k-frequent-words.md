# Top K Frequent Words

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: hash-table, heaps, sorting · Category: Heaps

> Fully sorting every distinct word versus maintaining a size limited heap of only the current top k candidates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/top-k-frequent-words  
Code editor: https://algorithmxlr8.io/solve-dsa/top-k-frequent-words

## 1. Problem Statement

**Problem Summary:** Given an array of strings words and an integer k, return the k most frequent strings. The answer should be sorted by frequency from highest to lowest, and words with the same frequency should be sorted alphabetically.

![](../images/top-k-frequent-words/1786175205382-901071323.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | words, an array of strings, and k, the number of top frequent words to return. |
| Output | A list of exactly k words, ordered by frequency, then alphabetically for ties. |
| Constraint | k is guaranteed to be less than or equal to the number of distinct words in the array. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Top k selection using a size limited heap, comparing words first by frequency, then alphabetically for ties. |
| Difficulty | Intermediate |
| Tags | Hash Table, Heaps, Sorting |
| Interview Focus | Getting the comparison rule exactly right, higher frequency first, then alphabetical order for ties, and using it consistently in both counting and heap ordering. |

---

## 3. Understand the Problem

This problem has two layers, first counting how often each distinct word appears, then selecting the k words that rank highest under a specific combined ordering rule of frequency and alphabetical order.

> **Imagine a leaderboard ranking players by their score, and whenever two players have the exact same score, the one whose name comes first alphabetically is placed higher. Finding the top k entries on such a leaderboard means comparing every pair using both rules together, not just the score alone.**
> 
> Analogy: A Leaderboard With A Tie Breaker Rule

![](../images/top-k-frequent-words/1786175206087-228988228.png)

*Higher frequency comes first, and equal frequencies are broken by alphabetical order*

---

## 4. Understand with Examples

### Example: words equal to i, love, leetcode, i, love, coding, k equal to 2

| Step | Result |
|---|---|
| Counts | i appears 2 times, love appears 2 times, leetcode and coding appear once each |
| i and love tie at count 2, alphabetically i comes before love | i is ranked first |
| Answer | i, love |

### Example: words equal to the, day, is, sunny, the, the, the, sunny, is, is, k equal to 4

| Step | Result |
|---|---|
| Counts | the appears 4 times, is appears 3 times, sunny appears 2 times, day appears once |
| Answer | the, is, sunny, day |

### Edge case: k equal to the total number of distinct words

Every distinct word must be included in the answer, fully ordered by frequency and then alphabetically.

---

## 5. How Should We Think?

Counting frequencies is straightforward with a hash map. The interesting part is efficiently finding just the top k words under the combined ordering rule, without necessarily sorting every single distinct word completely.

> 💡 **How Should We Think?**
> 
> Observation 1: The comparison between any two words needs to consider frequency first, and only fall back to alphabetical order when frequencies are exactly equal.  
>   
> Observation 2: A heap can maintain only the current best k candidates seen so far, comparing each new word against the current weakest entry in the heap and replacing it if the new word ranks higher.  
>   
> Observation 3: Using a min heap ordered so that the weakest of the current top k sits at the top makes it cheap to check and possibly discard that weakest entry whenever a stronger word appears.  
>   
> Observation 4: Once every word has been processed, the heap contains exactly the top k words, though they may need a final sort into the specific output order requested.

![](../images/top-k-frequent-words/1786175206714-183452362.png)

*A size limited heap tracks only the current top k words, discarding weaker ones as it goes*

Keeping only k candidates alive at any time, instead of ranking every distinct word fully, is what makes the heap based approach more efficient for large word lists.

---

## 6. Brute Force Solution

Count the frequency of every distinct word, then fully sort all of them together using the combined frequency and alphabetical rule, and take the first k from that sorted list.

### Step by step algorithm

- Count how many times every distinct word appears, using a hash map.
- Sort every distinct word by frequency descending, breaking ties alphabetically ascending.
- Return the first k words from that fully sorted list.

![](../images/top-k-frequent-words/1786175207333-838799448.png)

*Brute force, a full sort of every distinct word before taking the top k*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> topKFrequent(vector<string>& words, int k) {
    unordered_map<string, int> freq;
    for (auto& w : words) freq[w]++;

    vector<string> distinctWords;
    for (auto& [word, count] : freq) distinctWords.push_back(word);

    sort(distinctWords.begin(), distinctWords.end(), [&](const string& a, const string& b) {
        if (freq[a] != freq[b]) return freq[a] > freq[b];   // higher frequency first
        return a < b;                                        // alphabetical order for ties
    });

    return vector<string>(distinctWords.begin(), distinctWords.begin() + k);
}
```

**java**

```java
import java.util.*;

public class Main {
    List<String> topKFrequent(String[] words, int k) {
        Map<String, Integer> freq = new HashMap<>();
        for (String w : words) freq.put(w, freq.getOrDefault(w, 0) + 1);

        List<String> distinctWords = new ArrayList<>(freq.keySet());
        distinctWords.sort((a, b) -> {
            if (!freq.get(a).equals(freq.get(b))) return freq.get(b) - freq.get(a);   // higher frequency first
            return a.compareTo(b);                                                      // alphabetical order for ties
        });

        return distinctWords.subList(0, k);
    }
}
```

**python**

```python
from collections import Counter


def top_k_frequent(words, k):
    freq = Counter(words)
    distinct_words = sorted(freq.keys(), key=lambda w: (-freq[w], w))   # higher frequency first, then alphabetical
    return distinct_words[:k]
```

### Why the code is written this way

- A single hash map pass correctly counts every word's frequency in one scan.
- The comparison function used for sorting directly encodes both parts of the ordering rule, frequency first, then alphabetical order.

---

## 7. Analyze the Brute Force

This always produces a correctly ordered result, since the entire distinct word list is sorted using the exact comparison rule the problem asks for.

> **Note**
> 
> **Time:** O of d log d, where d is the number of distinct words, for the full sort.  
> **Space:** O(d), for storing every distinct word and its frequency.

**Limitation:** the entire distinct word list is sorted completely, even when k is much smaller than the number of distinct words, doing more ordering work than is strictly necessary.

---

## 8. Optimize the Solution

> 💡 **Why A Size Limited Heap Can Be Faster For Large Word Lists**
> 
> Why a full sort is more than necessary: only the top k words actually need to be identified in the correct relative order, the exact ranking of words far outside the top k does not matter at all.  
>   
> What changes: maintain a heap that never grows beyond size k. For each distinct word, if the heap has fewer than k entries, add it directly. Otherwise, compare it against the current weakest entry in the heap, replacing that weakest entry only if the new word ranks higher.

Count word frequencies first. Use a heap ordered so the weakest candidate, by the combined frequency and alphabetical rule, sits at the top. Insert each distinct word, and whenever the heap would exceed size k, remove the current weakest entry. After processing every distinct word, extract everything from the heap and sort just those k entries into the final output order.

---

## 9. Optimized Solution

The heap only ever needs to directly compare a new candidate against the current weakest of the top k, never against every distinct word at once.

### Dry run for words with counts i, 4, love, 3, coding, 2, k equal to 2

| Word Processed | Heap Contents | Action |
|---|---|---|
| i, count 4 | i | added, heap not yet full |
| love, count 3 | i, love | added, heap now at size k |
| coding, count 2 | i, love | coding ranks below both current entries, discarded |

![](../images/top-k-frequent-words/1786175208081-591675929.png)

*Once the heap reaches size k, every new word competes against the current weakest entry*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> topKFrequent(vector<string>& words, int k) {
    unordered_map<string, int> freq;
    for (auto& w : words) freq[w]++;

    // min heap ordered so the current weakest of the top k sits at the top
    auto cmp = [&](const string& a, const string& b) {
        if (freq[a] != freq[b]) return freq[a] > freq[b];   // higher frequency should sit lower in a min heap by this rule
        return a < b;
    };
    priority_queue<string, vector<string>, decltype(cmp)> heap(cmp);

    for (auto& [word, count] : freq) {
        heap.push(word);
        if ((int)heap.size() > k) heap.pop();          // discard the current weakest entry
    }

    vector<string> result;
    while (!heap.empty()) {
        result.push_back(heap.top());
        heap.pop();
    }
    reverse(result.begin(), result.end());              // heap pops weakest first, reverse to get strongest first
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    List<String> topKFrequent(String[] words, int k) {
        Map<String, Integer> freq = new HashMap<>();
        for (String w : words) freq.put(w, freq.getOrDefault(w, 0) + 1);

        // min heap ordered so the current weakest of the top k sits at the top
        PriorityQueue<String> heap = new PriorityQueue<>((a, b) -> {
            if (!freq.get(a).equals(freq.get(b))) return freq.get(a) - freq.get(b);
            return b.compareTo(a);
        });

        for (String word : freq.keySet()) {
            heap.offer(word);
            if (heap.size() > k) heap.poll();           // discard the current weakest entry
        }

        List<String> result = new ArrayList<>();
        while (!heap.isEmpty()) result.add(heap.poll());
        Collections.reverse(result);                     // heap pops weakest first, reverse to get strongest first
        return result;
    }
}
```

**python**

```python
import heapq
from collections import Counter


def top_k_frequent(words, k):
    freq = Counter(words)
    heap = []
    for word, count in freq.items():
        # Python's heapq is a min heap, so store a key that sorts the weakest entry first
        heapq.heappush(heap, (count, [chr(255 - ord(c)) for c in word], word))
        if len(heap) > k:
            heapq.heappop(heap)              # discard the current weakest entry
    result = [entry[2] for entry in heap]
    result.sort(key=lambda w: (-freq[w], w))  # final sort of just the k survivors into output order
    return result
```

### Why This Works

Since the heap is ordered so the weakest of its current members always sits at the top, popping that top element whenever the heap grows past size k always removes the correct candidate to discard. By the time every distinct word has been processed, only the k words that could never be beaten by any of the others remain in the heap, which are exactly the true top k words, just needing a final small sort into the requested output order.

> **Note**
> 
> **Time:** O of d log k, where d is the number of distinct words, since each heap operation costs O(log k) and there are d of them.  
> **Space:** O(d) for the frequency map, plus O(k) for the heap.

---

## 10. Complexity Comparison

![](../images/top-k-frequent-words/1786175208898-345855963.png)

*A bounded heap avoids fully ordering words that could never make the top k anyway*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Full sort of every distinct word | O of d log d | O(d) | Simple and correct, fine when k is close to d. |
| Size limited heap of size k | O of d log k | O(d) | Better when k is much smaller than d, the expected optimization. |

---

## 11. Key Takeaways

This problem is a standard top k selection exercise, combining frequency counting with a custom comparison rule, a pattern that appears with many variations across interview questions.

### Common Mistakes

- Getting the tie breaking direction backward, sorting ties in reverse alphabetical order instead of forward.
- Forgetting that a heap discards the weakest entry, not the strongest, when it grows past size k.
- Skipping the final sort of the k survivors from the heap, since a heap's internal order does not directly match the required output order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All words identical | There is only one distinct word, which is simply returned if k is 1. |
| k equal to the number of distinct words | Every distinct word appears in the answer, fully ordered. |
| Multiple words tied at the highest frequency | They are ordered alphabetically among themselves. |

### Interview Tips

State the exact comparison rule clearly before writing any code, since getting the tie breaking direction right the first time avoids a common and easy to make mistake.

> **Note**
> 
> If the interviewer asks **"when would the full sort actually be faster than the heap approach"**, think: when k is close to the total number of distinct words, the heap approach does not save much, and a simple full sort can be just as fast and simpler to write.

### Interview Follow-up Questions

- How would you solve this if the word list were extremely large and could not fit in memory at once?
- How would you adapt this to return the top k least frequent words instead?
- What changes if ties should be broken by word length instead of alphabetically?

### Pattern Connections

- Top K Frequent Elements, the numeric version of this exact same top k selection idea, without the alphabetical tie breaking.
- Kth Largest Element in an Array, which uses the same size limited heap technique for a simpler single value selection.

> **Note**
> 
> Brute force: O of d log d time, O(d) space. Optimized: O of d log k time, O(d) space.

---

## 12. Final Summary

- **Pattern:** top k selection using a size limited heap, ordered by a combined frequency and alphabetical comparison rule.
- **Core Idea:** keep only the current best k candidates in a heap, replacing the weakest one whenever a stronger word appears.
- **Time:** O of d log d for the brute force, O of d log k for the optimized version.
- **Space:** O(d) for both solutions, plus O(k) for the heap in the optimized version.
- **Most Important Observation:** only the top k words need to be tracked precisely, the relative order of everything else never matters.
- **Interview Difficulty:** medium, the custom comparison rule combining two criteria is the main detail to get exactly right.
- **One line memory trick:** higher frequency wins, ties go alphabetically, keep only the current best k in a heap.

---

# Practice in the code editor

## Problem

Given an array of strings words and an integer k, return the k most frequent strings.

Return the answer sorted by the frequency from highest to lowest. Sort the words with the same frequency by their lexicographical order.

The frequency of a word is the number of times it appears in words, and each distinct word appears at most once in the answer. Lexicographical order is the usual dictionary order, in which a word that is a prefix of a longer word comes first (for example "a" comes before "aa").

Input format: the first line contains the integer n, the number of words. The second line contains the n words separated by single spaces. The third line contains the integer k.

Output format: print the k words on one line, separated by single spaces, in the order described above.

Follow-up: Could you solve it in O(n log(k)) time and O(n) extra space?

## Examples

**Example 1**

```
Input:  words = ["i","love","leetcode","i","love","coding"], k = 2
Output: ["i","love"]
```

"i" and "love" are the two most frequent words, each appearing twice. Note that "i" comes before "love" due to a lower alphabetical order.
**Example 2**

```
Input:  words = ["the","day","is","sunny","the","the","the","sunny","is","is"], k = 4
Output: ["the","is","sunny","day"]
```

"the", "is", "sunny" and "day" are the four most frequent words, with the number of occurrences being 4, 3, 2 and 1 respectively.
**Example 3**

```
Input:  words = ["aaa","aa","a","aa"], k = 1
Output: ["aa"]
```

"aa" appears twice while "aaa" and "a" appear once each, so "aa" is the most frequent word.

## Constraints

- `1 <= words.length <= 500`
- `1 <= words[i].length <= 10`
- `words[i] consists of lowercase English letters`
- `k is in the range [1, The number of unique words[i]]`

## Hints

<details><summary>Hint 1</summary>

Count each word.

</details>

<details><summary>Hint 2</summary>

Sort by (-count, word).

</details>

<details><summary>Hint 3</summary>

Or keep a heap of size k with the right tie-break.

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
6
i love leetcode i love coding
2
```

Expected output:

```
i love
```

