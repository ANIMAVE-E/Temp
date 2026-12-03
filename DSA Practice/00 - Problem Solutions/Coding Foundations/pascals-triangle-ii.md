# Pascal's Triangle II

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: math, dynamic-programming · Category: Coding Foundations

> Brute force to optimized: building the whole triangle versus an in-place right-to-left update, then a direct multiplicative formula for just the target row.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/pascals-triangle-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/pascals-triangle-ii

## 1. Problem Statement

**Problem Summary:** Given rowIndex, return only that one row of Pascal's triangle, using no more than O(rowIndex) extra memory.

![](../images/pascals-triangle-ii/1784752833618-992232874.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given rowIndex, a 0-indexed row number, return only that one row of Pascal's triangle, using no more than O(rowIndex) extra space beyond the output itself. |
| Input | rowIndex, a non-negative integer. |
| Output | A list of integers, representing that one row. |
| Constraints | 0 <= rowIndex <= 33, the typical range for this problem. |
| Requirements | The output is a freshly built list, there is no input array to mutate. Crucially, the problem imposes an explicit O(rowIndex) extra space limit, which rules out some otherwise "correct" solutions outright. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Needing only one result out of a whole sequence of intermediate results, which unlocks skipping most, and eventually all, of the intermediate work. |
| Difficulty | Beginner |
| Tags | Math, Dynamic Programming |
| Interview Focus | Recognizing the explicit space constraint changes which solutions are acceptable, applying the right-to-left in-place update trick, and knowing the further direct-formula shortcut that skips every other row entirely. |

---

## 3. Understand the Problem

Given a number **rowIndex** (starting from 0), return only that one row of Pascal's triangle, using no more than O(rowIndex) extra memory beyond the row itself.

> **Analogy: Asking for Only One Level of the Bean Machine**
> 
> Picture the same bean machine from before, where each level counts the number of paths to every position. This time, someone only wants to know the counts for **one specific level**, say level 4, and has no interest in seeing every level that came before it. Building and keeping every earlier level just to answer about level 4 is more work and more shelf space than the question actually calls for.

![](../images/pascals-triangle-ii/1784638002456-273252677.png)

*Only the target row needs to exist in memory at the end*

---

## 4. Understand with Examples

### Example: rowIndex = 3

| rowIndex | Row | Why |
|---|---|---|
| 3 | 1, 3, 3, 1 | This is exactly row 3 of Pascal's triangle, the same values as always, just requested on its own. |

### Example: rowIndex = 0

| rowIndex | Row | Why |
|---|---|---|
| 0 | 1 | The very first row, always just a single 1, requested directly with nothing built before it. |

### Example: rowIndex = 1

The row at index 1 is simply **[1, 1]**, the second row of the triangle.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what the explicit space limit is actually telling us.

> 💡 **How Should We Think?**
> 
> Observation 1: The problem only asks for one specific row, not the whole triangle, and explicitly limits extra space to O(rowIndex), a strong hint that keeping every earlier row around is the wrong shape of solution.  
>   
> Observation 2: Building the target row still requires the values from the row directly above it, but once a row has been used to build the next one, that used-up row is never needed again.  
>   
> Observation 3: If only one row's worth of memory is reused instead of allocating a brand new row every time, the space requirement can be met exactly, as long as updates are done carefully so a value is not overwritten before something else still needs to read it.  
>   
> Observation 4: Taking this even further, the multiplicative single-row relationship used to build a row from its own earlier values means the target row's values can be computed directly, without ever building any of the earlier rows at all.

That reasoning alone already sketches the full path: reuse one array carefully, then realize even that single array's history is not strictly required.

---

## 6. Brute Force Solution

The most direct approach is to build the entire triangle from row 0 up to rowIndex, exactly as in the full triangle problem, and then return only the final row, discarding everything else that was built along the way.

### Step by step algorithm

- Start with row 0, which is just [1].
- Build each following row from the previous one, summing adjacent values.
- Keep every row built so far, even though only the last one will actually be returned.
- Once row rowIndex has been built, return it.

![](../images/pascals-triangle-ii/1784638004626-161629955.png)

*Brute force flow: build every row, but only the last one is ever used*

**python**

```python
def get_row(row_index):
    triangle = [[1]]                        # start with row 0
    for i in range(1, row_index + 1):
        prev = triangle[-1]
        current = [1] * (i + 1)               # every row starts filled with 1s at both edges
        for j in range(1, i):
            current[j] = prev[j - 1] + prev[j]  # sum the two values above
        triangle.append(current)              # keep every row, even ones we'll never use again
    return triangle[row_index]               # only the very last row is actually needed


if __name__ == "__main__":
    row_index = 3
    print(get_row(row_index))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> getRow(int rowIndex) {
        List<List<Integer>> triangle = new ArrayList<>();
        triangle.add(new ArrayList<>(List.of(1)));       // start with row 0
        for (int i = 1; i <= rowIndex; i++) {
            List<Integer> prev = triangle.get(triangle.size() - 1);
            List<Integer> current = new ArrayList<>(Collections.nCopies(i + 1, 1)); // start filled with 1s
            for (int j = 1; j < i; j++) {
                current.set(j, prev.get(j - 1) + prev.get(j));  // sum the two values above
            }
            triangle.add(current);                              // keep every row, even ones we'll never use again
        }
        return triangle.get(rowIndex);                         // only the very last row is actually needed
    }

    public static void main(String[] args) {
        int rowIndex = 3;
        Main solution = new Main();
        System.out.println(solution.getRow(rowIndex));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getRow(int rowIndex) {
    vector<vector<int>> triangle = {{1}};             // start with row 0
    for (int i = 1; i <= rowIndex; i++) {
        vector<int> prevRow = triangle.back();
        vector<int> current(i + 1, 1);                  // every row starts filled with 1s at both edges
        for (int j = 1; j < i; j++) {
            current[j] = prevRow[j - 1] + prevRow[j];      // sum the two values above
        }
        triangle.push_back(current);                     // keep every row, even ones we'll never use again
    }
    return triangle[rowIndex];                          // only the very last row is actually needed
}

int main() {
    int rowIndex = 3;
    for (int v : getRow(rowIndex)) {
        cout << v << " ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every previously built row is kept inside triangle, even though only the very last one will ever be returned, deliberately mirroring the full Pascal's Triangle solution to make the wasted memory obvious.
- The row-building logic itself, 1s at the edges, sum of the two above for interior positions, is identical to the full triangle problem, since a single row of Pascal's triangle is built by exactly the same rule as any other row.
- The target row is indexed out at the very end, discarding every other row implicitly, which is exactly the wasted work the next sections remove.

---

## 7. Analyze the Brute Force

This works because it directly builds the triangle level by level, and the requested row is guaranteed to be present once the loop finishes.

> **Time and Space Complexity**
> 
> **Time:** O(rowIndex squared), since building each of the rowIndex rows costs work proportional to its own length.  
> **Space:** O(rowIndex squared), since every earlier row is kept in memory alongside the final one, even though the problem only asks for O(rowIndex) space.

**Limitation:** only the most recently built row is ever needed to build the next one. Every row before that is dead weight, taking up memory that the problem's own space requirement says should not be used.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why keeping every row works but wastes memory: the problem explicitly only wants O(rowIndex) space, and storing rowIndex separate rows uses far more than that.  
>   
> What is actually needed at each step: only the most recently built row, since that is the only one the next row's values depend on.  
>   
> Can one single array be reused across every row instead of allocating a new one each time: yes, as long as updates happen in an order that never reads an already-overwritten value.  
>   
> Which direction avoids that problem: updating right to left, since position j's new value depends on the old value at position j minus 1, which has not been touched yet if positions are updated from the right end inward.  
>   
> The core idea: reuse a single growing array, updated in place from right to left.

Instead of storing every row, reuse a **single array** and update it in place as each new row is built. The trick is updating positions from right to left: since position j's new value depends on the old value at position j minus 1, updating right to left means that old value has not been overwritten yet when it is needed.

This keeps only one row worth of memory alive at any time, exactly matching the O(rowIndex) space requirement.

---

## 9. Optimized Solution

Start with a single row containing just [1]. For each new row, append a trailing 1, then walk backward from the second-to-last position to position 1, updating each value in place by adding the value to its left.

### Dry run for rowIndex = 3

| i | Row after append | Row after right-to-left update | Why |
|---|---|---|---|
| 1 | 1, 1 | 1, 1 (no interior positions to update) | A row of length 2 has only two edge positions, nothing interior to update yet. |
| 2 | 1, 1, 1 | 1, 2, 1 | The single interior position sums the two values that were there before this pass started. |
| 3 | 1, 2, 1, 1 | 1, 3, 3, 1 | Updating from the rightmost interior position inward ensures each read happens before its neighbor is overwritten. |

![](../images/pascals-triangle-ii/1784638006565-291346091.png)

*Optimized flow: one array, updated right to left, reused across every row*

**python**

```python
def get_row(row_index):
    row = [1]                                # row 0 is just a single 1
    for i in range(1, row_index + 1):
        row.append(1)                          # extend with the new trailing 1
        for j in range(i - 1, 0, -1):
            row[j] = row[j] + row[j - 1]         # update in place, right to left so nothing is overwritten early
    return row


if __name__ == "__main__":
    row_index = 3
    print(get_row(row_index))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> getRow(int rowIndex) {
        List<Integer> row = new ArrayList<>();
        row.add(1);                                    // row 0 is just a single 1
        for (int i = 1; i <= rowIndex; i++) {
            row.add(1);                                  // extend with the new trailing 1
            for (int j = i - 1; j > 0; j--) {
                row.set(j, row.get(j) + row.get(j - 1));   // update in place, right to left so nothing is overwritten early
            }
        }
        return row;
    }

    public static void main(String[] args) {
        int rowIndex = 3;
        Main solution = new Main();
        System.out.println(solution.getRow(rowIndex));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getRow(int rowIndex) {
    vector<int> row = {1};                     // row 0 is just a single 1
    for (int i = 1; i <= rowIndex; i++) {
        row.push_back(1);                        // extend with the new trailing 1
        for (int j = i - 1; j > 0; j--) {
            row[j] = row[j] + row[j - 1];           // update in place, right to left so nothing is overwritten early
        }
    }
    return row;
}

int main() {
    int rowIndex = 3;
    for (int v : getRow(rowIndex)) {
        cout << v << " ";
    }
    cout << endl;
    return 0;
}
```

### Why This Works

This works because updating from right to left guarantees that whenever position j is about to be updated, to become the sum of the old position j and the old position j minus 1, position j minus 1 has not been touched yet during this pass, so its value is still the correct one from the previous row. Updating left to right instead would overwrite position j minus 1 before position j gets a chance to read its original value, silently corrupting the result.

| Case | What Happens | Result |
|---|---|---|
| Update direction is right to left | Every position reads its left neighbor's untouched, previous-row value before that neighbor is itself updated | Correct row values, identical to building a fresh row each time |
| Update direction is left to right (incorrect) | A position's left neighbor gets overwritten with its new value before the current position reads it | Wrong values, since the current position ends up summing two already-updated numbers instead of the original row above |

### Code walkthrough

- row.append(1) extends the array by exactly one position before the inner update loop runs, since every new row is exactly one element longer than the row before it.
- The inner loop runs from i minus 1 down to just above 0, specifically skipping position 0, since the very first position in every row is always 1 and never needs updating.
- Each update reads the value just to its left before that neighboring position can possibly be overwritten in this same pass, precisely because the loop counts downward.

> **Time and Space Complexity**
> 
> **Time:** O(rowIndex squared), still building every intermediate row along the way.  
> **Space:** O(rowIndex), a genuine improvement, only a single array is ever alive, exactly meeting the problem's space requirement.

---

## 10. Further Optimization: Skip the Intermediate Rows Entirely

The optimized solution still does O(rowIndex squared) work, because it builds every row from 0 up to rowIndex along the way, even though none of those intermediate rows are ever returned. The multiplicative binomial coefficient relationship makes it possible to compute the target row's values **directly**, one position at a time, with no intermediate rows built at all.

### Dry run for rowIndex = 4

| Position | Computation | Value | Why |
|---|---|---|---|
| 0 | Starting value | 1 | Every row begins with a 1, the seed value the rest is built from. |
| 1 | 1 times (4 minus 1 plus 1) over 1 | 4 | Built entirely from the previous value in this same row, no other row referenced at all. |
| 2 | 4 times (4 minus 2 plus 1) over 2 | 6 | Same relationship applied again, still no other row involved. |
| 3 | 6 times (4 minus 3 plus 1) over 3 | 4 | Same step again. |
| 4 | 4 times (4 minus 4 plus 1) over 4 | 1 | The final value, arriving back at 1 exactly as expected. |

![](../images/pascals-triangle-ii/1784638009623-567648524.png)

*Further optimization: compute the target row directly, no other rows ever built*

**python**

```python
def get_row(row_index):
    row = [1]                                  # first value is always 1
    value = 1
    for col in range(1, row_index + 1):
        value = value * (row_index - col + 1) // col  # build directly from the previous value only
        row.append(value)
    return row


if __name__ == "__main__":
    row_index = 3
    print(get_row(row_index))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> getRow(int rowIndex) {
        List<Integer> row = new ArrayList<>();
        row.add(1);                                    // first value is always 1
        long value = 1;
        for (int col = 1; col <= rowIndex; col++) {
            value = value * (rowIndex - col + 1) / col;   // build directly from the previous value only
            row.add((int) value);
        }
        return row;
    }

    public static void main(String[] args) {
        int rowIndex = 3;
        Main solution = new Main();
        System.out.println(solution.getRow(rowIndex));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getRow(int rowIndex) {
    vector<int> row = {1};                     // first value is always 1
    long long value = 1;
    for (int col = 1; col <= rowIndex; col++) {
        value = value * (rowIndex - col + 1) / col;  // build directly from the previous value only
        row.push_back((int) value);
    }
    return row;
}

int main() {
    int rowIndex = 3;
    for (int v : getRow(rowIndex)) {
        cout << v << " ";
    }
    cout << endl;
    return 0;
}
```

### Code walkthrough

- Unlike the in-place update version, this loop never references any previous row at all, not even implicitly, every new value is derived purely from the immediately preceding value within the same target row.
- The formula value times (rowIndex minus col plus 1) divided by col is the same multiplicative binomial coefficient relationship used to build a single row directly in the full Pascal's Triangle problem, applied here as the entire solution rather than as a further refinement on top of a row-by-row build.
- Because no row before rowIndex is ever constructed, not even temporarily, this is the only version whose time complexity actually matches its space complexity, both O(rowIndex).

> **Time and Space Complexity**
> 
> **Time:** O(rowIndex), a genuine complexity class improvement, since only the target row's own positions are ever touched, no earlier rows are built at all.  
> **Space:** O(rowIndex), matching the required output size exactly, with no auxiliary structure beyond it.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (build and keep every row) | O(rowIndex squared) | O(rowIndex squared), every row kept | Positions within the returned row must stay in order, position 0 through rowIndex | Correct, but violates the problem's own explicit O(rowIndex) space requirement. |
| Optimized (single array, right-to-left in-place update) | O(rowIndex squared) | O(rowIndex), exactly meeting the stated requirement | Positions within the returned row must stay in order, position 0 through rowIndex | Good default answer, satisfies the space requirement while staying simple to reason about. |
| Further optimized (direct multiplicative formula) | O(rowIndex) | O(rowIndex) | Positions within the returned row must stay in order, position 0 through rowIndex | Strongest answer, the only version where time and space both match the tightest possible bound. |

---

## 12. Key Takeaways

The core pattern here is recognizing that **needing only one result**, instead of every intermediate result along the way, often opens the door to a direct formula that skips the intermediate work entirely. Going from "build everything, keep everything" to "build everything, keep only the latest" to "compute only the answer directly" is a natural progression worth applying whenever a problem asks for just one output out of a whole sequence.

### Common Mistakes

- Updating the in-place row from left to right instead of right to left, which overwrites values before they are used and produces wrong answers.
- Forgetting that rowIndex is 0-indexed, so rowIndex = 0 should return just [1].
- Recomputing the entire triangle when the problem specifically only wants one row, missing the O(rowIndex) space requirement.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| rowIndex = 0 | Returns [1] immediately, with no updates or intermediate rows needed at all. |
| rowIndex = 1 | The smallest row with an actual pair of values, [1, 1], a good check that the update loop correctly handles a very short row. |
| Larger rowIndex values | The multiplicative approach's time savings become most noticeable here, since it is the only version that avoids O(rowIndex squared) work entirely. |

### Interview Tips

This problem is a natural follow up to the full Pascal's Triangle problem, and interviewers often use it specifically to test whether a candidate notices the tighter space requirement and adapts accordingly. Proposing the right-to-left in-place update, and then the direct multiplicative formula, shows a clear progression of tightening both space and time.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this in O(rowIndex) space"**, think: reuse one array, updated right to left, instead of storing every row.  
> If the interviewer says **"why right to left specifically"**, think: it is the only update order that never reads an already-overwritten value.  
> If the interviewer says **"can you avoid building any earlier rows at all"**, think: the direct multiplicative formula computes the target row's values with no other row ever built.

### Interview Follow-up Questions

- Why does updating left to right silently produce wrong answers, while right to left does not?
- Why is the direct multiplicative solution the only one where time complexity matches the required space complexity?
- How would you adapt the right-to-left in-place technique to a problem with a different recurrence relation?
- Can you compute a single specific value within the row, without building the rest of the row at all?
- What would change about the space requirement if the problem asked for two arbitrary rows instead of just one?

### Pattern Connections

- The full Pascal's Triangle problem, whose row-above recurrence and multiplicative single-row shortcut are both reused here, just applied to a single target row instead of every row.
- Any 1D dynamic programming problem where a 2D table can be collapsed down to a single reused array, provided updates happen in the correct direction relative to their dependencies.
- The 0/1 knapsack style right-to-left update trick, which uses the exact same reasoning: updating in an order that avoids reading an already-overwritten value in the same pass.
- "Only the final result matters" problems in general, where skipping every intermediate state, not just compressing it, is possible once the direct relationship between input and output is understood.

> **Complexity Summary**
> 
> The brute force approach uses O(rowIndex squared) time and space. The in-place right-to-left update brings space down to O(rowIndex) while keeping O(rowIndex squared) time. The multiplicative formula reaches the strongest result, O(rowIndex) time and O(rowIndex) space, a genuine complexity class improvement on both fronts by never building any row except the one actually requested.

---

## 13. Final Summary

- **Pattern:** needing only one result out of a whole sequence of intermediate results, which unlocks first a memory optimization, reuse one array, then a full skip of the intermediate work, a direct formula.
- **Core Idea:** a single array can be reused across every row if updates happen right to left, so an old value is never read after being overwritten; going further, the multiplicative row relationship lets the target row be computed directly with no other row ever built.
- **Time:** O(rowIndex squared) for the brute force and optimized versions, O(rowIndex) for the further optimized direct formula.
- **Space:** O(rowIndex squared) for the brute force, O(rowIndex) for both optimized versions.
- **Most Important Observation:** this problem's real constraint is the explicit O(rowIndex) space requirement, which rules out the brute force outright regardless of how correct it is, and rewards recognizing that only one row's memory, or none at all, is ever truly needed.
- **Interview Difficulty:** easy to get a correct but space-violating answer; meeting the actual stated space requirement, and then removing intermediate rows entirely, is what separates the answers.
- **One line memory trick:** update right to left to reuse one array, or skip rows entirely with the multiplicative formula.

---

# Practice in the code editor

## Problem

Given an integer rowIndex, return the rowIndex-th (0-indexed) row of the Pascal's triangle.

In Pascal's triangle, each number is the sum of the two numbers directly above it. Row 0 is [1], row 1 is [1,1], and every row starts and ends with 1. Row rowIndex contains exactly rowIndex + 1 numbers, and its k-th number (0-indexed) equals the binomial coefficient C(rowIndex, k).

Follow up: Could you optimize your algorithm to use only O(rowIndex) extra space?

Input format: A single line containing the integer rowIndex.

Output format: Print the rowIndex + 1 numbers of that row on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  rowIndex = 3
Output: [1,3,3,1]
```

The rows are [1], [1,1], [1,2,1], [1,3,3,1]. Row 3 is built from row 2: 1 + 2 = 3 and 2 + 1 = 3.
**Example 2**

```
Input:  rowIndex = 0
Output: [1]
```

Row 0 is the single value 1.
**Example 3**

```
Input:  rowIndex = 1
Output: [1,1]
```

Row 1 starts and ends with 1 and has no inner numbers.

## Constraints

- `0 <= rowIndex <= 33`

## Hints

<details><summary>Hint 1</summary>

You could build every row from row 0 up to rowIndex and simply return the last one built.

</details>

<details><summary>Hint 2</summary>

Each new row can be derived from the previous row alone; you never need any row further back than that.

</details>

<details><summary>Hint 3</summary>

Try updating a single row array in place, working from right to left, so you do not overwrite a value you still need to read.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int rowIndex;
    cin >> rowIndex;

    // Write your solution here.
    // Print the rowIndex-th row (0-indexed) of Pascal's Triangle,
    // as space-separated integers on one line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rowIndex = sc.nextInt();

        // Write your solution here.
        // Print the rowIndex-th row (0-indexed) of Pascal's Triangle,
        // as space-separated integers on one line.
    }
}

```

**python**

```python
def main():
    row_index = int(input())

    # Write your solution here.
    # Print the row_index-th row (0-indexed) of Pascal's Triangle,
    # as space-separated integers on one line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const rowIndex = parseInt(data[0]);

// Write your solution here.
// Print the rowIndex-th row (0-indexed) of Pascal's Triangle,
// as space-separated integers on one line.

```

## Sample test cases

**Test 1**

Input:

```
3
```

Expected output:

```
1 3 3 1
```
**Test 2**

Input:

```
0
```

Expected output:

```
1
```
**Test 3**

Input:

```
1
```

Expected output:

```
1 1
```

