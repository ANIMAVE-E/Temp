# Ones and Zeroes

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: dynamic programming, knapsack, strings · Category: Dynamic Programming

> Brute force to optimized: trying every choice of strings with recursion versus a two dimensional 0/1 knapsack table over the zero and one budgets.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/ones-and-zeroes  
Code editor: https://algorithmxlr8.io/solve-dsa/ones-and-zeroes

## 1. Problem Statement

**Problem Summary:** Each binary string costs its number of zeros and its number of ones. With a budget of at most m zeros and n ones in total, pick as many strings as possible, each at most once, and return how many you picked.

| Aspect | Detail |
|---|---|
| Input | Up to 600 binary strings, and budgets m and n between 1 and 100 |
| Output | The size of the largest subset whose zeros total at most m and ones total at most n |
| Key Insight | It is a 0/1 knapsack where every item has two weights (zeros, ones) and a value of 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Largest subset" under limits, each item used once | 0/1 knapsack |
| Two separate limits, m zeros and n ones | A two dimensional capacity table dp[i][j] |
| Only the counts of 0 and 1 in each string matter | Reduce each string to a pair (zeros, ones) first |

---

## 3. Understand the Problem

The order of characters inside a string does not matter, only how many zeros and ones it has. So turn every string into a pair (z, o). Now we have items with two costs each, two budgets m and n, and we want to pick as many items as possible without exceeding either budget. Picking the strings with the fewest characters first does not always work, because a string can be short but use the scarce kind of digit. This is the classic 0/1 knapsack, just with two capacities instead of one.

> **Analogy: Packing with Two Limits**
> 
> You are packing for a flight where the airline limits both the weight and the volume of your bag, and you want to bring as many items as possible. A heavy small item and a light bulky item compete for different limits, so you cannot just sort by one of them. You have to keep track of the best count for every combination of weight used and volume used.

---

## 4. Understand with Examples

### Example: strs = ["10","0001","111001","1","0"], m = 5, n = 3

The costs are (1,1), (3,1), (2,4), (0,1), (1,0). Picking "10", "0001", "1" and "0" uses 5 zeros and 3 ones exactly, so 4 strings fit. "111001" alone needs 4 ones, which is more than 3.

### Example: strs = ["10","0","1"], m = 1, n = 1

"0" and "1" together use one zero and one one, giving 2. Picking "10" uses both budgets at once and leaves room for nothing else.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Only the counts (zeros, ones) of a string matter, so the strings can be replaced by pairs.  
>   
> Observation 2: For every string we either take it or leave it, and taking it reduces both budgets, which is exactly 0/1 knapsack.  
>   
> Observation 3: The best result for budgets (i, j) after looking at the first k strings depends only on the results for the first k - 1 strings, so one 2D table updated in reverse order is enough.

So we keep dp[i][j], the largest subset that fits in i zeros and j ones, and for each string update it from the largest budgets down to the smallest.

---

## 6. Brute Force Solution

Recursively decide for each string, in order, whether to take it or skip it, while tracking how many zeros and ones are still allowed. A string can be taken only if it fits in both remaining budgets. Return the largest count over all choices.

**python**

```python
def find_max_form(strs, m, n):
    def best(i, zeros, ones):
        if i == len(strs):
            return 0
        result = best(i + 1, zeros, ones)
        z = strs[i].count("0")
        o = len(strs[i]) - z
        if z <= zeros and o <= ones:
            result = max(result, 1 + best(i + 1, zeros - z, ones - o))
        return result

    return best(0, m, n)
```

**java**

```java
class Solution {
    private int best(String[] strs, int i, int zeros, int ones) {
        if (i == strs.length) return 0;
        int result = best(strs, i + 1, zeros, ones);
        int z = 0;
        for (char ch : strs[i].toCharArray()) if (ch == '0') z++;
        int o = strs[i].length() - z;
        if (z <= zeros && o <= ones) result = Math.max(result, 1 + best(strs, i + 1, zeros - z, ones - o));
        return result;
    }

    public int findMaxForm(String[] strs, int m, int n) {
        return best(strs, 0, m, n);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int best(vector<string>& strs, int i, int zeros, int ones) {
        if (i == (int)strs.size()) return 0;
        int result = best(strs, i + 1, zeros, ones);
        int z = count(strs[i].begin(), strs[i].end(), '0');
        int o = strs[i].size() - z;
        if (z <= zeros && o <= ones) result = max(result, 1 + best(strs, i + 1, zeros - z, ones - o));
        return result;
    }
public:
    int findMaxForm(vector<string>& strs, int m, int n) {
        return best(strs, 0, m, n);
    }
};
```

### Why the code is written this way

- Skipping is always allowed, so it is tried first.
- Taking a string is allowed only when both its zero count and its one count fit in what is left.
- Every subset corresponds to one sequence of take or skip decisions, so the maximum over all of them is the answer.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^L * K), where L is the number of strings and K the string length, since every subset may be explored.  
> **Space:** O(L) for the recursion stack.

**Limitation:** with 600 strings there are 2^600 subsets. The state (i, zeros, ones) only has 600 * 101 * 101 values, so the recursion keeps solving the same states again and again.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The answer of best(i, zeros, ones) depends only on those three numbers, so memoizing it gives O(L * m * n) time and space. Going bottom up, we notice that the table for the first k strings is built only from the table for the first k - 1 strings. So we keep a single table dp[i][j] = the largest subset that uses at most i zeros and j ones among the strings seen so far, starting from all zeros. For a string with z zeros and o ones, every budget (i, j) with i >= z and j >= o may take it: dp[i][j] = max(dp[i][j], dp[i - z][j - o] + 1). We loop i from m down to z and j from n down to o, so dp[i - z][j - o] still holds the value from before this string, which guarantees that each string is used at most once.

A 2D 0/1 knapsack table updated in reverse order solves the problem in O(L * m * n) time with only O(m * n) space.

---

## 9. Optimized Solution

### Dry run for strs = ["10","0","1"], m = 1, n = 1

| String | zeros, ones | dp[0][0] dp[0][1] / dp[1][0] dp[1][1] | Key update |
|---|---|---|---|
| start |  | 0 0 / 0 0 | nothing chosen yet |
| "10" | 1, 1 | 0 0 / 0 1 | dp[1][1] = dp[0][0] + 1 = 1 |
| "0" | 1, 0 | 0 0 / 1 1 | dp[1][0] = dp[0][0] + 1 = 1, dp[1][1] stays 1 |
| "1" | 0, 1 | 0 1 / 1 2 | dp[1][1] = dp[1][0] + 1 = 2, dp[0][1] = dp[0][0] + 1 = 1 |

**python**

```python
def find_max_form(strs, m, n):
    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for s in strs:
        zeros = s.count("0")
        ones = len(s) - zeros
        for i in range(m, zeros - 1, -1):
            for j in range(n, ones - 1, -1):
                dp[i][j] = max(dp[i][j], dp[i - zeros][j - ones] + 1)
    return dp[m][n]
```

**java**

```java
class Solution {
    public int findMaxForm(String[] strs, int m, int n) {
        int[][] dp = new int[m + 1][n + 1];
        for (String s : strs) {
            int zeros = 0;
            for (char ch : s.toCharArray()) if (ch == '0') zeros++;
            int ones = s.length() - zeros;
            for (int i = m; i >= zeros; i--) {
                for (int j = n; j >= ones; j--) {
                    dp[i][j] = Math.max(dp[i][j], dp[i - zeros][j - ones] + 1);
                }
            }
        }
        return dp[m][n];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int findMaxForm(vector<string>& strs, int m, int n) {
        vector<vector<int>> dp(m + 1, vector<int>(n + 1, 0));
        for (auto& s : strs) {
            int zeros = count(s.begin(), s.end(), '0');
            int ones = s.size() - zeros;
            for (int i = m; i >= zeros; i--) {
                for (int j = n; j >= ones; j--) {
                    dp[i][j] = max(dp[i][j], dp[i - zeros][j - ones] + 1);
                }
            }
        }
        return dp[m][n];
    }
};
```

### Why This Works

After processing some strings, dp[i][j] is the size of the largest subset of them with at most i zeros and j ones. A new string with cost (z, o) is either left out, which keeps dp[i][j], or put in, which needs a subset of the earlier strings within (i - z, j - o) and adds 1. Looping i and j downward means dp[i - z][j - o] is read before it can be changed in this round, so it still describes only the earlier strings and the new string is never counted twice. Budgets smaller than (z, o) cannot take the string and are left unchanged. After all strings, dp[m][n] is the answer.

> **Time and Space Complexity**
> 
> **Time:** O(L * m * n + S), where L is the number of strings and S the total number of characters counted.  
> **Space:** O(m * n) for the table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursion over every subset | O(2^L * K) | O(L) | Only to explain the take or skip choice. |
| Memoized recursion on (i, zeros, ones) | O(L * m * n) | O(L * m * n) | Correct but uses a lot of memory. |
| 2D knapsack table, reverse loops | O(L * m * n) | O(m * n) | Recommended. |

---

## 11. Key Takeaways

When items must fit several budgets at once, the knapsack table simply gets one dimension per budget. Iterating every budget dimension downward keeps it a 0/1 knapsack where each item is used at most once.

### Common Mistakes

- Looping i or j upward, which lets the same string be added several times as in an unbounded knapsack.
- Greedily picking the shortest strings first, which can waste the scarce digit.
- Forgetting that a single string can already be too large for m or n and must simply be skipped.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string with more zeros than m | It can never be chosen; the loops for it do nothing. |
| Many copies of the same string | Each copy is a separate item and can be chosen once. |
| Budgets large enough for everything | The answer is the number of strings. |

### Interview Tips

Point out early that only the counts of zeros and ones matter and that this is a knapsack with two weights. Then explain why the loops go downward. Interviewers often ask exactly that question.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"each item has two costs and two limits"**, think: 0/1 knapsack with a 2D capacity table, filling both capacities from high to low.

### Interview Follow-up Questions

- How would you return the actual subset, not only its size?
- What if each string could be used any number of times?
- What if there were three kinds of characters, each with its own limit?

### Pattern Connections

- Partition Equal Subset Sum (0/1 knapsack with one capacity).
- Coin Change (unbounded knapsack with upward loops).
- Target Sum (knapsack counting ways instead of maximising).

> **Complexity Summary**
> 
> Trying every subset is exponential. The knapsack DP is O(L * m * n) time, and keeping a single 2D table makes the space O(m * n).

---

## 12. Final Summary

- **Pattern:** 0/1 knapsack with two capacities.
- **State:** dp[i][j] = largest subset using at most i zeros and j ones.
- **Transition:** dp[i][j] = max(dp[i][j], dp[i - z][j - o] + 1), looping downward.
- **Time:** O(L * m * n); **Space:** O(m * n).

---

# Practice in the code editor

## Problem

You are given an array of binary strings strs and two integers m and n.

Return the size of the largest subset of strs such that there are at most m 0's and n 1's in the subset.

A set x is a subset of a set y if all elements of x are also elements of y.

Each string of strs can be used at most once. If you pick a string that has z zeros and o ones, it uses z of the m zeros and o of the n ones that are allowed in total.

Input format: the first line is the number of strings in strs. The second line has the binary strings separated by spaces. The third line has m and n.

Output format: a single integer, the size of the largest subset.

## Examples

**Example 1**

```
Input:  strs = ["10","0001","111001","1","0"], m = 5, n = 3
Output: 4
```

The largest subset with at most 5 0's and 3 1's is {"10", "0001", "1", "0"}, so the answer is 4. Other valid but smaller subsets include {"0001", "1"} and {"10", "1", "0"}. {"111001"} is an invalid subset because it contains 4 1's, greater than the maximum of 3.
**Example 2**

```
Input:  strs = ["10","0","1"], m = 1, n = 1
Output: 2
```

The largest subset is {"0", "1"}, so the answer is 2.

## Constraints

- `1 <= strs.length <= 600`
- `1 <= strs[i].length <= 100`
- `strs[i] consists only of digits '0' and '1'.`
- `1 <= m, n <= 100`

## Hints

<details><summary>Hint 1</summary>

Each string costs some zeros and some ones and adds 1 to the subset size. This is a knapsack with two capacities.

</details>

<details><summary>Hint 2</summary>

Let dp[i][j] be the size of the largest subset that uses at most i zeros and j ones.

</details>

<details><summary>Hint 3</summary>

For each string, update dp from high i and j down to low ones so that each string is used at most once.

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
5
10 0001 111001 1 0
5 3
```

Expected output:

```
4
```
**Test 2**

Input:

```
3
10 0 1
1 1
```

Expected output:

```
2
```

