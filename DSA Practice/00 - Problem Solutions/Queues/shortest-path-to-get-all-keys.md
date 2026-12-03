# Shortest Path to Get All Keys

Difficulty: **Intermediate** · Level 2 · 11 min read · Tags: Queue, BFS, Bitmask, Matrix · Category: Queues

> Find the minimum moves to collect all keys in a grid with locks, using BFS over a (row, col, keys bitmask) state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-path-to-get-all-keys  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-path-to-get-all-keys

## 1. Problem Statement

A 2D grid contains a starting point @, walls #, empty floor ., lowercase letters (keys) and uppercase letters (locks matching the same letter). Moving 4-directionally, you can walk on floor and keys freely, walk through a lock only if you already hold its matching key, and picking up a key means walking onto its cell. Return the minimum number of moves to collect all keys, or -1 if impossible.

![](../images/shortest-path-to-get-all-keys/1785058341298-514305112.png)

*BFS tracks position together with a bitmask of keys collected so far.*

| Field | Details |
|---|---|
| Grid symbols | '@' start, '#' wall, '.' floor, 'a'-'f' keys, 'A'-'F' matching locks |
| Movement | 4-directional, one cell per move |
| Lock rule | A lock cell can only be entered if the matching key was already collected |
| Goal | Minimum moves to collect every key present in the grid, or -1 |

---

## 2. Pattern Detection

This is another grid shortest-path problem, but reachability now depends on which keys have been collected, not just position. Since there are at most 6 possible keys, the set of collected keys can be represented compactly as a bitmask (an integer from 0 to 63), and the BFS state becomes (row, col, keys bitmask).

> 💡 **Connection**
> 
> Directly extends the Shortest Path in a Grid with Obstacles Elimination pattern: a resource (there, an elimination budget; here, a set of collected keys) becomes part of the BFS state.

---

## 3. Understand the Problem

Think of a dungeon explorer collecting keys to unlock doors. A locked door blocks the only path forward until the matching key, perhaps found down a different corridor, is picked up. The explorer wants the fastest route that ends with every key in hand, and the state of "which keys are held" fundamentally changes what paths are open.

![](../images/shortest-path-to-get-all-keys/1785058343224-973464351.png)

*A locked door only opens once the matching key has been collected.*

- At most 6 distinct keys (a through f) exist, so the collected-keys set fits in 6 bits, values 0 to 63.
- Walking onto a key cell always adds that key to the current bitmask, even if already held.
- Walking onto a lock cell is only legal if the matching key bit is already set in the current bitmask.

---

## 4. Understand with Examples

grid = ["@..aA", "..B#.", "....b"]. Start at (0,0), two keys total (a, b), allKeysMask = 0b11 = 3.

| BFS layer | Newly reached states (row, col, keys bitmask in binary) |
|---|---|
| 1 | (1,0,00), (0,1,00) |
| 2 | (2,0,00), (1,1,00), (0,2,00) |
| 3 | (2,1,00), (0,3,01) - picked up key a |
| 4 | (2,2,00), (0,4,01), (0,2,01) |
| 5 | (2,3,00), (1,4,01), (0,1,01) |
| 6 | reaches (2,4), picks up key b, bitmask becomes 11 = allKeysMask |

> **Answer**
> 
> All keys are collected at BFS layer 6, matching the expected output of 6. Note that the lock B at (1,2) is never enterable in this run since key b is only picked up at the very last step, but the path never needed to cross it.

---

## 5. How Should We Think?

A plain BFS over (row, col) cannot correctly handle this problem, since the same cell might be legally enterable at one point in the search (with certain keys held) and illegally blocked at another (without them). Worse, a cell might be worth revisiting once new keys open up previously blocked routes through it.

Expanding the state to (row, col, keys bitmask) resolves this cleanly: two visits to the same cell with different key sets are genuinely different situations, and BFS explores this expanded state graph exactly like any other unweighted shortest-path problem, since every move still costs exactly one step.

---

## 6. Brute Force Solution

BFS over (row, col, keys) states using a general hash-set for visited, checking for completion (all keys collected) only when a state is dequeued rather than the moment it is generated.

**python**

```python
from collections import deque


def shortest_path_all_keys(grid):
    m, n = len(grid), len(grid[0])
    sr = sc = 0
    total_keys = 0
    for r in range(m):
        for c in range(n):
            ch = grid[r][c]
            if ch == '@':
                sr, sc = r, c
            elif ch.islower():
                total_keys += 1

    all_keys_mask = (1 << total_keys) - 1
    visited = {(sr, sc, 0)}
    queue = deque([(sr, sc, 0, 0)])

    while queue:
        r, c, keys, dist = queue.popleft()
        if keys == all_keys_mask:
            return dist
        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nr, nc = r + dr, c + dc
            if not (0 <= nr < m and 0 <= nc < n):
                continue
            ch = grid[nr][nc]
            if ch == '#':
                continue
            new_keys = keys
            if ch.isupper():
                need = 1 << (ord(ch) - ord('A'))
                if not (keys & need):
                    continue
            if ch.islower():
                new_keys = keys | (1 << (ord(ch) - ord('a')))
            state = (nr, nc, new_keys)
            if state in visited:
                continue
            visited.add(state)
            queue.append((nr, nc, new_keys, dist + 1))

    return -1


if __name__ == "__main__":
    print(shortest_path_all_keys(["@.a.#", "###.#", "b.A.B"]))
    print(shortest_path_all_keys(["@..aA", "..B#.", "....b"]))
    print(shortest_path_all_keys(["@Aa"]))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestPathAllKeys(String[] grid) {
        int m = grid.length, n = grid[0].length();
        int sr = 0, sc = 0, totalKeys = 0;
        for (int r = 0; r < m; r++) {
            for (int c = 0; c < n; c++) {
                char ch = grid[r].charAt(c);
                if (ch == '@') { sr = r; sc = c; }
                else if (Character.isLowerCase(ch)) totalKeys++;
            }
        }
        int allKeysMask = (1 << totalKeys) - 1;
        Set<String> visited = new HashSet<>();
        visited.add(sr + "," + sc + ",0");
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{sr, sc, 0, 0});
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int r = cur[0], c = cur[1], keys = cur[2], dist = cur[3];
            if (keys == allKeysMask) return dist;
            for (int[] d : dirs) {
                int nr = r + d[0], nc = c + d[1];
                if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                char ch = grid[nr].charAt(nc);
                if (ch == '#') continue;
                int newKeys = keys;
                if (Character.isUpperCase(ch)) {
                    int need = 1 << (ch - 'A');
                    if ((keys & need) == 0) continue;
                }
                if (Character.isLowerCase(ch)) {
                    newKeys = keys | (1 << (ch - 'a'));
                }
                String state = nr + "," + nc + "," + newKeys;
                if (visited.contains(state)) continue;
                visited.add(state);
                queue.add(new int[]{nr, nc, newKeys, dist + 1});
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(shortestPathAllKeys(new String[]{"@.a.#", "###.#", "b.A.B"}));
        System.out.println(shortestPathAllKeys(new String[]{"@..aA", "..B#.", "....b"}));
        System.out.println(shortestPathAllKeys(new String[]{"@Aa"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestPathAllKeys(vector<string>& grid) {
    int m = grid.size(), n = grid[0].size();
    int sr = 0, sc = 0, totalKeys = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            char ch = grid[r][c];
            if (ch == '@') { sr = r; sc = c; }
            else if (islower(ch)) totalKeys++;
        }
    }
    int allKeysMask = (1 << totalKeys) - 1;
    set<tuple<int,int,int>> visited;
    visited.insert({sr, sc, 0});
    queue<tuple<int,int,int,int>> q;
    q.push({sr, sc, 0, 0});
    int dr[] = {1, -1, 0, 0};
    int dc[] = {0, 0, 1, -1};

    while (!q.empty()) {
        auto [r, c, keys, dist] = q.front(); q.pop();
        if (keys == allKeysMask) return dist;
        for (int i = 0; i < 4; i++) {
            int nr = r + dr[i], nc = c + dc[i];
            if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
            char ch = grid[nr][nc];
            if (ch == '#') continue;
            int newKeys = keys;
            if (isupper(ch)) {
                int need = 1 << (ch - 'A');
                if (!(keys & need)) continue;
            }
            if (islower(ch)) {
                newKeys = keys | (1 << (ch - 'a'));
            }
            auto state = make_tuple(nr, nc, newKeys);
            if (visited.count(state)) continue;
            visited.insert(state);
            q.push({nr, nc, newKeys, dist + 1});
        }
    }
    return -1;
}

int main() {
    vector<string> g1 = {"@.a.#", "###.#", "b.A.B"};
    cout << shortestPathAllKeys(g1) << endl;
    vector<string> g2 = {"@..aA", "..B#.", "....b"};
    cout << shortestPathAllKeys(g2) << endl;
    vector<string> g3 = {"@Aa"};
    cout << shortestPathAllKeys(g3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(m * n * 2^k) | k is the number of keys (at most 6); each state is visited once |
| Space | O(m * n * 2^k) | Hash-set visited states plus the BFS queue |

> **Bottleneck**
> 
> A hash-set of string keys is correct but slower in practice than a fixed-size 3D boolean array indexed directly by (row, col, keys bitmask), since the bitmask range is small and known in advance (at most 64 values).

---

## 8. Optimize the Solution

Replace the hash-set with a 3D boolean array sized exactly m by n by 2^totalKeys, and check for completion the moment a state is generated (not when dequeued), returning immediately at the first BFS layer that reaches the full keys bitmask. Processing the queue strictly layer by layer also makes the step count implicit.

- Precompute totalKeys and allKeysMask by scanning the grid once.
- Use a fixed-size 3D visited array for O(1) lookups instead of hashing string keys.
- Check keys == allKeysMask right when a new state is produced, returning the current step count immediately.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def shortest_path_all_keys(grid):
    m, n = len(grid), len(grid[0])
    sr = sc = 0
    total_keys = 0
    for r in range(m):
        for c in range(n):
            ch = grid[r][c]
            if ch == '@':
                sr, sc = r, c
            elif ch.islower():
                total_keys += 1

    all_keys_mask = (1 << total_keys) - 1
    visited = {(sr, sc, 0)}
    queue = deque([(sr, sc, 0)])
    steps = 0

    while queue:
        steps += 1
        for _ in range(len(queue)):
            r, c, keys = queue.popleft()
            for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nr, nc = r + dr, c + dc
                if not (0 <= nr < m and 0 <= nc < n):
                    continue
                ch = grid[nr][nc]
                if ch == '#':
                    continue
                new_keys = keys
                if ch.isupper():
                    need = 1 << (ord(ch) - ord('A'))
                    if not (keys & need):
                        continue
                if ch.islower():
                    new_keys = keys | (1 << (ord(ch) - ord('a')))
                if new_keys == all_keys_mask:
                    return steps
                state = (nr, nc, new_keys)
                if state in visited:
                    continue
                visited.add(state)
                queue.append((nr, nc, new_keys))

    return -1


if __name__ == "__main__":
    print(shortest_path_all_keys(["@.a.#", "###.#", "b.A.B"]))
    print(shortest_path_all_keys(["@..aA", "..B#.", "....b"]))
    print(shortest_path_all_keys(["@Aa"]))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestPathAllKeys(String[] grid) {
        int m = grid.length, n = grid[0].length();
        int sr = 0, sc = 0, totalKeys = 0;
        for (int r = 0; r < m; r++) {
            for (int c = 0; c < n; c++) {
                char ch = grid[r].charAt(c);
                if (ch == '@') { sr = r; sc = c; }
                else if (Character.isLowerCase(ch)) totalKeys++;
            }
        }
        int allKeysMask = (1 << totalKeys) - 1;
        boolean[][][] visited = new boolean[m][n][1 << totalKeys];
        visited[sr][sc][0] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{sr, sc, 0});
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
        int steps = 0;

        while (!queue.isEmpty()) {
            steps++;
            int size = queue.size();
            for (int i = 0; i < size; i++) {
                int[] cur = queue.poll();
                int r = cur[0], c = cur[1], keys = cur[2];
                for (int[] d : dirs) {
                    int nr = r + d[0], nc = c + d[1];
                    if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                    char ch = grid[nr].charAt(nc);
                    if (ch == '#') continue;
                    int newKeys = keys;
                    if (Character.isUpperCase(ch)) {
                        int need = 1 << (ch - 'A');
                        if ((keys & need) == 0) continue;
                    }
                    if (Character.isLowerCase(ch)) {
                        newKeys = keys | (1 << (ch - 'a'));
                    }
                    if (newKeys == allKeysMask) return steps;
                    if (visited[nr][nc][newKeys]) continue;
                    visited[nr][nc][newKeys] = true;
                    queue.add(new int[]{nr, nc, newKeys});
                }
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(shortestPathAllKeys(new String[]{"@.a.#", "###.#", "b.A.B"}));
        System.out.println(shortestPathAllKeys(new String[]{"@..aA", "..B#.", "....b"}));
        System.out.println(shortestPathAllKeys(new String[]{"@Aa"}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestPathAllKeys(vector<string>& grid) {
    int m = grid.size(), n = grid[0].size();
    int sr = 0, sc = 0, totalKeys = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            char ch = grid[r][c];
            if (ch == '@') { sr = r; sc = c; }
            else if (islower(ch)) totalKeys++;
        }
    }
    int allKeysMask = (1 << totalKeys) - 1;
    vector<vector<vector<bool>>> visited(m, vector<vector<bool>>(n, vector<bool>(1 << totalKeys, false)));
    visited[sr][sc][0] = true;
    queue<tuple<int,int,int>> q;
    q.push({sr, sc, 0});
    int dr[] = {1, -1, 0, 0};
    int dc[] = {0, 0, 1, -1};
    int steps = 0;

    while (!q.empty()) {
        steps++;
        int size = q.size();
        for (int i = 0; i < size; i++) {
            auto [r, c, keys] = q.front(); q.pop();
            for (int j = 0; j < 4; j++) {
                int nr = r + dr[j], nc = c + dc[j];
                if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                char ch = grid[nr][nc];
                if (ch == '#') continue;
                int newKeys = keys;
                if (isupper(ch)) {
                    int need = 1 << (ch - 'A');
                    if (!(keys & need)) continue;
                }
                if (islower(ch)) {
                    newKeys = keys | (1 << (ch - 'a'));
                }
                if (newKeys == allKeysMask) return steps;
                if (visited[nr][nc][newKeys]) continue;
                visited[nr][nc][newKeys] = true;
                q.push({nr, nc, newKeys});
            }
        }
    }
    return -1;
}

int main() {
    vector<string> g1 = {"@.a.#", "###.#", "b.A.B"};
    cout << shortestPathAllKeys(g1) << endl;
    vector<string> g2 = {"@..aA", "..B#.", "....b"};
    cout << shortestPathAllKeys(g2) << endl;
    vector<string> g3 = {"@Aa"};
    cout << shortestPathAllKeys(g3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, hash-set visited | O(m * n * 2^k) | O(m * n * 2^k) |
| Optimized, array-based BFS | O(m * n * 2^k) | O(m * n * 2^k) |

> **Note**
> 
> Both approaches share the same asymptotic bound since k is capped at 6; the optimized version is a constant-factor improvement from faster state lookups and earlier termination.

---

## 11. Key Takeaways

- When a small, bounded collection of binary conditions (here, up to 6 keys) affects reachability, encode it as a bitmask and fold it into the BFS state.
- A cell can be legitimately revisited if the accompanying non-positional state (keys, budget, color) differs from any prior visit.
- Checking the goal condition the moment a new state is generated, rather than when dequeued, avoids one wasted BFS layer.

---

## 12. Final Summary

Shortest Path to Get All Keys extends grid BFS by folding a bitmask of collected keys into the state alongside position, since locks make reachability depend on more than location alone. With at most 6 keys, the state space stays small (m * n * 64 at most), and layer-by-layer BFS finds the minimum number of moves to collect every key, or determines it is impossible.

---

# Practice in the code editor

## Problem

You are given an m x n grid grid where:
- '.' is an empty cell.
- '#' is a wall.
- '@' is the starting point.
- Lowercase letters represent keys.
- Uppercase letters represent locks.

You start at the starting point and one move consists of walking one space in one of the four cardinal directions. You cannot walk outside the grid, or walk into a wall.

If you walk over a key, you can pick it up and you cannot walk over a lock unless you have its corresponding key.

For some 1 <= k <= 6, there is exactly one lowercase and one uppercase letter of the first k letters of the English alphabet in the grid. This means that there is exactly one key for each lock, and one lock for each key; and also that the letters used to represent the keys and locks were chosen in the same order as the English alphabet.

Return the lowest number of moves to acquire all keys. If it is impossible, return -1.

A key stays with you once picked up, cells may be visited more than once, and the walk ends as soon as the last key is picked up. You do not have to open every lock, only collect every key. The starting cell counts as an empty cell.

Input format: The first line contains an integer m, the number of rows. Each of the next m lines contains one row of the grid as a string of n characters with no spaces.

Output format: Print a single integer, the minimum number of moves needed to collect all keys, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  grid = ["@.a.#","###.#","b.A.B"]
Output: 8
```

Walk right 2 moves to pick up key a. Then go right to (0,3), down to (2,3), left through lock A (now open) to (2,1) and on to key b at (2,0). That is 2 + 6 = 8 moves. Lock B never needs to be opened.
**Example 2**

```
Input:  grid = ["@..aA","..B#.","....b"]
Output: 6
```

Walk right 3 moves to key a at (0,3), step onto lock A at (0,4) with key a, then go down 2 moves to key b at (2,4). That is 6 moves.
**Example 3**

```
Input:  grid = ["@Aa"]
Output: -1
```

The only way to reach key a passes through lock A, which needs key a, so it is impossible.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 30`
- `grid[i][j] is either an English letter, '.', '#', or '@'`
- `There is exactly one '@' in the grid`
- `The number of keys in the grid is in the range [1, 6]`
- `Each key in the grid is unique`
- `Each key in the grid has a matching lock`

## Hints

<details><summary>Hint 1</summary>

Since there are at most 6 keys, represent the set of collected keys as a bitmask, an integer from 0 to 63.

</details>

<details><summary>Hint 2</summary>

BFS state is (row, col, keys bitmask), not just (row, col), since the same cell can be reachable or not depending on which keys are held.

</details>

<details><summary>Hint 3</summary>

A lock cell is only enterable if its matching key bit is already set; a key cell always sets its bit when entered.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m;
    cin >> m;
    vector<string> grid(m);
    for (int i = 0; i < m; i++) cin >> grid[i];

    // Write your solution here.
    // BFS with state (row, col, keys collected as a bitmask). Locks
    // (A-F) require the matching key bit already set; keys (a-f) set
    // their bit when picked up. Print the first BFS layer where all
    // keys are collected, or -1 if never.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = Integer.parseInt(sc.nextLine().trim());
        String[] grid = new String[m];
        for (int i = 0; i < m; i++) grid[i] = sc.nextLine();

        // Write your solution here.
        // BFS with state (row, col, keys collected as a bitmask). Locks
        // (A-F) require the matching key bit already set; keys (a-f) set
        // their bit when picked up. Print the first BFS layer where all
        // keys are collected, or -1 if never.
    }
}

```

**python**

```python
def main():
    m = int(input())
    grid = [input() for _ in range(m)]

    # Write your solution here.
    # BFS with state (row, col, keys collected as a bitmask). Locks
    # (A-F) require the matching key bit already set; keys (a-f) set
    # their bit when picked up. Print the first BFS layer where all
    # keys are collected, or -1 if never.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const m = parseInt(data[0]);
const grid = [];
for (let i = 0; i < m; i++) grid.push(data[1 + i]);

// Write your solution here.
// BFS with state (row, col, keys collected as a bitmask). Locks
// (A-F) require the matching key bit already set; keys (a-f) set
// their bit when picked up. Print the first BFS layer where all
// keys are collected, or -1 if never.

```

## Sample test cases

**Test 1**

Input:

```
3
@.a.#
###.#
b.A.B
```

Expected output:

```
8
```
**Test 2**

Input:

```
3
@..aA
..B#.
....b
```

Expected output:

```
6
```
**Test 3**

Input:

```
1
@Aa
```

Expected output:

```
-1
```

