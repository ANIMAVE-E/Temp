# Users in Different Timezones See Different Results

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/users-in-different-timezones-see-different-results

**The Timestamp Trap**

> isToday() takes a timezone offset as a parameter and never actually uses it.

🕒 *Thursday, 7:05 AM*

*A customer in Hawaii says their order from last night shows as "not today."*

A user near the international date line places an order at what is, for them, clearly this morning. The dashboard's "today's orders" filter leaves it out. Someone in a UTC-adjacent timezone checks the exact same order and it looks fine to them. isToday() clearly accepts a timezone offset, that is the whole point of passing it in, but whatever check decides the answer never actually touches it.

### Contract

- isToday(timestamp, now, offsetMinutes) returns true if timestamp falls on the same calendar day as now, once both are shifted into the local time represented by offsetMinutes.
- The exact same timestamp and now can correctly return true for one offsetMinutes and false for another, that is expected, each offset represents a different user's local calendar.
- An offsetMinutes of 0 means UTC, calendar days are computed the same way as if no offset were applied at all.

### Input

Line 1: now, a millisecond epoch timestamp.
Line 2: n, the number of queries. Next n lines: "timestamp offsetMinutes".

### Output

One line per query, in order: TODAY or NOT_TODAY.

### Sample

```json
{
  "stdin": "1705278600000\n3\n1705276200000 0\n1705276200000 60\n1705276200000 -600\n",
  "expected": "NOT_TODAY\nTODAY\nTODAY"
}
```

### Sample explanation

The same event, 10 minutes before now in UTC, is queried by three users. In UTC (offset 0) it's still NOT_TODAY. Shifted by +60 minutes or -600 minutes, it lands on the same local calendar day as now for those users, so it must read TODAY for them.

### Starter code: javascript

```javascript
const MS_PER_DAY = 86400000;

function isToday(timestamp, now, offsetMinutes) {
  const day1 = Math.floor(timestamp / MS_PER_DAY);
  const day2 = Math.floor(now / MS_PER_DAY);
  return day1 === day2;
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const now = parseInt(input[0], 10);
  const n = parseInt(input[1], 10);
  const output = [];
  for (let i = 0; i < n; i++) {
    const [ts, offset] = input[2 + i].split(' ').map(Number);
    output.push(isToday(ts, now, offset) ? 'TODAY' : 'NOT_TODAY');
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys

MS_PER_DAY = 86400000


def is_today(timestamp, now, offset_minutes):
    day1 = timestamp // MS_PER_DAY
    day2 = now // MS_PER_DAY
    return day1 == day2


def main():
    data = sys.stdin.read().strip().split('\n')
    now = int(data[0])
    n = int(data[1])
    output = []
    for i in range(n):
        ts, offset = data[2 + i].split(' ')
        output.append('TODAY' if is_today(int(ts), now, int(offset)) else 'NOT_TODAY')
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static final long MS_PER_DAY = 86400000L;

  static boolean isToday(long timestamp, long now, long offsetMinutes) {
    long day1 = Math.floorDiv(timestamp, MS_PER_DAY);
    long day2 = Math.floorDiv(now, MS_PER_DAY);
    return day1 == day2;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    long now = Long.parseLong(br.readLine().trim());
    int n = Integer.parseInt(br.readLine().trim());
    List<String> output = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      output.add(isToday(Long.parseLong(parts[0]), now, Long.parseLong(parts[1])) ? "TODAY" : "NOT_TODAY");
    }
    System.out.println(String.join("\n", output));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>

const long long MS_PER_DAY = 86400000LL;

long long floorDiv(long long a, long long b) {
    long long q = a / b;
    if ((a % b != 0) && ((a < 0) != (b < 0))) q--;
    return q;
}

bool isToday(long long timestamp, long long now, long long offsetMinutes) {
    long long day1 = floorDiv(timestamp, MS_PER_DAY);
    long long day2 = floorDiv(now, MS_PER_DAY);
    return day1 == day2;
}

int main() {
    long long now;
    std::cin >> now;
    int n;
    std::cin >> n;
    for (int i = 0; i < n; i++) {
        long long ts, offset;
        std::cin >> ts >> offset;
        std::cout << (isToday(ts, now, offset) ? "TODAY" : "NOT_TODAY") << std::endl;
    }
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1705278600000
2
1705000000000 0
1705000000000 300

```

Expected:

```
NOT_TODAY
NOT_TODAY
```

**Test 2**

Input:

```
1705278600000
1
1705276800000 0

```

Expected:

```
TODAY
```
