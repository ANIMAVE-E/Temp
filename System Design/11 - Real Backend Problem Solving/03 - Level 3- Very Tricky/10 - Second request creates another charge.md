# Second Request Creates Another Charge

*Level 3: Very Tricky* · Tags: Idempotency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/second-request-creates-another-charge

**The Payment That Happens Twice**

🕒 *Sunday, 4:10 AM*

*Same order ID. Two different clients, two different charges.*

Support pulled the two requests side by side: same order, same amount, submitted seconds apart from a mobile client and a browser retry. The order IDs even look identical at a glance. The idempotency check ran on both and found no conflict, because one had a trailing space and the other was upper-cased, and the check compares keys byte for byte.

### Contract

- PaymentProcessor.charge(key, amount) charges once per distinct logical request.
- Two keys that are the same after trimming surrounding whitespace and normalizing case must be treated as the same logical request.
- The first request for a given logical key must return CHARGED, every later request for that same logical key (even with different casing or whitespace) must return DUPLICATE and change nothing.
- Total amount charged must equal amount exactly once per distinct logical key.

### Input

First line: the number of requests, n. Next n lines: "key:amount", processed in order (the key may contain surrounding spaces).

### Output

Two lines: the total amount charged, then every request's result, in order, comma-separated.

### Sample

```json
{
  "stdin": "2\nORDER123:50\norder123 :50\n",
  "expected": "50\nCHARGED,DUPLICATE"
}
```

### Sample explanation

"ORDER123" and "order123 " (with a trailing space) are the same logical order once normalized, only the first should charge.

### Starter code: javascript

```javascript
class PaymentProcessor {
  constructor() {
    this.chargedKeys = {};
    this.totalCharged = 0;
  }

  // BUG: keys are compared exactly, so two requests for the exact same
  // logical order that differ only in case or surrounding whitespace
  // (different client versions, a mobile app vs a web form) are treated
  // as two entirely different requests.
  charge(key, amount) {
    if (this.chargedKeys[key]) return 'DUPLICATE';
    this.chargedKeys[key] = true;
    this.totalCharged += amount;
    return 'CHARGED';
  }
}

function processRequests(processor, requests) {
  return requests.map((r) => processor.charge(r.key, r.amount));
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').split('\n');
  const n = parseInt(lines[0], 10);
  const requests = [];
  for (let i = 0; i < n; i++) {
    const line = lines[1 + i];
    const lastColon = line.lastIndexOf(':');
    requests.push({ key: line.slice(0, lastColon), amount: Number(line.slice(lastColon + 1)) });
  }
  const processor = new PaymentProcessor();
  const results = processRequests(processor, requests);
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

    # BUG: keys are compared exactly, so two requests for the exact same
    # logical order that differ only in case or surrounding whitespace are
    # treated as two entirely different requests.
    def charge(self, key, amount):
        if self.charged_keys.get(key):
            return 'DUPLICATE'
        self.charged_keys[key] = True
        self.total_charged += amount
        return 'CHARGED'


def process_requests(processor, requests):
    return [processor.charge(k, a) for k, a in requests]


def main():
    lines = sys.stdin.read().split('\n')
    n = int(lines[0])
    requests = []
    for i in range(n):
        line = lines[1 + i]
        last_colon = line.rfind(':')
        requests.append((line[:last_colon], int(line[last_colon + 1:])))
    processor = PaymentProcessor()
    results = process_requests(processor, requests)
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

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    PaymentProcessor processor = new PaymentProcessor();
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String line = br.readLine();
      int lastColon = line.lastIndexOf(':');
      String key = line.substring(0, lastColon);
      int amount = Integer.parseInt(line.substring(lastColon + 1));
      results.add(processor.charge(key, amount));
    }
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
#include <map>

int main() {
    int n;
    std::cin >> n;
    std::cin.ignore();
    std::map<std::string, bool> chargedKeys;
    int totalCharged = 0;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        size_t lastColon = line.rfind(':');
        std::string key = line.substr(0, lastColon);
        int amount = std::stoi(line.substr(lastColon + 1));
        if (chargedKeys[key]) {
            results.push_back("DUPLICATE");
        } else {
            chargedKeys[key] = true;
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
3
reqA:10
REQA:10
 reqa:10

```

Expected:

```
10
CHARGED,DUPLICATE,DUPLICATE
```

**Test 2**

Input:

```
2
foo:5
bar:5

```

Expected:

```
10
CHARGED,CHARGED
```
