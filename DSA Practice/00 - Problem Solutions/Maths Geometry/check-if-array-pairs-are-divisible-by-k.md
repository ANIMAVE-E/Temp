# Check If Array Pairs Are Divisible by k

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: arrays, hashing, counting, math · Category: Maths Geometry

> Brute force to optimized: greedily searching for a partner for every element versus counting remainders.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/check-if-array-pairs-are-divisible-by-k  
Code editor: https://algorithmxlr8.io/solve-dsa/check-if-array-pairs-are-divisible-by-k

## 1. Problem Statement

**Problem Summary:** Decide whether an even length array can be split into pairs so that the sum of every pair is a multiple of k.

| Aspect | Detail |
|---|---|
| Input | An even length array arr (values may be negative) and an integer k |
| Output | true if such a pairing exists, otherwise false |
| Key Insight | Remainder r must pair with remainder k - r, so their counts must match |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sum divisible by k" | Work with remainders modulo k |
| "Divide into pairs" | Count how many values need each kind of partner |
| Negative values | Normalize remainders to the range 0..k - 1 |

---

## 3. Understand the Problem

(a + b) is divisible by k exactly when (a mod k + b mod k) is 0 or k. So the actual values do not matter, only their remainders. A value with remainder 0 needs a partner with remainder 0. A value with remainder r between 1 and k - 1 needs a partner with remainder k - r. The question becomes whether every remainder class can be matched with its complementary class.

> **Analogy: Matching Puzzle Pieces**
> 
> Think of each remainder r as a puzzle piece with a tab of size r that only fits a slot of size k - r. You can complete the puzzle only if there are as many tab r pieces as slot k - r pieces. Pieces of size 0 (and size k / 2 when k is even) fit each other, so they just need to come in an even number.

---

## 4. Understand with Examples

### Example: arr = [1,2,3,4,5,10,6,7,8,9], k = 5

Remainders are 1,2,3,4,0,0,1,2,3,4. Two zeros pair together, the two 1s match the two 4s and the two 2s match the two 3s. The answer is true.

### Example: arr = [1,2,3,4,5,6], k = 10

Remainder 1 needs a 9, remainder 2 needs an 8, and so on. No value has remainder 9, so 1 cannot be paired. The answer is false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: In Java and C++ a negative x gives a negative x % k, so use ((x % k) + k) % k.  
>   
> Observation 2: Values with remainder r are interchangeable: any of them can take any partner with remainder k - r.  
>   
> Observation 3: So a pairing exists if and only if cnt[0] is even, cnt[k / 2] is even when k is even, and cnt[r] == cnt[k - r] for every other r.

One pass to count remainders and one pass over 1..k / 2 to compare them answers the question in O(n + k).

---

## 6. Brute Force Solution

Go through the elements from left to right. For each element that is not yet used, search the rest of the array for an unused partner whose sum with it is divisible by k. If no partner exists, return false; otherwise mark both as used.

**python**

```python
def can_arrange(arr, k):
    n = len(arr)
    used = [False] * n
    for i in range(n):
        if used[i]:
            continue
        used[i] = True
        found = False
        for j in range(i + 1, n):
            if not used[j] and (arr[i] + arr[j]) % k == 0:
                used[j] = True
                found = True
                break
        if not found:
            return False
    return True
```

**java**

```java
class Solution {
    public boolean canArrange(int[] arr, int k) {
        int n = arr.length;
        boolean[] used = new boolean[n];
        for (int i = 0; i < n; i++) {
            if (used[i]) continue;
            used[i] = true;
            boolean found = false;
            for (int j = i + 1; j < n; j++) {
                if (!used[j] && ((long) arr[i] + arr[j]) % k == 0) {
                    used[j] = true;
                    found = true;
                    break;
                }
            }
            if (!found) return false;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canArrange(vector<int>& arr, int k) {
        int n = arr.size();
        vector<bool> used(n, false);
        for (int i = 0; i < n; i++) {
            if (used[i]) continue;
            used[i] = true;
            bool found = false;
            for (int j = i + 1; j < n; j++) {
                if (!used[j] && ((long long) arr[i] + arr[j]) % k == 0) {
                    used[j] = true;
                    found = true;
                    break;
                }
            }
            if (!found) return false;
        }
        return true;
    }
};
```

### Why the code is written this way

- Greedy pairing is safe: all candidates with the right remainder are interchangeable, so taking the first one never blocks a pairing that would otherwise exist.
- The sum is computed in a 64 bit type because two values of 10^9 overflow a 32 bit int.
- A sum divisible by k has remainder 0 even when it is negative, so the check works for negative values too.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2).  
> **Space:** O(n) for the used flags.

**Limitation:** for n = 10^5 this is up to 5 * 10^9 sum checks. All the scanning only rediscovers how many values of each remainder there are.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since only remainders matter, count them once. Build cnt[r] for r = ((x % k) + k) % k. Remainder 0 values pair among themselves, so cnt[0] must be even. For r from 1 to k / 2: if r == k - r (k even and r = k / 2) the values pair among themselves, so cnt[r] must be even; otherwise every value with remainder r needs one with remainder k - r and vice versa, so cnt[r] must equal cnt[k - r].

Counting remainders turns the pairing search into O(k) count comparisons after one O(n) pass.

---

## 9. Optimized Solution

### Dry run for arr = [1,2,3,4,5,10,6,7,8,9], k = 5

| Step | Detail | Result |
|---|---|---|
| Remainders | 1, 2, 3, 4, 0, 0, 1, 2, 3, 4 |  |
| Counts | cnt[0] = 2, cnt[1] = 2, cnt[2] = 2, cnt[3] = 2, cnt[4] = 2 |  |
| r = 0 | cnt[0] = 2 is even | ok |
| r = 1 | cnt[1] = 2 and cnt[4] = 2 | ok |
| r = 2 | cnt[2] = 2 and cnt[3] = 2 | ok |
| Answer | every check passed | true |

**python**

```python
def can_arrange(arr, k):
    cnt = [0] * k
    for x in arr:
        cnt[x % k] += 1
    if cnt[0] % 2 != 0:
        return False
    for r in range(1, k // 2 + 1):
        if r == k - r:
            if cnt[r] % 2 != 0:
                return False
        elif cnt[r] != cnt[k - r]:
            return False
    return True
```

**java**

```java
class Solution {
    public boolean canArrange(int[] arr, int k) {
        int[] cnt = new int[k];
        for (int x : arr) cnt[((x % k) + k) % k]++;
        if (cnt[0] % 2 != 0) return false;
        for (int r = 1; r <= k / 2; r++) {
            if (r == k - r) {
                if (cnt[r] % 2 != 0) return false;
            } else if (cnt[r] != cnt[k - r]) {
                return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canArrange(vector<int>& arr, int k) {
        vector<int> cnt(k, 0);
        for (int x : arr) cnt[((x % k) + k) % k]++;
        if (cnt[0] % 2 != 0) return false;
        for (int r = 1; r <= k / 2; r++) {
            if (r == k - r) {
                if (cnt[r] % 2 != 0) return false;
            } else if (cnt[r] != cnt[k - r]) {
                return false;
            }
        }
        return true;
    }
};
```

### Why This Works

A pair sums to a multiple of k exactly when its remainders add up to 0 or k, so remainder 0 pairs with 0, k / 2 pairs with k / 2, and r pairs with k - r. If a valid pairing exists, it matches the remainder r values one to one with the remainder k - r values, so those counts are equal, and the self paired classes have even counts. Conversely, if the counts satisfy these rules we can build the pairing class by class, so the conditions are both necessary and sufficient. In Python x % k is already non negative; in Java and C++ adding k fixes negative remainders.

> **Time and Space Complexity**
> 
> **Time:** O(n + k).  
> **Space:** O(k) for the remainder counts.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every pairing with backtracking | Exponential | O(n) | Never. |
| Greedy partner search | O(n^2) | O(n) | Good to explain, too slow for 10^5. |
| Count remainders | O(n + k) | O(k) | Recommended. |

---

## 11. Key Takeaways

Whenever a condition is about sums divisible by k, replace values by their remainders and count them. Pair r with k - r and treat 0 and k / 2 as special classes that pair with themselves.

### Common Mistakes

- Using x % k directly in Java or C++ for negative x, which gives a negative index.
- Forgetting that remainder 0 values must pair with each other, so their count must be even.
- Handling r = k / 2 like other classes; comparing cnt[k / 2] with itself is always true but an odd count cannot be paired.
- Overflowing a 32 bit int when adding two values near 10^9 in the brute force.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 1 | Always true, every sum is divisible by 1. |
| All values have remainder 0 | true, since n is even. |
| k even and an odd number of k / 2 remainders | false. |
| Negative values such as [-10, 10] with k = 2 | true, the remainders are both 0. |

### Interview Tips

Explain the three remainder classes (0, k / 2 and complementary pairs) out loud before coding. Then mention the negative remainder fix, because it is the bug interviewers most often look for in Java and C++.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count the pairs with sum divisible by k"**, think: the same remainder counts, combined as cnt[r] * cnt[k - r] plus cnt[0] choose 2 and cnt[k / 2] choose 2.

### Interview Follow-up Questions

- How would you count all pairs (i, j) whose sum is divisible by k?
- How would you return the actual pairs?
- What if each group had to have three elements instead of two?

### Pattern Connections

- Pairs of Songs With Total Durations Divisible by 60 (remainder complements).
- Subarray Sums Divisible by K (prefix sums with remainders).
- Two Sum (finding a complement with a hash map).

> **Complexity Summary**
> 
> Greedy partner search is O(n^2); counting remainders is O(n + k) time with O(k) space.

---

## 12. Final Summary

- **Pattern:** counting remainders modulo k.
- **Rule:** cnt[0] even, cnt[k / 2] even, cnt[r] == cnt[k - r].
- **Watch out:** normalize negative remainders.
- **Time:** O(n + k); **Space:** O(k).

---

# Practice in the code editor

## Problem

Given an array of integers arr of even length n and an integer k.

We want to divide the array into exactly n / 2 pairs such that the sum of each pair is divisible by k.

Return true if you can find a way to do that or false otherwise.

Every element must belong to exactly one pair. Values can be negative, and a sum is divisible by k when the remainder of the sum divided by k is 0 (for example -10 + 10 = 0 is divisible by every k).

Input format: the first line is n, the second line has the n values of arr and the third line is k.

Output format: print true if arr can be divided into n / 2 pairs whose sums are all divisible by k, otherwise false.

## Examples

**Example 1**

```
Input:  arr = [1,2,3,4,5,10,6,7,8,9], k = 5
Output: true
```

Pairs are (1,9),(2,8),(3,7),(4,6) and (5,10).
**Example 2**

```
Input:  arr = [1,2,3,4,5,6], k = 7
Output: true
```

Pairs are (1,6),(2,5) and (3,4).
**Example 3**

```
Input:  arr = [1,2,3,4,5,6], k = 10
Output: false
```

You can try all possible pairs to see that there is no way to divide arr into 3 pairs each with sum divisible by 10.

## Constraints

- `arr.length == n`
- `1 <= n <= 10^5`
- `n is even.`
- `-10^9 <= arr[i] <= 10^9`
- `1 <= k <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Only the remainder of each value modulo k matters. Make negative remainders non negative.

</details>

<details><summary>Hint 2</summary>

A value with remainder r must be paired with a value with remainder k - r, and remainder 0 pairs with remainder 0.

</details>

<details><summary>Hint 3</summary>

Count the remainders: cnt[0] must be even, and cnt[r] must equal cnt[k - r] for every other r (when 2r = k, cnt[r] must be even).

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
10
1 2 3 4 5 10 6 7 8 9
5
```

Expected output:

```
true
```
**Test 2**

Input:

```
6
1 2 3 4 5 6
7
```

Expected output:

```
true
```
**Test 3**

Input:

```
6
1 2 3 4 5 6
10
```

Expected output:

```
false
```

