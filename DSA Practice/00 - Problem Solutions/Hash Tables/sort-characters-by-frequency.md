# Sort Characters By Frequency

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: hash-table, sorting, strings · Category: Hash Tables

> Brute force to optimized: repeated rescanning versus a single sort versus bucket sort by frequency.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-characters-by-frequency  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-characters-by-frequency

## 1. Problem Statement

Given a string **s**, sort its characters in decreasing order based on how frequently each one appears, and return the resulting string.

![](../images/sort-characters-by-frequency/1784885785648-976902248.png)

*Bucket distinct characters by frequency, then rebuild by scanning from the highest bucket down*

| Aspect | Detail |
|---|---|
| Input | s, a string of characters (case-sensitive) |
| Output | s rearranged so characters appear in decreasing order of frequency |
| Goal | Achieve this efficiently, ideally without repeatedly rescanning remaining frequencies or a full comparison sort |
| Constraints | 1 <= s.length <= 500000, s consists of uppercase and lowercase English letters and/or digits |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need characters ordered strictly by frequency, ties in any order | Frequency counting, then order by count, not by character identity |
| Frequency is bounded by the string's own length | Bucket sort by frequency, the same trick as Top K Frequent Elements, avoids sorting entirely |
| Repeatedly finding the current max naively | Sort once, or bucket once, instead of rescanning on every round |

---

## 3. Understand the Problem

Given a string **s**, sort its characters in decreasing order based on how frequently each one appears, and return the resulting string.

> **Analogy: Arranging a Bowl of Mixed Candy by How Common Each Color Is**
> 
> Like sorting a bowl of mixed colored candy so that whichever color appears the most sits at the front, and the least common colors sit toward the back, without needing the colors within one frequency group to follow any particular order.

![](../images/sort-characters-by-frequency/1784728535545-341368049.png)

*Rearrange the string so the most frequent characters come first*

---

## 4. Understand with Examples

### Example: s = "tree"

| Step | Result | Why |
|---|---|---|
| e appears twice, t and r each appear once | e should come first | e has a strictly higher frequency (2) than either t or r (1 each), so it must be placed before them |
| Answer | "eert" (or "eetr"), either grouping of the two e characters together is valid | Both orderings correctly place the two e's before the single t and single r; the tie between t and r can go either way |

### Example: s = "cccaaa"

| Step | Result | Why |
|---|---|---|
| c and a both appear exactly 3 times, tied in frequency | either order between them is acceptable | Since neither character's frequency is strictly higher, the problem does not require one to precede the other |
| Answer | "cccaaa" (or "aaaccc") | Both orderings correctly group each character's occurrences together with no lower-frequency character interrupting them |

### Edge case: s = "Aabb"

Uppercase and lowercase letters are treated as distinct characters, so "A" and "a" are counted separately; "b" appears twice and is the most frequent, giving an answer like **"bbAa"** or **"bbaA"**.

---

## 5. How Should We Think?

Before repeatedly hunting for the current maximum frequency, notice this problem asks for a full reordering by frequency, and "reorder everything by some key" is exactly what sorting, or bucketing when the key has a bounded range, is built for.

> 💡 **Building the Intuition**
> 
> Observation 1: The final answer only depends on each distinct character's total frequency, never on where in the original string it appeared, so the problem reduces to: count frequencies, decide an order among distinct characters, then expand each one back out by its count.  
>   
> Observation 2: Repeatedly scanning all remaining distinct characters to find the current highest frequency, one round per character, redoes almost the same comparison work over and over, since most characters' relative order does not actually change between rounds.  
>   
> Observation 3: Sorting the distinct character-count pairs by count, descending, in one single sort call establishes the exact same final order in one pass instead of many separate rescans.  
>   
> Observation 4: Because frequency itself can never exceed the length of s, exactly the same bucket-by-frequency trick used in Top K Frequent Elements applies here too: place each distinct character into a bucket by its frequency, then read the buckets off from highest to lowest, skipping the sort's comparisons entirely.  
>   
> Whenever a problem asks to reorder distinct items by a frequency, or any other bounded-range, key, look past repeated max-finding toward a single sort, and further toward bucket sort if that key's range is small and known.

This problem and Top K Frequent Elements share the exact same underlying insight, just with a different final step: there, the top k values are read off; here, every character is expanded back out by its count to rebuild the full string.

---

## 6. Brute Force Solution

Count every character's frequency, then repeatedly scan the remaining frequency counts to find whichever character currently has the highest count, append it that many times to the result, and remove it from consideration, repeating until every character has been placed.

### Step by step algorithm

- Count the frequency of every character.
- Repeatedly find the character with the highest remaining frequency by rescanning all remaining counts.
- Append that character to the result its full count number of times, then remove it from further consideration.

**python**

```python
def frequency_sort(s):
    counts = {}
    for ch in s:
        counts[ch] = counts.get(ch, 0) + 1
    result = []
    remaining = dict(counts)
    while remaining:
        best_char = max(remaining, key=remaining.get)             # rescans all remaining counts every time
        result.append(best_char * remaining[best_char])
        del remaining[best_char]
    return ''.join(result)


if __name__ == "__main__":
    print(frequency_sort("tree"))
```

**java**

```java
import java.util.*;

public class Main {
    String frequencySort(String s) {
        Map<Character, Integer> counts = new HashMap<>();
        for (char ch : s.toCharArray()) counts.put(ch, counts.getOrDefault(ch, 0) + 1);
        Map<Character, Integer> remaining = new HashMap<>(counts);
        StringBuilder result = new StringBuilder();
        while (!remaining.isEmpty()) {
            char bestChar = ' ';
            int bestCount = -1;
            for (Map.Entry<Character, Integer> entry : remaining.entrySet()) {   // rescans all remaining counts every time
                if (entry.getValue() > bestCount) {
                    bestCount = entry.getValue();
                    bestChar = entry.getKey();
                }
            }
            for (int i = 0; i < bestCount; i++) result.append(bestChar);
            remaining.remove(bestChar);
        }
        return result.toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.frequencySort("tree"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string frequencySort(string s) {
    unordered_map<char, int> counts;
    for (char ch : s) counts[ch]++;
    unordered_map<char, int> remaining = counts;
    string result;
    while (!remaining.empty()) {
        char bestChar = ' ';
        int bestCount = -1;
        for (auto& entry : remaining) {                                       // rescans all remaining counts every time
            if (entry.second > bestCount) {
                bestCount = entry.second;
                bestChar = entry.first;
            }
        }
        result += string(bestCount, bestChar);
        remaining.erase(bestChar);
    }
    return result;
}

int main() {
    cout << frequencySort("tree") << endl;
    return 0;
}
```

### Why the code is written this way

- remaining starts as a separate copy of counts, since characters need to be removed from consideration as they are placed, while the original counts data is left available if needed elsewhere.
- The search for the current maximum only considers what remains, not the original full set, since already-placed characters must not be reconsidered.
- The best character is appended repeated exactly its own frequency number of times in one step, rather than appending it one character at a time in an inner loop.

---

## 7. Analyze the Brute Force

Repeatedly picking the currently highest remaining frequency character correctly builds the string in strictly decreasing frequency order.

> **Time and Space Complexity**
> 
> **Time:** O(n times d), where d is the number of distinct characters, since every round rescans all remaining distinct characters.  
> **Space:** O(d), for the frequency maps.

**Limitation:** rescanning all remaining distinct characters on every single round to find the current maximum is wasteful, when sorting the distinct characters by frequency just once up front achieves the same ordering directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's repeated rescanning wastes effort re-deriving almost the same relative ordering information every single round, since removing the current maximum rarely changes how the remaining characters compare to each other. A single sort call establishes every character's final relative position all at once, using the exact same comparison information the repeated rescans were rediscovering piecemeal. Instead of many rounds of a rescan each, a single sort of the distinct characters produces the identical final order in one pass.

Count every character's frequency once. Then sort the distinct (character, count) pairs directly by count in descending order, a single sort call instead of repeated rescans. Finally, build the result by repeating each character its count times, in that sorted order.

---

## 9. Optimized Solution

Count once, sort the distinct pairs once, then rebuild the string in that order.

### Dry run for s = "tree"

| Step | Result | Why |
|---|---|---|
| Count characters | t:1, r:1, e:2 | A single pass over s tallies every character's total frequency before any ordering decision is made |
| Sort distinct pairs by count descending | (e,2), (t,1), (r,1), or (r,1) before (t,1), either tie order is fine | e's frequency of 2 is strictly greater than t and r's frequency of 1 each, so e must be placed first; t and r are tied and may appear in either order |
| Rebuild by repeating each character its count | "ee" + "t" + "r" = "eetr" | Expanding each distinct character back out by its own frequency, in the sorted order, reconstructs a valid answer string |

![](../images/sort-characters-by-frequency/1784728537137-92315086.png)

*Optimized: count once, sort the distinct pairs once, then rebuild*

**python**

```python
def frequency_sort(s):
    counts = {}
    for ch in s:
        counts[ch] = counts.get(ch, 0) + 1
    sorted_chars = sorted(counts.keys(), key=lambda c: counts[c], reverse=True)  # a single sort call
    return ''.join(ch * counts[ch] for ch in sorted_chars)


if __name__ == "__main__":
    print(frequency_sort("tree"))
```

**java**

```java
import java.util.*;

public class Main {
    String frequencySort(String s) {
        Map<Character, Integer> counts = new HashMap<>();
        for (char ch : s.toCharArray()) counts.put(ch, counts.getOrDefault(ch, 0) + 1);
        List<Character> chars = new ArrayList<>(counts.keySet());
        chars.sort((a, b) -> counts.get(b) - counts.get(a));                    // a single sort call
        StringBuilder result = new StringBuilder();
        for (char ch : chars) {
            for (int i = 0; i < counts.get(ch); i++) result.append(ch);
        }
        return result.toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.frequencySort("tree"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string frequencySort(string s) {
    unordered_map<char, int> counts;
    for (char ch : s) counts[ch]++;
    vector<char> chars;
    for (auto& entry : counts) chars.push_back(entry.first);
    sort(chars.begin(), chars.end(), [&](char a, char b) {
        return counts[a] > counts[b];                                          // a single sort call
    });
    string result;
    for (char ch : chars) result += string(counts[ch], ch);
    return result;
}

int main() {
    cout << frequencySort("tree") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n plus d log d), one pass to count plus a single sort of the distinct characters.  
> **Space:** O(d), for the counts and the sorted list.

### Why This Works

Sorting the distinct characters by their associated frequency in descending order establishes exactly the relative ordering the problem requires: any character with a strictly higher frequency than another is guaranteed to be placed before it, and characters with equal frequency may land in either relative order, which the problem explicitly permits. Expanding each character back out to its own frequency count, in that sorted order, reconstructs a string where every character's occurrences are grouped together and ordered correctly by frequency.

| Comparison result | Placement |
|---|---|
| One character's count is greater than another's | The higher-frequency character is placed first |
| Two characters' counts are equal | Either relative order is acceptable, since the problem does not constrain ties |

### Code walkthrough

- The sort is applied only to the distinct characters, not every occurrence in the original string, since repeated occurrences of the same character all share one frequency and one position in the final order.
- Expanding each character back to its full repeated form happens directly during the final join, without a separate explicit loop to build up the result string.
- No frequency information is needed once the sort is complete, other than to know how many times to repeat each character during the final rebuild.

---

## 10. Further Optimization: Bucket Sort by Frequency

Since frequency can never exceed the length of s, place each distinct character directly into a bucket indexed by its frequency, then scan the buckets from the highest frequency down, appending each character its count times as they are encountered. This avoids sorting entirely.

### Dry run for s = "tree"

| Bucket (frequency) | Characters here |
|---|---|
| bucket 2 | [e] |
| bucket 1 | [t, r] (in whatever order they were counted) |

![](../images/sort-characters-by-frequency/1784728538691-712623473.png)

*Further optimization: bucket characters by frequency, scan from the highest bucket down*

**python**

```python
def frequency_sort(s):
    counts = {}
    for ch in s:
        counts[ch] = counts.get(ch, 0) + 1
    buckets = [[] for _ in range(len(s) + 1)]                 # one bucket per possible frequency
    for ch, freq in counts.items():
        buckets[freq].append(ch)
    result = []
    for freq in range(len(buckets) - 1, 0, -1):
        for ch in buckets[freq]:
            result.append(ch * freq)
    return ''.join(result)


if __name__ == "__main__":
    print(frequency_sort("tree"))
```

**java**

```java
import java.util.*;

public class Main {
    String frequencySort(String s) {
        Map<Character, Integer> counts = new HashMap<>();
        for (char ch : s.toCharArray()) counts.put(ch, counts.getOrDefault(ch, 0) + 1);
        List<List<Character>> buckets = new ArrayList<>();
        for (int i = 0; i <= s.length(); i++) buckets.add(new ArrayList<>());  // one bucket per possible frequency
        for (Map.Entry<Character, Integer> entry : counts.entrySet()) {
            buckets.get(entry.getValue()).add(entry.getKey());
        }
        StringBuilder result = new StringBuilder();
        for (int freq = buckets.size() - 1; freq > 0; freq--) {
            for (char ch : buckets.get(freq)) {
                for (int i = 0; i < freq; i++) result.append(ch);
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.frequencySort("tree"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string frequencySort(string s) {
    unordered_map<char, int> counts;
    for (char ch : s) counts[ch]++;
    vector<vector<char>> buckets(s.size() + 1);                       // one bucket per possible frequency
    for (auto& entry : counts) buckets[entry.second].push_back(entry.first);
    string result;
    for (int freq = (int)buckets.size() - 1; freq > 0; freq--) {
        for (char ch : buckets[freq]) {
            result += string(freq, ch);
        }
    }
    return result;
}

int main() {
    cout << frequencySort("tree") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), counting and bucketing in linear passes, with no sorting.  
> **Space:** O(n), for the buckets.

### Code walkthrough

- The buckets array allocates one bucket per possible frequency, from 0 up to the maximum conceivable frequency of the string's own length, every character in s being the same one.
- Each distinct character is placed directly into its frequency's bucket in O(1), with no comparison against any other character needed.
- The final scan runs from the highest possible frequency down to 1, skipping bucket 0 entirely, since every distinct character present in s has a frequency of at least 1.
- Each bucketed character is expanded back out to its full repeated form as the buckets are scanned, identical in spirit to the sorted version's rebuild step, just fed by bucket order instead of sort order.

---

## 11. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeated max rescans) | O(n times d) | O(d) | Every one of d rounds rescans all remaining distinct characters |
| Optimized (single sort by frequency) | O(n plus d log d) | O(d) | One pass to count, one sort of the distinct characters, one rebuild pass |
| Further optimized (bucket sort by frequency) | O(n) | O(n) | No comparisons at all; frequency's bounded range (0 to n) allows direct bucket placement |

---

## 12. Key Takeaways

This problem is a direct sibling of Top K Frequent Elements, sharing the same bucket sort by frequency trick, since frequency being bounded by the input length is what allows sorting to be replaced entirely by a linear bucketing pass.

### Common mistakes

- Repeatedly rescanning remaining counts to find the current maximum instead of sorting once or bucketing, which unnecessarily multiplies the work by the number of distinct characters.
- Forgetting that uppercase and lowercase letters are distinct characters and must be counted separately; silently merging "A" and "a" into one count would misorder the result.
- Sorting the entire original string by frequency, character by character, instead of sorting only the smaller set of distinct characters and then expanding, which does unnecessary extra comparison work.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A string where every character is distinct | Produces a tie in frequency across the board, where any relative order among them is acceptable |
| A single character string | Trivially returns itself, since there is nothing else to compare it against |

### Interview tips

- Explicitly connect this problem to Top K Frequent Elements, since recognizing the shared "frequency is bounded by n, so bucket sort applies" insight across both problems demonstrates pattern recognition, not just memorized solutions.

> **If The Interviewer Says This, Think This**
> 
> "Rearrange or sort elements by frequency" points toward counting once, then either sorting the distinct elements by count, or, if the count is bounded by a known small range, bucket sorting by count directly.

### Interview Follow-up Questions

- How is this different from Top K Frequent Elements, given they share the same bucket sort trick? There, only the top k values are read off from the buckets; here, every character must be expanded back out by its own frequency to rebuild the complete original-length string.
- What if ties needed to be broken by a secondary rule, such as alphabetical order among equally frequent characters? Each bucket, or the sort's comparator, would need a secondary tie-breaking key, comparing characters directly whenever their frequencies are equal.
- How would you handle a very large alphabet, such as full Unicode, instead of a small fixed character set? The bucket sort by frequency still works unchanged, since it buckets by frequency value, not by character identity, and frequency remains bounded by the string length regardless of alphabet size.

### Pattern Connections

- Direct sibling of Top K Frequent Elements, sharing the identical "frequency is bounded by n, so bucket sort applies" insight.
- Same hash map frequency counting foundation as Ransom Note, Word Pattern, and Contains Duplicate, just paired here with a full reordering step instead of a comparison or lookup.
- Same "sort once instead of repeatedly finding the current max" insight as any selection-sort-style algorithm being replaced by a single upfront sort.

> **Complexity Summary**
> 
> Brute force: O(n times d) time, O(d) space.  
> Optimized (sort distinct pairs by frequency): O(n plus d log d) time, O(d) space.  
> Further optimized (bucket sort by frequency): O(n) time, O(n) space.

---

## 13. Final Summary

- **Pattern:** Frequency counting followed by ordering distinct characters by frequency, refined from repeated rescans to a single sort to bucket sort
- **Core Idea:** Since frequency is bounded by the string's own length, bucketing distinct characters by frequency and scanning from the highest bucket down avoids sorting entirely
- **Time:** O(n) for the bucket sort version, O(n plus d log d) for the single-sort version
- **Space:** O(n)
- **Most Important Observation:** Reordering by a bounded-range key, frequency capped at n, can always be done in linear time via bucket sort, instead of paying a comparison sort's log factor
- **Interview Difficulty:** Medium
- **One-line memory trick:** Same trick as Top K Frequent: bucket by frequency, then expand instead of just reading off

---

# Practice in the code editor

## Problem

Given a string s, sort it in decreasing order based on the frequency of the characters. The frequency of a character is the number of times it appears in the string.

Return the sorted string.

All copies of a character must be placed next to each other, and characters that appear more often come first. Uppercase and lowercase letters are different characters, and digits are characters too. LeetCode accepts any order among characters with the same frequency. This judge requires one specific answer: when two characters have the same frequency, the one whose first occurrence in s is earlier comes first.

Input format: A single line containing the string s.

Output format: Print the sorted string.

## Examples

**Example 1**

```
Input:  s = "tree"
Output: "eetr"
```

'e' appears twice while 'r' and 't' both appear once. 't' occurs in s before 'r', so the answer is "eetr" (LeetCode would also accept "eert").
**Example 2**

```
Input:  s = "cccaaa"
Output: "cccaaa"
```

Both 'c' and 'a' appear three times. 'c' occurs first in s, so the c's come first.
**Example 3**

```
Input:  s = "Aabb"
Output: "bbAa"
```

'b' appears twice, 'A' and 'a' once each. 'A' and 'a' are different characters, and 'A' occurs first in s.

## Constraints

- `1 <= s.length <= 5 * 10^5`
- `s consists of uppercase and lowercase English letters and digits`

## Hints

<details><summary>Hint 1</summary>

Count how many times each distinct character appears in s.

</details>

<details><summary>Hint 2</summary>

Sort the distinct characters by their count, from most frequent to least frequent.

</details>

<details><summary>Hint 3</summary>

Build the result by repeating each character exactly as many times as it was counted, in that sorted order.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print s with its characters sorted by decreasing frequency; break ties
    // between characters of equal frequency by earliest first occurrence in s.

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

        // Write your solution here.
        // Print s with its characters sorted by decreasing frequency; break ties
        // between characters of equal frequency by earliest first occurrence in s.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print s with its characters sorted by decreasing frequency; break ties
    # between characters of equal frequency by earliest first occurrence in s.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print s with its characters sorted by decreasing frequency; break ties
// between characters of equal frequency by earliest first occurrence in s.

```

## Sample test cases

**Test 1**

Input:

```
tree
```

Expected output:

```
eetr
```
**Test 2**

Input:

```
cccaaa
```

Expected output:

```
cccaaa
```
**Test 3**

Input:

```
Aabb
```

Expected output:

```
bbAa
```

