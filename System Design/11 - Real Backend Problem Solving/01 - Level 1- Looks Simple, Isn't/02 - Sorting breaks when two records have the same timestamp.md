# Incorrect Sorting

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/incorrect-sorting

**The Response That Changes Every Time**

> Transaction IDs sort as strings instead of numbers, so 10 comes before 2.

🕒 *Monday, 10:02 AM*

*It is not 3 AM this time. It is worse: it is a live demo.*

You are walking the whole engineering org through the new transactions dashboard on the Monday
        standup call, coffee finally kicking in, when someone unmutes and asks "why is transaction 10 showing up
        before transaction 2?" The call goes quiet. You pull up the code sharing your own screen, and you can
        already feel your face turning red. Something in sortTransactionIds() is putting the list in the wrong
        order. Fix it before someone screenshots it for the group chat.

### Contract

- Input IDs are non-negative integers, given as strings, and may repeat.
- Output must list every input ID exactly once each, duplicates preserved, in true ascending numeric order.
- Numeric order means 2 < 4 < 10 < 33, not string order.

### Input

One line: space-separated transaction IDs (non-negative integers, may repeat).

### Output

One line: the same IDs, space-separated, in ascending numeric order.

### Sample

```json
{
  "stdin": "10 2 33 4\n",
  "expected": "2 4 10 33"
}
```

### Sample explanation

Numerically, the correct order is 2 < 4 < 10 < 33.

### Starter code: javascript

```javascript
function sortTransactionIds(ids) {
  return ids.sort();
}

const input = require('fs').readFileSync(0, 'utf8').trim();
const ids = input.split(' ');
console.log(sortTransactionIds(ids).join(' '));

```

### Starter code: python

```python
import sys

def sort_transaction_ids(ids):
    return sorted(ids)

def main():
    line = sys.stdin.readline().strip()
    ids = line.split(' ')
    print(' '.join(sort_transaction_ids(ids)))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static String[] sortTransactionIds(String[] ids) {
    Arrays.sort(ids);
    return ids;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String line = br.readLine().trim();
    String[] ids = line.split(" ");
    String[] sorted = sortTransactionIds(ids);
    System.out.println(String.join(" ", sorted));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

vector<string> sortTransactionIds(vector<string> ids) {
    sort(ids.begin(), ids.end());
    return ids;
}

int main() {
    string line;
    getline(cin, line);
    stringstream ss(line);
    vector<string> ids;
    string tok;
    while (ss >> tok) ids.push_back(tok);
    vector<string> sorted = sortTransactionIds(ids);
    for (size_t i = 0; i < sorted.size(); i++) {
        cout << sorted[i];
        if (i + 1 < sorted.size()) cout << " ";
    }
    cout << endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
100 9 21 3 40

```

Expected:

```
3 9 21 40 100
```

**Test 2**

Input:

```
5 5 5

```

Expected:

```
5 5 5
```
