# API Returns Different Results Depending on Database Order

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/api-returns-different-results-depending-on-database-order

**The Response That Changes Every Time**

> Two servers reading the same leaderboard in different physical order return different top-K lists for a tie.

🕒 *Wednesday, 3:15 PM*

*The same leaderboard request returns two different top-3 lists.*

QA files a bug: hitting /leaderboard/top twice, seconds apart, with nobody's score changing in between, returns two different sets of winners. Ops eventually traces it to which read replica answered the request, the underlying rows are identical, just physically stored in a different order on each replica. Somewhere in getTopK(), whatever decides who wins a tie is quietly depending on that storage order instead of anything about the records themselves.

### Contract

- getTopK(records, k) returns the ids of the k records with the highest score, highest first.
- When two or more records share the same score, the one with the smaller id must always rank higher, with no exceptions.
- Calling getTopK on the exact same set of records must return the exact same result every time, no matter what order the records were passed in.
- Records with strictly different scores are ordered by score alone, the tie rule only matters between equal scores.

### Input

Line 1: k.
Line 2: m, the number of records. Next m lines: "id score" pairs, one ordering of the records. Next m lines: "id score" pairs again, the exact same records, in a different order.

### Output

Line 1: the top-k ids for the first ordering, space-separated.
Line 2: the top-k ids for the second ordering, space-separated. Both lines must be identical.

### Sample

```json
{
  "stdin": "3\n6\n5 10\n2 10\n8 9\n1 10\n3 7\n9 10\n9 10\n1 10\n3 7\n2 10\n8 9\n5 10\n",
  "expected": "1 2 5\n1 2 5"
}
```

### Sample explanation

Four records tie at score 10 (ids 1, 2, 5, 9). The correct top-3 breaks that tie by smallest id, giving 1 2 5, for both orderings of the same data.

### Starter code: javascript

```javascript
function getTopK(records, k) {
  const sorted = records.slice().sort((a, b) => b.score - a.score);
  return sorted.slice(0, k).map(r => r.id);
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  let idx = 0;
  const k = parseInt(input[idx++], 10);
  const m = parseInt(input[idx++], 10);
  const recordsA = [];
  for (let i = 0; i < m; i++) {
    const [id, score] = input[idx++].split(' ').map(Number);
    recordsA.push({ id, score });
  }
  const recordsB = [];
  for (let i = 0; i < m; i++) {
    const [id, score] = input[idx++].split(' ').map(Number);
    recordsB.push({ id, score });
  }
  console.log(getTopK(recordsA, k).join(' '));
  console.log(getTopK(recordsB, k).join(' '));
}

main();

```

### Starter code: python

```python
import sys


def get_top_k(records, k):
    sorted_records = sorted(records, key=lambda r: -r[1])
    return [r[0] for r in sorted_records[:k]]


def main():
    data = sys.stdin.read().strip().split('\n')
    idx = 0
    k = int(data[idx]); idx += 1
    m = int(data[idx]); idx += 1
    records_a = []
    for _ in range(m):
        rid, score = data[idx].split(' '); idx += 1
        records_a.append((int(rid), int(score)))
    records_b = []
    for _ in range(m):
        rid, score = data[idx].split(' '); idx += 1
        records_b.append((int(rid), int(score)))
    print(' '.join(str(x) for x in get_top_k(records_a, k)))
    print(' '.join(str(x) for x in get_top_k(records_b, k)))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static List<Integer> getTopK(List<int[]> records, int k) {
    List<int[]> sorted = new ArrayList<>(records);
    sorted.sort((a, b) -> b[1] - a[1]);
    List<Integer> result = new ArrayList<>();
    for (int i = 0; i < Math.min(k, sorted.size()); i++) result.add(sorted.get(i)[0]);
    return result;
  }

  static List<int[]> readRecords(BufferedReader br, int m) throws IOException {
    List<int[]> records = new ArrayList<>();
    for (int i = 0; i < m; i++) {
      String[] parts = br.readLine().trim().split(" ");
      records.add(new int[]{Integer.parseInt(parts[0]), Integer.parseInt(parts[1])});
    }
    return records;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int k = Integer.parseInt(br.readLine().trim());
    int m = Integer.parseInt(br.readLine().trim());
    List<int[]> a = readRecords(br, m);
    List<int[]> b = readRecords(br, m);
    List<String> aStr = new ArrayList<>();
    for (int v : getTopK(a, k)) aStr.add(String.valueOf(v));
    List<String> bStr = new ArrayList<>();
    for (int v : getTopK(b, k)) bStr.add(String.valueOf(v));
    System.out.println(String.join(" ", aStr));
    System.out.println(String.join(" ", bStr));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <vector>
#include <algorithm>

std::vector<int> getTopK(std::vector<std::pair<int,int>> records, int k) {
    std::stable_sort(records.begin(), records.end(), [](const auto& a, const auto& b) {
        return a.second > b.second;
    });
    std::vector<int> result;
    for (int i = 0; i < std::min(k, (int)records.size()); i++) result.push_back(records[i].first);
    return result;
}

std::vector<std::pair<int,int>> readRecords(int m) {
    std::vector<std::pair<int,int>> records;
    for (int i = 0; i < m; i++) {
        int id, score;
        std::cin >> id >> score;
        records.push_back({id, score});
    }
    return records;
}

void printVec(const std::vector<int>& v) {
    for (size_t i = 0; i < v.size(); i++) {
        std::cout << v[i];
        if (i + 1 < v.size()) std::cout << " ";
    }
    std::cout << std::endl;
}

int main() {
    int k, m;
    std::cin >> k >> m;
    auto a = readRecords(m);
    auto b = readRecords(m);
    printVec(getTopK(a, k));
    printVec(getTopK(b, k));
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
2
4
1 50
2 40
3 30
4 20
4 20
3 30
2 40
1 50

```

Expected:

```
1 2
1 2
```

**Test 2**

Input:

```
2
5
10 100
20 100
30 100
40 100
50 100
50 100
40 100
30 100
20 100
10 100

```

Expected:

```
10 20
10 20
```
