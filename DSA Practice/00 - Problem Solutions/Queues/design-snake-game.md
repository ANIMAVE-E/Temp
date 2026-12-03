# Design Snake Game

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: Queue, Design, Simulation · Category: Queues

> Design a Snake game with move, wall/self collision detection, and food-eating growth, using a deque for body order and a hash set for O(1) collision checks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-snake-game  
Code editor: https://algorithmxlr8.io/solve-dsa/design-snake-game

## 1. Problem Statement

Design a SnakeGame class for a device with screen size width x height. The snake starts at (0,0) with length 1. Food appears one at a time, in the given order, at given positions. Implement move(direction), where direction is U, D, L, or R, moving the snake's head one cell. If the new head hits a wall or the snake's own body, return -1 (game over). If the new head lands on the next food cell, the snake grows by one (score increases by 1, tail stays put) and the next food becomes active. Otherwise the snake simply slides forward (tail moves up). Return the current score after each move.

![](../images/design-snake-game/1785059501528-271394197.png)

*A deque represents the snake body; growing keeps the tail, sliding drops it.*

| Field | Details |
|---|---|
| Constructor | width, height, food[] (list of [row, col] positions, eaten in order) |
| move(direction) | direction is 'U', 'D', 'L', or 'R' |
| Growth rule | Landing exactly on the next food cell grows the snake (keeps the tail) |
| Game over | Hitting a wall or the snake's own body (except the vacating tail cell) |

---

## 2. Pattern Detection

A snake's body, growing at the head and shrinking at the tail, is exactly a deque: push to the front on every move, and pop from the back only when NOT eating. This maps the game mechanics directly onto queue operations, with an accompanying set for O(1) collision detection.

> 💡 **Connection**
> 
> The deque tracks ORDER (which segment is the tail, about to be removed), while a separate hash set tracks MEMBERSHIP (is this cell currently occupied), a common pairing whenever both fast lookup and ordered removal are both needed.

---

## 3. Understand the Problem

Picture the classic snake video game. Each move, the snake's head advances one cell. If it eats the food, the snake gets longer (the tail does not move this turn). Otherwise, the whole snake slides forward by one cell, meaning the tail cell becomes vacant at the same moment the head moves into a new cell.

![](../images/design-snake-game/1785059503483-993880390.png)

*The tail vacates its cell in the same instant the head arrives at a new one, unless the snake is growing.*

- The KEY subtlety: the cell the tail is about to vacate does NOT count as a collision, since it is empty by the time the head would occupy the SAME cell in a wraparound scenario, but more importantly, moving into where the tail currently is is legal precisely because the tail is leaving.
- Food must be eaten strictly in the given order, one at a time, only when the new head lands EXACTLY on the next active food cell.
- Both wall collisions (out of the width/height bounds) and self collisions (landing on any body segment except the vacating tail) end the game.

---

## 4. Understand with Examples

width=3, height=2, food=[[1,2],[0,1]]. Moves: R, D, R, U, L, U.

| Move | New head | Ate food? | Body after | Score |
|---|---|---|---|---|
| R | (0,1) | no | [(0,1)] | 0 |
| D | (1,1) | no | [(1,1)] | 0 |
| R | (1,2) | yes, food[0] | [(1,2), (1,1)] | 1 |
| U | (0,2) | no | [(0,2), (1,2)] | 1 |
| L | (0,1) | yes, food[1] | [(0,1), (0,2), (1,2)] | 2 |
| U | (-1,1) | wall collision | game over | -1 |

> **Answer**
> 
> The moves produce scores [0, 0, 1, 1, 2, -1] in order, matching the expected output. The final U move goes to row -1, outside the grid, ending the game.

---

## 5. How Should We Think?

A straightforward approach represents the body as a list, checking collision by scanning the whole list on every move (excluding the last element unless growing). This works but costs O(body length) per collision check.

Adding a hash set alongside the deque gives O(1) collision checks: before adding the new head, remove the tail from the set FIRST (unless growing, since a growing snake keeps its tail cell occupied), then check if the new head cell is already in the set. This correctly allows moving into the just-vacated tail cell while still catching a genuine self-collision.

---

## 6. Brute Force Solution

Track the body as a list, checking collisions by scanning the relevant prefix (excluding the tail unless growing) directly on each move.

**python**

```python
class SnakeGame:
    def __init__(self, width, height, food):
        self.width = width
        self.height = height
        self.food = food
        self.food_index = 0
        self.body = [(0, 0)]
        self.score = 0

    def move(self, direction):
        hr, hc = self.body[0]
        if direction == 'U':
            hr -= 1
        elif direction == 'D':
            hr += 1
        elif direction == 'L':
            hc -= 1
        elif direction == 'R':
            hc += 1

        if hr < 0 or hr >= self.height or hc < 0 or hc >= self.width:
            return -1

        will_eat = (
            self.food_index < len(self.food)
            and self.food[self.food_index] == [hr, hc]
        )

        body_without_tail = self.body[:-1] if not will_eat else self.body
        if (hr, hc) in body_without_tail:
            return -1

        self.body.insert(0, (hr, hc))
        if will_eat:
            self.food_index += 1
            self.score += 1
        else:
            self.body.pop()

        return self.score


if __name__ == "__main__":
    game = SnakeGame(3, 2, [[1, 2], [0, 1]])
    for d in ["R", "D", "R", "U", "L", "U"]:
        print(game.move(d))
```

**java**

```java
import java.util.*;

public class Main {
    static class SnakeGame {
        int width, height, foodIndex = 0, score = 0;
        int[][] food;
        List<int[]> body = new ArrayList<>();

        SnakeGame(int width, int height, int[][] food) {
            this.width = width;
            this.height = height;
            this.food = food;
            body.add(new int[]{0, 0});
        }

        int move(String direction) {
            int[] head = body.get(0);
            int hr = head[0], hc = head[1];
            if (direction.equals("U")) hr--;
            else if (direction.equals("D")) hr++;
            else if (direction.equals("L")) hc--;
            else if (direction.equals("R")) hc++;

            if (hr < 0 || hr >= height || hc < 0 || hc >= width) return -1;

            boolean willEat = foodIndex < food.length && food[foodIndex][0] == hr && food[foodIndex][1] == hc;

            int checkLimit = willEat ? body.size() : body.size() - 1;
            for (int i = 0; i < checkLimit; i++) {
                if (body.get(i)[0] == hr && body.get(i)[1] == hc) return -1;
            }

            body.add(0, new int[]{hr, hc});
            if (willEat) {
                foodIndex++;
                score++;
            } else {
                body.remove(body.size() - 1);
            }
            return score;
        }
    }

    public static void main(String[] args) {
        SnakeGame game = new SnakeGame(3, 2, new int[][]{{1, 2}, {0, 1}});
        for (String d : new String[]{"R", "D", "R", "U", "L", "U"}) {
            System.out.println(game.move(d));
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class SnakeGame {
public:
    int width, height, foodIndex = 0, score = 0;
    vector<vector<int>> food;
    deque<pair<int,int>> body;

    SnakeGame(int width, int height, vector<vector<int>> food) : width(width), height(height), food(food) {
        body.push_back({0, 0});
    }

    int move(string direction) {
        int hr = body.front().first, hc = body.front().second;
        if (direction == "U") hr--;
        else if (direction == "D") hr++;
        else if (direction == "L") hc--;
        else if (direction == "R") hc++;

        if (hr < 0 || hr >= height || hc < 0 || hc >= width) return -1;

        bool willEat = foodIndex < (int)food.size() && food[foodIndex][0] == hr && food[foodIndex][1] == hc;

        int checkLimit = willEat ? body.size() : body.size() - 1;
        int i = 0;
        for (auto& seg : body) {
            if (i >= checkLimit) break;
            if (seg.first == hr && seg.second == hc) return -1;
            i++;
        }

        body.push_front({hr, hc});
        if (willEat) {
            foodIndex++;
            score++;
        } else {
            body.pop_back();
        }
        return score;
    }
};

int main() {
    vector<vector<int>> food = {{1, 2}, {0, 1}};
    SnakeGame game(3, 2, food);
    for (string d : {"R", "D", "R", "U", "L", "U"}) {
        cout << game.move(d) << endl;
    }
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time per move | O(L) | L is the current snake length, scanned for collision detection |
| Space | O(L) | The body list |

> **Bottleneck**
> 
> As the snake grows long, each move's collision check becomes proportionally slower, even though most of the body is irrelevant to whether the specific new head cell is occupied.

---

## 8. Optimize the Solution

Maintain a deque for the body's order (needed to know which segment is the tail) alongside a hash set for O(1) membership testing. Before checking the new head for collision, remove the tail from the set if the move is not a growth move, since that cell becomes vacant. Then check the set for the new head cell in O(1).

- Compute the new head position from the current head and direction.
- Check wall bounds first, an O(1) rejection.
- Remove the tail from the set (unless eating), then check the new head against the set, then push the new head and update the set and score accordingly.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


class SnakeGame:
    def __init__(self, width, height, food):
        self.width = width
        self.height = height
        self.food = food
        self.food_index = 0
        self.body = deque([(0, 0)])
        self.body_set = {(0, 0)}
        self.score = 0

    def move(self, direction):
        hr, hc = self.body[0]
        if direction == 'U':
            hr -= 1
        elif direction == 'D':
            hr += 1
        elif direction == 'L':
            hc -= 1
        elif direction == 'R':
            hc += 1

        if hr < 0 or hr >= self.height or hc < 0 or hc >= self.width:
            return -1

        will_eat = (
            self.food_index < len(self.food)
            and self.food[self.food_index] == [hr, hc]
        )

        tail = self.body[-1]
        if not will_eat:
            self.body_set.discard(tail)

        if (hr, hc) in self.body_set:
            return -1

        self.body.appendleft((hr, hc))
        self.body_set.add((hr, hc))
        if will_eat:
            self.food_index += 1
            self.score += 1
        else:
            self.body.pop()

        return self.score


if __name__ == "__main__":
    game = SnakeGame(3, 2, [[1, 2], [0, 1]])
    for d in ["R", "D", "R", "U", "L", "U"]:
        print(game.move(d))
```

**java**

```java
import java.util.*;

public class Main {
    static class SnakeGame {
        int width, height, foodIndex = 0, score = 0;
        int[][] food;
        Deque<int[]> body = new ArrayDeque<>();
        Set<Long> bodySet = new HashSet<>();

        SnakeGame(int width, int height, int[][] food) {
            this.width = width;
            this.height = height;
            this.food = food;
            body.addFirst(new int[]{0, 0});
            bodySet.add(encode(0, 0));
        }

        long encode(int r, int c) {
            return (long) r * 100000 + c;
        }

        int move(String direction) {
            int[] head = body.peekFirst();
            int hr = head[0], hc = head[1];
            if (direction.equals("U")) hr--;
            else if (direction.equals("D")) hr++;
            else if (direction.equals("L")) hc--;
            else if (direction.equals("R")) hc++;

            if (hr < 0 || hr >= height || hc < 0 || hc >= width) return -1;

            boolean willEat = foodIndex < food.length && food[foodIndex][0] == hr && food[foodIndex][1] == hc;

            int[] tail = body.peekLast();
            if (!willEat) bodySet.remove(encode(tail[0], tail[1]));

            if (bodySet.contains(encode(hr, hc))) return -1;

            body.addFirst(new int[]{hr, hc});
            bodySet.add(encode(hr, hc));
            if (willEat) {
                foodIndex++;
                score++;
            } else {
                body.pollLast();
            }
            return score;
        }
    }

    public static void main(String[] args) {
        SnakeGame game = new SnakeGame(3, 2, new int[][]{{1, 2}, {0, 1}});
        for (String d : new String[]{"R", "D", "R", "U", "L", "U"}) {
            System.out.println(game.move(d));
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class SnakeGame {
public:
    int width, height, foodIndex = 0, score = 0;
    vector<vector<int>> food;
    deque<pair<int,int>> body;
    set<pair<int,int>> bodySet;

    SnakeGame(int width, int height, vector<vector<int>> food) : width(width), height(height), food(food) {
        body.push_front({0, 0});
        bodySet.insert({0, 0});
    }

    int move(string direction) {
        int hr = body.front().first, hc = body.front().second;
        if (direction == "U") hr--;
        else if (direction == "D") hr++;
        else if (direction == "L") hc--;
        else if (direction == "R") hc++;

        if (hr < 0 || hr >= height || hc < 0 || hc >= width) return -1;

        bool willEat = foodIndex < (int)food.size() && food[foodIndex][0] == hr && food[foodIndex][1] == hc;

        auto tail = body.back();
        if (!willEat) bodySet.erase(tail);

        if (bodySet.count({hr, hc})) return -1;

        body.push_front({hr, hc});
        bodySet.insert({hr, hc});
        if (willEat) {
            foodIndex++;
            score++;
        } else {
            body.pop_back();
        }
        return score;
    }
};

int main() {
    vector<vector<int>> food = {{1, 2}, {0, 1}};
    SnakeGame game(3, 2, food);
    for (string d : {"R", "D", "R", "U", "L", "U"}) {
        cout << game.move(d) << endl;
    }
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time per move | Space |
|---|---|---|
| Brute Force, list scan | O(L) | O(L) |
| Optimized, deque + hash set | O(1) | O(L) |

---

## 11. Key Takeaways

- A growing-and-shrinking sequence with strict front/back operations is a deque; pairing it with a hash set gives both ordered removal and O(1) membership checks.
- The tail must vacate its cell BEFORE the new head is checked for collision, since moving into a just-vacated cell is legal, a subtle ordering detail easy to get backwards.
- Growth simply means "skip the tail removal step this turn," unifying the growing and sliding cases into one code path.

---

## 12. Final Summary

Design Snake Game is solved with a deque tracking body order (front is head, back is tail) paired with a hash set for O(1) collision detection. Removing the tail from the set before checking the new head correctly handles moving into a just-vacated cell, while skipping that removal on a food-eating move naturally grows the snake, giving O(1) time per move.

---

# Practice in the code editor

## Problem

Design a Snake game that is played on a device with a screen of size height x width. The screen is a grid of cells with rows numbered 0 to height - 1 from top to bottom and columns numbered 0 to width - 1 from left to right.

The snake is initially positioned at the top left corner (0, 0) with a length of 1 unit.

You are given a list food where food[i] = (r_i, c_i) is the row and column position of a piece of food that the snake can eat. Food appears on the screen one piece at a time, in the order given: when the snake eats a piece, the next piece appears. The current piece is always food[k] where k is the number of pieces eaten so far, and once all pieces are eaten no more food appears. It is guaranteed that a piece of food never appears on a cell occupied by the snake.

Each move is one of 'U' (up, row - 1), 'D' (down, row + 1), 'L' (left, column - 1) or 'R' (right, column + 1) and moves the head one cell in that direction:
- If the new head cell is the current food cell, the snake eats it: its length grows by 1 (the tail does not move) and the score increases by 1.
- Otherwise the snake slides forward: the head enters the new cell and the tail leaves its cell. Because the tail moves away first, the head may enter the cell the tail just left.
- The game is over if the head goes out of the screen (a wall) or if the head moves onto a cell occupied by the snake's body after the move.

After each move, report the score, which is the number of pieces of food eaten so far. If the move ends the game, report -1 for that move. In this version, every move after the game has ended also reports -1.

Input format: the first line has two integers width and height. The second line has f, the number of food pieces. Each of the next f lines has two integers r and c, the row and column of one food piece, in the order they appear. The next line has m, the number of moves, and the last line has the m moves separated by single spaces.

Output format: print m lines. Line i is the score after move i, or -1 if the game has ended at or before move i.

## Examples

**Example 1**

```
Input:  width = 3, height = 2, food = [[1,2],[0,1]], moves = [R,D,R,U,L,U]
Output: 0
0
1
1
2
-1
```

R moves the head to (0,1) and D to (1,1), no food yet, score 0. R reaches (1,2), the first food, so the snake grows to length 2 and the score is 1. U moves to (0,2) with the tail following, score 1. L reaches (0,1), the second food, score 2. The last U would put the head at row -1, outside the screen, so the game ends with -1.
**Example 2**

```
Input:  width = 2, height = 2, food = [[1,1]], moves = [D,R,U,L]
Output: 0
1
1
1
```

D moves to (1,0), score 0. R reaches the food at (1,1), score 1 and length 2. U moves to (0,1) and L to (0,0); there is no more food and no collision, so the score stays 1.

## Constraints

- `1 <= width, height <= 10^4`
- `1 <= food.length <= 50`
- `food[i].length == 2`
- `0 <= r_i < height`
- `0 <= c_i < width`
- `Each move is one of 'U', 'D', 'L' or 'R'`
- `At most 10^4 moves`

## Hints

<details><summary>Hint 1</summary>

Use a deque to represent the snake's body, with the front as the head.

</details>

<details><summary>Hint 2</summary>

Pair the deque with a hash set of occupied cells for O(1) collision checks.

</details>

<details><summary>Hint 3</summary>

Remove the tail cell from the set BEFORE checking the new head for collision (unless the move grows the snake), since moving into the just-vacated tail cell is legal.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int width, height;
    cin >> width >> height;
    int f;
    cin >> f;
    vector<pair<int,int>> food(f);
    for (int i = 0; i < f; i++) cin >> food[i].first >> food[i].second;
    int m;
    cin >> m;
    vector<string> moves(m);
    for (int i = 0; i < m; i++) cin >> moves[i];

    // Write your solution here.
    // Simulate the snake with a deque (front = head) plus a hash set for
    // O(1) collision checks. Remove the tail from the set before
    // checking the new head, unless the move eats the next food (grows
    // instead). Print one score per move, or -1 on game over.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int width = sc.nextInt();
        int height = sc.nextInt();
        int f = sc.nextInt();
        int[][] food = new int[f][2];
        for (int i = 0; i < f; i++) { food[i][0] = sc.nextInt(); food[i][1] = sc.nextInt(); }
        int m = sc.nextInt();
        String[] moves = new String[m];
        for (int i = 0; i < m; i++) moves[i] = sc.next();

        // Write your solution here.
        // Simulate the snake with a deque (front = head) plus a hash set for
        // O(1) collision checks. Remove the tail from the set before
        // checking the new head, unless the move eats the next food (grows
        // instead). Print one score per move, or -1 on game over.
    }
}

```

**python**

```python
def main():
    width, height = map(int, input().split())
    f = int(input())
    food = [list(map(int, input().split())) for _ in range(f)]
    m = int(input())
    moves = input().split()

    # Write your solution here.
    # Simulate the snake with a deque (front = head) plus a hash set for
    # O(1) collision checks. Remove the tail from the set before
    # checking the new head, unless the move eats the next food (grows
    # instead). Print one score per move, or -1 on game over.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [width, height] = data[idx++].split(' ').map(Number);
const f = parseInt(data[idx++]);
const food = [];
for (let i = 0; i < f; i++) food.push(data[idx++].split(' ').map(Number));
const m = parseInt(data[idx++]);
const moves = data[idx++].split(' ');

// Write your solution here.
// Simulate the snake with a deque (front = head) plus a hash set for
// O(1) collision checks. Remove the tail from the set before
// checking the new head, unless the move eats the next food (grows
// instead). Print one score per move, or -1 on game over.

```

## Sample test cases

**Test 1**

Input:

```
3 2
2
1 2
0 1
6
R D R U L U
```

Expected output:

```
0
0
1
1
2
-1
```
**Test 2**

Input:

```
2 2
1
1 1
4
D R U L
```

Expected output:

```
0
1
1
1
```

