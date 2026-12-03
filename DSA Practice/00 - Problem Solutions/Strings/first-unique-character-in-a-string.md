# First Unique Character in a String

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: strings, hash-table · Category: Strings

> Brute force to optimized: rescanning per character versus counting once then scanning again.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/first-unique-character-in-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/first-unique-character-in-a-string

## 1. Problem Statement

**Problem Summary:** Given a string s, return the index of the first character that does not repeat anywhere else in the string. If no such character exists, return -1.

![](../images/first-unique-character-in-a-string/1784800322853-502572481.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the index of the first character in s that appears exactly once in the whole string, or -1 if none exists. |
| Input | s, a string of lowercase English letters. |
| Output | A single integer, the index of the first unique character, or -1. |
| Constraints | 1 <= s.length <= 100000, s consists of only lowercase English letters. |
| Requirements | The answer depends on both a character's total frequency and its original position, both of which must be respected together. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Count every character once in a first pass, then scan again in original order to find the first count of exactly 1. |
| Difficulty | Beginner |
| Tags | Strings, Hash Table |
| Interview Focus | Recognizing that a character's true final count cannot be known until the entire string has been read, which is exactly why this needs two passes, not one. |

---

## 3. Understand the Problem

Given a string **s**, return the index of the first character that does not repeat anywhere else in the string. If no such character exists, return -1.

> **Analogy: The First Guest Who Only Signed In Once**
> 
> Like checking a guest book for the first name that appears only a single time, even though many other names in the book might show up two or three times each.

![](../images/first-unique-character-in-a-string/1784708000804-687900282.png)

*Find the first character position whose letter appears nowhere else in the string*

---

## 4. Understand with Examples

### Example: s = "leetcode"

| Step | Result | Why |
|---|---|---|
| l appears once, and it is the first character | no earlier character to check | the very first position already satisfies the uniqueness requirement |
| Answer | 0 | l never repeats anywhere else in the string |

### Example: s = "loveleetcode"

| Step | Result | Why |
|---|---|---|
| l and o both repeat later in the string | v at index 2 is the first character that never repeats | l appears again at index 4, o appears again at index 9, but v appears only once in the whole string |
| Answer | 2 | v is the first index whose character has a total count of exactly 1 |

### Edge case: s = "aabb"

Every character in this string appears at least twice, so there is no unique character at all, giving **-1**.

---

## 5. How Should We Think?

It helps to ask exactly when a character's true, final count actually becomes knowable.

> 💡 **How Should We Think?**
> 
> Observation 1: Valid Anagram already showed that tallying every character once, with a hash map, replaces rescanning the string repeatedly to learn how many times each value occurs.  
>   
> Observation 2: Applying that same tally directly here would let every position's count be looked up instantly, but the count for the very first character can only be trusted once the entire string has actually been scanned, since a character seen early might still repeat much later.  
>   
> Observation 3: This means, unlike some counting problems, a single forward pass genuinely cannot answer the question, the count must be finished completely before the search for "the first index with count 1" can even begin.  
>   
> Observation 4: Doing exactly that, count every character once across the whole string, then walk the string again in its original left to right order checking each character's now-known count, correctly finds the answer, confirmed by tracing s equal to "loveleetcode" through to the correct index, 2.

Recognizing that a character's true count is only knowable after the whole string is read is what makes this a genuine two pass problem, count first, then search in order, rather than something solvable in a single pass.

---

## 6. Brute Force Solution

For every character in the string, scan the entire string again to count how many times that character appears, and return the first position whose count is exactly 1.

### Step by step algorithm

- For every index i, count how many times s[i] appears anywhere in the whole string.
- If that count is exactly 1, return i immediately.
- If no such index is found, return -1.

**python**

```python
def first_uniq_char(s):
    n = len(s)
    for i in range(n):
        count = 0
        for j in range(n):                                     # rescans the whole string for every character
            if s[j] == s[i]:
                count += 1
        if count == 1:
            return i
    return -1


if __name__ == "__main__":
    s = "loveleetcode"
    print(first_uniq_char(s))
```

**java**

```java
public class Main {
    int firstUniqChar(String s) {
        int n = s.length();
        for (int i = 0; i < n; i++) {
            int count = 0;
            for (int j = 0; j < n; j++) {                             // rescans the whole string for every character
                if (s.charAt(j) == s.charAt(i)) count++;
            }
            if (count == 1) return i;
        }
        return -1;
    }

    public static void main(String[] args) {
        String s = "loveleetcode";
        Main solution = new Main();
        System.out.println(solution.firstUniqChar(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstUniqChar(string s) {
    int n = (int)s.size();
    for (int i = 0; i < n; i++) {
        int count = 0;
        for (int j = 0; j < n; j++) {                              // rescans the whole string for every character
            if (s[j] == s[i]) count++;
        }
        if (count == 1) return i;
    }
    return -1;
}

int main() {
    string s = "loveleetcode";
    cout << firstUniqChar(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Every position independently rescans the entire string to compute its own character's count, so no counting work is shared between positions.
- The first index found with a count of exactly 1 is returned immediately, since positions are checked in their natural left to right order already.
- Returning -1 after the full loop correctly signals that no unique character exists anywhere in the string.

---

## 7. Analyze the Brute Force

Every character's true total count is directly computed, so the first genuinely unique character is correctly identified.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), rescanning the whole string for every position.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** the same counts get recomputed from scratch for every single position, when every character's total count could instead be computed once, up front.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: the same character's count is recomputed by a full rescan every single time it is encountered as a candidate, even though its true count never changes.  
>   
> What counting once up front fixes: a single pass with a hash map or fixed size array tallies every character's total frequency exactly once, for the entire string, regardless of how many positions share that character.  
>   
> Why one pass alone still is not enough: the first position's count cannot be trusted until every later occurrence of that same character has also been seen, so the counting pass must fully finish before any position can be judged.  
>   
> The core idea: count completely in one pass first, then make a second pass in the original order, now safely using each character's finished count to find the very first one equal to 1.

Count every character's total frequency across the whole string in a single pass, using a hash map or a fixed size array for the alphabet. Then walk through the string a second time, in its original order, and return the first index whose character has a count of exactly 1.

---

## 9. Optimized Solution

Count every character once, then scan again to find the first one with a count of exactly 1.

### Dry run for s = "loveleetcode"

| Step | Result |
|---|---|
| Count every letter | l:2, o:2, v:1, e:4, t:1, c:1, d:1 |
| Scan in order: l (count 2), o (count 2), v (count 1) | v is the first with count exactly 1 |
| Answer | index 2 |

![](../images/first-unique-character-in-a-string/1784708002319-814367878.png)

*Optimized: count every character once, then scan in order for the first count of 1*

**python**

```python
def first_uniq_char(s):
    counts = {}
    for ch in s:
        counts[ch] = counts.get(ch, 0) + 1                        # tally every character once
    for i, ch in enumerate(s):
        if counts[ch] == 1:
            return i
    return -1


if __name__ == "__main__":
    s = "loveleetcode"
    print(first_uniq_char(s))
```

**java**

```java
import java.util.*;

public class Main {
    int firstUniqChar(String s) {
        Map<Character, Integer> counts = new HashMap<>();
        for (char ch : s.toCharArray()) {
            counts.put(ch, counts.getOrDefault(ch, 0) + 1);              // tally every character once
        }
        for (int i = 0; i < s.length(); i++) {
            if (counts.get(s.charAt(i)) == 1) return i;
        }
        return -1;
    }

    public static void main(String[] args) {
        String s = "loveleetcode";
        Main solution = new Main();
        System.out.println(solution.firstUniqChar(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstUniqChar(string s) {
    unordered_map<char, int> counts;
    for (char ch : s) counts[ch]++;                                  // tally every character once
    for (int i = 0; i < (int)s.size(); i++) {
        if (counts[s[i]] == 1) return i;
    }
    return -1;
}

int main() {
    string s = "loveleetcode";
    cout << firstUniqChar(s) << endl;
    return 0;
}
```

### Why This Works

This works because the counting pass finishes before the search pass begins, so every count consulted during the second scan is already the character's true, final total, guaranteeing that the first index found with a count of exactly 1 truly never repeats anywhere else in the string.

| Case | What Happens | Result |
|---|---|---|
| A character's finished count is greater than 1 | The second scan simply skips past that position | Repeating characters are correctly passed over, in original left to right order |
| A character's finished count equals exactly 1 | That index is returned immediately during the second scan | The first, leftmost genuinely unique character is correctly identified |

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear passes.  
> **Space:** O(1), since the alphabet size is fixed.

---

## 10. Complexity Comparison

| Solution | Time | Space | Passes Over the String | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan per position) | O(n squared) | O(1) | n full rescans, one per position | Correct, but repeats the same counting work over and over. |
| Optimized (count once, scan again) | O(n) | O(1) | Exactly two, count then search | The expected answer, the standard two pass counting pattern. |

---

## 11. Key Takeaways

This is another instance of the "count once, then scan again in original order" pattern, useful whenever a question depends on both a value's frequency and its position.

### Common Mistakes

- Trying to determine uniqueness during a single forward pass, which is not possible since a character's full count cannot be known until the whole string has been seen.
- Returning the character itself instead of its index, which is what the problem actually asks for.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string where every character is unique | Returns index 0 immediately. |
| A single character string | Trivially unique to itself. |

### Interview Tips

Point out explicitly why one pass alone cannot work: a character seen early might still repeat later, so its final count is only known once the whole string has been scanned.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this in one pass"**, think: explain clearly why counting genuinely requires seeing the whole string first, then the search is a necessary second pass.  
> If the interviewer says **"what if the input were streamed and could not be revisited"**, think: an ordered structure like a queue of candidates, removing entries as they are proven to repeat, is the standard streaming adaptation.  
> If the interviewer says **"what about non lowercase-letter alphabets"**, think: swap the fixed size array for a hash map, the two pass logic stays identical.

### Interview Follow-up Questions

- Why can this problem not be solved correctly in a single forward pass?
- How would you adapt this approach if s could contain any Unicode character, not just lowercase English letters?
- How would you solve this if the string arrived as a live stream of characters that could not be revisited?
- How would you find the k-th unique character instead of just the first one?
- How would you adapt this to find the first character that repeats exactly twice, rather than exactly once?

### Pattern Connections

- Valid Anagram, whose single pass counting is the direct ancestor of tallying characters here, though that problem never needed a second pass since it only checks totals, not positions.
- Longest Common Prefix, whose single running candidate replaced repeated pairwise comparison, a related "avoid recomputation" instinct applied differently here.
- Any problem needing both a value's total frequency and its earliest position, where a count-first, search-second two pass structure is the standard, reliable approach.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** count every character once in a first pass, then scan again in original order to find the first count of exactly 1.
- **Core Idea:** a character's true count is only knowable after the entire string has been read, so counting must fully finish before the search for the first unique character can begin.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** this problem genuinely requires two passes, one to establish complete counts, one to search in original order, since no single pass could know a character's final count in advance.
- **Interview Difficulty:** the two pass idea is simple and standard; clearly explaining why a single pass cannot work is the detail that shows real understanding.
- **One line memory trick:** count everything first, only then can you trust any single count while scanning in order.

---

# Practice in the code editor

## Problem

Given a string s, find the first non-repeating character in it and return its index. If it does not exist, return -1.

A character is non-repeating when it occurs exactly once in the whole string, not only among its neighbours. The first one is the non-repeating character with the smallest index. Indices are 0-based.

A simple way is to count every letter in one pass and then scan the string again to find the first position whose letter has a count of 1.

Input format: a single line containing the string s (lowercase English letters only).

Output format: print a single integer, the index of the first non-repeating character, or -1 if every character repeats.

## Examples

**Example 1**

```
Input:  s = "leetcode"
Output: 0
```

The character 'l' at index 0 is the first character that does not occur at any other index.
**Example 2**

```
Input:  s = "loveleetcode"
Output: 2
```

'l' and 'o' both appear more than once. 'v' at index 2 appears only once, so the answer is 2.
**Example 3**

```
Input:  s = "aabb"
Output: -1
```

Every character appears twice, so there is no non-repeating character.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Unlike some string problems, you genuinely need two passes here: a character's true count isn't knowable until the whole string has been read.

</details>

<details><summary>Hint 2</summary>

First, count how many times each character appears across the entire string.

</details>

<details><summary>Hint 3</summary>

Then scan the string again from the beginning, and return the index of the first character whose total count is exactly 1.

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
    // Print the index of the first non-repeating character in s, or -1 if
    // none exists.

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
        // Print the index of the first non-repeating character in s, or -1 if
        // none exists.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the index of the first non-repeating character in s, or -1 if
    # none exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the index of the first non-repeating character in s, or -1 if
// none exists.

```

## Sample test cases

**Test 1**

Input:

```
leetcode
```

Expected output:

```
0
```
**Test 2**

Input:

```
loveleetcode
```

Expected output:

```
2
```
**Test 3**

Input:

```
aabb
```

Expected output:

```
-1
```

