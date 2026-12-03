# Relative Ranks

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: sorting, heap · Category: Heaps

> Brute force to optimized: comparing every athlete against every other one versus sorting indices by score once and deriving rank directly from position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/relative-ranks  
Code editor: https://algorithmxlr8.io/solve-dsa/relative-ranks

## 1. Problem Statement

**Problem Summary:** Given an integer array score representing the scores of athletes in a competition (all scores distinct), the athletes with the top 3 scores receive "Gold Medal," "Silver Medal," and "Bronze Medal," and the rest receive their placement number as a string ("4", "5", and so on). Return an array of these rank strings, in the original order of score.

![](../images/relative-ranks/1785407473151-646060257.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | score, an array of distinct integers |
| Output | A rank string for each athlete, in the original input order |
| Goal | Assign ranks without repeatedly comparing every athlete against every other one |
| Constraints | 1 <= score.length <= 10000; scores are all distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every athlete's rank depends on the overall sorted order of scores | Sort once, and derive every rank directly from that sorted position |
| The output must stay in the ORIGINAL order, not sorted order | Sort indices (not just values), so each original position can be recovered afterward |

---

## 3. Understand the Problem

Determine each athlete's placement based on their score (highest score is 1st place), assign medal names to the top 3, and plain placement numbers to the rest, all while preserving the original input order in the output.

> **Analogy: Announcing Race Results in Bib-Number Order**
> 
> Picture a race where runners finish in some order, but results must be announced in bib-number order (their original lineup), not finish order. Sorting the finish times once, then looking up each runner's placement, is far faster than comparing every runner's time against every other runner's individually.

![](../images/relative-ranks/1785407476568-63696081.png)

*Sort once; position in that sorted order directly gives the rank*

---

## 4. Understand with Examples

### Example: score = [5, 4, 3, 2, 1]

Since the scores are already in descending order, the result is ["Gold Medal", "Silver Medal", "Bronze Medal", "4", "5"].

### Example: score = [10, 3, 8, 9, 4]

Sorted descending, the scores are 10, 9, 8, 4, 3; mapping back to original positions gives ["Gold Medal", "5", "Bronze Medal", "Silver Medal", "4"].

---

## 5. How Should We Think?

Before comparing every athlete's score against every other athlete's individually, notice that sorting once immediately reveals every athlete's placement.

> 💡 **Building the Intuition**
> 
> Observation 1: An athlete's rank is exactly 1 plus the number of athletes with a strictly higher score.  
>   
> Observation 2: Sorting all scores in descending order directly produces this rank as the position in that sorted list.  
>   
> Observation 3: To preserve the original input order in the output, sort the INDICES by their scores, not the scores themselves, so each index can be mapped back to its original position afterward.  
>   
> Observation 4: Assigning "Gold Medal," "Silver Medal," "Bronze Medal" to the first 3 positions in this sorted order, and the placement number to the rest, completes the mapping.

This leads to sorting the athlete indices by score once, then directly assigning rank strings based on position in that sorted order, written back into the original index positions.

---

## 6. Brute Force Solution

For each athlete, count how many other athletes have a strictly higher score, giving that athlete's rank directly.

### Step by step algorithm

- For every athlete, compare their score against every other athlete's score.
- Count how many scores are strictly higher; that count plus 1 is the rank.
- Convert the rank to a medal name (for 1st, 2nd, 3rd) or its plain number.

![](../images/relative-ranks/1785407475089-757786724.png)

*Brute force flow: for each athlete, count how many others scored higher*

**python**

```python
def find_relative_ranks(score):
    n = len(score)
    result = [None] * n
    medals = ['Gold Medal', 'Silver Medal', 'Bronze Medal']
    for i in range(n):
        rank = 1
        for j in range(n):
            if score[j] > score[i]:                # compare against every other athlete
                rank += 1
        result[i] = medals[rank - 1] if rank <= 3 else str(rank)
    return result
```

**java**

```java
public class Main {
    static String[] findRelativeRanks(int[] score) {
        int n = score.length;
        String[] result = new String[n];
        String[] medals = {"Gold Medal", "Silver Medal", "Bronze Medal"};
        for (int i = 0; i < n; i++) {
            int rank = 1;
            for (int j = 0; j < n; j++) {
                if (score[j] > score[i]) rank++;         // compare against every other athlete
            }
            result[i] = rank <= 3 ? medals[rank - 1] : String.valueOf(rank);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> findRelativeRanks(vector<int>& score) {
    int n = score.size();
    vector<string> result(n);
    vector<string> medals = {"Gold Medal", "Silver Medal", "Bronze Medal"};
    for (int i = 0; i < n; i++) {
        int rank = 1;
        for (int j = 0; j < n; j++) {
            if (score[j] > score[i]) rank++;             // compare against every other athlete
        }
        result[i] = rank <= 3 ? medals[rank - 1] : to_string(rank);
    }
    return result;
}
```

### Why the code is written this way

- Every athlete's rank is computed independently, by comparing against every other athlete directly.
- This repeats essentially the same comparisons many times over, once per athlete pair.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), comparing every pair of athletes.  
> **Space:** O(n) for the result.

**Limitation:** a single sort reveals every athlete's relative rank at once, making the pairwise comparison approach far more work than necessary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why pairwise comparison is wasteful: sorting the scores once directly produces every athlete's rank as their position in that sorted order, no repeated comparisons needed.  
>   
> How to preserve the original order in the output: sort the INDICES of the array by score, not the scores themselves, so each sorted position can be traced back to where it came from originally.  
>   
> The core idea: sort indices by score descending once; the position in that order is the rank, assigned back to the original index.

Create a list of indices 0 through n minus 1, and sort it by score in descending order. Walk through this sorted list of indices; the position (0-indexed) in this walk plus 1 is that athlete's rank. Assign "Gold Medal," "Silver Medal," "Bronze Medal" for ranks 1 through 3, and the plain rank number as a string otherwise, writing each result back to its original index.

---

## 9. Optimized Solution

### Dry run for score = [10, 3, 8, 9, 4]

| Sorted position | Original index | Score | Rank string |
|---|---|---|---|
| 0 | 0 (score 10) | 10 | "Gold Medal" |
| 1 | 3 (score 9) | 9 | "Silver Medal" |
| 2 | 2 (score 8) | 8 | "Bronze Medal" |
| 3 | 4 (score 4) | 4 | "4" |
| 4 | 1 (score 3) | 3 | "5" |

![](../images/relative-ranks/1785407476568-63696081.png)

*Optimized flow: sort indices by score once, position directly gives the rank*

**python**

```python
def find_relative_ranks(score):
    n = len(score)
    order = sorted(range(n), key=lambda i: -score[i])   # sort indices by score, descending, once
    result = [None] * n
    medals = ['Gold Medal', 'Silver Medal', 'Bronze Medal']
    for rank, i in enumerate(order):
        result[i] = medals[rank] if rank < 3 else str(rank + 1)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static String[] findRelativeRanks(int[] score) {
        int n = score.length;
        Integer[] order = new Integer[n];
        for (int i = 0; i < n; i++) order[i] = i;
        Arrays.sort(order, (a, b) -> score[b] - score[a]);   // sort indices by score, descending, once

        String[] result = new String[n];
        String[] medals = {"Gold Medal", "Silver Medal", "Bronze Medal"};
        for (int rank = 0; rank < n; rank++) {
            int i = order[rank];
            result[i] = rank < 3 ? medals[rank] : String.valueOf(rank + 1);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> findRelativeRanks(vector<int>& score) {
    int n = score.size();
    vector<int> order(n);
    iota(order.begin(), order.end(), 0);
    sort(order.begin(), order.end(), [&](int a, int b) { return score[a] > score[b]; });  // sort indices, once

    vector<string> result(n);
    vector<string> medals = {"Gold Medal", "Silver Medal", "Bronze Medal"};
    for (int rank = 0; rank < n; rank++) {
        int i = order[rank];
        result[i] = rank < 3 ? medals[rank] : to_string(rank + 1);
    }
    return result;
}
```

### Why This Works

Sorting the indices by score in descending order directly places the highest-scoring athlete's index first, the second-highest second, and so on, exactly matching each athlete's true rank as a position in this single sorted pass. Writing each result back to its ORIGINAL index (rather than the sorted position) correctly restores the input order in the final output.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(n) for the index array and result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (pairwise comparison per athlete) | O(n squared) | O(n) | Correct, but repeats comparisons unnecessarily. |
| Optimized (sort indices once) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Relative Ranks is a straightforward "sort once, derive everything from position" problem; the only subtlety is sorting INDICES rather than values, so the original input order can be restored in the final output.

### Common Mistakes

- Sorting the score array directly and losing track of each value's original position.
- Off-by-one errors between 0-indexed sorted position and 1-indexed rank.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than 3 athletes | Only as many medals are assigned as there are athletes; no placement numbers needed. |
| Already sorted input | The medals and ranks still apply correctly, in the same relative order. |

### Interview Tips

Stating clearly that sorting INDICES (not values) is required to preserve the original order in the output avoids a common and easy-to-make mistake.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the output must stay in original order"**, think: sort the indices by score, not the values themselves.

### Interview Follow-up Questions

- How would this change if scores could tie, and ties needed to share the same rank?
- How would you support this efficiently if athletes' scores were updated frequently, needing re-ranking each time?

### Pattern Connections

- Any "assign rank based on sorted position, but preserve original order" problem, solved by sorting indices instead of values.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized single-sort approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** sort indices by value once, deriving rank directly from sorted position.
- **Core Idea:** sort the athlete indices by score descending; the position in that sorted order is the rank, written back to the original index for the final output.
- **Time:** O(n squared) for the brute force, O(n log n) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** sorting indices (not values) is what allows the original input order to be restored in the output.
- **Interview Difficulty:** a straightforward sorting problem, quick once the index-sorting trick is applied.
- **One line memory trick:** sort indices by score; position is the rank.

---

# Practice in the code editor

## Problem

You are given an integer array score of size n, where score[i] is the score of the ith athlete in a competition. All the scores are guaranteed to be unique.

The athletes are placed based on their scores, where the 1st place athlete has the highest score, the 2nd place athlete has the 2nd highest score, and so on. The placement of each athlete determines their rank:
- The 1st place athlete's rank is "Gold Medal".
- The 2nd place athlete's rank is "Silver Medal".
- The 3rd place athlete's rank is "Bronze Medal".
- For the 4th place to the nth place athlete, their rank is their placement number (i.e., the xth place athlete's rank is "x").

Return an array answer of size n where answer[i] is the rank of the ith athlete.

The answer keeps the original order of the athletes: answer[i] belongs to the athlete at index i of score, not to the ith best athlete. When n is smaller than 3, only the medals for the places that exist are given.

Input format: the first line contains n, the number of athletes. The second line contains the n integers of score separated by spaces.

Output format: print answer[0] to answer[n - 1] on one line, separated by single spaces. The medal ranks are printed as their words, so Gold Medal, Silver Medal and Bronze Medal each appear as two words with a space between them.

## Examples

**Example 1**

```
Input:  score = [5,4,3,2,1]
Output: ["Gold Medal","Silver Medal","Bronze Medal","4","5"]
```

The placements are [1st, 2nd, 3rd, 4th, 5th], so the first three athletes get the medals and the last two get 4 and 5.
**Example 2**

```
Input:  score = [10,3,8,9,4]
Output: ["Gold Medal","5","Bronze Medal","Silver Medal","4"]
```

Sorted from highest, the scores are 10, 9, 8, 4, 3. So 10 is 1st (Gold Medal), 3 is 5th, 8 is 3rd (Bronze Medal), 9 is 2nd (Silver Medal) and 4 is 4th, listed in the original order.

## Constraints

- `n == score.length`
- `1 <= n <= 10^4`
- `0 <= score[i] <= 10^6`
- `All the values in score are unique`

## Hints

<details><summary>Hint 1</summary>

An athlete's rank equals their position when all scores are sorted descending.

</details>

<details><summary>Hint 2</summary>

Sort the INDICES by score (not the values), so you can restore the original order afterward.

</details>

<details><summary>Hint 3</summary>

Assign medal names to the first 3 positions, plain rank numbers to the rest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> score(n);
    for (int i = 0; i < n; i++) cin >> score[i];

    // Write your solution here.
    // Print each athlete's rank string, space-separated, in original order.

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
        int[] score = new int[n];
        for (int i = 0; i < n; i++) score[i] = sc.nextInt();

        // Write your solution here.
        // Print each athlete's rank string, space-separated, in original order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    score = list(map(int, input().split()))

    # Write your solution here.
    # Print each athlete's rank string, space-separated, in original order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const score = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print each athlete's rank string, space-separated, in original order.

```

## Sample test cases

**Test 1**

Input:

```
5
5 4 3 2 1
```

Expected output:

```
Gold Medal Silver Medal Bronze Medal 4 5
```
**Test 2**

Input:

```
5
10 3 8 9 4
```

Expected output:

```
Gold Medal 5 Bronze Medal Silver Medal 4
```

