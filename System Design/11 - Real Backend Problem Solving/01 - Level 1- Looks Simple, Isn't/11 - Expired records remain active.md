# Expired Records Remain Active

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/expired-records-remain-active

**The Timestamp Trap**

> advanceTime() takes the new clock value as a parameter and never actually saves it anywhere.

🕒 *Wednesday, 5:40 PM*

*A coupon that expired two days ago is still applying at checkout.*

Finance notices a promo coupon is still being accepted at checkout well past its expiry date, and it isn't just that one coupon, nothing in the system has expired since the service was last deployed. ExpiryService.isActive() looks completely correct, it compares the record's expiry against the current time. The problem is upstream: whatever is supposed to keep that current time moving forward has stopped doing its job.

### Contract

- isActive(expiresAt) returns true if expiresAt is strictly after the service's current time, false otherwise.
- advanceTime(newNow) moves the service's current time forward to newNow, every isActive() check made after that must use newNow, not whatever time was current before.
- Multiple calls to advanceTime() before any isActive() check must still result in the LATEST time being the one used.

### Input

Line 1: the starting current time. Each following line is either "T time" (advance the current time) or "Q expiresAt" (check whether a record with that expiry is still active).

### Output

One line per Q operation, in order: ACTIVE or EXPIRED.

### Sample

```json
{
  "stdin": "0\nT 100\nQ 50\nQ 150\nT 200\nQ 150\n",
  "expected": "EXPIRED\nACTIVE\nEXPIRED"
}
```

### Sample explanation

Time starts at 0, advances to 100. A record expiring at 50 must now read EXPIRED, one expiring at 150 still reads ACTIVE. Time then advances to 200, and the 150 record must now read EXPIRED too.

### Starter code: javascript

```javascript
class ExpiryService {
  constructor(now) {
    this.now = now;
  }

  advanceTime(newNow) {
  }

  isActive(expiresAt) {
    return expiresAt > this.now;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const svc = new ExpiryService(parseInt(input[0], 10));
  const output = [];
  for (let i = 1; i < input.length; i++) {
    const line = input[i];
    if (line.startsWith('T ')) {
      svc.advanceTime(parseInt(line.slice(2), 10));
    } else if (line.startsWith('Q ')) {
      output.push(svc.isActive(parseInt(line.slice(2), 10)) ? 'ACTIVE' : 'EXPIRED');
    }
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys


class ExpiryService:
    def __init__(self, now):
        self.now = now

    def advance_time(self, new_now):
        pass

    def is_active(self, expires_at):
        return expires_at > self.now


def main():
    data = sys.stdin.read().strip().split('\n')
    svc = ExpiryService(int(data[0]))
    output = []
    for line in data[1:]:
        if line.startswith('T '):
            svc.advance_time(int(line[2:]))
        elif line.startswith('Q '):
            output.append('ACTIVE' if svc.is_active(int(line[2:])) else 'EXPIRED')
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static long now;

  static void advanceTime(long newNow) {
  }

  static boolean isActive(long expiresAt) {
    return expiresAt > now;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    now = Long.parseLong(br.readLine().trim());
    String line;
    List<String> output = new ArrayList<>();
    while ((line = br.readLine()) != null) {
      if (line.startsWith("T ")) advanceTime(Long.parseLong(line.substring(2)));
      else if (line.startsWith("Q ")) output.add(isActive(Long.parseLong(line.substring(2))) ? "ACTIVE" : "EXPIRED");
    }
    System.out.println(String.join("\n", output));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>

long long now_;

void advanceTime(long long newNow) {
}

bool isActive(long long expiresAt) {
    return expiresAt > now_;
}

int main() {
    std::cin >> now_;
    std::string cmd;
    std::vector<std::string> output;
    while (std::cin >> cmd) {
        long long v;
        std::cin >> v;
        if (cmd == "T") advanceTime(v);
        else if (cmd == "Q") output.push_back(isActive(v) ? "ACTIVE" : "EXPIRED");
    }
    for (auto& s : output) std::cout << s << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
0
T 10
T 500
Q 100
Q 600

```

Expected:

```
EXPIRED
ACTIVE
```

**Test 2**

Input:

```
1000
Q 999
Q 1001

```

Expected:

```
EXPIRED
ACTIVE
```
