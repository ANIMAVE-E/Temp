# Introduction to Non-Comparison Sorting

*Sorting › Non-Comparison Sorting*

Source: https://algorithmxlr8.io/dsa-topic/sorting-non-comparison

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sorting-non-comparison-791d25d7dd9cda9d0c74.mp4)

[![Video lesson](images/sorting-non-comparison/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sorting-non-comparison-791d25d7dd9cda9d0c74.mp4)

## Introduction

**Non-comparison sorting** means sorting without ever asking whether one element is bigger than another. These algorithms read the value itself, or one digit of it, and use that to decide where the element goes.

Think of a teacher handing back exam papers to roll numbers 1 to 40. She does not compare two papers with each other. She reads the roll number on each paper and drops it straight into its own slot.

Every comparison sort, like Merge Sort or Quick Sort, needs at least about n log n steps in the worst case. Non-comparison sorts can finish in **O(n)** time when the data has the right shape. Interviewers like them because they check whether you notice that shape.

By the end you will be able to run Counting Sort, Radix Sort and Bucket Sort by hand and pick the right one for a problem.

![Non-comparison sorts split into Counting Sort which counts each value, Radix Sort which works one digit at a time and Bucket Sort which groups by range, each with its example input](images/sorting-non-comparison/01-overview-e2882f5d.png)

*The three non-comparison sorts and the example each one uses in this doc.*

## 1. The Problem It Solves

Most sorts you know are **comparison sorts**. They learn the order only by asking questions like "is a greater than b?" Each answer is just yes or no.

### Why Comparisons Have a Limit

Take 3 values a, b and c. They can be arranged in 3! = 6 different orders and only one of them is sorted. A yes or no answer can at best rule out half of the orders that are still possible.

So 6 possible orders drop to 3, then to 2 and then to 1. That needs at least 3 questions.

![3 values have 6 possible orders. Each yes or no question at best halves them, 6 to 3 to 2 to 1, so at least 3 questions are needed](images/sorting-non-comparison/02-lower-bound-2bf2ca39.png)

*Each comparison can at best halve the orders that are still possible.*

For n values there are n! possible orders. Cutting n! down to 1 takes at least log₂(n!) questions, and log₂(n!) is about n log₂ n. So no comparison sort can beat **O(n log n)** in the worst case.

### A Concrete Example

Say a school has 100,000 students and we must sort them by marks out of 100. Merge Sort needs about 100,000 × 17 ≈ 1.7 million steps, because log₂ 100,000 ≈ 17.

But marks can only be 0 to 100. That is just 101 possible values. If we count how many students got each mark, one pass over the students and one pass over 101 counters is enough.

| Approach | Idea | Steps for 100,000 students |
|---|---|---|
| Merge Sort | compare pairs of students | about 1.7 million |
| Count by marks | use the mark as an index | about 100,000 + 101 |

Comparing throws away what we know about the data. When the values are small integers, the value itself already tells us where it goes.

## 2. The Core Idea

Stop comparing elements with each other. Instead **use the value itself as an address**. If a value is 4, it belongs in slot 4 of a helper array. No other element needs to be looked at.

![arr0 is 4, so the value 4 is used as an index and count4 goes from 0 to 1](images/sorting-non-comparison/03-core-idea-4a9ff61e.png)

*The value 4 is used directly as the index into the count array.*

One look at a value gives far more than a yes or no. It tells us exactly which of k slots the value belongs to. The n log n limit only counts yes or no questions, so it does not apply here.

> 💡 **Use the value, or one digit of it, as an index instead of comparing it.** Then each element is placed in O(1) time.

The price is a condition on the data. Each sort in this doc needs its own condition.

| Sort | Uses the value as | Needs |
|---|---|---|
| Counting Sort | an index into a count array | integers in a small range |
| Radix Sort | one digit at a time | integers with few digits |
| Bucket Sort | the range it falls in | values spread evenly over a known range |

## 3. Counting Sort

**Counting Sort** counts how many times each value appears. Then it writes the values back in order using those counts.

We will sort `arr = [4, 2, 2, 8, 3, 3, 1]`. The biggest value is 8. So we make a **count array** of size 8 + 1 = 9 with indices 0 to 8. The slot `count[v]` will hold how many times the value v appears.

### Count Each Value

Walk through `arr` once. For each number add 1 to its own slot.

| Step | Read | count changes |
|---|---|---|
| 1 | 4 | count[4]: 0 → 1 |
| 2 | 2 | count[2]: 0 → 1 |
| 3 | 2 | count[2]: 1 → 2 |
| 4 | 8 | count[8]: 0 → 1 |
| 5 | 3 | count[3]: 0 → 1 |
| 6 | 3 | count[3]: 1 → 2 |
| 7 | 1 | count[1]: 0 → 1 |

![Count array for values 0 to 8 holds 0, 1, 2, 2, 1, 0, 0, 0, 1. Values 1 to 4 and 8 are in the input](images/sorting-non-comparison/04-count-phase-c7ad26fc.png)

*The count array after one pass over the input.*

The counts add up to 1 + 2 + 2 + 1 + 1 = 7. That is the length of `arr`, a quick check that nothing was missed.

### Write the Values Back

Now walk the count array from index 0 to 8. For each index v, write v into the output `count[v]` times.

Index 0 has count 0, so nothing is written. Index 1 has count 1, so one 1 is written. Index 2 has count 2, so 2 is written twice. Indices 5, 6 and 7 are skipped because their counts are 0.

![Output array 1, 2, 2, 3, 3, 4, 8 at indices 0 to 6, grouped by how many times each value was written](images/sorting-non-comparison/05-rebuild-77b744ac.png)

*Each value is written as many times as it was counted.*

The output is **1, 2, 2, 3, 3, 4, 8**. No two elements were compared at any point.

> **Note:** This simple version rebuilds numbers from the counts. It cannot sort records such as students by marks, because the counts do not remember which student had which mark. The next section fixes that.

## 4. Stable Counting Sort

A sort is **stable** if equal keys keep their original order. Say Asha and Ravi both scored 2 and Asha came first in the input. A stable sort keeps Asha before Ravi in the output.

Stability matters whenever we sort records by one key. Radix Sort in the next section depends on it completely.

To watch it happen, we name the two 2s in `arr` as 2a at index 1 and 2b at index 2.

### Turn Counts Into Positions

After counting, replace each `count[v]` with the running total from index 0 to v. This running total is called a **prefix sum**. Now `count[v]` tells how many values are less than or equal to v.

| v | count | prefix sum |
|---|---|---|
| 0 | 0 | 0 |
| 1 | 1 | 1 |
| 2 | 2 | 3 |
| 3 | 2 | 5 |
| 4 | 1 | 6 |
| 5 | 0 | 6 |
| 6 | 0 | 6 |
| 7 | 0 | 6 |
| 8 | 1 | 7 |

![Prefix sums for values 0 to 8 are 0, 1, 3, 5, 6, 6, 6, 6, 7](images/sorting-non-comparison/06-prefix-ee6d316e.png)

*After the prefix sum, count[v] is the number of values that are at most v.*

Read it like this. `count[3] = 5` means 5 values are 3 or smaller. So the last 3 belongs at index 5 − 1 = 4 and the other 3 at index 3.

### Place From Right to Left

Walk `arr` from the last index to the first. Put each number `num` at `output[count[num] − 1]`. Then subtract 1 from `count[num]` so the next equal value goes one place to the left.

| i | num | count[num] before | output index | count[num] after |
|---|---|---|---|---|
| 6 | 1 | 1 | 0 | 0 |
| 5 | 3 | 5 | 4 | 4 |
| 4 | 3 | 4 | 3 | 3 |
| 3 | 8 | 7 | 6 | 6 |
| 2 | 2b | 3 | 2 | 2 |
| 1 | 2a | 2 | 1 | 1 |
| 0 | 4 | 6 | 5 | 5 |

![Output 1, 2a, 2b, 3, 3, 4, 8 with the input index each value came from. 2a from index 1 is still before 2b from index 2](images/sorting-non-comparison/07-stable-result-044fc0af.png)

*Equal values keep their input order, so the sort is stable.*

The output is again **1, 2, 2, 3, 3, 4, 8**. This time 2a sits at index 1 and 2b at index 2, the same order as in the input.

> 💡 **Placing from right to left is what makes it stable.** The last copy of a value is seen first and takes the last free place for that value.

Why does this work? The prefix sums give each value its own block of places. Value 2 owns indices 1 and 2. Value 3 owns indices 3 and 4.

We read the input from its right end and fill each block from its right end. So the copy that came last in the input lands last in its block.

## 5. Radix Sort

**Radix Sort** sorts numbers one digit at a time. It starts at the **least significant digit**, the ones place, and moves left to tens and then hundreds. Each pass is a stable Counting Sort on that one digit.

A digit is always 0 to 9, so each pass needs a count array of only 10 slots. Plain Counting Sort on the same input would need 803 slots, because the biggest value is 802.

We will sort `[170, 45, 75, 90, 802, 24, 2, 66]`. The biggest number 802 has 3 digits, so we need 3 passes. A shorter number like 2 is read as 002.

To get a digit we use `(num / place) % 10` with whole number division. The place is 1 for ones, 10 for tens and 100 for hundreds. For the tens digit of 802 that is (802 / 10) % 10 = 80 % 10 = 0.

| Number | Ones | Tens | Hundreds |
|---|---|---|---|
| 170 | 0 | 7 | 1 |
| 45 | 5 | 4 | 0 |
| 75 | 5 | 7 | 0 |
| 90 | 0 | 9 | 0 |
| 802 | 2 | 0 | 8 |
| 24 | 4 | 2 | 0 |
| 2 | 2 | 0 | 0 |
| 66 | 6 | 6 | 0 |

### Pass 1 on the Ones Digit

Sort the input by its ones digit with the stable Counting Sort. 170 and 90 end in 0 and come first. 802 and 2 end in 2 and come next.

45 stays before 75 because both end in 5 and the pass is stable.

![After pass 1 the order is 170, 90, 802, 2, 24, 45, 75, 66, grouped by ones digit 0, 2, 4, 5 and 6](images/sorting-non-comparison/08-radix-pass1-bc8b10f2.png)

*Pass 1 groups the numbers by their ones digit.*

### Pass 2 on the Tens Digit

Now sort this new order by the tens digit. 802 and 2 both have tens digit 0. They stay as 802 then 2, which was their order after pass 1. 170 and 75 both have tens digit 7 and also keep their order.

The result is 802, 2, 24, 45, 66, 170, 75, 90. Look only at the last two digits: 02, 02, 24, 45, 66, 70, 75, 90. They are already in order.

![After pass 2 the order is 802, 2, 24, 45, 66, 170, 75, 90, grouped by tens digit 0, 2, 4, 6, 7 and 9](images/sorting-non-comparison/09-radix-pass2-72df168f.png)

*Pass 2 groups by the tens digit and keeps the pass 1 order for ties.*

### Pass 3 on the Hundreds Digit

Six numbers have hundreds digit 0. They keep the order from pass 2, which is already sorted on the last two digits. Then come 170 with digit 1 and 802 with digit 8.

![After pass 3 the order is 2, 24, 45, 66, 75, 90, 170, 802, which is fully sorted](images/sorting-non-comparison/10-radix-pass3-1f58c392.png)

*Pass 3 on the hundreds digit finishes the sort.*

| Pass | Digit | Order after the pass |
|---|---|---|
| 1 | ones | 170, 90, 802, 2, 24, 45, 75, 66 |
| 2 | tens | 802, 2, 24, 45, 66, 170, 75, 90 |
| 3 | hundreds | **2, 24, 45, 66, 75, 90, 170, 802** |

> 💡 **Sort from the lowest digit to the highest and use a stable sort in every pass.**

### Why Lowest Digit First Works

The last pass decides the final order, so it must use the most important digit. When two numbers tie on that digit, stability keeps the order from the earlier passes. That earlier order is already correct for the lower digits.

Here 24 and 45 tie on hundreds digit 0. Pass 3 keeps 24 first, and that is right because 24 came before 45 after pass 2.

> **Note:** If a pass is not stable, ties can be shuffled and the work of earlier passes is lost. In pass 3 six numbers tie on hundreds digit 0. An unstable pass could put 45 before 24 and the final array would be wrong.

## 6. Bucket Sort

**Bucket Sort** works on decimal numbers spread evenly over a known range. Here the range is 0 up to 1, with 1 itself not included. It splits the range into equal parts called **buckets** and drops each number into its bucket. Then it sorts each bucket on its own and joins the buckets in order.

We will sort `[0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68]` with 5 buckets. Each bucket covers a width of 1 / 5 = 0.2.

### Drop Each Number in Its Bucket

The bucket index is the whole number part of value × 5. For 0.78 that is 3.9, so 0.78 goes to bucket 3. For 0.17 it is 0.85, so 0.17 goes to bucket 0.

| Value | value × 5 | Bucket |
|---|---|---|
| 0.78 | 3.9 | 3 |
| 0.17 | 0.85 | 0 |
| 0.39 | 1.95 | 1 |
| 0.26 | 1.3 | 1 |
| 0.72 | 3.6 | 3 |
| 0.94 | 4.7 | 4 |
| 0.21 | 1.05 | 1 |
| 0.12 | 0.6 | 0 |
| 0.23 | 1.15 | 1 |
| 0.68 | 3.4 | 3 |

![Ten values go into 5 buckets. Bucket 0 holds 0.17 and 0.12, bucket 1 holds 0.39, 0.26, 0.21 and 0.23, bucket 2 is empty, bucket 3 holds 0.78, 0.72 and 0.68 and bucket 4 holds 0.94](images/sorting-non-comparison/11-bucket-distribute-40f6dc42.png)

*Each value goes to bucket ⌊value × 5⌋, still in input order.*

Inside a bucket the numbers are still in input order. Bucket 1 holds 0.39, 0.26, 0.21, 0.23 and is not sorted yet.

### Sort Each Bucket and Join

Sort each bucket with **Insertion Sort**, a simple sort that is fast on short lists. Bucket 1 becomes 0.21, 0.23, 0.26, 0.39. Bucket 2 is empty and adds nothing.

Now join the buckets from bucket 0 to bucket 4.

![Sorted buckets 0.12 0.17, then 0.21 0.23 0.26 0.39, an empty bucket, 0.68 0.72 0.78 and 0.94 are joined into one sorted list](images/sorting-non-comparison/12-bucket-join-ea34f5e4.png)

*Joining the sorted buckets in order gives the sorted array.*

The result is **0.12, 0.17, 0.21, 0.23, 0.26, 0.39, 0.68, 0.72, 0.78, 0.94**.

> 💡 **Every value in a lower bucket is smaller than every value in a higher bucket.** So sorting inside each bucket is enough.

Speed depends on the spread. With evenly spread values each bucket gets only a few numbers and the inner sorts are cheap. If all values land in one bucket, Insertion Sort runs on the whole array and the cost becomes O(n²).

> **Note:** Bucket Sort does compare values inside a bucket. It still counts as a non-comparison sort because the main work of placing values into buckets uses the value itself.

## 7. Code Implementation

The program has one function for each idea. `countingSort` is the simple version. `countingSortStable` is the prefix sum version and takes the largest value `maxVal`. `radixSort` calls `countingSortByDigit` once per digit.

`bucketSort` sorts values in the range 0 to 1 using `numBuckets` buckets, with Insertion Sort inside each bucket. The `main` function runs all four on the examples from this doc and prints one line for each.

C# uses PascalCase names and Python uses snake_case names. The first three functions expect integers that are not negative.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

vector<int> countingSort(const vector<int>& arr) {
    if (arr.empty()) return {};
    int maxVal = *max_element(arr.begin(), arr.end());
    vector<int> count(maxVal + 1, 0);
    for (int num : arr) {
        count[num]++;
    }
    vector<int> output;
    for (int val = 0; val <= maxVal; val++) {
        for (int c = 0; c < count[val]; c++) {
            output.push_back(val);
        }
    }
    return output;
}

vector<int> countingSortStable(const vector<int>& arr, int maxVal) {
    vector<int> count(maxVal + 1, 0);
    vector<int> output(arr.size());
    for (int num : arr) {
        count[num]++;
    }
    for (int i = 1; i <= maxVal; i++) {
        count[i] += count[i - 1];
    }
    for (int i = (int)arr.size() - 1; i >= 0; i--) {
        int num = arr[i];
        output[count[num] - 1] = num;
        count[num]--;
    }
    return output;
}

vector<int> countingSortByDigit(const vector<int>& arr, int place) {
    vector<int> count(10, 0);
    vector<int> output(arr.size());
    for (int num : arr) {
        count[(num / place) % 10]++;
    }
    for (int i = 1; i < 10; i++) {
        count[i] += count[i - 1];
    }
    for (int i = (int)arr.size() - 1; i >= 0; i--) {
        int digit = (arr[i] / place) % 10;
        output[count[digit] - 1] = arr[i];
        count[digit]--;
    }
    return output;
}

vector<int> radixSort(vector<int> arr) {
    if (arr.empty()) return arr;
    int maxVal = *max_element(arr.begin(), arr.end());
    for (int place = 1; maxVal / place > 0; place *= 10) {
        arr = countingSortByDigit(arr, place);
    }
    return arr;
}

void insertionSort(vector<double>& bucket) {
    for (int i = 1; i < (int)bucket.size(); i++) {
        double key = bucket[i];
        int j = i - 1;
        while (j >= 0 && bucket[j] > key) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = key;
    }
}

vector<double> bucketSort(const vector<double>& arr, int numBuckets) {
    vector<vector<double>> buckets(numBuckets);
    for (double num : arr) {
        int idx = (int)(num * numBuckets);
        if (idx >= numBuckets) idx = numBuckets - 1;
        buckets[idx].push_back(num);
    }
    vector<double> result;
    for (auto& bucket : buckets) {
        insertionSort(bucket);
        for (double num : bucket) {
            result.push_back(num);
        }
    }
    return result;
}

template <typename T>
void printAll(const vector<T>& values) {
    for (const T& v : values) {
        cout << v << " ";
    }
    cout << "\n";
}

int main() {
    vector<int> arr = {4, 2, 2, 8, 3, 3, 1};
    printAll(countingSort(arr));
    printAll(countingSortStable(arr, 8));
    vector<int> nums = {170, 45, 75, 90, 802, 24, 2, 66};
    printAll(radixSort(nums));
    vector<double> vals = {0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68};
    printAll(bucketSort(vals, 5));
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int[] countingSort(int[] arr) {
        if (arr.length == 0) return new int[0];
        int maxVal = arr[0];
        for (int num : arr) {
            maxVal = Math.max(maxVal, num);
        }
        int[] count = new int[maxVal + 1];
        for (int num : arr) {
            count[num]++;
        }
        int[] output = new int[arr.length];
        int pos = 0;
        for (int val = 0; val <= maxVal; val++) {
            for (int c = 0; c < count[val]; c++) {
                output[pos++] = val;
            }
        }
        return output;
    }

    static int[] countingSortStable(int[] arr, int maxVal) {
        int[] count = new int[maxVal + 1];
        int[] output = new int[arr.length];
        for (int num : arr) {
            count[num]++;
        }
        for (int i = 1; i <= maxVal; i++) {
            count[i] += count[i - 1];
        }
        for (int i = arr.length - 1; i >= 0; i--) {
            int num = arr[i];
            output[count[num] - 1] = num;
            count[num]--;
        }
        return output;
    }

    static int[] countingSortByDigit(int[] arr, int place) {
        int[] count = new int[10];
        int[] output = new int[arr.length];
        for (int num : arr) {
            count[(num / place) % 10]++;
        }
        for (int i = 1; i < 10; i++) {
            count[i] += count[i - 1];
        }
        for (int i = arr.length - 1; i >= 0; i--) {
            int digit = (arr[i] / place) % 10;
            output[count[digit] - 1] = arr[i];
            count[digit]--;
        }
        return output;
    }

    static int[] radixSort(int[] arr) {
        if (arr.length == 0) return arr;
        int maxVal = arr[0];
        for (int num : arr) {
            maxVal = Math.max(maxVal, num);
        }
        for (int place = 1; maxVal / place > 0; place *= 10) {
            arr = countingSortByDigit(arr, place);
        }
        return arr;
    }

    static void insertionSort(List<Double> bucket) {
        for (int i = 1; i < bucket.size(); i++) {
            double key = bucket.get(i);
            int j = i - 1;
            while (j >= 0 && bucket.get(j) > key) {
                bucket.set(j + 1, bucket.get(j));
                j--;
            }
            bucket.set(j + 1, key);
        }
    }

    static double[] bucketSort(double[] arr, int numBuckets) {
        List<List<Double>> buckets = new ArrayList<>();
        for (int i = 0; i < numBuckets; i++) {
            buckets.add(new ArrayList<>());
        }
        for (double num : arr) {
            int idx = (int) (num * numBuckets);
            if (idx >= numBuckets) idx = numBuckets - 1;
            buckets.get(idx).add(num);
        }
        double[] result = new double[arr.length];
        int pos = 0;
        for (List<Double> bucket : buckets) {
            insertionSort(bucket);
            for (double num : bucket) {
                result[pos++] = num;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[] arr = {4, 2, 2, 8, 3, 3, 1};
        StringBuilder sb = new StringBuilder();
        for (int v : countingSort(arr)) sb.append(v).append(" ");
        System.out.println(sb);
        sb = new StringBuilder();
        for (int v : countingSortStable(arr, 8)) sb.append(v).append(" ");
        System.out.println(sb);
        int[] nums = {170, 45, 75, 90, 802, 24, 2, 66};
        sb = new StringBuilder();
        for (int v : radixSort(nums)) sb.append(v).append(" ");
        System.out.println(sb);
        double[] vals = {0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68};
        sb = new StringBuilder();
        for (double v : bucketSort(vals, 5)) sb.append(v).append(" ");
        System.out.println(sb);
    }
}
```

**python**

```python
def counting_sort(arr):
    if not arr:
        return []
    max_val = max(arr)
    count = [0] * (max_val + 1)
    for num in arr:
        count[num] += 1
    output = []
    for val in range(max_val + 1):
        output.extend([val] * count[val])
    return output


def counting_sort_stable(arr, max_val):
    count = [0] * (max_val + 1)
    output = [0] * len(arr)
    for num in arr:
        count[num] += 1
    for i in range(1, max_val + 1):
        count[i] += count[i - 1]
    for i in range(len(arr) - 1, -1, -1):
        num = arr[i]
        output[count[num] - 1] = num
        count[num] -= 1
    return output


def counting_sort_by_digit(arr, place):
    count = [0] * 10
    output = [0] * len(arr)
    for num in arr:
        count[(num // place) % 10] += 1
    for i in range(1, 10):
        count[i] += count[i - 1]
    for i in range(len(arr) - 1, -1, -1):
        digit = (arr[i] // place) % 10
        output[count[digit] - 1] = arr[i]
        count[digit] -= 1
    return output


def radix_sort(arr):
    if not arr:
        return arr
    max_val = max(arr)
    place = 1
    while max_val // place > 0:
        arr = counting_sort_by_digit(arr, place)
        place *= 10
    return arr


def insertion_sort(bucket):
    for i in range(1, len(bucket)):
        key = bucket[i]
        j = i - 1
        while j >= 0 and bucket[j] > key:
            bucket[j + 1] = bucket[j]
            j -= 1
        bucket[j + 1] = key


def bucket_sort(arr, num_buckets):
    buckets = [[] for _ in range(num_buckets)]
    for num in arr:
        idx = int(num * num_buckets)
        if idx >= num_buckets:
            idx = num_buckets - 1
        buckets[idx].append(num)
    result = []
    for bucket in buckets:
        insertion_sort(bucket)
        result.extend(bucket)
    return result


if __name__ == "__main__":
    arr = [4, 2, 2, 8, 3, 3, 1]
    print(" ".join(map(str, counting_sort(arr))))
    print(" ".join(map(str, counting_sort_stable(arr, 8))))
    nums = [170, 45, 75, 90, 802, 24, 2, 66]
    print(" ".join(map(str, radix_sort(nums))))
    vals = [0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68]
    print(" ".join(map(str, bucket_sort(vals, 5))))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    static int[] CountingSort(int[] arr)
    {
        if (arr.Length == 0) return new int[0];
        int maxVal = arr.Max();
        int[] count = new int[maxVal + 1];
        foreach (int num in arr)
        {
            count[num]++;
        }
        int[] output = new int[arr.Length];
        int pos = 0;
        for (int val = 0; val <= maxVal; val++)
        {
            for (int c = 0; c < count[val]; c++)
            {
                output[pos++] = val;
            }
        }
        return output;
    }

    static int[] CountingSortStable(int[] arr, int maxVal)
    {
        int[] count = new int[maxVal + 1];
        int[] output = new int[arr.Length];
        foreach (int num in arr)
        {
            count[num]++;
        }
        for (int i = 1; i <= maxVal; i++)
        {
            count[i] += count[i - 1];
        }
        for (int i = arr.Length - 1; i >= 0; i--)
        {
            int num = arr[i];
            output[count[num] - 1] = num;
            count[num]--;
        }
        return output;
    }

    static int[] CountingSortByDigit(int[] arr, int place)
    {
        int[] count = new int[10];
        int[] output = new int[arr.Length];
        foreach (int num in arr)
        {
            count[(num / place) % 10]++;
        }
        for (int i = 1; i < 10; i++)
        {
            count[i] += count[i - 1];
        }
        for (int i = arr.Length - 1; i >= 0; i--)
        {
            int digit = (arr[i] / place) % 10;
            output[count[digit] - 1] = arr[i];
            count[digit]--;
        }
        return output;
    }

    static int[] RadixSort(int[] arr)
    {
        if (arr.Length == 0) return arr;
        int maxVal = arr.Max();
        for (int place = 1; maxVal / place > 0; place *= 10)
        {
            arr = CountingSortByDigit(arr, place);
        }
        return arr;
    }

    static void InsertionSort(List<double> bucket)
    {
        for (int i = 1; i < bucket.Count; i++)
        {
            double key = bucket[i];
            int j = i - 1;
            while (j >= 0 && bucket[j] > key)
            {
                bucket[j + 1] = bucket[j];
                j--;
            }
            bucket[j + 1] = key;
        }
    }

    static double[] BucketSort(double[] arr, int numBuckets)
    {
        var buckets = new List<List<double>>();
        for (int i = 0; i < numBuckets; i++)
        {
            buckets.Add(new List<double>());
        }
        foreach (double num in arr)
        {
            int idx = (int)(num * numBuckets);
            if (idx >= numBuckets) idx = numBuckets - 1;
            buckets[idx].Add(num);
        }
        var result = new List<double>();
        foreach (var bucket in buckets)
        {
            InsertionSort(bucket);
            result.AddRange(bucket);
        }
        return result.ToArray();
    }

    static void Main()
    {
        int[] arr = { 4, 2, 2, 8, 3, 3, 1 };
        Console.WriteLine(string.Join(" ", CountingSort(arr)));
        Console.WriteLine(string.Join(" ", CountingSortStable(arr, 8)));
        int[] nums = { 170, 45, 75, 90, 802, 24, 2, 66 };
        Console.WriteLine(string.Join(" ", RadixSort(nums)));
        double[] vals = { 0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68 };
        double[] sortedVals = BucketSort(vals, 5);
        Console.WriteLine(string.Join(" ", sortedVals.Select(v => v.ToString(CultureInfo.InvariantCulture))));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func countingSort(arr []int) []int {
	if len(arr) == 0 {
		return []int{}
	}
	maxVal := arr[0]
	for _, num := range arr {
		if num > maxVal {
			maxVal = num
		}
	}
	count := make([]int, maxVal+1)
	for _, num := range arr {
		count[num]++
	}
	output := make([]int, 0, len(arr))
	for val := 0; val <= maxVal; val++ {
		for c := 0; c < count[val]; c++ {
			output = append(output, val)
		}
	}
	return output
}

func countingSortStable(arr []int, maxVal int) []int {
	count := make([]int, maxVal+1)
	output := make([]int, len(arr))
	for _, num := range arr {
		count[num]++
	}
	for i := 1; i <= maxVal; i++ {
		count[i] += count[i-1]
	}
	for i := len(arr) - 1; i >= 0; i-- {
		num := arr[i]
		output[count[num]-1] = num
		count[num]--
	}
	return output
}

func countingSortByDigit(arr []int, place int) []int {
	count := make([]int, 10)
	output := make([]int, len(arr))
	for _, num := range arr {
		count[(num/place)%10]++
	}
	for i := 1; i < 10; i++ {
		count[i] += count[i-1]
	}
	for i := len(arr) - 1; i >= 0; i-- {
		digit := (arr[i] / place) % 10
		output[count[digit]-1] = arr[i]
		count[digit]--
	}
	return output
}

func radixSort(arr []int) []int {
	if len(arr) == 0 {
		return arr
	}
	maxVal := arr[0]
	for _, num := range arr {
		if num > maxVal {
			maxVal = num
		}
	}
	for place := 1; maxVal/place > 0; place *= 10 {
		arr = countingSortByDigit(arr, place)
	}
	return arr
}

func insertionSort(bucket []float64) {
	for i := 1; i < len(bucket); i++ {
		key := bucket[i]
		j := i - 1
		for j >= 0 && bucket[j] > key {
			bucket[j+1] = bucket[j]
			j--
		}
		bucket[j+1] = key
	}
}

func bucketSort(arr []float64, numBuckets int) []float64 {
	buckets := make([][]float64, numBuckets)
	for _, num := range arr {
		idx := int(num * float64(numBuckets))
		if idx >= numBuckets {
			idx = numBuckets - 1
		}
		buckets[idx] = append(buckets[idx], num)
	}
	result := make([]float64, 0, len(arr))
	for _, bucket := range buckets {
		insertionSort(bucket)
		result = append(result, bucket...)
	}
	return result
}

func joinInts(values []int) string {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = fmt.Sprint(v)
	}
	return strings.Join(parts, " ")
}

func main() {
	arr := []int{4, 2, 2, 8, 3, 3, 1}
	fmt.Println(joinInts(countingSort(arr)))
	fmt.Println(joinInts(countingSortStable(arr, 8)))
	nums := []int{170, 45, 75, 90, 802, 24, 2, 66}
	fmt.Println(joinInts(radixSort(nums)))
	vals := []float64{0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68}
	parts := make([]string, 0, len(vals))
	for _, v := range bucketSort(vals, 5) {
		parts = append(parts, fmt.Sprint(v))
	}
	fmt.Println(strings.Join(parts, " "))
}
```

The output is 1 2 2 3 3 4 8 twice, then 2 24 45 66 75 90 170 802, then the ten decimals in sorted order.

- `count[num]++` uses the value as an index. This one line is the whole idea of counting.
- `count[i] += count[i - 1]` turns the counts into prefix sums. After it `count[v]` is the number of values ≤ v.
- The placing loop runs from the last index down to 0. That right to left order is what keeps the sort stable.
- `(num / place) % 10` takes one digit. `place` is 1, 10 and 100 in the three passes. The loop stops when `maxVal / place` becomes 0.
- In `bucketSort` the index is the whole part of `num × numBuckets`. The check `idx >= numBuckets` catches a value of exactly 1.0, which would point past the last bucket.

## 8. Time and Space Complexity

Here n is the number of elements and k is the size of the count array. In our code k is the largest value + 1. d is the number of digits in the largest value and b is the base, which is 10 for decimal digits. m is the number of buckets.

| Algorithm | Time | Space | Why |
|---|---|---|---|
| Counting Sort | O(n + k) | O(n + k) | one pass over n values and one over k counts |
| Radix Sort | O(d × (n + b)) | O(n + b) | d passes of Counting Sort with b = 10 slots |
| Bucket Sort, average | O(n + m) | O(n + m) | evenly spread values, few in each bucket |
| Bucket Sort, worst | O(n²) | O(n + m) | all values in one bucket, Insertion Sort on n |
| Merge Sort, for comparison | O(n log n) | O(n) | the comparison limit |

Counting Sort is linear only when k is not much bigger than n. Sorting 100 numbers with values up to 1,000,000 needs a count array of a million slots. Merge Sort would be faster there.

For Radix Sort b is fixed at 10, so the time is O(d × n). When d is small and fixed, such as 10 digits for a phone number, this grows linearly with n.

Bucket Sort reaches O(n + m) only when values are spread evenly. With m close to n each bucket holds about one value.

### A Real Size Example

Take 10 million phone numbers with 10 digits each. Radix Sort makes 10 passes over 10 million numbers, which is about 100 million digit steps. Merge Sort needs about 10 million × 23 ≈ 230 million comparisons, because log₂ 10,000,000 ≈ 23.

Each step is a different kind of work, so this is not an exact speed ratio. It does show why Radix Sort wins on large inputs with short fixed length keys.

| Property | Counting Sort | Radix Sort | Bucket Sort |
|---|---|---|---|
| Stable | Yes, prefix sum version | Yes | Yes, with Insertion Sort |
| In place | No | No | No |
| Works on | integers in a small range | integers, fixed length keys | decimals in a known range |
| Key condition | small range k | few digits d | even spread |

## 9. Common Mistakes

These are the bugs beginners hit most often with these sorts.

- **Counting Sort on a huge range.** Values up to 10⁹ need a count array of 10⁹ slots. Fix: check that k is close to n. If not, use Radix Sort or a comparison sort.
- **Negative numbers used as indices.** `count[-3]` crashes or reads the wrong memory. Fix: subtract the minimum from every value so the smallest maps to index 0. Add it back when writing the output.
- **Placing left to right in the stable version.** Walking `arr` forward while filling each block from its right end reverses equal values. Fix: always loop from the last index down to 0.
- **Starting Radix Sort from the highest digit.** The version in this doc only works from the ones digit upward. Fix: start with `place = 1` and multiply by 10 after each pass.
- **An unstable sort inside Radix Sort.** If a pass shuffles ties, the earlier passes are wasted. Fix: use the prefix sum Counting Sort for every pass.
- **Bucket index out of range.** A value of exactly 1.0 gives index `numBuckets`. Fix: clamp it to `numBuckets - 1` and make sure the inputs really lie in the range.

## 10. When To Use It

Look for these signals in the problem statement.

- The values are integers in a small known range, such as marks 0 to 100 or lowercase letters a to z.
- The problem asks for O(n) time and the input is integers. That hints at counting or radix.
- The keys have a fixed length, like 10 digit phone numbers or 6 digit PIN codes.
- The values are decimals spread evenly over a known range, such as random numbers between 0 and 1.
- You need a stable sort on a small integer key, for example records by marks with ties kept in roll number order.

![Decision chart. Integer keys in a small range lead to Counting Sort. Otherwise integers or fixed length keys with few digits lead to Radix Sort. Otherwise evenly spread values over a known range lead to Bucket Sort. Otherwise use a comparison sort](images/sorting-non-comparison/13-when-to-use-d90d2d67.png)

*A quick way to pick the right sort.*

### Classic Problems

- Sort Colors, LeetCode 75 (counting with only 3 values)
- Maximum Gap, LeetCode 164 (buckets or radix to stay O(n))
- Top K Frequent Elements, LeetCode 347 (buckets indexed by frequency)
- Sort Characters By Frequency, LeetCode 451 (buckets indexed by count)
- H-Index, LeetCode 274 (counting with citations capped at n)

## 11. Key Takeaways

- Comparison sorts cannot beat O(n log n), because each yes or no answer at best halves the possible orders.
- Non-comparison sorts use the value as an index. They run in linear time when the data fits their condition.
- Counting Sort counts each value and takes O(n + k) time. It needs a small range k.
- Prefix sums and a right to left placing loop make Counting Sort stable.
- Radix Sort runs a stable Counting Sort on each digit from lowest to highest in O(d × (n + b)) time.
- Bucket Sort splits a known range into equal buckets. It averages O(n + m) on evenly spread data but drops to O(n²) when everything lands in one bucket.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Maximum Gap (Bucket Sort)](https://leetcode.com/problems/maximum-gap/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/maximum-gap.md) |
| 2 | [Maximum Gap](https://leetcode.com/problems/maximum-gap/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/maximum-gap.md) |
| 3 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/sort-colors.md) |
