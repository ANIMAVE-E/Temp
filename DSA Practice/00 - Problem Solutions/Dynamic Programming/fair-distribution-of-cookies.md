# Fair Distribution of Cookies

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: backtracking, bitmask, dynamic programming · Category: Dynamic Programming

> Brute force to optimized: trying every way to hand out the bags versus a DP over subsets of bags.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/fair-distribution-of-cookies  
Code editor: https://algorithmxlr8.io/solve-dsa/fair-distribution-of-cookies

## 1. Problem Statement

**Problem Summary:** Split n bags of cookies (n at most 8) among k children, each bag going whole to one child. Make the largest total that any child receives as small as possible.

| Aspect | Detail |
|---|---|
| Input | An array cookies of bag sizes and the number of children k |
| Output | The smallest possible value of the largest child total |
| Key Insight | With at most 8 bags there are only 256 subsets, so a DP over sets of bags is tiny |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| n <= 8 | An exponential search is fine: backtracking or bitmask DP |
| "Minimise the maximum" over groups | A partition problem: try assignments or subsets |
| Each item goes to exactly one group | Assign item by item, or split a mask into submasks |

---

## 3. Understand the Problem

Every bag goes to one of the k children, so a distribution is just a choice of child for every bag. For one distribution, the unfairness is the largest of the k totals. We want the distribution that makes this largest total as small as possible. The totals depend only on which bags each child gets, so a child's share can be described as a subset of the bags, and a distribution is a split of all the bags into k subsets.

> **Analogy: Loading Trucks**
> 
> You have a few heavy crates and k trucks, and the convoy can only leave when the most loaded truck is packed. You want the heaviest truck to be as light as possible. Crates cannot be opened and split, so you look for the best combination of whole crates for each truck.

---

## 4. Understand with Examples

### Example: cookies = [8,15,10,20,8], k = 2

The total is 61, so some child must get at least 31. Giving [8,15,8] = 31 to one child and [10,20] = 30 to the other reaches 31, so the answer is 31.

### Example: cookies = [6,1,3,2,2,4,1,2], k = 3

The total is 21, so some child must get at least 7. [6,1], [3,2,2] and [4,1,2] each total 7, so the answer is 7.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: There are k^n ways to assign the bags, at most 8^8 = 16,777,216.  
>   
> Observation 2: The answer is at least max(cookies) and at least ceil(sum / k).  
>   
> Observation 3: For the children still waiting, all that matters is which bags are still unassigned, and that set fits in an 8 bit mask.  
>   
> Observation 4: If dp[j][mask] is the best unfairness for sharing the bags of mask among j children, the last child takes some submask s and the other j - 1 children share mask ^ s.

So instead of tracking every child's running total, we can track sets of bags and decide the share of one child at a time.

---

## 6. Brute Force Solution

Recursively give bag i to each of the k children in turn. When every bag has been given out, the unfairness is the largest child total. Keep the minimum over all complete assignments.

**python**

```python
def distribute_cookies(cookies, k):
    totals = [0] * k
    best = float("inf")

    def assign(i):
        nonlocal best
        if i == len(cookies):
            best = min(best, max(totals))
            return
        for child in range(k):
            totals[child] += cookies[i]
            assign(i + 1)
            totals[child] -= cookies[i]

    assign(0)
    return best
```

**java**

```java
class Solution {
    private int best = Integer.MAX_VALUE;

    private void assign(int[] cookies, int i, int[] totals) {
        if (i == cookies.length) {
            int worst = 0;
            for (int t : totals) worst = Math.max(worst, t);
            best = Math.min(best, worst);
            return;
        }
        for (int child = 0; child < totals.length; child++) {
            totals[child] += cookies[i];
            assign(cookies, i + 1, totals);
            totals[child] -= cookies[i];
        }
    }

    public int distributeCookies(int[] cookies, int k) {
        assign(cookies, 0, new int[k]);
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int best = INT_MAX;

    void assign(vector<int>& cookies, int i, vector<int>& totals) {
        if (i == (int)cookies.size()) {
            best = min(best, *max_element(totals.begin(), totals.end()));
            return;
        }
        for (int child = 0; child < (int)totals.size(); child++) {
            totals[child] += cookies[i];
            assign(cookies, i + 1, totals);
            totals[child] -= cookies[i];
        }
    }

public:
    int distributeCookies(vector<int>& cookies, int k) {
        vector<int> totals(k, 0);
        assign(cookies, 0, totals);
        return best;
    }
};
```

### Why the code is written this way

- Each level of the recursion decides the child for one bag, so the leaves are exactly the k^n distributions.
- Adding cookies[i] and then subtracting it again restores the totals before the next choice (backtracking).
- At a leaf, max(totals) is the unfairness of that distribution, and we keep the smallest one.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(k^n * k): k^n leaves, each needing O(k) to find the largest total. For n = k = 8 that is about 1.3 * 10^8 steps.  
> **Space:** O(n + k) for the recursion stack and the totals.

**Limitation:** it explores every distribution, including the many that only rename the children and the many whose partial totals already exceed the best answer found. Pruning helps a lot in practice, but the worst case stays k^n.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> A popular middle step is to prune the backtracking: stop a branch as soon as a child's total reaches the best answer found so far, and never try a second empty child for the same bag, because empty children are interchangeable. A cleaner bound comes from a DP over subsets. Precompute total[mask], the number of cookies in the bags of mask. Let dp[j][mask] be the minimum unfairness when the bags of mask are shared among j children. With one child, dp[1][mask] = total[mask]. With j children, the j-th child takes a non empty submask s of mask and the other j - 1 children share the rest, so dp[j][mask] = min over submasks s of max(total[s], dp[j - 1][mask ^ s]). The answer is dp[k][full]. Enumerating every submask of every mask costs 3^n per layer, so the whole DP costs O(k * 3^n), about 52,000 steps for n = k = 8.

The DP over subsets replaces k^n assignments with k layers of 3^n submask transitions.

---

## 9. Optimized Solution

### Dry run for cookies = [8,15,10,20,8], k = 2

| Submask s for the 2nd child | total[s] | dp[1][rest] = total of the rest | max of the two |
|---|---|---|---|
| {20} | 20 | 41 | 41 |
| {20, 8} | 28 | 33 | 33 |
| {20, 10} | 30 | 31 | 31 |
| {15, 8, 8} | 31 | 30 | 31 |
| {20, 15} | 35 | 26 | 35 |
| all five bags | 61 | 0 | 61 |
| Minimum over all 31 submasks |  |  | 31 |

**python**

```python
def distribute_cookies(cookies, k):
    n = len(cookies)
    full = (1 << n) - 1
    total = [0] * (full + 1)
    for mask in range(1, full + 1):
        low = mask & -mask
        total[mask] = total[mask ^ low] + cookies[low.bit_length() - 1]
    dp = total[:]
    for _ in range(2, k + 1):
        nxt = [0] * (full + 1)
        for mask in range(1, full + 1):
            best = float("inf")
            s = mask
            while s:
                best = min(best, max(total[s], dp[mask ^ s]))
                s = (s - 1) & mask
            nxt[mask] = best
        dp = nxt
    return dp[full]
```

**java**

```java
class Solution {
    public int distributeCookies(int[] cookies, int k) {
        int n = cookies.length;
        int full = (1 << n) - 1;
        int[] total = new int[full + 1];
        for (int mask = 1; mask <= full; mask++) {
            int bit = Integer.numberOfTrailingZeros(mask);
            total[mask] = total[mask & (mask - 1)] + cookies[bit];
        }
        int[] dp = total.clone();
        for (int j = 2; j <= k; j++) {
            int[] next = new int[full + 1];
            for (int mask = 1; mask <= full; mask++) {
                int best = Integer.MAX_VALUE;
                for (int s = mask; s > 0; s = (s - 1) & mask) {
                    best = Math.min(best, Math.max(total[s], dp[mask ^ s]));
                }
                next[mask] = best;
            }
            dp = next;
        }
        return dp[full];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int distributeCookies(vector<int>& cookies, int k) {
        int n = cookies.size();
        int full = (1 << n) - 1;
        vector<int> total(full + 1, 0);
        for (int mask = 1; mask <= full; mask++) {
            int bit = __builtin_ctz(mask);
            total[mask] = total[mask & (mask - 1)] + cookies[bit];
        }
        vector<int> dp = total;
        for (int j = 2; j <= k; j++) {
            vector<int> next(full + 1, 0);
            for (int mask = 1; mask <= full; mask++) {
                int best = INT_MAX;
                for (int s = mask; s > 0; s = (s - 1) & mask) {
                    best = min(best, max(total[s], dp[mask ^ s]));
                }
                next[mask] = best;
            }
            dp = next;
        }
        return dp[full];
    }
};
```

### Why This Works

Any way of sharing the bags of mask among j children can be described by the share s of the last child plus a way of sharing mask ^ s among the other j - 1 children. Its unfairness is the larger of total[s] and the unfairness of that smaller distribution, so taking the best smaller distribution for every s, and then the best s, gives the optimum. Children who receive nothing are covered as well, because dp[j - 1][0] = 0 lets the remaining children take no bags. Building the layers from one child up to k children ends with all bags shared among k children.

> **Time and Space Complexity**
> 
> **Time:** O(n * 2^n + k * 3^n). Over all masks the submask loop runs 3^n times per layer, about 52,000 steps in total for n = k = 8.  
> **Space:** O(2^n) for total and two DP layers.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every assignment | O(k^n * k) | O(n + k) | Good starting point; mention pruning right away. |
| Backtracking with pruning | O(k^n) worst case, fast in practice | O(n + k) | The most common accepted answer. |
| DP over subsets | O(k * 3^n) | O(2^n) | Recommended when you want a guaranteed bound. |

---

## 11. Key Takeaways

When there are only a few items (n up to about 15) and they must be split into groups, think of each group as a bitmask. A DP over subsets with submask enumeration turns an exponential number of assignments into k * 3^n transitions.

### Common Mistakes

- Using a greedy rule such as giving the largest remaining bag to the child with the smallest total; for [3,3,2,2,2] with k = 2 it gives 7, while [3,3] and [2,2,2] give 6.
- Forgetting that the answer is the maximum over children, not the sum or the average.
- Writing the submask step as s = s - 1 instead of s = (s - 1) & mask, which visits masks that are not subsets of mask.
- In backtracking, trying every empty child for the same bag, which repeats identical branches up to k times.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals n | Each child can take one bag, so the answer is max(cookies). |
| One huge bag | The answer is at least that bag; [1,100000] with k = 2 gives 100000. |
| All bags equal | The answer is the bag size times ceil(n / k). |
| k = 2 | The classic partition problem: the smallest max(total[s], sum - total[s]) over all subsets s. |

### Interview Tips

Start by stating the two lower bounds, max(cookies) and ceil(sum / k). Then point out that n <= 8 invites an exponential search, write the backtracking first, and offer the subset DP as the version with a provable bound.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if there were 20 bags"**, think: k^n and 3^n are both too large, so binary search on the answer and check each limit with an O(n * 2^n) bin packing DP that stores, for every mask, the fewest children used and the smallest load of the current child.

### Interview Follow-up Questions

- How would you return one optimal distribution and not just its unfairness?
- How does the problem change if every child must receive at least one bag?
- How would you handle 20 bags, where 3^n is too slow?

### Pattern Connections

- Find Minimum Time to Finish All Jobs (the same problem with jobs and workers).
- Partition to K Equal Sum Subsets (splitting a set into k groups).
- Matchsticks to Square (backtracking into 4 equal groups).

> **Complexity Summary**
> 
> Plain backtracking tries all k^n assignments; the DP over subsets runs in O(k * 3^n) time and O(2^n) space, which is tiny for n <= 8.

---

## 12. Final Summary

- **Pattern:** bitmask DP over subsets (or pruned backtracking).
- **State:** dp[j][mask] = best unfairness for the bags of mask among j children.
- **Transition:** min over submasks s of max(total[s], dp[j - 1][mask ^ s]).
- **Time:** O(k * 3^n); **Space:** O(2^n).

---

# Practice in the code editor

## Problem

You are given an integer array cookies, where cookies[i] denotes the number of cookies in the ith bag. You are also given an integer k that denotes the number of children to distribute all the bags of cookies to. All the cookies in the same bag must go to the same child and cannot be split up.

The unfairness of a distribution is defined as the maximum total cookies obtained by a single child in the distribution.

Return the minimum unfairness of all distributions.

Every bag must be given to exactly one child. A child may receive several bags, and the total of a child is the sum of the cookies in all of its bags.

Input format: the first line is n, the number of bags. The second line has the n values of cookies. The third line is k.

Output format: a single integer, the minimum unfairness.

## Examples

**Example 1**

```
Input:  cookies = [8,15,10,20,8], k = 2
Output: 31
```

One optimal distribution is [8,15,8] and [10,20].
- The 1st child receives [8,15,8] which has a total of 8 + 15 + 8 = 31 cookies.
- The 2nd child receives [10,20] which has a total of 10 + 20 = 30 cookies.
The unfairness of the distribution is max(31,30) = 31.
It can be shown that there is no distribution with an unfairness less than 31.
**Example 2**

```
Input:  cookies = [6,1,3,2,2,4,1,2], k = 3
Output: 7
```

One optimal distribution is [6,1], [3,2,2], and [4,1,2].
- The 1st child receives [6,1] which has a total of 6 + 1 = 7 cookies.
- The 2nd child receives [3,2,2] which has a total of 3 + 2 + 2 = 7 cookies.
- The 3rd child receives [4,1,2] which has a total of 4 + 1 + 2 = 7 cookies.
The unfairness of the distribution is max(7,7,7) = 7.
It can be shown that there is no distribution with an unfairness less than 7.

## Constraints

- `2 <= cookies.length <= 8`
- `1 <= cookies[i] <= 10^5`
- `2 <= k <= cookies.length`

## Hints

<details><summary>Hint 1</summary>

There are at most 8 bags, so it is feasible to try every way of handing them out.

</details>

<details><summary>Hint 2</summary>

Give the bags out one by one, trying every child for each bag and keeping each child's running total. The unfairness of a full distribution is the largest total.

</details>

<details><summary>Hint 3</summary>

Prune branches whose largest total already reaches the best answer, or use a DP over subsets: dp[j][mask] is the best unfairness when the bags in mask are shared among j children.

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
8 15 10 20 8
2
```

Expected output:

```
31
```
**Test 2**

Input:

```
8
6 1 3 2 2 4 1 2
3
```

Expected output:

```
7
```

