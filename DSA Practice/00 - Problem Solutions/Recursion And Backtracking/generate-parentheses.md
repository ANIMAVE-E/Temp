# Generate Parentheses

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Recursion, Backtracking, String · Category: Recursion And Backtracking

> Generate all well-formed parentheses combinations for n pairs, pruning invalid branches early by tracking open and close bracket counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/generate-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/generate-parentheses

## 1. Problem Statement

Given n pairs of parentheses, generate all combinations of well-formed (validly balanced) parentheses strings of length 2n.

![](../images/generate-parentheses/1785181181653-194986530.png)

*Tracking open and close counts directly lets only valid partial strings ever be built, avoiding wasted exploration.*

| Field | Details |
|---|---|
| Input | n (number of parenthesis pairs) |
| Output | All well-formed parentheses strings of length 2n |
| Well-formed | Every prefix has at least as many '(' as ')', and the total counts are equal |

---

## 2. Pattern Detection

Generating all strings satisfying a structural validity constraint is a backtracking problem, but the key optimization is PRUNING: instead of generating every possible string of opening and closing brackets and checking validity afterward, track the counts of each bracket used so far and only make a move that COULD lead to a valid string, never exploring branches that are already doomed.

> 💡 **Connection**
> 
> Tracking open and close counts (rather than validating after the fact) is a form of constraint propagation during backtracking, pruning invalid branches as early as possible instead of generating and filtering.

---

## 3. Understand the Problem

Picture building a string one character at a time, keeping a running balance of open brackets used and close brackets used. An open bracket can always be added as long as fewer than n have been used so far. A close bracket can only be added if fewer close brackets have been used than open brackets, otherwise the string would become invalid immediately (more closes than opens at some point).

![](../images/generate-parentheses/1785181184697-121526776.png)

*A close bracket is only valid while fewer closes than opens have been used so far.*

- Track two counts: open (opening brackets used) and close (closing brackets used).
- Add '(' whenever open < n.
- Add ')' whenever close < open, since that guarantees the string never goes "negative" (more closes than opens at any prefix).

---

## 4. Understand with Examples

n = 1. Starting with open=0, close=0.

| Step | Choice made | String so far | open, close |
|---|---|---|---|
| 1 | add '(' (open 0 < 1) | ( | 1, 0 |
| 2 | add ')' (close 0 < open 1) | () | 1, 1 |
| 3 | length 2 = 2n, record | () | complete |

> **Answer**
> 
> For n=1, the only valid combination is "()", matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach generates ALL 2^(2n) possible strings of '(' and ')' (choosing each character freely) and filters out the invalid ones afterward using a balance-check pass. This is correct but wastes enormous effort generating and then discarding invalid strings.

Tracking open and close counts directly during generation prunes invalid branches the INSTANT they would become invalid, so the recursion only ever explores paths that could still lead to a valid final string, never wasting time on doomed branches.

---

## 6. Brute Force Solution

Generate every possible string of '(' and ')' of length 2n by trying both characters at every position, then filter to keep only the valid (balanced) ones.

**python**

```python
def generate_parenthesis(n):
    def is_valid(s):
        balance = 0
        for c in s:
            balance += 1 if c == '(' else -1
            if balance < 0:
                return False
        return balance == 0

    result = []

    def generate_all(current):
        if len(current) == 2 * n:
            if is_valid(current):
                result.append(current)
            return
        generate_all(current + "(")
        generate_all(current + ")")

    generate_all("")
    return result


if __name__ == "__main__":
    print(generate_parenthesis(3))
    print(generate_parenthesis(1))
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isValid(String s) {
        int balance = 0;
        for (char c : s.toCharArray()) {
            balance += c == '(' ? 1 : -1;
            if (balance < 0) return false;
        }
        return balance == 0;
    }

    static List<String> result;

    static void generateAll(StringBuilder current, int n) {
        if (current.length() == 2 * n) {
            if (isValid(current.toString())) result.add(current.toString());
            return;
        }
        current.append('(');
        generateAll(current, n);
        current.deleteCharAt(current.length() - 1);

        current.append(')');
        generateAll(current, n);
        current.deleteCharAt(current.length() - 1);
    }

    static List<String> generateParenthesis(int n) {
        result = new ArrayList<>();
        generateAll(new StringBuilder(), n);
        return result;
    }

    public static void main(String[] args) {
        System.out.println(generateParenthesis(3));
        System.out.println(generateParenthesis(1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(const string& s) {
    int balance = 0;
    for (char c : s) {
        balance += c == '(' ? 1 : -1;
        if (balance < 0) return false;
    }
    return balance == 0;
}

vector<string> result;

void generateAll(string& current, int n) {
    if ((int)current.size() == 2 * n) {
        if (isValid(current)) result.push_back(current);
        return;
    }
    current.push_back('(');
    generateAll(current, n);
    current.pop_back();

    current.push_back(')');
    generateAll(current, n);
    current.pop_back();
}

vector<string> generateParenthesis(int n) {
    result.clear();
    string current;
    generateAll(current, n);
    return result;
}

int main() {
    for (auto& s : generateParenthesis(3)) cout << s << " ";
    cout << endl;
    for (auto& s : generateParenthesis(1)) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(2^(2n) * n) | Every one of the 2^(2n) strings is generated, each validated in O(n) |
| Space | O(2^(2n) * n) | Every generated string, valid or not, briefly exists during generation |

> **Bottleneck**
> 
> The vast majority of generated strings are invalid and immediately discarded; pruning during generation avoids this waste entirely.

---

## 8. Optimize the Solution

Track open and close counts throughout the recursion. Only add '(' if open < n, and only add ')' if close < open. This guarantees every string built along the way is a valid PREFIX of a well-formed string, and every complete string of length 2n produced this way is automatically fully valid.

- Base case: once the current string reaches length 2n, it is guaranteed valid, so record it directly.
- Try '(' whenever open < n, recursing with open+1.
- Try ')' whenever close < open, recursing with close+1.

---

## 9. Optimized Solution

**python**

```python
def generate_parenthesis(n):
    result = []

    def backtrack(current, open_count, close_count):
        if len(current) == 2 * n:
            result.append(current)
            return
        if open_count < n:
            backtrack(current + "(", open_count + 1, close_count)
        if close_count < open_count:
            backtrack(current + ")", open_count, close_count + 1)

    backtrack("", 0, 0)
    return result


if __name__ == "__main__":
    print(generate_parenthesis(3))
    print(generate_parenthesis(1))
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> result;

    static void backtrack(StringBuilder current, int open, int close, int n) {
        if (current.length() == 2 * n) {
            result.add(current.toString());
            return;
        }
        if (open < n) {
            current.append('(');
            backtrack(current, open + 1, close, n);
            current.deleteCharAt(current.length() - 1);
        }
        if (close < open) {
            current.append(')');
            backtrack(current, open, close + 1, n);
            current.deleteCharAt(current.length() - 1);
        }
    }

    static List<String> generateParenthesis(int n) {
        result = new ArrayList<>();
        backtrack(new StringBuilder(), 0, 0, n);
        return result;
    }

    public static void main(String[] args) {
        System.out.println(generateParenthesis(3));
        System.out.println(generateParenthesis(1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> result;

void backtrack(string& current, int open, int close, int n) {
    if ((int)current.size() == 2 * n) {
        result.push_back(current);
        return;
    }
    if (open < n) {
        current.push_back('(');
        backtrack(current, open + 1, close, n);
        current.pop_back();
    }
    if (close < open) {
        current.push_back(')');
        backtrack(current, open, close + 1, n);
        current.pop_back();
    }
}

vector<string> generateParenthesis(int n) {
    result.clear();
    string current;
    backtrack(current, 0, 0, n);
    return result;
}

int main() {
    for (auto& s : generateParenthesis(3)) cout << s << " ";
    cout << endl;
    for (auto& s : generateParenthesis(1)) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, generate all then filter | O(2^(2n) * n) | O(2^(2n) * n) |
| Optimized, prune with open/close counts | O(4^n / sqrt(n)) | O(4^n / sqrt(n)) |

> **Note**
> 
> O(4^n / sqrt(n)) is the exact count of valid combinations (the nth Catalan number), so the optimized approach does no wasted work beyond generating the valid outputs themselves.

---

## 11. Key Takeaways

- Tracking a validity-relevant count (here, open and close brackets used) directly in the recursion prunes invalid branches immediately, instead of generating everything and filtering afterward.
- A backtracking solution that only ever builds valid partial results does no wasted work beyond the actual valid output count.
- This "track just enough state to prune early" technique is a general upgrade path from a naive generate-and-filter backtracking solution.

---

## 12. Final Summary

Generate Parentheses is solved by tracking open and close bracket counts during backtracking, adding an opening bracket whenever the budget allows and a closing bracket only when it would not exceed the opens used so far. This prunes every invalid branch immediately, generating exactly the valid combinations with no wasted exploration.

---

# Practice in the code editor

## Problem

Given n pairs of parentheses, write a function to generate all combinations of well-formed parentheses.

A string is well-formed when it has exactly n opening brackets '(' and n closing brackets ')', and every prefix contains at least as many '(' as ')', so every closing bracket matches an earlier opening bracket. The number of such strings is the nth Catalan number (5 for n = 3 and 1430 for n = 8).

LeetCode accepts the combinations in any order. On this page the output is compared line by line, so the strings must be printed in the order produced by the standard backtracking that, at every position, first tries to add '(' (if fewer than n have been used) and then tries to add ')' (if fewer ')' than '(' have been used so far). This is the same as lexicographic order with '(' before ')'.

Input format: a single integer n.

Output format: print every well-formed string on its own line, in the order described above.

## Examples

**Example 1**

```
Input:  n = 3
Output: ["((()))","(()())","(())()","()(())","()()()"]
```

There are five well-formed strings with 3 pairs. Trying '(' before ')' at every step first builds ((())), then backtracks to produce (()()), (())(), ()(()) and finally ()()().
**Example 2**

```
Input:  n = 1
Output: ["()"]
```

With one pair the only well-formed string is ().

## Constraints

- `1 <= n <= 8`

## Hints

<details><summary>Hint 1</summary>

Track how many opening and closing brackets have been placed so far in the current buffer.

</details>

<details><summary>Hint 2</summary>

Only add an opening bracket while fewer than n have been used so far.

</details>

<details><summary>Hint 3</summary>

Only add a closing bracket while fewer closing brackets than opening brackets have been used so far, so the string never goes unbalanced.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Backtrack on a shared mutable buffer, tracking how many opening
    // and closing brackets have been placed so far. Add an opening
    // bracket whenever fewer than n have been used; add a closing
    // bracket whenever fewer closes than opens have been used. Record
    // a complete string once the buffer reaches length 2n. Print each
    // result on its own line, in the order generated by this exact
    // algorithm.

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

        // Write your solution here.
        // Backtrack on a shared mutable buffer, tracking how many opening
        // and closing brackets have been placed so far. Add an opening
        // bracket whenever fewer than n have been used; add a closing
        // bracket whenever fewer closes than opens have been used. Record
        // a complete string once the buffer reaches length 2n. Print each
        // result on its own line, in the order generated by this exact
        // algorithm.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Backtrack on a shared mutable buffer, tracking how many opening
    # and closing brackets have been placed so far. Add an opening
    # bracket whenever fewer than n have been used; add a closing
    # bracket whenever fewer closes than opens have been used. Record
    # a complete string once the buffer reaches length 2n. Print each
    # result on its own line, in the order generated by this exact
    # algorithm.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Backtrack on a shared mutable buffer, tracking how many opening
// and closing brackets have been placed so far. Add an opening
// bracket whenever fewer than n have been used; add a closing
// bracket whenever fewer closes than opens have been used. Record
// a complete string once the buffer reaches length 2n. Print each
// result on its own line, in the order generated by this exact
// algorithm.

```

## Sample test cases

**Test 1**

Input:

```
3
```

Expected output:

```
((()))
(()())
(())()
()(())
()()()
```
**Test 2**

Input:

```
1
```

Expected output:

```
()
```

