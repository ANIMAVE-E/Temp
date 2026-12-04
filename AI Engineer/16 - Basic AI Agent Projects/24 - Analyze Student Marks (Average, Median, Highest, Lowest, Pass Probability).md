# Analyze Student Marks

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/analyze-student-marks

This project takes a list of student marks and turns it into a small report. The report shows the class average the median score the highest and lowest scorer and the probability that a student passes.

The idea sounds simple. But building it properly touches almost everything in the Statistics and Probability foundations. Mean median mode range standard deviation quartiles and probability all show up in one working piece of code.

By the end you will have several working scripts you can run on real marks. You will also see how each statistic connects to the concepts you already learned with diagrams showing exactly what happens at every step.

This is a long write-up on purpose. It covers the plain version the pandas version a command line tool a chart automated tests and how the whole thing behaves once a class grows from ten students to a hundred thousand.

![Raw student marks are validated sorted then passed through a statistics engine that produces average median highest score lowest score and pass probability all combining into one report](images/analyze-student-marks/1786001222378-973364728.png)

*What this project actually builds: marks in a performance report out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A teacher finishes grading forty exam papers. Now she needs a few basic answers: what was the class average who scored the highest who needs extra help and roughly what fraction of the class passed.
> 
> Doing this by hand in a spreadsheet means retyping formulas for every new exam. One wrong cell reference can quietly produce a wrong average. Nobody notices until a parent asks why the class average does not match their child's rank.
> 
> The same problem shows up at a much bigger scale inside any school management system or online course platform. Every quiz every assignment and every test result needs these same numbers computed reliably. That happens thousands of times a day with no human re-checking each one.

The fix is the same idea used in the earlier LLM client project just applied to numbers instead of API calls. Write the calculation once as a small function. Reuse it every time instead of repeating it by hand.

That single function becomes the foundation for report cards teacher dashboards and even automatic alerts for students who are falling behind.

The same foundation scales down and up cleanly. The exact same statistics work whether the input is one small quiz for ten students or an entire term of assignments for a whole school district.

---

## 2. Core Concepts

Seven numbers make up this project. Each one answers a different question about the same set of marks.

- Average (mean): add up every mark and divide by how many students there are. It answers "what does a typical score look like".
- Median: sort every mark from lowest to highest and take the middle value. It answers the same question as the average. But it does not get pulled around by one unusually high or low score.
- Mode: the mark that appears most often in the class. Useful when many students land on the exact same score.
- Range: the highest mark minus the lowest mark. A rough first sense of how spread out the class is.
- Highest and lowest: the best and worst scores in the set along with who got them.
- Pass probability: the fraction of students whose mark meets or beats the pass threshold. This is a plain frequency passes divided by total students. It is the same definition of probability covered in the Probability module.
- Standard deviation and quartiles (used later as extensions): how spread out the marks are. Also where the boundaries of the middle fifty percent of the class sit.

Average and median sound interchangeable at first. But they behave differently the moment one student scores very unusually. That is exactly why both numbers are worth computing not just one.

### 2.1 Finding the median by sorting

The median has a very physical way to picture it. Line every student's mark up from lowest to highest. Then walk to the exact middle of that line. Whatever mark is standing there is the median.

When there is an even number of students like the ten in this project's example two marks stand at the middle. The median is simply the average of those two.

![An unsorted list of marks becomes a sorted list split into a lower half and an upper half with the middle value marked as the median](images/analyze-student-marks/1786001224441-811257439.png)

*Sorting the marks is the only real work behind finding the median.*

### 2.2 Mode and range

The mode answers a different question than the average or the median. Not "what is typical" but "what happens most often". If six students all score exactly 70 that repeated value is worth noticing. It might point to a question that many students answered the same way right or wrong.

The range is the simplest spread measure of all. Just the highest mark minus the lowest. It is easy to compute and easy to explain. But a single unusually high or low score can make the range look bigger than the class actually is.

![Class marks are counted to find the most frequent value the mode while separately the highest and lowest marks are subtracted to find the range](images/analyze-student-marks/1786001225977-250129993.png)

*Two more descriptive numbers computed straight from the same list of marks.*

**python**

```python
from collections import Counter  # Counter makes it easy to count how often each value appears


values = [78, 45, 92, 33, 61, 88, 39, 55, 74, 21, 78]  # note Aditi's 78 repeats, so this class has 11 marks

mark_counts = Counter(values)  # count how many times each individual mark shows up
mode = mark_counts.most_common(1)[0][0]  # most_common(1) returns [(mark, count)], take just the mark

value_range = max(values) - min(values)  # range is the spread from the lowest mark to the highest mark


if __name__ == "__main__":
    print(f"Mode: {mode}")  # the mark that appears more often than any other
    print(f"Range: {value_range}")  # how wide the spread of marks is
    # Output: Mode: 78
    #         Range: 71

```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class ModeAndRange {
    public static void main(String[] args) {
        // note Aditi's 78 repeats, so this class has 11 marks
        int[] values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21, 78};

        Map<Integer, Integer> counts = new LinkedHashMap<>();
        for (int v : values) {
            counts.put(v, counts.getOrDefault(v, 0) + 1);  // bump this mark's running count
        }

        int mode = values[0];
        int highestCount = 0;
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() > highestCount) {  // found a mark that repeats more than any seen so far
                highestCount = entry.getValue();
                mode = entry.getKey();
            }
        }

        int max = values[0], min = values[0];
        for (int v : values) {
            if (v > max) max = v;
            if (v < min) min = v;
        }
        int range = max - min;

        System.out.println("Mode: " + mode);
        System.out.println("Range: " + range);
        // Output: Mode: 78
        //         Range: 71
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
#include <algorithm>

int main() {
    // note the mark 78 repeats, so this class has 11 marks
    std::vector<int> values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21, 78};

    std::unordered_map<int, int> counts;
    for (int v : values) counts[v]++;  // bump this mark's running count

    int mode = values[0];
    int highestCount = 0;
    for (const auto& pair : counts) {
        if (pair.second > highestCount) {  // found a mark that repeats more than any seen so far
            highestCount = pair.second;
            mode = pair.first;
        }
    }

    int maxMark = *std::max_element(values.begin(), values.end());
    int minMark = *std::min_element(values.begin(), values.end());
    int range = maxMark - minMark;

    std::cout << "Mode: " << mode << "\n";
    std::cout << "Range: " << range << "\n";
    // Output: Mode: 78
    //         Range: 71

    return 0;
}

```

---

## 3. How It Works

### 3.1 The pass probability calculation step by step

> 💡 **Step-by-step workflow**
> 
> - Start with the full list of marks one number per student.
> - Pick a pass threshold for example 40 out of 100.
> - Go through every mark and check whether it meets or beats the threshold.
> - Keep a running count of how many marks passed.
> - Divide that count by the total number of students. The result is the pass probability a number between 0 and 1.

![Each mark is checked against the pass threshold counted as a pass or a fail and the running counts combine into a pass probability](images/analyze-student-marks/1786001228594-247582876.png)

*The pass probability calculation is just counting divided by the total.*

### 3.2 Computing everything in a single pass

The plain version of this project reads the marks more than once. Once for the average once for the highest once for the lowest once for the pass count. For ten students that cost is invisible. For a hundred thousand students reading the same data four times starts to matter.

A single-pass version walks through the list exactly once. It updates a running sum a running highest and lowest and a running pass count together as it goes. The average and pass probability are divided out only at the very end after the loop finishes.

The median is the one exception. Finding the middle value needs the full list sorted first. So a true single pass can compute everything except the median. That tradeoff is worth noticing.

![Starting from totals at zero the algorithm loops through each mark once updating the running sum highest lowest and pass count together then computes the average and pass probability only after the loop ends](images/analyze-student-marks/1786001230341-148135585.png)

*One trip through the data instead of four separate ones.*

**python**

```python
def analyze_in_one_pass(marks: dict, pass_mark: int = 40) -> dict:
    """Compute total, highest, lowest, and pass count in a single loop."""
    total = 0                              # running sum of every mark seen so far
    count = 0                              # running count of how many marks seen so far
    highest_name, highest_score = None, float("-inf")  # start lower than any real mark can be
    lowest_name, lowest_score = None, float("inf")      # start higher than any real mark can be
    passed_count = 0                       # running count of passes

    for name, score in marks.items():  # walk through the dictionary exactly once
        total += score  # add this mark to the running sum
        count += 1  # one more student counted

        if score > highest_score:  # found a new highest so far
            highest_name, highest_score = name, score

        if score < lowest_score:  # found a new lowest so far
            lowest_name, lowest_score = name, score

        if score >= pass_mark:  # this student passed
            passed_count += 1

    return {
        "average": round(total / count, 2),          # sum divided by count, computed after the loop ends
        "highest": (highest_name, highest_score),      # built up incrementally, not with a second max() call
        "lowest": (lowest_name, lowest_score),          # built up incrementally, not with a second min() call
        "pass_probability": round(passed_count / count, 2),  # passes divided by the total, same as before
    }


if __name__ == "__main__":
    student_marks = {
        "Aditi": 78, "Rahul": 45, "Sneha": 92, "Karan": 33, "Meera": 61,
        "Farhan": 88, "Priya": 39, "Vikram": 55, "Anjali": 74, "Suresh": 21,
    }
    print(analyze_in_one_pass(student_marks))
    # Output: {'average': 58.6, 'highest': ('Sneha', 92), 'lowest': ('Suresh', 21), 'pass_probability': 0.7}

```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class SinglePass {
    static Map<String, Object> analyzeInOnePass(Map<String, Integer> marks, int passMark) {
        long total = 0;                          // running sum of every mark seen so far
        int count = 0;                           // running count of how many marks seen so far
        String highestName = null, lowestName = null;
        int highestScore = Integer.MIN_VALUE;    // start lower than any real mark can be
        int lowestScore = Integer.MAX_VALUE;     // start higher than any real mark can be
        int passedCount = 0;                     // running count of passes

        for (Map.Entry<String, Integer> entry : marks.entrySet()) {  // walk the map exactly once
            String name = entry.getKey();
            int score = entry.getValue();

            total += score;
            count++;

            if (score > highestScore) { highestScore = score; highestName = name; }
            if (score < lowestScore) { lowestScore = score; lowestName = name; }
            if (score >= passMark) passedCount++;
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("average", Math.round((double) total / count * 100.0) / 100.0);
        result.put("highest", highestName + "=" + highestScore);
        result.put("lowest", lowestName + "=" + lowestScore);
        result.put("pass_probability", Math.round((double) passedCount / count * 100.0) / 100.0);
        return result;
    }

    public static void main(String[] args) {
        Map<String, Integer> studentMarks = new LinkedHashMap<>();
        studentMarks.put("Aditi", 78);
        studentMarks.put("Rahul", 45);
        studentMarks.put("Sneha", 92);
        studentMarks.put("Karan", 33);
        studentMarks.put("Meera", 61);
        studentMarks.put("Farhan", 88);
        studentMarks.put("Priya", 39);
        studentMarks.put("Vikram", 55);
        studentMarks.put("Anjali", 74);
        studentMarks.put("Suresh", 21);

        System.out.println(analyzeInOnePass(studentMarks, 40));
        // Output: {average=58.6, highest=Sneha=92, lowest=Suresh=21, pass_probability=0.7}
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <climits>

struct Student { std::string name; int mark; };

struct Report {
    double average;
    std::string highestName; int highestScore;
    std::string lowestName; int lowestScore;
    double passProbability;
};

Report analyzeInOnePass(const std::vector<Student>& marks, int passMark) {
    long total = 0;
    int count = 0, passedCount = 0;
    std::string highestName, lowestName;
    int highestScore = INT_MIN, lowestScore = INT_MAX;

    for (const auto& s : marks) {  // walk the list exactly once
        total += s.mark;
        count++;
        if (s.mark > highestScore) { highestScore = s.mark; highestName = s.name; }
        if (s.mark < lowestScore) { lowestScore = s.mark; lowestName = s.name; }
        if (s.mark >= passMark) passedCount++;
    }

    Report r;
    r.average = static_cast<double>(total) / count;
    r.highestName = highestName; r.highestScore = highestScore;
    r.lowestName = lowestName; r.lowestScore = lowestScore;
    r.passProbability = static_cast<double>(passedCount) / count;
    return r;
}

int main() {
    std::vector<Student> studentMarks = {
        {"Aditi", 78}, {"Rahul", 45}, {"Sneha", 92}, {"Karan", 33}, {"Meera", 61},
        {"Farhan", 88}, {"Priya", 39}, {"Vikram", 55}, {"Anjali", 74}, {"Suresh", 21},
    };

    Report r = analyzeInOnePass(studentMarks, 40);
    printf("Average: %.2f\n", r.average);
    printf("Highest: %s with %d\n", r.highestName.c_str(), r.highestScore);
    printf("Lowest: %s with %d\n", r.lowestName.c_str(), r.lowestScore);
    printf("Pass probability: %.2f\n", r.passProbability);
    // Output: Average: 58.60
    //         Highest: Sneha with 92
    //         Lowest: Suresh with 21
    //         Pass probability: 0.70

    return 0;
}

```

Notice the median is missing from this result on purpose. It needs the marks sorted first. So it gets computed separately with statistics.median instead of being forced into this single-pass loop.

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

A real version of this project rarely works on a hand-typed list of numbers. Marks usually arrive as a CSV export from a school system or a spreadsheet. So the pipeline needs a loading step and a cleaning step before any statistics get computed.

![An end-to-end pipeline: a CSV file is loaded with pandas cleaned of missing or invalid marks passed through a statistics engine covering mean median standard deviation and probability and turned into a report](images/analyze-student-marks/1786001232284-610757056.png)

*The full pipeline from raw file to finished report.*

The cleaning step matters more than it looks. A blank cell a mark typed as text instead of a number or a mark entered as 1000 instead of 100 can silently wreck an average if nobody catches it first.

### 4.2 Cleaning and validating raw data

Real marks data is rarely clean. A student might be absent and leave a blank cell. A spreadsheet formula might export a mark as text instead of a number. A typo might enter 1000 instead of 100.

Every bad row needs to be caught before it reaches the statistics engine. A single bad value can shift the average break a sort or crash a calculation outright.

![A raw CSV row is checked for a missing value then checked for whether the mark falls between 0 and 100 and only rows that pass both checks are kept for analysis](images/analyze-student-marks/1786001234115-222356737.png)

*Two simple checks catch most of the messy data a real spreadsheet will contain.*

**python**

```python
import math


def clean_marks(raw_rows: list, min_mark: int = 0, max_mark: int = 100) -> list:
    """Keep only rows with a valid, numeric mark between min_mark and max_mark."""
    cleaned = []  # will hold only the rows that pass every check

    for row in raw_rows:  # row is expected to look like {"name": ..., "marks": ...}
        raw_value = row.get("marks")  # might be a number, a string, or missing entirely

        if raw_value is None or raw_value == "":  # missing value check
            print(f"Skipping {row.get('name')}: mark is missing")
            continue

        try:
            mark = float(raw_value)  # try to convert whatever was there into a number
        except (TypeError, ValueError):
            print(f"Skipping {row.get('name')}: mark is not a number")
            continue

        if math.isnan(mark) or not (min_mark <= mark <= max_mark):  # range check
            print(f"Skipping {row.get('name')}: mark {mark} is out of range")
            continue

        cleaned.append({"name": row.get("name"), "marks": mark})  # this row is safe to use

    return cleaned


if __name__ == "__main__":
    raw_rows = [
        {"name": "Aditi", "marks": 78},
        {"name": "Rahul", "marks": ""},        # missing, gets skipped
        {"name": "Sneha", "marks": "ninety"},  # not a number, gets skipped
        {"name": "Karan", "marks": 1000},      # out of range, gets skipped
        {"name": "Meera", "marks": 61},
    ]
    print(clean_marks(raw_rows))
    # Output: [{'name': 'Aditi', 'marks': 78.0}, {'name': 'Meera', 'marks': 61.0}]

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class CleanMarks {
    static List<String[]> cleanMarks(String[][] rawRows, double minMark, double maxMark) {
        List<String[]> cleaned = new ArrayList<>();  // will hold only the rows that pass every check

        for (String[] row : rawRows) {
            String name = row[0];
            String rawValue = row[1];

            if (rawValue == null || rawValue.isEmpty()) {  // missing value check
                System.out.println("Skipping " + name + ": mark is missing");
                continue;
            }

            double mark;
            try {
                mark = Double.parseDouble(rawValue);  // try to convert whatever was there into a number
            } catch (NumberFormatException e) {
                System.out.println("Skipping " + name + ": mark is not a number");
                continue;
            }

            if (mark < minMark || mark > maxMark) {  // range check
                System.out.println("Skipping " + name + ": mark " + mark + " is out of range");
                continue;
            }

            cleaned.add(new String[]{name, String.valueOf(mark)});  // this row is safe to use
        }

        return cleaned;
    }

    public static void main(String[] args) {
        String[][] rawRows = {
            {"Aditi", "78"},
            {"Rahul", ""},        // missing, gets skipped
            {"Sneha", "ninety"},  // not a number, gets skipped
            {"Karan", "1000"},    // out of range, gets skipped
            {"Meera", "61"},
        };

        List<String[]> result = cleanMarks(rawRows, 0, 100);
        for (String[] row : result) {
            System.out.println(row[0] + " -> " + row[1]);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>

struct Row { std::string name; std::string rawMark; };
struct CleanRow { std::string name; double mark; };

std::vector<CleanRow> cleanMarks(const std::vector<Row>& rawRows, double minMark, double maxMark) {
    std::vector<CleanRow> cleaned;  // will hold only the rows that pass every check

    for (const auto& row : rawRows) {
        if (row.rawMark.empty()) {  // missing value check
            std::cout << "Skipping " << row.name << ": mark is missing\n";
            continue;
        }

        double mark;
        try {
            size_t pos;
            mark = std::stod(row.rawMark, &pos);  // try to convert whatever was there into a number
            if (pos != row.rawMark.size()) throw std::invalid_argument("trailing characters");
        } catch (const std::exception&) {
            std::cout << "Skipping " << row.name << ": mark is not a number\n";
            continue;
        }

        if (mark < minMark || mark > maxMark) {  // range check
            std::cout << "Skipping " << row.name << ": mark " << mark << " is out of range\n";
            continue;
        }

        cleaned.push_back({row.name, mark});  // this row is safe to use
    }

    return cleaned;
}

int main() {
    std::vector<Row> rawRows = {
        {"Aditi", "78"},
        {"Rahul", ""},
        {"Sneha", "ninety"},
        {"Karan", "1000"},
        {"Meera", "61"},
    };

    auto result = cleanMarks(rawRows, 0, 100);
    for (const auto& row : result) {
        std::cout << row.name << " -> " << row.mark << "\n";
    }

    return 0;
}

```

---

## 5. Examples

Take a small class of ten students with these marks out of 100: Aditi 78 Rahul 45 Sneha 92 Karan 33 Meera 61 Farhan 88 Priya 39 Vikram 55 Anjali 74 Suresh 21.

Sorted from lowest to highest: 21 33 39 45 55 61 74 78 88 92. The average is 58.6. The median is the mean of the two middle values 55 and 61. That comes to 58.0.

The highest score is Sneha with 92. The lowest is Suresh with 21. The range is 92 minus 21 that is 71.

Using a pass mark of 40 seven students meet or beat the threshold: Aditi Rahul Sneha Meera Farhan Vikram and Anjali. So the pass probability is 7 divided by 10 that is 0.7 or 70 percent.

> 💡 **Real-world production example**
> 
> Online course platforms run this exact calculation after every quiz just at a much larger scale. A course with ten thousand learners cannot wait for a human to eyeball the results. So the same average median and pass probability logic runs automatically the moment a quiz closes. It feeds straight into an instructor dashboard that flags which questions most learners got wrong.

---

## 6. Code Implementation

Start with a plain Python version that works on an in-memory dictionary of names and marks. This is the version to run first. It needs no extra libraries and prints every result so you can see exactly what the function computed.

Every line below has a comment explaining what it does so you can follow along even if this is your first time reading Python.

**python**

```python
import statistics  # standard library module that already knows how to compute mean and median


# In a real classroom this dictionary would come from a CSV file or a
# database query instead of being typed in by hand.
student_marks = {
    "Aditi": 78, "Rahul": 45, "Sneha": 92, "Karan": 33, "Meera": 61,      # first five students and their marks
    "Farhan": 88, "Priya": 39, "Vikram": 55, "Anjali": 74, "Suresh": 21,  # remaining five students and their marks
}

PASS_MARK = 40  # a student needs at least this many marks out of 100 to pass


def analyze_marks(marks: dict, pass_mark: int = PASS_MARK) -> dict:
    """Compute average, median, highest, lowest, and pass probability."""
    values = list(marks.values())  # pull out just the numbers, we do not need the names for the math

    average = statistics.mean(values)  # sum every mark, then divide by how many students there are
    median = statistics.median(values)  # sort the marks internally and return the middle value
    highest_name = max(marks, key=marks.get)  # find the dictionary key whose value (mark) is largest
    lowest_name = min(marks, key=marks.get)  # find the dictionary key whose value (mark) is smallest

    # A student passes when their mark meets or beats the threshold.
    passed = [name for name, score in marks.items() if score >= pass_mark]  # names of every student who passed
    pass_probability = len(passed) / len(marks)  # count of passes divided by the total number of students

    return {
        "average": round(average, 2),                     # rounded only for display
        "median": median,                                  # already a clean number, no rounding needed
        "highest": (highest_name, marks[highest_name]),    # pair the top student's name with their mark
        "lowest": (lowest_name, marks[lowest_name]),        # pair the bottom student's name with their mark
        "pass_probability": round(pass_probability, 2),     # rounded to two decimal places for display
        "passed_students": passed,                          # the full list of names who passed
    }


if __name__ == "__main__":  # this block only runs when the file is executed directly, not when imported
    report = analyze_marks(student_marks)  # run the whole calculation once and store every result in one place

    print(f"Average marks: {report['average']}")  # log the class average
    print(f"Median marks: {report['median']}")  # log the middle score
    print(f"Highest scorer: {report['highest'][0]} with {report['highest'][1]} marks")  # log the top student
    print(f"Lowest scorer: {report['lowest'][0]} with {report['lowest'][1]} marks")  # log the student who needs help
    print(f"Pass probability: {report['pass_probability'] * 100}%")  # convert the 0 to 1 fraction into a percentage
    print(f"Students who passed: {report['passed_students']}")  # log the full list of students who passed


# Output:
# Average marks: 58.6
# Median marks: 58.0
# Highest scorer: Sneha with 92 marks
# Lowest scorer: Suresh with 21 marks
# Pass probability: 70.0%
# Students who passed: ['Aditi', 'Rahul', 'Sneha', 'Meera', 'Farhan', 'Vikram', 'Anjali']

```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Arrays;

public class AnalyzeMarks {

    static final int PASS_MARK = 40;  // a student needs at least this many marks out of 100 to pass

    public static void main(String[] args) {
        // LinkedHashMap keeps insertion order, so printed output matches typing order.
        Map<String, Integer> studentMarks = new LinkedHashMap<>();
        studentMarks.put("Aditi", 78);
        studentMarks.put("Rahul", 45);
        studentMarks.put("Sneha", 92);
        studentMarks.put("Karan", 33);
        studentMarks.put("Meera", 61);
        studentMarks.put("Farhan", 88);
        studentMarks.put("Priya", 39);
        studentMarks.put("Vikram", 55);
        studentMarks.put("Anjali", 74);
        studentMarks.put("Suresh", 21);

        int total = 0;                       // running sum of every mark
        int passedCount = 0;                 // running count of students who passed
        String highestName = null;
        String lowestName = null;
        int highestMark = Integer.MIN_VALUE; // start lower than any real mark
        int lowestMark = Integer.MAX_VALUE;  // start higher than any real mark

        for (Map.Entry<String, Integer> entry : studentMarks.entrySet()) {
            String name = entry.getKey();
            int mark = entry.getValue();

            total += mark;  // add this mark to the running sum

            if (mark > highestMark) {  // found a new highest so far
                highestMark = mark;
                highestName = name;
            }
            if (mark < lowestMark) {   // found a new lowest so far
                lowestMark = mark;
                lowestName = name;
            }
            if (mark >= PASS_MARK) {   // this student passed
                passedCount++;
            }
        }

        double average = (double) total / studentMarks.size();
        double passProbability = (double) passedCount / studentMarks.size();

        // Median needs the marks sorted, so copy them into an array first.
        int[] sortedMarks = studentMarks.values().stream().mapToInt(Integer::intValue).toArray();
        Arrays.sort(sortedMarks);
        double median;
        int n = sortedMarks.length;
        if (n % 2 == 0) {
            median = (sortedMarks[n / 2 - 1] + sortedMarks[n / 2]) / 2.0;
        } else {
            median = sortedMarks[n / 2];
        }

        System.out.printf("Average marks: %.1f%n", average);
        System.out.printf("Median marks: %.1f%n", median);
        System.out.printf("Highest scorer: %s with %d marks%n", highestName, highestMark);
        System.out.printf("Lowest scorer: %s with %d marks%n", lowestName, lowestMark);
        System.out.printf("Pass probability: %.1f%%%n", passProbability * 100);
        // Output: Average marks: 58.6
        //         Median marks: 58.0
        //         Highest scorer: Sneha with 92 marks
        //         Lowest scorer: Suresh with 21 marks
        //         Pass probability: 70.0%
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <climits>

struct Student {
    std::string name;
    int mark;
};

int main() {
    const int PASS_MARK = 40;  // a student needs at least this many marks out of 100 to pass

    std::vector<Student> studentMarks = {
        {"Aditi", 78}, {"Rahul", 45}, {"Sneha", 92}, {"Karan", 33}, {"Meera", 61},
        {"Farhan", 88}, {"Priya", 39}, {"Vikram", 55}, {"Anjali", 74}, {"Suresh", 21},
    };

    int total = 0;
    int passedCount = 0;
    std::string highestName, lowestName;
    int highestMark = INT_MIN;  // start lower than any real mark
    int lowestMark = INT_MAX;   // start higher than any real mark

    for (const auto& student : studentMarks) {
        total += student.mark;  // add this mark to the running sum

        if (student.mark > highestMark) {  // found a new highest so far
            highestMark = student.mark;
            highestName = student.name;
        }
        if (student.mark < lowestMark) {   // found a new lowest so far
            lowestMark = student.mark;
            lowestName = student.name;
        }
        if (student.mark >= PASS_MARK) {   // this student passed
            passedCount++;
        }
    }

    double average = static_cast<double>(total) / studentMarks.size();
    double passProbability = static_cast<double>(passedCount) / studentMarks.size();

    // Median needs the marks sorted, so copy them into a plain vector first.
    std::vector<int> sortedMarks;
    for (const auto& student : studentMarks) sortedMarks.push_back(student.mark);
    std::sort(sortedMarks.begin(), sortedMarks.end());

    size_t n = sortedMarks.size();
    double median = (n % 2 == 0)
        ? (sortedMarks[n / 2 - 1] + sortedMarks[n / 2]) / 2.0
        : sortedMarks[n / 2];

    printf("Average marks: %.1f\n", average);
    printf("Median marks: %.1f\n", median);
    printf("Highest scorer: %s with %d marks\n", highestName.c_str(), highestMark);
    printf("Lowest scorer: %s with %d marks\n", lowestName.c_str(), lowestMark);
    printf("Pass probability: %.1f%%\n", passProbability * 100);
    // Output: Average marks: 58.6
    //         Median marks: 58.0
    //         Highest scorer: Sneha with 92 marks
    //         Lowest scorer: Suresh with 21 marks
    //         Pass probability: 70.0%

    return 0;
}

```

Once the logic works on a plain dictionary swap the data source for a real file using pandas. This version scales to any class size and none of the statistics logic has to change.

**python**

```python
import pandas as pd  # library for loading and working with tabular data such as a CSV file


# This block writes a small demo marks.csv first, so the example below is
# self-contained and runnable as-is. In a real project this file would
# already exist, exported from a school system or a spreadsheet.
demo_data = {
    "name": ["Aditi", "Rahul", "Sneha", "Karan", "Meera", "Farhan", "Priya", "Vikram", "Anjali", "Suresh"],
    "marks": [78, 45, 92, 33, 61, 88, 39, 55, 74, 21],
}
pd.DataFrame(demo_data).to_csv("marks.csv", index=False)  # write it out as a real CSV file on disk

# marks.csv has two columns: name, marks
df = pd.read_csv("marks.csv")  # load the whole file into a table, called a DataFrame

average = df["marks"].mean()  # pandas computes the average of the marks column in one call
median = df["marks"].median()  # pandas computes the median of the marks column in one call
highest = df.loc[df["marks"].idxmax()]  # idxmax finds the row with the largest mark, loc fetches that whole row
lowest = df.loc[df["marks"].idxmin()]  # idxmin finds the row with the smallest mark, loc fetches that whole row
pass_probability = (df["marks"] >= 40).mean()  # True becomes 1 and False becomes 0, so the mean is the pass fraction


print(f"Average marks: {average:.2f}")  # log with two decimal places
print(f"Median marks: {median:.2f}")  # log with two decimal places
print(f"Highest scorer: {highest['name']} with {highest['marks']} marks")  # name and mark from the row found above
print(f"Lowest scorer: {lowest['name']} with {lowest['marks']} marks")  # name and mark from the row found above
print(f"Pass probability: {pass_probability * 100:.1f}%")  # convert the 0 to 1 fraction into a percentage


if __name__ == "__main__":  # keeps this file safe to import elsewhere without re-running the prints above
    pass  # running this file directly prints the report above

```

**java**

```java
import java.io.*;
import java.util.*;

public class MarksFromCsv {
    public static void main(String[] args) throws IOException {
        // Create a small demo CSV file so this example runs standalone.
        File csvFile = new File("marks.csv");
        try (PrintWriter writer = new PrintWriter(new FileWriter(csvFile))) {
            writer.println("name,marks");
            writer.println("Aditi,78");
            writer.println("Rahul,45");
            writer.println("Sneha,92");
            writer.println("Karan,33");
            writer.println("Meera,61");
        }

        List<String> names = new ArrayList<>();
        List<Integer> marks = new ArrayList<>();

        try (BufferedReader reader = new BufferedReader(new FileReader(csvFile))) {
            reader.readLine();  // skip the "name,marks" header row
            String line;
            while ((line = reader.readLine()) != null) {
                String[] parts = line.split(",");
                names.add(parts[0]);
                marks.add(Integer.parseInt(parts[1]));
            }
        }

        int total = 0, highestIdx = 0, lowestIdx = 0;
        for (int i = 0; i < marks.size(); i++) {
            total += marks.get(i);
            if (marks.get(i) > marks.get(highestIdx)) highestIdx = i;
            if (marks.get(i) < marks.get(lowestIdx)) lowestIdx = i;
        }
        double average = (double) total / marks.size();

        List<Integer> sorted = new ArrayList<>(marks);
        Collections.sort(sorted);
        int n = sorted.size();
        double median = (n % 2 == 0) ? (sorted.get(n / 2 - 1) + sorted.get(n / 2)) / 2.0 : sorted.get(n / 2);

        long passed = marks.stream().filter(m -> m >= 40).count();
        double passProbability = (double) passed / marks.size();

        System.out.printf("Average marks: %.2f%n", average);
        System.out.printf("Median marks: %.2f%n", median);
        System.out.printf("Highest scorer: %s with %d marks%n", names.get(highestIdx), marks.get(highestIdx));
        System.out.printf("Lowest scorer: %s with %d marks%n", names.get(lowestIdx), marks.get(lowestIdx));
        System.out.printf("Pass probability: %.1f%%%n", passProbability * 100);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>
#include <algorithm>

int main() {
    // Create a small demo CSV file so this example runs standalone.
    std::ofstream out("marks.csv");
    out << "name,marks\n";
    out << "Aditi,78\n";
    out << "Rahul,45\n";
    out << "Sneha,92\n";
    out << "Karan,33\n";
    out << "Meera,61\n";
    out.close();

    std::vector<std::string> names;
    std::vector<int> marks;

    std::ifstream in("marks.csv");
    std::string line;
    std::getline(in, line);  // skip the "name,marks" header row
    while (std::getline(in, line)) {
        std::stringstream ss(line);
        std::string name, markStr;
        std::getline(ss, name, ',');
        std::getline(ss, markStr, ',');
        names.push_back(name);
        marks.push_back(std::stoi(markStr));
    }

    int total = 0, highestIdx = 0, lowestIdx = 0;
    for (size_t i = 0; i < marks.size(); i++) {
        total += marks[i];
        if (marks[i] > marks[highestIdx]) highestIdx = i;
        if (marks[i] < marks[lowestIdx]) lowestIdx = i;
    }
    double average = static_cast<double>(total) / marks.size();

    std::vector<int> sorted = marks;
    std::sort(sorted.begin(), sorted.end());
    size_t n = sorted.size();
    double median = (n % 2 == 0) ? (sorted[n / 2 - 1] + sorted[n / 2]) / 2.0 : sorted[n / 2];

    int passed = 0;
    for (int m : marks) if (m >= 40) passed++;
    double passProbability = static_cast<double>(passed) / marks.size();

    printf("Average marks: %.2f\n", average);
    printf("Median marks: %.2f\n", median);
    printf("Highest scorer: %s with %d marks\n", names[highestIdx].c_str(), marks[highestIdx]);
    printf("Lowest scorer: %s with %d marks\n", names[lowestIdx].c_str(), marks[lowestIdx]);
    printf("Pass probability: %.1f%%\n", passProbability * 100);

    return 0;
}

```

### 6.1 Going further: pass probability from a normal distribution

Counting passes and dividing by the total gives the empirical probability. This is the actual observed rate.

The Probability and Statistics modules also cover a second way to estimate the same thing. Assume the marks roughly follow a normal distribution. Then use the mean and standard deviation to estimate the probability that a mark lands above the pass threshold even for a student you have not seen yet.

**python**

```python
import statistics  # for mean and population standard deviation
from math import erf, sqrt  # erf is the error function, the building block of the normal distribution formula


values = [78, 45, 92, 33, 61, 88, 39, 55, 74, 21]  # the same ten marks used throughout this project
mean = statistics.mean(values)  # average mark, the center point of the assumed normal distribution
std = statistics.pstdev(values)  # population standard deviation, how spread out the marks are


def normal_cdf(x: float, mu: float, sigma: float) -> float:
    """Probability that a normal random variable is at most x."""
    z = (x - mu) / sigma  # convert x into a z score: how many standard deviations away from the mean it is
    return 0.5 * (1 + erf(z / sqrt(2)))  # standard formula for the normal cumulative distribution function


pass_mark = 40  # the same pass threshold used in the earlier examples
probability_above_pass_mark = 1 - normal_cdf(pass_mark, mean, std)  # probability of scoring above the pass mark


if __name__ == "__main__":  # only runs when this file is executed directly
    print(f"Mean: {mean:.2f}, Std Dev: {std:.2f}")  # log the two numbers the estimate is built from
    print(f"Normal-distribution pass probability: {probability_above_pass_mark:.2f}")  # log the final estimate
    # Output: Mean: 58.60, Std Dev: 22.91
    #         Normal-distribution pass probability: 0.79

```

**java**

```java
public class NormalPassProbability {

    // Abramowitz and Stegun approximation, accurate to about 1.5e-7.
    static double erf(double x) {
        double sign = (x < 0) ? -1 : 1;
        x = Math.abs(x);

        double a1 =  0.254829592;
        double a2 = -0.284496736;
        double a3 =  1.421413741;
        double a4 = -1.453152027;
        double a5 =  1.061405429;
        double p  =  0.3275911;

        double t = 1.0 / (1.0 + p * x);
        double y = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * Math.exp(-x * x);

        return sign * y;
    }

    static double normalCdf(double x, double mu, double sigma) {
        double z = (x - mu) / sigma;  // convert x into a z score
        return 0.5 * (1 + erf(z / Math.sqrt(2)));
    }

    public static void main(String[] args) {
        int[] values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};
        double sum = 0;
        for (int v : values) sum += v;
        double mean = sum / values.length;

        double sqDiffSum = 0;
        for (int v : values) sqDiffSum += Math.pow(v - mean, 2);
        double std = Math.sqrt(sqDiffSum / values.length);  // population standard deviation

        int passMark = 40;
        double probabilityAbovePassMark = 1 - normalCdf(passMark, mean, std);

        System.out.printf("Mean: %.2f, Std Dev: %.2f%n", mean, std);
        System.out.printf("Normal-distribution pass probability: %.2f%n", probabilityAbovePassMark);
        // Output: Mean: 58.60, Std Dev: 22.91
        //         Normal-distribution pass probability: 0.79
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <cmath>
#include <vector>

double normalCdf(double x, double mu, double sigma) {
    double z = (x - mu) / sigma;  // convert x into a z score
    return 0.5 * (1 + std::erf(z / std::sqrt(2)));
}

int main() {
    std::vector<int> values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};

    double sum = 0;
    for (int v : values) sum += v;
    double mean = sum / values.size();

    double sqDiffSum = 0;
    for (int v : values) sqDiffSum += (v - mean) * (v - mean);
    double std = std::sqrt(sqDiffSum / values.size());  // population standard deviation

    int passMark = 40;
    double probabilityAbovePassMark = 1 - normalCdf(passMark, mean, std);

    printf("Mean: %.2f, Std Dev: %.2f\n", mean, std);
    printf("Normal-distribution pass probability: %.2f\n", probabilityAbovePassMark);
    // Output: Mean: 58.60, Std Dev: 22.91
    //         Normal-distribution pass probability: 0.79

    return 0;
}

```

The two numbers do not match exactly: 0.70 from direct counting versus 0.79 from the normal distribution estimate. That gap is itself a useful lesson.

Ten students is a small sample. The normal distribution is only an approximation of how real marks are spread out. So the two methods agreeing loosely not exactly is expected. It is not a bug.

![The same ten students feed two different pass probability estimates: an empirical probability of 0.70 counted directly and a normal distribution estimate of 0.79 based on the mean and standard deviation with a small sample explaining the gap between them](images/analyze-student-marks/1786001237465-897656203.png)

*Two ways to estimate the same probability and why a small class makes them disagree slightly.*

### 6.2 Quartiles and the interquartile range

The median splits a sorted class exactly in half. Quartiles go one step further and split it into four equal parts. Q1 marks the boundary of the bottom quarter of the class. Q3 marks the boundary of the top quarter.

The interquartile range or IQR is Q3 minus Q1. It describes how spread out the middle half of the class is and ignores the most extreme students at either end. That makes it a steadier spread measure than the plain range from section 2.2.

**python**

```python
import statistics


values = sorted([78, 45, 92, 33, 61, 88, 39, 55, 74, 21])  # quartiles need the marks sorted first

quartiles = statistics.quantiles(values, n=4)  # splits sorted data into four equal-sized parts
q1, median_q, q3 = quartiles  # quantiles(n=4) returns three cut points: [Q1, Q2 (median), Q3]
iqr = q3 - q1  # interquartile range: the spread of the middle fifty percent of the class


if __name__ == "__main__":
    print(f"Q1 (25th percentile): {q1:.2f}")  # boundary of the bottom quarter of the class
    print(f"Q2 (median, 50th percentile): {median_q:.2f}")  # same value the median section computed
    print(f"Q3 (75th percentile): {q3:.2f}")  # boundary of the top quarter of the class
    print(f"IQR: {iqr:.2f}")  # width of the middle fifty percent of the class
    # Output: Q1 (25th percentile): 37.50
    #         Q2 (median, 50th percentile): 58.00
    #         Q3 (75th percentile): 80.50
    #         IQR: 43.00

```

**java**

```java
import java.util.Arrays;

public class Quartiles {

    // Same interpolation method Python's statistics.quantiles uses by default,
    // so the numbers here match the Python version of this example exactly.
    static double percentile(int[] sorted, int i, int n) {
        int N = sorted.length;
        double j = i * (N + 1) / (double) n;
        int lo = (int) Math.floor(j);
        double frac = j - lo;
        double a = sorted[lo - 1];
        double b = sorted[lo];
        return a + frac * (b - a);
    }

    public static void main(String[] args) {
        int[] values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};
        int[] sorted = values.clone();
        Arrays.sort(sorted);

        double q1 = percentile(sorted, 1, 4);
        double q2 = percentile(sorted, 2, 4);
        double q3 = percentile(sorted, 3, 4);
        double iqr = q3 - q1;

        System.out.printf("Q1 (25th percentile): %.2f%n", q1);
        System.out.printf("Q2 (median, 50th percentile): %.2f%n", q2);
        System.out.printf("Q3 (75th percentile): %.2f%n", q3);
        System.out.printf("IQR: %.2f%n", iqr);
        // Output: Q1 (25th percentile): 37.50
        //         Q2 (median, 50th percentile): 58.00
        //         Q3 (75th percentile): 80.50
        //         IQR: 43.00
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <cmath>

double percentile(const std::vector<int>& sorted, int i, int n) {
    int N = static_cast<int>(sorted.size());
    double j = i * (N + 1) / static_cast<double>(n);
    int lo = static_cast<int>(std::floor(j));
    double frac = j - lo;
    double a = sorted[lo - 1];
    double b = sorted[lo];
    return a + frac * (b - a);
}

int main() {
    std::vector<int> values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};
    std::vector<int> sorted = values;
    std::sort(sorted.begin(), sorted.end());

    double q1 = percentile(sorted, 1, 4);
    double q2 = percentile(sorted, 2, 4);
    double q3 = percentile(sorted, 3, 4);
    double iqr = q3 - q1;

    printf("Q1 (25th percentile): %.2f\n", q1);
    printf("Q2 (median, 50th percentile): %.2f\n", q2);
    printf("Q3 (75th percentile): %.2f\n", q3);
    printf("IQR: %.2f\n", iqr);
    // Output: Q1 (25th percentile): 37.50
    //         Q2 (median, 50th percentile): 58.00
    //         Q3 (75th percentile): 80.50
    //         IQR: 43.00

    return 0;
}

```

![Sorted marks are split into quartiles: Q1 at the 25th percentile the median at the 50th percentile and Q3 at the 75th percentile with the interquartile range measured between Q1 and Q3](images/analyze-student-marks/1786001239105-739980759.png)

*Quartiles describe the shape of the class in more detail than the median alone.*

### 6.3 A command-line version with argparse

A script that only works when you edit its source code every time is annoying to reuse. Wrapping it with argparse turns it into a small command line tool. You can point it at any CSV file and any pass mark without touching the code.

The version below also writes its own demo CSV the first time it runs with no arguments. That way it produces real output immediately. It still works exactly as documented once you point it at your own file.

**python**

```python
import argparse  # standard library module for parsing command-line arguments
import csv  # standard library module for reading CSV files
import os  # used only to check whether the demo file already exists
import statistics


def write_demo_csv(path: str) -> None:
    """Create a small sample CSV so this script has something to read by default."""
    with open(path, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["name", "marks"])
        for name, mark in [("Aditi", 78), ("Rahul", 45), ("Sneha", 92), ("Karan", 33), ("Meera", 61)]:
            writer.writerow([name, mark])


def load_marks(csv_path: str) -> dict:
    """Read a two-column CSV (name, marks) into a dictionary."""
    marks = {}  # will hold every name mapped to its mark
    with open(csv_path, newline="") as f:  # newline="" avoids extra blank lines on some systems
        reader = csv.DictReader(f)  # reads each row as a dict using the header row as keys
        for row in reader:  # one row per student
            marks[row["name"]] = float(row["marks"])  # convert the text mark into a number
    return marks


def main():
    parser = argparse.ArgumentParser(description="Analyze a class of student marks.")  # describes the tool
    # nargs="?" makes csv_path optional, so running with no arguments still works out of the box.
    parser.add_argument("csv_path", nargs="?", default="marks.csv", help="Path to a CSV file with name, marks")
    parser.add_argument("--pass-mark", type=int, default=40, help="Minimum mark needed to pass")  # optional flag
    args = parser.parse_args()  # reads whatever the user typed on the command line

    if not os.path.exists(args.csv_path):  # first run: nothing to read yet, so create a demo file
        write_demo_csv(args.csv_path)
        print(f"No file found, wrote a demo file to {args.csv_path}")

    marks = load_marks(args.csv_path)  # load the file the user pointed at, or the demo file just written
    values = list(marks.values())  # just the numbers, for the statistics functions

    print(f"Average: {statistics.mean(values):.2f}")  # log the class average
    print(f"Median: {statistics.median(values):.2f}")  # log the middle score
    print(f"Pass probability: {sum(1 for v in values if v >= args.pass_mark) / len(values):.2f}")  # log pass rate


if __name__ == "__main__":  # only runs when this file is executed directly
    main()


# Run it plain to see it work immediately: python analyze.py
# Or point it at your own file: python analyze.py marks.csv --pass-mark 50

```

**java**

```java
import java.io.*;
import java.util.*;

public class AnalyzeCli {
    public static void main(String[] args) throws IOException {
        if (args.length < 1) {  // graceful usage message instead of crashing on missing input
            System.out.println("Usage: java AnalyzeCli <csv_path> [passMark]");
            return;
        }
        String csvPath = args[0];
        int passMark = args.length > 1 ? Integer.parseInt(args[1]) : 40;

        List<Integer> marks = new ArrayList<>();
        try (BufferedReader reader = new BufferedReader(new FileReader(csvPath))) {
            reader.readLine();  // skip the "name,marks" header row
            String line;
            while ((line = reader.readLine()) != null) {
                String[] parts = line.split(",");
                marks.add(Integer.parseInt(parts[1]));
            }
        }

        int total = 0;
        for (int m : marks) total += m;
        double average = (double) total / marks.size();

        List<Integer> sorted = new ArrayList<>(marks);
        Collections.sort(sorted);
        int n = sorted.size();
        double median = (n % 2 == 0) ? (sorted.get(n / 2 - 1) + sorted.get(n / 2)) / 2.0 : sorted.get(n / 2);

        long passed = marks.stream().filter(m -> m >= passMark).count();
        double passProbability = (double) passed / marks.size();

        System.out.printf("Average: %.2f%n", average);
        System.out.printf("Median: %.2f%n", median);
        System.out.printf("Pass probability: %.2f%n", passProbability);
    }
}

// Run it like this, pointing at a real CSV file: java AnalyzeCli marks.csv 40

```

**cpp**

```cpp
#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>
#include <algorithm>
#include <cstdlib>

int main(int argc, char* argv[]) {
    if (argc < 2) {  // graceful usage message instead of crashing on missing input
        std::cout << "Usage: ./analyze_cli <csv_path> [passMark]\n";
        return 0;
    }
    std::string csvPath = argv[1];
    int passMark = (argc > 2) ? std::atoi(argv[2]) : 40;

    std::vector<int> marks;
    std::ifstream in(csvPath);
    std::string line;
    std::getline(in, line);  // skip the "name,marks" header row
    while (std::getline(in, line)) {
        std::stringstream ss(line);
        std::string name, markStr;
        std::getline(ss, name, ',');
        std::getline(ss, markStr, ',');
        marks.push_back(std::stoi(markStr));
    }

    int total = 0;
    for (int m : marks) total += m;
    double average = static_cast<double>(total) / marks.size();

    std::vector<int> sorted = marks;
    std::sort(sorted.begin(), sorted.end());
    size_t n = sorted.size();
    double median = (n % 2 == 0) ? (sorted[n / 2 - 1] + sorted[n / 2]) / 2.0 : sorted[n / 2];

    int passed = 0;
    for (int m : marks) if (m >= passMark) passed++;
    double passProbability = static_cast<double>(passed) / marks.size();

    printf("Average: %.2f\n", average);
    printf("Median: %.2f\n", median);
    printf("Pass probability: %.2f\n", passProbability);

    return 0;
}

// Run it like this, pointing at a real CSV file: ./analyze_cli marks.csv 40

```

### 6.4 Visualizing the distribution with matplotlib

Numbers in a printed report are useful. But a chart makes the shape of a class instantly clear. A histogram shows where most students clustered. Marking the average and median as vertical lines shows at a glance whether the class is skewed.

**python**

```python
import matplotlib.pyplot as plt  # library for drawing charts
import statistics


values = [78, 45, 92, 33, 61, 88, 39, 55, 74, 21]  # the same ten marks used throughout this project
average = statistics.mean(values)
median = statistics.median(values)


plt.hist(values, bins=10, edgecolor="black")  # draw a histogram with ten bins, one per mark range
plt.axvline(average, linestyle="--", label=f"Average = {average:.1f}")  # vertical dashed line at the mean
plt.axvline(median, linestyle=":", label=f"Median = {median:.1f}")  # vertical dotted line at the median

plt.xlabel("Marks")  # label the horizontal axis
plt.ylabel("Number of Students")  # label the vertical axis
plt.title("Distribution of Student Marks")  # give the chart a title
plt.legend()  # show which dashed and dotted line is which


if __name__ == "__main__":
    plt.savefig("marks_distribution.png")  # save the chart to a file instead of only showing it on screen
    print("Saved chart to marks_distribution.png")  # confirm where the file went

```

**java**

```java
import java.util.Arrays;

public class MarksHistogram {
    public static void main(String[] args) {
        int[] values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};

        int total = 0;
        for (int v : values) total += v;
        double average = (double) total / values.length;

        int[] sorted = values.clone();
        Arrays.sort(sorted);
        int n = sorted.length;
        double median = (n % 2 == 0) ? (sorted[n / 2 - 1] + sorted[n / 2]) / 2.0 : sorted[n / 2];

        // Bucket marks into ten-point-wide bins: 0-9, 10-19, ..., 90-99.
        int[] bins = new int[10];
        for (int v : values) {
            int bin = Math.min(v / 10, 9);
            bins[bin]++;
        }

        System.out.println("Distribution of Student Marks");
        for (int i = 0; i < bins.length; i++) {
            String label = String.format("%3d-%3d", i * 10, i * 10 + 9);
            String bar = "*".repeat(bins[i]);
            System.out.printf("%s | %s (%d)%n", label, bar, bins[i]);
        }
        System.out.printf("Average = %.1f, Median = %.1f%n", average, median);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <string>
#include <cstdio>

int main() {
    std::vector<int> values = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};

    int total = 0;
    for (int v : values) total += v;
    double average = static_cast<double>(total) / values.size();

    std::vector<int> sorted = values;
    std::sort(sorted.begin(), sorted.end());
    size_t n = sorted.size();
    double median = (n % 2 == 0) ? (sorted[n / 2 - 1] + sorted[n / 2]) / 2.0 : sorted[n / 2];

    int bins[10] = {0};  // ten-point-wide bins: 0-9, 10-19, ..., 90-99
    for (int v : values) {
        int bin = std::min(v / 10, 9);
        bins[bin]++;
    }

    std::cout << "Distribution of Student Marks\n";
    for (int i = 0; i < 10; i++) {
        std::string bar(bins[i], '*');
        printf("%3d-%3d | %s (%d)\n", i * 10, i * 10 + 9, bar.c_str(), bins[i]);
    }
    printf("Average = %.1f, Median = %.1f\n", average, median);

    return 0;
}

```

---

## 7. Testing Your Code

A statistics function that looks right on one example can still hide a bug. Writing a few small deliberate tests catches mistakes early. This matters most for edge cases like a class of one student or nobody passing at all.

The tests below use pytest a popular Python testing library. Each one checks a single specific behavior instead of trying to test everything at once.

The analyze_marks function is defined again right inside this test file. That makes the file below fully self-contained and runnable on its own. In a real project it would instead be imported from the module in section 6.

**python**

```python
import statistics


def analyze_marks(marks: dict, pass_mark: int = 40) -> dict:
    """Same function from section 6, repeated here so this test file runs standalone."""
    values = list(marks.values())
    return {
        "average": round(statistics.mean(values), 2),
        "median": statistics.median(values),
        "highest": (max(marks, key=marks.get), max(values)),
        "lowest": (min(marks, key=marks.get), min(values)),
        "pass_probability": round(len([v for v in values if v >= pass_mark]) / len(values), 2),
    }


def test_average_is_correct():
    marks = {"A": 50, "B": 100}  # a simple, easy-to-check case
    result = analyze_marks(marks, pass_mark=40)
    assert result["average"] == 75.0  # (50 + 100) / 2, easy to verify by hand


def test_pass_probability_with_no_passes():
    marks = {"A": 10, "B": 20}  # both marks are below the pass threshold
    result = analyze_marks(marks, pass_mark=40)
    assert result["pass_probability"] == 0.0  # nobody passed, so the probability is zero


def test_pass_probability_with_all_passes():
    marks = {"A": 90, "B": 95}  # both marks are above the pass threshold
    result = analyze_marks(marks, pass_mark=40)
    assert result["pass_probability"] == 1.0  # everybody passed, so the probability is one


def test_single_student_class():
    marks = {"OnlyStudent": 60}  # edge case: a class of exactly one student
    result = analyze_marks(marks, pass_mark=40)
    assert result["highest"] == ("OnlyStudent", 60)  # the only student is both the highest
    assert result["lowest"] == ("OnlyStudent", 60)  # and the lowest, at the same time


# Run these with: pytest test_analyze.py

```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class AnalyzeMarksTest {

    // Same function from section 6, repeated here so this test file runs standalone.
    static Map<String, Object> analyzeMarks(Map<String, Integer> marks, int passMark) {
        int total = 0, count = 0, passedCount = 0;
        String highestName = null, lowestName = null;
        int highestScore = Integer.MIN_VALUE, lowestScore = Integer.MAX_VALUE;

        for (Map.Entry<String, Integer> entry : marks.entrySet()) {
            int score = entry.getValue();
            total += score;
            count++;
            if (score > highestScore) { highestScore = score; highestName = entry.getKey(); }
            if (score < lowestScore) { lowestScore = score; lowestName = entry.getKey(); }
            if (score >= passMark) passedCount++;
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("average", (double) total / count);
        result.put("highestName", highestName);
        result.put("lowestName", lowestName);
        result.put("passProbability", (double) passedCount / count);
        return result;
    }

    static int passed = 0, failed = 0;

    static void check(String testName, boolean condition) {
        if (condition) {
            passed++;
            System.out.println("PASS: " + testName);
        } else {
            failed++;
            System.out.println("FAIL: " + testName);
        }
    }

    public static void main(String[] args) {
        Map<String, Integer> averageCase = new LinkedHashMap<>();
        averageCase.put("A", 50);
        averageCase.put("B", 100);
        check("average is correct", (double) analyzeMarks(averageCase, 40).get("average") == 75.0);

        Map<String, Integer> noPasses = new LinkedHashMap<>();
        noPasses.put("A", 10);
        noPasses.put("B", 20);
        check("pass probability with no passes", (double) analyzeMarks(noPasses, 40).get("passProbability") == 0.0);

        Map<String, Integer> allPasses = new LinkedHashMap<>();
        allPasses.put("A", 90);
        allPasses.put("B", 95);
        check("pass probability with all passes", (double) analyzeMarks(allPasses, 40).get("passProbability") == 1.0);

        Map<String, Integer> singleStudent = new LinkedHashMap<>();
        singleStudent.put("OnlyStudent", 60);
        Map<String, Object> result = analyzeMarks(singleStudent, 40);
        check("single student is both highest and lowest",
              result.get("highestName").equals("OnlyStudent") && result.get("lowestName").equals("OnlyStudent"));

        System.out.println(passed + " passed, " + failed + " failed");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <climits>

struct Student { std::string name; int mark; };

struct Report {
    double average;
    std::string highestName; int highestScore;
    std::string lowestName; int lowestScore;
    double passProbability;
};

Report analyzeMarks(const std::vector<Student>& marks, int passMark) {
    long total = 0;
    int count = 0, passedCount = 0;
    std::string highestName, lowestName;
    int highestScore = INT_MIN, lowestScore = INT_MAX;

    for (const auto& s : marks) {
        total += s.mark;
        count++;
        if (s.mark > highestScore) { highestScore = s.mark; highestName = s.name; }
        if (s.mark < lowestScore) { lowestScore = s.mark; lowestName = s.name; }
        if (s.mark >= passMark) passedCount++;
    }

    Report r;
    r.average = static_cast<double>(total) / count;
    r.highestName = highestName; r.highestScore = highestScore;
    r.lowestName = lowestName; r.lowestScore = lowestScore;
    r.passProbability = static_cast<double>(passedCount) / count;
    return r;
}

int passedTests = 0, failedTests = 0;

void check(const std::string& testName, bool condition) {
    if (condition) {
        passedTests++;
        std::cout << "PASS: " << testName << "\n";
    } else {
        failedTests++;
        std::cout << "FAIL: " << testName << "\n";
    }
}

int main() {
    check("average is correct", analyzeMarks({{"A", 50}, {"B", 100}}, 40).average == 75.0);
    check("pass probability with no passes", analyzeMarks({{"A", 10}, {"B", 20}}, 40).passProbability == 0.0);
    check("pass probability with all passes", analyzeMarks({{"A", 90}, {"B", 95}}, 40).passProbability == 1.0);

    Report single = analyzeMarks({{"OnlyStudent", 60}}, 40);
    check("single student is both highest and lowest",
          single.highestName == "OnlyStudent" && single.lowestName == "OnlyStudent");

    std::cout << passedTests << " passed, " << failedTests << " failed\n";
    return 0;
}

```

Notice that each test uses a tiny hand-picked set of marks instead of the full ten-student example. Smaller inputs make it obvious what the correct answer should be. That makes the test easy to trust.

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| statistics (standard library) | mean median mode stdev and quantiles with no install needed | Small scripts quick checks teaching examples |
| pandas | Loads CSV files computes column-wise mean and median in one line | Any real dataset bigger than a hand-typed list |
| numpy | Fast array math the engine pandas itself is built on | Large datasets or when pandas already loaded the data as arrays |
| scipy.stats | Full probability distributions including the normal CDF used above | When the normal-distribution estimate needs to be exact instead of hand-rolled |
| matplotlib | Histograms and bar charts of the mark distribution | Turning the report into a visual for a dashboard or presentation |
| argparse (standard library) | Turns a script into a proper command-line tool with flags | Whenever the script needs to run against different files or settings |
| pytest | A simple way to write and run automated tests | Any version of this project meant to be trusted and reused |

---

## 9. Advantages and Limitations

![The same class scores shown feeding two different summaries: the mean gets pulled down by one very low outlier score while the median stays close to the middle of the class](images/analyze-student-marks/1786001235924-860192951.png)

*One outlier score moves the mean far more than it moves the median.*

| Statistic | Strength | Limitation |
|---|---|---|
| Average | Uses every single mark easy to explain | One extreme score very high or very low can shift it noticeably |
| Median | Ignores extreme outliers more stable for skewed classes | Ignores exactly how far above or below the middle other scores are |
| Mode | Highlights a genuinely common score | Can be missing entirely if every mark in the class is different |
| Range | Fast to compute easy to explain | Only looks at two students ignores everyone else in between |
| Empirical pass probability | Exactly matches what actually happened in this class | Cannot say anything about a student who has not taken the test yet |
| Normal-distribution probability | Can estimate a probability for a hypothetical future student | Only accurate if marks are genuinely close to a normal distribution that small classes rarely are |

---

## 10. Best Practices

- Validate marks before computing anything: reject or flag values below 0 or above the maximum possible score.
- Decide up front how missing marks are handled. Drop them from the calculation or treat them as a zero. Document the choice since the two give very different averages.
- Never hardcode the pass mark inside the calculation function. Pass it in as a parameter since every school and every exam sets its own threshold.
- Round only when displaying a result not while computing it. That keeps intermediate calculations precise.
- Report the average and the median together rather than picking one. Together they reveal whether the class is skewed by a few very high or very low scores.
- Write at least a few automated tests especially for edge cases like an empty class or a class of one student.
- Keep the statistics function separate from the printing or logging code. That way the same calculation can be reused in a script a test or a web endpoint without any change.

---

## 11. Common Mistakes and How to Avoid Them

Most bugs in a project like this come from the same handful of mistakes. They repeat across different codebases. Knowing them in advance makes them much faster to spot.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Computing the average before removing missing marks | A blank treated as zero silently drags the average down | Clean and validate marks first as shown in section 4.2 |
| Using the sample standard deviation formula on a full class | Slightly overstates the spread when the class is the entire population not a sample of it | Use the population version statistics.pstdev unless the class truly is a sample |
| Hardcoding the pass mark as a plain number inside the function | Every new exam with a different pass mark forces a code change | Pass the pass mark in as a parameter as done throughout this project |
| Rounding a value early then using the rounded version in later math | Small rounding errors quietly compound across several calculations | Round only at the very end right before printing or displaying |
| Assuming max() always returns the unique highest scorer | If two students are tied for the highest mark only one name is returned | Decide explicitly whether ties should return one name or a list of every tied student |

---

## 12. Real Company Usage

![Student marks data flowing into a school ERP analytics module that feeds a teacher dashboard and checks each student against an at-risk threshold notifying parents and teachers when a student needs attention](images/analyze-student-marks/1786001243881-89440976.png)

*The same statistics powering an at-risk alert not just a report.*

School ERP systems and learning platforms run this same pipeline behind the scenes. A teacher dashboard shows the class average and pass rate after every test.

A parent notification fires when a child's marks fall below a set threshold. A university computing a semester GPA distribution runs the same core statistics from this project. It just applies them at a larger scale and wires them into an alerting system instead of a single printed report.

---

## 13. Hands-on Project: Build and Extend It

Build the plain dictionary version from section 6 first. Confirm the printed numbers match the worked example in section 5. Then extend it in whichever direction is most useful to you.

- Swap the hardcoded dictionary for a real marks.csv file using the pandas version. Test it on a class of thirty or more students.
- Add letter grades. Turn each numeric mark into a grade band for example A for 85 and above B for 70 to 84 and so on. Report how many students fall into each band.
- Plot a histogram of the marks with matplotlib. Mark the average and median as vertical lines on the same chart as shown in section 6.4.
- Add a command line argument for the pass mark using the argparse version from section 6.3. The same script then works for an exam where 40 is passing and another where 50 is passing.
- Compute the quartiles and interquartile range from section 6.2 for a much larger simulated class. See how the IQR changes as the class grows more or less consistent.
- Compute the normal-distribution pass probability from section 6.1 for a much larger simulated class. Compare how much closer it gets to the empirical pass probability as the class size grows.
- Write a small pytest suite before you trust the script with real student data. Use section 7 as a starting point.

![All student marks are assigned into grade bands: A for 85 and above B for 70 to 84 C for 50 to 69 D for 40 to 49 and F for below 40](images/analyze-student-marks/1786001240738-45091668.png)

*Turning raw marks into grade bands uses the same check and count pattern as pass probability just with five buckets instead of two.*

---

## 14. Production Tips and Debugging

Two bugs show up constantly in real versions of this project. The first is dividing by zero students that happens the moment a class list is empty. Always check the length before dividing.

The second is a silent type error when a mark gets read as text instead of a number from a CSV. Pandas will not always catch this on its own. Explicitly convert and validate the marks column after loading.

A script meant to run once and print a report is fine with plain print statements. A script meant to run automatically every time a quiz closes should use the logging module instead. Results then get timestamped and can be searched later instead of scrolling past in a terminal.

The version below comments every line and guards against the empty-class bug directly.

**python**

```python
import logging  # standard library module for structured, timestamped log messages


logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")  # configure log format once
logger = logging.getLogger("student_marks_analyzer")  # a named logger so log lines show where they came from


def safe_pass_probability(marks: list, pass_mark: int) -> float:
    if not marks:  # guard against an empty class list before dividing by its length
        logger.warning("No marks provided, cannot compute pass probability")  # log the problem instead of crashing
        return 0.0  # a safe default when there is nothing to compute

    passed = sum(1 for m in marks if m >= pass_mark)  # count how many marks meet or beat the threshold
    probability = passed / len(marks)  # passes divided by the total number of marks
    logger.info("Pass probability: %.2f (%d of %d passed)", probability, passed, len(marks))  # log with context
    return probability  # return the number so the caller can use it too, not just see it in the log


if __name__ == "__main__":  # only runs when this file is executed directly
    safe_pass_probability([78, 45, 92, 33, 61, 88, 39, 55, 74, 21], pass_mark=40)  # run once, the log line shows it
    # Output includes a timestamped log line such as:
    # 2026-08-06 10:00:00 INFO Pass probability: 0.70 (7 of 10 passed)

```

**java**

```java
import java.util.logging.Logger;

public class SafePassProbability {
    private static final Logger logger = Logger.getLogger("student_marks_analyzer");

    static double safePassProbability(int[] marks, int passMark) {
        if (marks.length == 0) {  // guard against an empty class before dividing by its length
            logger.warning("No marks provided, cannot compute pass probability");
            return 0.0;
        }
        int passed = 0;
        for (int m : marks) if (m >= passMark) passed++;
        double probability = (double) passed / marks.length;
        logger.info(String.format("Pass probability: %.2f (%d of %d passed)", probability, passed, marks.length));
        return probability;
    }

    public static void main(String[] args) {
        int[] marks = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};
        safePassProbability(marks, 40);
        // Output includes a timestamped log line such as:
        // INFO: Pass probability: 0.70 (7 of 10 passed)
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <chrono>
#include <ctime>
#include <iomanip>
#include <sstream>
#include <cstdio>

void logMessage(const std::string& level, const std::string& message) {
    auto now = std::chrono::system_clock::now();
    std::time_t nowTime = std::chrono::system_clock::to_time_t(now);
    std::tm localTm = *std::localtime(&nowTime);

    std::ostringstream oss;
    oss << std::put_time(&localTm, "%Y-%m-%d %H:%M:%S");
    std::cout << oss.str() << " " << level << " " << message << "\n";
}

double safePassProbability(const std::vector<int>& marks, int passMark) {
    if (marks.empty()) {  // guard against an empty class before dividing by its length
        logMessage("WARNING", "No marks provided, cannot compute pass probability");
        return 0.0;
    }

    int passed = 0;
    for (int m : marks) if (m >= passMark) passed++;
    double probability = static_cast<double>(passed) / marks.size();

    char buf[100];
    snprintf(buf, sizeof(buf), "Pass probability: %.2f (%d of %zu passed)", probability, passed, marks.size());
    logMessage("INFO", buf);

    return probability;
}

int main() {
    std::vector<int> marks = {78, 45, 92, 33, 61, 88, 39, 55, 74, 21};
    safePassProbability(marks, 40);
    // Output includes a timestamped log line such as:
    // 2026-08-06 10:00:00 INFO Pass probability: 0.70 (7 of 10 passed)
    return 0;
}

```

---

## 15. Performance at Scale

Ten students is nothing for a computer. A plain Python loop and a vectorized numpy version run at the same speed for this project's example. That stops being true the moment a school district loads marks for a hundred thousand students.

A plain Python loop touches one number at a time in pure Python. That carries real overhead per step. NumPy instead pushes the whole array down into fast compiled code and computes the average over all of it at once.

**python**

```python
import time  # standard library module for measuring how long code takes to run
import numpy as np  # library for fast array math


rng = np.random.default_rng(seed=42)  # a seeded random generator, so results are repeatable
marks = rng.integers(0, 101, size=100_000)  # simulate a hundred thousand marks between 0 and 100

start = time.perf_counter()  # start a stopwatch
total = 0
for mark in marks:  # plain Python loop, one mark at a time
    total += mark
average_loop = total / len(marks)
loop_seconds = time.perf_counter() - start  # stop the stopwatch


start = time.perf_counter()  # start a fresh stopwatch
average_vectorized = marks.mean()  # numpy computes the average over the whole array at once
vector_seconds = time.perf_counter() - start


if __name__ == "__main__":
    print(f"Loop average: {average_loop:.2f} in {loop_seconds:.4f} seconds")  # the slower, one-at-a-time version
    print(f"Vectorized average: {average_vectorized:.2f} in {vector_seconds:.4f} seconds")  # the faster version

```

**java**

```java
import java.util.Random;
import java.util.stream.IntStream;

public class PerformanceCompare {
    public static void main(String[] args) {
        Random rng = new Random(42);
        int size = 100_000;
        int[] marks = new int[size];
        for (int i = 0; i < size; i++) marks[i] = rng.nextInt(101);

        long start = System.nanoTime();
        long total = 0;
        for (int m : marks) total += m;  // plain loop, one mark at a time
        double averageLoop = (double) total / size;
        long loopNanos = System.nanoTime() - start;

        start = System.nanoTime();
        double averageStream = IntStream.of(marks).average().orElse(0);  // built-in stream average
        long streamNanos = System.nanoTime() - start;

        System.out.printf("Loop average: %.2f in %.4f ms%n", averageLoop, loopNanos / 1_000_000.0);
        System.out.printf("Stream average: %.2f in %.4f ms%n", averageStream, streamNanos / 1_000_000.0);
        // On most machines the plain loop is already just as fast as the stream version,
        // sometimes faster, since Java's JIT compiler optimizes the simple loop very well.
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <random>
#include <chrono>
#include <numeric>
#include <cstdio>

int main() {
    std::mt19937 rng(42);
    std::uniform_int_distribution<int> dist(0, 100);

    const int size = 100000;
    std::vector<int> marks(size);
    for (int i = 0; i < size; i++) marks[i] = dist(rng);

    auto start = std::chrono::high_resolution_clock::now();
    long total = 0;
    for (int m : marks) total += m;  // plain loop, one mark at a time
    double averageLoop = static_cast<double>(total) / size;
    auto loopDuration = std::chrono::high_resolution_clock::now() - start;

    start = std::chrono::high_resolution_clock::now();
    double averageAccumulate = std::accumulate(marks.begin(), marks.end(), 0.0) / size;  // standard library sum
    auto accumulateDuration = std::chrono::high_resolution_clock::now() - start;

    printf("Loop average: %.2f in %.4f ms\n", averageLoop,
           std::chrono::duration<double, std::milli>(loopDuration).count());
    printf("std::accumulate average: %.2f in %.4f ms\n", averageAccumulate,
           std::chrono::duration<double, std::milli>(accumulateDuration).count());
    // Both versions run at essentially native speed here, unlike the Python
    // comparison, since C++ has no separate slow interpreted path to begin with.

    return 0;
}

```

Run this on your own machine. The vectorized version will typically finish tens of times faster than the loop even though both compute the exact same average.

![One hundred thousand marks are processed two ways: a plain Python loop that takes several seconds and vectorized NumPy math over the whole array that finishes in milliseconds](images/analyze-student-marks/1786001242238-340133891.png)

*The same math computed two different ways at very different speeds.*

---

## 16. Frequently Asked Questions

Q: What if two students have the same highest mark?

A: The plain max() based version returns only one name whichever the dictionary happens to check first. If ties genuinely matter filter the whole list for every student whose mark equals the highest value instead of only taking one.

Q: Why does this project use population standard deviation instead of sample standard deviation?

A: Because the class in this example is treated as the entire population being described not a smaller sample drawn from some larger group. If your marks really are a sample use statistics.stdev instead of statistics.pstdev.

Q: What if the marks are not out of 100?

A: Nothing here assumes a maximum of 100 specifically. Adjust PASS_MARK and the grade band boundaries to whatever scale your exam actually uses.

Q: Can this project handle more than one subject per student?

A: Yes. Run the same analyze_marks function once per subject column or extend it to also compute a per-student average across every subject they took.

Q: What happens if a student was absent and has no mark at all?

A: That is exactly what section 4.2 is for. A missing mark should be dropped or explicitly flagged before it ever reaches the average median or pass probability calculations.

Q: Is pass probability really the same idea as probability from the Probability module?

A: Yes. Counting passes and dividing by the total is exactly the relative frequency definition of probability using observed data instead of a theoretical model.

Q: Why compute both the empirical and the normal-distribution pass probability?

A: The empirical number is exact but only describes this specific class. The normal-distribution estimate lets you reason about a new or hypothetical student who has not taken the test yet.

Q: How should I actually choose a pass mark?

A: That is a policy decision made by a school or exam board not something this script computes on its own. The code just needs the number passed in as a parameter.

Q: Can this really scale to an entire school with thousands of students?

A: Yes comfortably. Section 15 shows that numpy handles a hundred thousand marks in milliseconds far beyond what any single school needs.

Q: What is the one-sentence difference between mean and median?

A: The mean spreads the class total evenly across every student while the median simply finds whoever is standing in the middle once everyone is lined up by score.

Q: Why does the mode sometimes not exist for a class?

A: If every single student scores a different mark no value repeats. There is no single most common score. Some tools report no mode at all in that case. Others report every mark as tied.

Q: Should I use the range or the interquartile range?

A: The range is quicker to compute and easier to explain but the interquartile range from section 6.2 ignores extreme outliers and usually describes a real class more fairly.

Q: Does this project work for anything other than exam marks?

A: Yes. The same five or six functions apply to any list of numbers attached to names or IDs for example ratings response times or scores from a survey.

Q: Why round to two decimal places specifically?

A: It is simply a readable convention for percentages and averages out of 100. Nothing in the underlying math requires exactly two decimal places adjust it to whatever precision your report needs.

Q: What is the fastest way to get all of this running on my own machine?

A: Start with the plain dictionary version in section 6. Run it exactly as written. Confirm the output matches this page. Then swap in your own class of marks.

---

## 17. Quick Reference: Formulas at a Glance

Every statistic covered in this project comes down to a short formula. This table is meant to be a fast lookup once you already understand the ideas behind each one.

| Statistic | Formula | Plain-English meaning |
|---|---|---|
| Average (mean) | sum of marks divided by count of marks | Add every mark divide by how many students there are |
| Median | middle value of the sorted marks | The value standing in the physical middle of the sorted class |
| Mode | the mark that occurs most often | The mark that shows up more than any other |
| Range | highest mark minus lowest mark | The gap between the best and worst score |
| Pass probability | count of passing marks divided by count of all marks | The fraction of the class that met or beat the pass mark |
| Population standard deviation | square root of the average squared distance from the mean | How far marks typically sit from the average |
| Interquartile range (IQR) | Q3 minus Q1 | The width of the middle fifty percent of the class |

---

## 18. Self-Check: Test Your Understanding

Try these five small questions by hand before moving on. Each one uses a tiny class small enough to check with mental math. The worked answer follows right after.

A class of five students scores 40 40 60 80 and 100. What is the average?

Answer: add all five marks. 40 plus 40 plus 60 plus 80 plus 100 equals 320. Divide by 5. That gives an average of 64.

Using that same class what is the median?

Answer: sorted the marks are 40 40 60 80 100. The middle value is the third of five: 60.

What is the mode of that class?

Answer: 40 appears twice. That is more than any other mark. So the mode is 40.

With a pass mark of 50 what is the pass probability for that class?

Answer: the marks meeting or beating 50 are 60 80 and 100. That is three out of five students. The pass probability is 0.6 or 60 percent.

What is the range of that class?

Answer: the highest mark is 100. The lowest mark is 40. The range is 60.

---

## 19. Summary

This project turns seven separate ideas into one small reusable pipeline: average median mode range highest lowest and pass probability.

Each number by itself is easy to compute. But reading them together is what actually tells you something useful about a class of students. Average against median for skew. Empirical probability against the normal-distribution estimate for confidence.

Along the way this project also covered validating messy real-world data a single-pass algorithm quartiles a command-line tool a chart automated tests and how the same math behaves at the scale of a hundred thousand students instead of ten.

Every concept used here traces straight back to the Statistics and Probability foundations: mean median and quartiles from the Statistics module standard deviation and probability from the Probability module.

Building this project end to end is the fastest way to see those separate lessons work together in one real piece of software. That means every diagram and every commented line of code not just reading about the ideas.

