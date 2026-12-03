# Photo of The Sky

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: brute-force, implementation, math, sortings · Category: CF data Structures

> Splitting 2n scrambled coordinate values into an x group and a y group of n values each to minimize the resulting rectangle's area, using a sort and sliding window approach.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1013c-photo-of-the-sky  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1013c-photo-of-the-sky

## 1. Problem Statement

Pavel photographed n stars using a rectangular camera frame with sides parallel to the coordinate axes. He wrote down the x and y coordinates of every star, giving 2n numbers in total, but he wrote them down in random order and cannot tell which numbers were x-coordinates, which were y-coordinates, or which pairs belonged to the same star. We need to figure out how to assign these 2n numbers into n points, split into an x group of n values and a y group of n values, so that the smallest rectangle containing all the resulting points has the minimum possible area.

![The 2n numbers must be split into an x group and a y group of n values each, minimizing the resulting rectangle's area.](../images/cf-1013c-photo-of-the-sky/1786229048500-79002420.png)

*The 2n numbers must be split into an x group and a y group of n values each, minimizing the resulting rectangle's area.*

| Field | Detail |
|---|---|
| Problem Summary | Split 2n given numbers into an x group and a y group, each of size n, to minimize (max x minus min x) times (max y minus min y). |
| Input | First line has n. Second line has 2n integers, the coordinates in random order. |
| Output | The single minimal possible area of the rectangle. |
| Constraints | 1 <= n <= 100000, and 1 <= a_i <= 10^9 for every value. |
| Requirements | Values are not necessarily distinct, and the rectangle's area can be zero. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort and slide a fixed size window to minimize one range while accounting for the other. |
| Difficulty | Intermediate |
| Tags | Brute Force, Implementation, Math, Sortings |
| Interview Focus | Recognizing that after sorting, the group that should get the smallest range is best chosen as a contiguous block, and that only a small, countable number of block positions ever need checking. |

---

## 3. Understand the Problem

Once all 2n numbers are sorted, the overall spread from the smallest to the largest value is fixed no matter how the numbers are split. Whichever group ends up containing both the very smallest and the very largest number will always have this full spread as its range, since nothing can shrink it further. This means the real goal is to choose the other group, the one that should not have to carry this full spread, as tightly packed together as possible, which is achieved by making it a contiguous block in the sorted order.

> **A Simple Way to Picture This**
> 
> Picture the sorted numbers laid out on a number line. If one group already has to stretch across the entire line because it holds both extreme ends, then the smartest thing to do with the other group is to squeeze it into the narrowest possible neighboring stretch of exactly n consecutive sorted values. Sliding this narrow window along the line and checking each position is enough to find the best possible split.

---

## 4. Understand with Examples

### Example: the sample split

Sorting the sample values gives 1, 1, 2, 2, 3, 3, 3, 4. Taking the window 1, 1, 2, 2 as one group gives a range of 1, and the remaining group 3, 3, 3, 4 gives a range of 1 as well, since it holds the overall smallest and largest values only within its own narrow stretch here. The resulting area is 1 times 1, which equals 1, matching the known best answer for this case.

![Choosing the group that does not carry both extremes as a tight contiguous block in sorted order minimizes the overall area.](../images/cf-1013c-photo-of-the-sky/1786229052235-227568521.png)

*Choosing the group that does not carry both extremes as a tight contiguous block in sorted order minimizes the overall area.*

### Example: an interior window

If instead a window is chosen from somewhere in the middle of the sorted array, not touching either end, then the leftover group automatically contains both the smallest and largest overall values, so its range is always the full spread of the whole array. The area in that case is simply the window's own range multiplied by this fixed full spread.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: after sorting, whichever group contains both the global minimum and global maximum always has the full spread of the entire array as its range.  
>   
> Observation 2: the other group's range is minimized by keeping it as a tight, contiguous block of n consecutive sorted values, since spreading it out only makes its range larger.  
>   
> Observation 3: there are only n plus 1 distinct starting positions for a contiguous block of size n within 2n sorted values, so every meaningful candidate split can be checked directly.  
>   
> Observation 4: the two special positions, where the block sits exactly at the very start or the very end of the sorted array, need their own careful range calculation for the leftover group, since it does not automatically get the full spread in those two cases.

![Sliding a fixed size window across the sorted array and checking each position covers every meaningful way to split the values.](../images/cf-1013c-photo-of-the-sky/1786229054821-260109912.png)

*Sliding a fixed size window across the sorted array and checking each position covers every meaningful way to split the values.*

This reduces a problem that looks like it needs checking an enormous number of subsets into checking just n plus 1 window positions after one sort.

---

## 6. Brute Force Solution

A more direct but extremely slow way to think about this is to try every possible way of choosing which n of the 2n values become the x group, treating the rest as the y group, and compute the resulting area for each choice.

### Step by step algorithm

- Generate every possible way to choose n indices out of the 2n values to form the x group.
- For each choice, compute the range of the x group and the range of the remaining y group.
- Multiply the two ranges to get the area for this particular split.
- Keep track of the smallest area found across every possible split.

![Trying every possible split into two groups finds the best answer, but the number of splits explodes far too quickly.](../images/cf-1013c-photo-of-the-sky/1786229057244-453904125.png)

*Trying every possible split into two groups finds the best answer, but the number of splits explodes far too quickly.*

**python**

```python
from itertools import combinations


def main():
    n = int(input())
    a = list(map(int, input().split()))

    idx = list(range(2 * n))
    best = None
    # trying every way to choose which n indices become the x group
    # and treating the rest as the y group is correct but explodes fast
    for combo in combinations(idx, n):
        group_x = [a[i] for i in combo]
        group_y = [a[i] for i in idx if i not in combo]
        range_x = max(group_x) - min(group_x)
        range_y = max(group_y) - min(group_y)
        area = range_x * range_y
        if best is None or area < best:
            best = area

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every way to choose which n of the 2n values become the x
// group, out of C(2n, n) possibilities, is only shown conceptually here,
// since it is far too slow for anything but the tiniest n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would enumerate every size n subset as the
        // x group, compute both ranges, and keep the smallest product.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every way to choose which n of the 2n values become the x
// group, out of C(2n, n) possibilities, is only shown conceptually here,
// since it is far too slow for anything but the tiniest n.
int main() {
    // A real brute force would enumerate every size n subset as the
    // x group, compute both ranges, and keep the smallest product.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem statement, making correctness obvious.
- There are 2n choose n possible splits, a number that grows extremely fast even for moderate n.
- This becomes completely impractical once n grows past a very small size, far short of the actual constraints.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely considers every possible way to split the values and measures the real resulting area for each one.

> **Time and Space Complexity**
> 
> Time: O(2n choose n), which grows combinatorially and is only feasible for extremely small n.  
> Space: O(n), to store each candidate split.

With n allowed up to 100000, this combinatorial explosion makes the brute force completely unusable, so it only serves to confirm correctness on tiny cases.

---

## 8. Optimize the Solution

Instead of considering every possible split, we sort the values once and only check the n plus 1 ways to pick a contiguous block of n values as one group, using the fact that the other group's range is either the full spread of the array or a specific boundary adjusted value.

- Sort all 2n given values.
- Compute the full spread of the entire sorted array, the largest value minus the smallest value.
- For each of the n plus 1 possible starting positions of a size n contiguous window, compute the window's own range and the correct range of the leftover values, handling the two boundary positions separately.
- Multiply the two ranges for each position and keep track of the smallest area found.

---

## 9. Optimized Solution

### Dry run on the sample

Sorting the sample values gives 1, 1, 2, 2, 3, 3, 3, 4, with n equal to 4. Checking the window starting at position 0, which is 1, 1, 2, 2, its range is 1, and since this window touches the very start of the array, the leftover group's range uses the boundary formula, giving 4 minus 3, which is 1. The area for this position is 1 times 1, equal to 1, which turns out to be the smallest area found across all n plus 1 positions checked.

### Why This Works

Since sorting first guarantees that any contiguous block of values is automatically the tightest possible group of that size, and the only groups worth considering are exactly these contiguous blocks, checking every one of the limited number of valid starting positions is guaranteed to find the true minimum area. The two boundary positions, where the block touches either end of the sorted array, are handled with their own precise formula because the leftover group does not automatically span the full range in those particular cases.

![Sorting first and sliding a window of the right size across the array checks every candidate split efficiently.](../images/cf-1013c-photo-of-the-sky/1786229060005-430940881.png)

*Sorting first and sliding a window of the right size across the array checks every candidate split efficiently.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    a = sorted(map(int, input().split()))

    full_range = a[2 * n - 1] - a[0]
    best = None

    for i in range(n + 1):
        window_range = a[i + n - 1] - a[i]
        if i == 0:
            other_range = a[2 * n - 1] - a[n]
        elif i == n:
            other_range = a[n - 1] - a[0]
        else:
            other_range = full_range
        area = window_range * other_range
        if best is None or area < best:
            best = area

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[] a = new long[2 * n];
        for (int i = 0; i < 2 * n; i++) a[i] = sc.nextLong();
        Arrays.sort(a);

        long fullRange = a[2 * n - 1] - a[0];
        long best = Long.MAX_VALUE;

        for (int i = 0; i <= n; i++) {
            long windowRange = a[i + n - 1] - a[i];
            long otherRange;
            if (i == 0) otherRange = a[2 * n - 1] - a[n];
            else if (i == n) otherRange = a[n - 1] - a[0];
            else otherRange = fullRange;
            best = Math.min(best, windowRange * otherRange);
        }

        System.out.println(best);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(2 * n);
    for (auto& x : a) cin >> x;
    sort(a.begin(), a.end());

    long long fullRange = a[2 * n - 1] - a[0];
    long long best = LLONG_MAX;

    for (int i = 0; i <= n; i++) {
        long long windowRange = a[i + n - 1] - a[i];
        long long otherRange;
        if (i == 0) otherRange = a[2 * n - 1] - a[n];
        else if (i == n) otherRange = a[n - 1] - a[0];
        else otherRange = fullRange;
        best = min(best, windowRange * otherRange);
    }

    cout << best << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the values must be sorted at least once, and every one of the n plus 1 window positions only needs constant extra work, this approach already runs in the minimum possible time relative to sorting the input.

> **Why There Is Nothing Left to Improve**
> 
> Sorting the 2n values already takes the dominant share of the work, and checking every window position afterward only adds a linear amount on top, which cannot be avoided since every value must be read at least once.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset split) | O(2n choose n) | O(n) | Only useful for confirming correctness on tiny cases, hopelessly slow otherwise. |
| Optimized (sort and slide a window) | O(n log n) | O(n) | The expected answer, dominated entirely by the initial sort. |

---

## 12. Key Takeaways

The core idea is that after sorting, only contiguous blocks are ever worth considering as the tighter group, which shrinks a combinatorial explosion of possible splits down to a small, easily checkable set of window positions.

### Common Mistakes

- Forgetting to handle the two boundary window positions separately, where the leftover group does not automatically get the full spread of the array.
- Assuming any contiguous window automatically pairs with a full spread leftover group, which is only true for interior window positions.
- Not sorting the array before applying the sliding window logic, which breaks the entire approach.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1 | There is only one way to split two values into two groups of size one, giving an area of zero. |
| All values identical | Every possible split gives a range of zero for both groups, so the minimal area is zero. |
| Values with many duplicates | Sorting still groups duplicates together naturally, and the window logic continues to work correctly. |
| The overall minimum found at a boundary window | The special boundary formula correctly captures this case, rather than defaulting to the full spread formula. |

### Interview Tips

This problem is a strong test of recognizing that sorting turns an intractable combinatorial search into a small, structured set of candidates. Explaining clearly why only contiguous blocks need to be considered, and why the two boundary positions are special, shows careful, rigorous reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to check every possible split, think about what property the best possible group must have once the values are sorted.  
> If they say why are the two boundary window positions different, think about whether the leftover group still contains both the smallest and largest overall values in those specific cases.  
> If they say what if you needed to split into three groups instead of two, think about whether the same sorting and window idea could be extended, and how the boundary cases would multiply.

### Interview Follow up Questions

- How would you prove that the optimal group to shrink must always be a contiguous block after sorting?
- How would the approach change if the two resulting groups needed to have different, fixed sizes?
- What would change if the objective were to minimize the sum of the two ranges instead of their product?

### Pattern Connections

- Any problem where sorting first reveals that only a small number of contiguous candidate groups are ever worth checking.
- Sliding window problems where a fixed size window is moved across sorted data to find an extreme value efficiently.
- Problems involving minimizing a range, where sorting guarantees that the tightest possible group of a given size is always a contiguous block.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting the 2n values, followed by an O(n) sweep across all valid window positions, using O(n) space for the sorted array.

---

## 13. Final Summary

- Pattern: sort and slide a fixed size window to minimize one range while accounting for the other.
- Core Idea: after sorting, the tightest possible group of a given size is always a contiguous block, so only n plus 1 window positions ever need checking, with the two boundary positions handled specially.
- Time: O(n log n) for the optimized method, O(2n choose n) for the brute force method.
- Space: O(n) for both methods, to store the values.
- Most Important Observation: sorting turns a combinatorial explosion of possible splits into a small, structured set of contiguous window candidates.
- Interview Difficulty: intermediate, a clean example of using sorting to collapse an intractable search into a linear sweep.
- One line memory trick: sort first, then slide a window of size n and watch the two boundary positions.

---

# Practice in the code editor

## Problem

Pavel made a photo of his favourite stars in the sky. His camera takes a photo of all points of the sky that belong to some rectangle with sides parallel to the coordinate axes: all points (x, y) with x_1 <= x <= x_2 and y_1 <= y <= y_2. The area of this rectangle can be zero.

After taking the photo, Pavel wrote down the coordinates of n of his favourite stars which appeared in the photo. These points are not necessarily distinct; several stars can be at the same point.

Unfortunately the 2n numbers are written in random order all over his notepad, so it is impossible to tell which numbers are x coordinates, which are y coordinates and how they pair up into points.

Determine the possible dimensions of the photo. As there are many possible answers, find the one with the minimal possible area. In other words, split the 2n numbers into n x coordinates and n y coordinates in any way, and minimize (max x - min x) * (max y - min y).

Input format: The first line contains one integer n, the number of points. The second line contains 2n integers a_1, a_2, ..., a_{2n}, the coordinates in random order.

Output format: Print a single integer, the minimal area of a rectangle that could contain all the points.

## Examples

**Example 1**

```
Input:  n = 4, a = [4,1,3,2,3,2,1,3]
Output: 1
```

Use the x coordinates 1, 1, 2, 2 and the y coordinates 3, 3, 3, 4, for example points (1,3), (1,3), (2,3), (2,4). The rectangle is 1 by 1 with area 1. Area 0 is impossible because no value appears 4 times.
**Example 2**

```
Input:  n = 1, a = [1,1]
Output: 0
```

The only point is (1,1), so the rectangle has area 0.
**Example 3**

```
Input:  n = 3, a = [1,2,3,10,11,12]
Output: 4
```

Take x coordinates 1, 2, 3 and y coordinates 10, 11, 12. The rectangle is 2 by 2 with area 4, and no split does better.

## Constraints

- `1 <= n <= 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort the 2n values. Whichever group holds both the global min and max always has the full array's range.

</details>

<details><summary>Hint 2</summary>

The other group's range is minimized by making it a contiguous block of n sorted values; there are only n+1 such window positions to check.

</details>

<details><summary>Hint 3</summary>

Handle the two boundary window positions (touching either end of the sorted array) with their own range formula for the leftover group.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(2 * n);
    for (auto& x : a) cin >> x;

    // Write your solution here.
    // Sort, then slide a window of size n across the array, checking n+1 positions.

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
        long[] a = new long[2 * n];
        for (int i = 0; i < 2 * n; i++) a[i] = sc.nextLong();

        // Write your solution here.
        // Sort, then slide a window of size n across the array, checking n+1 positions.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Sort, then slide a window of size n across the array, checking n+1 positions.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.
// Sort, then slide a window of size n across the array, checking n+1 positions.

```

## Sample test cases

**Test 1**

Input:

```
4
4 1 3 2 3 2 1 3
```

Expected output:

```
1
```

