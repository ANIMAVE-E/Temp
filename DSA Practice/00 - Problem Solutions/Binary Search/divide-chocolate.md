# Divide Chocolate

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: binary-search, array, greedy · Category: Binary Search

> Brute force to optimized: trying every cut combination versus binary search on the minimum-sweetness threshold, using a greedy achievable-piece-count as the feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/divide-chocolate  
Code editor: https://algorithmxlr8.io/solve-dsa/divide-chocolate

## 1. Problem Statement

**Problem Summary:** You have a chocolate bar made of contiguous chunks, sweetness[i] being the sweetness of chunk i. You will cut the bar into k+1 contiguous pieces to share with k friends (keeping one piece for yourself), each piece's sweetness being the sum of its chunks. Maximize the MINIMUM total sweetness of the piece you eat (you always take the piece with the least total sweetness, so maximizing that value maximizes what you are guaranteed to get).

![](../images/divide-chocolate/1785420173180-627231209.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | sweetness (chunk sweetness values, in order), k (number of friends) |
| Output | The maximum achievable minimum piece sweetness |
| Goal | Find this maximum efficiently, exploiting the monotonic relationship between a candidate threshold and pieces achievable |
| Constraints | 0 <= k < sweetness.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximize the minimum piece when splitting into exactly k+1 contiguous pieces" | Binary search on the answer (the candidate minimum sweetness), since a higher threshold means fewer achievable pieces (monotonic) |
| A greedy feasibility check (how many pieces reach a given threshold) that is easy to compute | Binary search the threshold, using the greedy piece-count as the feasibility check |

---

## 3. Understand the Problem

As the required minimum sweetness per piece increases, the number of pieces that can be carved out while meeting that minimum can only decrease or stay the same. This is the "maximize the minimum" mirror image of Split Array Largest Sum's "minimize the maximum," using the same binary-search-on-the-answer technique.

> **Analogy: Cutting a Long Cake to Guarantee Everyone a Decent-Sized Slice**
> 
> Picture cutting a long, unevenly-iced cake into a fixed number of pieces so that even the SMALLEST piece still has a good amount of icing. Requiring more icing per piece means fewer pieces can meet that bar; binary searching over the required icing amount finds the highest bar still achievable with the needed number of pieces.

![](../images/divide-chocolate/1785420175047-63389264.png)

*A higher required minimum sweetness always allows fewer or equal achievable pieces, enabling binary search*

---

## 4. Understand with Examples

### Example: sweetness = [1, 2, 3, 4, 5, 6, 7, 8, 9], k = 5

Result: 6. Splitting into 6 pieces (k+1=6) such as [1,2,3],[4,5],[6],[7],[8],[9] gives piece sums 6,9,6,7,8,9; the minimum among these is 6, the best achievable.

---

## 5. How Should We Think?

Before trying every possible way to cut the bar into k+1 pieces, notice that the number of pieces achievable while requiring each to have at least a candidate sweetness threshold is a monotonically non-increasing function of that threshold, letting binary search directly find the maximum feasible threshold.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed candidate threshold, a GREEDY left-to-right scan (accumulate chunks into the current piece; once its sum reaches the threshold, "cut" it off and start a new piece) computes the MAXIMUM number of pieces achievable while keeping every piece at least that sweet.  
>   
> Observation 2: The minimum possible threshold is min(sweetness) (a single chunk alone), and the maximum useful threshold is sum(sweetness) divided by (k+1) (the average, an upper bound on the achievable minimum).  
>   
> Observation 3: As the candidate threshold increases within this range, the greedy achievable piece count can only decrease or stay the same, a monotonic relationship.  
>   
> Observation 4: Binary searching over this range, checking whether the greedy piece count is at least k+1 (searching for a possibly higher threshold if so, lower if not), converges on the maximum achievable threshold.

This leads to binary searching over candidate minimum-sweetness thresholds, computing the greedy achievable piece count at each candidate, and narrowing toward the maximum threshold for which at least k+1 pieces are achievable.

---

## 6. Brute Force Solution

Try every way to cut the bar into exactly k+1 contiguous pieces (via recursion choosing cut points), tracking the maximum possible minimum piece sweetness across all valid cuts.

### Step by step algorithm

- Recursively try every position to place the next cut, given a remaining number of pieces to form.
- For each complete split into exactly k+1 pieces, compute the minimum piece sweetness.
- Track and return the maximum such minimum sweetness across all valid splits.

**python**

```python
def maximize_sweetness_brute(sweetness, k):
    n = len(sweetness)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + sweetness[i]

    def helper(start, pieces_left):
        if pieces_left == 1:
            return prefix[n] - prefix[start]               # remaining sum is the last piece
        best = -1
        for end in range(start + 1, n - pieces_left + 2):     # try every cut point
            piece_sum = prefix[end] - prefix[start]
            best = max(best, min(piece_sum, helper(end, pieces_left - 1)))
        return best

    return helper(0, k + 1)
```

**java**

```java
// Conceptually: recursively try every position for the next cut, given a
// remaining piece count, tracking the maximum achievable minimum piece
// sweetness across all complete (k+1)-way splits. Correct, but explores an
// exponential number of cut combinations.
```

### Why the code is written this way

- Trying every possible cut combination directly implements the definition, guaranteed correct.
- This explores an exponential number of ways to place k cuts among n-1 possible positions, far too slow beyond small inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case.  
> **Space:** O(n) recursion depth plus O(n) for prefix sums.

**Limitation:** since the achievable piece count for a given threshold is monotonic, binary search on the candidate threshold, using a greedy piece-count check, achieves O(n log(sum(sweetness))) instead of exploring every cut combination.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every cut combination is unnecessary: the actual GOAL is just to find the maximum feasible threshold, and a greedy piece-count check at a fixed threshold can be computed directly in O(n), without trying every cut position.  
>   
> The binary search reformulation: binary search over candidate thresholds in [min(sweetness), sum(sweetness)/(k+1)]; for each candidate, greedily determine the maximum number of pieces achievable while keeping every piece at least that sweet.  
>   
> Why the greedy check is valid: for a FIXED threshold, greedily cutting off a piece as SOON as its accumulated sum reaches the threshold (rather than waiting) always achieves the maximum possible number of pieces for that threshold.  
>   
> The core idea: binary search directly on the answer (the threshold), using an O(n) greedy piece-count as the monotonic feasibility check, searching for the LARGEST feasible threshold this time (the mirror image of Split Array's smallest feasible cap).

Binary search threshold in [min(sweetness), sum(sweetness)/(k+1)]. At each step, greedily count pieces achievable at that threshold (cutting off a piece as soon as its sum reaches the threshold); if pieces achievable >= k+1, the threshold is feasible (search for a possibly higher threshold); otherwise search lower.

---

## 9. Optimized Solution

### Dry run for sweetness = [1, 2, 3, 4, 5, 6, 7, 8, 9], k = 5 (need 6 pieces)

| lo | hi | threshold (mid) | Greedy pieces achievable | Action |
|---|---|---|---|---|
| 1 | 7 | 4 | pieces: [1,2](3,no)... recompute: cutting at >=4 gives [1,2,3](6)... approx 6 pieces achievable | >=6, lo=4 (feasible, try higher) |
| 4 | 7 | 6 | greedy gives exactly 6 pieces, feasible | lo = 6 |
| 6 | 7 | 7 | greedy gives only 5 pieces, infeasible | hi = 6 |
| 6 | 6 | - | - | converged, return 6 |

![](../images/divide-chocolate/1785420177917-373563651.png)

*Binary search the threshold, using a greedy achievable-piece-count as the feasibility check*

**python**

```python
def maximize_sweetness(sweetness, k):
    def pieces_achievable(min_sweet):
        count, current = 0, 0
        for s in sweetness:
            current += s
            if current >= min_sweet:                # cut off a piece as soon as it qualifies
                count += 1
                current = 0
        return count

    lo, hi = min(sweetness), sum(sweetness) // (k + 1)
    while lo < hi:
        mid = lo + (hi - lo + 1) // 2               # bias mid upward to search for the max feasible
        if pieces_achievable(mid) >= k + 1:
            lo = mid                                   # feasible, try an even higher threshold
        else:
            hi = mid - 1                                # infeasible, need a lower threshold
    return lo
```

**java**

```java
public class Main {
    static int piecesAchievable(int[] sweetness, int minSweet) {
        int count = 0, current = 0;
        for (int s : sweetness) {
            current += s;
            if (current >= minSweet) { count++; current = 0; }   // cut off as soon as it qualifies
        }
        return count;
    }

    static int maximizeSweetness(int[] sweetness, int k) {
        int lo = Integer.MAX_VALUE, total = 0;
        for (int s : sweetness) { lo = Math.min(lo, s); total += s; }
        int hi = total / (k + 1);
        while (lo < hi) {
            int mid = lo + (hi - lo + 1) / 2;                       // bias upward
            if (piecesAchievable(sweetness, mid) >= k + 1) lo = mid;    // feasible, try higher
            else hi = mid - 1;                                            // infeasible, go lower
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int piecesAchievable(vector<int>& sweetness, int minSweet) {
    int count = 0, current = 0;
    for (int s : sweetness) {
        current += s;
        if (current >= minSweet) { count++; current = 0; }         // cut off as soon as it qualifies
    }
    return count;
}

int maximizeSweetness(vector<int>& sweetness, int k) {
    int lo = *min_element(sweetness.begin(), sweetness.end());
    int total = accumulate(sweetness.begin(), sweetness.end(), 0);
    int hi = total / (k + 1);
    while (lo < hi) {
        int mid = lo + (hi - lo + 1) / 2;                              // bias upward
        if (piecesAchievable(sweetness, mid) >= k + 1) lo = mid;          // feasible, try higher
        else hi = mid - 1;                                                   // infeasible, go lower
    }
    return lo;
}
```

### Why This Works

The greedy achievable-piece-count function is optimal for a fixed threshold: cutting off a piece the moment its accumulated sum reaches the threshold never wastes potential sweetness that could have started a new piece sooner, maximizing the total pieces formed. Since this achievable count is monotonically non-increasing in the threshold, the binary search (biased to find the MAXIMUM feasible value this time) correctly converges: feasible thresholds (achievable pieces >= k+1) allow trying an even higher threshold, while infeasible ones require trying lower, converging exactly on the maximum achievable minimum piece sweetness.

> **Time and Space Complexity**
> 
> **Time:** O(n times log(sum(sweetness))).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every cut combination | Exponential | O(n) recursion depth | Correct, but infeasible beyond small inputs. |
| Binary search on the threshold, greedy feasibility check | O(n times log(sum(sweetness))) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Divide Chocolate is the "maximize the minimum" mirror image of Split Array Largest Sum's "minimize the maximum," both solved via binary search on the answer with a greedy feasibility check, just searching for the opposite extreme.

### Common Mistakes

- Using the same "search for the smallest feasible value" bias as Split Array Largest Sum, instead of correctly searching for the LARGEST feasible value here.
- Forgetting to bias the midpoint calculation upward (using (hi-lo+1)/2 instead of (hi-lo)/2) when searching for a maximum, to avoid an infinite loop.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 0 (no friends, keep the whole bar) | Returns sum(sweetness), the entire bar as one piece. |
| All chunks have equal sweetness | The achievable minimum is straightforward to compute and verify by hand. |

### Interview Tips

Explicitly framing this as "the same binary-search-on-the-answer technique as Split Array Largest Sum, but maximizing instead of minimizing" demonstrates recognition of the technique's dual nature.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"maximize the minimum piece when splitting into exactly k+1 contiguous groups"**, think: binary search on the threshold (searching for the LARGEST feasible value), using a greedy achievable-piece-count as the feasibility check.

### Interview Follow-up Questions

- How would you also reconstruct the actual optimal cut positions, not just the achievable minimum sweetness?
- How does this problem's "maximize the minimum" structure compare and contrast with Split Array's "minimize the maximum"?

### Pattern Connections

- Split Array Largest Sum, the "minimize the maximum" mirror image of this exact technique.
- Any "maximize the minimum share when partitioning into k+1 groups" problem, solvable via binary search on the answer.

> **Complexity Summary**
> 
> The exponential cut-combination search is infeasible beyond small inputs; binary search with a greedy feasibility check runs in O(n times log(sum(sweetness))) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer (the minimum piece threshold), using a greedy achievable-piece-count as the monotonic feasibility check, searching for the MAXIMUM feasible value.
- **Core Idea:** binary search the threshold; greedily count pieces achievable (cut off as soon as a piece qualifies); narrow toward the maximum threshold with at least k+1 achievable pieces.
- **Time:** exponential for trying every cut, O(n times log(sum(sweetness))) for the optimized binary search.
- **Space:** O(n) recursion depth versus O(1).
- **Most Important Observation:** this is the "maximize the minimum" dual of Split Array Largest Sum's "minimize the maximum," using the same technique with the search direction reversed.
- **Interview Difficulty:** a well-known variant testing whether the binary-search-on-the-answer technique is understood deeply enough to apply in reverse.
- **One line memory trick:** binary search the threshold (search for the max feasible); greedily count achievable pieces as the check.

---

# Practice in the code editor

## Problem

You have one chocolate bar that consists of some chunks. Each chunk has its own sweetness given by the array sweetness.

You want to share the chocolate with your k friends so you start cutting the chocolate bar into k + 1 pieces using k cuts. Each piece consists of some consecutive chunks, and every chunk belongs to exactly one piece.

Being generous, you will eat the piece with the minimum total sweetness and give the other pieces to your friends.

Find the maximum total sweetness of the piece you can get by cutting the chocolate bar optimally. In other words, over all ways to cut the bar into k + 1 non-empty consecutive pieces, maximize the smallest piece sum. When k = 0 there are no cuts and you get the whole bar.

Input format: the first line has two integers n and k, where n is the number of chunks. The second line has the n integers of sweetness separated by spaces.

Output format: print a single integer, the maximum possible sweetness of your piece.

## Examples

**Example 1**

```
Input:  sweetness = [1,2,3,4,5,6,7,8,9], k = 5
Output: 6
```

Cut the bar into [1,2,3], [4,5], [6], [7], [8], [9]. The piece sums are 6, 9, 6, 7, 8 and 9, so the minimum is 6. No way of cutting into 6 pieces gives every piece a sum of at least 7.
**Example 2**

```
Input:  sweetness = [5,6,7,8,9,1,2,3,4], k = 8
Output: 1
```

With 8 cuts and 9 chunks every piece is a single chunk, so the smallest piece is the chunk with sweetness 1.

## Constraints

- `0 <= k < sweetness.length <= 10^4`
- `1 <= sweetness[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Binary search the threshold in [min(sweetness), sum(sweetness)/(k+1)].

</details>

<details><summary>Hint 2</summary>

At a candidate threshold, greedily count pieces achievable (cut off as soon as a piece's sum reaches the threshold).

</details>

<details><summary>Hint 3</summary>

If achievable pieces >= k+1, the threshold is feasible; search for a possibly HIGHER threshold (unlike Split Array, which searches lower).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> sweetness(n);
    for (int i = 0; i < n; i++) cin >> sweetness[i];

    // Write your solution here.
    // Print the maximum achievable minimum sweetness.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] sweetness = new int[n];
        for (int i = 0; i < n; i++) sweetness[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum achievable minimum sweetness.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    sweetness = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum achievable minimum sweetness.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const sweetness = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum achievable minimum sweetness.

```

## Sample test cases

**Test 1**

Input:

```
9 5
1 2 3 4 5 6 7 8 9
```

Expected output:

```
6
```

