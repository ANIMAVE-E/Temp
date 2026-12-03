# Random Pick with Weight

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: prefix-sum, binary-search, randomized, math · Category: Binary Search

> Brute force to optimized: walking the weights on every pick versus prefix sums with a binary search over the cumulative weights.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/random-pick-with-weight  
Code editor: https://algorithmxlr8.io/solve-dsa/random-pick-with-weight

## 1. Problem Statement

**Problem Summary:** Given positive weights w, implement pickIndex() so that index i is returned with probability w[i] / sum(w). pickIndex() is called many times on the same weights, so each call should be fast.

| Aspect | Detail |
|---|---|
| Input | An array of positive weights w, then many pickIndex() calls |
| Output | An index i, chosen with probability w[i] / sum(w) |
| Key Insight | Draw r uniformly from 1 to total and return the first index whose prefix sum is at least r |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "The probability of picking an index i is w[i] / sum(w)" | Map a uniform number onto cumulative weights |
| Many calls on the same fixed array | Precompute prefix sums once |
| Find the segment that contains a number | Binary search on the sorted prefix array (lower bound) |
| All weights are positive | Prefix sums are strictly increasing |

---

## 3. Understand the Problem

Imagine a ruler with the whole numbers 1 to total = sum(w). Cut it into consecutive segments: the first w[0] numbers belong to index 0, the next w[1] numbers to index 1, and so on. If we pick a number r on the ruler uniformly at random, the chance that it falls in the segment of index i is w[i] / total, which is exactly the required probability. The segment of index i runs from prefix[i - 1] + 1 to prefix[i], so pickIndex must return the index i with prefix[i - 1] < r <= prefix[i]. On this website r is given instead of drawn, and everything else is the same.

> **Analogy: A Raffle with Tickets**
> 
> Each person buys as many raffle tickets as their weight, and the tickets are numbered person by person. Drawing one ticket uniformly at random picks each person with probability proportional to the tickets they bought. To name the winner from the ticket number, you look for the person whose range of ticket numbers contains it.

---

## 4. Understand with Examples

### Example: w = [1,3]

prefix = [1,4]. r = 1 belongs to index 0 and r = 2, 3 and 4 belong to index 1. With r uniform from 1 to 4, index 0 is picked with probability 1/4 and index 1 with probability 3/4.

### Example: w = [3,1,2], targets = [1,3,4,5,6]

prefix = [3,4,6]. r = 1 and r = 3 fall in index 0's range 1 to 3, r = 4 is the only number of index 1, and r = 5 and r = 6 fall in index 2's range 5 to 6. The answer is [0,0,1,2,2].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Index i owns exactly w[i] consecutive numbers on the ruler, so a uniform r gives probability w[i] / total.  
>   
> Observation 2: The prefix sums are the right ends of the segments, and they are strictly increasing because every weight is at least 1.  
>   
> Observation 3: Finding the segment of r is a lower bound search: the first prefix[i] that is >= r.  
>   
> Observation 4: The prefix array depends only on w, so it is built once in O(n); only the search runs on every call.

So the problem is a prefix sum array plus a lower bound binary search, with one random number per call.

---

## 6. Brute Force Solution

Store the weights and their total. For each call draw r from 1 to total, then walk the weights from the left, subtracting each weight from r until r fits inside the current weight. That index is the answer.

**python**

```python
import random


class Solution:
    def __init__(self, w):
        self.w = w
        self.total = sum(w)

    def pickIndex(self):
        r = random.randint(1, self.total)
        for i, weight in enumerate(self.w):
            if r <= weight:
                return i
            r -= weight
        return len(self.w) - 1
```

**java**

```java
import java.util.Random;

class Solution {
    private int[] w;
    private int total;
    private Random random = new Random();

    public Solution(int[] w) {
        this.w = w;
        for (int x : w) total += x;
    }

    public int pickIndex() {
        int r = random.nextInt(total) + 1;
        for (int i = 0; i < w.length; i++) {
            if (r <= w[i]) return i;
            r -= w[i];
        }
        return w.length - 1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> w;
    int total = 0;
    mt19937 rng{random_device{}()};
public:
    Solution(vector<int>& w) : w(w) {
        for (int x : w) total += x;
    }

    int pickIndex() {
        int r = uniform_int_distribution<int>(1, total)(rng);
        for (int i = 0; i < (int)w.size(); i++) {
            if (r <= w[i]) return i;
            r -= w[i];
        }
        return (int)w.size() - 1;
    }
};
```

### Why the code is written this way

- r is uniform over the numbers 1 to total, one number per ticket on the ruler.
- Subtracting w[i] moves r past index i's segment, so r <= w[i] means r lies inside index i's segment.
- The final return is never reached in practice, because r is at most total.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) to build, O(n) per pickIndex call.  
> **Space:** O(1) extra beyond the stored weights.

**Limitation:** with 10^4 weights and 10^4 calls this is about 10^8 steps in the worst case. Every call recomputes the same running sums, even though they never change.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The walk in the brute force is really computing the running sums w[0] + ... + w[i] and stopping at the first one that reaches r. Those running sums do not depend on r, so compute them once into prefix. Because every weight is positive, prefix is strictly increasing, which means we can binary search it for the smallest i with prefix[i] >= r. In Python that is bisect_left(prefix, r), in C++ lower_bound, and in Java a short hand written binary search. Each call then costs O(log n).

Precompute the prefix sums once and replace the linear walk with a lower bound binary search.

---

## 9. Optimized Solution

### Dry run for w = [2,7,1,4,6], prefix = [2,9,10,14,20], r = 11

| lo | hi | mid | prefix[mid] | Decision |
|---|---|---|---|---|
| 0 | 4 | 2 | 10 | 10 < 11, so the answer is right of mid: lo = 3 |
| 3 | 4 | 3 | 14 | 14 >= 11, so mid could be the answer: hi = 3 |
| 3 | 3 | - | - | lo == hi, return 3 (index 3 owns r = 11 to 14) |

**python**

```python
import bisect
import random


class Solution:
    def __init__(self, w):
        self.prefix = []
        running = 0
        for weight in w:
            running += weight
            self.prefix.append(running)
        self.total = running

    def pickIndex(self):
        r = random.randint(1, self.total)
        return bisect.bisect_left(self.prefix, r)
```

**java**

```java
import java.util.Random;

class Solution {
    private int[] prefix;
    private Random random = new Random();

    public Solution(int[] w) {
        prefix = new int[w.length];
        int running = 0;
        for (int i = 0; i < w.length; i++) {
            running += w[i];
            prefix[i] = running;
        }
    }

    public int pickIndex() {
        int r = random.nextInt(prefix[prefix.length - 1]) + 1;
        int lo = 0, hi = prefix.length - 1;
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (prefix[mid] < r) lo = mid + 1;
            else hi = mid;
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> prefix;
    mt19937 rng{random_device{}()};
public:
    Solution(vector<int>& w) {
        int running = 0;
        for (int x : w) {
            running += x;
            prefix.push_back(running);
        }
    }

    int pickIndex() {
        int r = uniform_int_distribution<int>(1, prefix.back())(rng);
        return lower_bound(prefix.begin(), prefix.end(), r) - prefix.begin();
    }
};
```

### Why This Works

Index i owns the numbers prefix[i - 1] + 1 through prefix[i], and these ranges cover 1 to total with no gaps and no overlaps. For a given r, the first index with prefix[i] >= r is exactly the index whose range contains r, because every earlier prefix value is smaller than r. Since r is uniform over total numbers and index i owns w[i] of them, pickIndex returns i with probability w[i] / total.

> **Time and Space Complexity**
> 
> **Time:** O(n) to build the prefix sums, O(log n) per pickIndex call.  
> **Space:** O(n) for the prefix array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear walk over the weights | O(n) per pick | O(1) extra | Explain it first; slow for many calls on large arrays. |
| Repeat each index w[i] times in a big array | O(total) to build, O(1) per pick | O(total) | Only when the total is small; here it can reach 10^9. |
| Prefix sums with binary search | O(n) to build, O(log n) per pick | O(n) | Recommended. |

---

## 11. Key Takeaways

A weighted random choice is a uniform random choice on a line where each option owns a segment as long as its weight. Prefix sums give the segment ends, and a lower bound binary search finds the segment that a random point falls into.

### Common Mistakes

- Drawing r from 0 to total - 1 but using the rule for 1 to total, which shifts every boundary by one. With r starting at 0, search for the first prefix[i] > r instead.
- Using upper_bound instead of lower_bound with r from 1 to total, which skips to the next index when r equals a prefix sum.
- Drawing a floating point number and comparing it with integer prefix sums carelessly, which can bias the boundaries.
- Rebuilding the prefix sums inside pickIndex, which makes every call O(n).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one weight | Every pick returns 0. |
| r equals a prefix sum exactly | It belongs to that index; it is the last number of its segment. |
| r = 1 | Always index 0, since w[0] >= 1. |
| r = total | Always the last index. |

### Interview Tips

Draw the ruler with its segments and mark the prefix sums before writing code. Then state the boundary rule prefix[i - 1] < r <= prefix[i] clearly; most bugs in this problem are off by one errors at the segment ends.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the weights can change between picks"**, think: a Fenwick tree (binary indexed tree) over the weights, which supports a point update and a prefix sum search, both in O(log n).

### Interview Follow-up Questions

- How would you support updating a weight between calls?
- How would you pick in O(1) per call (the alias method)?
- How would you pick k distinct indices according to their weights?
- How would you test that the distribution is correct?

### Pattern Connections

- Random Point in Non-overlapping Rectangles (the same prefix sum search with point counts as weights).
- Random Pick with Blacklist (mapping a uniform range onto allowed values).
- Search Insert Position (the same lower bound binary search).
- Linked List Random Node (another way to make a random choice).

> **Complexity Summary**
> 
> A linear walk costs O(n) per pick; prefix sums with a lower bound search cost O(n) once and O(log n) per pick, with O(n) space.

---

## 12. Final Summary

- **Pattern:** prefix sums plus binary search.
- **Ruler:** index i owns prefix[i - 1] + 1 through prefix[i].
- **Pick:** r uniform from 1 to total, the answer is the first i with prefix[i] >= r.
- **Time:** O(n) build, O(log n) per pick; **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given a 0-indexed array of positive integers w where w[i] describes the weight of the ith index.

You need to implement the function pickIndex(), which randomly picks an index in the range [0, w.length - 1] (inclusive) and returns it. The probability of picking an index i is w[i] / sum(w).

- For example, if w = [1, 3], the probability of picking index 0 is 1 / (1 + 3) = 0.25 (i.e., 25%), and the probability of picking index 1 is 3 / (1 + 3) = 0.75 (i.e., 75%).

On this website the randomness is replaced by fixed targets so that the output can be checked exactly. Let total = sum(w) and prefix[i] = w[0] + w[1] + ... + w[i], with prefix[-1] = 0. A pickIndex() call draws a whole number r from 1 to total and returns the index i with prefix[i - 1] < r <= prefix[i]. This is exactly how the random version works when r is drawn uniformly: index i owns w[i] of the total possible values of r, so it is returned with probability w[i] / sum(w). You are given the value r of every call and must print the index each call returns.

Input format: the first line is n. The second line has the n weights of w. The third line is m, the number of pickIndex() calls. The fourth line has the m targets r, each between 1 and sum(w).

Output format: one line with m integers separated by spaces: the index returned by each pickIndex() call for its target r.

## Examples

**Example 1**

```
Input:  w = [1], targets = [1]
Output: [0]
```

Solution solution = new Solution([1]); solution.pickIndex() returns 0. The only option is to return 0 since there is only one element in w.
**Example 2**

```
Input:  w = [1,3], targets = [2,3,4,4,1]
Output: [1,1,1,1,0]
```

prefix = [1,4], so r = 1 belongs to index 0 and r = 2, 3 or 4 belongs to index 1. The first four calls return 1 (in the random version this happens with probability 3/4 each) and the last call returns 0 (probability 1/4). This matches the LeetCode output [null,1,1,1,1,0].
**Example 3**

```
Input:  w = [3,1,2], targets = [1,3,4,5,6]
Output: [0,0,1,2,2]
```

prefix = [3,4,6]. Index 0 owns r = 1 to 3, index 1 owns r = 4, and index 2 owns r = 5 to 6.

## Constraints

- `1 <= w.length <= 10^4`
- `1 <= w[i] <= 10^5`
- `pickIndex will be called at most 10^4 times.`
- `On this website 1 <= m <= 10^4 and 1 <= r <= sum(w) for every target r.`

## Hints

<details><summary>Hint 1</summary>

Lay the weights end to end on a number line from 1 to sum(w). Index i owns a segment of length w[i].

</details>

<details><summary>Hint 2</summary>

Build the prefix sums once. The index that owns r is the first i with prefix[i] >= r.

</details>

<details><summary>Hint 3</summary>

prefix is strictly increasing because every weight is positive, so a binary search finds that index in O(log n).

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
1
1
1
1
```

Expected output:

```
0
```
**Test 2**

Input:

```
2
1 3
5
2 3 4 4 1
```

Expected output:

```
1 1 1 1 0
```
**Test 3**

Input:

```
3
3 1 2
5
1 3 4 5 6
```

Expected output:

```
0 0 1 2 2
```

