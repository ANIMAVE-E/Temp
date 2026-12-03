# Client Retries

*Level 3: Very Tricky* · Tags: Idempotency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/client-retries

**The Payment That Happens Twice**

🕒 *Sunday, 3:20 AM*

*The retry logic is doing exactly what retry logic should do. That's the problem.*

Every retry is supposed to be safe, that's the whole point of an idempotency key. Digging into the client code that issues these requests, the retry loop is there, it does pass an idempotency key, it's just not the SAME key on every attempt of the same logical request.

### Contract

- processRequest(processor, requestId, amount, attempts) simulates a client retrying the same logical request up to `attempts` times.
- Every attempt of the same logical request (same requestId) must use the identical idempotency key.
- Only the first attempt for a given request may actually charge, every subsequent attempt of that same request must be recognized as a duplicate.
- The total amount charged must equal amount exactly once per distinct requestId, never more, regardless of how many attempts were made.

### Input

One line: "requestId amount attempts".

### Output

Two lines: the total amount charged, then every attempt's result, in order, comma-separated.

### Sample

```json
{
  "stdin": "req1 50 3\n",
  "expected": "50\nCHARGED,DUPLICATE,DUPLICATE"
}
```

### Sample explanation

The client retries the same request 3 times, only the first attempt should actually charge, the other two must be recognized as duplicates of the same request.

### Starter code: javascript

```javascript
class PaymentProcessor {
  constructor() {
    this.chargedKeys = {};
    this.totalCharged = 0;
  }

  charge(key, amount) {
    if (this.chargedKeys[key]) return 'DUPLICATE';
    this.chargedKeys[key] = true;
    this.totalCharged += amount;
    return 'CHARGED';
  }
}

// BUG: generates a fresh idempotency key on every retry attempt, instead
// of reusing the same key across attempts of the same logical request, so
// a client that retries after a timeout ends up charging multiple times.
function processRequest(processor, requestId, amount, attempts) {
  const results = [];
  for (let i = 0; i < attempts; i++) {
    const key = `${requestId}-attempt${i}`;
    results.push(processor.charge(key, amount));
  }
  return results;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [requestId, amountStr, attemptsStr] = lines[0].split(' ');
  const processor = new PaymentProcessor();
  const results = processRequest(processor, requestId, Number(amountStr), Number(attemptsStr));
  console.log(processor.totalCharged);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


class PaymentProcessor:
    def __init__(self):
        self.charged_keys = {}
        self.total_charged = 0

    def charge(self, key, amount):
        if self.charged_keys.get(key):
            return 'DUPLICATE'
        self.charged_keys[key] = True
        self.total_charged += amount
        return 'CHARGED'


# BUG: generates a fresh idempotency key on every retry attempt, instead
# of reusing the same key across attempts of the same logical request, so
# a client that retries after a timeout ends up charging multiple times.
def process_request(processor, request_id, amount, attempts):
    results = []
    for i in range(attempts):
        key = f'{request_id}-attempt{i}'
        results.append(processor.charge(key, amount))
    return results


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    request_id, amount_str, attempts_str = line.split(' ')
    processor = PaymentProcessor()
    results = process_request(processor, request_id, int(amount_str), int(attempts_str))
    print(processor.total_charged)
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class PaymentProcessor {
    Map<String, Boolean> chargedKeys = new HashMap<>();
    int totalCharged = 0;

    String charge(String key, int amount) {
      if (chargedKeys.getOrDefault(key, false)) return "DUPLICATE";
      chargedKeys.put(key, true);
      totalCharged += amount;
      return "CHARGED";
    }
  }

  // BUG: generates a fresh idempotency key on every retry attempt, instead
  // of reusing the same key across attempts of the same logical request.
  static List<String> processRequest(PaymentProcessor processor, String requestId, int amount, int attempts) {
    List<String> results = new ArrayList<>();
    for (int i = 0; i < attempts; i++) {
      String key = requestId + "-attempt" + i;
      results.add(processor.charge(key, amount));
    }
    return results;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    String requestId = parts[0];
    int amount = Integer.parseInt(parts[1]);
    int attempts = Integer.parseInt(parts[2]);
    PaymentProcessor processor = new PaymentProcessor();
    List<String> results = processRequest(processor, requestId, amount, attempts);
    System.out.println(processor.totalCharged);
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
    std::string requestId;
    int amount, attempts;
    std::cin >> requestId >> amount >> attempts;

    std::set<std::string> chargedKeys;
    int totalCharged = 0;
    std::vector<std::string> results;
    for (int i = 0; i < attempts; i++) {
        std::string key = requestId + "-attempt" + std::to_string(i);
        if (chargedKeys.count(key)) {
            results.push_back("DUPLICATE");
        } else {
            chargedKeys.insert(key);
            totalCharged += amount;
            results.push_back("CHARGED");
        }
    }

    std::cout << totalCharged << std::endl;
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
orderXYZ 25 5

```

Expected:

```
25
CHARGED,DUPLICATE,DUPLICATE,DUPLICATE,DUPLICATE
```

**Test 2**

Input:

```
single 100 1

```

Expected:

```
100
CHARGED
```
