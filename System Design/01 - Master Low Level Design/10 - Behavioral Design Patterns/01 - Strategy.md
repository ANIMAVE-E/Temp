# Strategy

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/strategy

> The **Strategy Design Pattern **is a behavioral pattern that lets you swap out how something gets done without changing the code that asks for it to be done.

Think of it as a plug-in system. The context does not care which algorithm runs it just hands the work off to whatever strategy is currently plugged in.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245787652-dbcc956e.png

- The same task can be done in multiple ways and the choice needs to change on the fly
- You are tired of if-else chains that keep growing every time a new approach is added
- You want each algorithm neatly boxed in its own class, not tangled up with everything else

Let's build a simple example and see how Strategy cleans things up.

---

## 1. The Problem: Sorting a List of Students

Imagine you are building a student management system. One feature you need is sorting students but the sorting criteria keeps changing depending on what the user wants:

- Sort by Name
- Sort by Grade
- Sort by Age
- Sort by Roll Number

Your first attempt might look like this:

**javascript**

```javascript
class StudentSorterNaive {
    public void sortStudents(List<Student> students, String type) {

        if ("NAME".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Name...");
            students.sort((a, b) -> a.getName().compareTo(b.getName()));

        } else if ("GRADE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Grade...");
            students.sort((a, b) -> Double.compare(b.getGrade(), a.getGrade()));

        } else if ("AGE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Age...");
            students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));

        } else if ("ROLL".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Roll Number...");
            students.sort((a, b) -> Integer.compare(a.getRoll(), b.getRoll()));

        } else {
            throw new IllegalArgumentException("Unknown sort type: " + type);
        }
    }
}
```

**python**

```python
class Student:
    def __init__(self, name, grade, age, roll):
        self.name = name
        self.grade = grade
        self.age = age
        self.roll = roll

    def __repr__(self):
        return f"{self.name}(grade={self.grade}, age={self.age}, roll={self.roll})"


class StudentSorterNaive:
    def sort_students(self, students, sort_type):
        sort_type = sort_type.upper()

        if sort_type == "NAME":
            print("Sorting by Name...")
            students.sort(key=lambda s: s.name)

        elif sort_type == "GRADE":
            print("Sorting by Grade...")
            students.sort(key=lambda s: s.grade, reverse=True)

        elif sort_type == "AGE":
            print("Sorting by Age...")
            students.sort(key=lambda s: s.age)

        elif sort_type == "ROLL":
            print("Sorting by Roll Number...")
            students.sort(key=lambda s: s.roll)

        else:
            raise ValueError(f"Unknown sort type: {sort_type}")


if __name__ == "__main__":
    students = [
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2),
    ]

    sorter = StudentSorterNaive()
    sorter.sort_students(students, "NAME")
    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie", 88.5, 21, 3));
        students.add(new Student("Alice", 92.0, 19, 1));
        students.add(new Student("Bob", 75.0, 20, 2));

        StudentSorterNaive sorter = new StudentSorterNaive();
        sorter.sortStudents(students, "NAME");
        System.out.println(students);
    }
}

class Student {
    private String name;
    private double grade;
    private int age;
    private int roll;

    public Student(String name, double grade, int age, int roll) {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public String getName() { return name; }
    public double getGrade() { return grade; }
    public int getAge() { return age; }
    public int getRoll() { return roll; }

    @Override
    public String toString() {
        return name + "(grade=" + grade + ", age=" + age + ", roll=" + roll + ")";
    }
}

class StudentSorterNaive {
    public void sortStudents(List<Student> students, String type) {

        if ("NAME".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Name...");
            students.sort((a, b) -> a.getName().compareTo(b.getName()));

        } else if ("GRADE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Grade...");
            students.sort((a, b) -> Double.compare(b.getGrade(), a.getGrade()));

        } else if ("AGE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Age...");
            students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));

        } else if ("ROLL".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Roll Number...");
            students.sort((a, b) -> Integer.compare(a.getRoll(), b.getRoll()));

        } else {
            throw new IllegalArgumentException("Unknown sort type: " + type);
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <stdexcept>
#include <iomanip>
using namespace std;

class Student {
public:
    Student(string name, double grade, int age, int roll)
        : name(name), grade(grade), age(age), roll(roll) {}

    string getName() const { return name; }
    double getGrade() const { return grade; }
    int getAge() const { return age; }
    int getRoll() const { return roll; }

private:
    string name;
    double grade;
    int age;
    int roll;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName() << "(grade=" << fixed << setprecision(1) << s.getGrade()
       << ", age=" << s.getAge() << ", roll=" << s.getRoll() << ")";
    return os;
}

class StudentSorterNaive {
public:
    void sortStudents(vector<Student>& students, const string& type) {
        if (type == "NAME") {
            cout << "Sorting by Name..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getName() < b.getName();
            });
        } else if (type == "GRADE") {
            cout << "Sorting by Grade..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getGrade() > b.getGrade();
            });
        } else if (type == "AGE") {
            cout << "Sorting by Age..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getAge() < b.getAge();
            });
        } else if (type == "ROLL") {
            cout << "Sorting by Roll Number..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getRoll() < b.getRoll();
            });
        } else {
            throw invalid_argument("Unknown sort type: " + type);
        }
    }
};

int main() {
    vector<Student> students = {
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2)
    };

    StudentSorterNaive sorter;
    sorter.sortStudents(students, "NAME");
    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie", 88.5, 21, 3));
        students.Add(new Student("Alice", 92.0, 19, 1));
        students.Add(new Student("Bob", 75.0, 20, 2));

        StudentSorterNaive sorter = new StudentSorterNaive();
        sorter.SortStudents(students, "NAME");
        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

class Student
{
    private string name;
    private double grade;
    private int age;
    private int roll;

    public Student(string name, double grade, int age, int roll)
    {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public string GetName() { return name; }
    public double GetGrade() { return grade; }
    public int GetAge() { return age; }
    public int GetRoll() { return roll; }

    public override string ToString()
    {
        return name + "(grade=" + grade.ToString("0.0", CultureInfo.InvariantCulture) + ", age=" + age + ", roll=" + roll + ")";
    }
}

class StudentSorterNaive
{
    public void SortStudents(List<Student> students, string type)
    {
        if (string.Equals("NAME", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Name...");
            students.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
        }
        else if (string.Equals("GRADE", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Grade...");
            students.Sort((a, b) => b.GetGrade().CompareTo(a.GetGrade()));
        }
        else if (string.Equals("AGE", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Age...");
            students.Sort((a, b) => a.GetAge().CompareTo(b.GetAge()));
        }
        else if (string.Equals("ROLL", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Roll Number...");
            students.Sort((a, b) => a.GetRoll().CompareTo(b.GetRoll()));
        }
        else
        {
            throw new ArgumentException("Unknown sort type: " + type);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type Student struct {
	name  string
	grade float64
	age   int
	roll  int
}

func NewStudent(name string, grade float64, age int, roll int) *Student {
	return &Student{name: name, grade: grade, age: age, roll: roll}
}

func (s *Student) Name() string   { return s.name }
func (s *Student) Grade() float64 { return s.grade }
func (s *Student) Age() int       { return s.age }
func (s *Student) Roll() int      { return s.roll }

func (s *Student) String() string {
	return fmt.Sprintf("%s(grade=%.1f, age=%d, roll=%d)", s.name, s.grade, s.age, s.roll)
}

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type StudentSorterNaive struct{}

func (StudentSorterNaive) SortStudents(students []*Student, sortType string) {
	if strings.EqualFold("NAME", sortType) {
		fmt.Println("Sorting by Name...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Name() < students[j].Name() })
	} else if strings.EqualFold("GRADE", sortType) {
		fmt.Println("Sorting by Grade...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Grade() > students[j].Grade() })
	} else if strings.EqualFold("AGE", sortType) {
		fmt.Println("Sorting by Age...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Age() < students[j].Age() })
	} else if strings.EqualFold("ROLL", sortType) {
		fmt.Println("Sorting by Roll Number...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Roll() < students[j].Roll() })
	} else {
		panic("Unknown sort type: " + sortType)
	}
}

func main() {
	students := []*Student{
		NewStudent("Charlie", 88.5, 21, 3),
		NewStudent("Alice", 92.0, 19, 1),
		NewStudent("Bob", 75.0, 20, 2),
	}

	sorter := StudentSorterNaive{}
	sorter.SortStudents(students, "NAME")
	fmt.Println(formatStudents(students))
}

```

**Client Code**

**javascript**

```javascript
public class StudentAppV1 {
    public static void main(String[] args) {
        StudentSorterNaive sorter = new StudentSorterNaive();
        List<Student> students = getStudents();

        sorter.sortStudents(students, "NAME");
        sorter.sortStudents(students, "GRADE");
        sorter.sortStudents(students, "AGE");

        // Want to add sort by Attendance?
        // Back to modifying this class again...
    }
}
```

**python**

```python
class Student:
    def __init__(self, name, grade, age, roll):
        self.name = name
        self.grade = grade
        self.age = age
        self.roll = roll


class StudentSorterNaive:
    def sort_students(self, students, sort_type):
        sort_type = sort_type.upper()

        if sort_type == "NAME":
            print("Sorting by Name...")
            students.sort(key=lambda s: s.name)

        elif sort_type == "GRADE":
            print("Sorting by Grade...")
            students.sort(key=lambda s: s.grade, reverse=True)

        elif sort_type == "AGE":
            print("Sorting by Age...")
            students.sort(key=lambda s: s.age)

        elif sort_type == "ROLL":
            print("Sorting by Roll Number...")
            students.sort(key=lambda s: s.roll)

        else:
            raise ValueError(f"Unknown sort type: {sort_type}")


def get_students():
    return [
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2),
    ]


if __name__ == "__main__":
    sorter = StudentSorterNaive()
    students = get_students()

    sorter.sort_students(students, "NAME")
    sorter.sort_students(students, "GRADE")
    sorter.sort_students(students, "AGE")

    # Want to add sort by Attendance?
    # Back to modifying this class again...
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StudentAppV1.main(args);
    }
}

class Student {
    private String name;
    private double grade;
    private int age;
    private int roll;

    public Student(String name, double grade, int age, int roll) {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public String getName() { return name; }
    public double getGrade() { return grade; }
    public int getAge() { return age; }
    public int getRoll() { return roll; }
}

class StudentSorterNaive {
    public void sortStudents(List<Student> students, String type) {

        if ("NAME".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Name...");
            students.sort((a, b) -> a.getName().compareTo(b.getName()));

        } else if ("GRADE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Grade...");
            students.sort((a, b) -> Double.compare(b.getGrade(), a.getGrade()));

        } else if ("AGE".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Age...");
            students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));

        } else if ("ROLL".equalsIgnoreCase(type)) {
            System.out.println("Sorting by Roll Number...");
            students.sort((a, b) -> Integer.compare(a.getRoll(), b.getRoll()));

        } else {
            throw new IllegalArgumentException("Unknown sort type: " + type);
        }
    }
}

class StudentAppV1 {
    static List<Student> getStudents() {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie", 88.5, 21, 3));
        students.add(new Student("Alice", 92.0, 19, 1));
        students.add(new Student("Bob", 75.0, 20, 2));
        return students;
    }

    public static void main(String[] args) {
        StudentSorterNaive sorter = new StudentSorterNaive();
        List<Student> students = getStudents();

        sorter.sortStudents(students, "NAME");
        sorter.sortStudents(students, "GRADE");
        sorter.sortStudents(students, "AGE");

        // Want to add sort by Attendance?
        // Back to modifying this class again...
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <stdexcept>
using namespace std;

class Student {
public:
    Student(string name, double grade, int age, int roll)
        : name(name), grade(grade), age(age), roll(roll) {}

    string getName() const { return name; }
    double getGrade() const { return grade; }
    int getAge() const { return age; }
    int getRoll() const { return roll; }

private:
    string name;
    double grade;
    int age;
    int roll;
};

class StudentSorterNaive {
public:
    void sortStudents(vector<Student>& students, const string& type) {
        if (type == "NAME") {
            cout << "Sorting by Name..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getName() < b.getName();
            });
        } else if (type == "GRADE") {
            cout << "Sorting by Grade..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getGrade() > b.getGrade();
            });
        } else if (type == "AGE") {
            cout << "Sorting by Age..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getAge() < b.getAge();
            });
        } else if (type == "ROLL") {
            cout << "Sorting by Roll Number..." << endl;
            sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
                return a.getRoll() < b.getRoll();
            });
        } else {
            throw invalid_argument("Unknown sort type: " + type);
        }
    }
};

vector<Student> getStudents() {
    return {
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2)
    };
}

int main() {
    StudentSorterNaive sorter;
    vector<Student> students = getStudents();

    sorter.sortStudents(students, "NAME");
    sorter.sortStudents(students, "GRADE");
    sorter.sortStudents(students, "AGE");

    // Want to add sort by Attendance?
    // Back to modifying this class again...
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class StudentAppV1
{
    static List<Student> GetStudents()
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie", 88.5, 21, 3));
        students.Add(new Student("Alice", 92.0, 19, 1));
        students.Add(new Student("Bob", 75.0, 20, 2));
        return students;
    }

    static void Main(string[] args)
    {
        StudentSorterNaive sorter = new StudentSorterNaive();
        List<Student> students = GetStudents();

        sorter.SortStudents(students, "NAME");
        sorter.SortStudents(students, "GRADE");
        sorter.SortStudents(students, "AGE");
    }
}

class Student
{
    private string name;
    private double grade;
    private int age;
    private int roll;

    public Student(string name, double grade, int age, int roll)
    {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public string GetName() { return name; }
    public double GetGrade() { return grade; }
    public int GetAge() { return age; }
    public int GetRoll() { return roll; }

    public override string ToString()
    {
        return name + "(grade=" + grade.ToString("0.0", CultureInfo.InvariantCulture) + ", age=" + age + ", roll=" + roll + ")";
    }
}

class StudentSorterNaive
{
    public void SortStudents(List<Student> students, string type)
    {
        if (string.Equals("NAME", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Name...");
            students.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
        }
        else if (string.Equals("GRADE", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Grade...");
            students.Sort((a, b) => b.GetGrade().CompareTo(a.GetGrade()));
        }
        else if (string.Equals("AGE", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Age...");
            students.Sort((a, b) => a.GetAge().CompareTo(b.GetAge()));
        }
        else if (string.Equals("ROLL", type, StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("Sorting by Roll Number...");
            students.Sort((a, b) => a.GetRoll().CompareTo(b.GetRoll()));
        }
        else
        {
            throw new ArgumentException("Unknown sort type: " + type);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type Student struct {
	name  string
	grade float64
	age   int
	roll  int
}

func NewStudent(name string, grade float64, age int, roll int) *Student {
	return &Student{name: name, grade: grade, age: age, roll: roll}
}

func (s *Student) Name() string   { return s.name }
func (s *Student) Grade() float64 { return s.grade }
func (s *Student) Age() int       { return s.age }
func (s *Student) Roll() int      { return s.roll }

func (s *Student) String() string {
	return fmt.Sprintf("%s(grade=%.1f, age=%d, roll=%d)", s.name, s.grade, s.age, s.roll)
}

type StudentSorterNaive struct{}

func (StudentSorterNaive) SortStudents(students []*Student, sortType string) {
	if strings.EqualFold("NAME", sortType) {
		fmt.Println("Sorting by Name...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Name() < students[j].Name() })
	} else if strings.EqualFold("GRADE", sortType) {
		fmt.Println("Sorting by Grade...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Grade() > students[j].Grade() })
	} else if strings.EqualFold("AGE", sortType) {
		fmt.Println("Sorting by Age...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Age() < students[j].Age() })
	} else if strings.EqualFold("ROLL", sortType) {
		fmt.Println("Sorting by Roll Number...")
		sort.SliceStable(students, func(i, j int) bool { return students[i].Roll() < students[j].Roll() })
	} else {
		panic("Unknown sort type: " + sortType)
	}
}

func getStudents() []*Student {
	return []*Student{
		NewStudent("Charlie", 88.5, 21, 3),
		NewStudent("Alice", 92.0, 19, 1),
		NewStudent("Bob", 75.0, 20, 2),
	}
}

func main() {
	sorter := StudentSorterNaive{}
	students := getStudents()

	sorter.SortStudents(students, "NAME")
	sorter.SortStudents(students, "GRADE")
	sorter.SortStudents(students, "AGE")
}

```

This works for now. But watch what happens as requirements grow.

---

#### Where This Falls Apart

**1. Violates Open/Closed Principle** Every new sorting option means cracking open `StudentSorterNaive` and adding another branch. A class that should be stable keeps getting modified.

**2. Bloated Conditional Logic** The if-else chain grows with every new sort type. The method becomes long, hard to read, and easy to break.

**3. Hard to Test** Every sorting algorithm is buried inside one giant method. To test grade sorting you have to wire up the entire sorter and pass the right string. There is no way to test each algorithm on its own.

**4. Risk of Duplication** If another screen in the app needs student sorting, you copy this logic across. Now you have two places to update every time something changes.

**5. Too Much Responsibility** `StudentSorterNaive` knows every single sorting algorithm in detail. It should only be responsible for triggering the sort not owning every version of it.

---

#### What We Actually Need

A better design should:

- Give each sorting algorithm its own dedicated class
- Let new sort options be added without touching any existing code
- Allow the sorter to work without knowing which algorithm is running
- Make every algorithm independently testable in isolation
- Support swapping sort strategies at runtime based on user choice

This is exactly what the Strategy Pattern delivers.

---

## 2. Understanding the Strategy Pattern

The Strategy Pattern defines a family of algorithms, boxes each one up in its own class, and lets you swap them in and out freely. The algorithm changes the code that uses it does not.

Two core ideas define it:

**1. Encapsulated Algorithms** Every algorithm lives in its own class behind a shared interface. The logic is self-contained and completely isolated from everything around it.

**2. Runtime Swapping** The context holds a reference to the interface, not any specific class. You can plug in a different strategy at any point without touching the context at all.

> **Note**
> 
> **Real-World Analogy**
> 
>  Think about how you might sort a pile of exam papers. You have several options:- Sort by name alphabetically for the attendance sheet
> - Sort by grade for the results board
> - Sort by age for a demographic report
> - Sort by roll number for the register
> 
> Each of these is a sorting strategy. You are the context you decide which approach fits the situation. The task of "sorting papers" never changes. Only the method you pick does.

![image.png](../images/strategy/1778245787736-e701fd5d.png)

---

#### The Three Participants

**1. Strategy Interface `SortStrategy`** The shared contract every algorithm must fulfill. It declares one method `sort()` and that is all the context ever needs to know about it.

**2. Concrete Strategies `SortByName`, `SortByGrade`, `SortByAge`** Each class owns exactly one sorting algorithm and nothing else. They are fully interchangeable because they all speak the same interface.

**3. Context `StudentSorter`** The class that actually gets called by the rest of the app. It holds a reference to a `SortStrategy`and delegates the sorting work entirely to it. It does not know or care which strategy is plugged in it just calls `sort()` and lets the strategy handle the rest.

---

## 3. How It Works

The Strategy workflow is simple. The context does not change only the strategy plugged into it does.

![image.png](../images/strategy/1778245787860-0936fbb2.png)

**Step 1:**The client creates a concrete strategy for example`SortByName`.

**Step 2:**The client passes it to`StudentSorter`through the constructor or a setter.

**Step 3:**The context stores it as a`SortStrategy`reference it never sees the concrete class.

**Step 4:**When sorting is needed, the context calls`sort()`on the strategy and lets it do the work.

**Step 5:**To change behavior, the client swaps in a new strategy. The context code does not change at all.

---

## 4. Implementing the Strategy Pattern

Let's refactor the student sorter using the Strategy Pattern. One class per algorithm, zero if-else chains.

![image.png](../images/strategy/1778245787968-d3a43195.png)

---

##### Step 1: Define the Strategy Interface

**javascript**

```javascript
interface SortStrategy {
    void sort(List<Student> students);
}
```

**python**

```python
class Student:
    def __init__(self, name):
        self.name = name

    def __repr__(self):
        return self.name


# Python has no formal interface keyword, so SortStrategy is just documented
# as "anything with a sort(students) callable".
class SortStrategy:
    def sort(self, students):
        raise NotImplementedError


if __name__ == "__main__":
    students = [Student("Charlie"), Student("Alice"), Student("Bob")]

    by_name = lambda lst: lst.sort(key=lambda s: s.name)
    by_name(students)

    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie"));
        students.add(new Student("Alice"));
        students.add(new Student("Bob"));

        SortStrategy byName = list -> list.sort((a, b) -> a.getName().compareTo(b.getName()));
        byName.sort(students);

        System.out.println(students);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;

    public Student(String name) {
        this.name = name;
    }

    public String getName() { return name; }

    @Override
    public String toString() { return name; }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <functional>
using namespace std;

class Student {
public:
    explicit Student(string name) : name(name) {}
    string getName() const { return name; }
private:
    string name;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName();
    return os;
}

// SortStrategy: any callable that sorts a vector<Student> in place.
using SortStrategy = function<void(vector<Student>&)>;

int main() {
    vector<Student> students = { Student("Charlie"), Student("Alice"), Student("Bob") };

    SortStrategy byName = [](vector<Student>& list) {
        sort(list.begin(), list.end(), [](const Student& a, const Student& b) {
            return a.getName() < b.getName();
        });
    };
    byName(students);

    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie"));
        students.Add(new Student("Alice"));
        students.Add(new Student("Bob"));

        SortStrategy byName = list => list.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
        byName(students);

        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

delegate void SortStrategy(List<Student> students);

class Student
{
    private string name;

    public Student(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }

    public override string ToString() { return name; }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type SortStrategy func(students []*Student)

type Student struct {
	name string
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) Name() string { return s.name }

func (s *Student) String() string { return s.name }

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	students := []*Student{
		NewStudent("Charlie"),
		NewStudent("Alice"),
		NewStudent("Bob"),
	}

	var byName SortStrategy = func(list []*Student) {
		sort.SliceStable(list, func(i, j int) bool { return list[i].Name() < list[j].Name() })
	}
	byName(students)

	fmt.Println(formatStudents(students))
}

```

##### Step 2: Implement Concrete Strategies

**SortByName**

**javascript**

```javascript
class SortByName implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Name...");
        students.sort((a, b) -> a.getName().compareTo(b.getName()));
    }
}
```

**python**

```python
class Student:
    def __init__(self, name):
        self.name = name

    def __repr__(self):
        return self.name


class SortByName:
    def sort(self, students):
        print("Sorting by Name...")
        students.sort(key=lambda s: s.name)


if __name__ == "__main__":
    students = [Student("Charlie"), Student("Alice"), Student("Bob")]

    strategy = SortByName()
    strategy.sort(students)

    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie"));
        students.add(new Student("Alice"));
        students.add(new Student("Bob"));

        SortStrategy strategy = new SortByName();
        strategy.sort(students);

        System.out.println(students);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;

    public Student(String name) {
        this.name = name;
    }

    public String getName() { return name; }

    @Override
    public String toString() { return name; }
}

class SortByName implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Name...");
        students.sort((a, b) -> a.getName().compareTo(b.getName()));
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

class Student {
public:
    explicit Student(string name) : name(name) {}
    string getName() const { return name; }
private:
    string name;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName();
    return os;
}

class SortStrategy {
public:
    virtual void sort(vector<Student>& students) = 0;
    virtual ~SortStrategy() = default;
};

class SortByName : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Name..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getName() < b.getName();
        });
    }
};

int main() {
    vector<Student> students = { Student("Charlie"), Student("Alice"), Student("Bob") };

    SortByName strategy;
    strategy.sort(students);

    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie"));
        students.Add(new Student("Alice"));
        students.Add(new Student("Bob"));

        SortStrategy strategy = new SortByName();
        strategy.Sort(students);

        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

interface SortStrategy
{
    void Sort(List<Student> students);
}

class Student
{
    private string name;

    public Student(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }

    public override string ToString() { return name; }
}

class SortByName : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Name...");
        students.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type SortStrategy interface {
	Sort(students []*Student)
}

type Student struct {
	name string
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) Name() string { return s.name }

func (s *Student) String() string { return s.name }

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type SortByName struct{}

func (SortByName) Sort(students []*Student) {
	fmt.Println("Sorting by Name...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Name() < students[j].Name() })
}

func main() {
	students := []*Student{
		NewStudent("Charlie"),
		NewStudent("Alice"),
		NewStudent("Bob"),
	}

	var strategy SortStrategy = SortByName{}
	strategy.Sort(students)

	fmt.Println(formatStudents(students))
}

```

**SortByAge**

**javascript**

```javascript
class SortByAge implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Age...");
        students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));
    }
}
```

**python**

```python
class Student:
    def __init__(self, name, age):
        self.name = name
        self.age = age

    def __repr__(self):
        return f"{self.name}({self.age})"


class SortByAge:
    def sort(self, students):
        print("Sorting by Age...")
        students.sort(key=lambda s: s.age)


if __name__ == "__main__":
    students = [Student("Charlie", 21), Student("Alice", 19), Student("Bob", 20)]

    strategy = SortByAge()
    strategy.sort(students)

    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie", 21));
        students.add(new Student("Alice", 19));
        students.add(new Student("Bob", 20));

        SortStrategy strategy = new SortByAge();
        strategy.sort(students);

        System.out.println(students);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;
    private int age;

    public Student(String name, int age) {
        this.name = name;
        this.age = age;
    }

    public String getName() { return name; }
    public int getAge() { return age; }

    @Override
    public String toString() { return name + "(" + age + ")"; }
}

class SortByAge implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Age...");
        students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

class Student {
public:
    Student(string name, int age) : name(name), age(age) {}
    string getName() const { return name; }
    int getAge() const { return age; }
private:
    string name;
    int age;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName() << "(" << s.getAge() << ")";
    return os;
}

class SortStrategy {
public:
    virtual void sort(vector<Student>& students) = 0;
    virtual ~SortStrategy() = default;
};

class SortByAge : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Age..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getAge() < b.getAge();
        });
    }
};

int main() {
    vector<Student> students = { Student("Charlie", 21), Student("Alice", 19), Student("Bob", 20) };

    SortByAge strategy;
    strategy.sort(students);

    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie", 21));
        students.Add(new Student("Alice", 19));
        students.Add(new Student("Bob", 20));

        SortStrategy strategy = new SortByAge();
        strategy.Sort(students);

        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

interface SortStrategy
{
    void Sort(List<Student> students);
}

class Student
{
    private string name;
    private int age;

    public Student(string name, int age)
    {
        this.name = name;
        this.age = age;
    }

    public string GetName() { return name; }
    public int GetAge() { return age; }

    public override string ToString() { return name + "(" + age + ")"; }
}

class SortByAge : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Age...");
        students.Sort((a, b) => a.GetAge().CompareTo(b.GetAge()));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type SortStrategy interface {
	Sort(students []*Student)
}

type Student struct {
	name string
	age  int
}

func NewStudent(name string, age int) *Student {
	return &Student{name: name, age: age}
}

func (s *Student) Name() string { return s.name }
func (s *Student) Age() int     { return s.age }

func (s *Student) String() string { return fmt.Sprintf("%s(%d)", s.name, s.age) }

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type SortByAge struct{}

func (SortByAge) Sort(students []*Student) {
	fmt.Println("Sorting by Age...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Age() < students[j].Age() })
}

func main() {
	students := []*Student{
		NewStudent("Charlie", 21),
		NewStudent("Alice", 19),
		NewStudent("Bob", 20),
	}

	var strategy SortStrategy = SortByAge{}
	strategy.Sort(students)

	fmt.Println(formatStudents(students))
}

```

**SortByRoll**

**javascript**

```javascript
class SortByAge implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Age...");
        students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));
    }
}
```

**python**

```python
class Student:
    def __init__(self, name, roll):
        self.name = name
        self.roll = roll

    def __repr__(self):
        return f"{self.name}(roll={self.roll})"


class SortByRoll:
    def sort(self, students):
        print("Sorting by Roll Number...")
        students.sort(key=lambda s: s.roll)


if __name__ == "__main__":
    students = [Student("Charlie", 3), Student("Alice", 1), Student("Bob", 2)]

    strategy = SortByRoll()
    strategy.sort(students)

    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie", 3));
        students.add(new Student("Alice", 1));
        students.add(new Student("Bob", 2));

        SortStrategy strategy = new SortByRoll();
        strategy.sort(students);

        System.out.println(students);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;
    private int roll;

    public Student(String name, int roll) {
        this.name = name;
        this.roll = roll;
    }

    public String getName() { return name; }
    public int getRoll() { return roll; }

    @Override
    public String toString() { return name + "(roll=" + roll + ")"; }
}

class SortByRoll implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Roll Number...");
        students.sort((a, b) -> Integer.compare(a.getRoll(), b.getRoll()));
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

class Student {
public:
    Student(string name, int roll) : name(name), roll(roll) {}
    string getName() const { return name; }
    int getRoll() const { return roll; }
private:
    string name;
    int roll;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName() << "(roll=" << s.getRoll() << ")";
    return os;
}

class SortStrategy {
public:
    virtual void sort(vector<Student>& students) = 0;
    virtual ~SortStrategy() = default;
};

class SortByRoll : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Roll Number..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getRoll() < b.getRoll();
        });
    }
};

int main() {
    vector<Student> students = { Student("Charlie", 3), Student("Alice", 1), Student("Bob", 2) };

    SortByRoll strategy;
    strategy.sort(students);

    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie", 3));
        students.Add(new Student("Alice", 1));
        students.Add(new Student("Bob", 2));

        SortStrategy strategy = new SortByRoll();
        strategy.Sort(students);

        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

interface SortStrategy
{
    void Sort(List<Student> students);
}

class Student
{
    private string name;
    private int roll;

    public Student(string name, int roll)
    {
        this.name = name;
        this.roll = roll;
    }

    public string GetName() { return name; }
    public int GetRoll() { return roll; }

    public override string ToString() { return name + "(roll=" + roll + ")"; }
}

class SortByRoll : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Roll Number...");
        students.Sort((a, b) => a.GetRoll().CompareTo(b.GetRoll()));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

type SortStrategy interface {
	Sort(students []*Student)
}

type Student struct {
	name string
	roll int
}

func NewStudent(name string, roll int) *Student {
	return &Student{name: name, roll: roll}
}

func (s *Student) Name() string { return s.name }
func (s *Student) Roll() int    { return s.roll }

func (s *Student) String() string { return fmt.Sprintf("%s(roll=%d)", s.name, s.roll) }

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type SortByRoll struct{}

func (SortByRoll) Sort(students []*Student) {
	fmt.Println("Sorting by Roll Number...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Roll() < students[j].Roll() })
}

func main() {
	students := []*Student{
		NewStudent("Charlie", 3),
		NewStudent("Alice", 1),
		NewStudent("Bob", 2),
	}

	var strategy SortStrategy = SortByRoll{}
	strategy.Sort(students)

	fmt.Println(formatStudents(students))
}

```

Each class owns exactly one algorithm and nothing else.`SortByGrade`knows about grades.`SortByAge`knows about ages. Neither knows the other exists.

##### Step 3: Create the Context Class

**javascript**

```javascript
class StudentSorter {
    private SortStrategy strategy;

    public StudentSorter(SortStrategy strategy) {
        this.strategy = strategy;
    }

    public void setStrategy(SortStrategy strategy) {
        System.out.println("Strategy switched to: " + strategy.getClass().getSimpleName());
        this.strategy = strategy;
    }

    public void doSort(List<Student> students) {
        if (strategy == null) {
            throw new IllegalStateException("No sort strategy set.");
        }
        strategy.sort(students);
    }
}
```

**python**

```python
class Student:
    def __init__(self, name):
        self.name = name

    def __repr__(self):
        return self.name


class SortByName:
    def sort(self, students):
        print("Sorting by Name...")
        students.sort(key=lambda s: s.name)


class StudentSorter:
    def __init__(self, strategy):
        self.strategy = strategy

    def set_strategy(self, strategy):
        print(f"Strategy switched to: {type(strategy).__name__}")
        self.strategy = strategy

    def do_sort(self, students):
        if self.strategy is None:
            raise ValueError("No sort strategy set.")
        self.strategy.sort(students)


if __name__ == "__main__":
    students = [Student("Charlie"), Student("Alice"), Student("Bob")]

    sorter = StudentSorter(SortByName())
    sorter.do_sort(students)

    print(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie"));
        students.add(new Student("Alice"));
        students.add(new Student("Bob"));

        StudentSorter sorter = new StudentSorter(new SortByName());
        sorter.doSort(students);

        System.out.println(students);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;

    public Student(String name) {
        this.name = name;
    }

    public String getName() { return name; }

    @Override
    public String toString() { return name; }
}

class SortByName implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Name...");
        students.sort((a, b) -> a.getName().compareTo(b.getName()));
    }
}

class StudentSorter {
    private SortStrategy strategy;

    public StudentSorter(SortStrategy strategy) {
        this.strategy = strategy;
    }

    public void setStrategy(SortStrategy strategy) {
        System.out.println("Strategy switched to: " + strategy.getClass().getSimpleName());
        this.strategy = strategy;
    }

    public void doSort(List<Student> students) {
        if (strategy == null) {
            throw new IllegalStateException("No sort strategy set.");
        }
        strategy.sort(students);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <memory>
#include <stdexcept>
using namespace std;

class Student {
public:
    explicit Student(string name) : name(name) {}
    string getName() const { return name; }
private:
    string name;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName();
    return os;
}

class SortStrategy {
public:
    virtual void sort(vector<Student>& students) = 0;
    virtual string name() const = 0;
    virtual ~SortStrategy() = default;
};

class SortByName : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Name..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getName() < b.getName();
        });
    }
    string name() const override { return "SortByName"; }
};

class StudentSorter {
public:
    explicit StudentSorter(shared_ptr<SortStrategy> strategy) : strategy(strategy) {}

    void setStrategy(shared_ptr<SortStrategy> newStrategy) {
        cout << "Strategy switched to: " << newStrategy->name() << endl;
        strategy = newStrategy;
    }

    void doSort(vector<Student>& students) {
        if (!strategy) {
            throw runtime_error("No sort strategy set.");
        }
        strategy->sort(students);
    }

private:
    shared_ptr<SortStrategy> strategy;
};

int main() {
    vector<Student> students = { Student("Charlie"), Student("Alice"), Student("Bob") };

    StudentSorter sorter(make_shared<SortByName>());
    sorter.doSort(students);

    cout << "[";
    for (size_t i = 0; i < students.size(); i++) cout << (i ? ", " : "") << students[i];
    cout << "]" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie"));
        students.Add(new Student("Alice"));
        students.Add(new Student("Bob"));

        StudentSorter sorter = new StudentSorter(new SortByName());
        sorter.DoSort(students);

        Console.WriteLine("[" + string.Join(", ", students) + "]");
    }
}

interface SortStrategy
{
    void Sort(List<Student> students);
}

class Student
{
    private string name;

    public Student(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }

    public override string ToString() { return name; }
}

class SortByName : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Name...");
        students.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
    }
}

class StudentSorter
{
    private SortStrategy strategy;

    public StudentSorter(SortStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void SetStrategy(SortStrategy strategy)
    {
        Console.WriteLine("Strategy switched to: " + strategy.GetType().Name);
        this.strategy = strategy;
    }

    public void DoSort(List<Student> students)
    {
        if (strategy == null)
        {
            throw new InvalidOperationException("No sort strategy set.");
        }
        strategy.Sort(students);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"reflect"
	"sort"
	"strings"
)

type SortStrategy interface {
	Sort(students []*Student)
}

type Student struct {
	name string
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) Name() string { return s.name }

func (s *Student) String() string { return s.name }

func formatStudents(students []*Student) string {
	parts := make([]string, len(students))
	for i, s := range students {
		parts[i] = s.String()
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type SortByName struct{}

func (SortByName) Sort(students []*Student) {
	fmt.Println("Sorting by Name...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Name() < students[j].Name() })
}

type StudentSorter struct {
	strategy SortStrategy
}

func NewStudentSorter(strategy SortStrategy) *StudentSorter {
	return &StudentSorter{strategy: strategy}
}

func (s *StudentSorter) SetStrategy(strategy SortStrategy) {
	fmt.Println("Strategy switched to: " + reflect.TypeOf(strategy).Name())
	s.strategy = strategy
}

func (s *StudentSorter) DoSort(students []*Student) {
	if s.strategy == nil {
		panic("No sort strategy set.")
	}
	s.strategy.Sort(students)
}

func main() {
	students := []*Student{
		NewStudent("Charlie"),
		NewStudent("Alice"),
		NewStudent("Bob"),
	}

	sorter := NewStudentSorter(SortByName{})
	sorter.DoSort(students)

	fmt.Println(formatStudents(students))
}

```

The context is deliberately simple. It stores a strategy, lets you swap it, and delegates the sort. That is all it does.

##### Step 4: Client Code

**javascript**

```javascript
public class StudentAppV2 {
    public static void main(String[] args) {
        List<Student> students = getStudents();

        SortStrategy byName  = new SortByName();
        SortStrategy byGrade = new SortByGrade();
        SortStrategy byAge   = new SortByAge();
        SortStrategy byRoll  = new SortByRoll();

        StudentSorter sorter = new StudentSorter(byName);

        System.out.println("--- Sort by Name ---");
        sorter.doSort(students);

        System.out.println("\n--- Switch to Grade ---");
        sorter.setStrategy(byGrade);
        sorter.doSort(students);

        System.out.println("\n--- Switch to Age ---");
        sorter.setStrategy(byAge);
        sorter.doSort(students);

        System.out.println("\n--- Switch to Roll ---");
        sorter.setStrategy(byRoll);
        sorter.doSort(students);
    }
}
```

**python**

```python
class Student:
    def __init__(self, name, grade, age, roll):
        self.name = name
        self.grade = grade
        self.age = age
        self.roll = roll

    def __repr__(self):
        return f"{self.name}(grade={self.grade}, age={self.age}, roll={self.roll})"


class SortByName:
    def sort(self, students):
        print("Sorting by Name...")
        students.sort(key=lambda s: s.name)


class SortByGrade:
    def sort(self, students):
        print("Sorting by Grade...")
        students.sort(key=lambda s: s.grade, reverse=True)


class SortByAge:
    def sort(self, students):
        print("Sorting by Age...")
        students.sort(key=lambda s: s.age)


class SortByRoll:
    def sort(self, students):
        print("Sorting by Roll Number...")
        students.sort(key=lambda s: s.roll)


class StudentSorter:
    def __init__(self, strategy):
        self.strategy = strategy

    def set_strategy(self, strategy):
        print(f"Strategy switched to: {type(strategy).__name__}")
        self.strategy = strategy

    def do_sort(self, students):
        if self.strategy is None:
            raise ValueError("No sort strategy set.")
        self.strategy.sort(students)


def get_students():
    return [
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2),
    ]


if __name__ == "__main__":
    students = get_students()

    by_name = SortByName()
    by_grade = SortByGrade()
    by_age = SortByAge()
    by_roll = SortByRoll()

    sorter = StudentSorter(by_name)

    print("--- Sort by Name ---")
    sorter.do_sort(students)

    print("\n--- Switch to Grade ---")
    sorter.set_strategy(by_grade)
    sorter.do_sort(students)

    print("\n--- Switch to Age ---")
    sorter.set_strategy(by_age)
    sorter.do_sort(students)

    print("\n--- Switch to Roll ---")
    sorter.set_strategy(by_roll)
    sorter.do_sort(students)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StudentAppV2.main(args);
    }
}

interface SortStrategy {
    void sort(List<Student> students);
}

class Student {
    private String name;
    private double grade;
    private int age;
    private int roll;

    public Student(String name, double grade, int age, int roll) {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public String getName() { return name; }
    public double getGrade() { return grade; }
    public int getAge() { return age; }
    public int getRoll() { return roll; }

    @Override
    public String toString() {
        return name + "(grade=" + grade + ", age=" + age + ", roll=" + roll + ")";
    }
}

class SortByName implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Name...");
        students.sort((a, b) -> a.getName().compareTo(b.getName()));
    }
}

class SortByGrade implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Grade...");
        students.sort((a, b) -> Double.compare(b.getGrade(), a.getGrade()));
    }
}

class SortByAge implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Age...");
        students.sort((a, b) -> Integer.compare(a.getAge(), b.getAge()));
    }
}

class SortByRoll implements SortStrategy {
    @Override
    public void sort(List<Student> students) {
        System.out.println("Sorting by Roll Number...");
        students.sort((a, b) -> Integer.compare(a.getRoll(), b.getRoll()));
    }
}

class StudentSorter {
    private SortStrategy strategy;

    public StudentSorter(SortStrategy strategy) {
        this.strategy = strategy;
    }

    public void setStrategy(SortStrategy strategy) {
        System.out.println("Strategy switched to: " + strategy.getClass().getSimpleName());
        this.strategy = strategy;
    }

    public void doSort(List<Student> students) {
        if (strategy == null) {
            throw new IllegalStateException("No sort strategy set.");
        }
        strategy.sort(students);
    }
}

class StudentAppV2 {
    static List<Student> getStudents() {
        List<Student> students = new ArrayList<>();
        students.add(new Student("Charlie", 88.5, 21, 3));
        students.add(new Student("Alice", 92.0, 19, 1));
        students.add(new Student("Bob", 75.0, 20, 2));
        return students;
    }

    public static void main(String[] args) {
        List<Student> students = getStudents();

        SortStrategy byName  = new SortByName();
        SortStrategy byGrade = new SortByGrade();
        SortStrategy byAge   = new SortByAge();
        SortStrategy byRoll  = new SortByRoll();

        StudentSorter sorter = new StudentSorter(byName);

        System.out.println("--- Sort by Name ---");
        sorter.doSort(students);

        System.out.println("\n--- Switch to Grade ---");
        sorter.setStrategy(byGrade);
        sorter.doSort(students);

        System.out.println("\n--- Switch to Age ---");
        sorter.setStrategy(byAge);
        sorter.doSort(students);

        System.out.println("\n--- Switch to Roll ---");
        sorter.setStrategy(byRoll);
        sorter.doSort(students);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <memory>
#include <stdexcept>
using namespace std;

class Student {
public:
    Student(string name, double grade, int age, int roll)
        : name(name), grade(grade), age(age), roll(roll) {}

    string getName() const { return name; }
    double getGrade() const { return grade; }
    int getAge() const { return age; }
    int getRoll() const { return roll; }

private:
    string name;
    double grade;
    int age;
    int roll;
};

ostream& operator<<(ostream& os, const Student& s) {
    os << s.getName() << "(grade=" << s.getGrade() << ", age=" << s.getAge() << ", roll=" << s.getRoll() << ")";
    return os;
}

class SortStrategy {
public:
    virtual void sort(vector<Student>& students) = 0;
    virtual string name() const = 0;
    virtual ~SortStrategy() = default;
};

class SortByName : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Name..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getName() < b.getName();
        });
    }
    string name() const override { return "SortByName"; }
};

class SortByGrade : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Grade..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getGrade() > b.getGrade();
        });
    }
    string name() const override { return "SortByGrade"; }
};

class SortByAge : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Age..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getAge() < b.getAge();
        });
    }
    string name() const override { return "SortByAge"; }
};

class SortByRoll : public SortStrategy {
public:
    void sort(vector<Student>& students) override {
        cout << "Sorting by Roll Number..." << endl;
        std::sort(students.begin(), students.end(), [](const Student& a, const Student& b) {
            return a.getRoll() < b.getRoll();
        });
    }
    string name() const override { return "SortByRoll"; }
};

class StudentSorter {
public:
    explicit StudentSorter(shared_ptr<SortStrategy> strategy) : strategy(strategy) {}

    void setStrategy(shared_ptr<SortStrategy> newStrategy) {
        cout << "Strategy switched to: " << newStrategy->name() << endl;
        strategy = newStrategy;
    }

    void doSort(vector<Student>& students) {
        if (!strategy) {
            throw runtime_error("No sort strategy set.");
        }
        strategy->sort(students);
    }

private:
    shared_ptr<SortStrategy> strategy;
};

vector<Student> getStudents() {
    return {
        Student("Charlie", 88.5, 21, 3),
        Student("Alice", 92.0, 19, 1),
        Student("Bob", 75.0, 20, 2)
    };
}

int main() {
    vector<Student> students = getStudents();

    auto byName  = make_shared<SortByName>();
    auto byGrade = make_shared<SortByGrade>();
    auto byAge   = make_shared<SortByAge>();
    auto byRoll  = make_shared<SortByRoll>();

    StudentSorter sorter(byName);

    cout << "--- Sort by Name ---" << endl;
    sorter.doSort(students);

    cout << "\n--- Switch to Grade ---" << endl;
    sorter.setStrategy(byGrade);
    sorter.doSort(students);

    cout << "\n--- Switch to Age ---" << endl;
    sorter.setStrategy(byAge);
    sorter.doSort(students);

    cout << "\n--- Switch to Roll ---" << endl;
    sorter.setStrategy(byRoll);
    sorter.doSort(students);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

interface SortStrategy
{
    void Sort(List<Student> students);
}

class Student
{
    private string name;
    private double grade;
    private int age;
    private int roll;

    public Student(string name, double grade, int age, int roll)
    {
        this.name = name;
        this.grade = grade;
        this.age = age;
        this.roll = roll;
    }

    public string GetName() { return name; }
    public double GetGrade() { return grade; }
    public int GetAge() { return age; }
    public int GetRoll() { return roll; }

    public override string ToString()
    {
        return name + "(grade=" + grade.ToString("0.0", CultureInfo.InvariantCulture) + ", age=" + age + ", roll=" + roll + ")";
    }
}

class SortByName : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Name...");
        students.Sort((a, b) => string.CompareOrdinal(a.GetName(), b.GetName()));
    }
}

class SortByGrade : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Grade...");
        students.Sort((a, b) => b.GetGrade().CompareTo(a.GetGrade()));
    }
}

class SortByAge : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Age...");
        students.Sort((a, b) => a.GetAge().CompareTo(b.GetAge()));
    }
}

class SortByRoll : SortStrategy
{
    public void Sort(List<Student> students)
    {
        Console.WriteLine("Sorting by Roll Number...");
        students.Sort((a, b) => a.GetRoll().CompareTo(b.GetRoll()));
    }
}

class StudentSorter
{
    private SortStrategy strategy;

    public StudentSorter(SortStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void SetStrategy(SortStrategy strategy)
    {
        Console.WriteLine("Strategy switched to: " + strategy.GetType().Name);
        this.strategy = strategy;
    }

    public void DoSort(List<Student> students)
    {
        if (strategy == null)
        {
            throw new InvalidOperationException("No sort strategy set.");
        }
        strategy.Sort(students);
    }
}

class StudentAppV2
{
    static List<Student> GetStudents()
    {
        List<Student> students = new List<Student>();
        students.Add(new Student("Charlie", 88.5, 21, 3));
        students.Add(new Student("Alice", 92.0, 19, 1));
        students.Add(new Student("Bob", 75.0, 20, 2));
        return students;
    }

    static void Main(string[] args)
    {
        List<Student> students = GetStudents();

        SortStrategy byName = new SortByName();
        SortStrategy byGrade = new SortByGrade();
        SortStrategy byAge = new SortByAge();
        SortStrategy byRoll = new SortByRoll();

        StudentSorter sorter = new StudentSorter(byName);

        Console.WriteLine("--- Sort by Name ---");
        sorter.DoSort(students);

        Console.WriteLine("\n--- Switch to Grade ---");
        sorter.SetStrategy(byGrade);
        sorter.DoSort(students);

        Console.WriteLine("\n--- Switch to Age ---");
        sorter.SetStrategy(byAge);
        sorter.DoSort(students);

        Console.WriteLine("\n--- Switch to Roll ---");
        sorter.SetStrategy(byRoll);
        sorter.DoSort(students);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"reflect"
	"sort"
)

type SortStrategy interface {
	Sort(students []*Student)
}

type Student struct {
	name  string
	grade float64
	age   int
	roll  int
}

func NewStudent(name string, grade float64, age int, roll int) *Student {
	return &Student{name: name, grade: grade, age: age, roll: roll}
}

func (s *Student) Name() string   { return s.name }
func (s *Student) Grade() float64 { return s.grade }
func (s *Student) Age() int       { return s.age }
func (s *Student) Roll() int      { return s.roll }

func (s *Student) String() string {
	return fmt.Sprintf("%s(grade=%.1f, age=%d, roll=%d)", s.name, s.grade, s.age, s.roll)
}

type SortByName struct{}

func (SortByName) Sort(students []*Student) {
	fmt.Println("Sorting by Name...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Name() < students[j].Name() })
}

type SortByGrade struct{}

func (SortByGrade) Sort(students []*Student) {
	fmt.Println("Sorting by Grade...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Grade() > students[j].Grade() })
}

type SortByAge struct{}

func (SortByAge) Sort(students []*Student) {
	fmt.Println("Sorting by Age...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Age() < students[j].Age() })
}

type SortByRoll struct{}

func (SortByRoll) Sort(students []*Student) {
	fmt.Println("Sorting by Roll Number...")
	sort.SliceStable(students, func(i, j int) bool { return students[i].Roll() < students[j].Roll() })
}

type StudentSorter struct {
	strategy SortStrategy
}

func NewStudentSorter(strategy SortStrategy) *StudentSorter {
	return &StudentSorter{strategy: strategy}
}

func (s *StudentSorter) SetStrategy(strategy SortStrategy) {
	fmt.Println("Strategy switched to: " + reflect.TypeOf(strategy).Name())
	s.strategy = strategy
}

func (s *StudentSorter) DoSort(students []*Student) {
	if s.strategy == nil {
		panic("No sort strategy set.")
	}
	s.strategy.Sort(students)
}

func getStudents() []*Student {
	return []*Student{
		NewStudent("Charlie", 88.5, 21, 3),
		NewStudent("Alice", 92.0, 19, 1),
		NewStudent("Bob", 75.0, 20, 2),
	}
}

func main() {
	students := getStudents()

	var byName SortStrategy = SortByName{}
	var byGrade SortStrategy = SortByGrade{}
	var byAge SortStrategy = SortByAge{}
	var byRoll SortStrategy = SortByRoll{}

	sorter := NewStudentSorter(byName)

	fmt.Println("--- Sort by Name ---")
	sorter.DoSort(students)

	fmt.Println("\n--- Switch to Grade ---")
	sorter.SetStrategy(byGrade)
	sorter.DoSort(students)

	fmt.Println("\n--- Switch to Age ---")
	sorter.SetStrategy(byAge)
	sorter.DoSort(students)

	fmt.Println("\n--- Switch to Roll ---")
	sorter.SetStrategy(byRoll)
	sorter.DoSort(students)
}

```

No conditional logic inside `StudentSorter`. Adding a new sort like `SortByAttendance` means writing one new class that implements `SortStrategy`. Nothing else changes.

---

#### What We Gained

- **Open/Closed Principle** Add new sort types by writing new classes, never by modifying existing ones
- **Single Responsibility** Each strategy class does one thing only
- **Testability** Every algorithm can be tested on its own with zero setup overhead
- **Runtime flexibility** Swap the sort strategy at any point during execution
- **No string dispatch** Type-safe strategy objects replace fragile string comparisons
- **Composition over inheritance** Sorter and strategies are fully independent of each other

---

## 5. Practical Example: Discount Calculation System

A different domain, same pattern. This time we are building a discount system for a shop. Each customer type gets a different discount but the billing service should not care which one is applied.

![image.png](../images/strategy/1778245788264-4aa66f1c.png)

#### Implementation

**javascript**

```javascript
interface DiscountStrategy {
    double apply(double price);
}

class NoDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("No discount applied.");
        return price;
    }
}

class StudentDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Student discount: 20% off.");
        return price * 0.80;
    }
}

class MemberDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Member discount: 30% off.");
        return price * 0.70;
    }
}

class SeasonalDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Seasonal sale: 50% off.");
        return price * 0.50;
    }
}

class BillingService {
    private DiscountStrategy strategy;

    public BillingService(DiscountStrategy strategy) {
        this.strategy = strategy;
    }

    public void setStrategy(DiscountStrategy strategy) {
        this.strategy = strategy;
    }

    public double bill(double price) {
        double finalPrice = strategy.apply(price);
        System.out.println("Final price: $" + finalPrice);
        return finalPrice;
    }
}

public class ShopApp {
    public static void main(String[] args) {
        BillingService billing = new BillingService(new NoDiscount());

        System.out.println("--- Regular Customer ---");
        billing.bill(100.00);

        System.out.println("\n--- Student Customer ---");
        billing.setStrategy(new StudentDiscount());
        billing.bill(100.00);

        System.out.println("\n--- Member Customer ---");
        billing.setStrategy(new MemberDiscount());
        billing.bill(100.00);

        System.out.println("\n--- Seasonal Sale ---");
        billing.setStrategy(new SeasonalDiscount());
        billing.bill(100.00);
    }
}

```

**python**

```python
class NoDiscount:
    def apply(self, price):
        print("No discount applied.")
        return price


class StudentDiscount:
    def apply(self, price):
        print("Student discount: 20% off.")
        return price * 0.80


class MemberDiscount:
    def apply(self, price):
        print("Member discount: 30% off.")
        return price * 0.70


class SeasonalDiscount:
    def apply(self, price):
        print("Seasonal sale: 50% off.")
        return price * 0.50


class BillingService:
    def __init__(self, strategy):
        self.strategy = strategy

    def set_strategy(self, strategy):
        self.strategy = strategy

    def bill(self, price):
        final_price = self.strategy.apply(price)
        print(f"Final price: ${final_price}")
        return final_price


if __name__ == "__main__":
    billing = BillingService(NoDiscount())

    print("--- Regular Customer ---")
    billing.bill(100.00)

    print("\n--- Student Customer ---")
    billing.set_strategy(StudentDiscount())
    billing.bill(100.00)

    print("\n--- Member Customer ---")
    billing.set_strategy(MemberDiscount())
    billing.bill(100.00)

    print("\n--- Seasonal Sale ---")
    billing.set_strategy(SeasonalDiscount())
    billing.bill(100.00)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ShopApp.main(args);
    }
}

interface DiscountStrategy {
    double apply(double price);
}

class NoDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("No discount applied.");
        return price;
    }
}

class StudentDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Student discount: 20% off.");
        return price * 0.80;
    }
}

class MemberDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Member discount: 30% off.");
        return price * 0.70;
    }
}

class SeasonalDiscount implements DiscountStrategy {
    @Override
    public double apply(double price) {
        System.out.println("Seasonal sale: 50% off.");
        return price * 0.50;
    }
}

class BillingService {
    private DiscountStrategy strategy;

    public BillingService(DiscountStrategy strategy) {
        this.strategy = strategy;
    }

    public void setStrategy(DiscountStrategy strategy) {
        this.strategy = strategy;
    }

    public double bill(double price) {
        double finalPrice = strategy.apply(price);
        System.out.println("Final price: $" + finalPrice);
        return finalPrice;
    }
}

class ShopApp {
    public static void main(String[] args) {
        BillingService billing = new BillingService(new NoDiscount());

        System.out.println("--- Regular Customer ---");
        billing.bill(100.00);

        System.out.println("\n--- Student Customer ---");
        billing.setStrategy(new StudentDiscount());
        billing.bill(100.00);

        System.out.println("\n--- Member Customer ---");
        billing.setStrategy(new MemberDiscount());
        billing.bill(100.00);

        System.out.println("\n--- Seasonal Sale ---");
        billing.setStrategy(new SeasonalDiscount());
        billing.bill(100.00);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <iomanip>
using namespace std;

class DiscountStrategy {
public:
    virtual double apply(double price) = 0;
    virtual ~DiscountStrategy() = default;
};

class NoDiscount : public DiscountStrategy {
public:
    double apply(double price) override {
        cout << "No discount applied." << endl;
        return price;
    }
};

class StudentDiscount : public DiscountStrategy {
public:
    double apply(double price) override {
        cout << "Student discount: 20% off." << endl;
        return price * 0.80;
    }
};

class MemberDiscount : public DiscountStrategy {
public:
    double apply(double price) override {
        cout << "Member discount: 30% off." << endl;
        return price * 0.70;
    }
};

class SeasonalDiscount : public DiscountStrategy {
public:
    double apply(double price) override {
        cout << "Seasonal sale: 50% off." << endl;
        return price * 0.50;
    }
};

class BillingService {
public:
    explicit BillingService(shared_ptr<DiscountStrategy> strategy) : strategy(strategy) {}

    void setStrategy(shared_ptr<DiscountStrategy> newStrategy) {
        strategy = newStrategy;
    }

    double bill(double price) {
        double finalPrice = strategy->apply(price);
        cout << "Final price: $" << fixed << setprecision(1) << finalPrice << endl;
        return finalPrice;
    }

private:
    shared_ptr<DiscountStrategy> strategy;
};

int main() {
    BillingService billing(make_shared<NoDiscount>());

    cout << "--- Regular Customer ---" << endl;
    billing.bill(100.00);

    cout << "\n--- Student Customer ---" << endl;
    billing.setStrategy(make_shared<StudentDiscount>());
    billing.bill(100.00);

    cout << "\n--- Member Customer ---" << endl;
    billing.setStrategy(make_shared<MemberDiscount>());
    billing.bill(100.00);

    cout << "\n--- Seasonal Sale ---" << endl;
    billing.setStrategy(make_shared<SeasonalDiscount>());
    billing.bill(100.00);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface DiscountStrategy
{
    double Apply(double price);
}

class NoDiscount : DiscountStrategy
{
    public double Apply(double price)
    {
        Console.WriteLine("No discount applied.");
        return price;
    }
}

class StudentDiscount : DiscountStrategy
{
    public double Apply(double price)
    {
        Console.WriteLine("Student discount: 20% off.");
        return price * 0.80;
    }
}

class MemberDiscount : DiscountStrategy
{
    public double Apply(double price)
    {
        Console.WriteLine("Member discount: 30% off.");
        return price * 0.70;
    }
}

class SeasonalDiscount : DiscountStrategy
{
    public double Apply(double price)
    {
        Console.WriteLine("Seasonal sale: 50% off.");
        return price * 0.50;
    }
}

class BillingService
{
    private DiscountStrategy strategy;

    public BillingService(DiscountStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void SetStrategy(DiscountStrategy strategy)
    {
        this.strategy = strategy;
    }

    public double Bill(double price)
    {
        double finalPrice = strategy.Apply(price);
        Console.WriteLine("Final price: $" + finalPrice.ToString("0.0", CultureInfo.InvariantCulture));
        return finalPrice;
    }
}

class ShopApp
{
    static void Main(string[] args)
    {
        BillingService billing = new BillingService(new NoDiscount());

        Console.WriteLine("--- Regular Customer ---");
        billing.Bill(100.00);

        Console.WriteLine("\n--- Student Customer ---");
        billing.SetStrategy(new StudentDiscount());
        billing.Bill(100.00);

        Console.WriteLine("\n--- Member Customer ---");
        billing.SetStrategy(new MemberDiscount());
        billing.Bill(100.00);

        Console.WriteLine("\n--- Seasonal Sale ---");
        billing.SetStrategy(new SeasonalDiscount());
        billing.Bill(100.00);
    }
}

```

**go**

```go
package main

import "fmt"

type DiscountStrategy interface {
	Apply(price float64) float64
}

type NoDiscount struct{}

func (NoDiscount) Apply(price float64) float64 {
	fmt.Println("No discount applied.")
	return price
}

type StudentDiscount struct{}

func (StudentDiscount) Apply(price float64) float64 {
	fmt.Println("Student discount: 20% off.")
	return price * 0.80
}

type MemberDiscount struct{}

func (MemberDiscount) Apply(price float64) float64 {
	fmt.Println("Member discount: 30% off.")
	return price * 0.70
}

type SeasonalDiscount struct{}

func (SeasonalDiscount) Apply(price float64) float64 {
	fmt.Println("Seasonal sale: 50% off.")
	return price * 0.50
}

type BillingService struct {
	strategy DiscountStrategy
}

func NewBillingService(strategy DiscountStrategy) *BillingService {
	return &BillingService{strategy: strategy}
}

func (b *BillingService) SetStrategy(strategy DiscountStrategy) {
	b.strategy = strategy
}

func (b *BillingService) Bill(price float64) float64 {
	finalPrice := b.strategy.Apply(price)
	fmt.Printf("Final price: $%.1f\n", finalPrice)
	return finalPrice
}

func main() {
	billing := NewBillingService(NoDiscount{})

	fmt.Println("--- Regular Customer ---")
	billing.Bill(100.00)

	fmt.Println("\n--- Student Customer ---")
	billing.SetStrategy(StudentDiscount{})
	billing.Bill(100.00)

	fmt.Println("\n--- Member Customer ---")
	billing.SetStrategy(MemberDiscount{})
	billing.Bill(100.00)

	fmt.Println("\n--- Seasonal Sale ---")
	billing.SetStrategy(SeasonalDiscount{})
	billing.Bill(100.00)
}

```

Output

**javascript**

```javascript

--- Regular Customer ---
No discount applied.
Final price: $100.0

--- Student Customer ---
Student discount: 20% off.
Final price: $80.0

--- Member Customer ---
Member discount: 30% off.
Final price: $70.0

--- Seasonal Sale ---
Seasonal sale: 50% off.
Final price: $50.0
```

Same pattern, different domain.`BillingService`has no idea whether it is applying a student rate, a member deal, or a seasonal offer. It just calls`apply()`on whatever strategy is plugged in. Adding a new discount type like`LoyaltyDiscount`or`BulkDiscount`means writing one new class. Nothing else changes.
