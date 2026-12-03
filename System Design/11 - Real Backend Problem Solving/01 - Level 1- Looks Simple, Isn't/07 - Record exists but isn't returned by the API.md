# Record Exists but Isn't Returned by the API

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/record-exists-but-isnt-returned-by-the-api

**The Data That Disappears**

> The record is right there in the data, findById() just never matches it.

🕒 *Monday, 9:05 AM*

*Support pulls up the user in the admin database, the API insists they don't exist.*

A user can't log in, support checks the internal admin tool and finds the account sitting right there, correct id, correct email, nothing wrong with the row. But every single call to GET /users/:id for that account comes back 404. It isn't one broken account either, once someone actually counts, every single lookup by id is failing, the app has just been quietly falling back to sign-up flows instead of surfacing the error. Somewhere in UserRepository.findById(), the record is being compared against the query and coming up short every time.

### Contract

- findById(id) returns the user object whose id matches, or null if no such user exists.
- A user's id in the repository may be stored as a different type than the id used to query for it, the two must still be treated as the same id if their values are equivalent.
- Querying for an id that truly does not exist in the repository must return null, not any other user.

### Input

Line 1: n, the number of users. Next n lines: "id name", ids are stored as numbers. Line n+2: m, the number of queries. Next m lines: one id to look up per line.

### Output

One line per query, in order: the matching user's name, or NOT_FOUND if no user has that id.

### Sample

```json
{
  "stdin": "3\n1 Alice\n2 Bob\n3 Carol\n2\n2\n5\n",
  "expected": "Bob\nNOT_FOUND"
}
```

### Sample explanation

Three users exist with ids 1, 2 and 3. Querying id 2 must return Bob, querying id 5 (which was never created) must return NOT_FOUND.

### Starter code: javascript

```javascript
class UserRepository {
  constructor(users) {
    this.users = users;
  }

  findById(id) {
    return this.users.find(u => u.id === id) || null;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  let idx = 0;
  const n = parseInt(input[idx++], 10);
  const users = [];
  for (let i = 0; i < n; i++) {
    const [idStr, name] = input[idx++].split(' ');
    users.push({ id: parseInt(idStr, 10), name });
  }
  const repo = new UserRepository(users);
  const m = parseInt(input[idx++], 10);
  const output = [];
  for (let i = 0; i < m; i++) {
    const query = input[idx++].trim();
    const result = repo.findById(query);
    output.push(result ? result.name : 'NOT_FOUND');
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys


class UserRepository:
    def __init__(self, users):
        self.users = users

    def find_by_id(self, user_id):
        for u in self.users:
            if u['id'] == user_id:
                return u
        return None


def main():
    data = sys.stdin.read().strip().split('\n')
    idx = 0
    n = int(data[idx]); idx += 1
    users = []
    for _ in range(n):
        id_str, name = data[idx].split(' '); idx += 1
        users.append({'id': int(id_str), 'name': name})
    repo = UserRepository(users)
    m = int(data[idx]); idx += 1
    output = []
    for _ in range(m):
        query = data[idx].strip(); idx += 1
        result = repo.find_by_id(query)
        output.append(result['name'] if result else 'NOT_FOUND')
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static class User { int id; String name; User(int id, String name) { this.id = id; this.name = name; } }
  static List<User> users = new ArrayList<>();

  static User findById(Object id) {
    for (User u : users) {
      if (Integer.valueOf(u.id).equals(id)) return u;
    }
    return null;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      users.add(new User(Integer.parseInt(parts[0]), parts[1]));
    }
    int m = Integer.parseInt(br.readLine().trim());
    List<String> output = new ArrayList<>();
    for (int i = 0; i < m; i++) {
      String query = br.readLine().trim();
      User result = findById(query);
      output.add(result != null ? result.name : "NOT_FOUND");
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
#include <sstream>

struct User {
    std::string id;
    std::string name;
};

std::vector<User> users;

User* findById(const std::string& id) {
    for (auto& u : users) {
        if (u.id.c_str() == id.c_str()) return &u;
    }
    return nullptr;
}

int main() {
    int n;
    std::cin >> n;
    std::cin.ignore();
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        std::istringstream iss(line);
        std::string idStr, name;
        iss >> idStr >> name;
        users.push_back({idStr, name});
    }
    int m;
    std::cin >> m;
    std::cin.ignore();
    for (int i = 0; i < m; i++) {
        std::string query;
        std::getline(std::cin, query);
        User* result = findById(query);
        std::cout << (result ? result->name : "NOT_FOUND") << std::endl;
    }
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
10 Dev
20 Priya
30 Sam
40 Alex
5
10
20
30
40
99

```

Expected:

```
Dev
Priya
Sam
Alex
NOT_FOUND
```

**Test 2**

Input:

```
1
7 Zoe
1
7

```

Expected:

```
Zoe
```
