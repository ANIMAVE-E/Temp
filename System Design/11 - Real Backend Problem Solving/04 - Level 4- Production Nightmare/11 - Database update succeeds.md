# Database Update Succeeds

*Level 4: Production Nightmare* · Tags: Distributed Systems, Idempotency · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/database-update-succeeds

**The Consumer That Processes Everything Twice**

🕒 *Thursday, 9:20 AM*

*Two messages went out in the same batch. One failed. Both got redone.*

A batch of two account credits went through together. The first one succeeded cleanly, updated the balance and everything. The second one hit a transient error and the whole batch got redelivered, including the one that had already gone through fine the first time around.

### Contract

- processBatch(state, messages) must track which individual messages have already been successfully applied.
- A message that already succeeded in an earlier delivery of its batch must not be reapplied when the batch is redelivered, even though OTHER messages in that same batch failed and need to be retried.
- Only messages that have not yet succeeded should have their effect applied on a redelivery.

### Input

First line: number of messages in the batch, n. Next n lines: "messageId amount failsOnFirstAttempt" (1 if this message fails when the batch is first delivered, 0 if it succeeds immediately). The batch is delivered twice: once as given, and once more with every message now succeeding.

### Output

One line: the final balance after both deliveries.

### Sample

```json
{
  "stdin": "2\nmsg1 50 0\nmsg2 30 1\n",
  "expected": "80"
}
```

### Sample explanation

msg1 succeeds on the first delivery (balance 50). msg2 fails and the batch gets redelivered. On redelivery, msg1 must not be reapplied since it already succeeded, only msg2 (now succeeding) should add its 30, for a final balance of 80.

### Starter code: javascript

```javascript
// A batch of messages is processed together. If one message in the batch
// fails, the queue redelivers the WHOLE batch.
// BUG: processing aborts entirely the moment one message throws, with no
// tracking of which messages in the batch already succeeded, so a
// redelivery of the batch reprocesses every message, including ones that
// already updated the database successfully the first time.
function processBatch(state, messages) {
  const results = [];
  for (const msg of messages) {
    if (msg.fails) {
      throw new Error('MESSAGE_FAILED');
    }
    state.balance += msg.amount;
    results.push('PROCESSED');
  }
  return results;
}

function runRounds(state, batches) {
  const allResults = [];
  for (const batch of batches) {
    try {
      const results = processBatch(state, batch);
      allResults.push(...results);
    } catch (e) {
      allResults.push('BATCH_FAILED');
    }
  }
  return allResults;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const messages = [];
  for (let i = 0; i < n; i++) {
    const [id, amount, failsOnRound1] = lines[1 + i].split(' ');
    messages.push({ id, amount: Number(amount), failsOnRound1: failsOnRound1 === '1' });
  }
  const state = { balance: 0 };
  // Round 1: process the batch as originally delivered, message marked
  // failsOnRound1 throws.
  const round1 = messages.map((m) => ({ ...m, fails: m.failsOnRound1 }));
  // Round 2: the SAME batch is redelivered in full, nothing fails this time.
  const round2 = messages.map((m) => ({ ...m, fails: false }));
  const results = runRounds(state, [round1, round2]);
  console.log(state.balance);
}
main();

```

### Starter code: python

```python
import sys


def process_batch(state, messages):
    results = []
    for msg in messages:
        if msg['fails']:
            raise Exception('MESSAGE_FAILED')
        state['balance'] += msg['amount']
        results.append('PROCESSED')
    return results


def run_rounds(state, batches):
    all_results = []
    for batch in batches:
        try:
            all_results.extend(process_batch(state, batch))
        except Exception:
            all_results.append('BATCH_FAILED')
    return all_results


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    messages = []
    for i in range(n):
        mid, amount, fails_round1 = lines[1 + i].split(' ')
        messages.append({'id': mid, 'amount': int(amount), 'failsOnRound1': fails_round1 == '1'})
    state = {'balance': 0}
    round1 = [{**m, 'fails': m['failsOnRound1']} for m in messages]
    round2 = [{**m, 'fails': False} for m in messages]
    run_rounds(state, [round1, round2])
    print(state['balance'])


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Msg { String id; int amount; boolean fails; Msg(String i, int a, boolean f) { id=i; amount=a; fails=f; } }

  static void processBatch(int[] balance, List<Msg> messages) {
    for (Msg msg : messages) {
      if (msg.fails) throw new RuntimeException("MESSAGE_FAILED");
      balance[0] += msg.amount;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<String> ids = new ArrayList<>();
    List<Integer> amounts = new ArrayList<>();
    List<Boolean> failsRound1 = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      ids.add(parts[0]);
      amounts.add(Integer.parseInt(parts[1]));
      failsRound1.add(parts[2].equals("1"));
    }
    int[] balance = {0};
    for (int round = 0; round < 2; round++) {
      List<Msg> batch = new ArrayList<>();
      for (int i = 0; i < n; i++) {
        boolean fails = (round == 0) && failsRound1.get(i);
        batch.add(new Msg(ids.get(i), amounts.get(i), fails));
      }
      try {
        processBatch(balance, batch);
      } catch (RuntimeException e) {
        // batch failed, nothing tracked
      }
    }
    System.out.println(balance[0]);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>

struct Msg { std::string id; int amount; bool fails; };

void processBatch(int& balance, std::vector<Msg>& messages) {
    for (auto& msg : messages) {
        if (msg.fails) throw std::runtime_error("MESSAGE_FAILED");
        balance += msg.amount;
    }
}

int main() {
    int n;
    std::cin >> n;
    std::vector<std::string> ids;
    std::vector<int> amounts;
    std::vector<bool> failsRound1;
    for (int i = 0; i < n; i++) {
        std::string id; int amount, f;
        std::cin >> id >> amount >> f;
        ids.push_back(id);
        amounts.push_back(amount);
        failsRound1.push_back(f == 1);
    }
    int balance = 0;
    for (int round = 0; round < 2; round++) {
        std::vector<Msg> batch;
        for (int i = 0; i < n; i++) {
            bool fails = (round == 0) && failsRound1[i];
            batch.push_back(Msg{ids[i], amounts[i], fails});
        }
        try {
            processBatch(balance, batch);
        } catch (const std::exception&) {
            // batch failed, nothing tracked
        }
    }
    std::cout << balance << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
3
a 10 0
b 20 1
c 30 0

```

Expected:

```
60
```

**Test 2**

Input:

```
2
x 15 0
y 25 0

```

Expected:

```
40
```
