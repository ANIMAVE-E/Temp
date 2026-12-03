# How to Solve DSA Problems Effectively

> Learn a step-by-step approach to analyze, plan, and solve DSA problems efficiently

Source: https://algorithmxlr8.io/dsa-topic/how-to-solve-dsa-problems

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/how-to-solve-dsa-problems-a39e2105bd03249aa114.mp4)

[![Video lesson](images/how-to-solve-dsa-problems/video-poster.webp)](https://media.algorithmxlr8.io/dsa/how-to-solve-dsa-problems-a39e2105bd03249aa114.mp4)

## Introduction

Solving a DSA problem is a skill you build with a **process**: a fixed set of steps you follow every time. It is not a talent you are born with.

Think of learning to cook. At first you follow every recipe line by line. After many dishes you notice the same few moves again and again. Soon you can cook a new dish without a recipe.

DSA works the same way. A **pattern** is a known way to solve a family of problems, such as using a hash map to remember values you have seen. Interviews test exactly this: can you read a new problem and spot a pattern you know?

By the end of this doc you will have a simple process for every new problem, tried out on a real one called Two Sum.

![Five stages in order. Learn the theory and think for 5 to 10 minutes. Then understand a solution in 10 plain points and write the code yourself. Repeat this for about 50 problems.](images/how-to-solve-dsa-problems/01-overview-8e295d7e.png)

*The whole process at a glance, from theory to 50 problems.*

## 1. The Problem It Solves

If you are just starting DSA, you will not be able to solve most problems on your own. That is not a bad sign. It is the normal starting point for everyone.

When you open a problem there are only two situations. Either you have seen its pattern before and you can try it, or you have not and you are stuck.

![You open a DSA problem and ask if you have seen the pattern before. Yes leads to trying to solve it. No leads to being stuck. That is normal, and the next step is to learn the pattern from a solution.](images/how-to-solve-dsa-problems/02-two-situations-f7191cad.png)

*Being stuck on a new pattern is normal. The next step is to learn it.*

### The Naive Way

Most beginners handle being stuck in one of two ways. Both cost a lot and teach very little.

| Naive habit | What happens | Cost |
|---|---|---|
| Stare for 45 to 60 minutes | No new idea comes and frustration grows | About an hour per problem and little learned |
| Copy the solution code | It runs, but you cannot explain it | Forgotten in a week and fails in interviews |

### Why the Naive Way Fails

If you do not know the pattern, more staring will not invent it. A pattern is something you learn, not something you guess.

Copying is fast, but it skips the part where the logic enters your head. You need a process that sits between the two. Think a little and then learn the pattern the right way.

## 2. The Core Idea

The key insight is simple: **understand the logic in plain English first, then write the code yourself**.

Code mixes two things: the idea and the syntax of one language. When you try to learn both at once, the idea gets lost. Plain English points hold only the idea.

![Solution code goes to an AI that explains it as 10 plain English points, which you then translate into your own code](images/how-to-solve-dsa-problems/03-core-idea-e436d310.png)

*From solution code to plain points to your own code.*

Why does this work? When you write code from points you understand, every line has a reason you already know. You are not guessing. You are translating, so the logic stays in your memory.

After many problems the same ideas come back. That repetition is how you learn to spot patterns in problems you have never seen.

> 💡 **Logic before code.** First know what each line must do in plain English, then type it.

## 3. Learn the Theory First

For the first week, do not write any DSA code. Spend that week learning how the main data structures work inside.

A **data structure** is a way to store data so that some operations are fast. If you skip the theory, you try to solve puzzles with tools you do not understand.

| Data structure | What to understand first |
|---|---|
| Array | How items sit next to each other in memory |
| Linked list | Why it exists and when it beats an array |
| Stack | Last in first out (LIFO) and where it is used |
| Hash map | How it finds a value by its key so fast |

A **hash map** stores key and value pairs. Java calls it `HashMap` and C++ calls it `unordered_map`. Python calls it `dict`, C# calls it `Dictionary` and Go calls it `map`. It finds a key in **O(1)** time on average. This means the time does not grow with the number of items.

We will use a hash map in the worked example later, so this week of theory pays off right away.

> 💡 A carpenter knows what a hammer does and when to use it before picking it up. **Learn your tools before you use them.**

## 4. The 5 to 10 Minute Rule

A common piece of advice says you should think about every problem for 45 to 60 minutes before you look at the solution.

For a beginner this is often a waste of time. If you do not know the pattern, 45 minutes of staring only leaves you confused and frustrated. Learn the pattern first. Then come back and practise using it.

### The Real Rule

Give yourself 5 minutes, or 10 at most. Think properly in that time. Read the problem and try a small example by hand. Then try to connect it to a pattern you know.

![Read the problem and think for 5 to 10 minutes. Then ask if an idea is clicking. Yes means keep solving on your own. No means stop and search Google or an AI tool.](images/how-to-solve-dsa-problems/04-time-rule-a9027375.png)

*Think for 5 to 10 minutes, then decide: keep going or search.*

If an idea clicks, keep going on your own. If nothing clicks after 10 minutes, stop and search Google or an AI tool for the solution.

> 💡 **Think for 5 to 10 minutes and then search.** Never stare for an hour at a pattern you have not learned.

> **Note:** Searching is not cheating. It is the next step of the process. You learn the pattern now so you can use it on your own next time.

## 5. The Six Step Approach

This is the core method. Follow it for every problem you could not solve in 10 minutes.

![The six steps in order. Think for 5 to 10 minutes and search without reading the code. Ask an AI for 10 plain points and read them carefully. Paste them as code comments and write the code yourself.](images/how-to-solve-dsa-problems/05-six-steps-ccb2b5c8.png)

*The six steps, from thinking to writing the code yourself.*

- **Think for 5 to 10 minutes.** Read the problem and try to connect it to patterns you know. If nothing clicks after 10 minutes, move on.
- **Search for the solution, but do not read the code.** Reading code right away kills your own thinking.
- **Give the solution code to an AI tool.** Ask it to explain the logic in 10 simple points without any code.
- **Read the 10 points carefully.** Understand the logic step by step. This is where the real learning happens.
- **Paste the 10 points as comments in your code file.** Now you have a clear map of what the code must do.
- **Write the code yourself.** Turn each point into one or two lines of code. You are not guessing any more. You are following your map.

### The Prompt to Use

Use this exact prompt in step 3. It asks for the idea only, so the syntax cannot distract you.

> 💡 **Explain this solution in 10 simple points in plain English with no code.**

## 6. Step by Step Example

Let us run the whole approach on a real problem called **Two Sum**.

### The Problem

Given an array of integers `nums` and a number `target`, return the indexes of the two numbers whose sum equals `target`. You may not use the same element twice. There is exactly one answer.

Example: `nums = [2, 7, 11, 15]` and `target = 9`. Since 2 + 7 = 9, the answer is `[0, 1]`.

![The array 2, 7, 11, 15 with indexes 0 to 3. The cells 2 and 7 add up to the target 9, so the answer is indexes 0 and 1.](images/how-to-solve-dsa-problems/06-two-sum-problem-14819a5b.png)

*2 at index 0 and 7 at index 1 add up to 9.*

### Think Then Search

The first idea is to try every pair. With n numbers that is n × (n − 1) / 2 pairs, written **O(n²)**. For 4 numbers it is only 6 pairs, but for 10,000 numbers it is about 50 million.

Say nothing better clicks in 10 minutes. You search and find a solution that uses a hash map. You do not read its code yet.

### Turn the Solution Into 10 Points

You give the solution to an AI with the prompt and get these 10 points.

- The goal is to find two numbers that add up to the target and return their indexes.
- Instead of checking every pair, use a hash map called `seen` to store the numbers already visited with their indexes.
- For each number, calculate its **complement**. This is the number needed to reach the target, `target − nums[i]`.
- Before storing the current number, check if the complement is already in `seen`.
- If it is, you have found the pair.
- Return the index stored in `seen` and the current index.
- If it is not, store the current number and its index in `seen`.
- Repeat this while moving left to right through the array.
- This runs in O(n) time, because each hash map lookup and insert takes O(1) time on average.
- The problem guarantees exactly one answer, so the pair is always found before the loop ends.

In step 5 you paste these points as comments into your file. In step 6 you write the code under each point. The finished program is in section 7.

### Dry Run Before You Code

Check the logic by hand first. `i` is the current index and `seen` starts empty.

### Index 0

`nums[0] = 2`, so the complement is 9 − 2 = 7. `seen` is empty, so 7 is not there. Store 2 with index 0: `seen = {2: 0}`.

![Index 0 holding 2 is current and indexes 1 to 3 are not reached yet. The complement 9 − 2 = 7 is not in seen, so seen becomes {2: 0}.](images/how-to-solve-dsa-problems/07-step-i0-980ba38a.png)

*At index 0 the complement 7 is not in seen yet, so 2 is stored.*

### Index 1

`nums[1] = 7`, so the complement is 9 − 7 = 2. 2 is in `seen` at index 0, so return `[0, 1]`. The loop stops and never looks at 11 or 15.

![Index 1 holding 7 is current. The complement 9 − 7 = 2 is found in seen at index 0, so the function returns 0, 1.](images/how-to-solve-dsa-problems/08-step-i1-6dff6908.png)

*At index 1 the complement 2 is in seen, so the answer is [0, 1].*

| Step | i | nums[i] | complement | In seen? | seen after |
|---|---|---|---|---|---|
| 1 | 0 | 2 | 9 − 2 = 7 | no | {2: 0} |
| 2 | 1 | 7 | 9 − 7 = 2 | yes (index 0) | return [0, 1] |

### Why Check Before Storing

Take a second test: `nums = [3, 2, 4]` and `target = 6`. The answer is `[1, 2]`, because 2 + 4 = 6.

| Step | i | nums[i] | complement | In seen? | seen after |
|---|---|---|---|---|---|
| 1 | 0 | 3 | 6 − 3 = 3 | no | {3: 0} |
| 2 | 1 | 2 | 6 − 2 = 4 | no | {3: 0, 2: 1} |
| 3 | 2 | 4 | 6 − 4 = 2 | yes (index 1) | return [1, 2] |

![The array 3, 2, 4. Index 0 was stored but not used. Index 1 holding 2 is found in seen and index 2 holding 4 is current. The map seen is {3: 0, 2: 1} and the function returns 1, 2.](images/how-to-solve-dsa-problems/09-check-first-7b1447f5.png)

*At index 2 the complement 2 is in seen, so the answer is [1, 2].*

At index 0 the complement of 3 is also 3. We check `seen` before storing, so 3 is not there yet and cannot pair with itself.

![If 3 is stored at index 0 before the check, looking for 6 − 3 = 3 finds itself and gives the wrong answer 0, 0](images/how-to-solve-dsa-problems/10-store-first-trap-dd6ad770.png)

*Storing first lets 3 pair with itself.*

If we stored first, 3 would find itself and return `[0, 0]`. That uses the same element twice. This is why point 4 says check before storing.

## 7. Code Implementation

`twoSum` returns the indexes of the two numbers that add up to `target`, or an empty array if there is no such pair. `main` reads the input, calls `twoSum` and prints the answer.

The input is `n`, then the n numbers and then the target. For the example that is 4, then 2 7 11 15 and then 9. The program keeps this input in a string called `example`, so the Run button works without typing anything. C# uses the PascalCase name `TwoSum` and Python uses `two_sum`.

In your own file the 10 points from section 6 would sit above these lines as comments. They are left out here so the code stays short.

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <unordered_map>
using namespace std;

class Solution {
public:
    vector<int> twoSum(vector<int>& nums, int target) {
        unordered_map<int, int> seen;
        int n = nums.size();

        for (int i = 0; i < n; i++) {
            int complement = target - nums[i];

            if (seen.count(complement)) {
                return {seen[complement], i};
            }

            seen[nums[i]] = i;
        }
        return {};
    }
};

int main() {
    string example = "4\n2 7 11 15\n9\n";
    istringstream in(example);

    int n;
    in >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) {
        in >> nums[i];
    }
    int target;
    in >> target;

    Solution solution;
    vector<int> result = solution.twoSum(nums, target);
    if (result.empty()) {
        cout << "No pair found" << endl;
    } else {
        cout << result[0] << " " << result[1] << endl;
    }
    return 0;
}
```

**java**

```java
import java.util.HashMap;
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        String example = "4\n2 7 11 15\n9\n";
        Scanner sc = new Scanner(example);

        int n = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) {
            nums[i] = sc.nextInt();
        }
        int target = sc.nextInt();

        Solution solution = new Solution();
        int[] result = solution.twoSum(nums, target);
        if (result.length == 0) {
            System.out.println("No pair found");
        } else {
            System.out.println(result[0] + " " + result[1]);
        }
    }
}

class Solution {
    public int[] twoSum(int[] nums, int target) {
        HashMap<Integer, Integer> seen = new HashMap<>();

        for (int i = 0; i < nums.length; i++) {
            int complement = target - nums[i];

            if (seen.containsKey(complement)) {
                return new int[]{seen.get(complement), i};
            }

            seen.put(nums[i], i);
        }
        return new int[]{};
    }
}

```

**python**

```python
class Solution:
    def two_sum(self, nums, target):
        seen = {}

        for i, num in enumerate(nums):
            complement = target - num

            if complement in seen:
                return [seen[complement], i]

            seen[num] = i

        return []


if __name__ == "__main__":
    example = "4\n2 7 11 15\n9\n"

    data = example.split()
    n = int(data[0])
    nums = [int(x) for x in data[1:1 + n]]
    target = int(data[1 + n])

    solution = Solution()
    result = solution.two_sum(nums, target)
    if not result:
        print("No pair found")
    else:
        print(result[0], result[1])
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Solution
{
    public int[] TwoSum(int[] nums, int target)
    {
        Dictionary<int, int> seen = new Dictionary<int, int>();

        for (int i = 0; i < nums.Length; i++)
        {
            int complement = target - nums[i];

            if (seen.ContainsKey(complement))
            {
                return new int[] { seen[complement], i };
            }

            seen[nums[i]] = i;
        }
        return new int[0];
    }
}

class Program
{
    static void Main()
    {
        string example = "4\n2 7 11 15\n9\n";

        string[] data = example.Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
        int n = int.Parse(data[0]);
        int[] nums = new int[n];
        for (int i = 0; i < n; i++)
        {
            nums[i] = int.Parse(data[1 + i]);
        }
        int target = int.Parse(data[1 + n]);

        Solution solution = new Solution();
        int[] result = solution.TwoSum(nums, target);
        if (result.Length == 0)
        {
            Console.WriteLine("No pair found");
        }
        else
        {
            Console.WriteLine(result[0] + " " + result[1]);
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func twoSum(nums []int, target int) []int {
	seen := make(map[int]int)

	for i, num := range nums {
		complement := target - num

		if j, ok := seen[complement]; ok {
			return []int{j, i}
		}

		seen[num] = i
	}
	return []int{}
}

func main() {
	example := "4\n2 7 11 15\n9\n"
	reader := strings.NewReader(example)

	var n int
	fmt.Fscan(reader, &n)
	nums := make([]int, n)
	for i := 0; i < n; i++ {
		fmt.Fscan(reader, &nums[i])
	}
	var target int
	fmt.Fscan(reader, &target)

	result := twoSum(nums, target)
	if len(result) == 0 {
		fmt.Println("No pair found")
	} else {
		fmt.Println(result[0], result[1])
	}
}
```

- `seen` maps a number to its index. It starts empty.
- `complement = target − nums[i]` is the number that would complete the pair with `nums[i]`.
- The lookup in `seen` runs before the insert, so an element never pairs with itself.
- If the loop ends with no pair, the function returns an empty array and `main` prints No pair found.
- `main` reads `n`, the n numbers and `target` from `example`. In your own IDE you can read the same values from the keyboard instead. Writing this part yourself is the skill that LeetCode hides (section 8).
- The example input 4, 2 7 11 15, 9 prints `0 1`. Change `example` to 3, 3 2 4, 6 and it prints `1 2`. Both match the dry runs.

## 8. Write Full Programs Before LeetCode

LeetCode and HackerRank are great later. In your first months they can hide an important skill from you.

> **Note:** A real interview story. I was asked to solve a problem with Disjoint Set (Union-Find). I knew the concept and wrote the full logic correctly in Notepad, with no IDE and no autocomplete. Then I had to call my helper function from `main` and read a 2D array as input from the user. I froze. I had only ever solved problems on LeetCode, where the input is already given and you only fill in the function body. I had learned the algorithm, but not how to run it as a real program.

### What LeetCode Hides

On LeetCode you only write one function. The `main` function, the input reading and the program structure are hidden from you.

![A full program has three parts. It reads the input n, nums and target. It calls twoSum, which finds the pair. Then it prints the answer 0 1. LeetCode gives you only the twoSum part.](images/how-to-solve-dsa-problems/11-full-program-fed67644.png)

*A full program has three parts. LeetCode gives you only the middle one.*

In real interviews and real jobs you often write the whole program. An **IDE** (integrated development environment) is the editor where you write and run code on your own computer, such as VS Code or IntelliJ.

For the first 2 to 3 months, practise in your own IDE. Write complete programs like the code in section 7. Create `main`, read the input yourself and print the output.

> 💡 **Write the whole program, not just the function**, until reading input and calling your function feel easy.

## 9. Repeat for 50 Problems

Follow this approach for about 50 problems. That takes 1 to 2 months.

![A timeline. Week 1 is theory only. Problems 1 to 20 follow the 6 steps. Around problems 20 to 30 patterns start to click. You reach about problem 50 after 1 to 2 months. After 2 to 3 months you move to LeetCode.](images/how-to-solve-dsa-problems/12-fifty-problems-6064824b.png)

*The road from theory to LeetCode.*

Around problem 20 to 30 you will notice a shift. You start to recognise patterns before you finish reading the problem.

You might read a new question and think: this looks like the hash map trick from Two Sum. That is **pattern recognition**, and it grows naturally from repetition.

After 2 to 3 months of full programs in your IDE, start using LeetCode as well.

Many tutorials say grind 500 problems. A better plan is to understand first and put logic before code. Build slowly. Try it for 50 problems and you will see a huge difference.

## 10. Time and Space Complexity

Here is the cost of the two Two Sum approaches from the example, for an array of n numbers.

| Approach | Time | Space | Why |
|---|---|---|---|
| Check every pair | O(n²) | O(1) | n × (n − 1) / 2 pairs and nothing stored |
| Hash map (seen) | O(n) | O(n) | One pass with O(1) lookups and inserts on average |

For n = 10,000 the pair approach checks about 50 million pairs. The hash map approach looks at each of the 10,000 numbers at most once.

The hash map trades space for time, since `seen` can hold up to n numbers. The O(1) lookup is an average. With many hash collisions a single lookup can be slower, but in practice the average holds.

## 11. Common Mistakes

These are the habits that slow beginners down the most.

- **Staring for an hour.** Without the pattern, more time does not help. Fix: think 5 to 10 minutes, then search.
- **Copying the solution code.** It runs, but you cannot rebuild it later. Fix: get the 10 plain English points and write the code yourself.
- **Skipping the theory week.** Problems feel random when you do not know how arrays, stacks or hash maps work. Fix: learn how each structure works inside first.
- **Only practising on LeetCode at the start.** You never learn to write `main` or read input. Fix: write complete programs in your own IDE for the first 2 to 3 months.
- **Storing before checking in Two Sum.** An element can pair with itself: 3 + 3 = 6 gives `[0, 0]` for `[3, 2, 4]`. Fix: look up the complement first, then store the current number.
- **Skipping the dry run.** Code that looks right can still be wrong. Fix: trace a small input such as `[3, 2, 4]` by hand before you submit.

## 12. When To Use It

Use this process whenever you see these signals.

- You are new to DSA, or new to a topic such as hash maps or stacks.
- You have thought for 10 minutes and no idea is clicking.
- You can read a solution but could not explain it to a friend.
- You solved a problem only by copying code.

### Classic Problems to Practise On

- Two Sum (LeetCode 1) with a hash map, the example above
- Contains Duplicate (LeetCode 217) with a hash set
- Valid Anagram (LeetCode 242) by counting with a hash map
- Best Time to Buy and Sell Stock (LeetCode 121) in one pass
- Valid Parentheses (LeetCode 20) with a stack

## 13. Key Takeaways

- Not solving problems at the start is normal. You need a process, not talent.
- Spend the first week on theory: how arrays, linked lists, stacks and hash maps work.
- Think for 5 to 10 minutes. If nothing clicks, search. Searching is not cheating.
- Turn the solution into 10 plain English points and paste them as comments. Then write the code yourself.
- Check the logic with a dry run. In Two Sum, check `seen` before storing so an element never pairs with itself.
- Write full programs with `main` and input in your own IDE for the first 2 to 3 months. Then move to LeetCode.
- Repeat for about 50 problems. Around problem 20 to 30, patterns start to click.
