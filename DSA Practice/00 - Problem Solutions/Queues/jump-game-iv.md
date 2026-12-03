# Jump Game IV

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Queue, BFS, Hash Map · Category: Queues

> Find the minimum steps to reach the last index, moving to adjacent indices or teleporting between equal-valued indices, using BFS with one-time-use value groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/jump-game-iv  
Code editor: https://algorithmxlr8.io/solve-dsa/jump-game-iv

## 1. Problem Statement

Given an integer array arr, starting at index 0, in one step you may move to index i+1, index i-1 (both within bounds), or any index j where arr[i] == arr[j] and i != j. Return the minimum number of steps to reach the last index.

![](../images/jump-game-iv/1785059839564-571729239.png)

*BFS explores adjacent indices and same-value teleports, clearing each value group after its first use.*

| Field | Details |
|---|---|
| Input | arr[] (can contain duplicate values) |
| Moves | i+1, i-1 (within bounds), or any j with arr[j] == arr[i] |
| Start | Index 0 |
| Goal | Minimum steps to reach index n - 1 |

---

## 2. Pattern Detection

Minimum steps in an unweighted move graph is BFS, but here each index also has "teleport" edges to every other index sharing its value. Grouping indices by value upfront turns "find same-value indices" into an O(1) map lookup, avoiding an O(n) rescan for every step.

> 💡 **Connection**
> 
> The critical efficiency trick: once a value's entire teleport group has been used from ANY index sharing that value, it never needs to be considered again, since teleporting there again could never be faster.

---

## 3. Understand the Problem

Picture stepping stones in a row, each painted with a color (the array value). An explorer can step to an adjacent stone, or teleport instantly to any other stone of the SAME color. The question is the fewest moves to reach the last stone.

![](../images/jump-game-iv/1785059841420-11626429.png)

*A color's teleport group only needs to be used once across the whole search.*

- Teleporting to same-value indices is a single step, regardless of how far apart they are in the array.
- Once a color's teleport group has been fully explored from the current BFS layer, that color is useless for any FUTURE index sharing it, since visiting it again could not be faster than the first exploration.
- This is why the value-to-indices map should be cleared (or its entries removed) once a value group is processed, keeping the total work bounded.

---

## 4. Understand with Examples

arr = [100,-23,-23,404,100,23,23,23,3,404]. Index 0 has value 100.

| BFS layer | Frontier processed | Newly reached |
|---|---|---|
| 0 | [0] | [4] (teleport, value 100), [1] (adjacent) |
| 1 | [4, 1] | [5] (adjacent), [3] (teleport from 4, value 100 already used but 3 is adjacent to 4), [2] (teleport from 1, value -23) |
| 2 | [5, 3, 2] | [6, 7] (teleport, value 23), [9] (teleport, value 404) |
| 3 | index 9 is the last index | reached |

> **Answer**
> 
> Index 9 (the last index) is first reached at BFS layer 3, matching the expected output. The path uses two teleports (100 and 404) and one adjacent step.

---

## 5. How Should We Think?

A direct BFS treats every same-value index as a neighbor, looked up by scanning the whole array for matches on each visit. This is correct but can degrade to O(n^2) when many indices share the same value, since the same large group gets rescanned from multiple different starting indices.

Precomputing a value-to-indices map turns each lookup into O(1) group access. The key optimization: after processing a value's full group once, REMOVE that value from the map. Any later index with the same value will find nothing to expand through that value, since every reachable same-value index was already enqueued the first time that group was processed.

---

## 6. Brute Force Solution

BFS using a precomputed value-to-indices map, but without clearing a value's group after it has been used once, so later indices sharing that value redundantly re-scan the (already-visited) group.

**python**

```python
from collections import deque, defaultdict


def min_jumps(arr):
    n = len(arr)
    if n == 1:
        return 0

    value_to_indices = defaultdict(list)
    for i, v in enumerate(arr):
        value_to_indices[v].append(i)

    visited = [False] * n
    visited[0] = True
    queue = deque([(0, 0)])

    while queue:
        i, steps = queue.popleft()
        if i == n - 1:
            return steps

        candidates = value_to_indices[arr[i]] + [i - 1, i + 1]
        for j in candidates:
            if 0 <= j < n and not visited[j]:
                visited[j] = True
                queue.append((j, steps + 1))

    return -1


if __name__ == "__main__":
    print(min_jumps([100, -23, -23, 404, 100, 23, 23, 23, 3, 404]))
    print(min_jumps([7, 6, 9, 6, 9, 6, 9, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minJumps(int[] arr) {
        int n = arr.length;
        if (n == 1) return 0;

        Map<Integer, List<Integer>> valueToIndices = new HashMap<>();
        for (int i = 0; i < n; i++) {
            valueToIndices.computeIfAbsent(arr[i], k -> new ArrayList<>()).add(i);
        }

        boolean[] visited = new boolean[n];
        visited[0] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0});

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int i = cur[0], steps = cur[1];
            if (i == n - 1) return steps;

            List<Integer> candidates = new ArrayList<>(valueToIndices.get(arr[i]));
            candidates.add(i - 1);
            candidates.add(i + 1);
            for (int j : candidates) {
                if (j >= 0 && j < n && !visited[j]) {
                    visited[j] = true;
                    queue.add(new int[]{j, steps + 1});
                }
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(minJumps(new int[]{100, -23, -23, 404, 100, 23, 23, 23, 3, 404}));
        System.out.println(minJumps(new int[]{7, 6, 9, 6, 9, 6, 9, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minJumps(vector<int>& arr) {
    int n = arr.size();
    if (n == 1) return 0;

    unordered_map<int, vector<int>> valueToIndices;
    for (int i = 0; i < n; i++) valueToIndices[arr[i]].push_back(i);

    vector<bool> visited(n, false);
    visited[0] = true;
    queue<pair<int,int>> q;
    q.push({0, 0});

    while (!q.empty()) {
        auto [i, steps] = q.front(); q.pop();
        if (i == n - 1) return steps;

        vector<int> candidates = valueToIndices[arr[i]];
        candidates.push_back(i - 1);
        candidates.push_back(i + 1);
        for (int j : candidates) {
            if (j >= 0 && j < n && !visited[j]) {
                visited[j] = true;
                q.push({j, steps + 1});
            }
        }
    }
    return -1;
}

int main() {
    vector<int> arr1 = {100, -23, -23, 404, 100, 23, 23, 23, 3, 404};
    cout << minJumps(arr1) << endl;
    vector<int> arr2 = {7, 6, 9, 6, 9, 6, 9, 7};
    cout << minJumps(arr2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) worst case | A value shared by O(n) indices can have its group rescanned from many different frontier indices |
| Space | O(n) | The value-to-indices map, visited array, and BFS queue |

> **Bottleneck**
> 
> Without removing a value's group after its first use, indices with a very common value can trigger the same large group scan repeatedly.

---

## 8. Optimize the Solution

After processing a value's teleport group from any index, delete that value from the map entirely. Every index sharing that value that appears later in the BFS will find no teleport edges left to explore, since all reachable same-value indices were already enqueued the first time. This caps the total teleport-edge work at O(n) across the entire BFS.

- Precompute value-to-indices once, O(n).
- BFS layer by layer; for the current index's value, if it still has a group in the map, enqueue all unvisited members, then delete that value from the map.
- Also expand to i-1 and i+1 as usual adjacent moves.

---

## 9. Optimized Solution

**python**

```python
from collections import deque, defaultdict


def min_jumps(arr):
    n = len(arr)
    if n == 1:
        return 0

    value_to_indices = defaultdict(list)
    for i, v in enumerate(arr):
        value_to_indices[v].append(i)

    visited = [False] * n
    visited[0] = True
    queue = deque([0])
    steps = 0

    while queue:
        for _ in range(len(queue)):
            i = queue.popleft()
            if i == n - 1:
                return steps

            v = arr[i]
            if v in value_to_indices:
                for j in value_to_indices[v]:
                    if not visited[j]:
                        visited[j] = True
                        queue.append(j)
                del value_to_indices[v]

            for j in (i - 1, i + 1):
                if 0 <= j < n and not visited[j]:
                    visited[j] = True
                    queue.append(j)
        steps += 1

    return -1


if __name__ == "__main__":
    print(min_jumps([100, -23, -23, 404, 100, 23, 23, 23, 3, 404]))
    print(min_jumps([7, 6, 9, 6, 9, 6, 9, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minJumps(int[] arr) {
        int n = arr.length;
        if (n == 1) return 0;

        Map<Integer, List<Integer>> valueToIndices = new HashMap<>();
        for (int i = 0; i < n; i++) {
            valueToIndices.computeIfAbsent(arr[i], k -> new ArrayList<>()).add(i);
        }

        boolean[] visited = new boolean[n];
        visited[0] = true;
        Queue<Integer> queue = new LinkedList<>();
        queue.add(0);
        int steps = 0;

        while (!queue.isEmpty()) {
            int size = queue.size();
            for (int k = 0; k < size; k++) {
                int i = queue.poll();
                if (i == n - 1) return steps;

                int v = arr[i];
                if (valueToIndices.containsKey(v)) {
                    for (int j : valueToIndices.get(v)) {
                        if (!visited[j]) {
                            visited[j] = true;
                            queue.add(j);
                        }
                    }
                    valueToIndices.remove(v);
                }

                if (i - 1 >= 0 && !visited[i - 1]) { visited[i - 1] = true; queue.add(i - 1); }
                if (i + 1 < n && !visited[i + 1]) { visited[i + 1] = true; queue.add(i + 1); }
            }
            steps++;
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(minJumps(new int[]{100, -23, -23, 404, 100, 23, 23, 23, 3, 404}));
        System.out.println(minJumps(new int[]{7, 6, 9, 6, 9, 6, 9, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minJumps(vector<int>& arr) {
    int n = arr.size();
    if (n == 1) return 0;

    unordered_map<int, vector<int>> valueToIndices;
    for (int i = 0; i < n; i++) valueToIndices[arr[i]].push_back(i);

    vector<bool> visited(n, false);
    visited[0] = true;
    queue<int> q;
    q.push(0);
    int steps = 0;

    while (!q.empty()) {
        int size = q.size();
        for (int k = 0; k < size; k++) {
            int i = q.front(); q.pop();
            if (i == n - 1) return steps;

            int v = arr[i];
            if (valueToIndices.count(v)) {
                for (int j : valueToIndices[v]) {
                    if (!visited[j]) {
                        visited[j] = true;
                        q.push(j);
                    }
                }
                valueToIndices.erase(v);
            }

            if (i - 1 >= 0 && !visited[i - 1]) { visited[i - 1] = true; q.push(i - 1); }
            if (i + 1 < n && !visited[i + 1]) { visited[i + 1] = true; q.push(i + 1); }
        }
        steps++;
    }
    return -1;
}

int main() {
    vector<int> arr1 = {100, -23, -23, 404, 100, 23, 23, 23, 3, 404};
    cout << minJumps(arr1) << endl;
    vector<int> arr2 = {7, 6, 9, 6, 9, 6, 9, 7};
    cout << minJumps(arr2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, no group cleanup | O(n^2) | O(n) |
| Optimized, clear group after first use | O(n) | O(n) |

---

## 11. Key Takeaways

- Grouping items by a shared property (here, array value) upfront turns "find all related items" into O(1) map access instead of a rescan.
- Once a group of "teleport" edges has been fully explored, removing it prevents the same large group from being redundantly rescanned by later visits.
- This one-time-use-per-group technique is a general fix whenever a BFS/DFS graph has "hub" nodes connected to many others via a shared attribute.

---

## 12. Final Summary

Jump Game IV is solved with BFS over an implicit graph where each index connects to its immediate neighbors and every other index sharing its value. Precomputing a value-to-indices map and deleting each value's entry after its first use caps the total teleport-edge work at O(n), turning a potential O(n^2) rescan into a clean O(n) BFS.

---

# Practice in the code editor

## Problem

Given an array of integers arr, you are initially positioned at the first index of the array.

In one step you can jump from index i to index:
- i + 1 where: i + 1 = 0.
- j where: arr[i] == arr[j] and i != j.

Return the minimum number of steps to reach the last index of the array.

Notice that you can not jump outside of the array at any time. When the array has a single element you are already at the last index, so the answer is 0.

Input format: the first line contains an integer n, the length of arr. The second line contains n space separated integers, the elements of arr.

Output format: print a single integer, the minimum number of steps to reach index n - 1.

## Examples

**Example 1**

```
Input:  arr = [100,-23,-23,404,100,23,23,23,3,404]
Output: 3
```

You need three jumps from index 0 --> 4 --> 3 --> 9. Note that index 9 is the last index of the array.
**Example 2**

```
Input:  arr = [7]
Output: 0
```

Start index is the last index. You do not need to jump.
**Example 3**

```
Input:  arr = [7,6,9,6,9,6,9,7]
Output: 1
```

You can jump directly from index 0 to index 7 which is the last index of the array, because both hold the value 7.

## Constraints

- `1 <= arr.length <= 5 * 10^4`
- `-10^8 <= arr[i] <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Precompute a map from each value to the list of indices holding that value.

</details>

<details><summary>Hint 2</summary>

BFS from index 0; each index's neighbors are i-1, i+1, and every unvisited index sharing its value.

</details>

<details><summary>Hint 3</summary>

After using a value's teleport group once, delete it from the map, since revisiting it later can never be faster than the first exploration.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // BFS from index 0. Each index connects to i-1, i+1, and every
    // other index sharing arr[i]'s value. Precompute a value-to-indices
    // map, and delete a value's entry once its group has been used, so
    // it is never rescanned. Print the min steps to reach index n-1.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // BFS from index 0. Each index connects to i-1, i+1, and every
        // other index sharing arr[i]'s value. Precompute a value-to-indices
        // map, and delete a value's entry once its group has been used, so
        // it is never rescanned. Print the min steps to reach index n-1.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # BFS from index 0. Each index connects to i-1, i+1, and every
    # other index sharing arr[i]'s value. Precompute a value-to-indices
    # map, and delete a value's entry once its group has been used, so
    # it is never rescanned. Print the min steps to reach index n-1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// BFS from index 0. Each index connects to i-1, i+1, and every
// other index sharing arr[i]'s value. Precompute a value-to-indices
// map, and delete a value's entry once its group has been used, so
// it is never rescanned. Print the min steps to reach index n-1.

```

## Sample test cases

**Test 1**

Input:

```
10
100 -23 -23 404 100 23 23 23 3 404
```

Expected output:

```
3
```
**Test 2**

Input:

```
1
7
```

Expected output:

```
0
```
**Test 3**

Input:

```
8
7 6 9 6 9 6 9 7
```

Expected output:

```
1
```

