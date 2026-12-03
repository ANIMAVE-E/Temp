# Consumer Crashes Before Acknowledgement

*Level 4: Production Nightmare* · Tags: Distributed Systems, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/consumer-crashes-before-acknowledgement

**The Consumer That Processes Everything Twice**

🕒 *Thursday, 10:00 AM*

*A credit that should have gone through never did. And it never will, no matter how many times the message gets redelivered.*

A worker process crashed mid-message, nothing unusual, that's exactly what redelivery exists to handle. But the credit that message was supposed to apply never happened, not on the crash, not on any of the retries afterward. Every redelivery of that message gets silently swallowed as if it had already succeeded.

### Contract

- processMessage(state, messageId, amount) must apply the message's effect and mark it done in that order, effect first.
- A message must only be marked done AFTER its effect has actually been applied, never before.
- If processing crashes before the effect is applied, the message must NOT be marked done, so a later redelivery of the same messageId gets a real chance to apply the effect.
- A message that already has its effect applied and is marked done must be recognized as a duplicate on redelivery and skipped.

### Input

First line: number of deliveries, n. Next n lines: "messageId amount crashes" (1 if this delivery crashes before applying the effect, 0 if it completes normally).

### Output

Two lines: the final balance, then every delivery's result (CRASHED, PROCESSED, or DUPLICATE), comma-separated.

### Sample

```json
{
  "stdin": "2\nmsg1 50 1\nmsg1 50 0\n",
  "expected": "50\nCRASHED,PROCESSED"
}
```

### Sample explanation

The first delivery of msg1 crashes before applying its effect, so it must NOT be marked done. The redelivery must get a real chance to apply the credit.

### Starter code: javascript

```javascript
// A consumer marks a message as "in progress" while it's being worked on,
// then acknowledges it (removing the in-progress marker and recording it
// as done) once processing finishes.
// BUG: marks a message as fully done BEFORE actually applying its effect,
// so if the process crashes right after marking it done but before the
// effect is applied, the effect is silently lost forever, the message
// looks processed but nothing actually happened.
function processMessage(state, messageId, amount, crashBeforeEffect) {
  if (state.done.has(messageId)) return 'DUPLICATE';
  state.done.add(messageId);
  if (crashBeforeEffect) {
    return 'CRASHED';
  }
  state.balance += amount;
  return 'PROCESSED';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const state = { balance: 0, done: new Set() };
  const results = [];
  for (let i = 0; i < n; i++) {
    const [messageId, amount, crashStr] = lines[1 + i].split(' ');
    results.push(processMessage(state, messageId, Number(amount), crashStr === '1'));
  }
  console.log(state.balance);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


def process_message(state, message_id, amount, crash_before_effect):
    if message_id in state['done']:
        return 'DUPLICATE'
    state['done'].add(message_id)
    if crash_before_effect:
        return 'CRASHED'
    state['balance'] += amount
    return 'PROCESSED'


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    state = {'balance': 0, 'done': set()}
    results = []
    for i in range(n):
        message_id, amount, crash_str = lines[1 + i].split(' ')
        results.append(process_message(state, message_id, int(amount), crash_str == '1'))
    print(state['balance'])
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    int balance = 0;
    Set<String> done = new HashSet<>();
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      String messageId = parts[0];
      int amount = Integer.parseInt(parts[1]);
      boolean crash = parts[2].equals("1");
      if (done.contains(messageId)) {
        results.add("DUPLICATE");
        continue;
      }
      done.add(messageId);
      if (crash) {
        results.add("CRASHED");
        continue;
      }
      balance += amount;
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
#include <set>

int main() {
    int n;
    std::cin >> n;
    int balance = 0;
    std::set<std::string> done;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string messageId; int amount, crash;
        std::cin >> messageId >> amount >> crash;
        if (done.count(messageId)) {
            results.push_back("DUPLICATE");
            continue;
        }
        done.insert(messageId);
        if (crash == 1) {
            results.push_back("CRASHED");
            continue;
        }
        balance += amount;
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
3
a 10 1
a 10 1
a 10 0

```

Expected:

```
10
CRASHED,CRASHED,PROCESSED
```

**Test 2**

Input:

```
1
x 20 0

```

Expected:

```
20
PROCESSED
```
