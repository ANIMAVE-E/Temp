# Dictionary

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: combinatorics, math, strings · Category: CF combinatorics

> Finding the dictionary position of a two letter word directly, using a fixed size block formula instead of searching.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1674b-dictionary  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1674b-dictionary

## 1. Problem Statement

The Berland language has words of exactly two different lowercase letters, and every combination of two different letters forms a valid word. The dictionary lists these words in the usual alphabetical order, first by the first letter, then by the second letter. Given a word, we need to find its position in this dictionary.

![Every starting letter owns a fixed block of 25 words, one for each possible second letter.](../images/cf-1674b-dictionary/1786228789896-755280189.png)

*Every starting letter owns a fixed block of 25 words, one for each possible second letter.*

| Field | Detail |
|---|---|
| Problem Summary | Find the dictionary position of a two letter word, where the letters are different and the dictionary is sorted alphabetically. |
| Input | An integer t for the number of test cases, then t lines each containing one two letter word. |
| Output | For each test case, print the word's position in the dictionary. |
| Constraints | t is up to 650, and every word consists of two different lowercase Latin letters. |
| Requirements | The dictionary is ordered exactly as a normal alphabetical dictionary would be. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct positional formula using block counting. |
| Difficulty | Beginner |
| Tags | Combinatorics, Math, Strings |
| Interview Focus | Recognizing that every starting letter owns a fixed size block of words, and computing a position directly instead of searching. |

---

## 3. Understand the Problem

Since the second letter must differ from the first, there are exactly 25 valid words for every choice of first letter. This means the dictionary naturally splits into 26 blocks of 25 words each, one block per starting letter, in alphabetical order. To find a word's position, we first skip over every full block belonging to letters that come before the word's first letter, then add the word's position within its own block, based on where its second letter falls among the 25 valid choices.

> **A Simple Way to Picture This**
> 
> Picture the dictionary as 26 labeled shelves, one for each possible first letter, and each shelf holds exactly 25 books. Finding a word's position means counting how many full shelves come before its own shelf, then counting how far along its own shelf the word sits.

---

## 4. Understand with Examples

### Example: az

The word starts with a, the very first shelf, so no earlier shelves are skipped. Within this shelf, the second letter z is the last of the 25 valid letters different from a, landing at position 25, which is exactly the expected answer.

![Every word starting with a occupies positions 1 through 25, with az sitting at the very end of that block.](../images/cf-1674b-dictionary/1786228796915-450134528.png)

*Every word starting with a occupies positions 1 through 25, with az sitting at the very end of that block.*

### Example: ba

The word starts with b, the second shelf, so the entire first shelf of 25 words for a is skipped. Within the b shelf, the letters different from b are ordered a, c, d, and so on, and a comes first, landing at position 1 within this shelf, giving an overall position of 25 plus 1, which is 26.

![Skipping the full first shelf and landing on the first word of the second shelf gives position 26.](../images/cf-1674b-dictionary/1786228808496-797987429.png)

*Skipping the full first shelf and landing on the first word of the second shelf gives position 26.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every starting letter has exactly 25 valid words, since the second letter can be any of the 26 letters except the first one.  
>   
> Observation 2: The number of full blocks to skip equals the alphabetical position of the word's first letter, counting from zero.  
>   
> Observation 3: Within a block, the second letter's rank depends on whether it comes before or after the first letter alphabetically, since the first letter itself is excluded from the block's ordering.  
>   
> Observation 4: Adding the skipped block size to the within block rank gives the exact position directly, without ever needing to build or search the dictionary.

![Skipping full blocks for earlier letters, then finding the position within the word's own block, gives the answer directly.](../images/cf-1674b-dictionary/1786228822210-409939848.png)

*Skipping full blocks for earlier letters, then finding the position within the word's own block, gives the answer directly.*

This means the whole problem reduces to a small formula based only on the two letters of the given word.

---

## 6. Brute Force Solution

A more direct but slower way to think about this is to actually build the entire dictionary of all 650 valid words, sort it, and then look up each query word's position directly.

### Step by step algorithm

- Generate every combination of two different lowercase letters.
- Sort all of these combinations alphabetically, exactly as the dictionary would.
- Build a lookup from each word to its position in this sorted list.
- Answer every query by looking up its position directly in this precomputed list.

![Building the entire 650 word dictionary and searching it works, but does more work than necessary compared to a direct formula.](../images/cf-1674b-dictionary/1786228836636-751227140.png)

*Building the entire 650 word dictionary and searching it works, but does more work than necessary compared to a direct formula.*

**python**

```python
def build_dictionary():
    # actually build the full ordered list of every valid word, only
    # feasible since there are just 650 of them here
    words = []
    for c1 in "abcdefghijklmnopqrstuvwxyz":
        for c2 in "abcdefghijklmnopqrstuvwxyz":
            if c1 != c2:
                words.append(c1 + c2)
    words.sort()
    return words


def main():
    dictionary = build_dictionary()
    index_of = {w: i + 1 for i, w in enumerate(dictionary)}

    t = int(input())
    out = []
    for _ in range(t):
        s = input().strip()
        out.append(str(index_of[s]))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Building the full 650 word dictionary and looking up each query in it
// works here only because the alphabet is small, and is shown mainly
// for comparison against the direct formula.
public class Main {
    public static void main(String[] args) {
        // A real brute force would generate every valid two letter word,
        // sort them, and look up each query's position directly.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Building the full 650 word dictionary and looking up each query in it
// works here only because the alphabet is small, and is shown mainly
// for comparison against the direct formula.
int main() {
    // A real brute force would generate every valid two letter word,
    // sort them, and look up each query's position directly.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Building the full dictionary directly matches how the problem describes it, making correctness very easy to verify.
- This approach works fine here only because the alphabet size, and therefore the dictionary size, is small and fixed.
- It does more setup work than necessary, since the entire dictionary structure follows a simple, predictable pattern that a formula can capture directly.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely constructs the full ordered dictionary and looks up each word's true position within it.

> **Time and Space Complexity**
> 
> Time: O(alphabet size squared times log of that squared value), to build and sort the dictionary once, plus O(1) per query lookup afterward.  
> Space: O(alphabet size squared), to store the entire dictionary and its lookup table.

This works fine given the small, fixed alphabet size here, but it builds an entire structure that a direct formula can bypass completely.

---

## 8. Optimize the Solution

Instead of building the dictionary, we compute the word's position directly using the block structure, skipping full blocks for earlier letters and finding the exact rank within the word's own block.

- Compute the alphabetical position of the first letter, counting from zero, and multiply it by 25 to skip every full block before it.
- Compare the second letter to the first letter to determine its rank within the current block.
- If the second letter comes before the first alphabetically, its rank is its own alphabetical position plus one.
- If the second letter comes after the first alphabetically, its rank is simply its own alphabetical position, since the excluded first letter never appears before it in the block.

---

## 9. Optimized Solution

### Dry run for ba

The first letter b has alphabetical position 1, so we skip 1 times 25, which is 25, full words. The second letter a comes before b alphabetically, so its rank within the block is its own position, 0, plus 1, giving 1. Adding the skipped 25 to this rank of 1 gives 26, matching the expected output.

### Why This Works

Since the second letter's rank within its block only needs to account for the missing first letter, comparing the two letters directly tells us whether that missing letter falls before or after the second letter, letting us compute the correct rank with a single comparison, without ever needing to enumerate the other 24 valid letters explicitly.

![A single comparison between the two letters decides the correct within block rank instantly.](../images/cf-1674b-dictionary/1786228844707-931516247.png)

*A single comparison between the two letters decides the correct within block rank instantly.*

### Code walkthrough

**python**

```python
def index_of(s):
    first = ord(s[0]) - ord("a")
    second = s[1]

    if second < s[0]:
        rank_in_block = ord(second) - ord("a") + 1
    else:
        rank_in_block = ord(second) - ord("a")

    return first * 25 + rank_in_block


def main():
    t = int(input())
    out = []
    for _ in range(t):
        s = input().strip()
        out.append(str(index_of(s)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int indexOf(String s) {
        int first = s.charAt(0) - 'a';
        char second = s.charAt(1);

        int rankInBlock;
        if (second < s.charAt(0)) {
            rankInBlock = (second - 'a') + 1;
        } else {
            rankInBlock = second - 'a';
        }

        return first * 25 + rankInBlock;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            String s = sc.next();
            sb.append(indexOf(s)).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int indexOf(const string& s) {
    int first = s[0] - 'a';
    char second = s[1];

    int rankInBlock;
    if (second < s[0]) {
        rankInBlock = (second - 'a') + 1;
    } else {
        rankInBlock = second - 'a';
    }

    return first * 25 + rankInBlock;
}

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        string s;
        cin >> s;
        out += to_string(indexOf(s)) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each query using only a few arithmetic operations and one comparison, so there is no meaningful algorithmic work left to remove. This is already the most direct possible way to compute the answer, with no setup or precomputation needed at all.

> **Why There Is Nothing Left to Improve**
> 
> Every query is already answered using a constant, tiny number of operations, which is the smallest amount of work possible for computing a single formula based result.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build and search the full dictionary) | O(alphabet size squared log of that value) setup, O(1) per query | O(alphabet size squared) | Works fine here, but does unnecessary setup compared to a direct formula. |
| Optimized (direct block position formula) | O(1) per query | O(1) extra | The expected answer, computing the position directly with no setup at all. |

---

## 12. Key Takeaways

The core idea is recognizing that a fixed size block structure, one block per starting letter, lets the dictionary position be computed directly instead of searched for.

### Common Mistakes

- Forgetting that the block size is 25, not 26, since the second letter can never equal the first letter.
- Mixing up the case where the second letter comes before versus after the first letter when computing its within block rank.
- Using zero indexed positions in the final answer instead of the one indexed positions the problem expects.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| First letter is a, the very first letter | No blocks are skipped, and the answer depends only on the second letter's rank. |
| First letter is z, the very last letter | The largest possible number of blocks, 25, are skipped before computing the within block rank. |
| Second letter is the very next letter after the first | The rank within the block is exactly 1, the smallest possible nonzero rank. |
| Second letter is the letter immediately before the first | The rank within the block is exactly 1 as well, since the missing first letter still counts as the earliest excluded position. |

### Interview Tips

This problem tests whether a candidate can spot a fixed, repeating block structure and turn it into a direct positional formula instead of relying on generating or searching a full listing. Explaining the two case comparison for the second letter's rank clearly shows careful attention to the excluded first letter's effect on ordering.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid building the full dictionary, think about whether the structure repeats in a fixed, predictable pattern for every starting letter.  
> If they say what if words could have 3 different letters instead of 2, think about how the block sizes and within block ranks would need to nest further.  
> If they say what if letters could repeat, think about how the total count and the block sizes would change completely.

### Interview Follow up Questions

- How would the formula change if words had three letters, all required to be different from each other?
- How would you find the word at a given dictionary position, the reverse of this problem?
- Can you generalize this formula to an alphabet of a different size than 26 letters?

### Pattern Connections

- Any problem involving a fixed size repeating block structure, where position can be computed directly instead of searched for.
- Combinatorial ranking problems, where converting between an item and its rank in some ordering follows a predictable formula.
- Base conversion style problems, where each digit or letter position contributes a fixed multiple to an overall computed value.

> **Complexity Summary**
> 
> The optimized method answers each query in O(1) time and O(1) extra space, using a small direct formula.

---

## 13. Final Summary

- Pattern: direct positional formula using fixed size block counting.
- Core Idea: every starting letter owns a fixed block of 25 words, and a word's position is the size of every earlier block plus its own rank within its block.
- Time: O(1) per query for the optimized method. O(alphabet size squared log of that value) setup for the brute force method.
- Space: O(1) extra for the optimized method, O(alphabet size squared) for the brute force method.
- Most Important Observation: the missing first letter shifts the within block rank of any second letter that comes after it alphabetically.
- Interview Difficulty: beginner, a clean example of replacing a search with a direct formula.
- One line memory trick: skip 25 words per earlier letter, then adjust by one if the second letter trails the first.

---

# Practice in the code editor

## Problem

The Berland language consists of words having exactly two letters. Moreover, the first letter of a word is different from the second letter. Any combination of two different Berland letters (which, by the way, are the same as the lowercase letters of the Latin alphabet) is a correct word in the Berland language.

The Berland dictionary contains all words of this language. The words are listed in the way they are usually ordered in dictionaries: first by their first letter, and words with the same first letter are ordered by their second letter. Formally, word a comes earlier than word b if one of the following holds:
- the first letter of a is less than the first letter of b;
- the first letters of a and b are the same, and the second letter of a is less than the second letter of b.

So the dictionary looks like this: word 1 is ab, word 2 is ac, ..., word 25 is az, word 26 is ba, word 27 is bc, ..., word 649 is zx, word 650 is zy. In total there are 26 * 25 = 650 words.

You are given a word s from the Berland language. Your task is to find its index (counting from 1) in the dictionary.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one test case: a string s of exactly two different lowercase Latin letters.

Output format: For each test case print one line with a single integer: the index of the word s in the dictionary.

## Examples

**Example 1**

```
Input:  t = 7, words = ["ab", "ac", "az", "ba", "bc", "zx", "zy"]
Output: 1
2
25
26
27
649
650
```

ab, ac and az are the 1st, 2nd and 25th words because the words starting with a are ab through az (25 words, a itself is skipped). ba is the first word starting with b, so it is word 26, and bc is word 27 (bb does not exist). zx and zy are the last two words, 649 and 650.
**Example 2**

```
Input:  t = 1, words = ["za"]
Output: 626
```

The words starting with the letters a through y take 25 * 25 = 625 places. za is the first word starting with z, so its index is 626.

## Constraints

- `1 <= t <= 650`
- `s consists of exactly two different lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

Every starting letter owns exactly 25 valid words, since the second letter can be anything except the first.

</details>

<details><summary>Hint 2</summary>

Skip 25 words for every letter that comes before the word's first letter.

</details>

<details><summary>Hint 3</summary>

Within the block, the second letter's rank depends on whether it comes before or after the first letter alphabetically.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // position = first_letter_index * 25 + rank_of_second_letter_in_its_block.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // position = first_letter_index * 25 + rank_of_second_letter_in_its_block.
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # position = first_letter_index * 25 + rank_of_second_letter_in_its_block.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// position = first_letter_index * 25 + rank_of_second_letter_in_its_block.

```

## Sample test cases

**Test 1**

Input:

```
7
ab
ac
az
ba
bc
zx
zy
```

Expected output:

```
1
2
25
26
27
649
650
```

