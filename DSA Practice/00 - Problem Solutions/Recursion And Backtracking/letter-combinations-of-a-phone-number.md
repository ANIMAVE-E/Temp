# Letter Combinations of a Phone Number

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: backtracking, string, recursion · Category: Recursion And Backtracking

> Brute force to optimized: iteratively expanding a combination list versus a direct backtracking recursion, one digit at a time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/letter-combinations-of-a-phone-number  
Code editor: https://algorithmxlr8.io/solve-dsa/letter-combinations-of-a-phone-number

## 1. Problem Statement

**Problem Summary:** Given a string digits containing digits from 2 to 9, return all possible letter combinations that the number could represent, using the standard telephone keypad mapping (2=abc, 3=def, 4=ghi, 5=jkl, 6=mno, 7=pqrs, 8=tuv, 9=wxyz). Return the combinations in any order.

![](../images/letter-combinations-of-a-phone-number/1785415641768-128970719.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | digits, a string of digits 2 through 9 |
| Output | All possible letter combinations the digits could represent |
| Goal | Generate every combination by choosing one letter per digit |
| Constraints | 0 <= digits.length <= 4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every possible combination by picking one option per position" | Backtracking: build a partial combination digit by digit, recursing and undoing |
| A fixed mapping of choices per position (each digit maps to 3 or 4 letters) | A simple recursive tree with a small, bounded branching factor |

---

## 3. Understand the Problem

For each digit in the input, there is a fixed small set of possible letters (3 or 4 depending on the digit). A valid combination picks exactly one letter for each digit position, in order. All such combinations, across every digit, need to be returned.

> **Analogy: Old Phone Text Messages**
> 
> Picture typing a text message on an old numeric keypad phone, where pressing "2" could mean "a", "b", or "c". For a given digit sequence, this problem asks for every possible word/combination of letters that pressing those digits (choosing one letter each time) could produce.

![](../images/letter-combinations-of-a-phone-number/1785415643483-302422044.png)

*Each digit branches into its possible letters, building combinations one digit at a time*

---

## 4. Understand with Examples

### Example: digits = "23"

Result: ["ad", "ae", "af", "bd", "be", "bf", "cd", "ce", "cf"]. Digit 2 maps to a,b,c and digit 3 maps to d,e,f, giving all 9 combinations.

---

## 5. How Should We Think?

Before generating anything, notice this is a "choose one option per position, try every combination" problem, the signature of backtracking: build a partial answer, recurse to the next position, and let the recursion naturally explore every branch.

> 💡 **Building the Intuition**
> 
> Observation 1: Each digit position independently offers 3 or 4 letter choices, and a full combination requires picking exactly one letter at every position.  
>   
> Observation 2: This naturally forms a recursive structure: at each digit position, try every possible letter for that digit, and for each choice, recurse into the next position with the choice appended.  
>   
> Observation 3: The base case is reaching the end of the digits string, at which point the currently built combination is complete and should be recorded.  
>   
> Observation 4: Since digits.length is at most 4, and each digit contributes at most 4 choices, the total number of combinations is at most 4^4 = 256, so a direct backtracking approach is efficient enough.

This leads to a straightforward backtracking function: at digit index i, try every letter mapped to digits[i], append it, recurse to i+1, and once i equals the length of digits, record the built-up combination.

---

## 6. Brute Force Solution

An alternative to recursion is iterative list expansion: start with an empty combination, and for each digit, expand every existing partial combination by appending each of that digit's letters.

### Step by step algorithm

- Start with a list containing just the empty string.
- For each digit, build a new list by taking every existing partial string and appending each possible letter for that digit.
- Replace the old list with the new, expanded list.
- After processing all digits, the list contains every combination.

**python**

```python
def letter_combinations(digits):
    if not digits:
        return []
    mapping = {'2':'abc','3':'def','4':'ghi','5':'jkl','6':'mno','7':'pqrs','8':'tuv','9':'wxyz'}
    combos = ['']
    for d in digits:
        new_combos = []
        for c in combos:
            for ch in mapping[d]:                 # expand every existing combo
                new_combos.append(c + ch)
        combos = new_combos
    return combos
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> letterCombinations(String digits) {
        if (digits.isEmpty()) return new ArrayList<>();
        String[] mapping = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};
        List<String> combos = new ArrayList<>();
        combos.add("");
        for (char d : digits.toCharArray()) {
            List<String> newCombos = new ArrayList<>();
            for (String c : combos) {
                for (char ch : mapping[d - '0'].toCharArray()) {   // expand every existing combo
                    newCombos.add(c + ch);
                }
            }
            combos = newCombos;
        }
        return combos;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> letterCombinations(string digits) {
    if (digits.empty()) return {};
    vector<string> mapping = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};
    vector<string> combos = {""};
    for (char d : digits) {
        vector<string> newCombos;
        for (string& c : combos) {
            for (char ch : mapping[d - '0']) {                     // expand every existing combo
                newCombos.push_back(c + ch);
            }
        }
        combos = newCombos;
    }
    return combos;
}
```

### Why the code is written this way

- Iteratively expanding the combination list avoids explicit recursion, but it builds and discards many intermediate string lists.
- This works fine given the small constraints, but is less direct than building combinations digit by digit through recursion.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(4^n times n), where n is digits.length (up to 4 letters per digit, plus O(n) string copying per combination).  
> **Space:** O(4^n times n) for storing all intermediate and final combinations.

**Limitation:** not really a limitation for this problem's tiny constraints, but recursion (backtracking) more directly matches the structure of the problem and avoids building intermediate lists at every step.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the constraints are tiny (at most 4 digits), "optimizing" here is really about choosing the most natural and direct technique, backtracking, rather than iteratively expanding lists.  
>   
> Backtracking builds one combination at a time: at each digit position, try each possible letter, append it to the current partial combination, recurse into the next position, and once all digits are used, record the combination directly, without needing to build or copy full lists at every level.  
>   
> Because a string (or a character array with a pointer) is passed down through recursion, there is no need for the expand-and-discard list pattern.

Use backtracking: at digit index i, for every letter mapped to digits[i], append it to the current combination and recurse to i+1. Once i reaches digits.length, add the completed combination to the answer.

---

## 9. Optimized Solution

### Dry run for digits = "23"

| Path | Result |
|---|---|
| digit 2 -> a, digit 3 -> d | "ad" |
| digit 2 -> a, digit 3 -> e | "ae" |
| digit 2 -> b, digit 3 -> d | "bd" |
| ... (continues for all 3x3=9 combinations) | ... |

![](../images/letter-combinations-of-a-phone-number/1785415646996-310997793.png)

*Backtrack digit by digit, trying each letter, recursing, and recording complete combinations*

**python**

```python
def letter_combinations(digits):
    if not digits:
        return []
    mapping = {'2':'abc','3':'def','4':'ghi','5':'jkl','6':'mno','7':'pqrs','8':'tuv','9':'wxyz'}
    result = []

    def backtrack(index, current):
        if index == len(digits):
            result.append(current)                      # base case: full combination built
            return
        for letter in mapping[digits[index]]:
            backtrack(index + 1, current + letter)       # try each letter, recurse

    backtrack(0, '')
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static String[] mapping = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};
    static List<String> result;

    static List<String> letterCombinations(String digits) {
        result = new ArrayList<>();
        if (digits.isEmpty()) return result;
        backtrack(digits, 0, new StringBuilder());
        return result;
    }

    static void backtrack(String digits, int index, StringBuilder current) {
        if (index == digits.length()) {
            result.add(current.toString());                  // base case: full combination built
            return;
        }
        String letters = mapping[digits.charAt(index) - '0'];
        for (char letter : letters.toCharArray()) {
            current.append(letter);
            backtrack(digits, index + 1, current);            // try each letter, recurse
            current.deleteCharAt(current.length() - 1);       // undo
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> result;
vector<string> mapping = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};

void backtrack(const string& digits, int index, string& current) {
    if (index == (int)digits.size()) {
        result.push_back(current);                            // base case: full combination built
        return;
    }
    for (char letter : mapping[digits[index] - '0']) {
        current.push_back(letter);
        backtrack(digits, index + 1, current);                // try each letter, recurse
        current.pop_back();                                    // undo
    }
}

vector<string> letterCombinations(string digits) {
    result.clear();
    if (digits.empty()) return result;
    string current;
    backtrack(digits, 0, current);
    return result;
}
```

### Why This Works

Backtracking directly mirrors the problem structure: choosing one letter for the current digit, recursing to handle the remaining digits, and undoing the choice before trying the next letter (in languages using a mutable buffer) explores every combination exactly once, in a natural depth-first order, without ever building or discarding intermediate lists.

> **Time and Space Complexity**
> 
> **Time:** O(4^n times n), where n is digits.length, generating each of up to 4^n combinations and spending O(n) to build/copy each one.  
> **Space:** O(n) for the recursion depth and current buffer, plus O(4^n times n) for the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Iterative list expansion | O(4^n times n) | O(4^n times n) | Correct and simple, but less direct than recursion. |
| Backtracking | O(4^n times n) | O(n) recursion depth (excluding output) | The standard, expected solution. |

---

## 11. Key Takeaways

Letter Combinations of a Phone Number is a foundational backtracking problem: one choice per position, from a small fixed set of options, explored via recursion with a natural base case.

### Common Mistakes

- Forgetting to return an empty list (not a list containing an empty string) when digits is empty.
- Mismapping digit "7" (4 letters: pqrs) or "9" (4 letters: wxyz), which have 4 letters instead of the usual 3.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| digits is empty | Return an empty list, not [""]. |
| digits has a single character | Return each of that digit's letters as a single-character combination. |

### Interview Tips

Stating clearly upfront "this is a backtracking problem: one choice per position, recurse, base case at the end" before writing any code demonstrates pattern recognition clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"generate every combination from a fixed set of choices per position"**, think: backtracking, one recursive call per choice, base case at the final position.

### Interview Follow-up Questions

- How would you generate the combinations lazily (as a generator/iterator) instead of building the full list upfront?
- How would you extend this to support a custom keypad mapping?

### Pattern Connections

- Permutations, Subsets, Combination Sum, all classic backtracking problems with the same "choose, recurse, undo" template.
- Generate Parentheses, another small fixed-choice backtracking problem.

> **Complexity Summary**
> 
> Both the iterative expansion and the backtracking approach run in O(4^n times n) time; backtracking uses only O(n) extra space beyond the output, making it the more natural and efficient choice.

---

## 12. Final Summary

- **Pattern:** backtracking, one choice per position from a small fixed set, recurse, base case at the end.
- **Core Idea:** at each digit, try every mapped letter, append it, recurse into the next digit, and record complete combinations once all digits are used.
- **Time:** O(4^n times n) for both approaches.
- **Space:** O(4^n times n) for the list-expansion approach, O(n) recursion depth for backtracking (excluding output).
- **Most Important Observation:** a fixed small set of choices per position is the classic signature of backtracking.
- **Interview Difficulty:** an accessible, foundational backtracking problem, often used to introduce the pattern.
- **One line memory trick:** pick a letter, recurse to the next digit, undo, repeat.

---

# Practice in the code editor

## Problem

Given a string containing digits from 2 to 9 inclusive, return all possible letter combinations that the number could represent.

A mapping of digits to letters (just like on the telephone buttons) is given below. Note that 1 does not map to any letters.
- 2: abc
- 3: def
- 4: ghi
- 5: jkl
- 6: mno
- 7: pqrs
- 8: tuv
- 9: wxyz

Each combination picks one letter for every digit, in the same order as the digits. The answer must be printed in one fixed order: the first digit's letter changes slowest and the last digit's letter changes fastest, and the letters of each digit are tried in the order shown above. This is the order a left to right backtracking search produces. If digits is empty, there are no combinations.

Input format: One line containing the string digits. The line may be empty.

Output format: Print every combination on its own line, in the order described above. If digits is empty, print nothing.

## Examples

**Example 1**

```
Input:  digits = "23"
Output: ["ad","ae","af","bd","be","bf","cd","ce","cf"]
```

2 maps to abc and 3 maps to def. For the first letter a we try d, e and f, then the same for b and for c, giving 9 combinations.
**Example 2**

```
Input:  digits = "2"
Output: ["a","b","c"]
```

The single digit 2 maps to a, b and c.

## Constraints

- `0 <= digits.length <= 4`
- `digits[i] is a digit in the range ['2', '9']`

## Hints

<details><summary>Hint 1</summary>

Use backtracking: try each letter for the current digit, recurse to the next digit.

</details>

<details><summary>Hint 2</summary>

Base case: once all digits are used, record the current combination.

</details>

<details><summary>Hint 3</summary>

An empty digits string should produce no output.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string digits;
    getline(cin, digits);

    // Write your solution here.
    // Print each combination on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String digits = sc.hasNextLine() ? sc.nextLine() : "";

        // Write your solution here.
        // Print each combination on its own line.
    }
}

```

**python**

```python
def main():
    import sys
    digits = sys.stdin.readline().rstrip('\n')

    # Write your solution here.
    # Print each combination on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const digits = (data[0] || '').trim();

// Write your solution here.
// Print each combination on its own line.

```

## Sample test cases

**Test 1**

Input:

```
23
```

Expected output:

```
ad
ae
af
bd
be
bf
cd
ce
cf
```

