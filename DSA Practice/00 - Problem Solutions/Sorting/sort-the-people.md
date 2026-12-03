# Sort the People

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Sorting, Array · Category: Sorting

> Sort names by their corresponding heights descending, using an index array to keep parallel arrays synchronized through the sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-the-people  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-the-people

## 1. Problem Statement

Given names[] and heights[] (heights are distinct, names may repeat), where names[i] corresponds to heights[i], return names sorted in descending order by height.

![](../images/sort-the-people/1785090491634-482200581.png)

*Sorting by index keeps each name paired with its own height throughout the sort.*

| Field | Details |
|---|---|
| Input | names[] and heights[] (parallel arrays, heights distinct) |
| Output | names[] reordered so heights would be strictly descending |

---

## 2. Pattern Detection

Sorting one array based on the values of a PARALLEL array is a classic index-sorting pattern: rather than sorting the names directly (which would lose the name-height correspondence), sort the INDICES using the height array as the comparison key, then read out the names in that index order.

> 💡 **Connection**
> 
> Sorting indices instead of values directly is the standard way to keep multiple parallel arrays synchronized through a sort.

---

## 3. Understand the Problem

Picture a team roster where each name has a height tag attached. To line everyone up tallest to shortest, sort by the height tags, keeping each name attached to its own tag throughout, then read off just the names in the new order.

![](../images/sort-the-people/1785090493640-489740603.png)

*Each name stays attached to its own height throughout the sort.*

- Create an index array [0, 1, ..., n-1].
- Sort those indices using heights[index] as the descending comparison key.
- Build the result by reading names[index] for each sorted index.

---

## 4. Understand with Examples

names = ["Mary","John","Emma"], heights = [180,165,170].

| Index | Name | Height |
|---|---|---|
| 0 | Mary | 180 |
| 1 | John | 165 |
| 2 | Emma | 170 |

> **Answer**
> 
> Sorted by height descending: 180 (Mary), 170 (Emma), 165 (John), giving ["Mary", "Emma", "John"], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach could bubble-sort the (name, height) pairs together as combined units, swapping both arrays in lockstep whenever a swap is needed. This is correct but quadratic.

Sorting an index array with a comparator that looks up heights[index] achieves the same synchronized reordering using an efficient built-in sort, without needing to physically move both arrays in tandem during every comparison step.

---

## 6. Brute Force Solution

Bubble-sort both arrays together, swapping the corresponding name and height whenever a height is out of the desired descending order.

**python**

```python
def sort_people(names, heights):
    n = len(names)
    pairs = list(zip(names, heights))
    for i in range(n):
        for j in range(n - 1 - i):
            if pairs[j][1] < pairs[j + 1][1]:
                pairs[j], pairs[j + 1] = pairs[j + 1], pairs[j]
    return [name for name, _ in pairs]


if __name__ == "__main__":
    print(sort_people(["Mary", "John", "Emma"], [180, 165, 170]))
    print(sort_people(["Alice", "Bob", "Bob"], [155, 185, 150]))
```

**java**

```java
import java.util.*;

public class Main {
    static String[] sortPeople(String[] names, int[] heights) {
        int n = names.length;
        String[] resultNames = names.clone();
        int[] resultHeights = heights.clone();

        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n - 1 - i; j++) {
                if (resultHeights[j] < resultHeights[j + 1]) {
                    int th = resultHeights[j]; resultHeights[j] = resultHeights[j + 1]; resultHeights[j + 1] = th;
                    String tn = resultNames[j]; resultNames[j] = resultNames[j + 1]; resultNames[j + 1] = tn;
                }
            }
        }
        return resultNames;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(sortPeople(new String[]{"Mary", "John", "Emma"}, new int[]{180, 165, 170})));
        System.out.println(Arrays.toString(sortPeople(new String[]{"Alice", "Bob", "Bob"}, new int[]{155, 185, 150})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> sortPeople(vector<string>& names, vector<int>& heights) {
    int n = names.size();
    vector<string> resultNames = names;
    vector<int> resultHeights = heights;

    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n - 1 - i; j++) {
            if (resultHeights[j] < resultHeights[j + 1]) {
                swap(resultHeights[j], resultHeights[j + 1]);
                swap(resultNames[j], resultNames[j + 1]);
            }
        }
    }
    return resultNames;
}

int main() {
    vector<string> names1 = {"Mary", "John", "Emma"};
    vector<int> heights1 = {180, 165, 170};
    for (auto& s : sortPeople(names1, heights1)) cout << s << " ";
    cout << endl;
    vector<string> names2 = {"Alice", "Bob", "Bob"};
    vector<int> heights2 = {155, 185, 150};
    for (auto& s : sortPeople(names2, heights2)) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Bubble sort compares and swaps repeatedly |
| Space | O(n) | The cloned name and height arrays |

> **Bottleneck**
> 
> A quadratic sort is unnecessary once an efficient built-in sort can be applied to an index array instead.

---

## 8. Optimize the Solution

Build an index array [0, 1, ..., n-1] and sort it using a comparator based on heights[index], descending. Build the final result by mapping each sorted index back to its name.

- Create indices 0 through n-1.
- Sort those indices by heights[index] descending, O(n log n).
- Map each sorted index to names[index] to build the result.

---

## 9. Optimized Solution

**python**

```python
def sort_people(names, heights):
    n = len(names)
    indices = list(range(n))
    indices.sort(key=lambda i: -heights[i])
    return [names[i] for i in indices]


if __name__ == "__main__":
    print(sort_people(["Mary", "John", "Emma"], [180, 165, 170]))
    print(sort_people(["Alice", "Bob", "Bob"], [155, 185, 150]))
```

**java**

```java
import java.util.*;

public class Main {
    static String[] sortPeople(String[] names, int[] heights) {
        int n = names.length;
        Integer[] indices = new Integer[n];
        for (int i = 0; i < n; i++) indices[i] = i;

        Arrays.sort(indices, (a, b) -> heights[b] - heights[a]);

        String[] result = new String[n];
        for (int i = 0; i < n; i++) result[i] = names[indices[i]];
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(sortPeople(new String[]{"Mary", "John", "Emma"}, new int[]{180, 165, 170})));
        System.out.println(Arrays.toString(sortPeople(new String[]{"Alice", "Bob", "Bob"}, new int[]{155, 185, 150})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> sortPeople(vector<string>& names, vector<int>& heights) {
    int n = names.size();
    vector<int> indices(n);
    for (int i = 0; i < n; i++) indices[i] = i;

    sort(indices.begin(), indices.end(), [&](int a, int b) {
        return heights[a] > heights[b];
    });

    vector<string> result(n);
    for (int i = 0; i < n; i++) result[i] = names[indices[i]];
    return result;
}

int main() {
    vector<string> names1 = {"Mary", "John", "Emma"};
    vector<int> heights1 = {180, 165, 170};
    for (auto& s : sortPeople(names1, heights1)) cout << s << " ";
    cout << endl;
    vector<string> names2 = {"Alice", "Bob", "Bob"};
    vector<int> heights2 = {155, 185, 150};
    for (auto& s : sortPeople(names2, heights2)) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, bubble sort in lockstep | O(n^2) | O(n) |
| Optimized, sort indices by height | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Sorting one array based on values from a parallel array is best done by sorting an INDEX array, not the values directly.
- This keeps every parallel array correctly synchronized through the sort, since the index uniquely identifies each element across all arrays.
- This index-sort pattern generalizes to sorting by ANY number of parallel arrays or derived keys at once.

---

## 12. Final Summary

Sort the People is solved by sorting an index array using the heights array as the comparison key (descending), then reading out the names in that sorted index order. This keeps names and heights correctly paired throughout an efficient O(n log n) sort.

---

# Practice in the code editor

## Problem

You are given an array of strings names, and an array heights that consists of distinct positive integers. Both arrays are of length n.

For each index i, names[i] and heights[i] denote the name and height of the i-th person.

Return names sorted in descending order by the people's heights.

The tallest person comes first. Because all heights are distinct the order is unique, even when two people have the same name.

Input format: The first line contains an integer n. Each of the next n lines contains one name, names[0] to names[n - 1] in order. The last line contains the n heights, heights[0] to heights[n - 1], separated by single spaces.

Output format: Print the names in descending order of height on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  names = ["Mary","John","Emma"], heights = [180,165,170]
Output: ["Mary","Emma","John"]
```

Mary is the tallest (180), followed by Emma (170) and John (165).
**Example 2**

```
Input:  names = ["Alice","Bob","Bob"], heights = [155,185,150]
Output: ["Bob","Alice","Bob"]
```

The first Bob is the tallest (185), followed by Alice (155) and the second Bob (150).

## Constraints

- `n == names.length == heights.length`
- `1 <= n <= 10^3`
- `1 <= names[i].length <= 20`
- `1 <= heights[i] <= 10^5`
- `names[i] consists of lower and upper case English letters`
- `All the values of heights are distinct`

## Hints

<details><summary>Hint 1</summary>

Build an index array [0, 1, ..., n-1] instead of sorting the names or heights directly.

</details>

<details><summary>Hint 2</summary>

Sort the index array using heights[index] as the descending comparison key.

</details>

<details><summary>Hint 3</summary>

Build the result by mapping each sorted index to names[index], keeping the pairing intact.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> names(n);
    for (int i = 0; i < n; i++) cin >> names[i];
    vector<int> heights(n);
    for (int i = 0; i < n; i++) cin >> heights[i];

    // Write your solution here.
    // Build an index array, sort it by heights[index] descending, then
    // print names[index] for each sorted index, space separated.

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
        String[] names = new String[n];
        for (int i = 0; i < n; i++) names[i] = sc.next();
        int[] heights = new int[n];
        for (int i = 0; i < n; i++) heights[i] = sc.nextInt();

        // Write your solution here.
        // Build an index array, sort it by heights[index] descending, then
        // print names[index] for each sorted index, space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    names = [input().strip() for _ in range(n)]
    heights = list(map(int, input().split()))

    # Write your solution here.
    # Build an index array, sort it by heights[index] descending, then
    # print names[index] for each sorted index, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const names = [];
for (let i = 0; i < n; i++) names.push(data[idx++]);
const heights = data[idx++].split(' ').map(Number);

// Write your solution here.
// Build an index array, sort it by heights[index] descending, then
// print names[index] for each sorted index, space separated.

```

## Sample test cases

**Test 1**

Input:

```
3
Mary
John
Emma
180 165 170
```

Expected output:

```
Mary Emma John
```
**Test 2**

Input:

```
3
Alice
Bob
Bob
155 185 150
```

Expected output:

```
Bob Alice Bob
```

