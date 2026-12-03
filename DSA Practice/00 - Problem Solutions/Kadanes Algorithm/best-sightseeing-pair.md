# Best Sightseeing Pair

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: arrays, dynamic programming, prefix maximum · Category: Kadanes Algorithm

> Brute force to optimized: checking every pair of spots versus one pass that keeps the best values[i] + i seen so far.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/best-sightseeing-pair  
Code editor: https://algorithmxlr8.io/solve-dsa/best-sightseeing-pair

## 1. Problem Statement

**Problem Summary:** Each sightseeing spot has a value. The score of a pair i < j is values[i] + values[j] + i - j. Return the largest score over all pairs.

| Aspect | Detail |
|---|---|
| Input | An integer array values with 2 to 5 * 10^4 spots |
| Output | The maximum of values[i] + values[j] + i - j over all i < j |
| Key Insight | Rewrite the score as (values[i] + i) + (values[j] - j) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximum over all pairs i < j" | Fix j and remember the best i to its left |
| The score splits into a part for i and a part for j | Prefix maximum of the i part |
| n up to 5 * 10^4 | O(n^2) pairs is too slow, aim for O(n) |

---

## 3. Understand the Problem

A pair scores the sum of its two values minus the distance between them, so a great spot far away can lose to a decent spot close by. The trick is to separate the score into what belongs to i and what belongs to j: values[i] + i depends only on the earlier spot and values[j] - j depends only on the later one. For a fixed j, the best partner is simply the earlier spot with the largest values[i] + i.

> **Analogy: The Best Shop Behind You**
> 
> You walk down a street and at each shop you ask which earlier shop would make the best pair with this one. Every earlier shop loses one point of appeal for each step you walk away from it. Instead of looking back at every shop, you carry one note with the best value plus position seen so far; subtracting your current position from it tells you how appealing that shop still is.

---

## 4. Understand with Examples

### Example: values = [8,1,5,2,6]

Pair (0, 2) scores 8 + 5 + 0 - 2 = 11. Pair (0, 4) scores 8 + 6 + 0 - 4 = 10 and pair (2, 4) scores 5 + 6 + 2 - 4 = 9, so 11 is the maximum.

### Example: values = [1,2]

There is only one pair: 1 + 2 + 0 - 1 = 2.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: values[i] + values[j] + i - j = (values[i] + i) + (values[j] - j).  
>   
> Observation 2: For a fixed j, only the largest values[i] + i among i < j matters.  
>   
> Observation 3: That largest value can be updated in O(1) each time j moves one step to the right.

So one left to right scan that keeps a running maximum is enough.

---

## 6. Brute Force Solution

Try every pair i < j, compute values[i] + values[j] + i - j, and keep the maximum.

**python**

```python
def max_score_sightseeing_pair(values):
    n = len(values)
    best = float("-inf")
    for i in range(n):
        for j in range(i + 1, n):
            best = max(best, values[i] + values[j] + i - j)
    return best
```

**java**

```java
class Solution {
    public int maxScoreSightseeingPair(int[] values) {
        int n = values.length;
        int best = Integer.MIN_VALUE;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                best = Math.max(best, values[i] + values[j] + i - j);
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxScoreSightseeingPair(vector<int>& values) {
        int n = values.size();
        int best = INT_MIN;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                best = max(best, values[i] + values[j] + i - j);
            }
        }
        return best;
    }
};
```

### Why the code is written this way

- The two loops list every valid pair i < j exactly once.
- The score formula is applied directly, so there is nothing else to prove.
- Starting the answer at the smallest possible value keeps the code safe for any input.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2).  
> **Space:** O(1).

**Limitation:** with 5 * 10^4 spots there are about 1.25 * 10^9 pairs, which is far too slow. For every j, the inner work searches again for the best i, even though that best i changes very little from one j to the next.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Rewrite the score as (values[i] + i) + (values[j] - j). Walk j from 1 to n - 1 and keep best = the maximum of values[i] + i over all i < j, starting with best = values[0] + 0. At each j, the best pair ending at j scores best + values[j] - j, so update the answer with it. Then let j become a candidate for later spots: best = max(best, values[j] + j). The order matters: score j against the spots before it first, and only then add j to the running maximum.

Splitting the score into an i part and a j part turns the pair search into a running maximum, giving one O(n) pass with O(1) memory.

---

## 9. Optimized Solution

### Dry run for values = [8,1,5,2,6]

| j | values[j] | best before j | best + values[j] - j | answer | best after j |
|---|---|---|---|---|---|
| 1 | 1 | 8 | 8 + 1 - 1 = 8 | 8 | max(8, 1 + 1) = 8 |
| 2 | 5 | 8 | 8 + 5 - 2 = 11 | 11 | max(8, 5 + 2) = 8 |
| 3 | 2 | 8 | 8 + 2 - 3 = 7 | 11 | max(8, 2 + 3) = 8 |
| 4 | 6 | 8 | 8 + 6 - 4 = 10 | 11 | max(8, 6 + 4) = 10 |

**python**

```python
def max_score_sightseeing_pair(values):
    best = values[0]
    answer = float("-inf")
    for j in range(1, len(values)):
        answer = max(answer, best + values[j] - j)
        best = max(best, values[j] + j)
    return answer
```

**java**

```java
class Solution {
    public int maxScoreSightseeingPair(int[] values) {
        int best = values[0];
        int answer = Integer.MIN_VALUE;
        for (int j = 1; j < values.length; j++) {
            answer = Math.max(answer, best + values[j] - j);
            best = Math.max(best, values[j] + j);
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxScoreSightseeingPair(vector<int>& values) {
        int best = values[0];
        int answer = INT_MIN;
        for (int j = 1; j < (int)values.size(); j++) {
            answer = max(answer, best + values[j] - j);
            best = max(best, values[j] + j);
        }
        return answer;
    }
};
```

### Why This Works

For a fixed j the score is (values[i] + i) + (values[j] - j), and the second part is the same for every i. So the best partner for j is the i < j with the largest values[i] + i, which is exactly what best holds when j is scored: every earlier index has already been folded into it, and j itself is added only afterwards. Taking the maximum over all j therefore finds the best pair overall.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n^2) | O(1) | Good to state first, too slow for 5 * 10^4 spots. |
| Running maximum of values[i] + i | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

When a pair score mixes i and j through a term such as i - j, try to split it into f(i) + g(j). Then the best partner for each j is a prefix maximum, and a quadratic pair search becomes a single pass.

### Common Mistakes

- Updating best with values[j] + j before scoring j, which pairs a spot with itself.
- Starting best at values[0] but running the loop from j = 0, which again pairs index 0 with itself.
- Keeping the maximum of values[i] alone and forgetting the + i part.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly two spots | The only pair: values[0] + values[1] - 1. |
| All values equal to v | Adjacent spots win with 2 * v - 1. |
| A big value far away versus a small value nearby | The distance penalty can make the nearby pair better, and the formula handles it automatically. |

### Interview Tips

Say the algebra out loud: values[i] + values[j] + i - j = (values[i] + i) + (values[j] - j). Once the interviewer sees the split, the running maximum is natural and the code is only a few lines.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now the score is values[i] + values[j] + j - i"**, think: the split becomes (values[i] - i) + (values[j] + j), so keep a running maximum of values[i] - i instead.

### Interview Follow-up Questions

- How would you also return the pair (i, j) that achieves the maximum?
- What if the two spots must be at least k positions apart?
- How does this relate to Best Time to Buy and Sell Stock?

### Pattern Connections

- Best Time to Buy and Sell Stock (the best earlier value for each later index).
- Maximum Difference Between Increasing Elements (a running minimum).
- Count Number of Bad Pairs (rewriting j - i expressions as f(i) and g(j)).

> **Complexity Summary**
> 
> Checking all pairs is O(n^2); keeping a running maximum of values[i] + i gives O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** split the pair score, keep a prefix maximum.
- **Split:** (values[i] + i) + (values[j] - j).
- **Order:** score j first, then add it to the maximum.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given an integer array values where values[i] represents the value of the ith sightseeing spot. Two sightseeing spots i and j have a distance j - i between them.

The score of a pair (i < j) of sightseeing spots is values[i] + values[j] + i - j: the sum of the values of the sightseeing spots, minus the distance between them.

Return the maximum score of a pair of sightseeing spots.

The two spots of a pair must be different, so i is strictly smaller than j. A spot with a high value that is far away can score less than a spot with a lower value that is close by, because every step of distance costs one point.

Input format: the first line is n. The second line has the n values of values.

Output format: a single integer, the maximum score of a pair of sightseeing spots.

## Examples

**Example 1**

```
Input:  values = [8,1,5,2,6]
Output: 11
```

i = 0, j = 2, values[i] + values[j] + i - j = 8 + 5 + 0 - 2 = 11
**Example 2**

```
Input:  values = [1,2]
Output: 2
```

There is only one pair: values[0] + values[1] + 0 - 1 = 1 + 2 - 1 = 2.

## Constraints

- `2 <= values.length <= 5 * 10^4`
- `1 <= values[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Split the score into a part that depends only on i and a part that depends only on j.

</details>

<details><summary>Hint 2</summary>

The score equals (values[i] + i) + (values[j] - j).

</details>

<details><summary>Hint 3</summary>

Scan j from left to right and keep the largest values[i] + i seen so far among the indices before j.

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
8 1 5 2 6
```

Expected output:

```
11
```
**Test 2**

Input:

```
2
1 2
```

Expected output:

```
2
```

