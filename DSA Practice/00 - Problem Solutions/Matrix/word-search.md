# Word Search

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: tracking visited cells with a separate grid versus marking them in place on the board with a sentinel character.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/word-search  
Code editor: https://algorithmxlr8.io/solve-dsa/word-search

## 1. Problem Statement

Given an m x n grid of characters **board** and a string **word**, return true if word exists in the grid. The word must be constructed from letters of SEQUENTIALLY ADJACENT cells (horizontally or vertically neighboring), and the same cell may not be used more than once within a single word.

![](../images/word-search/1785015486945-335045314.png)

*DFS with backtracking from every cell matching the word's first letter*

| Aspect | Detail |
|---|---|
| Input | A character grid board, and a string word to search for |
| Output | true if word can be traced out via a sequence of adjacent, non-repeated cells, false otherwise |
| Goal | Search efficiently, abandoning unpromising paths as early as possible |
| Constraints | m == board.length; n == board[i].length; 1 <= m, n <= 6; 1 <= word.length <= 15; board and word consist of English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Building a path letter by letter, needing to try multiple directions at each step | Depth-first search (DFS) with backtracking |
| A cell cannot be reused within the same path | Track visited cells for the CURRENT path only, undoing that mark the moment a path is abandoned |
| A path might fail partway through, requiring a different direction to be tried instead | Explore one direction fully, and if it fails, restore state and try the next, the defining behavior of backtracking |

---

## 3. Understand the Problem

Given a grid of letters and a target word, determine whether the word can be spelled out by moving between horizontally or vertically adjacent cells, never reusing a cell within the same attempt.

> **Analogy: Tracing a Word Through a Letter Maze With No Retracing**
> 
> Like tracing a path through a grid of letter tiles with a pencil, spelling out a target word one letter at a time by moving to an adjacent tile at each step, never crossing back over a tile already used in the current trace. If a path leads to a dead end partway through, the pencil lifts back up to the last valid point and tries a different direction instead.

![](../images/word-search/1785015488988-321590571.png)

*A failed path unmarks its visited cell and lets a different direction be tried at that step*

---

## 4. Understand with Examples

### Example: board = [[A,B,C,E],[S,F,C,S],[A,D,E,E]], word = "SEE"

| Step | Result | Why |
|---|---|---|
| Starting at (1,0)="S": no adjacent "E" leads anywhere useful, this attempt fails | First start attempt fails | No valid continuation of "SEE" exists from this starting position |
| Starting at (1,3)="S": move to (2,3)="E", then to (2,2)="E" | Path found: (1,3) -> (2,3) -> (2,2) | Every step moves to an adjacent, unused cell matching the next needed letter |
| Answer | true | "SEE" can be traced out along this exact path |

### Example: board = [[A,B,C,E],[S,F,C,S],[A,D,E,E]], word = "ABCB"

| Step | Result | Why |
|---|---|---|
| Starting at (0,0)="A", moving to (0,1)="B", then (0,2)="C": the next needed letter is "B" again, but the only adjacent "B" is the one already used | Every attempted path fails | No valid, non-repeating path spells out "ABCB" anywhere in this grid |
| Answer | false | The word cannot be traced without reusing a cell |

---

## 5. How Should We Think?

Before trying to find some clever formula, notice that this is fundamentally a search problem: try a direction, and if it fails, undo and try another, which is the defining shape of backtracking.

> 💡 **Building the Intuition**
> 
> Observation 1: Any cell matching the word's FIRST letter is a valid place to start attempting a path.  
>   
> Observation 2: From a matching cell, the next letter must be found in one of its 4 adjacent cells (up, down, left, right); if none match, this entire path attempt fails immediately.  
>   
> Observation 3: A cell already used earlier in the CURRENT path attempt cannot be reused, so it must be marked as "in use" for the duration of exploring further from it, and un-marked the moment that exploration proves unsuccessful (backtracking).  
>   
> Observation 4: If any explored direction from a given cell succeeds in completing the rest of the word, the search stops immediately and reports success; if all 4 directions fail, this cell's attempt fails, its mark is undone, and the search backs up to try a different choice made earlier.  
>   
> Recognizing this "try, mark, recurse, unmark-if-failed" shape as classic depth-first search with backtracking is the key structural insight for this entire problem.

This is a classic DFS with backtracking pattern: explore a path fully before abandoning it, and always undo any temporary state changes (marking a cell as visited) the moment a path is found not to work.

---

## 6. Brute Force Solution

Use a separate boolean grid to track which cells are currently part of the in-progress path, alongside the DFS and backtracking logic.

### Step by step algorithm

- For every cell in the grid matching the word's first letter, start a depth-first search attempt.
- At each step, check whether the current cell matches the needed letter and hasn't been visited yet in this attempt; if so, mark it visited, recursively try all 4 directions for the next letter, and unmark it if none succeed.

**python**

```python
def exist(board, word):
    rows, cols = len(board), len(board[0])
    n = len(word)
    visited = [[False] * cols for _ in range(rows)]

    def dfs(i, j, k):
        if k == n:
            return True
        if i < 0 or i >= rows or j < 0 or j >= cols or visited[i][j] or board[i][j] != word[k]:
            return False
        visited[i][j] = True                                                # track visited cells using a SEPARATE grid, rather than modifying board
        found = (dfs(i + 1, j, k + 1) or dfs(i - 1, j, k + 1) or
                 dfs(i, j + 1, k + 1) or dfs(i, j - 1, k + 1))
        visited[i][j] = False                                                # backtrack: this cell is free again for other paths
        return found

    for i in range(rows):
        for j in range(cols):
            if dfs(i, j, 0):
                return True
    return False


if __name__ == "__main__":
    board = [['A','B','C','E'],['S','F','C','S'],['A','D','E','E']]
    print(exist(board, 'SEE'))
```

**java**

```java
import java.util.*;

public class Main {
    boolean exist(char[][] board, String word) {
        int rows = board.length, cols = board[0].length;
        boolean[][] visited = new boolean[rows][cols];
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                if (dfs(board, word, i, j, 0, visited)) return true;
            }
        }
        return false;
    }

    boolean dfs(char[][] board, String word, int i, int j, int k, boolean[][] visited) {
        if (k == word.length()) return true;
        int rows = board.length, cols = board[0].length;
        if (i < 0 || i >= rows || j < 0 || j >= cols || visited[i][j] || board[i][j] != word.charAt(k)) return false;
        visited[i][j] = true;                                                     // track visited cells using a SEPARATE grid, rather than modifying board
        boolean found = dfs(board, word, i + 1, j, k + 1, visited) ||
                         dfs(board, word, i - 1, j, k + 1, visited) ||
                         dfs(board, word, i, j + 1, k + 1, visited) ||
                         dfs(board, word, i, j - 1, k + 1, visited);
        visited[i][j] = false;                                                     // backtrack: this cell is free again for other paths
        return found;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        char[][] board = {{'A','B','C','E'}, {'S','F','C','S'}, {'A','D','E','E'}};
        System.out.println(solution.exist(board, "SEE"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool dfs(vector<vector<char>>& board, const string& word, int i, int j, int k, vector<vector<bool>>& visited) {
    if (k == (int)word.size()) return true;
    int rows = (int)board.size(), cols = (int)board[0].size();
    if (i < 0 || i >= rows || j < 0 || j >= cols || visited[i][j] || board[i][j] != word[k]) return false;
    visited[i][j] = true;                                                       // track visited cells using a SEPARATE grid, rather than modifying board
    bool found = dfs(board, word, i + 1, j, k + 1, visited) ||
                 dfs(board, word, i - 1, j, k + 1, visited) ||
                 dfs(board, word, i, j + 1, k + 1, visited) ||
                 dfs(board, word, i, j - 1, k + 1, visited);
    visited[i][j] = false;                                                       // backtrack: this cell is free again for other paths
    return found;
}

bool exist(vector<vector<char>>& board, string word) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    vector<vector<bool>> visited(rows, vector<bool>(cols, false));
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            if (dfs(board, word, i, j, 0, visited)) return true;
        }
    }
    return false;
}

int main() {
    vector<vector<char>> board = {{'A','B','C','E'}, {'S','F','C','S'}, {'A','D','E','E'}};
    cout << (exist(board, "SEE") ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- A separate visited grid tracks which cells are part of the current path attempt, keeping the original board completely untouched.
- The DFS returns true immediately once k reaches the word's length, meaning every letter has been successfully matched.
- visited[i][j] is reset to false immediately after all 4 directions have been tried, correctly implementing the backtracking undo step.

---

## 7. Analyze the Brute Force

Every possible starting cell and every possible path from it is explored via DFS, so the correct answer is always found.

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols * 4^L) in the worst case, where L is the word's length, since each of the roughly rows*cols starting cells can branch into up to 4 directions at each of L steps.  
> **Space:** O(rows * cols) for the separate visited grid, plus O(L) for the recursion stack.

**Limitation:** maintaining a separate visited grid uses extra space, when the board itself can be temporarily modified in place (and restored afterward) to track the same information without any additional storage.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses a separate visited grid. Instead, temporarily overwrite the current cell's character directly in board with a sentinel value (one that can never match any letter, such as '#'), marking it as "in use" without any extra grid. After exploring all 4 directions, restore the original character before returning, whether the exploration succeeded or failed, correctly implementing backtracking using the board itself as the only storage needed.

Same DFS structure as the brute force, but instead of a separate visited array, save the current cell's character into a temporary variable, overwrite it with a sentinel character (like '#'), explore all 4 directions, then restore the saved character before returning from this recursive call.

---

## 9. Optimized Solution

Use the board itself as in-place visited-tracking, temporarily overwriting and restoring each cell as the search proceeds.

### Dry run for board = [[A,B,C,E],[S,F,C,S],[A,D,E,E]], word = "SEE"

| Step | Position | Action | k (letters matched) |
|---|---|---|---|
| 1 | (1,0) | Matches 'S' (k=0); no adjacent 'E' works; this start fails entirely | 0 (failed) |
| 2 | (1,3) | Matches 'S' (k=0); mark board[1][3]='#' | 1 |
| 3 | (2,3) | Matches 'E' (k=1); mark board[2][3]='#' | 2 |
| 4 | (2,2) | Matches 'E' (k=2); k now equals word.length(3), success! | 3 (done) |

> **Final answer**
> 
> A complete path (1,3) -> (2,3) -> (2,2) spells out "SEE" exactly, so the answer is true.

**python**

```python
def exist(board, word):
    rows, cols = len(board), len(board[0])
    n = len(word)

    def dfs(i, j, k):
        if k == n:
            return True
        if i < 0 or i >= rows or j < 0 or j >= cols or board[i][j] != word[k]:
            return False
        temp = board[i][j]
        board[i][j] = '#'                                                   # mark this cell as used directly in the board, no extra grid needed
        found = (dfs(i + 1, j, k + 1) or dfs(i - 1, j, k + 1) or
                 dfs(i, j + 1, k + 1) or dfs(i, j - 1, k + 1))
        board[i][j] = temp                                                  # backtrack: restore the original character for other paths
        return found

    for i in range(rows):
        for j in range(cols):
            if dfs(i, j, 0):
                return True
    return False


if __name__ == "__main__":
    board = [['A','B','C','E'],['S','F','C','S'],['A','D','E','E']]
    print(exist(board, 'SEE'))
```

**java**

```java
import java.util.*;

public class Main {
    boolean exist(char[][] board, String word) {
        int rows = board.length, cols = board[0].length;
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                if (dfs(board, word, i, j, 0)) return true;
            }
        }
        return false;
    }

    boolean dfs(char[][] board, String word, int i, int j, int k) {
        if (k == word.length()) return true;
        int rows = board.length, cols = board[0].length;
        if (i < 0 || i >= rows || j < 0 || j >= cols || board[i][j] != word.charAt(k)) return false;
        char temp = board[i][j];
        board[i][j] = '#';                                                          // mark this cell as used directly in the board, no extra grid needed
        boolean found = dfs(board, word, i + 1, j, k + 1) ||
                         dfs(board, word, i - 1, j, k + 1) ||
                         dfs(board, word, i, j + 1, k + 1) ||
                         dfs(board, word, i, j - 1, k + 1);
        board[i][j] = temp;                                                          // backtrack: restore the original character for other paths
        return found;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        char[][] board = {{'A','B','C','E'}, {'S','F','C','S'}, {'A','D','E','E'}};
        System.out.println(solution.exist(board, "SEE"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool dfs(vector<vector<char>>& board, const string& word, int i, int j, int k) {
    if (k == (int)word.size()) return true;
    int rows = (int)board.size(), cols = (int)board[0].size();
    if (i < 0 || i >= rows || j < 0 || j >= cols || board[i][j] != word[k]) return false;
    char temp = board[i][j];
    board[i][j] = '#';                                                             // mark this cell as used directly in the board, no extra grid needed
    bool found = dfs(board, word, i + 1, j, k + 1) ||
                 dfs(board, word, i - 1, j, k + 1) ||
                 dfs(board, word, i, j + 1, k + 1) ||
                 dfs(board, word, i, j - 1, k + 1);
    board[i][j] = temp;                                                             // backtrack: restore the original character for other paths
    return found;
}

bool exist(vector<vector<char>>& board, string word) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            if (dfs(board, word, i, j, 0)) return true;
        }
    }
    return false;
}

int main() {
    vector<vector<char>> board = {{'A','B','C','E'}, {'S','F','C','S'}, {'A','D','E','E'}};
    cout << (exist(board, "SEE") ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols * 4^L), the same asymptotic bound as the brute force, since the exploration pattern is unchanged.  
> **Space:** O(L) for the recursion stack alone, since no separate visited grid is needed.

### Why This Works

Temporarily overwriting board[i][j] with a sentinel character (guaranteed never to match any letter of word) achieves exactly the same effect as a separate visited flag: any attempt to revisit this cell during the current exploration will immediately fail the character-match check. Restoring the original character before returning from the recursive call ensures that OTHER paths (explored later, from different starting points or different branches) still see the board in its true, original state.

| Case | What happens |
|---|---|
| Current cell matches the needed letter and is not the sentinel | Temporarily mark it, explore all 4 directions recursively |
| All 4 directions fail to complete the word | Restore the original character (undo the mark) before returning false, allowing other branches to reuse this cell |
| k reaches word.length | Every letter has been matched in sequence; return true immediately, propagating success up the call stack |

### Code walkthrough

- The base case (k == word.length()) is checked FIRST, before any bounds or character checks, since success should be reported the instant the full word is matched.
- The sentinel character '#' is chosen specifically because it can never appear in word (which consists only of English letters), guaranteeing it never accidentally matches.
- Restoring board[i][j] = temp happens unconditionally after the 4 recursive calls, regardless of whether found ended up true or false, correctly cleaning up for both outcomes.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separate visited grid) | O(rows * cols * 4^L) | O(rows * cols) + O(L) | Tracks visited cells using an additional full-size grid |
| Optimized (in-place marking via sentinel) | O(rows * cols * 4^L) | O(L) | Reuses the board itself for visited-tracking, needing only the recursion stack as extra space |

---

## 11. Key Takeaways

DFS with backtracking is defined by its "try, mark, recurse, unmark-if-failed" rhythm; here, the marking can be done directly on the input data itself (using a sentinel value) rather than via separate tracking storage, saving space without changing the algorithm's fundamental correctness or time complexity.

### Common mistakes

- Forgetting to restore the original character after exploring all directions, which would permanently corrupt the board for other starting points or later exploration branches.
- Checking the base case (k == word.length()) AFTER the bounds/character checks instead of before, which can cause an off-by-one error missing the exact moment of success.
- Using a sentinel character that could actually appear in word, which would incorrectly allow a "visited" cell to still match during exploration.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| word has length 1 | Any single matching cell anywhere in the board immediately satisfies the search |
| word is longer than the total number of cells in board | The search can never succeed, since there aren't enough distinct cells to use |
| Multiple valid paths exist for word | The search returns true as soon as ANY one valid path is found, without needing to explore the rest |

### Interview tips

- Explicitly describe the backtracking rhythm ("mark, recurse, unmark") and justify why marking directly on the board (via a sentinel) avoids extra space, since this space-optimization detail is a common and expected follow-up in this specific problem.

> **If The Interviewer Says This, Think This**
> 
> "Find a path spelling out a target sequence using non-repeating adjacent grid cells" points toward DFS with backtracking, exploring each direction fully and undoing any temporary visited-marking the moment a path fails.

### Interview Follow-up Questions

- How would you optimize further for many repeated searches on the same board? Precomputing a set or trie of achievable words (via a single combined DFS pass building all reachable strings) can amortize the cost across many different target words.
- How would this change if diagonal adjacency were also allowed? Simply add the 4 diagonal direction checks alongside the existing 4 orthogonal ones in the recursive exploration step.
- What is the worst-case scenario for this algorithm's exponential time bound? A board filled entirely with the same repeated letter that also matches every letter of word, maximizing the branching factor at every single step of the search.

### Pattern Connections

- The foundational DFS-with-backtracking-on-a-grid pattern, closely related to other grid traversal and path-finding problems elsewhere in this category (e.g., Shortest Path in Binary Matrix uses BFS instead, since it needs the SHORTEST path rather than just existence).

> **Complexity Summary**
> 
> Brute force: O(rows * cols * 4^L) time, O(rows * cols) + O(L) space.  
> Optimized (in-place sentinel marking): O(rows * cols * 4^L) time, O(L) space.

---

## 12. Final Summary

- **Pattern:** DFS with backtracking, marking visited cells directly on the board using a sentinel character
- **Core Idea:** Try a direction fully; if it fails, undo the temporary mark and try a different one, the classic backtracking rhythm
- **Time:** O(rows * cols * 4^L)
- **Space:** O(L) for the recursion stack (in-place marking avoids a separate visited grid)
- **Most Important Observation:** Marking a cell as "in use" can be done directly on the input board via a sentinel value, avoiding the need for separate visited-tracking storage
- **Interview Difficulty:** Medium
- **One-line memory trick:** Mark with a sentinel, explore 4 directions recursively, restore on failure

---

# Practice in the code editor

## Problem

Given an m x n grid of characters board and a string word, return true if word exists in the grid.

The word can be constructed from letters of sequentially adjacent cells, where adjacent cells are horizontally or vertically neighboring. The same letter cell may not be used more than once.

The path may start at any cell and may turn at every step, but it can only move up, down, left or right, never diagonally. Letters are case sensitive, so 'a' and 'A' are different letters.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains a string of exactly n characters, one row of the board. The last line contains word.

Output format: print true if word exists in the grid, otherwise print false.

Follow up: Could you use search pruning to make your solution faster with a larger board?

## Examples

**Example 1**

```
Input:  board = [["A","B","C","E"],["S","F","C","S"],["A","D","E","E"]], word = "ABCCED"
Output: true
```

The path (0,0) -> (0,1) -> (0,2) -> (1,2) -> (2,2) -> (2,1) spells A, B, C, C, E, D without reusing a cell.
**Example 2**

```
Input:  board = [["A","B","C","E"],["S","F","C","S"],["A","D","E","E"]], word = "SEE"
Output: true
```

The path (1,3) -> (2,3) -> (2,2) spells S, E, E.
**Example 3**

```
Input:  board = [["A","B","C","E"],["S","F","C","S"],["A","D","E","E"]], word = "ABCB"
Output: false
```

After A, B, C the only B next to the C at (0,2) is the B at (0,1), which is already used, so the word cannot be completed.

## Constraints

- `m == board.length`
- `n = board[i].length`
- `1 <= m, n <= 6`
- `1 <= word.length <= 15`
- `board and word consists of only lowercase and uppercase English letters`

## Hints

<details><summary>Hint 1</summary>

Try starting a depth-first search from every cell matching word's first letter.

</details>

<details><summary>Hint 2</summary>

Mark the current cell as used before exploring its 4 neighbors for the next letter, and undo that mark (backtrack) if no direction completes the word.

</details>

<details><summary>Hint 3</summary>

Marking can be done directly on the board with a sentinel character (like '#') that can never match a real letter, avoiding a separate visited grid.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int rows, cols;
    cin >> rows >> cols;
    vector<string> board(rows);
    for (int i = 0; i < rows; i++) cin >> board[i];
    string word;
    cin >> word;

    // Write your solution here.
    // Print "true" if word can be traced via sequentially adjacent,
    // non-repeated cells in board, otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rows = sc.nextInt();
        int cols = sc.nextInt();
        String[] board = new String[rows];
        for (int i = 0; i < rows; i++) board[i] = sc.next();
        String word = sc.next();

        // Write your solution here.
        // Print "true" if word can be traced via sequentially adjacent,
        // non-repeated cells in board, otherwise print "false".
    }
}

```

**python**

```python
def main():
    rows, cols = map(int, input().split())
    board = [input().strip() for _ in range(rows)]
    word = input().strip()

    # Write your solution here.
    # Print "true" if word can be traced via sequentially adjacent,
    # non-repeated cells in board, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [rows, cols] = data[0].split(' ').map(Number);
const board = data.slice(1, 1 + rows);
const word = data[1 + rows];

// Write your solution here.
// Print "true" if word can be traced via sequentially adjacent,
// non-repeated cells in board, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
3 4
ABCE
SFCS
ADEE
ABCCED
```

Expected output:

```
true
```
**Test 2**

Input:

```
3 4
ABCE
SFCS
ADEE
SEE
```

Expected output:

```
true
```
**Test 3**

Input:

```
3 4
ABCE
SFCS
ADEE
ABCB
```

Expected output:

```
false
```

