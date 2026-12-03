# Queue Reconstruction by Height

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: Sorting, Greedy, Array · Category: Sorting

> Reconstruct a queue from height and in-front-count constraints, using a greedy sort-tallest-first-then-insert strategy.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/queue-reconstruction-by-height  
Code editor: https://algorithmxlr8.io/solve-dsa/queue-reconstruction-by-height

## 1. Problem Statement

Given an array people where people[i] = [h, k], h is a person's height and k is the number of people in front of them who have height >= h, reconstruct and return the queue as an array satisfying every person's k value.

![](../images/queue-reconstruction-by-height/1785096913311-675560931.png)

*Placing people tallest-first, at their exact required index, means later shorter insertions never disturb already-satisfied taller placements.*

| Field | Details |
|---|---|
| Input | people[][] (each [h, k]) |
| k meaning | Number of people in front with height >= this person's height |
| Output | A valid queue ordering satisfying every person's k value |

---

## 2. Pattern Detection

Processing people from TALLEST to shortest and inserting each at index k in the growing result list is the key greedy insight: since every already-placed person is at least as tall, a new (shorter) person's k value directly tells their EXACT position, and inserting them there never invalidates any already-placed taller person's count (a shorter person behind them, wherever inserted, never counts toward their "people in front with height >= mine" requirement).

> 💡 **Connection**
> 
> This "process from the most constrained/dominant element down, inserting directly at the required position" pattern is a classic greedy-with-insertion technique for constraint-satisfaction reconstruction problems.

---

## 3. Understand the Problem

Picture building a lineup by inserting the tallest people first. Once someone is placed, only EQUALLY tall or taller people placed later can affect their k count, since shorter people inserted anywhere never count toward "people at least as tall in front of me." Sorting tallest first and inserting each person directly at their required index guarantees every constraint is satisfied by construction.

![](../images/queue-reconstruction-by-height/1785096916696-941228674.png)

*Shorter people inserted later never disturb the counts of already-placed taller people.*

- Sort people by height descending; for equal heights, sort by k ascending (so among equally tall people, the one requiring fewer "at least as tall" people in front is placed first).
- Insert each person, in this sorted order, at index k in the result list.
- Since every already-placed person is at least as tall, a new person's k directly determines their correct final index.

---

## 4. Understand with Examples

people = [[7,0],[4,4],[7,1],[5,0],[6,1],[5,2]]. Sorted by height descending, k ascending: [[7,0],[7,1],[6,1],[5,0],[5,2],[4,4]].

| Insert | Person [h,k] | Insert at index k | Result after |
|---|---|---|---|
| 1 | [7,0] | 0 | [[7,0]] |
| 2 | [7,1] | 1 | [[7,0],[7,1]] |
| 3 | [6,1] | 1 | [[7,0],[6,1],[7,1]] |
| 4 | [5,0] | 0 | [[5,0],[7,0],[6,1],[7,1]] |
| 5 | [5,2] | 2 | [[5,0],[7,0],[5,2],[6,1],[7,1]] |
| 6 | [4,4] | 4 | [[5,0],[7,0],[5,2],[6,1],[4,4],[7,1]] |

> **Answer**
> 
> The final queue is [[5,0],[7,0],[5,2],[6,1],[4,4],[7,1]], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach repeatedly selects the tallest remaining person (breaking ties by smallest k) and inserts them at their required index, removing them from the remaining pool each time. This directly implements the greedy rule but rescans the remaining pool for the tallest person on every step.

Sorting everyone once up front, by height descending then k ascending, produces the exact same processing order without any repeated rescanning, since the sorted order already reflects "tallest, and among ties, fewest required people in front" at every step.

---

## 6. Brute Force Solution

Repeatedly find the tallest remaining person (breaking ties by smallest k), insert them at their required index, and remove them from the remaining pool.

**python**

```python
def reconstruct_queue(people):
    n = len(people)
    result = []
    remaining = list(people)

    while remaining:
        tallest = max(remaining, key=lambda p: p[0])
        candidates = [p for p in remaining if p[0] == tallest[0]]
        candidates.sort(key=lambda p: p[1])
        chosen = candidates[0]
        result.insert(chosen[1], chosen)
        remaining.remove(chosen)

    return result


if __name__ == "__main__":
    print(reconstruct_queue([[7, 0], [4, 4], [7, 1], [5, 0], [6, 1], [5, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] reconstructQueue(int[][] people) {
        List<int[]> remaining = new ArrayList<>(Arrays.asList(people));
        List<int[]> result = new ArrayList<>();

        while (!remaining.isEmpty()) {
            int maxH = -1;
            for (int[] p : remaining) maxH = Math.max(maxH, p[0]);
            int[] chosen = null;
            for (int[] p : remaining) {
                if (p[0] == maxH && (chosen == null || p[1] < chosen[1])) chosen = p;
            }
            result.add(chosen[1], chosen);
            remaining.remove(chosen);
        }
        return result.toArray(new int[0][]);
    }

    public static void main(String[] args) {
        int[][] result = reconstructQueue(new int[][]{{7, 0}, {4, 4}, {7, 1}, {5, 0}, {6, 1}, {5, 2}});
        for (int[] p : result) System.out.print(Arrays.toString(p) + " ");
        System.out.println();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> reconstructQueue(vector<vector<int>>& people) {
    vector<vector<int>> remaining = people;
    vector<vector<int>> result;

    while (!remaining.empty()) {
        int maxH = -1;
        for (auto& p : remaining) maxH = max(maxH, p[0]);
        int chosenIdx = -1;
        for (int i = 0; i < (int)remaining.size(); i++) {
            if (remaining[i][0] == maxH && (chosenIdx == -1 || remaining[i][1] < remaining[chosenIdx][1])) {
                chosenIdx = i;
            }
        }
        vector<int> chosen = remaining[chosenIdx];
        result.insert(result.begin() + chosen[1], chosen);
        remaining.erase(remaining.begin() + chosenIdx);
    }
    return result;
}

int main() {
    vector<vector<int>> people = {{7, 0}, {4, 4}, {7, 1}, {5, 0}, {6, 1}, {5, 2}};
    for (auto& p : reconstructQueue(people)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Each of n insertions rescans the remaining pool for the tallest person |
| Space | O(n) | The result and remaining lists |

> **Bottleneck**
> 
> Rescanning the remaining pool for the tallest person on every step is unnecessary once everyone is pre-sorted in the correct processing order.

---

## 8. Optimize the Solution

Sort everyone once by height descending, then by k ascending for ties. Insert each person, in this sorted order, at index k in the growing result list.

- Sort by (height descending, k ascending), O(n log n).
- Insert each person at index k in the result list, in sorted order.
- Each insertion into a list costs O(n) in the worst case (shifting later elements), for O(n^2) total, but with no rescanning needed to find the next person to place.

---

## 9. Optimized Solution

**python**

```python
def reconstruct_queue(people):
    sorted_people = sorted(people, key=lambda p: (-p[0], p[1]))
    result = []
    for p in sorted_people:
        result.insert(p[1], p)
    return result


if __name__ == "__main__":
    print(reconstruct_queue([[7, 0], [4, 4], [7, 1], [5, 0], [6, 1], [5, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] reconstructQueue(int[][] people) {
        int[][] sorted = people.clone();
        Arrays.sort(sorted, (a, b) -> a[0] != b[0] ? b[0] - a[0] : a[1] - b[1]);

        List<int[]> result = new ArrayList<>();
        for (int[] p : sorted) {
            result.add(p[1], p);
        }
        return result.toArray(new int[0][]);
    }

    public static void main(String[] args) {
        int[][] result = reconstructQueue(new int[][]{{7, 0}, {4, 4}, {7, 1}, {5, 0}, {6, 1}, {5, 2}});
        for (int[] p : result) System.out.print(Arrays.toString(p) + " ");
        System.out.println();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> reconstructQueue(vector<vector<int>>& people) {
    vector<vector<int>> sorted = people;
    sort(sorted.begin(), sorted.end(), [](const vector<int>& a, const vector<int>& b) {
        if (a[0] != b[0]) return a[0] > b[0];
        return a[1] < b[1];
    });

    vector<vector<int>> result;
    for (auto& p : sorted) {
        result.insert(result.begin() + p[1], p);
    }
    return result;
}

int main() {
    vector<vector<int>> people = {{7, 0}, {4, 4}, {7, 1}, {5, 0}, {6, 1}, {5, 2}};
    for (auto& p : reconstructQueue(people)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, repeated rescan for tallest | O(n^2) | O(n) |
| Optimized, sort once then insert | O(n^2) | O(n) |

> **Note**
> 
> Both share O(n^2) overall due to list insertion cost, but the optimized version removes the O(n) rescan per step, replacing it with a single O(n log n) sort up front.

---

## 11. Key Takeaways

- Processing elements from most-constrained (tallest) to least-constrained (shortest) and inserting directly at their required position is a powerful greedy reconstruction technique.
- The key correctness insight: once sorted by height descending, a later (shorter) insertion can never invalidate an earlier (taller) person's already-satisfied count.
- This "insert at the constraint-given index, processed in dominance order" pattern generalizes to other reconstruction-from-relative-constraints problems.

---

## 12. Final Summary

Queue Reconstruction by Height is solved by sorting people by height descending (ties broken by k ascending), then inserting each person at index k in the growing result list. Since taller people are always placed first, later insertions of shorter people never disturb their already-satisfied counts, giving a correct reconstruction in O(n^2) time.

---

# Practice in the code editor

## Problem

You are given an array of people, people, which are the attributes of some people in a queue (not necessarily in order). Each people[i] = [h_i, k_i] represents the ith person of height h_i with exactly k_i other people in front who have a height greater than or equal to h_i.

Reconstruct and return the queue that is represented by the input array people. The returned queue should be formatted as an array queue, where queue[j] = [h_j, k_j] is the attributes of the jth person in the queue (queue[0] is the person at the front of the queue).

Notes:
- Only people standing in front of a person are counted for that person's k, and both taller people and people of the same height count.
- Shorter people never affect a taller person's k, which is why a common approach sorts people by height descending (and by k ascending for equal heights) and inserts each person at index k.
- The input is guaranteed to describe a valid queue, and that queue is unique, so there is exactly one correct output.

Input format: the first line contains n, the number of people. Each of the next n lines contains two integers h and k describing one person, in the order of the people array.

Output format: print the reconstructed queue from front to back, one person per line, as the two integers h and k separated by a space.

## Examples

**Example 1**

```
Input:  people = [[7,0],[4,4],[7,1],[5,0],[6,1],[5,2]]
Output: [[5,0],[7,0],[5,2],[6,1],[4,4],[7,1]]
```

Person 0 has height 5 with no other people taller or the same height in front. Person 1 has height 7 with no other people taller or the same height in front. Person 2 has height 5 with two persons taller or the same height in front, which is person 0 and 1. Person 3 has height 6 with one person taller or the same height in front, which is person 1. Person 4 has height 4 with four people taller or the same height in front, which are people 0, 1, 2, and 3. Person 5 has height 7 with one person taller or the same height in front, which is person 1. Hence [[5,0],[7,0],[5,2],[6,1],[4,4],[7,1]] is the reconstructed queue.
**Example 2**

```
Input:  people = [[6,0],[5,0],[4,0],[3,2],[2,2],[1,4]]
Output: [[4,0],[5,0],[2,2],[3,2],[1,4],[6,0]]
```

4 is at the front with nobody ahead. 5 has only the shorter 4 ahead, so k = 0. 2 has 4 and 5 ahead, so k = 2. 3 has 4, 5 and 2 ahead, of which 4 and 5 are at least 3, so k = 2. 1 has four people ahead, all taller, so k = 4. 6 is last and everyone ahead is shorter, so k = 0.

## Constraints

- `1 <= people.length <= 2000`
- `0 <= h_i <= 10^6`
- `0 <= k_i < people.length`
- `It is guaranteed that the queue can be reconstructed`

## Hints

<details><summary>Hint 1</summary>

Sort people by height descending; for equal heights, sort by k ascending.

</details>

<details><summary>Hint 2</summary>

Process people in this sorted order, inserting each one at index k in the growing result list.

</details>

<details><summary>Hint 3</summary>

Since taller people are always placed first, inserting a shorter person later never disturbs an already-placed taller person's satisfied count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> people(n);
    for (int i = 0; i < n; i++) cin >> people[i].first >> people[i].second;

    // Write your solution here.
    // Sort by height descending, then k ascending for ties. Insert
    // each person, in this order, at index k in the result list.
    // Print the result, one "h k" pair per line.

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
        int[][] people = new int[n][2];
        for (int i = 0; i < n; i++) { people[i][0] = sc.nextInt(); people[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Sort by height descending, then k ascending for ties. Insert
        // each person, in this order, at index k in the result list.
        // Print the result, one "h k" pair per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    people = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Sort by height descending, then k ascending for ties. Insert
    # each person, in this order, at index k in the result list.
    # Print the result, one "h k" pair per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const people = [];
for (let i = 0; i < n; i++) people.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Sort by height descending, then k ascending for ties. Insert
// each person, in this order, at index k in the result list.
// Print the result, one "h k" pair per line.

```

## Sample test cases

**Test 1**

Input:

```
6
7 0
4 4
7 1
5 0
6 1
5 2
```

Expected output:

```
5 0
7 0
5 2
6 1
4 4
7 1
```
**Test 2**

Input:

```
6
6 0
5 0
4 0
3 2
2 2
1 4
```

Expected output:

```
4 0
5 0
2 2
3 2
1 4
6 0
```

