# Word Search II

Difficulty: **Advanced** · Level 1 · 12 min read · Tags: backtracking, trie, dfs · Category: Recursion And Backtracking

> Brute force to optimized: an independent DFS backtracking search per word versus a single DFS pass guided by a trie merging every word's shared prefixes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/word-search-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/word-search-ii

## 1. Problem Statement

**Problem Summary:** Given an m by n board of characters and a list of words, return all words from the list that can be formed by a path of adjacent cells (horizontally or vertically), where the same cell may not be used more than once in a single word.

![](../images/word-search-ii/1785405392869-839467457.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | board (a grid of characters), words (a list of strings) |
| Output | Every word from the list that can be traced out on the board |
| Goal | Search efficiently, without a completely independent search for every single word |
| Constraints | board dimensions up to 12 x 12; up to 30000 words, each up to 10 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Many words to search for at once on the same board | Merge all words into a single trie, so shared prefixes are explored only once |
| A path of adjacent cells, each used at most once | DFS backtracking, marking cells visited and un-marking them on the way back |

---

## 3. Understand the Problem

For every word in the list, determine whether it can be spelled out by moving between horizontally or vertically adjacent cells on the board, never reusing a cell within that one word, and collect every word that succeeds.

> **Analogy: Searching a Grid for Many Words at Once, Sharing the Search Where Possible**
> 
> Picture a word-search puzzle grid, and a whole dictionary of words to hunt for at once. Instead of scanning the grid separately for every single word, words that share a common beginning (like "eat" and "eating") can be searched together, branching apart only once their spellings diverge.

![](../images/word-search-ii/1785405394660-275586655.png)

*Merging every word into one trie lets shared prefixes be explored only once*

---

## 4. Understand with Examples

### Example: words = ["oath","pea","eat","rain"]

On the given board, "oath" and "eat" can be traced out via adjacent cells, while "pea" and "rain" cannot.

### Edge case: no word in the list can be found

The result is simply an empty list.

---

## 5. How Should We Think?

Before searching the board independently for every word, notice that many words in a large list often share common prefixes, and that shared structure can be searched only once.

> 💡 **Building the Intuition**
> 
> Observation 1: Searching the board separately for each of up to 30000 words means potentially re-walking many of the same board paths over and over, once per word that happens to share a prefix.  
>   
> Observation 2: Merging every word into a single trie means all words sharing a prefix share the same trie path, so a single DFS from a board cell can check progress against every word simultaneously.  
>   
> Observation 3: As the DFS walks the board, it also walks down the trie; whenever the trie has no child matching the next board character, that entire path can be abandoned immediately, since no word continues that way.  
>   
> Observation 4: Whenever a trie node marks the end of some word, that word has been found on the board and can be recorded.

This leads to building one trie from all the words, then running a single DFS backtracking search from every board cell that simultaneously checks against every word via the shared trie.

---

## 6. Brute Force Solution

For each word independently, run a full DFS backtracking search from every board cell, checking if that specific word can be traced out.

### Step by step algorithm

- For every word in the list, try starting the search from every cell on the board.
- From a starting cell, recursively check whether the word's next character matches an adjacent unused cell, backtracking whenever a path fails.
- If any starting cell succeeds, add the word to the result.

![](../images/word-search-ii/1785405396153-360481953.png)

*Brute force flow: a completely separate DFS search for every single word*

**python**

```python
def find_words(board, words):
    rows, cols = len(board), len(board[0])

    def exists(word):
        def dfs(r, c, i):
            if i == len(word):
                return True
            if r < 0 or r >= rows or c < 0 or c >= cols or board[r][c] != word[i]:
                return False
            temp = board[r][c]
            board[r][c] = '#'
            found = (dfs(r + 1, c, i + 1) or dfs(r - 1, c, i + 1)
                     or dfs(r, c + 1, i + 1) or dfs(r, c - 1, i + 1))
            board[r][c] = temp
            return found

        return any(dfs(r, c, 0) for r in range(rows) for c in range(cols))

    return [w for w in words if exists(w)]      # a completely independent search per word
```

**java**

```java
public class Main {
    static int rows, cols;
    static char[][] board;

    static boolean exists(String word) {
        for (int r = 0; r < rows; r++)
            for (int c = 0; c < cols; c++)
                if (dfs(r, c, word, 0)) return true;
        return false;
    }

    static boolean dfs(int r, int c, String word, int i) {
        if (i == word.length()) return true;
        if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != word.charAt(i)) return false;
        char temp = board[r][c];
        board[r][c] = '#';
        boolean found = dfs(r + 1, c, word, i + 1) || dfs(r - 1, c, word, i + 1)
                      || dfs(r, c + 1, word, i + 1) || dfs(r, c - 1, word, i + 1);
        board[r][c] = temp;
        return found;
    }
    // findWords(board, words): for each word, call exists(word) independently
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int rows, cols;
vector<vector<char>> board;

bool dfs(int r, int c, const string& word, int i) {
    if (i == (int)word.size()) return true;
    if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != word[i]) return false;
    char temp = board[r][c];
    board[r][c] = '#';
    bool found = dfs(r + 1, c, word, i + 1) || dfs(r - 1, c, word, i + 1)
               || dfs(r, c + 1, word, i + 1) || dfs(r, c - 1, word, i + 1);
    board[r][c] = temp;
    return found;
}

bool exists(const string& word) {
    for (int r = 0; r < rows; r++)
        for (int c = 0; c < cols; c++)
            if (dfs(r, c, word, 0)) return true;
    return false;
}
// findWords(board, words): for each word, call exists(word) independently
```

### Why the code is written this way

- exists(word) is a completely self-contained DFS search, with no awareness of any other word being searched for.
- Words sharing a long common prefix each re-walk that same prefix on the board independently.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(words.length times rows times cols times 4 to the power word length), a completely fresh DFS search per word.  
> **Space:** O(word length) per search, for the recursion stack.

**Limitation:** with up to 30000 words, many sharing prefixes, this is far too slow; searching board paths for one word's prefix gives no benefit to any other word that shares it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why searching per word independently is wasteful: words with a shared prefix (like "eat" and "eating") would each re-walk the exact same board path for that shared portion.  
>   
> What structure merges shared prefixes: a trie built from all the words at once, where common prefixes collapse into the same path through the trie.  
>   
> How the DFS uses the trie: instead of checking against one word's characters, the DFS walks the trie alongside the board, checking whether the trie has a child matching the current board character; if not, that path is abandoned immediately, since no word continues that way.  
>   
> The core idea: build one shared trie from every word, then run a single DFS backtracking search per starting cell that checks progress against every word simultaneously via the trie.

Build a trie containing every word, marking trie nodes that complete a word. From every board cell, run a DFS that walks the trie in lockstep with the board: if the trie has no child for the current cell's character, stop immediately; if the current trie node marks a complete word, record it; otherwise, continue to unvisited adjacent cells, marking the current cell used and restoring it afterward.

---

## 9. Optimized Solution

![](../images/word-search-ii/1785405397535-350234301.png)

*Optimized flow: one DFS per cell, walking a shared trie instead of searching per word*

**python**

```python
def find_words(board, words):
    root = {}
    for word in words:
        node = root
        for ch in word:
            node = node.setdefault(ch, {})
        node['#word'] = word                 # marks the end of a complete word

    rows, cols = len(board), len(board[0])
    found = set()

    def dfs(r, c, node):
        ch = board[r][c]
        if ch not in node:
            return                             # no word continues down this path, prune immediately
        next_node = node[ch]
        if '#word' in next_node:
            found.add(next_node['#word'])
        board[r][c] = '#'
        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nr, nc = r + dr, c + dc
            if 0 <= nr < rows and 0 <= nc < cols and board[nr][nc] != '#':
                dfs(nr, nc, next_node)
        board[r][c] = ch

    for r in range(rows):
        for c in range(cols):
            dfs(r, c, root)
    return list(found)
```

**java**

```java
import java.util.*;

public class Main {
    static Map<Character, Object> buildTrieChild() { return new HashMap<>(); }

    static void dfs(char[][] board, int r, int c, Map<Character, Object> node, Set<String> found) {
        char ch = board[r][c];
        Object childObj = node.get(ch);
        if (childObj == null) return;             // no word continues down this path, prune immediately
        @SuppressWarnings("unchecked")
        Map<Character, Object> next = (Map<Character, Object>) childObj;
        if (next.containsKey('#')) found.add((String) next.get('#'));
        board[r][c] = '#';
        int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
        for (int[] d : dirs) {
            int nr = r + d[0], nc = c + d[1];
            if (nr >= 0 && nr < board.length && nc >= 0 && nc < board[0].length && board[nr][nc] != '#') {
                dfs(board, nr, nc, next, found);
            }
        }
        board[r][c] = ch;
    }
    // Build the trie from all words first, storing the complete word under key '#' at its final node.
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode {
    TrieNode* children[26] = {};
    string word = "";
};

void dfs(vector<vector<char>>& board, int r, int c, TrieNode* node, set<string>& found) {
    char ch = board[r][c];
    if (!node->children[ch - 'a']) return;        // no word continues down this path, prune immediately
    TrieNode* next = node->children[ch - 'a'];
    if (!next->word.empty()) found.insert(next->word);
    board[r][c] = '#';
    int dr[] = {1,-1,0,0}, dc[] = {0,0,1,-1};
    for (int i = 0; i < 4; i++) {
        int nr = r + dr[i], nc = c + dc[i];
        if (nr >= 0 && nr < (int)board.size() && nc >= 0 && nc < (int)board[0].size() && board[nr][nc] != '#') {
            dfs(board, nr, nc, next, found);
        }
    }
    board[r][c] = ch;
}
// Build the trie from all words first, storing the complete word at its final node.
```

### Why This Works

Because every word's prefix is merged into a single trie, a DFS starting from a board cell checks its progress against every word sharing that prefix simultaneously, instead of repeating the same board walk once per word. The moment the trie has no child for the current character, the search knows immediately that no word (not just one) continues that way, pruning the entire subtree of possibilities at once.

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols times 4 to the power maximum word length), one shared DFS search overall, rather than one per word.  
> **Space:** O(total characters across all words) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independent DFS per word) | O(words.length times rows times cols times 4^L) | O(L) per search | Correct, but repeats shared-prefix work across every matching word. |
| Optimized (shared trie, one DFS pass) | O(rows times cols times 4^L) | O(total word characters) | The expected answer, a genuine complexity class improvement when many words share prefixes. |

---

## 11. Key Takeaways

Word Search II is a direct combination of two techniques: DFS backtracking on a grid (from Word Search I), and merging many words into a shared trie so their common prefixes are searched only once, pruning entire groups of words the moment their shared prefix fails to continue.

### Common Mistakes

- Forgetting to un-mark a visited cell after backtracking, which would corrupt later searches from other starting cells.
- Not removing a word from the trie (or otherwise marking it found) after it is discovered, which can cause duplicate results if the same word appears via multiple paths.
- Building a separate trie search per word instead of one merged trie for all of them.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No words can be found on the board | The result is an empty list. |
| A word longer than the total number of cells | Can never be found, naturally excluded by the search. |

### Interview Tips

Explicitly stating why merging words into a trie helps, "words sharing a prefix are explored together, and pruning happens for all of them at once", shows the key optimization insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"searching per word seems slow with many words"**, think: merge every word into one trie, so shared prefixes are explored, and pruned, only once.

### Interview Follow-up Questions

- How would you remove a word from the trie once it has been found, to avoid rediscovering it via a different path?
- How does this problem's complexity change with the board size versus the number and length of words?

### Pattern Connections

- Word Search I, the single-word version this problem extends.
- Any "search for many strings against the same data" problem where merging them into a trie avoids repeated prefix work.

> **Complexity Summary**
> 
> The brute force runs independent searches per word; the optimized shared-trie DFS runs a single pass over the board, checking all words at once.

---

## 12. Final Summary

- **Pattern:** DFS backtracking on a grid, guided by a trie merging every target word.
- **Core Idea:** merge all words into one trie so a single DFS pass checks progress against every word simultaneously, pruning the instant no word continues the current path.
- **Time:** O(words.length times rows times cols times 4^L) for the brute force, O(rows times cols times 4^L) for the optimized shared-trie approach.
- **Space:** O(L) per search for the brute force, O(total word characters) for the trie in the optimized approach.
- **Most Important Observation:** words sharing a prefix can be searched together, and pruned together, using a single merged trie instead of independent searches.
- **Interview Difficulty:** combines two well-known techniques, grid backtracking and tries, into a single, higher-value solution.
- **One line memory trick:** merge every word into one trie; DFS the board once, walking the trie alongside it.

---

# Practice in the code editor

## Problem

Given an m x n board of characters and a list of strings words, return all words on the board.

Each word must be constructed from letters of sequentially adjacent cells, where adjacent cells are horizontally or vertically neighboring. The same letter cell may not be used more than once in a word.

Different words may share cells, because the rule about using a cell once applies to each word separately. Every word that can be traced is reported exactly once, even if it can be traced along several paths.

LeetCode accepts the words in any order. This page prints them in the order a search discovers them: the board cells are scanned row by row from the top, left to right within a row, and from each cell a depth-first search follows adjacent cells, trying the neighbour below first, then above, then to the right, then to the left. A word is printed when it is discovered for the first time.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains a string of exactly n characters, one row of the board. The next line contains k, the number of words, and each of the next k lines contains one word.

Output format: print every word that can be found on the board, one per line, in the order described above. If no word can be found, print nothing.

## Examples

**Example 1**

```
Input:  board = [["o","a","a","n"],["e","t","a","e"],["i","h","k","r"],["i","f","l","v"]], words = ["oath","pea","eat","rain"]
Output: ["oath","eat"]
```

"oath" is traced from (0,0) through (0,1), (1,1) and (2,1), and "eat" from (1,3) through (1,2) and (1,1). There is no p on the board for "pea", and "rain" cannot be traced. The scan reaches (0,0) before (1,3), so oath is printed first.
**Example 2**

```
Input:  board = [["a","b"],["c","d"]], words = ["abcb"]
Output: 
```

The path would start with a at (0,0) and b at (0,1), but the only c is at (1,0), which is not adjacent to b, so "abcb" cannot be traced. No word is found, so nothing is printed.

## Constraints

- `m == board.length`
- `n == board[i].length`
- `1 <= m, n <= 12`
- `board[i][j] is a lowercase English letter`
- `1 <= words.length <= 3 * 10^4`
- `1 <= words[i].length <= 10`
- `words[i] consists of lowercase English letters`
- `All the strings of words are unique`

## Hints

<details><summary>Hint 1</summary>

Merge every word into a single trie, marking nodes that complete a word.

</details>

<details><summary>Hint 2</summary>

Run one DFS backtracking search from every board cell, walking the trie in lockstep with the board.

</details>

<details><summary>Hint 3</summary>

Prune the instant the trie has no child matching the current cell's character.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<string> board(m);
    for (auto& row : board) cin >> row;
    int w;
    cin >> w;
    vector<string> words(w);
    for (auto& word : words) cin >> word;

    // Write your solution here.
    // Print every word found, one per line, in the order first discovered scanning cells row by row, exploring down, up, right, left.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt(), n = sc.nextInt();
        String[] board = new String[m];
        for (int i = 0; i < m; i++) board[i] = sc.next();
        int w = sc.nextInt();
        String[] words = new String[w];
        for (int i = 0; i < w; i++) words[i] = sc.next();

        // Write your solution here.
        // Print every word found, one per line, in the order first discovered scanning cells row by row, exploring down, up, right, left.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    board = [input() for _ in range(m)]
    w = int(input())
    words = [input() for _ in range(w)]

    # Write your solution here.
    # Print every word found, one per line, in the order first discovered scanning cells row by row, exploring down, up, right, left.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [m, n] = data[idx++].split(/\s+/).map(Number);
const board = [];
for (let i = 0; i < m; i++) board.push(data[idx++]);
const w = parseInt(data[idx++]);
const words = [];
for (let i = 0; i < w; i++) words.push(data[idx++]);

// Write your solution here.
// Print every word found, one per line, in the order first discovered scanning cells row by row, exploring down, up, right, left.

```

## Sample test cases

**Test 1**

Input:

```
4 4
oaan
etae
ihkr
iflv
4
oath
pea
eat
rain
```

Expected output:

```
oath
eat
```

