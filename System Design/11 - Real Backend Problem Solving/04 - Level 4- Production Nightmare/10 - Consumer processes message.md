# Consumer Processes Message

*Level 4: Production Nightmare* · Tags: Distributed Systems, Idempotency · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/consumer-processes-message

**The Consumer That Processes Everything Twice**

🕒 *Thursday, 9:00 AM*

*The queue guarantees at-least-once delivery. The consumer was written like it guarantees exactly-once.*

A batch of account credits ran through the message queue overnight, and this morning several balances are noticeably higher than they should be. The queue did exactly what it promises, at-least-once delivery, no message was ever silently dropped. It also, as expected, occasionally delivered the same message more than once.

### Contract

- processMessage(state, messageId, amount) must apply a message's effect (crediting amount) only the FIRST time a given messageId is seen.
- A message whose ID has already been processed must return DUPLICATE and leave the balance unchanged.
- The final balance must equal the sum of amounts from only the distinct messageIds seen, regardless of how many times any individual message was redelivered.

### Input

First line: number of message deliveries, n. Next n lines: "messageId amount", in delivery order (the same messageId may appear more than once).

### Output

Two lines: the final balance, then every delivery's result (PROCESSED or DUPLICATE), comma-separated.

### Sample

```json
{
  "stdin": "2\nmsg1 50\nmsg1 50\n",
  "expected": "50\nPROCESSED,DUPLICATE"
}
```

### Sample explanation

msg1 is delivered twice, at-least-once delivery redelivering it. Only the first delivery may apply the credit.

### Starter code: javascript

```javascript
// A message queue guarantees at-least-once delivery, the same message can
// arrive more than once. The consumer's job is to make processing
// idempotent on top of that.
// BUG: applies the message's effect every time it's delivered, with no
// tracking of which message IDs have already been processed, so a
// redelivered message (which at-least-once delivery guarantees WILL
// happen sometimes) gets applied again.
function processMessage(state, messageId, amount) {
  state.balance += amount;
  return 'PROCESSED';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const state = { balance: 0 };
  const results = [];
  for (let i = 0; i < n; i++) {
    const [messageId, amount] = lines[1 + i].split(' ');
    results.push(processMessage(state, messageId, Number(amount)));
  }
  console.log(state.balance);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


def process_message(state, message_id, amount):
    state['balance'] += amount
    return 'PROCESSED'


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    state = {'balance': 0}
    results = []
    for i in range(n):
        message_id, amount = lines[1 + i].split(' ')
        results.append(process_message(state, message_id, int(amount)))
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
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      int amount = Integer.parseInt(parts[1]);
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

int main() {
    int n;
    std::cin >> n;
    int balance = 0;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string messageId; int amount;
        std::cin >> messageId >> amount;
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
4
a 10
b 20
a 10
b 20

```

Expected:

```
30
PROCESSED,PROCESSED,DUPLICATE,DUPLICATE
```

**Test 2**

Input:

```
3
x 5
y 5
z 5

```

Expected:

```
15
PROCESSED,PROCESSED,PROCESSED
```
