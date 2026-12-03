# Design a Food Rating System

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Queue, Heap, Design, Hash Map · Category: Queues

> Design a system tracking the highest-rated food per cuisine under rating changes, using a per-cuisine max-heap with lazy deletion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-food-rating-system  
Code editor: https://algorithmxlr8.io/solve-dsa/design-food-rating-system

## Design Food Rating System

## 1. Problem Statement

Design a FoodRatings class initialized with parallel arrays foods, cuisines, and ratings. Support changeRating(food, newRating), which updates a food's rating, and highestRated(cuisine), which returns the highest-rated food of that cuisine, breaking ties by lexicographically smaller name.

![](../images/design-food-rating-system/1785059296663-645531055.png)

*Each cuisine keeps its own priority structure; stale entries left behind by rating changes are discarded lazily.*

| Field | Details |
|---|---|
| Constructor | foods[], cuisines[], ratings[] (all length n, food names unique) |
| changeRating(food, newRating) | Updates that food's current rating |
| highestRated(cuisine) | Returns the name of the top-rated food in that cuisine, ties broken by smaller name |
| Goal | Both operations should run efficiently even with many calls |

---

## 2. Pattern Detection

Needing the "current maximum" repeatedly, with values that can change over time, is the classic signal for a max-heap (priority queue) per group. Since a heap does not support efficient direct updates, the standard workaround is lazy deletion: push a NEW entry on every rating change instead of updating in place, and when querying, discard stale entries (whose stored rating no longer matches the food's current rating) from the top until a valid one is found.

> 💡 **Connection**
> 
> The same lazy-deletion-via-a-source-of-truth-map pattern used in Design a Number Container System, applied here per cuisine group instead of per value.

---

## 3. Understand the Problem

Picture a leaderboard for each cuisine, showing the highest-rated dish. When a dish's rating changes, rather than editing the leaderboard entry directly (which a heap cannot do efficiently), a new entry is posted, leaving the old one behind as outdated. When someone checks the leaderboard, outdated entries at the top are cleared away until the true current leader is revealed.

![](../images/design-food-rating-system/1785059298592-988105447.png)

*Stale leaderboard entries are cleared lazily, only when someone actually checks the top.*

- A max-heap per cuisine, ordered by (rating descending, name ascending), always has the TRUE current leader somewhere near the top, though possibly buried under stale entries.
- A food-to-current-rating map is the single source of truth; a heap entry is valid only if its stored rating matches this map.
- changeRating simply pushes a new heap entry; the old entry becomes naturally stale and gets cleaned up whenever it is eventually encountered at the top.

---

## 4. Understand with Examples

foods/cuisines/ratings given as ["kimchi","miso","sushi","moussaka","ramen","bulgogi"] / ["korean","japanese","japanese","greek","japanese","korean"] / [9,12,8,15,14,7].

| Call | Cuisine heap top (rating, food) | Result |
|---|---|---|
| highestRated("korean") | korean heap top is (9, kimchi), valid | kimchi |
| highestRated("japanese") | japanese heap top is (14, ramen), valid | ramen |
| changeRating("sushi", 16) | pushes (16, sushi) onto japanese heap; old (8, sushi) entry now stale | - |
| highestRated("japanese") | japanese heap top is now (16, sushi), valid | sushi |

> **Answer**
> 
> After sushi's rating changes to 16, it becomes the new top of the japanese heap since 16 exceeds every other japanese rating, and the stale (8, sushi) entry simply sits deeper in the heap, never reached because the valid (16, sushi) entry is found first.

---

## 5. How Should We Think?

A brute-force approach keeps, for each cuisine, a set of its food names and scans all of them on every highestRated call to find the current maximum by consulting a food-to-rating map directly. This is correct and simple but linear in the cuisine's size per query.

A max-heap per cuisine speeds up finding the maximum, but heaps cannot efficiently update an existing entry's priority. The standard fix is lazy deletion: every changeRating pushes a brand new entry rather than modifying an old one, and highestRated pops stale entries (rating mismatch against the source-of-truth map) off the top until a valid one surfaces, which is exactly the current top since the heap is still correctly ordered otherwise.

---

## 6. Brute Force Solution

Track a set of food names per cuisine and a food-to-rating map. On highestRated, scan every food in that cuisine's set to find the best (rating, name) pair directly.

**python**

```python
class FoodRatings:
    def __init__(self, foods, cuisines, ratings):
        self.food_to_cuisine = {}
        self.food_to_rating = {}
        self.cuisine_foods = {}
        for food, cuisine, rating in zip(foods, cuisines, ratings):
            self.food_to_cuisine[food] = cuisine
            self.food_to_rating[food] = rating
            self.cuisine_foods.setdefault(cuisine, set()).add(food)

    def change_rating(self, food, new_rating):
        self.food_to_rating[food] = new_rating

    def highest_rated(self, cuisine):
        best_food = None
        best_rating = -1
        for food in self.cuisine_foods[cuisine]:
            rating = self.food_to_rating[food]
            if rating > best_rating or (rating == best_rating and food < best_food):
                best_rating = rating
                best_food = food
        return best_food


if __name__ == "__main__":
    fr = FoodRatings(
        ["kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"],
        ["korean", "japanese", "japanese", "greek", "japanese", "korean"],
        [9, 12, 8, 15, 14, 7],
    )
    print(fr.highest_rated("korean"))
    print(fr.highest_rated("japanese"))
    fr.change_rating("sushi", 16)
    print(fr.highest_rated("japanese"))
```

**java**

```java
import java.util.*;

public class Main {
    static class FoodRatings {
        Map<String, String> foodToCuisine = new HashMap<>();
        Map<String, Integer> foodToRating = new HashMap<>();
        Map<String, Set<String>> cuisineFoods = new HashMap<>();

        FoodRatings(String[] foods, String[] cuisines, int[] ratings) {
            for (int i = 0; i < foods.length; i++) {
                foodToCuisine.put(foods[i], cuisines[i]);
                foodToRating.put(foods[i], ratings[i]);
                cuisineFoods.computeIfAbsent(cuisines[i], k -> new HashSet<>()).add(foods[i]);
            }
        }

        void changeRating(String food, int newRating) {
            foodToRating.put(food, newRating);
        }

        String highestRated(String cuisine) {
            String bestFood = null;
            int bestRating = -1;
            for (String food : cuisineFoods.get(cuisine)) {
                int rating = foodToRating.get(food);
                if (rating > bestRating || (rating == bestRating && food.compareTo(bestFood) < 0)) {
                    bestRating = rating;
                    bestFood = food;
                }
            }
            return bestFood;
        }
    }

    public static void main(String[] args) {
        FoodRatings fr = new FoodRatings(
            new String[]{"kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"},
            new String[]{"korean", "japanese", "japanese", "greek", "japanese", "korean"},
            new int[]{9, 12, 8, 15, 14, 7}
        );
        System.out.println(fr.highestRated("korean"));
        System.out.println(fr.highestRated("japanese"));
        fr.changeRating("sushi", 16);
        System.out.println(fr.highestRated("japanese"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FoodRatings {
public:
    unordered_map<string, string> foodToCuisine;
    unordered_map<string, int> foodToRating;
    unordered_map<string, set<string>> cuisineFoods;

    FoodRatings(vector<string>& foods, vector<string>& cuisines, vector<int>& ratings) {
        for (int i = 0; i < (int)foods.size(); i++) {
            foodToCuisine[foods[i]] = cuisines[i];
            foodToRating[foods[i]] = ratings[i];
            cuisineFoods[cuisines[i]].insert(foods[i]);
        }
    }

    void changeRating(string food, int newRating) {
        foodToRating[food] = newRating;
    }

    string highestRated(string cuisine) {
        string bestFood;
        int bestRating = -1;
        for (const string& food : cuisineFoods[cuisine]) {
            int rating = foodToRating[food];
            if (rating > bestRating || (rating == bestRating && food < bestFood)) {
                bestRating = rating;
                bestFood = food;
            }
        }
        return bestFood;
    }
};

int main() {
    vector<string> foods = {"kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"};
    vector<string> cuisines = {"korean", "japanese", "japanese", "greek", "japanese", "korean"};
    vector<int> ratings = {9, 12, 8, 15, 14, 7};
    FoodRatings fr(foods, cuisines, ratings);
    cout << fr.highestRated("korean") << endl;
    cout << fr.highestRated("japanese") << endl;
    fr.changeRating("sushi", 16);
    cout << fr.highestRated("japanese") << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| changeRating | O(1) | Just updates a hash map entry |
| highestRated | O(m) | m is the number of foods in that cuisine, scanned every call |
| Space | O(n) | All the tracking maps and sets |

> **Bottleneck**
> 
> A cuisine with many foods pays a full linear scan on every single highestRated call, even when ratings rarely change between queries.

---

## 8. Optimize the Solution

Give each cuisine a max-heap ordered by (rating descending, name ascending). changeRating pushes a fresh entry with the new rating, in O(log m). highestRated pops any stale entries (whose stored rating no longer matches the food-to-rating map) from the top, then returns the food at the now-valid top; the total amortized cost across all pops, over the whole run, is bounded by the total number of pushes, since each entry is popped at most once.

- Maintain foodToCuisine and foodToRating as the sources of truth.
- Each cuisine has its own heap ordered by rating descending, name ascending for tie-breaking.
- changeRating: update the rating map, push a new heap entry. highestRated: lazily discard stale top entries, then return the valid top.

---

## 9. Optimized Solution

**python**

```python
import heapq


class FoodRatings:
    def __init__(self, foods, cuisines, ratings):
        self.food_to_cuisine = {}
        self.food_to_rating = {}
        self.cuisine_heap = {}
        for food, cuisine, rating in zip(foods, cuisines, ratings):
            self.food_to_cuisine[food] = cuisine
            self.food_to_rating[food] = rating
            self.cuisine_heap.setdefault(cuisine, [])
            heapq.heappush(self.cuisine_heap[cuisine], (-rating, food))

    def change_rating(self, food, new_rating):
        self.food_to_rating[food] = new_rating
        cuisine = self.food_to_cuisine[food]
        heapq.heappush(self.cuisine_heap[cuisine], (-new_rating, food))

    def highest_rated(self, cuisine):
        heap = self.cuisine_heap[cuisine]
        while True:
            neg_rating, food = heap[0]
            if self.food_to_rating[food] == -neg_rating:
                return food
            heapq.heappop(heap)


if __name__ == "__main__":
    fr = FoodRatings(
        ["kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"],
        ["korean", "japanese", "japanese", "greek", "japanese", "korean"],
        [9, 12, 8, 15, 14, 7],
    )
    print(fr.highest_rated("korean"))
    print(fr.highest_rated("japanese"))
    fr.change_rating("sushi", 16)
    print(fr.highest_rated("japanese"))
```

**java**

```java
import java.util.*;

public class Main {
    static class FoodRatings {
        Map<String, String> foodToCuisine = new HashMap<>();
        Map<String, Integer> foodToRating = new HashMap<>();
        Map<String, PriorityQueue<AbstractMap.SimpleEntry<Integer, String>>> cuisineHeap = new HashMap<>();

        FoodRatings(String[] foods, String[] cuisines, int[] ratings) {
            for (int i = 0; i < foods.length; i++) {
                foodToCuisine.put(foods[i], cuisines[i]);
                foodToRating.put(foods[i], ratings[i]);
                cuisineHeap.computeIfAbsent(cuisines[i], k -> makeHeap())
                    .add(new AbstractMap.SimpleEntry<>(ratings[i], foods[i]));
            }
        }

        PriorityQueue<AbstractMap.SimpleEntry<Integer, String>> makeHeap() {
            return new PriorityQueue<>((a, b) -> {
                if (!a.getKey().equals(b.getKey())) return b.getKey() - a.getKey();
                return a.getValue().compareTo(b.getValue());
            });
        }

        void changeRating(String food, int newRating) {
            foodToRating.put(food, newRating);
            cuisineHeap.get(foodToCuisine.get(food)).add(new AbstractMap.SimpleEntry<>(newRating, food));
        }

        String highestRated(String cuisine) {
            PriorityQueue<AbstractMap.SimpleEntry<Integer, String>> heap = cuisineHeap.get(cuisine);
            while (!foodToRating.get(heap.peek().getValue()).equals(heap.peek().getKey())) {
                heap.poll();
            }
            return heap.peek().getValue();
        }
    }

    public static void main(String[] args) {
        FoodRatings fr = new FoodRatings(
            new String[]{"kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"},
            new String[]{"korean", "japanese", "japanese", "greek", "japanese", "korean"},
            new int[]{9, 12, 8, 15, 14, 7}
        );
        System.out.println(fr.highestRated("korean"));
        System.out.println(fr.highestRated("japanese"));
        fr.changeRating("sushi", 16);
        System.out.println(fr.highestRated("japanese"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FoodRatings {
public:
    using Entry = pair<int, string>;
    unordered_map<string, string> foodToCuisine;
    unordered_map<string, int> foodToRating;
    unordered_map<string, priority_queue<Entry, vector<Entry>, greater<Entry>>> cuisineHeap;

    FoodRatings(vector<string>& foods, vector<string>& cuisines, vector<int>& ratings) {
        for (int i = 0; i < (int)foods.size(); i++) {
            foodToCuisine[foods[i]] = cuisines[i];
            foodToRating[foods[i]] = ratings[i];
            cuisineHeap[cuisines[i]].push({-ratings[i], foods[i]});
        }
    }

    void changeRating(string food, int newRating) {
        foodToRating[food] = newRating;
        cuisineHeap[foodToCuisine[food]].push({-newRating, food});
    }

    string highestRated(string cuisine) {
        auto& heap = cuisineHeap[cuisine];
        while (true) {
            auto [negRating, food] = heap.top();
            if (foodToRating[food] == -negRating) return food;
            heap.pop();
        }
    }
};

int main() {
    vector<string> foods = {"kimchi", "miso", "sushi", "moussaka", "ramen", "bulgogi"};
    vector<string> cuisines = {"korean", "japanese", "japanese", "greek", "japanese", "korean"};
    vector<int> ratings = {9, 12, 8, 15, 14, 7};
    FoodRatings fr(foods, cuisines, ratings);
    cout << fr.highestRated("korean") << endl;
    cout << fr.highestRated("japanese") << endl;
    fr.changeRating("sushi", 16);
    cout << fr.highestRated("japanese") << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | changeRating | highestRated | Space |
|---|---|---|---|
| Brute Force, scan cuisine set | O(1) | O(m) | O(n) |
| Optimized, per-cuisine max-heap with lazy deletion | O(log m) | Amortized O(log m) | O(n) plus stale heap entries |

---

## 11. Key Takeaways

- Lazy deletion turns an update-unfriendly heap into an efficient priority structure: push new, invalidate old, clean up only when actually queried.
- A hash map tracking "current truth" alongside the heap is what makes stale entries detectable.
- Grouping heaps by category (here, cuisine) is a common way to answer "the best within this group" queries efficiently.

---

## 12. Final Summary

Design Food Rating System uses a max-heap per cuisine, ordered by rating descending and name ascending for ties, combined with lazy deletion: rating changes push fresh entries rather than updating in place, and queries discard stale entries from the top before returning the current leader. This gives fast amortized performance for both operations without needing a heap that supports direct priority updates.

---

# Practice in the code editor

## Problem

Design a food rating system that can do the following:
- Modify the rating of a food item listed in the system.
- Return the highest rated food item for a type of cuisine in the system.

Implement the FoodRatings class:
- FoodRatings(String[] foods, String[] cuisines, int[] ratings) Initializes the system. The food items are described by foods, cuisines and ratings, all of which have a length of n. foods[i] is the name of the ith food, cuisines[i] is the type of cuisine of the ith food, and ratings[i] is the initial rating of the ith food.
- void changeRating(String food, int newRating) Changes the rating of the food item with the name food.
- String highestRated(String cuisine) Returns the name of the food item that has the highest rating for the given type of cuisine. If there is a tie, return the item with the lexicographically smaller name.

Note that a string x is lexicographically smaller than string y if x comes before y in dictionary order, that is, either x is a prefix of y, or if i is the first position such that x[i] != y[i], then x[i] comes before y[i] in alphabetic order.

A rating can go up or down, and only the latest rating of each food counts.

Input format: the first line contains n. The second line contains the n food names, the third line the n cuisines, and the fourth line the n ratings, each separated by spaces (the ith entries describe the same food). The fifth line contains q, the number of operations. Each of the next q lines is one operation: changeRating food newRating, or highestRated cuisine.

Output format: for every highestRated operation print the returned food name on its own line, in order. changeRating prints nothing.

## Examples

**Example 1**

```
Input:  foods = ["kimchi","miso","sushi","moussaka","ramen","bulgogi"], cuisines = ["korean","japanese","japanese","greek","japanese","korean"], ratings = [9,12,8,15,14,7], operations = [highestRated("korean"), highestRated("japanese"), changeRating("sushi", 16), highestRated("japanese")]
Output: ["kimchi","ramen","sushi"]
```

highestRated("korean") returns "kimchi" because kimchi (9) beats bulgogi (7). highestRated("japanese") returns "ramen" because ramen (14) beats miso (12) and sushi (8). changeRating("sushi", 16) raises sushi to 16, so the next highestRated("japanese") returns "sushi".
**Example 2**

```
Input:  foods = ["kimchi","miso","sushi","moussaka","ramen","bulgogi"], cuisines = ["korean","japanese","japanese","greek","japanese","korean"], ratings = [9,12,8,15,14,7], operations = [highestRated("japanese"), changeRating("ramen", 16), highestRated("japanese")]
Output: ["ramen","ramen"]
```

ramen (14) is the highest rated japanese food. After changeRating("ramen", 16) it is still the highest, so both queries return "ramen".

## Constraints

- `1 <= n <= 2 * 10^4`
- `n == foods.length == cuisines.length == ratings.length`
- `1 <= foods[i].length, cuisines[i].length <= 10`
- `foods[i], cuisines[i] consist of lowercase English letters.`
- `1 <= ratings[i] <= 10^8`
- `All the strings in foods are distinct.`
- `food will be the name of a food item in the system across all calls to changeRating.`
- `cuisine will be a type of cuisine of at least one food item in the system across all calls to highestRated.`
- `At most 2 * 10^4 calls in total will be made to changeRating and highestRated.`

## Hints

<details><summary>Hint 1</summary>

A heap does not support efficient direct priority updates, so use lazy deletion: push a new (rating, food) entry on every rating change instead of updating in place.

</details>

<details><summary>Hint 2</summary>

Maintain one max-heap per cuisine, ordered by rating descending and then name ascending for ties.

</details>

<details><summary>Hint 3</summary>

On highestRated, discard entries from the top whose stored rating no longer matches the food's current rating (tracked in a separate map), then return the food at the now-valid top.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> foods(n), cuisines(n);
    vector<int> ratings(n);
    for (int i = 0; i < n; i++) cin >> foods[i];
    for (int i = 0; i < n; i++) cin >> cuisines[i];
    for (int i = 0; i < n; i++) cin >> ratings[i];
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations, each "changeRating food rating" or
    // "highestRated cuisine". Maintain a max-heap per cuisine (rating
    // descending, name ascending), pushing a new entry on every rating
    // change and lazily discarding stale entries when querying. Print
    // one line per highestRated call.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] foods = new String[n];
        for (int i = 0; i < n; i++) foods[i] = sc.next();
        String[] cuisines = new String[n];
        for (int i = 0; i < n; i++) cuisines[i] = sc.next();
        int[] ratings = new int[n];
        for (int i = 0; i < n; i++) ratings[i] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations, each "changeRating food rating" or
        // "highestRated cuisine". Maintain a max-heap per cuisine (rating
        // descending, name ascending), pushing a new entry on every rating
        // change and lazily discarding stale entries when querying. Print
        // one line per highestRated call.
    }
}

```

**python**

```python
def main():
    n = int(input())
    foods = input().split()
    cuisines = input().split()
    ratings = list(map(int, input().split()))
    q = int(input())

    # Write your solution here.
    # Read q operations, each "changeRating food rating" or
    # "highestRated cuisine". Maintain a max-heap per cuisine (rating
    # descending, name ascending), pushing a new entry on every rating
    # change and lazily discarding stale entries when querying. Print
    # one line per highestRated call.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const foods = data[idx++].split(' ');
const cuisines = data[idx++].split(' ');
const ratings = data[idx++].split(' ').map(Number);
const q = parseInt(data[idx++]);

// Write your solution here.
// Read q operations, each "changeRating food rating" or
// "highestRated cuisine". Maintain a max-heap per cuisine (rating
// descending, name ascending), pushing a new entry on every rating
// change and lazily discarding stale entries when querying. Print
// one line per highestRated call.

```

## Sample test cases

**Test 1**

Input:

```
6
kimchi miso sushi moussaka ramen bulgogi
korean japanese japanese greek japanese korean
9 12 8 15 14 7
4
highestRated korean
highestRated japanese
changeRating sushi 16
highestRated japanese
```

Expected output:

```
kimchi
ramen
sushi
```
**Test 2**

Input:

```
6
kimchi miso sushi moussaka ramen bulgogi
korean japanese japanese greek japanese korean
9 12 8 15 14 7
3
highestRated japanese
changeRating ramen 16
highestRated japanese
```

Expected output:

```
ramen
ramen
```

