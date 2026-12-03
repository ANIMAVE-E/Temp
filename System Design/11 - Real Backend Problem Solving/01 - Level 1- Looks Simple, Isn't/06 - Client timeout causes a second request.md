# Client Timeout Causes a Second Request

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/client-timeout-causes-a-second-request

**The Request That Should Be Safe**

> The gateway's dedupe check is correct, the retry helper calling it is generating a brand new key on every attempt.

🕒 *Sunday, 9:20 AM*

*The payment gateway's idempotency check looks completely correct.*

A customer on bad wifi times out waiting for a charge confirmation, their app's retry logic quietly fires the request again in the background. On-call pulls up PaymentGateway.charge() expecting to find the usual missing idempotency check, but it is right there, a clean map lookup that returns the cached result for a repeated key. The charges are still going through twice anyway. The bug is not in the code that looks suspicious, something upstream of it is not giving charge() a fair chance to do its job.

### Contract

- chargeWithRetry(gateway, amount, attempts) simulates a client that calls gateway.charge() up to attempts times for one logical payment, retrying after each timeout.
- gateway.charge(amount, idempotencyKey) charges amount once per distinct idempotencyKey, a repeated key returns the original result without charging again.
- Regardless of how many attempts a single logical payment takes, it must result in exactly one charge recorded by the gateway.
- Two separate logical payments (two separate calls to chargeWithRetry) must always be charged separately from each other, even if they use the same amount.

### Input

Line 1: m, the number of logical payments to simulate. Next m lines: "amount attempts", where attempts is how many times that payment's client retries.

### Output

One line: the total number of charges actually recorded by the gateway across all m payments.

### Sample

```json
{
  "stdin": "3\n50 3\n100 1\n25 4\n",
  "expected": "3"
}
```

### Sample explanation

3 logical payments, retried 3, 1 and 4 times respectively. Each must still result in exactly one charge, so the correct total is 3, not the sum of the attempt counts.

### Starter code: javascript

```javascript
let nextKeyId = 1;
function generateRequestId() {
  return 'req-' + (nextKeyId++);
}

class PaymentGateway {
  constructor() {
    this.processed = new Map();
  }

  charge(amount, idempotencyKey) {
    if (this.processed.has(idempotencyKey)) return this.processed.get(idempotencyKey);
    const result = { status: 'CHARGED', amount };
    this.processed.set(idempotencyKey, result);
    return result;
  }
}

function chargeWithRetry(gateway, amount, attempts) {
  const results = [];
  for (let i = 0; i < attempts; i++) {
    const idempotencyKey = generateRequestId();
    results.push(gateway.charge(amount, idempotencyKey));
  }
  return results;
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const m = parseInt(input[0], 10);
  const gateway = new PaymentGateway();
  for (let i = 1; i <= m; i++) {
    const [amount, attempts] = input[i].split(' ').map(Number);
    chargeWithRetry(gateway, amount, attempts);
  }
  console.log(gateway.processed.size);
}

main();

```

### Starter code: python

```python
import sys

next_key_id = 1


def generate_request_id():
    global next_key_id
    key = f'req-{next_key_id}'
    next_key_id += 1
    return key


class PaymentGateway:
    def __init__(self):
        self.processed = {}

    def charge(self, amount, idempotency_key):
        if idempotency_key in self.processed:
            return self.processed[idempotency_key]
        result = {'status': 'CHARGED', 'amount': amount}
        self.processed[idempotency_key] = result
        return result


def charge_with_retry(gateway, amount, attempts):
    results = []
    for _ in range(attempts):
        idempotency_key = generate_request_id()
        results.append(gateway.charge(amount, idempotency_key))
    return results


def main():
    data = sys.stdin.read().strip().split('\n')
    m = int(data[0])
    gateway = PaymentGateway()
    for i in range(1, m + 1):
        amount, attempts = data[i].split(' ')
        charge_with_retry(gateway, float(amount), int(attempts))
    print(len(gateway.processed))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static int nextKeyId = 1;

  static String generateRequestId() {
    return "req-" + (nextKeyId++);
  }

  static void chargeWithRetry(Map<String, Double> processed, double amount, int attempts) {
    for (int i = 0; i < attempts; i++) {
      String key = generateRequestId();
      if (!processed.containsKey(key)) processed.put(key, amount);
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int m = Integer.parseInt(br.readLine().trim());
    Map<String, Double> processed = new HashMap<>();
    for (int i = 0; i < m; i++) {
      String[] parts = br.readLine().trim().split(" ");
      chargeWithRetry(processed, Double.parseDouble(parts[0]), Integer.parseInt(parts[1]));
    }
    System.out.println(processed.size());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>

int nextKeyId = 1;

std::string generateRequestId() {
    return "req-" + std::to_string(nextKeyId++);
}

void chargeWithRetry(std::map<std::string, double>& processed, double amount, int attempts) {
    for (int i = 0; i < attempts; i++) {
        std::string key = generateRequestId();
        if (processed.find(key) == processed.end()) processed[key] = amount;
    }
}

int main() {
    int m;
    std::cin >> m;
    std::map<std::string, double> processed;
    for (int i = 0; i < m; i++) {
        double amount; int attempts;
        std::cin >> amount >> attempts;
        chargeWithRetry(processed, amount, attempts);
    }
    std::cout << processed.size() << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1
10 5

```

Expected:

```
1
```

**Test 2**

Input:

```
4
10 1
20 1
30 1
40 1

```

Expected:

```
4
```
