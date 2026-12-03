# Simplify Path

Difficulty: **Advanced** · Level 3 · 7 min read · Tags: stacks · Category: Stacks

> A direct, already-optimal stack-based simulation: split the path into tokens, then skip, pop, or push based on each token's exact value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/simplify-path  
Code editor: https://algorithmxlr8.io/solve-dsa/simplify-path

## 1. Problem Statement

Given an absolute Unix-style file path, convert it to its SIMPLIFIED canonical form. Rules: multiple consecutive slashes are treated as one; a single period "." refers to the current directory (and is ignored); a double period ".." refers to the parent directory (going up one level, but never above the root); the canonical path must start with a single slash, and directories are separated by exactly one slash, with no trailing slash (except the root itself, "/").

![](../images/simplify-path/1785053549699-379511165.png)

*A stack of directory names directly models the canonical path: ".." pops (goes up), "." and empty segments are ignored, real names push*

| Aspect | Detail |
|---|---|
| Input | A string path representing an absolute Unix-style file path |
| Output | The simplified canonical path string |
| Goal | Correctly resolve ".", "..", and repeated slashes in a single pass |
| Constraints | 1 <= path.length <= 3000; path is a valid absolute Unix path, consisting of letters, digits, '.', '/', or '_' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| ".." must remove the MOST RECENTLY entered directory | A stack naturally models this: pop is exactly "go back up one level" |
| "." and empty/repeated slash segments carry no meaning | These can simply be filtered out entirely while splitting the path into tokens |

---

## 3. Understand the Problem

Splitting the path on "/" produces a sequence of tokens, most of which are genuine directory names to descend into; ".." tokens should instead remove the most recently entered directory (never going above the root), and "." tokens (along with any empty tokens from repeated or trailing slashes) contribute nothing at all.

> **Analogy: Following Written Directions Through a Building, Including "Go Back" Instructions**
> 
> Imagine following a written list of directions through a building: most instructions say "enter room X" (walk deeper), some say "stay where you are" (do nothing), and some say "go back to the room you were just in" (retrace one step). A stack of "rooms visited so far" directly tracks the current position: entering a room pushes it, going back pops the most recent one, and staying in place does nothing at all.

![](../images/simplify-path/1785053552295-408146864.png)

*Splitting the path on "/" produces tokens; each is classified as ignorable, a pop instruction, or a genuine directory name to push*

---

## 4. Understand with Examples

### Example: path = "/home/user/Documents/../Pictures"

| Token | Action | Stack after |
|---|---|---|
| "home" | Push | [home] |
| "user" | Push | [home,user] |
| "Documents" | Push | [home,user,Documents] |
| ".." | Pop | [home,user] |
| "Pictures" | Push | [home,user,Pictures] |

> **Answer**
> 
> "/" + "home/user/Pictures" = "/home/user/Pictures", matching the expected result

### Example: path = "/../"

| Token | Action | Stack after |
|---|---|---|
| ".." | Stack is already empty: nothing to pop (cannot go above the root) | [] |

> **Answer**
> 
> "/" + "" = "/", the root itself

---

## 5. How Should We Think?

Before manually tracking string manipulation for merging slashes and resolving "..", notice that splitting the path into tokens and processing each one against a stack directly and cleanly handles every rule at once.

> 💡 **Building the Intuition**
> 
> Observation 1: Splitting the path string on "/" directly handles the "multiple consecutive slashes" rule for free, since consecutive slashes produce EMPTY tokens between them, which can simply be filtered out.  
>   
> Observation 2: A "." token means "stay in the current directory," contributing nothing to the canonical path, so it too can simply be skipped.  
>   
> Observation 3: A ".." token means "go up one level," which is exactly a stack pop, with the natural safeguard of doing nothing if the stack is already empty (already at the root, cannot go higher).  
>   
> Observation 4: Any other (non-empty, non-"." , non-"..") token is a genuine directory or file name, simply pushed onto the stack.  
>   
> Observation 5: After processing every token, the final canonical path is reconstructed by joining the stack's contents with "/", prefixed by a single leading "/".

This is a direct stack-based simulation: split the path into tokens, and let each token's type (empty/".", "..", or a real name) determine whether it is ignored, triggers a pop, or is pushed.

---

## 6. Brute Force Solution

Split the path on "/" into tokens, then walk through them, classifying and handling each one directly against a growing result list.

### Step by step algorithm

- Split the path string on "/" to get a list of tokens (some of which may be empty, due to consecutive or trailing slashes).
- For each token: skip if empty or ".", pop the result list if "..", otherwise append the token to the result list.
- Join the result list with "/", prefixed by a leading "/", to form the canonical path.

**python**

```python
def simplify_path(path):
    parts = path.split('/')
    result = []
    for part in parts:
        if part == '' or part == '.':
            continue                                                       # empty segments (from // or trailing /) and '.' add nothing
        elif part == '..':
            if result:
                result.pop()                                               # go up one directory, if not already at the root
        else:
            result.append(part)                                            # a genuine directory/file name: keep it
    return '/' + '/'.join(result)


if __name__ == "__main__":
    print(simplify_path("/home/user/Documents/../Pictures"))
```

**java**

```java
import java.util.*;

public class Main {
    String simplifyPath(String path) {
        String[] parts = path.split("/");
        Deque<String> result = new ArrayDeque<>();
        for (String part : parts) {
            if (part.isEmpty() || part.equals(".")) {
                continue;                                                            // empty segments (from // or trailing /) and '.' add nothing
            } else if (part.equals("..")) {
                if (!result.isEmpty()) result.pollLast();                              // go up one directory, if not already at the root
            } else {
                result.addLast(part);                                                 // a genuine directory/file name: keep it
            }
        }
        return "/" + String.join("/", result);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.simplifyPath("/home/user/Documents/../Pictures"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string simplifyPath(string path) {
    stringstream ss(path);
    string part;
    vector<string> result;
    while (getline(ss, part, '/')) {
        if (part.empty() || part == ".") {
            continue;                                                                // empty segments (from // or trailing /) and '.' add nothing
        } else if (part == "..") {
            if (!result.empty()) result.pop_back();                                    // go up one directory, if not already at the root
        } else {
            result.push_back(part);                                                    // a genuine directory/file name: keep it
        }
    }
    string out = "/";
    for (int i = 0; i < (int)result.size(); i++) {
        out += result[i];
        if (i + 1 < (int)result.size()) out += "/";
    }
    return out;
}

int main() {
    cout << simplifyPath("/home/user/Documents/../Pictures") << endl;
    return 0;
}
```

### Why the code is written this way

- Splitting on "/" directly leverages the language's built-in string splitting, automatically producing empty tokens between consecutive slashes, which are then simply filtered.
- A stack-like list naturally supports both appending (descending) and removing-the-last-element (going up) operations needed here.

---

## 7. Analyze the Brute Force

Correctly resolves every path-simplification rule, since each token is classified and handled exactly according to the problem's specification.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over the tokens (splitting itself is also O(n)).  
> **Space:** O(n), for the token list and the result stack.

This IS already the natural and optimal approach for this problem; there is no meaningfully "slower" naive alternative worth comparing against, since a stack-based single pass directly and efficiently matches the problem's structure.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the direct stack-based token-processing approach already achieves O(n) time and correctly handles every rule, "optimizing" here means ensuring the implementation is clean and correctly handles every edge case: repeated slashes, trailing slashes, "." segments, and ".." at (or above) the root.

Split the path on "/". For each token: if empty or ".", skip it; if "..", pop the stack if it is non-empty; otherwise, push the token. Join the final stack with "/", prefixed by a leading "/".

---

## 9. Optimized Solution

Process each token from splitting the path against a stack, letting the token's type determine whether it is skipped, pops, or pushes.

### Dry run for path = "/.../a/../b/c/../d/./"

| Token | Action | Stack after |
|---|---|---|
| "..." | A genuine (unusual, but valid) directory name: push | [...] |
| "a" | Push | [..., a] |
| ".." | Pop | [...] |
| "b" | Push | [..., b] |
| "c" | Push | [..., b, c] |
| ".." | Pop | [..., b] |
| "d" | Push | [..., b, d] |
| "." | Skip (stay in place) | [..., b, d] |
| "" (from the trailing slash) | Skip (empty) | [..., b, d] |

> **Final answer**
> 
> "/" + "".../b/d" = "/.../b/d", matching the expected result: "..." is treated as an ordinary directory name here, not a special token.

**python**

```python
def simplify_path(path):
    stack = []                                                              # the stack IS the current canonical directory chain
    for token in path.split('/'):
        if token == '' or token == '.':
            continue                                                       # skip empty segments and "stay in place" markers
        elif token == '..':
            if stack:
                stack.pop()                                                # go up one level, if not already at the root
        else:
            stack.append(token)                                            # descend into this named directory
    return '/' + '/'.join(stack)


if __name__ == "__main__":
    print(simplify_path("/.../a/../b/c/../d/./"))
```

**java**

```java
import java.util.*;

public class Main {
    String simplifyPath(String path) {
        Deque<String> stack = new ArrayDeque<>();                                     // the stack IS the current canonical directory chain
        for (String token : path.split("/")) {
            if (token.isEmpty() || token.equals(".")) {
                continue;                                                                // skip empty segments and "stay in place" markers
            } else if (token.equals("..")) {
                if (!stack.isEmpty()) stack.pollLast();                                    // go up one level, if not already at the root
            } else {
                stack.addLast(token);                                                      // descend into this named directory
            }
        }
        return "/" + String.join("/", stack);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.simplifyPath("/.../a/../b/c/../d/./"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string simplifyPath(string path) {
    vector<string> stack;                                                                // the stack IS the current canonical directory chain
    stringstream ss(path);
    string token;
    while (getline(ss, token, '/')) {
        if (token.empty() || token == ".") {
            continue;                                                                       // skip empty segments and "stay in place" markers
        } else if (token == "..") {
            if (!stack.empty()) stack.pop_back();                                              // go up one level, if not already at the root
        } else {
            stack.push_back(token);                                                            // descend into this named directory
        }
    }
    string result = "/";
    for (int i = 0; i < (int)stack.size(); i++) {
        result += stack[i];
        if (i + 1 < (int)stack.size()) result += "/";
    }
    return result;
}

int main() {
    cout << simplifyPath("/.../a/../b/c/../d/./") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

Only the EXACT strings "." and ".." carry special meaning; any other token (including unusual-looking ones like "..." with three dots) is treated as a genuine, ordinary directory or file name, correctly pushed onto the stack. Splitting on "/" and filtering empty tokens elegantly absorbs both repeated internal slashes and any trailing slash, without needing separate special-case handling for either.

| Case | What happens |
|---|---|
| A token is empty (from // or a trailing /) | Skipped entirely, contributing nothing |
| A token is exactly "." | Skipped (stay in the current directory) |
| A token is exactly ".." | Pops the stack (go up one level), or does nothing if already at the root |
| Any other token | Pushed as a genuine directory/file name |

### Code walkthrough

- The equality checks (token === "." or token === "..") must be EXACT string matches, correctly distinguishing them from superficially similar but different names like "..." or ".hidden".
- The final join with "/" and a leading "/" correctly reconstructs the canonical path format, including the special case of an empty stack producing just "/" (the root).
- No trailing slash is ever added, since the join operation only places "/" BETWEEN elements, never after the last one.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Direct stack-based token processing (already optimal) | O(n) | O(n) | Correctly and efficiently matches the problem's inherent structure |

---

## 11. Key Takeaways

Simplifying a file system path is a direct stack simulation: splitting on the path separator naturally produces the tokens to process, and a stack elegantly models "descend" (push) versus "go back up" (pop) navigation, with "." and empty tokens simply filtered out.

### Common mistakes

- Using a substring or "contains" check for "." or ".." instead of an EXACT equality check, incorrectly treating names like "..." or ".config" as special tokens.
- Forgetting the safeguard against popping an already-empty stack, which would error out (or need special handling) for a ".." at the root.
- Adding a trailing slash to the final result, which the canonical format explicitly disallows (except for the root path itself).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Path is just "/" | The result is "/" (an empty stack, joined, still needs the leading slash) |
| Excessive ".." at or above the root (e.g., "/../../..") | Each one safely does nothing once the stack is already empty |
| Multiple consecutive slashes anywhere (e.g., "//home///user//") | All collapse naturally, since splitting produces empty tokens that are simply filtered |

### Interview tips

- Explicitly stating "only the EXACT tokens '.' and '..' are special; everything else, however unusual it looks, is a real name" heads off a common misunderstanding about names like "..." early.

> **If The Interviewer Says This, Think This**
> 
> "Simplify/canonicalize a file system path" points directly to a stack-based token simulation: split on the separator, then push/pop/skip based on each token's exact value.

### Interview Follow-up Questions

- How would you handle a RELATIVE path (not starting with "/") instead? The same token-processing logic applies, but the final joined result would not be prefixed with a leading "/", and ".." at the very start would need to be preserved literally (since there is no absolute root to safely discard it against).
- How would you extend this to Windows-style paths (using "\\" as the separator, and drive letters)? The core stack logic remains the same; only the splitting/joining separator and a small amount of drive-letter-specific handling would need to change.
- What is the maximum possible stack size, and when does it occur? Proportional to the number of genuine directory names in the path, occurring when there are no ".." tokens to reduce it.

### Pattern Connections

- A direct stack-based simulation, conceptually related to Crawler Log Folder elsewhere in this category, though that problem only ever needs the final DEPTH (a counter suffices), while this one needs the actual resulting PATH (requiring a true stack of names).

> **Complexity Summary**
> 
> O(n) time, O(n) space: a single stack-based pass, already optimal for this problem.

---

## 12. Final Summary

- **Pattern:** Direct stack-based path token simulation
- **Core Idea:** Split the path on "/"; skip empty and "." tokens, pop on "..", push any other token as a genuine directory name; join the final stack with "/"
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Only the EXACT tokens "." and ".." are special; anything else (however unusual, like "...") is a genuine name to push
- **Interview Difficulty:** Medium
- **One-line memory trick:** Split on "/"; skip "" and ".", pop on "..", push everything else; join with "/"

---

# Practice in the code editor

## Problem

You are given an absolute path for a Unix-style file system, which always begins with a slash '/'. Your task is to transform this absolute path into its simplified canonical path.

The rules of a Unix-style file system are as follows:
- A single period '.' represents the current directory.
- A double period '..' represents the previous/parent directory.
- Multiple consecutive slashes such as '//' and '///' are treated as a single slash '/'.
- Any sequence of periods that does not match the rules above should be treated as a valid directory or file name. For example, '...' and '....' are valid directory or file names.

The simplified canonical path should follow these rules:
- The path must start with a single slash '/'.
- Directories within the path must be separated by exactly one slash '/'.
- The path must not end with a slash '/', unless it is the root directory.
- The path must not have any single or double periods ('.' and '..') used to denote current or parent directories.

Return the simplified canonical path. Going up with '..' from the root directory stays at the root, so the result is never above '/'.

Input format: A single line containing the path.

Output format: Print the simplified canonical path.

## Examples

**Example 1**

```
Input:  path = "/home/"
Output: "/home"
```

The trailing slash is removed.
**Example 2**

```
Input:  path = "/home/user/Documents/../Pictures"
Output: "/home/user/Pictures"
```

The '..' goes up from Documents back to /home/user, and then Pictures is entered.
**Example 3**

```
Input:  path = "/../"
Output: "/"
```

Going up one level from the root directory is not possible, so the path stays at the root.

## Constraints

- `1 <= path.length <= 3000`
- `path consists of English letters, digits, period '.', slash '/' or '_'`
- `path is a valid absolute Unix path`

## Hints

<details><summary>Hint 1</summary>

Split the path on '/'; this naturally produces empty tokens for repeated or trailing slashes.

</details>

<details><summary>Hint 2</summary>

Skip empty tokens and '.'; on '..', pop a stack (if not already empty, since you can't go above the root).

</details>

<details><summary>Hint 3</summary>

Any other token is a genuine directory name: push it. Join the final stack with '/', prefixed by a leading '/'.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string path;
    cin >> path;

    // Write your solution here.
    // Convert path to its simplified canonical form: split on '/',
    // skip empty segments and '.', pop the stack on '..' (if not
    // empty), push any other token as a directory name. Print the
    // result, starting with '/'.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String path = sc.next();

        // Write your solution here.
        // Convert path to its simplified canonical form: split on '/',
        // skip empty segments and '.', pop the stack on '..' (if not
        // empty), push any other token as a directory name. Print the
        // result, starting with '/'.
    }
}

```

**python**

```python
def main():
    path = input().strip()

    # Write your solution here.
    # Convert path to its simplified canonical form: split on '/',
    # skip empty segments and '.', pop the stack on '..' (if not
    # empty), push any other token as a directory name. Print the
    # result, starting with '/'.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const path = data[0];

// Write your solution here.
// Convert path to its simplified canonical form: split on '/',
// skip empty segments and '.', pop the stack on '..' (if not
// empty), push any other token as a directory name. Print the
// result, starting with '/'.

```

## Sample test cases

**Test 1**

Input:

```
/home/
```

Expected output:

```
/home
```
**Test 2**

Input:

```
/home/user/Documents/../Pictures
```

Expected output:

```
/home/user/Pictures
```
**Test 3**

Input:

```
/../
```

Expected output:

```
/
```

