# 3Sum

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, two-pointers, sorting · Category: Arrays

> Brute force to optimized: checking every triplet with a dedup set versus sorting and a two pointer search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/three-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/three-sum

## 1. Problem Statement

**Problem Summary:** Given an array nums, return all unique triplets [nums[i], nums[j], nums[k]] such that the three indices are distinct and the three values sum to 0. The answer must not contain duplicate triplets.

![](../images/three-sum/1784798203625-124453206.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return every unique triplet of values from nums, at distinct indices, that sums to 0. |
| Input | nums, an array of integers of size n. |
| Output | A list of triplets, each a list of three integers, with no duplicate triplets. |
| Constraints | 3 <= nums.length <= 3000, values can be negative, zero, or positive. |
| Requirements | The order of triplets or of values within a triplet is not specified, but no triplet of values may repeat in the output, even if it arises from different indices. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort the array first, then fix one value and use the two pointer technique to find the remaining pair. |
| Difficulty | Intermediate |
| Tags | Arrays, Two Pointers, Sorting |
| Interview Focus | Recognizing that sorting is what makes both duplicate skipping and the two pointer search possible at the same time. |

---

## 3. Understand the Problem

Given an array **nums**, return all unique triplets [nums[i], nums[j], nums[k]] such that the three indices are distinct and the three values sum to 0. The answer must not contain duplicate triplets.

> **Analogy: Balancing a Three Way Scale**
> 
> Like searching a bag of positive and negative weights for any three that balance a scale perfectly at zero, one weight pulling one way and the others balancing it out, without picking the same physical weight twice.

![](../images/three-sum/1784664255818-434631460.png)

*Find every unique triplet of values that adds up to zero*

---

## 4. Understand with Examples

### Example: nums = [-1, 0, 1, 2, -1, -4]

| Triplet | Sum | Why |
|---|---|---|
| [-1, -1, 2] | -1 + -1 + 2 = 0 | uses both copies of -1 together with 2 |
| [-1, 0, 1] | -1 + 0 + 1 = 0 | uses one -1 together with 0 and 1 |

### Example: nums = [0, 1, 1]

| Step | Result | Why |
|---|---|---|
| Only positive values and one zero are present | no combination of three can reach a sum of 0 | every value is 0 or positive, so any three chosen sum to at least 0 and can only equal 0 if all three are 0, which they are not |
| Answer | empty list | no valid triplet exists |

### Edge case: nums = [0, 0, 0]

All three zeros together sum to 0, and since they are the only values available, the answer is a single triplet: **[[0, 0, 0]]**.

---

## 5. How Should We Think?

It helps to ask what specifically makes finding triplets harder than finding pairs, and what tool removes that extra difficulty.

> 💡 **How Should We Think?**
> 
> Observation 1: Two Sum solved the pair version of this question with a hash map lookup for a complement, in a single pass with no sorting needed.  
>   
> Observation 2: Nesting that same hash map idea inside an outer loop over a fixed first value would reduce 3Sum to n separate 2Sum calls, but on an unsorted array, catching duplicate triplets in the output still requires an extra set, exactly what the brute force resorts to.  
>   
> Observation 3: Sorting the array first removes that awkwardness directly. Once sorted, any repeated value sits immediately next to its duplicates, so skipping "same value as just before" is a single cheap comparison instead of a whole extra data structure.  
>   
> Observation 4: Sorting also unlocks a second benefit for free: with the fixed value chosen, finding a pair in the remaining sorted slice that sums to its negation is exactly the two pointer pattern already used in Valid Palindrome, one pointer at each end, moving inward based on whether the current sum is too small or too large.

Sorting is the single decision that both simplifies duplicate handling and unlocks the two pointer search, which is why it comes before anything else in the optimized approach.

---

## 6. Brute Force Solution

Check every possible combination of three distinct indices, and whenever their values sum to zero, record that triplet after sorting it, using a set to avoid storing the same triplet twice.

### Step by step algorithm

- For every triple of indices i, j, k with i less than j less than k, check whether nums[i] plus nums[j] plus nums[k] equals 0.
- If it does, sort the three values and add them to a set of found triplets, so duplicates collapse automatically.
- Convert the set back to a list at the end.

**python**

```python
def three_sum(nums):
    n = len(nums)
    found = set()
    for i in range(n):                                      # try every first index
        for j in range(i + 1, n):                              # try every second index
            for k in range(j + 1, n):                            # try every third index
                if nums[i] + nums[j] + nums[k] == 0:
                    triplet = tuple(sorted([nums[i], nums[j], nums[k]]))
                    found.add(triplet)                                # a set naturally collapses duplicates
    return [list(t) for t in found]


if __name__ == "__main__":
    nums = [-1, 0, 1, 2, -1, -4]
    print(three_sum(nums))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> threeSum(int[] nums) {
        int n = nums.length;
        Set<List<Integer>> found = new HashSet<>();
        for (int i = 0; i < n; i++) {                             // try every first index
            for (int j = i + 1; j < n; j++) {                       // try every second index
                for (int k = j + 1; k < n; k++) {                     // try every third index
                    if (nums[i] + nums[j] + nums[k] == 0) {
                        List<Integer> triplet = new ArrayList<>(Arrays.asList(nums[i], nums[j], nums[k]));
                        Collections.sort(triplet);
                        found.add(triplet);                                 // a set naturally collapses duplicates
                    }
                }
            }
        }
        return new ArrayList<>(found);
    }

    public static void main(String[] args) {
        int[] nums = {-1, 0, 1, 2, -1, -4};
        Main solution = new Main();
        System.out.println(solution.threeSum(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> threeSum(vector<int>& nums) {
    int n = (int)nums.size();
    set<vector<int>> found;
    for (int i = 0; i < n; i++) {                              // try every first index
        for (int j = i + 1; j < n; j++) {                        // try every second index
            for (int k = j + 1; k < n; k++) {                      // try every third index
                if (nums[i] + nums[j] + nums[k] == 0) {
                    vector<int> triplet = {nums[i], nums[j], nums[k]};
                    sort(triplet.begin(), triplet.end());
                    found.insert(triplet);                                // a set naturally collapses duplicates
                }
            }
        }
    }
    return vector<vector<int>>(found.begin(), found.end());
}

int main() {
    vector<int> nums = {-1, 0, 1, 2, -1, -4};
    vector<vector<int>> result = threeSum(nums);
    for (auto& triplet : result) {
        cout << "[";
        for (int val : triplet) cout << val << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every combination of three distinct indices is tried explicitly, guaranteeing no valid triplet of indices is missed.
- Each qualifying triplet of values is sorted before insertion, so two different index triples producing the same values in a different order are recognized as the same triplet.
- A set is relied upon entirely for deduplication, since nothing about the search order itself prevents duplicate value combinations from being found.

---

## 7. Analyze the Brute Force

Every possible triplet of indices is checked, and the set removes any duplicate combinations of values, so this is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), for the three nested loops over every index triple.  
> **Space:** O(n) for the set of found triplets, not counting the final output.

**Limitation:** most of the n cubed combinations are wasted, and relying on a set of sorted triplets to catch duplicates after the fact is slower and less direct than avoiding duplicate work in the first place.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it explores every one of the n cubed index triples blindly, then leans on a set purely to paper over the duplicate triplets that blind search inevitably produces.  
>   
> What sorting fixes directly: once the array is sorted, equal values sit next to each other, so a duplicate fixed value, left value, or right value is caught with one cheap adjacent comparison, no set required.  
>   
> What sorting unlocks on top of that: with one value fixed, the remaining task, find two values in a sorted slice that sum to a specific target, is exactly the two pointer search already proven in Valid Palindrome.  
>   
> The core idea: sort once up front, then for every fixed first value, sweep two pointers inward from both ends of the rest of the array, skipping duplicates at all three positions as they are encountered.

Sort the array first. Then fix one value at a time as the first element of a potential triplet, and use two pointers, one starting right after it and one at the very end of the array, to search for a pair that sums to the negative of the fixed value. Sorting also makes duplicate values sit next to each other, so they can be skipped directly instead of relying on a set afterward.

---

## 9. Optimized Solution

Sort the array, fix the first value in a loop, then use two pointers on the remainder to find pairs summing to its negation, skipping over duplicate values at every position.

### Dry run for sorted nums = [-4, -1, -1, 0, 1, 2]

| Fixed value | Target for the pair | Left pointer | Right pointer | Result |
|---|---|---|---|---|
| -4 | 4 | starts at -1 | starts at 2 | no pair sums to 4, move on |
| -1 (first occurrence) | 1 | starts at -1 | starts at 2 | -1 + 2 = 1, then 0 + 1 = 1, both found |
| -1 (second occurrence) | skip, same value as previous fixed value |  |  | avoids a duplicate triplet |

![](../images/three-sum/1784664258273-793296271.png)

*Optimized: sort first, fix one value, then two pointers search for the remaining pair*

**python**

```python
def three_sum(nums):
    nums.sort()                                             # bring equal values next to each other
    n = len(nums)
    result = []
    for i in range(n - 2):
        if i > 0 and nums[i] == nums[i - 1]:
            continue                                              # skip a duplicate fixed value
        left, right = i + 1, n - 1
        while left < right:
            total = nums[i] + nums[left] + nums[right]
            if total == 0:
                result.append([nums[i], nums[left], nums[right]])
                left += 1
                right -= 1
                while left < right and nums[left] == nums[left - 1]:
                    left += 1                                          # skip a duplicate left value
                while left < right and nums[right] == nums[right + 1]:
                    right -= 1                                          # skip a duplicate right value
            elif total < 0:
                left += 1                                                # sum too small, grow it
            else:
                right -= 1                                               # sum too large, shrink it
    return result


if __name__ == "__main__":
    nums = [-1, 0, 1, 2, -1, -4]
    print(three_sum(nums))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> threeSum(int[] nums) {
        Arrays.sort(nums);                                        // bring equal values next to each other
        int n = nums.length;
        List<List<Integer>> result = new ArrayList<>();
        for (int i = 0; i < n - 2; i++) {
            if (i > 0 && nums[i] == nums[i - 1]) continue;             // skip a duplicate fixed value
            int left = i + 1, right = n - 1;
            while (left < right) {
                int total = nums[i] + nums[left] + nums[right];
                if (total == 0) {
                    result.add(Arrays.asList(nums[i], nums[left], nums[right]));
                    left++;
                    right--;
                    while (left < right && nums[left] == nums[left - 1]) left++;   // skip a duplicate left value
                    while (left < right && nums[right] == nums[right + 1]) right--; // skip a duplicate right value
                } else if (total < 0) {
                    left++;                                                   // sum too small, grow it
                } else {
                    right--;                                                   // sum too large, shrink it
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[] nums = {-1, 0, 1, 2, -1, -4};
        Main solution = new Main();
        System.out.println(solution.threeSum(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> threeSum(vector<int>& nums) {
    sort(nums.begin(), nums.end());                             // bring equal values next to each other
    int n = (int)nums.size();
    vector<vector<int>> result;
    for (int i = 0; i < n - 2; i++) {
        if (i > 0 && nums[i] == nums[i - 1]) continue;               // skip a duplicate fixed value
        int left = i + 1, right = n - 1;
        while (left < right) {
            int total = nums[i] + nums[left] + nums[right];
            if (total == 0) {
                result.push_back({nums[i], nums[left], nums[right]});
                left++;
                right--;
                while (left < right && nums[left] == nums[left - 1]) left++;     // skip a duplicate left value
                while (left < right && nums[right] == nums[right + 1]) right--;   // skip a duplicate right value
            } else if (total < 0) {
                left++;                                                     // sum too small, grow it
            } else {
                right--;                                                     // sum too large, shrink it
            }
        }
    }
    return result;
}

int main() {
    vector<int> nums = {-1, 0, 1, 2, -1, -4};
    vector<vector<int>> result = threeSum(nums);
    for (auto& triplet : result) {
        cout << "[";
        for (int val : triplet) cout << val << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why This Works

This works because sorting guarantees that for any fixed first value, the pair that sums to its negation can be found by moving the low pointer up whenever the current sum is too small and the high pointer down whenever it is too large, since sorted order means every skipped value in either direction was correctly ruled out.

| Case | What Happens | Result |
|---|---|---|
| The fixed value repeats an earlier fixed value | It is skipped immediately using a single adjacent comparison | No duplicate triplet is ever generated from a repeated fixed value |
| A valid triplet is found and both pointers are advanced | Any immediately following duplicate left or right values are skipped in a small inner loop | The same triplet of values is never recorded twice |

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the outer loop over fixed values times the two pointer scan for each one.  
> **Space:** O(log n) to O(n) depending on the sort implementation, not counting the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Duplicate Handling | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every triple plus a dedup set) | O(n cubed) | O(n) for the set | A set of sorted triplets catches duplicates after the fact | Correct, but far too slow and relies on an indirect fix for duplicates. |
| Optimized (sort, fix, two pointers) | O(n squared) | O(log n) to O(n) from sorting | Adjacent equal values are skipped directly during the search | The standard answer, close to the best known complexity for this problem. |

---

## 11. Key Takeaways

Sorting first turns duplicate skipping from an afterthought (a set cleaning up after the fact) into a direct, cheap check (equal to the previous value), and it enables the two pointer search that brings the complexity down from cubic to quadratic. No known algorithm solves general 3Sum faster than roughly quadratic time, so O(n squared) is considered close to optimal for this problem.

### Common Mistakes

- Forgetting to skip duplicate values at the fixed position, the left pointer, and the right pointer, any one of which alone can still let duplicate triplets through.
- Moving both pointers at once after finding a valid triplet without first checking for repeated values at the new positions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than three elements in the array | Cannot possibly form a triplet, return an empty list. |
| An array of all zeros | Produces exactly one triplet, [0, 0, 0], no matter how many zeros are present. |

### Interview Tips

Mention that this is essentially "Two Sum" nested inside an outer loop, once the array has been sorted, which is a natural way to connect it to a problem the interviewer likely already discussed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you avoid duplicate triplets"**, think: sort first, then skip any position whose value matches the one immediately before it.  
> If the interviewer says **"can you avoid the extra set"**, think: sorting removes the need for a set entirely, since duplicates become adjacent.  
> If the interviewer says **"what if we needed four numbers instead of three"**, think: 4Sum, fix two values in nested loops and run the same two pointer search on the rest.

### Interview Follow-up Questions

- Why does sorting the array make duplicate triplets easy to detect and skip?
- How would you extend this approach to 4Sum, four numbers summing to a target?
- What changes if the target sum is not 0 but some other given value?
- How would you count the number of triplets instead of listing them explicitly?
- Why is O(n squared) considered close to optimal for this problem, unlike Two Sum which manages O(n)?

### Pattern Connections

- Two Sum, whose hash map complement lookup is the pair-finding ancestor this problem builds on top of, fixing one value at a time.
- Valid Palindrome, whose two pointer technique, moving inward from both ends based on a comparison, is reused directly once the array is sorted here.
- Any k-sum style problem, where fixing k minus 2 values in nested loops and finishing with a two pointer search on the remainder is the standard extension of this pattern.

> **Complexity Summary**
> 
> Brute force: O(n cubed) time, O(n) space for deduplication. Optimized: O(n squared) time, O(log n) to O(n) space from sorting.

---

## 12. Final Summary

- **Pattern:** sort the array first, then fix one value and use the two pointer technique to find the remaining pair.
- **Core Idea:** sorting makes duplicate values adjacent, so they are cheap to skip, and it turns "find a pair summing to a target" into a two pointer scan inward from both ends of the remaining slice.
- **Time:** O(n cubed) for the brute force, O(n squared) for the optimized approach.
- **Space:** O(n) for the brute force's dedup set, O(log n) to O(n) for the optimized approach's sort.
- **Most Important Observation:** sorting is a single decision that solves both the duplicate triplet problem and the pair search problem at the same time.
- **Interview Difficulty:** the sort-then-two-pointer structure is standard; correctly skipping duplicates at all three positions is what separates a clean solution from a buggy one.
- **One line memory trick:** sort, fix one, then two pointers close in on the rest.

---

# Practice in the code editor

## Problem

Given an integer array nums, return all the triplets [nums[i], nums[j], nums[k]] such that i != j, i != k, and j != k, and nums[i] + nums[j] + nums[k] == 0.

Notice that the solution set must not contain duplicate triplets. Two triplets are the same if they contain the same three values, no matter which indices they were taken from. For example, in [-1, 0, 1, 2, -1, -4] the values -1, 0 and 1 can be formed with either of the two -1 entries, but the triplet [-1, 0, 1] is reported only once.

Each index can be used at most once inside a triplet, but equal values stored at different indices may appear together, as in [-1, -1, 2] or [0, 0, 0].

LeetCode accepts the triplets in any order. This page asks for one fixed order: write the three values of every triplet in non-decreasing order, and list the triplets in ascending lexicographic order (compare the first values, then the second values, then the third values).

Input format: the first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by single spaces.

Output format: print each distinct triplet on its own line as three integers separated by single spaces, in the order described above. If no triplet sums to 0 (for example nums = [0, 1, 1]), print nothing.

## Examples

**Example 1**

```
Input:  nums = [-1,0,1,2,-1,-4]
Output: [[-1,-1,2],[-1,0,1]]
```

nums[0] + nums[1] + nums[2] = (-1) + 0 + 1 = 0. nums[1] + nums[2] + nums[4] = 0 + 1 + (-1) = 0. nums[0] + nums[3] + nums[4] = (-1) + 2 + (-1) = 0. The distinct triplets are [-1,0,1] and [-1,-1,2]. In sorted order [-1,-1,2] comes first because its second value -1 is smaller than 0.
**Example 2**

```
Input:  nums = [0,0,0]
Output: [[0,0,0]]
```

The only possible triplet sums up to 0.
**Example 3**

```
Input:  nums = [0,0,0,0]
Output: [[0,0,0]]
```

Several choices of three indices give 0 + 0 + 0 = 0, but they all form the same triplet, so it is printed only once.

## Constraints

- `3 <= nums.length <= 3000`
- `-10^5 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Checking every possible triplet directly is correct but far too slow for large arrays, and also makes avoiding duplicate triplets awkward.

</details>

<details><summary>Hint 2</summary>

Sort the array first. Fixing the smallest element of a triplet, the remaining two elements need to sum to its negation, which is exactly a two-pointer search over the rest of the sorted array, converging from both ends.

</details>

<details><summary>Hint 3</summary>

To avoid duplicate triplets, skip over repeated values both for the fixed first element and for the two pointers once a valid triplet is found, moving past every run of equal values in one step.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print every unique triplet that sums to 0, one per line, each triplet's
    // three values space-separated in ascending order, triplets themselves
    // in ascending order. Print nothing if no triplet exists.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print every unique triplet that sums to 0, one per line, each triplet's
        // three values space-separated in ascending order, triplets themselves
        // in ascending order. Print nothing if no triplet exists.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print every unique triplet that sums to 0, one per line, each triplet's
    # three values space-separated in ascending order, triplets themselves
    # in ascending order. Print nothing if no triplet exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print every unique triplet that sums to 0, one per line, each triplet's
// three values space-separated in ascending order, triplets themselves
// in ascending order. Print nothing if no triplet exists.

```

## Sample test cases

**Test 1**

Input:

```
6
-1 0 1 2 -1 -4
```

Expected output:

```
-1 -1 2
-1 0 1
```
**Test 2**

Input:

```
3
0 0 0
```

Expected output:

```
0 0 0
```

