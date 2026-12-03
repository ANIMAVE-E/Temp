# Word Squares

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: backtracking, tries · Category: Tries

> Trying every ordered arrangement directly versus backtracking guided by a prefix trie built from the word list.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/word-squares  
Code editor: https://algorithmxlr8.io/solve-dsa/word-squares

## 1. Problem Statement

**Problem Summary:** Given an array of unique strings words, all of the same length, return every possible word square that can be formed using words from the array. A word square is an arrangement of words into a grid such that the k-th row and the k-th column spell out exactly the same word, for every row and column.

![](../images/word-squares/1786175199544-876561089.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | words, an array of unique strings, all having the same length. |
| Output | A list of word squares, each one a full arrangement of words satisfying the row equals column property. |
| Constraint | A word can be reused across different squares in the answer, but each individual square uses exactly as many words as their shared length. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking guided by a prefix trie, where the letters already placed determine an exact required prefix for the next word. |
| Difficulty | Advanced |
| Tags | Backtracking, Tries |
| Interview Focus | Recognising that after placing some rows, the column letters already fix a required prefix for the next row, and using a trie to look up matching words quickly instead of scanning the whole word list repeatedly. |

---

## 3. Understand the Problem

A word square is a tightly constrained grid, since choosing an early row immediately restricts what every later row can possibly be, through the shared column letters. This makes it a strong candidate for backtracking with early pruning.

> **Imagine filling in a crossword style grid where every new word placed must agree exactly with the letters already sitting in its column from previous rows. Instead of trying every word in the dictionary at each step, only words that already match those fixed letters are worth considering at all.**
> 
> Analogy: Filling A Crossword Where Each New Word Must Match Letters Already Placed

![](../images/word-squares/1786175200466-993163913.png)

*The k-th row and the k-th column must always spell the exact same word*

---

## 4. Understand with Examples

### Example: words equal to area, lead, wall, lady, ball

| Step | Result |
|---|---|
| Square formed by ball, area, lead, lady | rows and columns match exactly |
| Answer | includes ball, area, lead, lady as one valid square |

### Example: words equal to abat, baba, atan, atal

| Step | Result |
|---|---|
| Square formed by baba, abat, baba, atan does not satisfy the property directly | only truly valid squares are kept |
| Valid squares found by the search | baba, abat, baba is not valid, but abat, baba, atan, atal, or similar valid combinations, are checked and kept |

### Edge case: words with length 1

Every single word by itself trivially forms a valid one by one word square, since there is only one row and one column, and they are automatically equal.

---

## 5. How Should We Think?

Trying every possible ordered selection of words directly is extremely wasteful, since most combinations fail almost immediately due to mismatched letters. The key is to use the structure of the square itself to prune early.

> 💡 **How Should We Think?**
> 
> Observation 1: Once some rows of the square are placed, the column letters at those positions are already fixed, which means the next row must start with exactly those letters as a prefix.  
>   
> Observation 2: This turns finding the next valid row into a prefix lookup, find every word in the list that starts with a specific required prefix, rather than checking every word in the list one by one.  
>   
> Observation 3: A trie built from all the words supports exactly this kind of prefix lookup efficiently, quickly returning only the words that could possibly extend the current partial square.  
>   
> Observation 4: Backtracking naturally fits here, try a candidate row that matches the required prefix, recurse to fill in the next row, and undo the choice if no valid completion is found, moving on to the next candidate.

![](../images/word-squares/1786175201119-843574856.png)

*Each new row's required prefix is already known from the columns filled so far*

Using the column letters already placed to compute an exact required prefix, and looking that prefix up directly through a trie, is what keeps the search efficient.

---

## 6. Brute Force Solution

Try every possible ordered selection of words from the list, and check directly whether it forms a valid word square.

### Step by step algorithm

- Generate every ordered arrangement of words of length equal to the word length, allowing repeats since the same word could theoretically be reused.
- For each arrangement, check whether every row matches its corresponding column exactly.
- Keep every arrangement that passes this check.

![](../images/word-squares/1786175202484-64028290.png)

*Brute force, try every possible ordered arrangement and check each one directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValidSquare(vector<string>& square) {
    int n = (int)square.size();
    for (int r = 0; r < n; r++) {
        for (int c = 0; c < n; c++) {
            if (square[r][c] != square[c][r]) return false;
        }
    }
    return true;
}

void generate(vector<string>& words, int wordLen, vector<string>& current,
              vector<vector<string>>& results) {
    if ((int)current.size() == wordLen) {
        if (isValidSquare(current)) results.push_back(current);
        return;
    }
    for (auto& w : words) {
        current.push_back(w);
        generate(words, wordLen, current, results);   // tries every word regardless of fit
        current.pop_back();
    }
}

vector<vector<string>> wordSquares(vector<string>& words) {
    vector<vector<string>> results;
    vector<string> current;
    generate(words, (int)words[0].size(), current, results);
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidSquare(List<String> square) {
        int n = square.size();
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (square.get(r).charAt(c) != square.get(c).charAt(r)) return false;
            }
        }
        return true;
    }

    void generate(String[] words, int wordLen, List<String> current, List<List<String>> results) {
        if (current.size() == wordLen) {
            if (isValidSquare(current)) results.add(new ArrayList<>(current));
            return;
        }
        for (String w : words) {
            current.add(w);
            generate(words, wordLen, current, results);   // tries every word regardless of fit
            current.remove(current.size() - 1);
        }
    }

    List<List<String>> wordSquares(String[] words) {
        List<List<String>> results = new ArrayList<>();
        generate(words, words[0].length(), new ArrayList<>(), results);
        return results;
    }
}
```

**python**

```python
def is_valid_square(square):
    n = len(square)
    for r in range(n):
        for c in range(n):
            if square[r][c] != square[c][r]:
                return False
    return True


def word_squares(words):
    results = []
    current = []
    word_len = len(words[0])

    def generate():
        if len(current) == word_len:
            if is_valid_square(current):
                results.append(current[:])
            return
        for w in words:
            current.append(w)
            generate()             # tries every word regardless of fit
            current.pop()

    generate()
    return results
```

### Why the code is written this way

- Every possible arrangement is generated first, and the validity check is only applied once a full square has been built.
- This is simple to reason about, but it does an enormous amount of unnecessary work building squares that fail the very first row comparison.

---

## 7. Analyze the Brute Force

This checks every possible arrangement, so any valid square is guaranteed to be found.

> **Note**
> 
> **Time:** O of w to the power n, times n squared, where w is the number of words and n is the word length, since every arrangement is built and then validated.  
> **Space:** O(n squared), for a single square, not counting the exponential number of squares tried.

**Limitation:** almost every arrangement is doomed from the very first mismatch, yet the brute force still fully builds it before checking, wasting enormous amounts of work.

---

## 8. Optimize the Solution

> 💡 **Why A Prefix Trie Turns This Into A Fast Search**
> 
> Why building full arrangements first is wasteful: as soon as one row is placed, the column letters already rule out most other words for the next row, so trying words that clearly cannot fit is pure waste.  
>   
> What changes: build a trie of all the words first, so that given any prefix, every word starting with that exact prefix can be found quickly. During backtracking, compute the required prefix for the next row directly from the columns filled so far, and only try words matching that prefix.

Build a trie containing every word. Starting with an empty square, at each step compute the prefix required for the next row using the letters already placed in the relevant column positions. Look up all words in the trie matching that prefix, try each one as the next row, recurse, and undo the choice if it does not lead to a complete square.

---

## 9. Optimized Solution

Because the trie only returns words that already match the required prefix, invalid rows are never even considered, drastically cutting down the search.

### Dry run for words including ball, area, lead, lady, after placing ball as row 0

| Row Being Filled | Required Prefix | Trie Lookup Result |
|---|---|---|
| row 1 | starts with the letter a, from column 1 of ball | area matches |
| row 2 | starts with l, l, from columns 2 of ball and area | lead matches |
| row 3 | starts with l, a, d, from columns 3 of ball, area, lead | lady matches |

![](../images/word-squares/1786175203165-365726304.png)

*The prefix trie instantly narrows the search to only the words that could possibly fit next*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode {
    unordered_map<char, TrieNode*> children;
    vector<string> wordsWithThisPrefix;
};

void insertWord(TrieNode* root, const string& word) {
    TrieNode* node = root;
    for (char c : word) {
        if (!node->children.count(c)) node->children[c] = new TrieNode();
        node = node->children[c];
        node->wordsWithThisPrefix.push_back(word);
    }
}

vector<string> wordsWithPrefix(TrieNode* root, const string& prefix) {
    TrieNode* node = root;
    for (char c : prefix) {
        if (!node->children.count(c)) return {};
        node = node->children[c];
    }
    return node->wordsWithThisPrefix;
}

void backtrack(int row, int n, vector<string>& square, TrieNode* root,
               vector<vector<string>>& results) {
    if (row == n) {
        results.push_back(square);
        return;
    }
    string prefix;
    for (int r = 0; r < row; r++) prefix += square[r][row];   // required prefix from the column so far
    for (auto& candidate : wordsWithPrefix(root, prefix)) {
        square.push_back(candidate);
        backtrack(row + 1, n, square, root, results);
        square.pop_back();
    }
}

vector<vector<string>> wordSquares(vector<string>& words) {
    TrieNode* root = new TrieNode();
    for (auto& w : words) insertWord(root, w);
    vector<vector<string>> results;
    vector<string> square;
    backtrack(0, (int)words[0].size(), square, root, results);
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    class TrieNode {
        Map<Character, TrieNode> children = new HashMap<>();
        List<String> wordsWithThisPrefix = new ArrayList<>();
    }

    void insertWord(TrieNode root, String word) {
        TrieNode node = root;
        for (char c : word.toCharArray()) {
            node = node.children.computeIfAbsent(c, k -> new TrieNode());
            node.wordsWithThisPrefix.add(word);
        }
    }

    List<String> wordsWithPrefix(TrieNode root, String prefix) {
        TrieNode node = root;
        for (char c : prefix.toCharArray()) {
            if (!node.children.containsKey(c)) return new ArrayList<>();
            node = node.children.get(c);
        }
        return node.wordsWithThisPrefix;
    }

    void backtrack(int row, int n, List<String> square, TrieNode root, List<List<String>> results) {
        if (row == n) {
            results.add(new ArrayList<>(square));
            return;
        }
        StringBuilder prefix = new StringBuilder();
        for (int r = 0; r < row; r++) prefix.append(square.get(r).charAt(row));   // required prefix from the column so far
        for (String candidate : wordsWithPrefix(root, prefix.toString())) {
            square.add(candidate);
            backtrack(row + 1, n, square, root, results);
            square.remove(square.size() - 1);
        }
    }

    List<List<String>> wordSquares(String[] words) {
        TrieNode root = new TrieNode();
        for (String w : words) insertWord(root, w);
        List<List<String>> results = new ArrayList<>();
        backtrack(0, words[0].length(), new ArrayList<>(), root, results);
        return results;
    }
}
```

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.words_with_this_prefix = []


def insert_word(root, word):
    node = root
    for ch in word:
        node = node.children.setdefault(ch, TrieNode())
        node.words_with_this_prefix.append(word)


def words_with_prefix(root, prefix):
    node = root
    for ch in prefix:
        if ch not in node.children:
            return []
        node = node.children[ch]
    return node.words_with_this_prefix


def word_squares(words):
    root = TrieNode()
    for w in words:
        insert_word(root, w)
    n = len(words[0])
    results = []
    square = []

    def backtrack(row):
        if row == n:
            results.append(square[:])
            return
        prefix = "".join(square[r][row] for r in range(row))   # required prefix from the column so far
        for candidate in words_with_prefix(root, prefix):
            square.append(candidate)
            backtrack(row + 1)
            square.pop()

    backtrack(0)
    return results
```

### Why This Works

At every step, the required prefix for the next row is computed directly from the letters already placed in that column position by earlier rows, since the row equals column property demands exact agreement there. Looking this prefix up in the trie guarantees that only words which could possibly keep the square valid so far are ever tried, so no time is wasted exploring a doomed arrangement.

> **Note**
> 
> **Time:** much faster in practice than the brute force, since invalid branches are pruned immediately at each row, though the worst case remains exponential for pathological inputs.  
> **Space:** O of total characters across all words, for the trie, plus O(n) for the current square being built.

---

## 10. Complexity Comparison

![](../images/word-squares/1786175203965-655173292.png)

*Prefix lookups prune away every combination that could never form a valid square*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every arrangement directly | O of w to the power n, times n squared | O(n squared) per square | Correct but explodes quickly even for small inputs. |
| Backtracking with a prefix trie | Much faster in practice through early pruning | O of total characters, for the trie | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of combining backtracking with a trie, using an auxiliary data structure specifically to make each step of the search efficient.

### Common Mistakes

- Computing the required prefix from the wrong column, mixing up rows and columns when reading already placed letters.
- Forgetting to store, at each trie node, the list of full words that pass through it, which is what makes prefix lookups fast.
- Not handling the case where no word matches a required prefix at all, which should simply stop that branch of the search, not cause an error.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Word length of 1 | Every single word trivially forms its own valid one by one square. |
| No valid square can be formed at all | The answer is an empty list. |
| Words list containing only words that share no useful prefixes | The search prunes almost immediately at the first row. |

### Interview Tips

Explain the prefix insight clearly and early, since this is the entire reason a trie is useful here, then describe the backtracking structure built on top of it.

> **Note**
> 
> If the interviewer asks **"why not just filter words by prefix using a simple loop instead of a trie"**, think: a trie makes prefix lookups fast and reusable across the whole search, while a loop over all words would repeat a linear scan at every single step of the backtracking.

### Interview Follow-up Questions

- How would you modify this to find just one valid word square instead of every possible one?
- How would this change if words could have different lengths?
- Can you build the trie more memory efficiently for extremely large word lists?

### Pattern Connections

- Implement Trie (Prefix Tree), the foundational data structure this problem's efficient solution depends on.
- Word Search II, which also combines backtracking with a trie to prune impossible paths early.

> **Note**
> 
> Brute force: exponential time, checking every arrangement directly. Optimized: still exponential worst case, but with far fewer branches explored in practice due to prefix pruning.

---

## 12. Final Summary

- **Pattern:** backtracking guided by a prefix trie, using already placed letters to compute an exact required prefix at each step.
- **Core Idea:** the column letters placed so far determine exactly which prefix the next row must start with, and a trie answers that lookup quickly.
- **Time:** exponential in the worst case for both, though the trie based pruning drastically reduces real world work.
- **Space:** O(n squared) per square for the brute force, O of total characters for the trie in the optimized version.
- **Most Important Observation:** the row equals column property means every new row's required prefix is already fully determined before it is chosen.
- **Interview Difficulty:** hard, combining backtracking with a purpose built trie is the key technique being tested.
- **One line memory trick:** the columns filled so far already dictate the next row's exact starting letters, look them up with a trie.

---

# Practice in the code editor

## Problem

Given an array of unique strings words, return all the word squares you can build from words. The same word from words can be used multiple times.

A sequence of strings forms a valid word square if the kth row and column read the same string, where 0 <= k < max(numRows, numColumns).

- For example, the word sequence ["ball","area","lead","lady"] forms a word square because each word reads the same both horizontally and vertically.

All words have the same length L, so a word square is a sequence of exactly L words in which the j-th letter of the i-th word equals the i-th letter of the j-th word for every i and j. A word of length 1 forms a word square on its own.

LeetCode accepts the squares in any order. This page asks for one fixed order: write each square as its words separated by single spaces, and print these lines sorted in lexicographic order.

Input format: the first line contains the integer n, the number of words. The second line contains the n words separated by single spaces.

Output format: print each word square on its own line as its words separated by single spaces, with the lines in lexicographic order.

## Examples

**Example 1**

```
Input:  words = ["area","lead","wall","lady","ball"]
Output: [["ball","area","lead","lady"],["wall","area","lead","lady"]]
```

The output consists of two word squares. In both, the k-th row and the k-th column read the same word: for example the first column of ball area lead lady reads b, a, l, l = ball. The line starting with ball comes before the line starting with wall.
**Example 2**

```
Input:  words = ["abat","baba","atan","atal"]
Output: [["baba","abat","baba","atal"],["baba","abat","baba","atan"]]
```

The output consists of two word squares that differ only in the last word. The word baba is used twice in each square, which is allowed. atal comes before atan, so that square is printed first.
**Example 3**

```
Input:  words = ["ab","ba","aa"]
Output: [["aa","aa"],["aa","ab"],["ab","ba"],["ba","aa"],["ba","ab"]]
```

With words of length 2, a square is two words where the second letter of the first word equals the first letter of the second word. The pairs that work are aa aa, aa ab, ab ba, ba aa and ba ab, printed in lexicographic order.

## Constraints

- `1 <= words.length <= 1000`
- `1 <= words[i].length <= 4`
- `All words[i] have the same length`
- `words[i] consists of only lowercase English letters`
- `All words[i] are unique`

## Hints

<details><summary>Hint 1</summary>

After placing k rows, the next row must start with the k-th letters of those rows.

</details>

<details><summary>Hint 2</summary>

Precompute a map from every prefix to the words that start with it.

</details>

<details><summary>Hint 3</summary>

Backtrack row by row using that prefix map.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
area lead wall lady ball
```

Expected output:

```
ball area lead lady
wall area lead lady
```

