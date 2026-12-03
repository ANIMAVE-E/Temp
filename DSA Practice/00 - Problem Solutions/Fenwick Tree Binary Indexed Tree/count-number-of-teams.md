# Count Number of Teams

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: fenwick-tree, array · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: checking every triple directly versus fixing the middle index and counting smaller/larger values on each side.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-number-of-teams  
Code editor: https://algorithmxlr8.io/solve-dsa/count-number-of-teams

## 1. Problem Statement

**Problem Summary:** Given an array rating of soldiers' ratings, return the number of ways to form a team of exactly 3 soldiers, at indices i, j, k with i less than j less than k, such that either rating[i] is less than rating[j] is less than rating[k], or rating[i] is greater than rating[j] is greater than rating[k] (strictly increasing or strictly decreasing).

![](../images/count-number-of-teams/1785409602134-77676596.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | rating, an array of distinct integers |
| Output | The count of valid strictly increasing or strictly decreasing index triples |
| Goal | Count efficiently, using the middle index as a pivot |
| Constraints | 3 <= rating.length <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A valid triple is defined by its relationship around the MIDDLE index j | Fix j, and count how many smaller/larger values exist on each side |
| Counting values less than or greater than a pivot, split by position | Direct counting to the left and right of each middle index |

---

## 3. Understand the Problem

Count every valid team of 3 soldiers (by index order) whose ratings are either strictly increasing or strictly decreasing from left to right.

> **Analogy: Counting Valid 3-Person Height Lineups**
> 
> Picture lining up people by position, and counting every trio (in position order) whose heights are either strictly increasing or strictly decreasing left to right, like a mini "ascending or descending staircase" of three people.

![](../images/count-number-of-teams/1785409604242-877157984.png)

*Fix the middle soldier; count smaller/larger ratings on each side to combine into valid teams*

---

## 4. Understand with Examples

### Example: rating = [2, 5, 3, 4, 1]

There are 3 valid teams: for example, (2,3,4) is increasing, and (5,4,1), (5,3,1) are decreasing.

---

## 5. How Should We Think?

Before checking every triple directly, notice that fixing the MIDDLE index and counting smaller/larger values on each side directly gives the number of valid teams centered at that middle index.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed middle index j, an increasing team needs i to its left with a smaller rating, and k to its right with a larger rating.  
>   
> Observation 2: A decreasing team similarly needs i to its left with a larger rating, and k to its right with a smaller rating.  
>   
> Observation 3: Counting how many ratings to the left of j are smaller (or larger) than rating[j], and similarly to the right, gives everything needed: multiply "smaller to the left" by "larger to the right" for increasing teams, and "larger to the left" by "smaller to the right" for decreasing teams.  
>   
> Observation 4: Summing these products over every possible middle index j gives the total count of valid teams.

This leads to fixing each index as the middle of a potential team, counting smaller and larger ratings on each side directly, and combining those counts into the two team types.

---

## 6. Brute Force Solution

Check every index triple i less than j less than k directly for the strictly increasing or strictly decreasing condition.

### Step by step algorithm

- Loop over every triple of indices i less than j less than k.
- Check whether rating[i], rating[j], rating[k] is strictly increasing or strictly decreasing.
- Count every triple that qualifies.

**python**

```python
def num_teams(rating):
    n = len(rating)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):                       # every triple, checked directly
                if (rating[i] < rating[j] < rating[k]) or (rating[i] > rating[j] > rating[k]):
                    count += 1
    return count
```

**java**

```java
public class Main {
    static int numTeams(int[] rating) {
        int n = rating.length, count = 0;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {                  // every triple, checked directly
                    if ((rating[i] < rating[j] && rating[j] < rating[k]) ||
                        (rating[i] > rating[j] && rating[j] > rating[k])) count++;
                }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numTeams(vector<int>& rating) {
    int n = rating.size(), count = 0;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            for (int k = j + 1; k < n; k++) {                      // every triple, checked directly
                if ((rating[i] < rating[j] && rating[j] < rating[k]) ||
                    (rating[i] > rating[j] && rating[j] > rating[k])) count++;
            }
    return count;
}
```

### Why the code is written this way

- Every triple of indices is generated and checked directly against the increasing or decreasing condition.
- No structure or counting is reused between triples that share the same middle index j.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), every triple examined directly.  
> **Space:** O(1) extra.

**Limitation:** for a fixed middle index j, every valid (i, k) combination can be counted directly from the counts of smaller/larger values on each side, without checking each pair individually.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every (i, k) pair for a fixed j is unnecessary: only the COUNTS of smaller and larger ratings on each side of j matter, not which specific indices they are.  
>   
> What to count for each j: how many ratings to the left of j are smaller than rating[j], how many are larger, and the same for the right side.  
>   
> How to combine these counts: increasing teams centered at j need (smaller to the left) times (larger to the right); decreasing teams need (larger to the left) times (smaller to the right).  
>   
> The core idea: for each j, count smaller/larger ratings on both sides directly, and add both product terms to the running total.

For every index j, count how many earlier indices have a smaller rating, how many have a larger rating, and do the same for later indices. Add (smaller-left times larger-right) plus (larger-left times smaller-right) to the running total.

---

## 9. Optimized Solution

### Dry run for rating = [2, 5, 3, 4, 1], j = 2 (rating[j] = 3)

| Side | Smaller count | Larger count |
|---|---|---|
| Left (indices 0,1: values 2,5) | 1 (just 2) | 1 (just 5) |
| Right (indices 3,4: values 4,1) | 1 (just 1) | 1 (just 4) |
| Contribution | increasing: 1*1=1 (smaller-left * larger-right) | decreasing: 1*1=1 (larger-left * smaller-right) |

![](../images/count-number-of-teams/1785409607338-382210009.png)

*Optimized flow: for each middle index, count smaller/larger on each side, combine directly*

**python**

```python
def num_teams(rating):
    n = len(rating)
    count = 0
    for j in range(n):
        less_left = greater_left = less_right = greater_right = 0
        for i in range(j):
            if rating[i] < rating[j]:
                less_left += 1
            elif rating[i] > rating[j]:
                greater_left += 1
        for k in range(j + 1, n):
            if rating[k] < rating[j]:
                less_right += 1
            elif rating[k] > rating[j]:
                greater_right += 1
        count += less_left * greater_right + greater_left * less_right   # combine directly
    return count
```

**java**

```java
public class Main {
    static int numTeams(int[] rating) {
        int n = rating.length, count = 0;
        for (int j = 0; j < n; j++) {
            int lessLeft = 0, greaterLeft = 0, lessRight = 0, greaterRight = 0;
            for (int i = 0; i < j; i++) {
                if (rating[i] < rating[j]) lessLeft++;
                else if (rating[i] > rating[j]) greaterLeft++;
            }
            for (int k = j + 1; k < n; k++) {
                if (rating[k] < rating[j]) lessRight++;
                else if (rating[k] > rating[j]) greaterRight++;
            }
            count += lessLeft * greaterRight + greaterLeft * lessRight;   // combine directly
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numTeams(vector<int>& rating) {
    int n = rating.size(), count = 0;
    for (int j = 0; j < n; j++) {
        int lessLeft = 0, greaterLeft = 0, lessRight = 0, greaterRight = 0;
        for (int i = 0; i < j; i++) {
            if (rating[i] < rating[j]) lessLeft++;
            else if (rating[i] > rating[j]) greaterLeft++;
        }
        for (int k = j + 1; k < n; k++) {
            if (rating[k] < rating[j]) lessRight++;
            else if (rating[k] > rating[j]) greaterRight++;
        }
        count += lessLeft * greaterRight + greaterLeft * lessRight;       // combine directly
    }
    return count;
}
```

### Why This Works

Every valid team is uniquely determined by its middle index j, together with a choice of one smaller-left-index (or larger-left-index) and one matching larger-right-index (or smaller-right-index). Multiplying the counts on each side directly enumerates every such combination without needing to check individual (i, k) pairs, since any smaller-left index paired with any larger-right index forms a valid increasing team, and similarly for decreasing.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for each of n middle indices, one O(n) scan of both sides.  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every triple directly) | O(n cubed) | O(1) | Correct, but slower than necessary. |
| Optimized (fix middle, count both sides) | O(n squared) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Count Number of Teams shows how fixing the MIDDLE element of a 3-element pattern, and counting matching values on each side directly, replaces checking every (left, right) pair with a single multiplication.

### Common Mistakes

- Forgetting the decreasing case, only counting strictly increasing teams.
- Double-counting by not cleanly separating "smaller" and "larger" counts on each side (values are guaranteed distinct here, simplifying this).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Already fully sorted increasing array | Every triple counts as an increasing team. |
| Fewer than 3 soldiers | Not possible given the constraints, but the count would trivially be 0. |

### Interview Tips

Explaining why fixing the middle index turns pairwise checking into simple multiplication of side counts is the key insight to state clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every triple"**, think: fix the middle index, count smaller/larger values on each side, and multiply.

### Interview Follow-up Questions

- How would you further optimize this to O(n log n) using a Fenwick tree for the side counts?
- How would this generalize to teams of 4 or more with a strict monotonic pattern?

### Pattern Connections

- Any "fix the middle element of a fixed-size pattern, count matches on each side" counting problem.
- Count of Smaller Numbers After Self, a related counting technique using a Fenwick tree for the side counts, applicable here too for a further O(n log n) speedup.

> **Complexity Summary**
> 
> The brute force runs in O(n cubed) time; the optimized fix-the-middle approach runs in O(n squared) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** fix the middle index of a 3-element pattern, count matching values on each side, and multiply.
- **Core Idea:** for each middle index, count smaller/larger ratings to its left and right; combine (smaller-left times larger-right) plus (larger-left times smaller-right) into the running total.
- **Time:** O(n cubed) for the brute force, O(n squared) for the optimized approach.
- **Space:** O(1) for both.
- **Most Important Observation:** fixing the middle index turns pairwise checking into direct multiplication of side counts.
- **Interview Difficulty:** a clean example of exploiting the "middle pivot" structure in a 3-element pattern.
- **One line memory trick:** fix the middle, count smaller/larger on each side, multiply and sum.

---

# Practice in the code editor

## Problem

There are n soldiers standing in a line. Each soldier is assigned a unique rating value.

You have to form a team of 3 soldiers amongst them under the following rules:
- Choose 3 soldiers with index (i, j, k) with rating (rating[i], rating[j], rating[k]).
- A team is valid if: (rating[i]  rating[j] > rating[k]) where (0 <= i < j < k < n).

Return the number of teams you can form given the conditions. (soldiers can be part of multiple teams).

The three chosen soldiers keep their order in the line, so a team is a strictly increasing or strictly decreasing subsequence of length 3.

Input format: the first line contains n. The second line contains the n ratings separated by spaces.

Output format: print a single integer, the number of valid teams.

## Examples

**Example 1**

```
Input:  rating = [2,5,3,4,1]
Output: 3
```

We can form three teams given the conditions: (2,3,4), (5,4,1), (5,3,1).
**Example 2**

```
Input:  rating = [1,2,3,4]
Output: 4
```

The ratings are increasing, so every choice of 3 soldiers is a valid team: (1,2,3), (1,2,4), (1,3,4) and (2,3,4).

## Constraints

- `n == rating.length`
- `3 <= n <= 1000`
- `1 <= rating[i] <= 10^5`
- `All the integers in rating are unique.`

## Hints

<details><summary>Hint 1</summary>

Fix each index as the middle of a potential team.

</details>

<details><summary>Hint 2</summary>

Count how many ratings to its left (and right) are smaller, and how many are larger.

</details>

<details><summary>Hint 3</summary>

A valid team count is (smaller-left * larger-right) + (larger-left * smaller-right).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> rating(n);
    for (int i = 0; i < n; i++) cin >> rating[i];

    // Write your solution here.
    // Print the count of valid teams.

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
        int[] rating = new int[n];
        for (int i = 0; i < n; i++) rating[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of valid teams.
    }
}

```

**python**

```python
def main():
    n = int(input())
    rating = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of valid teams.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const rating = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the count of valid teams.

```

## Sample test cases

**Test 1**

Input:

```
5
2 5 3 4 1
```

Expected output:

```
3
```

