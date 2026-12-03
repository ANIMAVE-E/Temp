# Message Is Delivered Again

*Level 4: Production Nightmare* · Tags: Distributed Systems, Idempotency · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/message-is-delivered-again

**The Consumer That Processes Everything Twice**

🕒 *Thursday, 10:30 AM*

*A message from an hour ago just got redelivered. The consumer treated it like it had never seen it before.*

Deduplication is in place and working, right up until a message that was processed a while ago gets redelivered after a lot of OTHER traffic has gone through in between. By the time it comes back around, the consumer has apparently "forgotten" it ever saw that message ID.

### Contract

- DedupTracker.markSeen(id) must remember a message ID for as long as that message could possibly be redelivered, there's no safe point at which it's OK to forget.
- DedupTracker.has(id) must return true for ANY previously seen ID, no matter how many other messages were processed in between.
- A bounded tracking window that evicts old entries must never be used for durable deduplication, since a late redelivery can always fall outside any finite window.

### Input

First line: a window size hint (irrelevant to a correct implementation). Second line: number of deliveries, n. Next n lines: "messageId amount".

### Output

Two lines: the final balance, then every delivery's result (PROCESSED or DUPLICATE), comma-separated.

### Sample

```json
{
  "stdin": "2\n4\nmsgA 10\nmsgB 20\nmsgC 30\nmsgA 10\n",
  "expected": "60\nPROCESSED,PROCESSED,PROCESSED,DUPLICATE"
}
```

### Sample explanation

msgA is processed first, then two other messages come through, then msgA is redelivered. It must still be recognized as a duplicate, three messages later is not far enough to forget it.

### Starter code: javascript

```javascript
// The consumer tracks which message IDs it has already processed to
// reject duplicates.
// BUG: only remembers the most recent `windowSize` message IDs and
// evicts older ones, so a message that gets redelivered after enough
// OTHER messages have gone through in between falls outside the window
// and is no longer recognized as a duplicate.
class DedupTracker {
  constructor(windowSize) {
    this.windowSize = windowSize;
    this.seen = [];
  }

  has(id) {
    return this.seen.includes(id);
  }

  markSeen(id) {
    this.seen.push(id);
    if (this.seen.length > this.windowSize) {
      this.seen.shift();
    }
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const windowSize = parseInt(lines[0], 10);
  const n = parseInt(lines[1], 10);
  const tracker = new DedupTracker(windowSize);
  let balance = 0;
  const results = [];
  for (let i = 0; i < n; i++) {
    const [messageId, amount] = lines[2 + i].split(' ');
    if (tracker.has(messageId)) {
      results.push('DUPLICATE');
      continue;
    }
    balance += Number(amount);
    tracker.markSeen(messageId);
    results.push('PROCESSED');
  }
  console.log(balance);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


class DedupTracker:
    def __init__(self, window_size):
        self.window_size = window_size
        self.seen = []

    def has(self, msg_id):
        return msg_id in self.seen

    def mark_seen(self, msg_id):
        self.seen.append(msg_id)
        if len(self.seen) > self.window_size:
            self.seen.pop(0)


def main():
    lines = sys.stdin.read().strip().split('\n')
    window_size = int(lines[0])
    n = int(lines[1])
    tracker = DedupTracker(window_size)
    balance = 0
    results = []
    for i in range(n):
        message_id, amount = lines[2 + i].split(' ')
        if tracker.has(message_id):
            results.append('DUPLICATE')
            continue
        balance += int(amount)
        tracker.mark_seen(message_id)
        results.append('PROCESSED')
    print(balance)
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static int windowSize;
  static LinkedList<String> seen = new LinkedList<>();

  static boolean has(String id) { return seen.contains(id); }

  static void markSeen(String id) {
    seen.addLast(id);
    if (seen.size() > windowSize) seen.removeFirst();
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    windowSize = Integer.parseInt(br.readLine().trim());
    int n = Integer.parseInt(br.readLine().trim());
    int balance = 0;
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      String messageId = parts[0];
      int amount = Integer.parseInt(parts[1]);
      if (has(messageId)) {
        results.add("DUPLICATE");
        continue;
      }
      balance += amount;
      markSeen(messageId);
      results.add("PROCESSED");
    }
    System.out.println(balance);
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <deque>
#include <algorithm>

int main() {
    int windowSize, n;
    std::cin >> windowSize >> n;
    std::deque<std::string> seen;
    int balance = 0;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string messageId; int amount;
        std::cin >> messageId >> amount;
        bool found = std::find(seen.begin(), seen.end(), messageId) != seen.end();
        if (found) {
            results.push_back("DUPLICATE");
            continue;
        }
        balance += amount;
        seen.push_back(messageId);
        if ((int)seen.size() > windowSize) seen.pop_front();
        results.push_back("PROCESSED");
    }
    std::cout << balance << std::endl;
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1
3
x 5
y 5
x 5

```

Expected:

```
10
PROCESSED,PROCESSED,DUPLICATE
```

**Test 2**

Input:

```
5
2
solo 100
solo 100

```

Expected:

```
100
PROCESSED,DUPLICATE
```
