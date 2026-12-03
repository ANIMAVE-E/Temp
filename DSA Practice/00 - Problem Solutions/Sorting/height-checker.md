# Height Checker

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Sorting, Counting Sort, Array · Category: Sorting

> Count how many positions differ between the current array and its sorted version, using counting sort for the comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/height-checker  
Code editor: https://algorithmxlr8.io/solve-dsa/height-checker

## 1. Problem Statement

Students stand in a line with heights given by heights. If the students were instead sorted by height, some students would end up in different positions. Return the number of indices where the current heights array differs from what it would be if sorted in non-decreasing order.

![](../images/height-checker/1785062259676-652419536.png)

*Comparing the array against a sorted copy, position by position, counts the out-of-place entries.*

| Field | Details |
|---|---|
| Input | heights[] (current order) |
| Comparison | Against heights sorted in non-decreasing order |
| Output | Count of indices where the two differ |

---

## 2. Pattern Detection

"How many positions differ from the sorted version" is directly answered by comparing the array to a sorted copy of itself, position by position. Since heights are bounded small integers (typically up to 100 in this problem's constraints), a counting sort can build that sorted copy without an O(n log n) comparison sort.

> 💡 **Connection**
> 
> Counting sort is a good fit whenever values are known to fall within a small, bounded range, turning an O(n log n) sort into an O(n + range) one.

---

## 3. Understand the Problem

Picture a lineup of students by their current arrangement, and a second, ideal lineup sorted by height. At each position, if the student differs between the two lineups, that position counts as "out of place." The answer is simply how many positions are out of place.

![](../images/height-checker/1785062261811-769751719.png)

*Comparing the current lineup to the height-sorted lineup, position by position.*

- Build the sorted (expected) version of heights.
- Compare heights[i] to expected[i] for every index i.
- Count how many indices have a mismatch.

---

## 4. Understand with Examples

heights = [1,1,4,2,1,3]. Sorted expected = [1,1,1,2,3,4].

| Index | heights[i] | expected[i] | Match? |
|---|---|---|---|
| 0 | 1 | 1 | yes |
| 1 | 1 | 1 | yes |
| 2 | 4 | 1 | no |
| 3 | 2 | 2 | yes |
| 4 | 1 | 3 | no |
| 5 | 3 | 4 | no |

> **Answer**
> 
> There are 3 mismatched indices (2, 4, and 5), matching the expected output of 3.

---

## 5. How Should We Think?

Building the expected array with a general-purpose comparison sort works and is simple, costing O(n log n).

Since heights fall within a small known range (a common constraint for this specific problem), a counting sort builds the sorted expected array in O(n + range) by counting occurrences of each height value, then reconstructing the sorted order by walking through the possible values in increasing order and emitting each the number of times it occurred.

---

## 6. Brute Force Solution

Sort a copy of heights with a general comparison sort, then count mismatches against the original array.

**python**

```python
def height_checker(heights):
    n = len(heights)
    expected = sorted(heights)
    count = 0
    for i in range(n):
        if heights[i] != expected[i]:
            count += 1
    return count


if __name__ == "__main__":
    print(height_checker([1, 1, 4, 2, 1, 3]))
    print(height_checker([1, 2, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    static int heightChecker(int[] heights) {
        int n = heights.length;
        int[] expected = heights.clone();
        Arrays.sort(expected);
        int count = 0;
        for (int i = 0; i < n; i++) {
            if (heights[i] != expected[i]) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        System.out.println(heightChecker(new int[]{1, 1, 4, 2, 1, 3}));
        System.out.println(heightChecker(new int[]{1, 2, 3, 4, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int heightChecker(vector<int>& heights) {
    vector<int> expected = heights;
    sort(expected.begin(), expected.end());
    int count = 0;
    for (int i = 0; i < (int)heights.size(); i++) {
        if (heights[i] != expected[i]) count++;
    }
    return count;
}

int main() {
    vector<int> h1 = {1, 1, 4, 2, 1, 3};
    cout << heightChecker(h1) << endl;
    vector<int> h2 = {1, 2, 3, 4, 5};
    cout << heightChecker(h2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n log n) | Comparison sort of the copy |
| Space | O(n) | The sorted copy |

> **Note**
> 
> This is already an efficient and simple solution; the counting sort below trades the log n factor for a dependency on the value range, useful specifically because heights are known to be small bounded integers here.

---

## 8. Optimize the Solution

Count how many times each height value appears. Then walk through possible height values in increasing order, emitting each value as many times as it occurred, comparing each emitted value against the original array's next position, counting mismatches along the way. This builds and compares against the sorted order without an explicit comparison sort.

- Count occurrences of each height value into a counts array, sized to the maximum height plus one.
- Walk values from 0 to maxHeight; for each value, emit it counts[value] times, comparing to heights[idx] and advancing idx each time.
- Increment the mismatch count whenever the emitted expected value differs from the original.

---

## 9. Optimized Solution

**python**

```python
def height_checker(heights):
    max_height = max(heights)
    counts = [0] * (max_height + 1)
    for h in heights:
        counts[h] += 1

    count = 0
    idx = 0
    for value in range(max_height + 1):
        while counts[value] > 0:
            if heights[idx] != value:
                count += 1
            idx += 1
            counts[value] -= 1

    return count


if __name__ == "__main__":
    print(height_checker([1, 1, 4, 2, 1, 3]))
    print(height_checker([1, 2, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    static int heightChecker(int[] heights) {
        int maxHeight = 0;
        for (int h : heights) maxHeight = Math.max(maxHeight, h);

        int[] counts = new int[maxHeight + 1];
        for (int h : heights) counts[h]++;

        int count = 0, idx = 0;
        for (int value = 0; value <= maxHeight; value++) {
            while (counts[value] > 0) {
                if (heights[idx] != value) count++;
                idx++;
                counts[value]--;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        System.out.println(heightChecker(new int[]{1, 1, 4, 2, 1, 3}));
        System.out.println(heightChecker(new int[]{1, 2, 3, 4, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int heightChecker(vector<int>& heights) {
    int maxHeight = *max_element(heights.begin(), heights.end());
    vector<int> counts(maxHeight + 1, 0);
    for (int h : heights) counts[h]++;

    int count = 0, idx = 0;
    for (int value = 0; value <= maxHeight; value++) {
        while (counts[value] > 0) {
            if (heights[idx] != value) count++;
            idx++;
            counts[value]--;
        }
    }
    return count;
}

int main() {
    vector<int> h1 = {1, 1, 4, 2, 1, 3};
    cout << heightChecker(h1) << endl;
    vector<int> h2 = {1, 2, 3, 4, 5};
    cout << heightChecker(h2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, comparison sort | O(n log n) | O(n) |
| Optimized, counting sort | O(n + range) | O(range) |

---

## 11. Key Takeaways

- "Compare to the sorted version" problems are solved by directly building the sorted array and comparing position by position.
- Counting sort avoids the log n factor of a comparison sort whenever the value range is small and known in advance.
- This exact pattern, count occurrences then reconstruct sorted order by walking the value range, reapplies to any problem needing a sorted array of small-range integers.

---

## 12. Final Summary

Height Checker is solved by building the height-sorted expected array (via counting sort, since heights are small bounded integers) and comparing it position by position against the original array, counting mismatches in O(n + range) time.

---

# Practice in the code editor

## Problem

A school is trying to take an annual photo of all the students. The students are asked to stand in a single file line in non-decreasing order by height. Let this ordering be represented by the integer array expected where expected[i] is the expected height of the ith student in line.

You are given an integer array heights representing the current order that the students are standing in. Each heights[i] is the height of the ith student in line (0-indexed).

Return the number of indices where heights[i] != expected[i].

In other words, expected is heights sorted in non-decreasing order, and you count the positions where the two arrays differ. Students with equal heights are interchangeable, so only the height at each position matters.

Input format: the first line contains n, the number of students. The second line contains the n heights separated by spaces.

Output format: print a single integer, the number of positions where heights differs from expected.

## Examples

**Example 1**

```
Input:  heights = [1,1,4,2,1,3]
Output: 3
```

heights: [1,1,4,2,1,3], expected: [1,1,1,2,3,4]. Indices 2, 4, and 5 do not match.
**Example 2**

```
Input:  heights = [5,1,2,3,4]
Output: 5
```

heights: [5,1,2,3,4], expected: [1,2,3,4,5]. All indices do not match.
**Example 3**

```
Input:  heights = [1,2,3,4,5]
Output: 0
```

heights: [1,2,3,4,5], expected: [1,2,3,4,5]. All indices match.

## Constraints

- `1 <= heights.length <= 100`
- `1 <= heights[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Build a sorted copy of the array, representing the ideal (expected) order.

</details>

<details><summary>Hint 2</summary>

Compare the original array to the sorted copy at every index.

</details>

<details><summary>Hint 3</summary>

Count the number of indices where the two differ.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> heights(n);
    for (int i = 0; i < n; i++) cin >> heights[i];

    // Write your solution here.
    // Build a sorted copy of heights (the "expected" order). Compare
    // position by position against the original, counting mismatches.
    // Print the mismatch count.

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
        int[] heights = new int[n];
        for (int i = 0; i < n; i++) heights[i] = sc.nextInt();

        // Write your solution here.
        // Build a sorted copy of heights (the "expected" order). Compare
        // position by position against the original, counting mismatches.
        // Print the mismatch count.
    }
}

```

**python**

```python
def main():
    n = int(input())
    heights = list(map(int, input().split()))

    # Write your solution here.
    # Build a sorted copy of heights (the "expected" order). Compare
    # position by position against the original, counting mismatches.
    # Print the mismatch count.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const heights = data[1].split(' ').map(Number);

// Write your solution here.
// Build a sorted copy of heights (the "expected" order). Compare
// position by position against the original, counting mismatches.
// Print the mismatch count.

```

## Sample test cases

**Test 1**

Input:

```
6
1 1 4 2 1 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
0
```
**Test 3**

Input:

```
5
5 1 2 3 4
```

Expected output:

```
5
```

