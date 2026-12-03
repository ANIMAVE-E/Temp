# Query Becomes Extremely Slow With Realistic Data

*Level 2: Hidden Backend Bugs* · Tags: Performance, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/query-becomes-extremely-slow-with-realistic-data

**The Query That Works Until Production**

> Fine on 10 records in a test, times out on the kind of volume production actually sees.

🕒 *Tuesday, 2:45 PM*

*The endpoint that always worked in staging now times out in production.*

QA never saw a problem, their test data has a dozen records in it. The moment this shipped to production, where the real table has six figures of rows, the endpoint started timing out under load and paging on-call. Nobody changed the logic, nothing crashed, countPairsWithSum() just never finishes when the input actually looks like production data instead of a handful of test fixtures.

### Contract

- countPairsWithSum(numbers, target) returns how many pairs of numbers (by position, not value) sum to exactly target.
- It must return the exact same count no matter how large the input is, correctness does not change with size.
- It must finish within the time limit even for a large, realistic-sized input, not just the small examples.

### Input

One line: "n target seed". n numbers are generated deterministically from seed (you don't need to know how, the generator is already provided and correct).

### Output

One line: the number of pairs whose values sum to target.

### Sample

```json
{
  "stdin": "10 500 7\n",
  "expected": "0"
}
```

### Sample explanation

With only 10 generated numbers, brute-force checking every pair is fast enough that a slow solution and a fast solution look identical, the real problem only shows up at realistic scale.

### Starter code: javascript

```javascript
function generate(n, seed) {
  let state = seed >>> 0;
  const arr = [];
  for (let i = 0; i < n; i++) {
    state = (Math.imul(state, 1103515245) + 12345) >>> 0;
    arr.push(state % 1000);
  }
  return arr;
}

function countPairsWithSum(numbers, target) {
  let count = 0;
  for (let i = 0; i < numbers.length; i++) {
    for (let j = i + 1; j < numbers.length; j++) {
      if (numbers[i] + numbers[j] === target) count++;
    }
  }
  return count;
}

function main() {
  const [n, target, seed] = require('fs').readFileSync(0, 'utf8').trim().split(' ').map(Number);
  const numbers = generate(n, seed);
  console.log(countPairsWithSum(numbers, target));
}
main();

```

### Starter code: python

```python
import sys


def generate(n, seed):
    state = seed & 0xFFFFFFFF
    arr = []
    for _ in range(n):
        state = (state * 1103515245 + 12345) & 0xFFFFFFFF
        arr.append(state % 1000)
    return arr


def count_pairs_with_sum(numbers, target):
    count = 0
    for i in range(len(numbers)):
        for j in range(i + 1, len(numbers)):
            if numbers[i] + numbers[j] == target:
                count += 1
    return count


def main():
    n, target, seed = map(int, sys.stdin.read().strip().split(' '))
    numbers = generate(n, seed)
    print(count_pairs_with_sum(numbers, target))

main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  static int[] generate(int n, long seed) {
    long state = seed & 0xFFFFFFFFL;
    int[] arr = new int[n];
    for (int i = 0; i < n; i++) {
      state = (state * 1103515245L + 12345L) & 0xFFFFFFFFL;
      arr[i] = (int) (state % 1000);
    }
    return arr;
  }

  static int countPairsWithSum(int[] numbers, int target) {
    int count = 0;
    for (int i = 0; i < numbers.length; i++) {
      for (int j = i + 1; j < numbers.length; j++) {
        if (numbers[i] + numbers[j] == target) count++;
      }
    }
    return count;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int n = Integer.parseInt(parts[0]);
    int target = Integer.parseInt(parts[1]);
    long seed = Long.parseLong(parts[2]);
    int[] numbers = generate(n, seed);
    System.out.println(countPairsWithSum(numbers, target));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <cstdint>

std::vector<int> generateNums(int n, uint32_t seed) {
    uint32_t state = seed;
    std::vector<int> arr;
    arr.reserve(n);
    for (int i = 0; i < n; i++) {
        state = state * 1103515245u + 12345u;
        arr.push_back((int)(state % 1000));
    }
    return arr;
}

int countPairsWithSum(const std::vector<int>& numbers, int target) {
    int count = 0;
    for (size_t i = 0; i < numbers.size(); i++) {
        for (size_t j = i + 1; j < numbers.size(); j++) {
            if (numbers[i] + numbers[j] == target) count++;
        }
    }
    return count;
}

int main() {
    int n, target;
    long long seed;
    std::cin >> n >> target >> seed;
    auto numbers = generateNums(n, (uint32_t)seed);
    std::cout << countPairsWithSum(numbers, target) << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
100 600 99

```

Expected:

```
2
```

**Test 2**

Input:

```
400000 500 42

```

Expected:

```
40421833
```
