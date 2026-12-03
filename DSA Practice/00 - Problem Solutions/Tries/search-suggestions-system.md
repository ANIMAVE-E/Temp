# Search Suggestions System

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: trie, binary search, sorting · Category: Tries

> Brute force to optimized: filtering and sorting fresh per prefix versus sorting once and binary searching per prefix.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-suggestions-system  
Code editor: https://algorithmxlr8.io/solve-dsa/search-suggestions-system

## 1. Problem Statement

**Problem Summary:** Given an array of product names and a search word, return a list of lists: for each prefix of searchWord (as if a user typed it character by character), the up to three lexicographically smallest products from products that start with that prefix.

![](../images/search-suggestions-system/1785429091460-478579552.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | products array, searchWord |
| Output | For each prefix of searchWord (length 1 up to full length), up to 3 lexicographically smallest matching product names |
| Goal | Sort products once, then efficiently find matches for each growing prefix |
| Constraints | Up to 1000 products, searchWord up to 1000 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Suggestions after each character typed, lexicographically smallest first" | Sort products once so lexicographic order matches array order, then binary search for each prefix |
| "Up to 3 matches, prefix growing one character at a time" | Since products are sorted, once the binary search finds the first matching index, the next up to 2 entries (if they still match the prefix) are the answer |

---

## 3. Understand the Problem

Sorting products alphabetically ONCE means that for any prefix, all products starting with that prefix appear as a contiguous block in the sorted array. Binary searching for where that prefix would be inserted immediately locates the start of that block, and the first up to three entries within it (checked to actually match the prefix) are the answer.

> **Analogy: A Sorted Phone Book and a Growing Search Term**
> 
> Picture a phone book sorted alphabetically. As a search term grows one letter at a time, flipping to where that term would be inserted (via a bisecting search) immediately reveals the next few entries that could still match, without rescanning the entire book from the start each time.

![](../images/search-suggestions-system/1785429093123-110802769.png)

*Sort products once, then binary search the sorted list for each growing prefix*

---

## 4. Understand with Examples

### Example: products = ["mobile", "mouse", "moneypot", "monitor", "mousepad"], searchWord = "mouse"

Result: [["mobile","moneypot","monitor"],["mobile","moneypot","monitor"],["mouse","mousepad"],["mouse","mousepad"],["mouse","mousepad"]]. Sorted products are moneypot, mobile, monitor, mouse, mousepad; after typing "m", the three smallest are mobile, moneypot, monitor; after "mo" the same three still apply; after "mou", "mous", "mouse" only mouse and mousepad match.

---

## 5. How Should We Think?

Before filtering the FULL products list by startsWith separately for every single prefix typed, notice that sorting products once turns every prefix's matches into one CONTIGUOUS block in the sorted array, locatable via binary search.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting products alphabetically means all products sharing any given prefix sit in one contiguous run in the sorted array.  
>   
> Observation 2: Binary searching for the position where the current prefix would be inserted (lower bound) lands exactly at the start of that contiguous run, if any products match.  
>   
> Observation 3: From that starting position, checking up to the next 3 entries (stopping early if one no longer starts with the prefix) gives the required up to 3 lexicographically smallest matches.  
>   
> Observation 4: Repeating this per character of searchWord (building the prefix incrementally) reuses the SAME sorted array throughout, needing no re-filtering of the whole list each time.

This leads to sorting products once, then for each prefix of searchWord, binary searching for its lower bound and collecting up to 3 valid matches from there.

---

## 6. Brute Force Solution

For each prefix of searchWord, filter the entire products array directly for names starting with that prefix, sort the matches, and take the first three.

**python**

```python
def suggested_products_brute(products, search_word):
    result = []
    prefix = ''
    for c in search_word:
        prefix += c
        matches = sorted(p for p in products if p.startswith(prefix))    # filter ALL products every time
        result.append(matches[:3])
    return result
```

**java**

```java
// Conceptually: for each growing prefix, filter the ENTIRE products array
// directly via startsWith, sort the matches, and take the first three.
// Correct, but re-scans and re-sorts across all products for every single
// character typed, wasteful compared to sorting once upfront.
```

**cpp**

```cpp
// Conceptually: for each growing prefix, filter the ENTIRE products array
// directly via a starts-with check, sort the matches, and take the first
// three. Correct, but re-scans and re-sorts across all products for every
// single character typed.
```

### Why the code is written this way

- Filtering and sorting matches fresh for every prefix implements the definition simply.
- This repeats a full O(n) scan (plus sorting) for every character typed, wasteful since sorting products just once upfront already groups all prefix matches together.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(searchWord length times (n times average product length plus n log n sorting)).  
> **Space:** O(n) per filtered/sorted list.

**Limitation:** sorting products once upfront and binary searching per prefix avoids repeated full scans and repeated sorting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Sort products alphabetically ONCE. For each growing prefix of searchWord, binary search the sorted array for the lower bound of the prefix (the first index where a product would be greater than or equal to the prefix). Starting from that index, check up to the next 3 products, keeping those that still start with the prefix, and stop early once one does not.

Sort products once; for each prefix, binary search for its lower bound and collect up to 3 valid matches starting there.

---

## 9. Optimized Solution

### Dry run (sorted products: mobile, moneypot, monitor, mouse, mousepad)

| Prefix | Lower bound index | Up to 3 matches |
|---|---|---|
| m | 0 | mobile, moneypot, monitor |
| mo | 0 | mobile, moneypot, monitor |
| mou | 3 | mouse, mousepad |
| mous | 3 | mouse, mousepad |
| mouse | 3 | mouse, mousepad |

**python**

```python
import bisect

def suggested_products(products, search_word):
    products.sort()                                            # sort ONCE
    result = []
    prefix = ''
    for c in search_word:
        prefix += c
        idx = bisect.bisect_left(products, prefix)               # find lower bound
        matches = []
        for i in range(idx, min(idx + 3, len(products))):
            if products[i].startswith(prefix):
                matches.append(products[i])
            else:
                break
        result.append(matches)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<String>> suggestedProducts(String[] products, String searchWord) {
        Arrays.sort(products);                                     // sort ONCE
        List<List<String>> result = new ArrayList<>();
        StringBuilder prefix = new StringBuilder();
        for (char c : searchWord.toCharArray()) {
            prefix.append(c);
            String pre = prefix.toString();
            int idx = lowerBound(products, pre);                       // find lower bound
            List<String> matches = new ArrayList<>();
            for (int i = idx; i < Math.min(idx + 3, products.length); i++) {
                if (products[i].startsWith(pre)) matches.add(products[i]); else break;
            }
            result.add(matches);
        }
        return result;
    }

    static int lowerBound(String[] arr, String target) {
        int lo = 0, hi = arr.length;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (arr[mid].compareTo(target) < 0) lo = mid + 1; else hi = mid;
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<string>> suggestedProducts(vector<string>& products, string searchWord) {
    sort(products.begin(), products.end());                       // sort ONCE
    vector<vector<string>> result;
    string prefix;
    for (char c : searchWord) {
        prefix += c;
        auto it = lower_bound(products.begin(), products.end(), prefix);    // find lower bound
        vector<string> matches;
        for (int i = 0; i < 3 && it != products.end(); i++, ++it) {
            if (it->compare(0, prefix.size(), prefix) == 0) matches.push_back(*it); else break;
        }
        result.push_back(matches);
    }
    return result;
}
```

### Why This Works

Because products are sorted, every product sharing a given prefix occupies one contiguous run starting at the prefix's lower-bound position. Binary search locates that starting position in logarithmic time, and checking only the next up to three entries (stopping the moment one no longer matches) correctly and efficiently gathers the required lexicographically smallest matches, all without ever re-filtering or re-sorting the full product list again.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) to sort once, O(searchWord length times log n) for all the binary searches.  
> **Space:** O(n) for the sorted copy, O(searchWord length) for the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Filter and sort fresh per prefix | O(searchWord length times n log n) | O(n) per step | Correct, but redundant repeated work. |
| Sort once, binary search per prefix | O(n log n plus searchWord length times log n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Search Suggestions System is a classic "sort once, binary search per query" technique, closely related to trie-based prefix matching but solvable without an explicit trie.

### Common Mistakes

- Forgetting to sort products before binary searching, which breaks the contiguous-block property entirely.
- Not stopping early when an entry within the next 3 no longer actually starts with the current prefix.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No product matches a given prefix | That prefix's list in the output is empty. |
| Fewer than 3 products match a prefix | All matching products are returned, without padding. |

### Interview Tips

Explicitly stating "sorting groups every prefix's matches into one contiguous block, found via binary search" demonstrates the key structural insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"suggest matches after each character typed, lexicographically smallest first"**, think: sort once, then binary search for each growing prefix's lower bound.

### Interview Follow-up Questions

- How would you solve this with an explicit trie instead, storing the top 3 suggestions at each trie node during construction?

### Pattern Connections

- Implement Trie and other prefix-based lookup problems; also a classic binary search application (lower bound).

> **Complexity Summary**
> 
> The filter-and-sort-per-prefix approach costs O(searchWord length times n log n); the sort-once-then-binary-search approach costs O(n log n plus searchWord length times log n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** sort once, binary search per query (lower bound).
- **Core Idea:** sorted products group every prefix's matches into one contiguous run, found via binary search.
- **Time:** O(searchWord length times n log n) for the brute force, O(n log n plus searchWord length times log n) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** sorting once transforms repeated full scans into fast binary searches.
- **Interview Difficulty:** a practical binary search/prefix-matching problem.
- **One line memory trick:** sort once, then bisect for each prefix.

---

# Practice in the code editor

## Problem

You are given an array of strings products and a string searchWord.

Design a system that suggests at most three product names from products after each character of searchWord is typed. Suggested products should have a common prefix with searchWord. If there are more than three products with a common prefix, return the three lexicographically minimum products.

Return a list of lists of the suggested products after each character of searchWord is typed.

More precisely, after the first i characters of searchWord have been typed (for i = 1, 2, ..., searchWord.length), a product is a candidate if it starts with that prefix of length i. The suggestions for that step are the candidates in lexicographic order, keeping only the first three. A step has no suggestions when no product starts with the prefix, and then every longer prefix has none either. Lexicographic order is ordinary dictionary order, where a string comes before any longer string that starts with it (for example "mouse" comes before "mousepad"). All product names are distinct.

Input format: The first line contains an integer n, the number of products. Each of the next n lines contains one product name. The last line contains searchWord.

Output format: Print exactly searchWord.length lines. Line i contains the suggestions for the prefix of length i, in lexicographic order, separated by single spaces. If there are no suggestions for that prefix, print an empty line.

## Examples

**Example 1**

```
Input:  products = ["mobile","mouse","moneypot","monitor","mousepad"], searchWord = "mouse"
Output: [["mobile","moneypot","monitor"],["mobile","moneypot","monitor"],["mouse","mousepad"],["mouse","mousepad"],["mouse","mousepad"]]
```

In sorted order the products are mobile, moneypot, monitor, mouse, mousepad. After typing "m" and "mo" all five products match, and the three smallest are mobile, moneypot and monitor. After typing "mou", "mous" and "mouse" only mouse and mousepad match, so both are suggested.

## Constraints

- `1 <= products.length <= 1000`
- `1 <= products[i].length <= 3000`
- `1 <= sum(products[i].length) <= 2 * 10^4`
- `All the strings of products are unique`
- `products[i] consists of lowercase English letters`
- `1 <= searchWord.length <= 1000`
- `searchWord consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Sort products alphabetically once upfront.

</details>

<details><summary>Hint 2</summary>

For each growing prefix, binary search for its lower bound in the sorted array.

</details>

<details><summary>Hint 3</summary>

Collect up to the next 3 entries that still match the prefix.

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
mobile
mouse
moneypot
monitor
mousepad
mouse
```

Expected output:

```
mobile moneypot monitor
mobile moneypot monitor
mouse mousepad
mouse mousepad
mouse mousepad
```

