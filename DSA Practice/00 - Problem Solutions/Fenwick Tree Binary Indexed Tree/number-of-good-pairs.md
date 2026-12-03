# Number of Good Pairs

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: hash-table, array · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: checking every pair of indices directly versus a running count per value, accumulated in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-good-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-good-pairs

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums, return the number of "good pairs," where a good pair is an index pair (i, j) with i strictly less than j and nums[i] equal to nums[j].

![](../images/number-of-good-pairs/1785409257782-136554202.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | The count of index pairs with equal values |
| Goal | Count without checking every pair of indices directly |
| Constraints | 1 <= nums.length <= 100; 1 <= nums[i] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Pairs are only formed BETWEEN equal values | Group by value, then count pairs within each group |
| A value seen c times contributes exactly c choose 2 pairs | A running count per value, updated incrementally as each occurrence is encountered |

---

## 3. Understand the Problem

Count how many pairs of index positions hold the exact same value, considering (i, j) and (j, i) as the same pair (only counted once, with i less than j).

> **Analogy: Counting Handshakes Among People Wearing the Same Colored Shirt**
> 
> Picture a group of people, some wearing matching colored shirts, and counting every possible handshake between two people wearing the SAME color. For a color worn by c people, the number of such handshakes is exactly c choose 2.

![](../images/number-of-good-pairs/1785409259524-708811539.png)

*A value seen c times so far contributes c new pairs when one more occurrence appears*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 1, 1, 3]

The value 1 appears 3 times (3 choose 2 = 3 pairs), and the value 3 appears twice (1 pair), giving a total of 4.

---

## 5. How Should We Think?

Before checking every pair of indices directly, notice that pairs only ever form between equal values, so counting occurrences of each value directly gives the answer via a simple combinatorial formula.

> 💡 **Building the Intuition**
> 
> Observation 1: A good pair requires nums[i] to equal nums[j], so only pairs of indices sharing the same value ever count.  
>   
> Observation 2: If a value appears c times in total, the number of pairs among those c occurrences is exactly c choose 2, c times (c minus 1) divided by 2.  
>   
> Observation 3: Rather than computing c choose 2 after counting every occurrence, the SAME total can be built incrementally: each time a value is seen again, it forms a new pair with every occurrence already seen, adding exactly that many pairs.  
>   
> Observation 4: Tracking a running count per value in a hashmap, and adding the current count (before incrementing) to the answer at each occurrence, produces the correct total in one pass.

This leads to scanning nums once, maintaining a hashmap of value to occurrence count so far, and adding the current count to the answer before incrementing it, for every element.

---

## 6. Brute Force Solution

Check every pair of indices directly, counting those with equal values.

### Step by step algorithm

- For every pair of indices i less than j, check whether nums[i] equals nums[j].
- Count every pair that matches.

**python**

```python
def num_identical_pairs(nums):
    n = len(nums)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):              # every pair of indices, checked directly
            if nums[i] == nums[j]:
                count += 1
    return count
```

**java**

```java
public class Main {
    static int numIdenticalPairs(int[] nums) {
        int n = nums.length, count = 0;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {          // every pair of indices, checked directly
                if (nums[i] == nums[j]) count++;
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numIdenticalPairs(vector<int>& nums) {
    int n = nums.size(), count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {              // every pair of indices, checked directly
            if (nums[i] == nums[j]) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every pair of indices is compared directly, regardless of value.
- This repeats the same comparison work for every value, even though only same-valued pairs ever matter.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of indices examined.  
> **Space:** O(1).

**Limitation:** comparing every pair directly ignores the fact that only same-valued pairs matter; counting occurrences of each value directly gives the answer with a single pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why pairwise comparison is wasteful: the answer only depends on how many times each distinct value occurs, not on comparing every individual pair of positions.  
>   
> What formula replaces it: for a value occurring c times, it contributes c choose 2 pairs; summing this over every distinct value gives the total.  
>   
> How to compute this in one pass: track a running count per value in a hashmap; each time a value is seen, add its CURRENT count (before this occurrence) to the answer, then increment its count.  
>   
> The core idea: one pass, a hashmap of running counts, adding the current count to the answer at each occurrence.

Maintain a hashmap from value to how many times it has been seen so far. For each element in nums, add its current count in the hashmap to the running answer, then increment that count by 1.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3, 1, 1, 3]

| Element | Current count before | Added to answer | Count after |
|---|---|---|---|
| 1 | 0 | 0 | 1 |
| 2 | 0 | 0 | 1 |
| 3 | 0 | 0 | 1 |
| 1 | 1 | 1 | 2 |
| 1 | 2 | 2 | 3 |
| 3 | 1 | 1 | 2 |

![](../images/number-of-good-pairs/1785409262897-273202002.png)

*Optimized flow: running count per value, add the current count before incrementing*

**python**

```python
def num_identical_pairs(nums):
    counts = {}
    result = 0
    for x in nums:
        result += counts.get(x, 0)         # pairs with every earlier occurrence of this value
        counts[x] = counts.get(x, 0) + 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int numIdenticalPairs(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        int result = 0;
        for (int x : nums) {
            result += counts.getOrDefault(x, 0);      // pairs with every earlier occurrence
            counts.merge(x, 1, Integer::sum);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numIdenticalPairs(vector<int>& nums) {
    unordered_map<int,int> counts;
    int result = 0;
    for (int x : nums) {
        result += counts[x];                          // pairs with every earlier occurrence
        counts[x]++;
    }
    return result;
}
```

### Why This Works

Each time a value is seen, it forms a new pair with every occurrence of that same value already counted, exactly the running count stored in the hashmap. Summing this contribution at every occurrence exactly reproduces the total c choose 2 pairs for every distinct value, without ever computing that formula directly or comparing individual index pairs.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass.  
> **Space:** O(distinct values).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair directly) | O(n squared) | O(1) | Correct, but ignores the grouping-by-value structure. |
| Optimized (running count per value) | O(n) | O(distinct values) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Number of Good Pairs is a clean example of turning a pairwise counting problem into a per-value running-count accumulation, avoiding both the pairwise comparison and the need to compute a combinatorial formula after the fact.

### Common Mistakes

- Counting occurrences first, then applying the c choose 2 formula in a second pass, instead of accumulating directly in one pass (both work, but the running-count version is simpler to get right).
- Forgetting to increment the count AFTER adding it to the result, which would double count or miscount pairs.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All elements distinct | The count is 0, no pairs exist. |
| All elements identical | The count is n choose 2, the maximum possible. |

### Interview Tips

Explaining the running-count accumulation as equivalent to summing c choose 2 across values shows the underlying combinatorics clearly, even though the code itself never computes that formula explicitly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every pair"**, think: track a running count per value, adding it to the answer at each new occurrence.

### Interview Follow-up Questions

- How would you count pairs satisfying nums[i] equals nums[j] AND i times j is divisible by some k?
- How would this generalize to counting triples with all three values equal?

### Pattern Connections

- Any "count pairs sharing a property" problem, solvable by grouping and applying (or accumulating) a combinatorial count per group.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized running-count approach runs in O(n) time. Space is O(1) for the brute force and O(distinct values) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** a running count per value, accumulating pairs incrementally as each occurrence is seen.
- **Core Idea:** each new occurrence of a value pairs with every earlier occurrence already counted; adding the current count to the answer before incrementing captures this directly.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(distinct values) for the optimized approach.
- **Most Important Observation:** pairs only ever form between equal values, so grouping by value replaces pairwise comparison entirely.
- **Interview Difficulty:** a clean, quick counting problem once the per-value accumulation is recognized.
- **One line memory trick:** running count per value, add before incrementing.

---

# Practice in the code editor

## Problem

Given an array of integers nums, return the number of good pairs.

A pair (i, j) is called good if nums[i] == nums[j] and i < j.

Pairs are formed from indices, so every two positions holding the same value form exactly one good pair, and a single position is never paired with itself. A value that appears c times in the array therefore contributes c * (c - 1) / 2 good pairs, and values that appear only once contribute nothing.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print a single integer: the number of good pairs.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1,1,3]
Output: 4
```

There are 4 good pairs (0,3), (0,4), (3,4), (2,5), 0-indexed. The value 1 appears 3 times and gives 3 pairs, and the value 3 appears twice and gives 1 pair.
**Example 2**

```
Input:  nums = [1,1,1,1]
Output: 6
```

Each pair in the array is good: 4 equal values give 4 * 3 / 2 = 6 pairs.

## Constraints

- `1 <= nums.length <= 100`
- `1 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Pairs only form between equal values.

</details>

<details><summary>Hint 2</summary>

Track a running count per value in a hashmap.

</details>

<details><summary>Hint 3</summary>

Add the current count to the answer before incrementing it, for each element.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the count of good pairs.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of good pairs.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of good pairs.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the count of good pairs.

```

## Sample test cases

**Test 1**

Input:

```
6
1 2 3 1 1 3
```

Expected output:

```
4
```

