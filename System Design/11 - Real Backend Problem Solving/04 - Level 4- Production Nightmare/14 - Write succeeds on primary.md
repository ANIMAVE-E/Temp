# Write Succeeds On Primary

*Level 4: Production Nightmare* · Tags: Distributed Systems, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/write-succeeds-on-primary

**The Replica That Doesn't Know**

🕒 *Thursday, 11:00 AM*

*The save confirmation came back instantly. The very next screen showed the old data.*

A user updates their profile, gets an immediate success response, and the next page load shows their OLD information, like the update never happened. The write itself is fine, it's sitting right there in the primary database. The read that follows it just isn't looking there.

### Contract

- writeThenRead(db, key, value) must write the value, then read back the SAME key.
- The read immediately following a write from the same operation must return the value that was just written, regardless of replication lag to any read replica.
- Reads that are not immediately following the request's own write may still go to a replica, but a request must always be able to see the effect of its own write.

### Input

One line: "key value".

### Output

One line: the value read back immediately after the write (or "(null)" if nothing was found).

### Sample

```json
{
  "stdin": "key1 abc\n",
  "expected": "abc"
}
```

### Sample explanation

Writing key1=abc and immediately reading key1 back must return abc, not a stale or missing value from a replica that hasn't caught up yet.

### Starter code: javascript

```javascript
class Database {
  constructor() {
    this.primary = {};
    this.replica = {};
  }

  write(key, value) {
    this.primary[key] = value;
    // Replication to the replica happens asynchronously, some time later,
    // not modeled as instantaneous here.
  }

  readFromReplica(key) {
    return this.replica[key];
  }

  readFromPrimary(key) {
    return this.primary[key];
  }
}

// BUG: reads immediately from the replica right after writing to the
// primary, with no awareness that THIS request just wrote this key, so
// it sees the stale (not-yet-replicated) value instead of what it just
// wrote itself.
function writeThenRead(db, key, value) {
  db.write(key, value);
  return db.readFromReplica(key);
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [key, value] = lines[0].split(' ');
  const db = new Database();
  const result = writeThenRead(db, key, value);
  console.log(result === undefined ? '(null)' : result);
}
main();

```

### Starter code: python

```python
import sys


class Database:
    def __init__(self):
        self.primary = {}
        self.replica = {}

    def write(self, key, value):
        self.primary[key] = value

    def read_from_replica(self, key):
        return self.replica.get(key)

    def read_from_primary(self, key):
        return self.primary.get(key)


def write_then_read(db, key, value):
    db.write(key, value)
    return db.read_from_replica(key)


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    key, value = line.split(' ')
    db = Database()
    result = write_then_read(db, key, value)
    print('(null)' if result is None else result)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Database {
    Map<String, String> primary = new HashMap<>();
    Map<String, String> replica = new HashMap<>();

    void write(String key, String value) { primary.put(key, value); }
    String readFromReplica(String key) { return replica.get(key); }
    String readFromPrimary(String key) { return primary.get(key); }
  }

  static String writeThenRead(Database db, String key, String value) {
    db.write(key, value);
    return db.readFromReplica(key);
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    Database db = new Database();
    String result = writeThenRead(db, parts[0], parts[1]);
    System.out.println(result == null ? "(null)" : result);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>

int main() {
    std::string key, value;
    std::cin >> key >> value;
    std::map<std::string, std::string> primary;
    std::map<std::string, std::string> replica;
    primary[key] = value;
    auto it = replica.find(key);
    if (it == replica.end()) std::cout << "(null)" << std::endl;
    else std::cout << it->second << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
userProfile42 updated

```

Expected:

```
updated
```

**Test 2**

Input:

```
counter 0

```

Expected:

```
0
```
