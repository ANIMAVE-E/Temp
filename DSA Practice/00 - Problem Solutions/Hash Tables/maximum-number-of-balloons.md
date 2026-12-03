# Maximum Number of Balloons

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: hash table, counting, strings · Category: Hash Tables

> Brute force to optimized: building balloons one at a time versus counting letters and taking a minimum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-balloons  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-balloons

## 1. Problem Statement

**Problem Summary:** Using each character of text at most once, find how many complete copies of the word "balloon" you can spell.

| Aspect | Detail |
|---|---|
| Input | A lowercase string text |
| Output | The maximum number of "balloon" words |
| Key Insight | The scarcest letter (relative to how many times balloon needs it) limits the answer |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Form as many copies of a word as possible" | Count letters with a frequency table |
| Each character used at most once | Divide available counts by required counts |
| The answer is limited by the scarcest resource | Take the minimum over letters |

---

## 3. Understand the Problem

Think of the letters in text as a pile of tiles. Each "balloon" consumes b, a, l, l, o, o, n. How many full words we can make depends on which letter runs out first. Letters that balloon needs twice (l and o) run out twice as fast, so we divide their counts by two.

> **Analogy: Baking With Limited Ingredients**
> 
> A cake needs 1 cup of flour, 2 eggs and 1 cup of sugar. If you have 5 cups of flour, 6 eggs and 10 cups of sugar, you can bake only 3 cakes because the eggs run out first (6 / 2). Letters are ingredients and "balloon" is the recipe.

---

## 4. Understand with Examples

### Example: text = "loonbalxballpoon"

Counts: b = 2, a = 2, l = 4, o = 4, n = 2. Copies allowed by each: 2, 2, 2, 2, 2. The minimum is 2.

### Example: text = "leetcode"

There is no 'b', so the minimum is 0.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Only the letters b, a, l, o and n matter.  
>   
> Observation 2: For each needed letter, the number of copies it supports is count / needed.  
>   
> Observation 3: The answer is the smallest of those values.

This turns the problem into one counting pass and a minimum of five numbers.

---

## 6. Brute Force Solution

Put all characters into a multiset. Repeatedly try to remove the seven letters of "balloon". Every time all seven removals succeed, count one balloon. Stop as soon as any letter is missing.

**python**

```python
from collections import Counter


def max_number_of_balloons(text):
    pool = Counter(text)
    count = 0
    while True:
        for ch in "balloon":
            if pool[ch] == 0:
                return count
            pool[ch] -= 1
        count += 1
```

**java**

```java
class Solution {
    public int maxNumberOfBalloons(String text) {
        int[] pool = new int[26];
        for (char ch : text.toCharArray()) pool[ch - 'a']++;
        int count = 0;
        while (true) {
            for (char ch : "balloon".toCharArray()) {
                if (pool[ch - 'a'] == 0) return count;
                pool[ch - 'a']--;
            }
            count++;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxNumberOfBalloons(string text) {
        vector<int> pool(26, 0);
        for (char ch : text) pool[ch - 'a']++;
        int count = 0;
        string word = "balloon";
        while (true) {
            for (char ch : word) {
                if (pool[ch - 'a'] == 0) return count;
                pool[ch - 'a']--;
            }
            count++;
        }
    }
};
```

### Why the code is written this way

- The pool records how many of each letter remain.
- Each loop iteration tries to spend one full word worth of letters.
- Returning on the first missing letter means the last word was not completed, so it is not counted.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n + 7 * answer), which is O(n) since the answer is at most n / 7.  
> **Space:** O(1) for 26 counters.

**Limitation:** it simulates every balloon one by one. The final answer is just a minimum of five divisions, which needs no simulation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> After counting letters, compute directly how many words each letter allows: b / 1, a / 1, l / 2, o / 2, n / 1. The smallest of these is the answer, because that letter runs out first and every other letter has enough for that many words.

A frequency count plus a minimum gives the answer without simulating.

---

## 9. Optimized Solution

### Dry run for text = "nlaebolko"

| Letter | Count in text | Needed per word | Words supported |
|---|---|---|---|
| b | 1 | 1 | 1 |
| a | 1 | 1 | 1 |
| l | 2 | 2 | 1 |
| o | 2 | 2 | 1 |
| n | 1 | 1 | 1 |
| answer |  |  | min = 1 |

**python**

```python
from collections import Counter


def max_number_of_balloons(text):
    c = Counter(text)
    return min(c["b"], c["a"], c["l"] // 2, c["o"] // 2, c["n"])
```

**java**

```java
class Solution {
    public int maxNumberOfBalloons(String text) {
        int[] c = new int[26];
        for (char ch : text.toCharArray()) c[ch - 'a']++;
        int ans = Math.min(c['b' - 'a'], c['a' - 'a']);
        ans = Math.min(ans, c['l' - 'a'] / 2);
        ans = Math.min(ans, c['o' - 'a'] / 2);
        ans = Math.min(ans, c['n' - 'a']);
        return ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxNumberOfBalloons(string text) {
        vector<int> c(26, 0);
        for (char ch : text) c[ch - 'a']++;
        return min({c['b' - 'a'], c['a' - 'a'], c['l' - 'a'] / 2, c['o' - 'a'] / 2, c['n' - 'a']});
    }
};
```

### Why This Works

To make k words we need at least k of b, a and n, and at least 2k of l and o. The largest k that satisfies all five requirements is exactly the minimum of count[b], count[a], count[l] / 2, count[o] / 2 and count[n].

> **Time and Space Complexity**
> 
> **Time:** O(n) to count, then O(1).  
> **Space:** O(1), a fixed array of 26 counters.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Simulate one balloon at a time | O(n) | O(1) | Works, but more code than needed. |
| Count and take the minimum | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

"How many copies can I build" problems reduce to counting what you have, dividing by what one copy needs, and taking the minimum over all ingredients.

### Common Mistakes

- Forgetting that l and o are needed twice.
- Using count[l] instead of count[l] / 2.
- Counting letters that "balloon" does not use.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A missing letter | The answer is 0. |
| Exactly "balloon" | The answer is 1. |
| Many extra letters | They do not matter; only the five needed letters count. |

### Interview Tips

Generalise out loud: for any target word, compute needed counts from the word itself and the answer is min over letters of have / need. Interviewers like seeing the general rule.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the target word is given as input too"**, think: count both strings and take the minimum of have[c] / need[c] over the letters c of the target.

### Interview Follow-up Questions

- How would you solve it for any target word?
- What if text is a stream and you must answer after each new character?
- How many extra letters would you need to form one more balloon?

### Pattern Connections

- Rearrange Characters to Make Target String (the general version).
- Ransom Note (can one copy be built).
- Find Words That Can Be Formed by Characters.

> **Complexity Summary**
> 
> Both approaches are linear; counting and taking a minimum is the shortest O(n) time, O(1) space solution.

---

## 12. Final Summary

- **Pattern:** frequency counting.
- **Formula:** min(b, a, l / 2, o / 2, n).
- **Why:** the scarcest ingredient limits the count.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given a string text, you want to use the characters of text to form as many instances of the word "balloon" as possible.

You can use each character in text at most once. Return the maximum number of instances that can be formed.

The word "balloon" needs one 'b', one 'a', two 'l', two 'o' and one 'n'.

Input format: one line containing the string text.

Output format: a single integer, the maximum number of times "balloon" can be formed.

## Examples

**Example 1**

```
Input:  text = "nlaebolko"
Output: 1
```

The letters b, a, l, l, o, o and n are all present once or more, which is enough for one "balloon".
**Example 2**

```
Input:  text = "loonbalxballpoon"
Output: 2
```

There are 2 b, 2 a, 4 l, 4 o and 2 n, enough for two copies.
**Example 3**

```
Input:  text = "leetcode"
Output: 0
```

There is no 'b' at all, so not even one "balloon" can be formed.

## Constraints

- `1 <= text.length <= 10^4`
- `text consists of lowercase English letters only.`

## Hints

<details><summary>Hint 1</summary>

Count how many times each letter appears.

</details>

<details><summary>Hint 2</summary>

Each "balloon" uses l and o twice, so divide those counts by 2.

</details>

<details><summary>Hint 3</summary>

The answer is the minimum of count[b], count[a], count[l] / 2, count[o] / 2 and count[n].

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
nlaebolko
```

Expected output:

```
1
```
**Test 2**

Input:

```
loonbalxballpoon
```

Expected output:

```
2
```
**Test 3**

Input:

```
leetcode
```

Expected output:

```
0
```

