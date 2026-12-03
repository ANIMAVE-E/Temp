# String Compression

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, two-pointers · Category: Strings

> Brute force to optimized: a separate result array versus in place two pointer compression.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/string-compression  
Code editor: https://algorithmxlr8.io/solve-dsa/string-compression

## 1. Problem Statement

**Problem Summary:** Given an array of characters chars, compress it in place by replacing every run of repeated characters with the character followed by its count (a count of 1 is written as just the character alone, with no digit). Return the new length of the compressed array.

![](../images/string-compression/1784801762001-900420845.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Compress chars in place, replacing each run of repeated characters with the character plus its digit count, and return the new length. |
| Input | chars, an array of characters of size n. |
| Output | A single integer, the new compressed length; the first that many entries of chars hold the compressed result. |
| Constraints | 1 <= chars.length <= 2000, chars consists of lowercase and uppercase English letters, digits, and symbols. |
| Requirements | The compression must happen in place, using only O(1) extra space beyond the input array itself. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A read pointer that identifies each run, and a write pointer that places the compressed result directly back into the same array. |
| Difficulty | Intermediate |
| Tags | Strings, Two Pointers |
| Interview Focus | Recognizing that compression never increases length, which guarantees the write pointer can never overtake the read pointer, making in place writing safe. |

---

## 3. Understand the Problem

Given an array of characters **chars**, compress it in place by replacing every run of repeated characters with the character followed by its count (a count of 1 is written as just the character alone, with no digit). Return the new length of the compressed array.

> **Analogy: Shorthand for Counting Repeated Items**
> 
> Like writing "5 apples" instead of listing "apple apple apple apple apple" five separate times, a natural shorthand for describing a run of identical items using just the item and how many there are.

![](../images/string-compression/1784708741413-602770639.png)

*Every run of repeated characters becomes just the character followed by its count*

---

## 4. Understand with Examples

### Example: chars = ["a", "a", "b", "b", "c", "c", "c"]

| Step | Result | Why |
|---|---|---|
| Run of 2 a's, run of 2 b's, run of 3 c's | compress each run as character plus digit count | each distinct consecutive run is replaced independently |
| Answer | ["a","2","b","2","c","3"], new length 6 | three runs, each contributing a letter and a digit, gives 6 total characters |

### Example: chars = ["a"]

| Step | Result | Why |
|---|---|---|
| A single character run of length 1 needs no digit at all | stays as just "a" | a count of 1 is represented by the character alone, per the problem's own rule |
| Answer | ["a"], new length 1 | the array is already in its shortest compressed form |

### Edge case: a run of 12 identical characters

A run whose count is 12 needs two separate digit characters, "1" and "2", written one after another, since the count itself can be multiple digits, giving for example **["b", "1", "2"]** for twelve b's.

---

## 5. How Should We Think?

It helps to ask whether the compressed result genuinely needs its own separate storage, or can safely be written back into the same array it came from.

> 💡 **How Should We Think?**
> 
> Observation 1: Move Zeroes and the space compaction step of Reverse Words in a String already showed the read pointer, write pointer technique: scan forward with one pointer, and only ever write forward with a second, independent pointer.  
>   
> Observation 2: The brute force builds an entirely separate result array and copies it back afterward, which produces the correct values but defeats the point of an in place solution.  
>   
> Observation 3: The key fact that makes writing directly back into the same array safe is that compression never increases length, a run of 2 or more identical characters always produces fewer output characters than input characters consumed, and a run of exactly 1 produces exactly the same single character.  
>   
> Observation 4: Because of that guarantee, the write pointer can never overtake the read pointer, so a read pointer that identifies each run and a write pointer that places the character and its digit count directly into the same array is always safe, confirmed by tracing chars equal to ["a","a","b","b","c","c","c"] through to the correct compressed length, 6.

Recognizing that compression can never make the array longer, only shorter or the same length, is what guarantees the write pointer can never overtake the read pointer, making a fully in place solution safe.

---

## 6. Brute Force Solution

Scan through the array once, building a completely separate new array containing every character followed by its run length as digit characters, then copy that new array back over the original in a second pass.

### Step by step algorithm

- Scan the array, identifying each run of identical consecutive characters.
- For each run, append the character and its count (as separate digit characters if needed) to a new, separate array.
- Copy the new array back over the original chars array.

**python**

```python
def compress(chars):
    result = []
    i = 0
    while i < len(chars):
        ch = chars[i]
        count = 0
        while i < len(chars) and chars[i] == ch:
            count += 1
            i += 1
        result.append(ch)
        if count > 1:
            result.extend(str(count))                            # each digit of the count as its own character
    for j in range(len(result)):
        chars[j] = result[j]                                        # copy the separate result back into chars
    del chars[len(result):]
    return len(result)


if __name__ == "__main__":
    chars = ["a", "a", "b", "b", "c", "c", "c"]
    new_length = compress(chars)
    print(new_length, chars[:new_length])
```

**java**

```java
import java.util.*;

public class Main {
    int compress(char[] chars) {
        List<Character> result = new ArrayList<>();
        int i = 0;
        while (i < chars.length) {
            char ch = chars[i];
            int count = 0;
            while (i < chars.length && chars[i] == ch) {
                count++;
                i++;
            }
            result.add(ch);
            if (count > 1) {
                for (char digit : String.valueOf(count).toCharArray()) result.add(digit); // each digit separately
            }
        }
        for (int j = 0; j < result.size(); j++) chars[j] = result.get(j);   // copy the separate result back into chars
        return result.size();
    }

    public static void main(String[] args) {
        char[] chars = {'a', 'a', 'b', 'b', 'c', 'c', 'c'};
        Main solution = new Main();
        int newLength = solution.compress(chars);
        System.out.println(newLength + " " + new String(chars, 0, newLength));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int compress(vector<char>& chars) {
    vector<char> result;
    int i = 0;
    while (i < (int)chars.size()) {
        char ch = chars[i];
        int count = 0;
        while (i < (int)chars.size() && chars[i] == ch) {
            count++;
            i++;
        }
        result.push_back(ch);
        if (count > 1) {
            for (char digit : to_string(count)) result.push_back(digit);  // each digit separately
        }
    }
    for (int j = 0; j < (int)result.size(); j++) chars[j] = result[j];      // copy the separate result back
    return (int)result.size();
}

int main() {
    vector<char> chars = {'a', 'a', 'b', 'b', 'c', 'c', 'c'};
    int newLength = compress(chars);
    for (int i = 0; i < newLength; i++) cout << chars[i];
    cout << " length=" << newLength << endl;
    return 0;
}
```

### Why the code is written this way

- A separate result list is built first, keeping the logic for identifying runs and formatting counts completely independent from any concerns about safely writing back into the original array.
- A multi digit count is broken into its individual digit characters, since each digit occupies its own separate array position.
- The original array is only overwritten after the entire compressed result is already known, in a distinct final copying pass.

---

## 7. Analyze the Brute Force

Every run is correctly identified and replaced with the character plus its digit count, so the compression is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to build the result plus one pass to copy it back.  
> **Space:** O(n), for the separate result list, which the problem explicitly wants to avoid.

**Limitation:** the problem asks for the compression to happen in place, using only O(1) extra space, but building an entirely separate result array first defeats that requirement even though the final values end up correct.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it builds a full separate array purely out of caution, even though nothing about the compressed result actually requires extra storage.  
>   
> What guarantees in place writing is safe: a run of 2 or more characters always compresses to fewer characters than it consumed, and a run of 1 compresses to exactly the same single character, so the output position can never race ahead of the input position.  
>   
> What that guarantee unlocks directly: a write pointer can safely lag at or behind the read pointer at all times, writing the compressed character and its digits directly into positions the read pointer has already passed.  
>   
> The core idea: one read pointer identifies each run's character and length, one write pointer places the compressed result directly into the same array, with no separate storage needed at all.

Since the compressed output can never be longer than the original array (a run of 2 or more identical characters always shrinks when compressed, and a run of exactly 1 character stays exactly the same length), the compressed result can always be written directly back into the very same array, safely staying at or behind the original read position. Use a "read" pointer that scans through runs, and a separate "write" pointer that places the compressed character and its digit characters directly into the same array as it goes.

---

## 9. Optimized Solution

Two pointers: a read pointer identifying each run, and a write pointer placing the compressed result directly into the same array.

### Dry run for chars = ["a", "a", "b", "b", "c", "c", "c"]

| Run found | Written to array | Write pointer after |
|---|---|---|
| "a" x2 | a, 2 | 2 |
| "b" x2 | b, 2 | 4 |
| "c" x3 | c, 3 | 6 |

![](../images/string-compression/1784708743039-697849646.png)

*Optimized: a read pointer finds each run, a write pointer places the result in the same array*

**python**

```python
def compress(chars):
    write = 0
    read = 0
    n = len(chars)
    while read < n:
        ch = chars[read]
        count = 0
        while read < n and chars[read] == ch:
            count += 1
            read += 1
        chars[write] = ch                                        # write the character directly in place
        write += 1
        if count > 1:
            for digit in str(count):
                chars[write] = digit                                  # write each digit character directly in place
                write += 1
    return write


if __name__ == "__main__":
    chars = ["a", "a", "b", "b", "c", "c", "c"]
    new_length = compress(chars)
    print(new_length, chars[:new_length])
```

**java**

```java
public class Main {
    int compress(char[] chars) {
        int write = 0, read = 0;
        int n = chars.length;
        while (read < n) {
            char ch = chars[read];
            int count = 0;
            while (read < n && chars[read] == ch) {
                count++;
                read++;
            }
            chars[write++] = ch;                                        // write the character directly in place
            if (count > 1) {
                for (char digit : String.valueOf(count).toCharArray()) {
                    chars[write++] = digit;                                  // write each digit character directly in place
                }
            }
        }
        return write;
    }

    public static void main(String[] args) {
        char[] chars = {'a', 'a', 'b', 'b', 'c', 'c', 'c'};
        Main solution = new Main();
        int newLength = solution.compress(chars);
        System.out.println(newLength + " " + new String(chars, 0, newLength));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int compress(vector<char>& chars) {
    int write = 0, read = 0;
    int n = (int)chars.size();
    while (read < n) {
        char ch = chars[read];
        int count = 0;
        while (read < n && chars[read] == ch) {
            count++;
            read++;
        }
        chars[write++] = ch;                                          // write the character directly in place
        if (count > 1) {
            for (char digit : to_string(count)) {
                chars[write++] = digit;                                    // write each digit character directly in place
            }
        }
    }
    return write;
}

int main() {
    vector<char> chars = {'a', 'a', 'b', 'b', 'c', 'c', 'c'};
    int newLength = compress(chars);
    for (int i = 0; i < newLength; i++) cout << chars[i];
    cout << " length=" << newLength << endl;
    return 0;
}
```

### Why This Works

This works because the read pointer, by the time it finishes counting a run, is always at least as far ahead as the write pointer will ever need to reach for that run's compressed output, so writing the character and its digit characters directly at the write pointer's current position never overwrites data the read pointer has not already consumed.

| Case | What Happens | Result |
|---|---|---|
| A run has a count of exactly 1 | Only the character itself is written, no digit | The write pointer advances by exactly the same amount the read pointer did for this run |
| A run has a count of 2 or more | The character plus each digit of its count is written | The write pointer advances by strictly less than the read pointer did, guaranteeing it never catches up or overtakes |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass, since read never falls behind write.  
> **Space:** O(1) extra, the array is compressed directly in place.

---

## 10. Complexity Comparison

| Solution | Time | Space | Writes Back In Place | Interview Recommendation |
|---|---|---|---|---|
| Brute force (separate result array) | O(n) | O(n) | Only after building a full separate array first | Correct values, but does not meet the in place requirement. |
| Optimized (read and write pointers) | O(n) | O(1) extra | Yes, directly and safely as it scans | The expected answer, the standard in place two pointer pattern. |

---

## 11. Key Takeaways

The key correctness fact that makes the in place two pointer approach safe is that the write pointer can never overtake the read pointer, since compressing a run of length 2 or more always produces fewer characters than the run itself, and a run of exactly 1 produces the same single character.

### Common Mistakes

- Writing the count as a single character when it is 10 or greater, instead of writing each digit of the count separately.
- Forgetting to skip writing any digits at all when a run has a count of exactly 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single character array | Compresses to itself unchanged. |
| A run with a count of 10 or more | Needs multiple digit characters written one after another. |

### Interview Tips

State clearly why the in place approach is safe before writing any code: the write pointer position can never exceed the read pointer position, since compression never increases length.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra space"**, think: a read pointer for runs, a write pointer for the compressed output, directly into the same array.  
> If the interviewer says **"why is writing back into the same array safe here"**, think: compression never increases length, so the write pointer can never overtake the read pointer.  
> If the interviewer says **"what about counts of 10 or more"**, think: write each digit of the count as its own separate character.

### Interview Follow-up Questions

- Why can the write pointer never overtake the read pointer during this compression?
- How would you decompress a compressed array back into its original repeated form?
- How would this approach change if runs could wrap around the array, treating it as circular?
- How would you compress the array if counts needed to be written in a fixed width, zero padded format instead of variable length digits?
- How would you adapt this approach to compress based on runs of identical adjacent elements in a general array, not just characters?

### Pattern Connections

- Move Zeroes, whose read and write pointer compaction is the direct ancestor of the technique used here.
- Reverse Words in a String, whose final space-compaction pass uses this exact same read pointer, write pointer idea to collapse extra spaces in place.
- Any "condense or filter a sequence in place" problem, where proving the output can never be longer than the input is the key step that justifies writing directly back into the same storage.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(n) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** a read pointer that identifies each run, and a write pointer that places the compressed result directly back into the same array.
- **Core Idea:** compression never increases length, so the write pointer can never overtake the read pointer, which guarantees writing the compressed result directly back into the same array is always safe.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force's separate result array, O(1) extra for the optimized in place approach.
- **Most Important Observation:** proving the output can never outgrow the input is precisely what justifies skipping a separate result array entirely.
- **Interview Difficulty:** the two pointer idea itself is standard; correctly handling multi digit counts and count-of-1 runs is where implementation bugs tend to appear.
- **One line memory trick:** read a whole run, write its character and digit count directly back, the write pointer can never catch the read pointer.

---

# Practice in the code editor

## Problem

Given a string s, compress it using the following algorithm.

Begin with an empty result. For each group of consecutive repeating characters in s:
- If the group's length is 1, append only the character.
- Otherwise, append the character followed by the group's length.

Group lengths that are 10 or longer are written with all of their digits, so a run of twelve b characters becomes b12. Groups are formed only from characters that are next to each other: the same character appearing again later starts a new group.

This is LeetCode 443. On LeetCode the input is a character array that must be modified in place using only constant extra space, and the function returns the new length of the array. On this site you read the string and print the compressed string itself, which is exactly the content of the first new length characters of the modified array on LeetCode.

Input format: A single line containing the string s.

Output format: Print the compressed string.

## Examples

**Example 1**

```
Input:  s = "aabbccc"
Output: a2b2c3
```

The groups are aa, bb and ccc. They compress to a2, b2 and c3, giving a2b2c3.
**Example 2**

```
Input:  s = "a"
Output: a
```

The only group is a, of length 1, so it is written as the character alone.
**Example 3**

```
Input:  s = "abbbbbbbbbbbb"
Output: ab12
```

The groups are a (length 1) and twelve b characters. They compress to a and b12, giving ab12.

## Constraints

- `1 <= s.length <= 2000`
- `s[i] is a lowercase English letter, uppercase English letter, digit, or symbol`

## Hints

<details><summary>Hint 1</summary>

Scan the string once, and at each position, figure out how far the current run of identical characters extends before it changes.

</details>

<details><summary>Hint 2</summary>

Append the character itself to your result, and only append the run's length if that length is greater than 1.

</details>

<details><summary>Hint 3</summary>

Once a run has been fully processed, jump directly to the position right after it, rather than checking each character in it individually all over again.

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
    // Print s compressed using run-length encoding: each run of identical
    // characters becomes the character followed by its count (count omitted
    // when it is 1).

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
        // Print s compressed using run-length encoding: each run of identical
        // characters becomes the character followed by its count (count omitted
        // when it is 1).
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print s compressed using run-length encoding: each run of identical
    # characters becomes the character followed by its count (count omitted
    # when it is 1).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print s compressed using run-length encoding: each run of identical
// characters becomes the character followed by its count (count omitted
// when it is 1).

```

## Sample test cases

**Test 1**

Input:

```
aabbccc
```

Expected output:

```
a2b2c3
```
**Test 2**

Input:

```
a
```

Expected output:

```
a
```
**Test 3**

Input:

```
abbbbbbbbbbbb
```

Expected output:

```
ab12
```

