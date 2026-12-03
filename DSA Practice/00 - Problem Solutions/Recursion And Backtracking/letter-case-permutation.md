# Letter Case Permutation

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Recursion, Backtracking, String · Category: Recursion And Backtracking

> Generate every case permutation of a string's letters, using backtracking over a shared mutable character buffer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/letter-case-permutation  
Code editor: https://algorithmxlr8.io/solve-dsa/letter-case-permutation

## 1. Problem Statement

Given a string s, return all strings obtained by independently transforming every letter to either lowercase or uppercase; digits are left unchanged. Since multiple valid orderings exist, this document uses one specific deterministic backtracking order and shows its exact output.

![](../images/letter-case-permutation/1785180745831-878715164.png)

*Each letter branches into two choices; each digit has only one, forming a decision tree whose leaves are the full output set.*

| Field | Details |
|---|---|
| Input | s (letters and digits) |
| Output | Every possible case-permutation string, any order accepted by the original problem |
| Digits | Unaffected, always pass through unchanged |

---

## 2. Pattern Detection

Generating every combination of independent binary choices (here, each letter's case) is the classic backtracking template: at each position, branch into every available choice, recurse, and undo the choice before trying the next one. A position with only one choice (a digit) simply has no branching at all.

> 💡 **Connection**
> 
> This is one of the simplest forms of the backtracking template, useful as a foundation before tackling problems with pruning or more complex branching rules.

---

## 3. Understand the Problem

Picture a row of light switches, one per letter position (digits have no switch, they are fixed). Trying every possible combination of switch positions (on/off, meaning uppercase/lowercase) produces every valid output string. This is a direct decision tree: each switch doubles the number of possible outcomes.

![](../images/letter-case-permutation/1785180747910-590899185.png)

*Only letter positions have a switch to toggle; digit positions are fixed.*

- Walk the string one character at a time.
- If the character is a letter, try both lowercase and uppercase, recursing after each choice.
- If the character is a digit, there is only one choice, so simply continue to the next position.

---

## 4. Understand with Examples

s = "a1b2". Position 0 ('a') is a letter, position 1 ('1') is a digit, position 2 ('b') is a letter, position 3 ('2') is a digit.

| Position 0 choice | Position 2 choice | Resulting string |
|---|---|---|
| a (lowercase) | b (lowercase) | a1b2 |
| a (lowercase) | B (uppercase) | a1B2 |
| A (uppercase) | b (lowercase) | A1b2 |
| A (uppercase) | B (uppercase) | A1B2 |

> **Answer**
> 
> Since there are 2 letters, each with 2 case choices, there are 2*2 = 4 total outputs: ["a1b2", "a1B2", "A1b2", "A1B2"], matching a valid expected output set for this input.

---

## 5. How Should We Think?

An iterative approach builds up the full result set level by level: starting with just the empty string, each character either doubles every existing partial result (for a letter, appending both cases) or extends each one unchanged (for a digit). This is correct and simple but keeps every intermediate partial result in memory as full string copies at every step.

A recursive backtracking approach instead builds ONE mutable character array, trying each choice at each position by directly modifying that single array before recursing, and reports a complete string only when every position has been decided, avoiding repeated string copying at every level.

---

## 6. Brute Force Solution

Iteratively build the full result set, doubling it at every letter position (extending with both cases) and simply extending unchanged at every digit position.

**python**

```python
def letter_case_permutation(s):
    results = [""]

    for c in s:
        if c.isalpha():
            next_results = []
            for r in results:
                next_results.append(r + c.lower())
                next_results.append(r + c.upper())
            results = next_results
        else:
            results = [r + c for r in results]

    return results


if __name__ == "__main__":
    print(letter_case_permutation("a1b2"))
    print(letter_case_permutation("3z4"))
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> letterCasePermutation(String s) {
        List<String> results = new ArrayList<>();
        results.add("");

        for (char c : s.toCharArray()) {
            List<String> nextResults = new ArrayList<>();
            if (Character.isLetter(c)) {
                for (String r : results) {
                    nextResults.add(r + Character.toLowerCase(c));
                    nextResults.add(r + Character.toUpperCase(c));
                }
            } else {
                for (String r : results) {
                    nextResults.add(r + c);
                }
            }
            results = nextResults;
        }
        return results;
    }

    public static void main(String[] args) {
        System.out.println(letterCasePermutation("a1b2"));
        System.out.println(letterCasePermutation("3z4"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> letterCasePermutation(string s) {
    vector<string> results = {""};

    for (char c : s) {
        vector<string> nextResults;
        if (isalpha(c)) {
            for (auto& r : results) {
                nextResults.push_back(r + (char)tolower(c));
                nextResults.push_back(r + (char)toupper(c));
            }
        } else {
            for (auto& r : results) {
                nextResults.push_back(r + c);
            }
        }
        results = nextResults;
    }
    return results;
}

int main() {
    for (auto& s : letterCasePermutation("a1b2")) cout << s << " ";
    cout << endl;
    for (auto& s : letterCasePermutation("3z4")) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * 2^L) | n is the string length, L the number of letters, 2^L total outputs each built character by character |
| Space | O(n * 2^L) | Every intermediate result list, growing at each letter position |

> **Note**
> 
> This is asymptotically similar to the backtracking version; the main difference is intermediate memory usage from rebuilding full string copies at every level rather than mutating one shared buffer.

---

## 8. Optimize the Solution

Use a single mutable character array shared across the recursion. At each position, if it is a letter, set it to lowercase and recurse, then set it to uppercase and recurse; if it is a digit, just recurse unchanged. When the array is fully decided (index reaches the string length), record a copy of it as one complete output.

- Convert the string to a mutable character array once.
- Recurse position by position: branch on letters, pass through digits.
- At the base case (end of the array), record the current array contents as one output string.

---

## 9. Optimized Solution

**python**

```python
def letter_case_permutation(s):
    result = []
    chars = list(s)

    def backtrack(index):
        if index == len(chars):
            result.append("".join(chars))
            return
        if chars[index].isalpha():
            chars[index] = chars[index].lower()
            backtrack(index + 1)
            chars[index] = chars[index].upper()
            backtrack(index + 1)
        else:
            backtrack(index + 1)

    backtrack(0)
    return result


if __name__ == "__main__":
    print(letter_case_permutation("a1b2"))
    print(letter_case_permutation("3z4"))
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> result;
    static char[] chars;

    static void backtrack(int index) {
        if (index == chars.length) {
            result.add(new String(chars));
            return;
        }
        if (Character.isLetter(chars[index])) {
            chars[index] = Character.toLowerCase(chars[index]);
            backtrack(index + 1);
            chars[index] = Character.toUpperCase(chars[index]);
            backtrack(index + 1);
        } else {
            backtrack(index + 1);
        }
    }

    static List<String> letterCasePermutation(String s) {
        result = new ArrayList<>();
        chars = s.toCharArray();
        backtrack(0);
        return result;
    }

    public static void main(String[] args) {
        System.out.println(letterCasePermutation("a1b2"));
        System.out.println(letterCasePermutation("3z4"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> result;
string chars;

void backtrack(int index) {
    if (index == (int)chars.size()) {
        result.push_back(chars);
        return;
    }
    if (isalpha(chars[index])) {
        chars[index] = tolower(chars[index]);
        backtrack(index + 1);
        chars[index] = toupper(chars[index]);
        backtrack(index + 1);
    } else {
        backtrack(index + 1);
    }
}

vector<string> letterCasePermutation(string s) {
    result.clear();
    chars = s;
    backtrack(0);
    return result;
}

int main() {
    for (auto& s : letterCasePermutation("a1b2")) cout << s << " ";
    cout << endl;
    for (auto& s : letterCasePermutation("3z4")) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space (excluding output) |
|---|---|---|
| Brute Force, iterative list doubling | O(n * 2^L) | O(n * 2^L) |
| Optimized, backtracking with one shared buffer | O(n * 2^L) | O(n) for the buffer and recursion depth |

---

## 11. Key Takeaways

- Generating all combinations of independent binary choices is the simplest form of the backtracking template: branch, recurse, and (implicitly, since arrays are mutable) undo by simply overwriting on the next branch.
- Positions with only one possible value (digits here) need no branching at all, simply passing through the recursion.
- Using one shared mutable buffer instead of rebuilding full string copies at every level keeps extra space proportional to the string length, not the output size.

---

## 12. Final Summary

Letter Case Permutation is solved with straightforward backtracking over a shared mutable character array: letters branch into lowercase and uppercase choices, digits pass through unchanged, and a complete string is recorded once every position has been decided, generating all 2^L possible case combinations.

---

# Practice in the code editor

## Problem

Given a string s, you can transform every letter individually to be lowercase or uppercase to create another string. Digits stay as they are.

Return a list of all possible strings we could create. If s contains L letters, there are exactly 2^L such strings, and they are all different.

This judge compares your output line by line, so the strings must be printed in one fixed order: the order produced by a backtracking search that walks over s from left to right, keeps every digit unchanged, and at every letter first tries the lowercase form and then the uppercase form. In other words, the strings are listed as if the leftmost letter is the most significant choice, with lowercase before uppercase at each letter. The first string printed is s with all letters in lowercase, and the last is s with all letters in uppercase.

Input format: One line containing the string s.

Output format: Print every possible string on its own line, in the order described above.

## Examples

**Example 1**

```
Input:  s = "a1b2"
Output: ["a1b2","a1B2","A1b2","A1B2"]
```

The letters are 'a' and 'b'. With 'a' lowercase we get a1b2 and a1B2, then with 'A' uppercase we get A1b2 and A1B2. The digits 1 and 2 never change.
**Example 2**

```
Input:  s = "3z4"
Output: ["3z4","3Z4"]
```

The only letter is 'z'. Lowercase first gives 3z4, then uppercase gives 3Z4.

## Constraints

- `1 <= s.length <= 12`
- `s consists of lowercase English letters, uppercase English letters, and digits`

## Hints

<details><summary>Hint 1</summary>

Walk the string position by position using a shared mutable character buffer.

</details>

<details><summary>Hint 2</summary>

At a letter position, try lowercase first, recurse, then try uppercase, recurse.

</details>

<details><summary>Hint 3</summary>

At a digit position, there is only one choice, so simply recurse to the next position unchanged.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Backtrack over a shared mutable buffer: for each letter
    // position, try lowercase then uppercase, recursing after each;
    // for a digit, just recurse unchanged. Record a complete string
    // once every position is decided. Print each result on its own
    // line, in the order generated by this exact algorithm.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();

        // Write your solution here.
        // Backtrack over a shared mutable buffer: for each letter
        // position, try lowercase then uppercase, recursing after each;
        // for a digit, just recurse unchanged. Record a complete string
        // once every position is decided. Print each result on its own
        // line, in the order generated by this exact algorithm.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Backtrack over a shared mutable buffer: for each letter
    # position, try lowercase then uppercase, recursing after each;
    # for a digit, just recurse unchanged. Record a complete string
    # once every position is decided. Print each result on its own
    # line, in the order generated by this exact algorithm.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Backtrack over a shared mutable buffer: for each letter
// position, try lowercase then uppercase, recursing after each;
// for a digit, just recurse unchanged. Record a complete string
// once every position is decided. Print each result on its own
// line, in the order generated by this exact algorithm.

```

## Sample test cases

**Test 1**

Input:

```
a1b2
```

Expected output:

```
a1b2
a1B2
A1b2
A1B2
```
**Test 2**

Input:

```
3z4
```

Expected output:

```
3z4
3Z4
```

