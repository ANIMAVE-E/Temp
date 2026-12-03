# Largest Perimeter Triangle

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: greedy, sorting, array, math · Category: Greedy

> Brute force to optimized: checking every triple versus sorting descending and scanning only adjacent triples.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/largest-perimeter-triangle  
Code editor: https://algorithmxlr8.io/solve-dsa/largest-perimeter-triangle

## 1. Problem Statement

**Problem Summary:** Given an array of integers representing side lengths, return the largest perimeter of a triangle that can be formed using three of these lengths, or 0 if no valid (non-degenerate) triangle can be formed. Three lengths a  c.

![](../images/largest-perimeter-triangle/1785426042320-282369617.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of positive integer side lengths |
| Output | The largest valid triangle perimeter, or 0 if none exists |
| Goal | Find this via sorting and checking adjacent triples, avoiding checking every combination |
| Constraints | 3 <= nums.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Largest perimeter satisfying the triangle inequality" | Sort descending; the largest values are the best candidates to check first |
| Triangle validity only depends on the two SMALLER sides summing past the largest | Checking adjacent triples in sorted order is sufficient, no need to check all combinations |

---

## 3. Understand the Problem

For three sorted lengths a  c. Sorting all lengths descending and checking consecutive triples (starting from the largest) finds the FIRST (and therefore largest possible) valid triangle quickly, since any valid triple found this way uses the largest possible values available.

> **Analogy: Finding the Largest Usable Set of Three Rulers**
> 
> Picture a collection of rulers of different lengths, wanting to pick three that could form a triangle (any two shorter ones must together exceed the longest) while maximizing the total length used. Sorting rulers from longest to shortest and checking the largest three first, then sliding down if they do not work, quickly finds the best usable set.

![](../images/largest-perimeter-triangle/1785426044056-426430228.png)

*Sorting descending and checking adjacent triples finds the largest valid triangle directly*

---

## 4. Understand with Examples

### Example: nums = [2, 1, 2]

Result: 5. Sorted descending: [2,2,1]; 2 < 2+1, so this triple is valid, giving perimeter 5.

---

## 5. How Should We Think?

Before checking every possible triple of side lengths, notice that sorting descending and checking ADJACENT triples suffices: if the two smaller of the current largest three do not exceed the largest, using any EVEN SMALLER values instead would only make the inequality harder to satisfy, so skipping past the current largest value (rather than trying non-adjacent combinations) is safe.

> 💡 **Building the Intuition**
> 
> Observation 1: For a sorted triple a  c, the tightest constraint being between the two smallest values and the largest.  
>   
> Observation 2: If the current largest three values (sorted) do not form a valid triangle, replacing the LARGEST of them with a smaller value cannot help, since a smaller largest value only makes the inequality a+b>c HARDER to violate in the wrong direction, actually wait, it makes it EASIER to satisfy since c decreases; but any valid replacement must still involve the two next-largest remaining values as candidates for a and b, which is exactly the next adjacent triple.  
>   
> Observation 3: This means scanning sorted (descending) triples in adjacent groups of three, moving one step at a time, correctly checks all PROMISING candidates without needing non-adjacent combinations.  
>   
> Observation 4: The first valid adjacent triple found (starting from the largest values) gives the largest possible perimeter, since any triple found later in the scan uses strictly smaller values.

This leads to sorting descending, then scanning adjacent triples from the largest values downward, returning the first triple satisfying the triangle inequality.

---

## 6. Brute Force Solution

Check every possible triple of side lengths directly, tracking the maximum valid perimeter found.

### Step by step algorithm

- For every triple of indices (i, j, k), check if the three lengths satisfy the triangle inequality.
- If valid, compute the perimeter and track the maximum found.
- Return the maximum valid perimeter, or 0 if none exists.

**python**

```python
def largest_perimeter_brute(nums):
    n = len(nums)
    best = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):                     # check every triple directly
                a, b, c = sorted([nums[i], nums[j], nums[k]])
                if a + b > c:
                    best = max(best, a + b + c)
    return best
```

**java**

```java
import java.util.*;

public class Main {
    static int largestPerimeterBrute(int[] nums) {
        int n = nums.length, best = 0;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {                    // check every triple directly
                    int[] t = {nums[i], nums[j], nums[k]};
                    Arrays.sort(t);
                    if (t[0] + t[1] > t[2]) best = Math.max(best, t[0] + t[1] + t[2]);
                }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestPerimeterBrute(vector<int>& nums) {
    int n = nums.size(), best = 0;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            for (int k = j + 1; k < n; k++) {                        // check every triple directly
                vector<int> t = {nums[i], nums[j], nums[k]};
                sort(t.begin(), t.end());
                if (t[0] + t[1] > t[2]) best = max(best, t[0] + t[1] + t[2]);
            }
    return best;
}
```

### Why the code is written this way

- Checking every triple directly implements the definition, guaranteed correct.
- This costs O(n cubed), unnecessary once sorting reduces the check to adjacent triples only.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n cubed).  
> **Space:** O(1) extra.

**Limitation:** sorting descending and checking only adjacent triples finds the largest valid perimeter in O(n log n) instead of O(n cubed).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every triple is unnecessary: once sorted descending, if the current three largest values fail the triangle inequality, no triple involving the CURRENT largest value could ever succeed either (since it would need even larger partners, which do not exist further left), so it can be permanently discarded.  
>   
> The adjacent-triple scan: after sorting descending, check nums[i], nums[i+1], nums[i+2] for each i in order; the FIRST one satisfying nums[i] < nums[i+1] + nums[i+2] gives the largest possible perimeter.  
>   
> Why non-adjacent triples never need checking: any non-adjacent choice would use a strictly smaller sum than the corresponding adjacent triple at the same starting position, so it could never produce a LARGER valid perimeter than what adjacent scanning would find first.  
>   
> The core idea: sort descending, scan adjacent triples, return the first valid one.

Sort nums descending. Scan i from 0 to n-3, checking if nums[i] < nums[i+1] + nums[i+2]; return their sum as soon as this holds. If no such triple is found, return 0.

---

## 9. Optimized Solution

### Dry run for nums = [2, 1, 2] (sorted descending: [2,2,1])

| i | Triple | Valid? | Result |
|---|---|---|---|
| 0 | [2,2,1] | 2 < 2+1 = 3, valid | return 2+2+1=5 |

![](../images/largest-perimeter-triangle/1785426046960-138349257.png)

*Sort descending, scan adjacent triples, return the first valid one*

**python**

```python
def largest_perimeter(nums):
    nums.sort(reverse=True)                              # sort descending
    for i in range(len(nums) - 2):
        if nums[i] < nums[i + 1] + nums[i + 2]:            # first valid adjacent triple
            return nums[i] + nums[i + 1] + nums[i + 2]
    return 0
```

**java**

```java
import java.util.*;

public class Main {
    static int largestPerimeter(int[] nums) {
        Integer[] boxed = Arrays.stream(nums).boxed().toArray(Integer[]::new);
        Arrays.sort(boxed, Collections.reverseOrder());       // sort descending
        for (int i = 0; i < boxed.length - 2; i++) {
            if (boxed[i] < boxed[i + 1] + boxed[i + 2]) {          // first valid adjacent triple
                return boxed[i] + boxed[i + 1] + boxed[i + 2];
            }
        }
        return 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestPerimeter(vector<int>& nums) {
    sort(nums.rbegin(), nums.rend());                        // sort descending
    for (int i = 0; i + 2 < (int)nums.size(); i++) {
        if (nums[i] < nums[i + 1] + nums[i + 2]) {                // first valid adjacent triple
            return nums[i] + nums[i + 1] + nums[i + 2];
        }
    }
    return 0;
}
```

### Why This Works

After sorting descending, if the three largest remaining values fail the triangle inequality, the current largest value cannot form a valid triangle with ANY other two values either, since those would need to sum to more than it, but no two LARGER values remain. Discarding it and moving to the next adjacent triple correctly and efficiently finds the first (and therefore largest-perimeter) valid triple.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra (or O(n) if the sort is not in-place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every triple | O(n cubed) | O(1) | Correct, but far slower than necessary. |
| Sort descending, scan adjacent triples | O(n log n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Largest Perimeter Triangle is a clean example of "sort, then only adjacent elements matter," since the triangle inequality's binding constraint is always between the two smallest and the largest of a sorted triple.

### Common Mistakes

- Using a non-strict inequality (>=) instead of strict (>) for the triangle validity check.
- Checking non-adjacent triples unnecessarily, missing the insight that adjacent triples alone suffice.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No valid triangle exists among any three lengths | Returns 0. |
| Exactly three lengths given | Directly checked as the only possible triple. |

### Interview Tips

Explicitly justifying WHY adjacent triples suffice after sorting (the discarded largest value cannot pair validly with any two remaining values either) shows precise understanding of the greedy argument's correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"largest/best selection satisfying a pairwise inequality among three sorted values"**, think: sort, then only adjacent elements need checking.

### Interview Follow-up Questions

- How would you find the SMALLEST valid triangle perimeter instead?
- How would you extend this to quadrilaterals or other polygon validity conditions?

### Pattern Connections

- Any "sort then check only adjacent elements" greedy problem, where the binding constraint only ever involves nearby sorted values.
- Valid Triangle Number, a related counting variant of the same triangle inequality condition.

> **Complexity Summary**
> 
> Checking every triple costs O(n cubed) time; sorting descending and scanning adjacent triples costs O(n log n) time, both using O(1) extra space.

---

## 12. Final Summary

- **Pattern:** sort, then only adjacent elements need checking, since the triangle inequality's binding constraint is local in sorted order.
- **Core Idea:** sort descending; return the first adjacent triple satisfying a < b + c.
- **Time:** O(n cubed) for checking every triple, O(n log n) for the optimized sort-and-scan.
- **Space:** O(1) extra for both.
- **Most Important Observation:** if the largest three values fail, the largest value can never form a valid triangle with anything, so it is safely discarded.
- **Interview Difficulty:** an accessible greedy problem built on the classic triangle inequality.
- **One line memory trick:** sort descending, check adjacent triples, return the first valid one.

---

# Practice in the code editor

## Problem

Given an integer array nums, return the largest perimeter of a triangle with a non-zero area, formed from three of these lengths. If it is impossible to form any triangle of a non-zero area, return 0.

Each element of nums can be used at most once, but different elements may have equal values. Three lengths a  c. If a + b == c the three sides lie on a line and the area is 0, so that does not count.

The perimeter of a triangle is the sum of its three side lengths.

Input format: The first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the largest perimeter of a valid triangle, or 0 if no valid triangle exists.

## Examples

**Example 1**

```
Input:  nums = [2,1,2]
Output: 5
```

You can form a triangle with the three side lengths 1, 2 and 2, because 1 + 2 > 2. Its perimeter is 1 + 2 + 2 = 5.
**Example 2**

```
Input:  nums = [1,2,1,10]
Output: 0
```

You cannot use the side lengths 1, 1 and 2 because 1 + 1 is not greater than 2. Any choice with 10 fails because the other two sides sum to at most 3. No triangle with a non-zero area can be formed, so the answer is 0.

## Constraints

- `3 <= nums.length <= 10^4`
- `1 <= nums[i] <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort nums in descending order.

</details>

<details><summary>Hint 2</summary>

Scan adjacent triples nums[i], nums[i+1], nums[i+2].

</details>

<details><summary>Hint 3</summary>

Return the first triple where the smallest value is less than the sum of the other two.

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
    // Print the largest perimeter, or 0.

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
        // Print the largest perimeter, or 0.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the largest perimeter, or 0.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the largest perimeter, or 0.

```

## Sample test cases

**Test 1**

Input:

```
3
2 1 2
```

Expected output:

```
5
```

