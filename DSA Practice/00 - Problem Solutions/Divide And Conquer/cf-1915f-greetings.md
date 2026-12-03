# Greetings

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, sorting · Category: Divide And Conquer

> Count how many pairs of same-speed walkers ever meet, by recognizing meetings only happen between fully nested journeys, reducing the problem to counting inversions via merge sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1915f-greetings  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1915f-greetings

## Problem Statement

There are n people on a number line, each starting at a point and walking rightward at the same constant speed toward their own destination, stopping once they arrive. Whenever 2 people occupy the same point at the same moment, whether moving or already stopped, they greet each other once. Given every person's start and end point, all distinct, find the total number of greetings.

![Two people greet exactly once if their positions ever coincide, whether both are still moving or one has already stopped at its destination.](../images/cf-1915f-greetings/1786272191609-658893605.png)

*Two people greet exactly once if their positions ever coincide, whether both are still moving or one has already stopped at its destination.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many pairs of people, each walking rightward at the same speed between their own start and end points, ever occupy the same position at the same time. |
| Input | Multiple test cases, each giving n and the start and end points of each person. |
| Output | For each test case, the total number of greetings. |
| Constraints | n is up to 200000, with the sum of n across all test cases also bounded by 200000, and coordinates up to 1000000000 in magnitude. |
| Requirements | All 2n start and end points within a test case are guaranteed distinct, and every person moves strictly rightward before stopping permanently at their destination. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reducing a physical meeting condition to counting inversions between paired values, solvable efficiently with a merge sort based divide and conquer count. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Sorting |
| Interview Focus | Recognizing that since everyone moves at the same speed, 2 people only ever meet when one person's entire journey is fully nested inside another's, and that counting such nested pairs is exactly the classic inversion counting problem. |

---

## Understand the Problem

Since every person moves at exactly the same constant speed, 2 people who are both still moving maintain a permanently constant gap between them, meaning they can never meet while both are actively walking. A meeting can only happen once one person has already stopped at their destination and the other, still moving, later passes directly through that exact stopped position. This is only possible when one person's entire journey lies completely inside the other's journey, since the outer person's path must fully cover the inner person's stopping point somewhere after the inner person has already arrived there.

> **A Simple Way to Picture This**
> 
> Picture 2 walkers on parallel lanes, moving at identical pace, always staying the same distance apart while both are still walking. The only way their positions can ever coincide is if one walker finishes early and simply waits there, and the other walker's entire route happens to pass straight through that exact spot on the way to somewhere further along.

---

## Understand with Examples

### Example: person 1 goes from 2 to 3, person 2 goes from 1 to 4

Person 1's entire journey, from 2 to 3, lies completely inside person 2's journey, from 1 to 4. Person 1 stops at 3 first, and person 2, still moving toward 4, later passes directly through position 3, greeting person 1 there. This matches the expected output of exactly 1 greeting.

![A journey completely nested inside another's guarantees a greeting, since the outer traveler eventually passes through the exact point where the inner traveler has already stopped.](../images/cf-1915f-greetings/1786272193658-200602858.png)

*A journey completely nested inside another's guarantees a greeting, since the outer traveler eventually passes through the exact point where the inner traveler has already stopped.*

### Example: [1,2], [3,4], [5,6], [7,8]

Every one of these 4 journeys is entirely disjoint from every other, with no journey nested inside any other and no overlapping ranges at all. Since none of these conditions for meeting are ever satisfied, the total number of greetings is 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since everyone shares the exact same speed, any 2 people who are both still actively moving maintain a constant, unchanging gap between them, ruling out any meeting during that shared moving phase.  
>   
> Observation 2: a meeting can only occur once the person with the earlier stopping point has already arrived and is permanently parked there, waiting for the other, still moving person to potentially pass through that exact spot later.  
>   
> Observation 3: the other, still moving person only passes through that stopped point if their own journey's range fully contains it, meaning their starting point is earlier and their ending point is later than the stopped person's entire journey, which is exactly the definition of 1 journey being fully nested inside the other.  
>   
> Observation 4: sorting all the journeys by their starting point, 2 journeys are nested in exactly this required way precisely when the one starting earlier also ends later, which is exactly what counting inversions in the sequence of ending points, after sorting by starting point, directly measures.

![Sorting journeys by starting point and counting how many pairs have their ending points appear out of increasing order directly counts every nested, greeting pair.](../images/cf-1915f-greetings/1786272195812-828546414.png)

*Sorting journeys by starting point and counting how many pairs have their ending points appear out of increasing order directly counts every nested, greeting pair.*

This turns the whole problem into sorting all journeys by their starting point, then counting inversions in the resulting sequence of ending points, since each inversion corresponds to exactly 1 pair of journeys where the one starting earlier also ends later, guaranteeing a greeting.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible pair of people directly, simulating their positions over time to determine whether they ever actually coincide.

### Step by step algorithm

- For every possible pair of people, determine both of their journey durations based on their start and end points.
- Simulate or algebraically check their positions across every relevant time interval, accounting for whichever person stops moving first.
- Determine whether their positions ever coincide at any point during this simulation.
- Sum up the total count of pairs that are found to meet.

![Checking every possible pair directly and simulating their positions over time finds the answer, but at overwhelming cost as the number of people grows.](../images/cf-1915f-greetings/1786272198312-504775582.png)

*Checking every possible pair directly and simulating their positions over time finds the answer, but at overwhelming cost as the number of people grows.*

**python**

```python
def brute_force(people):
    n = len(people)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            a1, b1 = people[i]
            a2, b2 = people[j]
            if a1 < a2 and b2 < b1:
                count += 1
            elif a2 < a1 and b1 < b2:
                count += 1
    return count
```

**java**

```java
static long bruteForce(int[][] people) {
    int n = people.length;
    long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            int a1 = people[i][0], b1 = people[i][1];
            int a2 = people[j][0], b2 = people[j][1];
            if ((a1 < a2 && b2 < b1) || (a2 < a1 && b1 < b2)) count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
long long bruteForce(vector<pair<int,int>>& people) {
    int n = people.size();
    long long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            int a1 = people[i].first, b1 = people[i].second;
            int a2 = people[j].first, b2 = people[j].second;
            if ((a1 < a2 && b2 < b1) || (a2 < a1 && b1 < b2)) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every possible pair of people is checked directly, covering every conceivable combination.
- For each pair, the nesting condition, one journey's range fully containing the other's, is checked directly using their start and end points.
- The total count of pairs satisfying this nesting condition is accumulated as the answer.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly, but the number of pairs grows quadratically with n, making this approach infeasible once n grows large, especially given n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n squared), infeasible for large n.  
> Space: O(1) per pair check.

The brute force wastes enormous effort checking every pair individually, when sorting by starting point and counting inversions in the ending points directly computes the same total using a well known efficient divide and conquer technique.

---

## Optimize the Solution

Sort all journeys by their starting point, then count inversions in the resulting sequence of ending points using a merge sort based divide and conquer approach.

- Sort every person's journey by their starting point in increasing order.
- Extract the sequence of ending points in this sorted order.
- Count the number of inversions in this sequence, where an inversion is a pair of positions where an earlier ending point value is larger than a later one.
- Report this inversion count as the total number of greetings.

---

## Optimized Solution

### Dry run for [(2, 6), (3, 9), (4, 5), (1, 8), (7, 10), (-2, 100)]

Sorting by starting point gives the order starting at negative 2, then 1, then 2, then 3, then 4, then 7, with corresponding ending points 100, 8, 6, 9, 5, 10. Counting inversions in this ending point sequence, where an earlier value exceeds a later one, gives a total of 9 inversions, matching the expected output exactly.

### Why This Works

Since a greeting only ever occurs when one journey is fully nested inside another, and sorting by starting point ensures the earlier journey in the sorted order always started first, checking whether its ending point is larger than a later journey's ending point exactly captures the nesting condition, since a larger ending point combined with an earlier starting point means the earlier journey's range fully contains the later one. Counting all such pairs is precisely the definition of counting inversions, a problem efficiently solvable in log linear time using a merge sort based divide and conquer approach that counts cross inversions during each merge step.

![Counting inversions in the ending point sequence, after sorting by starting point, directly counts every nested pair that results in a greeting.](../images/cf-1915f-greetings/1786272200183-544714095.png)

*Counting inversions in the ending point sequence, after sorting by starting point, directly counts every nested pair that results in a greeting.*

### Code walkthrough

**python**

```python
def merge_count(arr):
    if len(arr) <= 1:
        return arr, 0
    mid = len(arr) // 2
    left, inv_left = merge_count(arr[:mid])
    right, inv_right = merge_count(arr[mid:])
    merged = []
    i = j = 0
    inversions = inv_left + inv_right
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
            inversions += len(left) - i
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged, inversions


def solve(people):
    people_sorted = sorted(people, key=lambda p: p[0])
    bs = [p[1] for p in people_sorted]
    _, inversions = merge_count(bs)
    return inversions
```

**java**

```java
static long solve(int[][] people) {
    Arrays.sort(people, (x, y) -> Integer.compare(x[0], y[0]));
    int n = people.length;
    int[] bs = new int[n];
    for (int i = 0; i < n; i++) bs[i] = people[i][1];
    return mergeCount(bs, 0, n - 1);
}

static long mergeCount(int[] arr, int l, int r) {
    if (l >= r) return 0;
    int mid = (l + r) / 2;
    long inv = mergeCount(arr, l, mid) + mergeCount(arr, mid + 1, r);
    int[] temp = new int[r - l + 1];
    int i = l, j = mid + 1, k = 0;
    while (i <= mid && j <= r) {
        if (arr[i] <= arr[j]) {
            temp[k++] = arr[i++];
        } else {
            temp[k++] = arr[j++];
            inv += mid - i + 1;
        }
    }
    while (i <= mid) temp[k++] = arr[i++];
    while (j <= r) temp[k++] = arr[j++];
    System.arraycopy(temp, 0, arr, l, temp.length);
    return inv;
}
```

**cpp**

```cpp
long long mergeCount(vector<int>& arr, int l, int r) {
    if (l >= r) return 0;
    int mid = (l + r) / 2;
    long long inv = mergeCount(arr, l, mid) + mergeCount(arr, mid + 1, r);
    vector<int> temp(r - l + 1);
    int i = l, j = mid + 1, k = 0;
    while (i <= mid && j <= r) {
        if (arr[i] <= arr[j]) {
            temp[k++] = arr[i++];
        } else {
            temp[k++] = arr[j++];
            inv += mid - i + 1;
        }
    }
    while (i <= mid) temp[k++] = arr[i++];
    while (j <= r) temp[k++] = arr[j++];
    for (int x = 0; x < (int)temp.size(); x++) arr[l + x] = temp[x];
    return inv;
}

long long solve(vector<pair<int,int>>& people) {
    sort(people.begin(), people.end());
    vector<int> bs;
    for (auto& p : people) bs.push_back(p.second);
    return mergeCount(bs, 0, bs.size() - 1);
}
```

---

## Further Optimization (If Possible)

Since sorting takes O(n log n) time and the merge sort based inversion count also runs in O(n log n) time, this approach already achieves the optimal asymptotic complexity for this problem, matching the well known lower bound for comparison based inversion counting.

> **Why There Is Only One Real Rule Here**
> 
> Once the problem is correctly reduced to counting inversions, the merge sort based technique is already the standard, optimal way to solve it.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n squared) | O(1) | Correct but infeasible for large n. |
| Optimized (sort plus merge sort inversion count) | O(n log n) | O(n) | The expected answer, using the classic inversion counting technique. |

---

## Key Takeaways

The core idea is that since everyone moves at the same speed, meetings only occur between fully nested journeys, and counting such nested pairs after sorting by starting point is exactly the classic inversion counting problem, efficiently solvable using merge sort based divide and conquer.

### Common Mistakes

- Assuming crossing or overlapping journeys also result in a greeting, when only fully nested journeys actually do, due to the shared constant speed.
- Forgetting to sort by starting point before counting inversions, which is essential for the inversion count to correctly correspond to the nesting condition.
- Using a quadratic inversion counting approach instead of the efficient merge sort based technique, leading to a timeout for large n.
- Using a data type too small to hold the total inversion count, since it can be as large as n choose 2 for large n.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | No pairs exist at all, giving an answer of 0 trivially. |
| Every journey is completely disjoint from every other | No nesting occurs anywhere, giving an answer of 0. |
| All journeys share the same starting point but different ending points | Cannot happen here, since all coordinates are guaranteed distinct. |
| One journey fully contains every other journey | Contributes 1 nested pair for every other journey, adding n minus 1 to the total. |

### Interview Tips

This problem rewards recognizing the physical insight that identical speeds eliminate meetings between simultaneously moving people entirely, reducing the problem purely to a nesting condition, and then connecting that nesting condition directly to the classic inversion counting technique. Explaining this 2 step reduction clearly, from physics to a combinatorial counting problem, demonstrates strong problem transformation skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if people could move at different individual speeds, think about how the constant gap argument breaks down entirely, requiring a completely different geometric approach involving line segment intersections over time.  
>   
> If they say can you solve this using a Fenwick tree instead of merge sort, think about processing people in sorted order by starting point and querying how many previously inserted ending points exceed the current one.  
>   
> If they say what if greetings needed to be counted separately for each specific meeting location, think about how the inversion counting approach would need to track positions, not just pair counts.

### Interview Follow up Questions

- How would you solve this using a Fenwick tree or binary indexed tree instead of merge sort based inversion counting?
- What changes if people could move at different individual speeds rather than a shared constant speed?
- Can you determine the exact time and location of each greeting, not just the total count?
- How would you extend this to count greetings that happen strictly before a given time limit?

### Pattern Connections

- Inversion counting problems, a classic divide and conquer application using a modified merge sort to count out of order pairs efficiently.
- Physical simulation reduction problems, where a seemingly complex motion based scenario simplifies dramatically once a shared invariant, like constant speed, is recognized.
- Interval nesting problems generally, where sorting by one endpoint and comparing the other reveals containment relationships directly.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n) space, dominated by sorting and the merge sort based inversion count.

---

## Final Summary

- Pattern: reducing a physical meeting condition to counting inversions between paired values, solvable efficiently with a merge sort based divide and conquer count.
- Core Idea: since everyone shares the same speed, greetings only occur between fully nested journeys, and counting such pairs after sorting by starting point is exactly inversion counting.
- Time: O(n log n) for the optimized method, O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: identical speeds mean 2 simultaneously moving people can never meet, reducing the problem to a pure nesting condition.
- Interview Difficulty: hard, an elegant combination of physical reasoning and the classic inversion counting technique.
- One line memory trick: sort by start, count inversions in the ends, that count is the total greetings.

---

# Practice in the code editor

## Problem

There are n people on an infinite number line. Person i starts at point a_i and wants to go to point b_i, where a_i < b_i. All 2n numbers a_1, ..., a_n, b_1, ..., b_n are pairwise distinct, so no two people share a starting point, an ending point, or a start with an end.

At time 0 everybody starts walking to the right at the same speed of 1 unit per second. A person stops as soon as they reach their own end point b_i and then stays there forever, while the others keep walking until they reach their own end points.

Two people greet each other whenever they are at the same point at the same moment. Count the total number of greetings that happen.

Notes:
- Each pair of people greets at most once, because after a meeting they can never be at the same point again.
- A person who has already stopped can still be greeted by someone who walks past them.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n, the number of people. Each of the next n lines contains two integers a_i and b_i, the starting point and the ending point of person i.

Output format: For each test case print one line with a single integer, the number of greetings. The answer can be larger than 2^31, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 1
n = 2, people = [[2, 3], [1, 4]]
Output: 1
```

Person 1 walks from 2 to 3 and person 2 walks from 1 to 4. Both move at the same speed, so person 2 stays 1 unit behind person 1 until person 1 stops at point 3 at time 1. Person 2 reaches point 3 at time 2 and greets the standing person 1 there. That is the only greeting, so the answer is 1.
**Example 2**

```
Input:  t = 1
n = 4, people = [[1, 2], [3, 4], [5, 6], [7, 8]]
Output: 0
```

Every person starts and stops before the next person begins, and all walk at the same speed, so nobody ever catches up with anybody. The answer is 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `-10^9 <= a_i < b_i <= 10^9`
- `All 2n numbers a_1, ..., a_n, b_1, ..., b_n of a test case are pairwise distinct`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Since speeds are equal, meetings only happen between fully nested journeys.

</details>

<details><summary>Hint 2</summary>

Sort journeys by starting point, then look at the sequence of ending points.

</details>

<details><summary>Hint 3</summary>

The answer is exactly the number of inversions in that ending point sequence, countable via merge sort.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<pair<long long,long long>> people(n);
        for (auto &p : people) cin >> p.first >> p.second;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            long[][] people = new long[n][2];
            for (int i = 0; i < n; i++) { people[i][0] = sc.nextLong(); people[i][1] = sc.nextLong(); }

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        people = []
        for _ in range(n):
            a, b = map(int, input().split())
            people.append((a, b))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const people = [];
  for (let i = 0; i < n; i++) {
    const [a, b] = lines[idx++].split(' ').map(Number);
    people.push([a, b]);
  }

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
2
2 3
1 4
```

Expected output:

```
1
```
**Test 2**

Input:

```
1
4
1 2
3 4
5 6
7 8
```

Expected output:

```
0
```

