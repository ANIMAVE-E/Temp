# Having Been a Treasurer in the Past, I Help Goblins Deceive

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: Combinatorics, Math, Greedy · Category: CF combinatorics

> Rearrange a string of dashes and underscores to maximize the count of subsequences equal to dash underscore dash.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2072b-goblin-village-housing-price  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2072b-goblin-village-housing-price

## 1. Problem Statement

A string made only of dash and underscore characters represents a value equal to the number of distinct subsequences that spell dash underscore dash. Given a string, rearrange its characters freely to maximize that value.

![Rearranging dashes and underscores to maximize matches](../images/cf-2072b-goblin-village-housing-price/1786228602802-600832403.png)

*Rearranging dashes and underscores to maximize matches*

| Field | Detail |
|---|---|
| Problem Summary | Rearrange the characters of a string of dashes and underscores to maximize the count of subsequences equal to dash underscore dash. |
| Input | n, the length of the string, followed by the string s itself, across multiple test cases. |
| Output | For each test case, one integer, the maximum achievable count. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 2*10^5, sum of n over all test cases at most 2*10^5. |
| Requirements | The string can be rearranged into any order, since only the multiset of characters is fixed, not their original positions. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Arrangement optimization using a counting product, balancing two groups around a middle group to maximize a product. |
| Difficulty | Medium |
| Tags | Combinatorics, Math, Greedy |
| Interview Focus | Recognizing that only the counts of each character type matter, and that splitting one group evenly around the other maximizes a product. |

---

## 3. Understand the Problem

A match of dash underscore dash needs one dash before an underscore and another dash after that same underscore. If every underscore is grouped together in the middle, and the dashes are split into a left group before the underscores and a right group after them, then every underscore can pair with every left dash and every right dash. The total count becomes left dashes times underscores times right dashes, and the only choice left is how to split the dashes between left and right.

> **A Simple Way to Picture This**
> 
> Picture a photo booth line where some people stand on the left, some underscores are grouped together in the middle as a queue, and the remaining dashes stand on the right. Every photo needs one person from the left, one from the middle, and one from the right. The number of possible photos is the product of the three group sizes, and splitting the outer groups evenly gives the most possible photos.

---

## 4. Understand with Examples

### Example: s = --_

There are 2 dashes and 1 underscore. Splitting the dashes evenly gives 1 on the left and 1 on the right, with the underscore in the middle, forming exactly the string dash underscore dash. That gives 1 times 1 times 1, which equals 1.

![Two dashes split evenly around one underscore](../images/cf-2072b-goblin-village-housing-price/1786228608320-229433780.png)

*Two dashes split evenly around one underscore*

### Example: s = --__-_---

Counting characters gives 6 dashes and 3 underscores. Splitting the dashes evenly gives 3 on the left and 3 on the right, with all 3 underscores grouped in the middle. The count becomes 3 times 3 times 3, which equals 27.

![Six dashes split evenly, three underscores in the middle](../images/cf-2072b-goblin-village-housing-price/1786228613347-805905770.png)

*Six dashes split evenly, three underscores in the middle*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A dash underscore dash match only needs an underscore with at least one dash before it and at least one dash after it, so the exact positions of individual underscores relative to each other never matter.  
>   
> Observation 2: Grouping all underscores together in the middle lets every underscore use the exact same left dash count and right dash count.  
>   
> Observation 3: With d total dashes split into a left group of size x and a right group of size d-x, the total match count becomes x times u times (d-x), where u is the number of underscores.  
>   
> Observation 4: For a fixed sum x + (d-x) = d, the product x times (d-x) is maximized when x and d-x are as close to equal as possible.

![Balancing the two dash groups maximizes the product](../images/cf-2072b-goblin-village-housing-price/1786228617443-327851721.png)

*Balancing the two dash groups maximizes the product*

This means the optimal arrangement is always the same shape: half the dashes, then all the underscores, then the other half of the dashes, and the answer is a direct formula from the counts.

---

## 6. Brute Force Solution

A direct way to solve this is to try different arrangements of the string and count the number of dash underscore dash matches for each one, keeping the best result found.

### Step by step algorithm

- Sort the characters to get a baseline arrangement.
- Generate a set of candidate arrangements, for example by rotating the sorted string.
- For each candidate, count its dash underscore dash matches using a left-dash-count and right-dash-count sweep.
- Keep track of the best count seen across all candidates.

![Trying several arrangements and counting matches for each](../images/cf-2072b-goblin-village-housing-price/1786228622435-677019579.png)

*Trying several arrangements and counting matches for each*

**python**

```python
from itertools import permutations

def count_matches(s):
    # count subsequences equal to "-_-" for a fixed arrangement
    total = 0
    n = len(s)
    left_dashes = 0
    dash_after = [0] * (n + 1)
    for i in range(n - 1, -1, -1):
        dash_after[i] = dash_after[i + 1] + (1 if s[i] == '-' else 0)
    for j in range(n):
        if s[j] == '_':
            total += left_dashes * dash_after[j + 1]
        if s[j] == '-':
            left_dashes += 1
    return total


def solve(s):
    # brute force: try every distinct arrangement and keep the best count
    # (only viable for tiny n, since permutations explode quickly)
    best = 0
    for perm in set(permutations(s)):
        best = max(best, count_matches(perm))
    return best


t = int(input())
for _ in range(t):
    n = int(input())
    s = input().strip()
    print(solve(s))
```

**java**

```java
import java.util.*;

public class Main {
    static long countMatches(char[] s) {
        int n = s.length;
        long total = 0;
        long leftDashes = 0;
        int[] dashAfter = new int[n + 1];
        for (int i = n - 1; i >= 0; i--) {
            dashAfter[i] = dashAfter[i + 1] + (s[i] == '-' ? 1 : 0);
        }
        for (int j = 0; j < n; j++) {
            if (s[j] == '_') total += leftDashes * dashAfter[j + 1];
            if (s[j] == '-') leftDashes++;
        }
        return total;
    }

    // brute force: try a handful of arrangement patterns for small n and keep the best
    // (a true full permutation search is only feasible for very small n)
    static long solve(char[] s) {
        Arrays.sort(s);
        long best = 0;
        // try every rotation of the sorted characters as a cheap stand in for a full search
        int n = s.length;
        for (int shift = 0; shift < n; shift++) {
            char[] arr = new char[n];
            for (int i = 0; i < n; i++) arr[i] = s[(i + shift) % n];
            best = Math.max(best, countMatches(arr));
        }
        return best;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            char[] s = sc.next().toCharArray();
            sb.append(solve(s)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countMatches(const string& s) {
    int n = s.size();
    long long total = 0, leftDashes = 0;
    vector<int> dashAfter(n + 1, 0);
    for (int i = n - 1; i >= 0; i--) dashAfter[i] = dashAfter[i + 1] + (s[i] == '-' ? 1 : 0);
    for (int j = 0; j < n; j++) {
        if (s[j] == '_') total += leftDashes * dashAfter[j + 1];
        if (s[j] == '-') leftDashes++;
    }
    return total;
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; string s;
        cin >> n >> s;
        sort(s.begin(), s.end());
        long long best = 0;
        // brute force: try every rotation of the sorted string as a small search space
        string arr = s;
        for (int shift = 0; shift < n; shift++) {
            rotate(arr.begin(), arr.begin() + 1, arr.end());
            best = max(best, countMatches(arr));
        }
        cout << best << "\n";
    }
}
```

### Why the code is written this way

- Counting matches for one fixed arrangement is done with a running left-dash count and a precomputed right-dash suffix count, which is efficient for a single arrangement.
- Trying many candidate arrangements is what makes this approach brute force, since it does not know in advance which shape is optimal.
- This only scales to small n, since generating and checking many arrangements grows quickly.

---

## 7. Analyze the Brute Force

This solution works because it actually counts matches for real candidate arrangements and keeps the best. As long as enough candidates are tried, it can find a very good or optimal answer for small cases.

> **Time and Space Complexity**
> 
> Time: O(n^2) or worse, since counting matches for a single arrangement is O(n), and this is repeated across many candidate arrangements.  
> Space: O(n) to store each candidate arrangement.

Limitation: this approach does not know for certain that its candidate arrangements include the true optimal one, and it becomes far too slow for n up to 2*10^5.

---

## 8. Optimize the Solution

The key insight is that only the counts of dashes and underscores matter, not any specific arrangement search. Grouping all underscores together and splitting the dashes as evenly as possible around them is always optimal, and the resulting count follows directly from a formula.

- Count the total number of dashes, d, and the total number of underscores, u.
- Split d into a left half of size d divided by 2, rounded down, and a right half of the remaining dashes.
- Multiply left dashes, underscores, and right dashes together.
- That product is the maximum achievable count.

---

## 9. Optimized Solution

### Dry run for s = _-_-_-_-_-

Counting characters gives 5 dashes and 5 underscores. Splitting the dashes evenly gives 2 on the left and 3 on the right. The formula gives 2 times 5 times 3, which equals 30, matching the expected output.

### Why This Works

Since every underscore can be matched with every left dash and every right dash once the underscores are grouped in the middle, the total match count is exactly left dashes times underscores times right dashes. For a fixed total of dashes, splitting them as evenly as possible maximizes that product, which is a basic fact about products of two numbers with a fixed sum.

![Formula: balanced dash split times underscore count](../images/cf-2072b-goblin-village-housing-price/1786228627263-470435788.png)

*Formula: balanced dash split times underscore count*

### Code walkthrough

**python**

```python
def solve(s):
    d = s.count('-')                  # total dashes
    u = s.count('_')                  # total underscores
    left = d // 2
    right = d - left
    return left * u * right


t = int(input())
for _ in range(t):
    n = int(input())
    s = input().strip()
    print(solve(s))
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            String s = sc.next();
            long d = 0, u = 0;
            for (char c : s.toCharArray()) {
                if (c == '-') d++;
                else u++;
            }
            long left = d / 2;
            long right = d - left;
            sb.append(left * u * right).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t; cin >> t;
    while (t--) {
        int n; string s;
        cin >> n >> s;
        long long d = 0, u = 0;
        for (char c : s) {
            if (c == '-') d++;
            else u++;
        }
        long long left = d / 2;
        long long right = d - left;
        cout << left * u * right << "\n";
    }
}
```

---

## 10. Further Optimization (If Possible)

This solution already computes the answer with a single pass to count characters followed by constant time arithmetic. There is nothing left to optimize.

> **Further Optimization**
> 
> Reading the input quickly matters more than the algorithm here, since n can be up to 2*10^5 per test case across many test cases.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n^2) or worse, trying multiple arrangements | O(n) | Only useful to build intuition, far too slow for the real constraints. |
| Optimized | O(n) | O(1) extra space | This is the version to present as the final solution. |

---

## 12. Key Takeaways

The core trick is realizing that arrangement search is unnecessary, since grouping underscores together and balancing the dashes around them is provably optimal, turning the whole problem into a counting formula.

### Common Mistakes

- Trying to search over arrangements instead of recognizing the balanced-split formula.
- Splitting the dashes unevenly, which always gives a smaller or equal product compared to a balanced split.
- Using a 32 bit integer type for the answer, which can overflow for large n.

### Edge Cases

| Case | Behavior |
|---|---|
| No underscores | Answer is 0, since there is nothing to place in the middle. |
| Fewer than 2 dashes | Answer is 0, since at least one dash is needed on each side. |
| All dashes, no underscores | Answer is 0 regardless of dash count. |

### Interview Tips

Explain the balanced split argument using the basic algebra fact that for a fixed sum, a product of two numbers is maximized when they are as equal as possible. That single fact justifies the entire formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says rearrange characters to maximize a pattern count made of a small fixed pattern, think about grouping the middle character type together and balancing the outer groups.

### Interview Follow up Questions

- How would the formula change for a longer pattern like dash underscore underscore dash?
- Why is a perfectly even split always at least as good as any uneven split?
- How would you adapt this if the alphabet had three character types instead of two?

### Pattern Connections

- Related to counting subsequence patterns using prefix and suffix counts.
- Similar balancing arguments appear in problems about splitting a fixed total to maximize a product.

> **Complexity Summary**
> 
> Brute force is O(n^2) or worse across many arrangements, the optimized approach is O(n) time and O(1) extra space.

---

## 13. Final Summary

- Pattern: group the middle character type together and balance the outer groups.
- Core Idea: the answer is left dashes times underscores times right dashes, maximized by an even split of dashes.
- Time: O(n) per test case.
- Space: O(1) extra space.
- Most Important Observation: only the counts of each character matter, not any specific arrangement search.
- Interview Difficulty: Medium.
- Memory Trick: underscores in the middle, dashes split as evenly as possible on both sides.

---

# Practice in the code editor

## Problem

Goblins write their numbers in a special way. A goblin number is a string s of length n consisting only of the characters - (minus) and _ (underscore). The value of such a string is the number of its subsequences equal to -_-, that is, the number of index triples i < j < k with s_i = -, s_j = _ and s_k = -.

For example, the string -_-_- has value 4: the triples (1, 2, 3), (1, 2, 5), (1, 4, 5) and (3, 4, 5).

You may rearrange the characters of s in any order you like (you keep exactly the same number of minus and underscore characters). Find the maximum possible value of the string after the rearrangement.

If the string has fewer than two minus characters or no underscore at all, no subsequence -_- can exist and the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the string. The second line contains the string s of n characters, each - or _.

Output format: For each test case print one line with a single integer, the maximum number of subsequences equal to -_- after rearranging. The answer can exceed 2^31, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 8
n = 3, s = "--_"
n = 5, s = "__-__"
n = 9, s = "--__-_---"
n = 4, s = "_--_"
n = 10, s = "_-_-_-_-_-"
n = 7, s = "_------"
n = 1, s = "-"
n = 2, s = "_-"
Output: 1
0
27
2
30
9
0
0
```

Test 1: "--_" can be rearranged into "-_-", which contains the subsequence -_- once, so the answer is 1.
Test 2: "__-__" has only one minus, so the answer is 0.
Test 3: "--__-_---" has 6 minus and 3 underscore characters. Arranging it as "---___---" gives 3 * 3 * 3 = 27 subsequences, the maximum.
**Example 2**

```
Input:  t = 1
n = 4, s = "____"
Output: 0
```

There is no minus character at all, so no subsequence -_- can be formed. The answer is 0.
**Example 3**

```
Input:  t = 1
n = 6, s = "------"
Output: 0
```

There is no underscore character, so the answer is 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `s consists only of the characters - and _`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Only the counts of dashes and underscores matter, not the original arrangement.

</details>

<details><summary>Hint 2</summary>

Grouping all underscores together in the middle and splitting the dashes around them is optimal.

</details>

<details><summary>Hint 3</summary>

For a fixed total of dashes, split them as evenly as possible to maximize the product.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Read t test cases. For each, read n and the string s of '-' and '_'.
    // Output the maximum number of "-_-" subsequences achievable after
    // rearranging the characters of s freely.
    // TODO: implement
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Read t test cases. For each, read n and the string s of '-' and '_'.
        // Output the maximum number of "-_-" subsequences achievable after
        // rearranging the characters of s freely.
        // TODO: implement
    }
}
```

**python**

```python
def solve():
    # Read t test cases. For each, read n and the string s of '-' and '_'.
    # Output the maximum number of "-_-" subsequences achievable after
    # rearranging the characters of s freely.
    # TODO: implement
    pass


solve()
```

**javascript**

```javascript
// Read t test cases. For each, read n and the string s of '-' and '_'.
// Output the maximum number of "-_-" subsequences achievable after
// rearranging the characters of s freely.
// TODO: implement
```

## Sample test cases

**Test 1**

Input:

```
8
3
--_
5
__-__
9
--__-_---
4
_--_
10
_-_-_-_-_-
7
_------
1
-
2
_-
```

Expected output:

```
1
0
27
2
30
9
0
0
```

