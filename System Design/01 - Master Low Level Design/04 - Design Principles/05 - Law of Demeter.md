# Law of Demeter

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/law-of-demeter

Have you ever written a line of code that looked like this?

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        school.getDepartment().getTeacher().getSubject().getGrade();
        System.out.println("Grade: " + school.getDepartment().getTeacher().getSubject().getGrade().getValue());
    }
}

class Grade {
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public List<Teacher> getTeachers() {
        return teachers;
    }

    public Teacher getTeacher() {
        return teachers.get(0);
    }
}

class School {
    private String name;
    private Department department;

    School(String name, Department department) {
        this.name = name;
        this.department = department;
    }

    public String getName() {
        return name;
    }

    public Department getDepartment() {
        return department;
    }

    public List<Teacher> getTeachers() {
        return department.getTeachers();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_teachers(self):
        return self._teachers

    def get_teacher(self):
        return self._teachers[0]


class School:
    def __init__(self, name, department):
        self._name = name
        self._department = department

    def get_name(self):
        return self._name

    def get_department(self):
        return self._department

    def get_teachers(self):
        return self._department.get_teachers()


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    school = School("Greenwood High", Department(teachers))
    school.get_department().get_teacher().get_subject().get_grade()
    print("Grade: " + school.get_department().get_teacher().get_subject().get_grade().get_value())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    vector<Teacher> getTeachers() const {
        return teachers;
    }

    Teacher getTeacher() const {
        return teachers[0];
    }
};

class School {
private:
    string name;
    Department department;

public:
    School(string name, Department department) : name(name), department(department) {}

    string getName() const {
        return name;
    }

    Department getDepartment() const {
        return department;
    }

    vector<Teacher> getTeachers() const {
        return department.getTeachers();
    }
};

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    School school("Greenwood High", Department(teachers));
    school.getDepartment().getTeacher().getSubject().getGrade();
    cout << "Grade: " << school.getDepartment().getTeacher().getSubject().getGrade().getValue() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public List<Teacher> GetTeachers()
    {
        return teachers;
    }

    public Teacher GetTeacher()
    {
        return teachers[0];
    }
}

class School
{
    private string name;
    private Department department;

    public School(string name, Department department)
    {
        this.name = name;
        this.department = department;
    }

    public string GetName()
    {
        return name;
    }

    public Department GetDepartment()
    {
        return department;
    }

    public List<Teacher> GetTeachers()
    {
        return department.GetTeachers();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        school.GetDepartment().GetTeacher().GetSubject().GetGrade();
        Console.WriteLine("Grade: " + school.GetDepartment().GetTeacher().GetSubject().GetGrade().GetValue());
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getTeachers() []*Teacher {
	return d.teachers
}

func (d *Department) getTeacher() *Teacher {
	return d.teachers[0]
}

type School struct {
	name       string
	department *Department
}

func newSchool(name string, department *Department) *School {
	return &School{name: name, department: department}
}

func (s *School) getName() string {
	return s.name
}

func (s *School) getDepartment() *Department {
	return s.department
}

func (s *School) getTeachers() []*Teacher {
	return s.department.getTeachers()
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	school := newSchool("Greenwood High", newDepartment(teachers))
	school.getDepartment().getTeacher().getSubject().getGrade()
	fmt.Println("Grade: " + school.getDepartment().getTeacher().getSubject().getGrade().getValue())
}

```

One line. Four dots. Four different classes chained together. It works. It compiles. But the moment any one of those classes changes, everything breaks.

This is a violation of one of the most overlooked principles in software design: **The Law of Demeter.**

## 1. The Problem

Let's say you are building a **school management system.** You have:

- A `School` that has a `Department`
- The department has a `Teacher`
- The teacher has a `Subject`
- The subject has a `Grade`

Now you want to find the grade of a subject taught in a department. A common but flawed approach looks like this:

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        Grade grade = school.getDepartment().getTeacher().getSubject().getGrade();
        System.out.println("Grade: " + grade.getValue());
    }
}

class Grade {
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public List<Teacher> getTeachers() {
        return teachers;
    }

    public Teacher getTeacher() {
        return teachers.get(0);
    }
}

class School {
    private String name;
    private Department department;

    School(String name, Department department) {
        this.name = name;
        this.department = department;
    }

    public String getName() {
        return name;
    }

    public Department getDepartment() {
        return department;
    }

    public List<Teacher> getTeachers() {
        return department.getTeachers();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_teachers(self):
        return self._teachers

    def get_teacher(self):
        return self._teachers[0]


class School:
    def __init__(self, name, department):
        self._name = name
        self._department = department

    def get_name(self):
        return self._name

    def get_department(self):
        return self._department

    def get_teachers(self):
        return self._department.get_teachers()


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    school = School("Greenwood High", Department(teachers))
    grade = school.get_department().get_teacher().get_subject().get_grade()
    print("Grade: " + grade.get_value())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    vector<Teacher> getTeachers() const {
        return teachers;
    }

    Teacher getTeacher() const {
        return teachers[0];
    }
};

class School {
private:
    string name;
    Department department;

public:
    School(string name, Department department) : name(name), department(department) {}

    string getName() const {
        return name;
    }

    Department getDepartment() const {
        return department;
    }

    vector<Teacher> getTeachers() const {
        return department.getTeachers();
    }
};

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    School school("Greenwood High", Department(teachers));
    Grade grade = school.getDepartment().getTeacher().getSubject().getGrade();
    cout << "Grade: " << grade.getValue() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public List<Teacher> GetTeachers()
    {
        return teachers;
    }

    public Teacher GetTeacher()
    {
        return teachers[0];
    }
}

class School
{
    private string name;
    private Department department;

    public School(string name, Department department)
    {
        this.name = name;
        this.department = department;
    }

    public string GetName()
    {
        return name;
    }

    public Department GetDepartment()
    {
        return department;
    }

    public List<Teacher> GetTeachers()
    {
        return department.GetTeachers();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        Grade grade = school.GetDepartment().GetTeacher().GetSubject().GetGrade();
        Console.WriteLine("Grade: " + grade.GetValue());
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getTeachers() []*Teacher {
	return d.teachers
}

func (d *Department) getTeacher() *Teacher {
	return d.teachers[0]
}

type School struct {
	name       string
	department *Department
}

func newSchool(name string, department *Department) *School {
	return &School{name: name, department: department}
}

func (s *School) getName() string {
	return s.name
}

func (s *School) getDepartment() *Department {
	return s.department
}

func (s *School) getTeachers() []*Teacher {
	return s.department.getTeachers()
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	school := newSchool("Greenwood High", newDepartment(teachers))
	grade := school.getDepartment().getTeacher().getSubject().getGrade()
	fmt.Println("Grade: " + grade.getValue())
}

```

Look at that chain. The `ReportService` now knows about the school's department, the department's teacher, the teacher's subject, and the subject's grade. It is reaching deep into four different classes just to get one piece of information.

Here is the full function using this pattern:

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static void displaySubjectGrade(School school) {
        Grade grade = school.getDepartment()
                            .getTeacher()
                            .getSubject()
                            .getGrade();

        System.out.println("Subject grade: " + grade.getValue());
    }

    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        displaySubjectGrade(school);
    }
}

class Grade {
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public List<Teacher> getTeachers() {
        return teachers;
    }

    public Teacher getTeacher() {
        return teachers.get(0);
    }
}

class School {
    private String name;
    private Department department;

    School(String name, Department department) {
        this.name = name;
        this.department = department;
    }

    public String getName() {
        return name;
    }

    public Department getDepartment() {
        return department;
    }

    public List<Teacher> getTeachers() {
        return department.getTeachers();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_teachers(self):
        return self._teachers

    def get_teacher(self):
        return self._teachers[0]


class School:
    def __init__(self, name, department):
        self._name = name
        self._department = department

    def get_name(self):
        return self._name

    def get_department(self):
        return self._department

    def get_teachers(self):
        return self._department.get_teachers()


def display_subject_grade(school):
    grade = (school.get_department()
                   .get_teacher()
                   .get_subject()
                   .get_grade())

    print("Subject grade: " + grade.get_value())


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    school = School("Greenwood High", Department(teachers))
    display_subject_grade(school)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    vector<Teacher> getTeachers() const {
        return teachers;
    }

    Teacher getTeacher() const {
        return teachers[0];
    }
};

class School {
private:
    string name;
    Department department;

public:
    School(string name, Department department) : name(name), department(department) {}

    string getName() const {
        return name;
    }

    Department getDepartment() const {
        return department;
    }

    vector<Teacher> getTeachers() const {
        return department.getTeachers();
    }
};

void displaySubjectGrade(School school) {
    Grade grade = school.getDepartment()
                        .getTeacher()
                        .getSubject()
                        .getGrade();

    cout << "Subject grade: " << grade.getValue() << endl;
}

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    School school("Greenwood High", Department(teachers));
    displaySubjectGrade(school);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public List<Teacher> GetTeachers()
    {
        return teachers;
    }

    public Teacher GetTeacher()
    {
        return teachers[0];
    }
}

class School
{
    private string name;
    private Department department;

    public School(string name, Department department)
    {
        this.name = name;
        this.department = department;
    }

    public string GetName()
    {
        return name;
    }

    public Department GetDepartment()
    {
        return department;
    }

    public List<Teacher> GetTeachers()
    {
        return department.GetTeachers();
    }
}

public class Program
{
    static void DisplaySubjectGrade(School school)
    {
        Grade grade = school.GetDepartment()
                            .GetTeacher()
                            .GetSubject()
                            .GetGrade();

        Console.WriteLine("Subject grade: " + grade.GetValue());
    }

    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        School school = new School("Greenwood High", new Department(teachers));
        DisplaySubjectGrade(school);
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getTeachers() []*Teacher {
	return d.teachers
}

func (d *Department) getTeacher() *Teacher {
	return d.teachers[0]
}

type School struct {
	name       string
	department *Department
}

func newSchool(name string, department *Department) *School {
	return &School{name: name, department: department}
}

func (s *School) getName() string {
	return s.name
}

func (s *School) getDepartment() *Department {
	return s.department
}

func (s *School) getTeachers() []*Teacher {
	return s.department.getTeachers()
}

func displaySubjectGrade(school *School) {
	grade := school.getDepartment().
		getTeacher().
		getSubject().
		getGrade()

	fmt.Println("Subject grade: " + grade.getValue())
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	school := newSchool("Greenwood High", newDepartment(teachers))
	displaySubjectGrade(school)
}

```

This works today. But tomorrow, if `Teacher` is restructured or `Subject` changes how it stores grades, this single line breaks. And `ReportService` has absolutely nothing to do with how teachers or subjects are structured internally.

This is called a **train wreck.** One object reaching through several others just to get what it wants. And it is a problem that grows silently until something breaks at the worst possible time.

---

## 2. What Is Wrong With This?

**1. High Coupling**

The `ReportService` is now tightly coupled to the entire internal structure of the school.

- If `Department` changes how it stores teachers
- If `Teacher` renames its `getSubject()` method
- If `Subject` evolves to store grades differently

Your `ReportService` breaks. Even though it had absolutely nothing to do with any of those decisions.

**2. Encapsulation Violation**

You are reaching deep into the internals of every object in the chain.

- `School` exposes its `Department`
- `Department` exposes its `Teacher`
- `Teacher` exposes its `Subject`
- `Subject` exposes its `Grade`

Every dot in that chain is a wall being torn down. Encapsulation exists to hide these internal details. This code ignores that completely.

**3. Maintenance Nightmare**

Imagine `Grade` changes from storing a letter like `"A"` to storing a numeric value like `90`. Now every single place in your codebase that chained its way to `getGrade()` needs to be found and updated manually. Miss one and you have a bug.

**4. Testability Issues**

Testing `displaySubjectGrade()` becomes a mocking nightmare. To test this one function in isolation you need to mock:

- A `School` that returns a `Department`
- A `Department` that returns a `Teacher`
- A `Teacher` that returns a `Subject`
- A `Subject` that returns a `Grade`

One function. Four mocks. That is a clear sign something is wrong with the design.

---

## 3. The Law of Demeter

*"Only talk to your immediate friends."* Law of Demeter

The Law of Demeter was created in 1987 at Northeastern University. The idea is simple. A method should only talk to the objects closest to it. Not to the friends of friends of friends.

In plain terms: **do not reach through one object to get to another.**

A method should only call:

- **Itself**
- **Its own fields**
- **Its method parameters**
- **Objects it creates**

If you write `a.getB().getC().doSomething()` you are violating LoD. You are reaching through `B` to talk to `C`. You should only talk to `A` and let `A` figure out the rest.

---

**4. Fixing It Step by Step**

The strategy is simple. Push the responsibility down to the class that owns the data. Each class exposes a meaningful method instead of exposing its internals.

**Step 1: Add a method to `Department`**

`Department` owns its teachers. So it should answer questions about them.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        Department department = new Department(teachers);
        Department emptyDepartment = new Department(new ArrayList<>());
        System.out.println("First teacher grade: " + department.getFirstTeacherSubjectGrade().getValue());
        System.out.println("Empty department grade: " + emptyDepartment.getFirstTeacherSubjectGrade().getValue());
    }
}

class Grade {
    public static final Grade NONE = new Grade("N/A");
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }

    public Grade getSubjectGrade() {
        return subject.getGrade();
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public Grade getFirstTeacherSubjectGrade() {
        if (teachers.isEmpty()) return Grade.NONE;
        return teachers.get(0).getSubjectGrade();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


Grade.NONE = Grade("N/A")


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject

    def get_subject_grade(self):
        return self._subject.get_grade()


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_first_teacher_subject_grade(self):
        if not self._teachers:
            return Grade.NONE
        return self._teachers[0].get_subject_grade()


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    department = Department(teachers)
    empty_department = Department([])
    print("First teacher grade: " + department.get_first_teacher_subject_grade().get_value())
    print("Empty department grade: " + empty_department.get_first_teacher_subject_grade().get_value())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    static const Grade NONE;
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

const Grade Grade::NONE("N/A");

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }

    Grade getSubjectGrade() const {
        return subject.getGrade();
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    Grade getFirstTeacherSubjectGrade() {
        if (teachers.empty()) return Grade::NONE;
        return teachers[0].getSubjectGrade();
    }
};

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    Department department(teachers);
    Department emptyDepartment(vector<Teacher>{});
    cout << "First teacher grade: " << department.getFirstTeacherSubjectGrade().getValue() << endl;
    cout << "Empty department grade: " << emptyDepartment.getFirstTeacherSubjectGrade().getValue() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    public static readonly Grade NONE = new Grade("N/A");
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }

    public Grade GetSubjectGrade()
    {
        return subject.GetGrade();
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public Grade GetFirstTeacherSubjectGrade()
    {
        if (teachers.Count == 0) return Grade.NONE;
        return teachers[0].GetSubjectGrade();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        Department department = new Department(teachers);
        Department emptyDepartment = new Department(new List<Teacher>());
        Console.WriteLine("First teacher grade: " + department.GetFirstTeacherSubjectGrade().GetValue());
        Console.WriteLine("Empty department grade: " + emptyDepartment.GetFirstTeacherSubjectGrade().GetValue());
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

var gradeNone = newGrade("N/A")

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

func (t *Teacher) getSubjectGrade() *Grade {
	return t.subject.getGrade()
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getFirstTeacherSubjectGrade() *Grade {
	if len(d.teachers) == 0 {
		return gradeNone
	}
	return d.teachers[0].getSubjectGrade()
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	department := newDepartment(teachers)
	emptyDepartment := newDepartment([]*Teacher{})
	fmt.Println("First teacher grade: " + department.getFirstTeacherSubjectGrade().getValue())
	fmt.Println("Empty department grade: " + emptyDepartment.getFirstTeacherSubjectGrade().getValue())
}

```

**Step 2: Add a method to `School`**

`School` owns the `Department`. So it should delegate department related questions.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        School school = new School(new Department(teachers));
        System.out.println("First subject grade: " + school.getFirstSubjectGrade().getValue());
    }
}

class Grade {
    public static final Grade NONE = new Grade("N/A");
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }

    public Grade getSubjectGrade() {
        return subject.getGrade();
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public Grade getFirstTeacherSubjectGrade() {
        if (teachers.isEmpty()) return Grade.NONE;
        return teachers.get(0).getSubjectGrade();
    }
}

class School {
    private Department department;

    School(Department department) {
        this.department = department;
    }

    public Grade getFirstSubjectGrade() {
        return department.getFirstTeacherSubjectGrade();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


Grade.NONE = Grade("N/A")


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject

    def get_subject_grade(self):
        return self._subject.get_grade()


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_first_teacher_subject_grade(self):
        if not self._teachers:
            return Grade.NONE
        return self._teachers[0].get_subject_grade()


class School:
    def __init__(self, department):
        self._department = department

    def get_first_subject_grade(self):
        return self._department.get_first_teacher_subject_grade()


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    school = School(Department(teachers))
    print("First subject grade: " + school.get_first_subject_grade().get_value())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    static const Grade NONE;
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

const Grade Grade::NONE("N/A");

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }

    Grade getSubjectGrade() const {
        return subject.getGrade();
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    Grade getFirstTeacherSubjectGrade() {
        if (teachers.empty()) return Grade::NONE;
        return teachers[0].getSubjectGrade();
    }
};

class School {
private:
    Department department;

public:
    School(Department department) : department(department) {}

    Grade getFirstSubjectGrade() {
        return department.getFirstTeacherSubjectGrade();
    }
};

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    School school{Department(teachers)};
    cout << "First subject grade: " << school.getFirstSubjectGrade().getValue() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    public static readonly Grade NONE = new Grade("N/A");
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }

    public Grade GetSubjectGrade()
    {
        return subject.GetGrade();
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public Grade GetFirstTeacherSubjectGrade()
    {
        if (teachers.Count == 0) return Grade.NONE;
        return teachers[0].GetSubjectGrade();
    }
}

class School
{
    private Department department;

    public School(Department department)
    {
        this.department = department;
    }

    public Grade GetFirstSubjectGrade()
    {
        return department.GetFirstTeacherSubjectGrade();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        School school = new School(new Department(teachers));
        Console.WriteLine("First subject grade: " + school.GetFirstSubjectGrade().GetValue());
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

var gradeNone = newGrade("N/A")

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

func (t *Teacher) getSubjectGrade() *Grade {
	return t.subject.getGrade()
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getFirstTeacherSubjectGrade() *Grade {
	if len(d.teachers) == 0 {
		return gradeNone
	}
	return d.teachers[0].getSubjectGrade()
}

type School struct {
	department *Department
}

func newSchool(department *Department) *School {
	return &School{department: department}
}

func (s *School) getFirstSubjectGrade() *Grade {
	return s.department.getFirstTeacherSubjectGrade()
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	school := newSchool(newDepartment(teachers))
	fmt.Println("First subject grade: " + school.getFirstSubjectGrade().getValue())
}

```

**Step 3: Update `ReportService`**

Now `ReportService` only talks to its direct friend: `School`.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static void displaySubjectGrade(School school) {
        Grade grade = school.getFirstSubjectGrade();
        System.out.println("Subject grade: " + grade.getValue());
    }

    public static void main(String[] args) {
        List<Teacher> teachers = new ArrayList<>();
        teachers.add(new Teacher(new Subject(new Grade("A"))));
        teachers.add(new Teacher(new Subject(new Grade("B"))));
        School school = new School(new Department(teachers));
        displaySubjectGrade(school);
    }
}

class Grade {
    public static final Grade NONE = new Grade("N/A");
    private String value;

    Grade(String value) {
        this.value = value;
    }

    public String getValue() {
        return value;
    }
}

class Subject {
    private Grade grade;

    Subject(Grade grade) {
        this.grade = grade;
    }

    public Grade getGrade() {
        return grade;
    }
}

class Teacher {
    private Subject subject;

    Teacher(Subject subject) {
        this.subject = subject;
    }

    public Subject getSubject() {
        return subject;
    }

    public Grade getSubjectGrade() {
        return subject.getGrade();
    }
}

class Department {
    private List<Teacher> teachers;

    Department(List<Teacher> teachers) {
        this.teachers = teachers;
    }

    public Grade getFirstTeacherSubjectGrade() {
        if (teachers.isEmpty()) return Grade.NONE;
        return teachers.get(0).getSubjectGrade();
    }
}

class School {
    private Department department;

    School(Department department) {
        this.department = department;
    }

    public Grade getFirstSubjectGrade() {
        return department.getFirstTeacherSubjectGrade();
    }
}

```

**python**

```python
class Grade:
    def __init__(self, value):
        self._value = value

    def get_value(self):
        return self._value


Grade.NONE = Grade("N/A")


class Subject:
    def __init__(self, grade):
        self._grade = grade

    def get_grade(self):
        return self._grade


class Teacher:
    def __init__(self, subject):
        self._subject = subject

    def get_subject(self):
        return self._subject

    def get_subject_grade(self):
        return self._subject.get_grade()


class Department:
    def __init__(self, teachers):
        self._teachers = teachers

    def get_first_teacher_subject_grade(self):
        if not self._teachers:
            return Grade.NONE
        return self._teachers[0].get_subject_grade()


class School:
    def __init__(self, department):
        self._department = department

    def get_first_subject_grade(self):
        return self._department.get_first_teacher_subject_grade()


def display_subject_grade(school):
    grade = school.get_first_subject_grade()
    print("Subject grade: " + grade.get_value())


def main():
    teachers = [Teacher(Subject(Grade("A"))), Teacher(Subject(Grade("B")))]
    school = School(Department(teachers))
    display_subject_grade(school)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Grade {
private:
    string value;

public:
    static const Grade NONE;
    Grade(string value) : value(value) {}

    string getValue() const {
        return value;
    }
};

const Grade Grade::NONE("N/A");

class Subject {
private:
    Grade grade;

public:
    Subject(Grade grade) : grade(grade) {}

    Grade getGrade() const {
        return grade;
    }
};

class Teacher {
private:
    Subject subject;

public:
    Teacher(Subject subject) : subject(subject) {}

    Subject getSubject() const {
        return subject;
    }

    Grade getSubjectGrade() const {
        return subject.getGrade();
    }
};

class Department {
private:
    vector<Teacher> teachers;

public:
    Department(vector<Teacher> teachers) : teachers(teachers) {}

    Grade getFirstTeacherSubjectGrade() {
        if (teachers.empty()) return Grade::NONE;
        return teachers[0].getSubjectGrade();
    }
};

class School {
private:
    Department department;

public:
    School(Department department) : department(department) {}

    Grade getFirstSubjectGrade() {
        return department.getFirstTeacherSubjectGrade();
    }
};

void displaySubjectGrade(School school) {
    Grade grade = school.getFirstSubjectGrade();
    cout << "Subject grade: " << grade.getValue() << endl;
}

int main() {
    vector<Teacher> teachers;
    teachers.push_back(Teacher(Subject(Grade("A"))));
    teachers.push_back(Teacher(Subject(Grade("B"))));
    School school{Department(teachers)};
    displaySubjectGrade(school);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Grade
{
    public static readonly Grade NONE = new Grade("N/A");
    private string value;

    public Grade(string value)
    {
        this.value = value;
    }

    public string GetValue()
    {
        return value;
    }
}

class Subject
{
    private Grade grade;

    public Subject(Grade grade)
    {
        this.grade = grade;
    }

    public Grade GetGrade()
    {
        return grade;
    }
}

class Teacher
{
    private Subject subject;

    public Teacher(Subject subject)
    {
        this.subject = subject;
    }

    public Subject GetSubject()
    {
        return subject;
    }

    public Grade GetSubjectGrade()
    {
        return subject.GetGrade();
    }
}

class Department
{
    private List<Teacher> teachers;

    public Department(List<Teacher> teachers)
    {
        this.teachers = teachers;
    }

    public Grade GetFirstTeacherSubjectGrade()
    {
        if (teachers.Count == 0) return Grade.NONE;
        return teachers[0].GetSubjectGrade();
    }
}

class School
{
    private Department department;

    public School(Department department)
    {
        this.department = department;
    }

    public Grade GetFirstSubjectGrade()
    {
        return department.GetFirstTeacherSubjectGrade();
    }
}

public class Program
{
    static void DisplaySubjectGrade(School school)
    {
        Grade grade = school.GetFirstSubjectGrade();
        Console.WriteLine("Subject grade: " + grade.GetValue());
    }

    public static void Main(string[] args)
    {
        List<Teacher> teachers = new List<Teacher>();
        teachers.Add(new Teacher(new Subject(new Grade("A"))));
        teachers.Add(new Teacher(new Subject(new Grade("B"))));
        School school = new School(new Department(teachers));
        DisplaySubjectGrade(school);
    }
}

```

**go**

```go
package main

import "fmt"

type Grade struct {
	value string
}

func newGrade(value string) *Grade {
	return &Grade{value: value}
}

func (g *Grade) getValue() string {
	return g.value
}

var gradeNone = newGrade("N/A")

type Subject struct {
	grade *Grade
}

func newSubject(grade *Grade) *Subject {
	return &Subject{grade: grade}
}

func (s *Subject) getGrade() *Grade {
	return s.grade
}

type Teacher struct {
	subject *Subject
}

func newTeacher(subject *Subject) *Teacher {
	return &Teacher{subject: subject}
}

func (t *Teacher) getSubject() *Subject {
	return t.subject
}

func (t *Teacher) getSubjectGrade() *Grade {
	return t.subject.getGrade()
}

type Department struct {
	teachers []*Teacher
}

func newDepartment(teachers []*Teacher) *Department {
	return &Department{teachers: teachers}
}

func (d *Department) getFirstTeacherSubjectGrade() *Grade {
	if len(d.teachers) == 0 {
		return gradeNone
	}
	return d.teachers[0].getSubjectGrade()
}

type School struct {
	department *Department
}

func newSchool(department *Department) *School {
	return &School{department: department}
}

func (s *School) getFirstSubjectGrade() *Grade {
	return s.department.getFirstTeacherSubjectGrade()
}

func displaySubjectGrade(school *School) {
	grade := school.getFirstSubjectGrade()
	fmt.Println("Subject grade: " + grade.getValue())
}

func main() {
	teachers := []*Teacher{newTeacher(newSubject(newGrade("A"))), newTeacher(newSubject(newGrade("B")))}
	school := newSchool(newDepartment(teachers))
	displaySubjectGrade(school)
}

```

Before the fix `ReportService` was reaching through four objects to get one value. Now it asks `School` for what it needs and `School` handles the rest internally.

Before: ReportService→School→Department→Teacher→Subject→Grade  
After: ReportService→School

`ReportService` no longer cares how departments store teachers, how teachers store subjects, or how subjects store grades. It just asks and gets an answer.

That is the Law of Demeter at work.

---

## 4. Benefits of Law of Demeter

**Low Coupling**

Each class only depends on its immediate neighbor. When `Department` changes how it stores teachers internally, only `Department` needs updating. `ReportService` does not even notice.

**Better Encapsulation**

Objects expose meaningful behavior instead of raw internals. Instead of saying *"give me your list so I can dig through it"*, you say *"give me the grade"* and the object figures out the rest.

**Easier Refactoring**

You can change internal implementations without touching consumers. If `Subject` changes how it stores grades, only `Teacher`and `Department` need to adapt. `ReportService` stays completely untouched.

**Improved Testability**

Fewer mocks needed. Instead of mocking six layers just to test one function, you mock one object and get your answer. Clean, fast, simple tests.

**Cleaner APIs**

Public methods become meaningful and intentional. Callers get clear entry points that describe exactly what they want instead of navigating a maze of objects.

---

## 5. Common Questions About LoD

**Is this not just more code?**

Yes, you write a few extra delegating methods. But think of it this way: would you rather write three lines now to isolate behavior, or refactor three hundred lines later when your system breaks? These small wrappers protect your entire codebase from internal changes.

**Does LoD mean no getters at all?**

No. Simple property access is perfectly fine.

**java**

```java
school.getName() // perfectly fine
```

The problem is chained getters crossing object boundaries.

**java**

```java
school.getDepartment().getTeacher().getSubject().getGrade() // violation
```

The deeper the chain, the tighter the coupling.

**What about data structures like List or Map?**

Calling simple operations on standard collections is generally acceptable.

**java**

```java
school.getTeachers().size() // acceptable
```

But traversing domain objects through that collection is a violation.

**java**

```java
school.getTeachers().get(0).getSubject().getGrade() // violation
```

**cpp**

```cpp
school.getTeachers()[0].getSubject().getGrade() // violation
```

**csharp**

```csharp
school.GetTeachers()[0].GetSubject().GetGrade() // violation
```

**go**

```go
school.Teachers()[0].Subject().Grade() // violation
```

The more domain objects you cross, the worse it gets.

**When is it okay to break LoD?**

LoD is a guideline, not a law carved in stone. Some acceptable exceptions are:

- **DTOs and Value Objects:** Simple data carriers with no real behavior are fine to traverse.
- **Stable Libraries:** Using `List.size()` or `Map.get()` is safe and expected.
- **Fluent Builders:** Method chaining in builder patterns is intentional design, not a violation.

The key word is **intentional.** If you understand the trade-off and it makes sense, go ahead. Just never do it by accident.

---

LoD is not about writing perfect code. It is about avoiding the slow, painful trap of tying your entire system together through hidden chains of dependency. **Talk to your friends. Not to strangers.**

## 6. Practical Example: Library Book Return Notification

Let's look at another scenario. We are building a notification system for a library app. The `NotificationService` needs three pieces of information to send a return reminder:

- The member's name from their profile
- The book title from the book details
- The member's phone number from their contact info

**The Problem**

****

**A developer in a hurry writes this:  
**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Member member = new Member(new Profile("Riya Sharma"), new ContactInfo("9876543210"));
        Book book = new Book(new BookDetails("Clean Code"));
        BorrowRecord record = new BorrowRecord(member, book);
        new NotificationService().sendReturnReminder(record);
    }
}

class Profile {
    private String fullName;

    Profile(String fullName) {
        this.fullName = fullName;
    }

    public String getFullName() {
        return fullName;
    }
}

class ContactInfo {
    private String phoneNumber;

    ContactInfo(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }
}

class Member {
    private Profile profile;
    private ContactInfo contactInfo;

    Member(Profile profile, ContactInfo contactInfo) {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile getProfile() {
        return profile;
    }

    public ContactInfo getContactInfo() {
        return contactInfo;
    }
}

class BookDetails {
    private String title;

    BookDetails(String title) {
        this.title = title;
    }

    public String getTitle() {
        return title;
    }
}

class Book {
    private BookDetails bookDetails;

    Book(BookDetails bookDetails) {
        this.bookDetails = bookDetails;
    }

    public BookDetails getBookDetails() {
        return bookDetails;
    }
}

class BorrowRecord {
    private Member member;
    private Book book;

    BorrowRecord(Member member, Book book) {
        this.member = member;
        this.book = book;
    }

    public Member getMember() {
        return member;
    }

    public Book getBook() {
        return book;
    }
}

class NotificationService {
    public void sendReturnReminder(BorrowRecord record) {

        // Train wreck 1: reaching through Member -> Profile
        String memberName = record.getMember()
                                  .getProfile()
                                  .getFullName();

        // Train wreck 2: reaching through Book -> BookDetails
        String bookTitle = record.getBook()
                                 .getBookDetails()
                                 .getTitle();

        // Train wreck 3: reaching through Member -> ContactInfo
        String phone = record.getMember()
                             .getContactInfo()
                             .getPhoneNumber();

        String message = String.format(
            "Dear %s, please return '%s' before the due date. Contact: %s",
            memberName, bookTitle, phone);
        System.out.println("SMS to " + phone + ": " + message);
    }
}

```

**python**

```python
class Profile:
    def __init__(self, full_name):
        self._full_name = full_name

    def get_full_name(self):
        return self._full_name


class ContactInfo:
    def __init__(self, phone_number):
        self._phone_number = phone_number

    def get_phone_number(self):
        return self._phone_number


class Member:
    def __init__(self, profile, contact_info):
        self._profile = profile
        self._contact_info = contact_info

    def get_profile(self):
        return self._profile

    def get_contact_info(self):
        return self._contact_info


class BookDetails:
    def __init__(self, title):
        self._title = title

    def get_title(self):
        return self._title


class Book:
    def __init__(self, book_details):
        self._book_details = book_details

    def get_book_details(self):
        return self._book_details


class BorrowRecord:
    def __init__(self, member, book):
        self._member = member
        self._book = book

    def get_member(self):
        return self._member

    def get_book(self):
        return self._book


class NotificationService:
    def send_return_reminder(self, record):

        # Train wreck 1: reaching through Member -> Profile
        member_name = (record.get_member()
                             .get_profile()
                             .get_full_name())

        # Train wreck 2: reaching through Book -> BookDetails
        book_title = (record.get_book()
                            .get_book_details()
                            .get_title())

        # Train wreck 3: reaching through Member -> ContactInfo
        phone = (record.get_member()
                       .get_contact_info()
                       .get_phone_number())

        message = "Dear %s, please return '%s' before the due date. Contact: %s" % (
            member_name, book_title, phone)
        print("SMS to " + phone + ": " + message)


def main():
    member = Member(Profile("Riya Sharma"), ContactInfo("9876543210"))
    book = Book(BookDetails("Clean Code"))
    record = BorrowRecord(member, book)
    NotificationService().send_return_reminder(record)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Profile {
private:
    string fullName;

public:
    Profile(string fullName) : fullName(fullName) {}

    string getFullName() const {
        return fullName;
    }
};

class ContactInfo {
private:
    string phoneNumber;

public:
    ContactInfo(string phoneNumber) : phoneNumber(phoneNumber) {}

    string getPhoneNumber() const {
        return phoneNumber;
    }
};

class Member {
private:
    Profile profile;
    ContactInfo contactInfo;

public:
    Member(Profile profile, ContactInfo contactInfo) : profile(profile), contactInfo(contactInfo) {}

    Profile getProfile() const {
        return profile;
    }

    ContactInfo getContactInfo() const {
        return contactInfo;
    }
};

class BookDetails {
private:
    string title;

public:
    BookDetails(string title) : title(title) {}

    string getTitle() const {
        return title;
    }
};

class Book {
private:
    BookDetails bookDetails;

public:
    Book(BookDetails bookDetails) : bookDetails(bookDetails) {}

    BookDetails getBookDetails() const {
        return bookDetails;
    }
};

class BorrowRecord {
private:
    Member member;
    Book book;

public:
    BorrowRecord(Member member, Book book) : member(member), book(book) {}

    Member getMember() const {
        return member;
    }

    Book getBook() const {
        return book;
    }
};

class NotificationService {
public:
    void sendReturnReminder(BorrowRecord record) {

        // Train wreck 1: reaching through Member -> Profile
        string memberName = record.getMember()
                                  .getProfile()
                                  .getFullName();

        // Train wreck 2: reaching through Book -> BookDetails
        string bookTitle = record.getBook()
                                 .getBookDetails()
                                 .getTitle();

        // Train wreck 3: reaching through Member -> ContactInfo
        string phone = record.getMember()
                             .getContactInfo()
                             .getPhoneNumber();

        string message = "Dear " + memberName + ", please return '" + bookTitle +
                          "' before the due date. Contact: " + phone;
        cout << "SMS to " << phone << ": " << message << endl;
    }
};

int main() {
    Member member(Profile("Riya Sharma"), ContactInfo("9876543210"));
    Book book{BookDetails("Clean Code")};
    BorrowRecord record(member, book);
    NotificationService().sendReturnReminder(record);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Profile
{
    private string fullName;

    public Profile(string fullName)
    {
        this.fullName = fullName;
    }

    public string GetFullName()
    {
        return fullName;
    }
}

class ContactInfo
{
    private string phoneNumber;

    public ContactInfo(string phoneNumber)
    {
        this.phoneNumber = phoneNumber;
    }

    public string GetPhoneNumber()
    {
        return phoneNumber;
    }
}

class Member
{
    private Profile profile;
    private ContactInfo contactInfo;

    public Member(Profile profile, ContactInfo contactInfo)
    {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile GetProfile()
    {
        return profile;
    }

    public ContactInfo GetContactInfo()
    {
        return contactInfo;
    }
}

class BookDetails
{
    private string title;

    public BookDetails(string title)
    {
        this.title = title;
    }

    public string GetTitle()
    {
        return title;
    }
}

class Book
{
    private BookDetails bookDetails;

    public Book(BookDetails bookDetails)
    {
        this.bookDetails = bookDetails;
    }

    public BookDetails GetBookDetails()
    {
        return bookDetails;
    }
}

class BorrowRecord
{
    private Member member;
    private Book book;

    public BorrowRecord(Member member, Book book)
    {
        this.member = member;
        this.book = book;
    }

    public Member GetMember()
    {
        return member;
    }

    public Book GetBook()
    {
        return book;
    }
}

class NotificationService
{
    public void SendReturnReminder(BorrowRecord record)
    {

        // Train wreck 1: reaching through Member -> Profile
        string memberName = record.GetMember()
                                  .GetProfile()
                                  .GetFullName();

        // Train wreck 2: reaching through Book -> BookDetails
        string bookTitle = record.GetBook()
                                 .GetBookDetails()
                                 .GetTitle();

        // Train wreck 3: reaching through Member -> ContactInfo
        string phone = record.GetMember()
                             .GetContactInfo()
                             .GetPhoneNumber();

        string message = string.Format(
            "Dear {0}, please return '{1}' before the due date. Contact: {2}",
            memberName, bookTitle, phone);
        Console.WriteLine("SMS to " + phone + ": " + message);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Member member = new Member(new Profile("Riya Sharma"), new ContactInfo("9876543210"));
        Book book = new Book(new BookDetails("Clean Code"));
        BorrowRecord record = new BorrowRecord(member, book);
        new NotificationService().SendReturnReminder(record);
    }
}

```

**go**

```go
package main

import "fmt"

type Profile struct {
	fullName string
}

func newProfile(fullName string) *Profile {
	return &Profile{fullName: fullName}
}

func (p *Profile) getFullName() string {
	return p.fullName
}

type ContactInfo struct {
	phoneNumber string
}

func newContactInfo(phoneNumber string) *ContactInfo {
	return &ContactInfo{phoneNumber: phoneNumber}
}

func (c *ContactInfo) getPhoneNumber() string {
	return c.phoneNumber
}

type Member struct {
	profile     *Profile
	contactInfo *ContactInfo
}

func newMember(profile *Profile, contactInfo *ContactInfo) *Member {
	return &Member{profile: profile, contactInfo: contactInfo}
}

func (m *Member) getProfile() *Profile {
	return m.profile
}

func (m *Member) getContactInfo() *ContactInfo {
	return m.contactInfo
}

type BookDetails struct {
	title string
}

func newBookDetails(title string) *BookDetails {
	return &BookDetails{title: title}
}

func (b *BookDetails) getTitle() string {
	return b.title
}

type Book struct {
	bookDetails *BookDetails
}

func newBook(bookDetails *BookDetails) *Book {
	return &Book{bookDetails: bookDetails}
}

func (b *Book) getBookDetails() *BookDetails {
	return b.bookDetails
}

type BorrowRecord struct {
	member *Member
	book   *Book
}

func newBorrowRecord(member *Member, book *Book) *BorrowRecord {
	return &BorrowRecord{member: member, book: book}
}

func (b *BorrowRecord) getMember() *Member {
	return b.member
}

func (b *BorrowRecord) getBook() *Book {
	return b.book
}

type NotificationService struct{}

func (n *NotificationService) sendReturnReminder(record *BorrowRecord) {

	// Train wreck 1: reaching through Member -> Profile
	memberName := record.getMember().
		getProfile().
		getFullName()

	// Train wreck 2: reaching through Book -> BookDetails
	bookTitle := record.getBook().
		getBookDetails().
		getTitle()

	// Train wreck 3: reaching through Member -> ContactInfo
	phone := record.getMember().
		getContactInfo().
		getPhoneNumber()

	message := fmt.Sprintf(
		"Dear %s, please return '%s' before the due date. Contact: %s",
		memberName, bookTitle, phone)
	fmt.Println("SMS to " + phone + ": " + message)
}

func main() {
	member := newMember(newProfile("Riya Sharma"), newContactInfo("9876543210"))
	book := newBook(newBookDetails("Clean Code"))
	record := newBorrowRecord(member, book)
	service := &NotificationService{}
	service.sendReturnReminder(record)
}

```

`NotificationService` now knows about `Member`,`Profile`,`Book`,`BookDetails`,and `ContactInfo`.Every internal change in any of these classes is a potential breaking point.

#### The Fix: Delegation Methods

Instead of letting `NotificationService` dig through the entire object graph, we add delegation methods to `Booking`. `Booking`already has references to `Guest` and `Room`, so it is the natural place to answer these questions.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245770982-1f726735.png

Step 1: Add delegation methods to `Booking`

**java**

```java
public class Main {
    public static void main(String[] args) {
        Guest guest = new Guest(new Profile("Aman Verma"), new ContactInfo("9123456780"));
        Room room = new Room(new RoomDetails("304"));
        Booking booking = new Booking(guest, room);
        System.out.println("Guest: " + booking.getGuestName());
        System.out.println("Room: " + booking.getRoomNumber());
        System.out.println("Phone: " + booking.getGuestPhone());
    }
}

class Profile {
    private String fullName;

    Profile(String fullName) {
        this.fullName = fullName;
    }

    public String getFullName() {
        return fullName;
    }
}

class ContactInfo {
    private String phoneNumber;

    ContactInfo(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }
}

class Guest {
    private Profile profile;
    private ContactInfo contactInfo;

    Guest(Profile profile, ContactInfo contactInfo) {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile getProfile() {
        return profile;
    }

    public ContactInfo getContactInfo() {
        return contactInfo;
    }
}

class RoomDetails {
    private String roomNumber;

    RoomDetails(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getRoomNumber() {
        return roomNumber;
    }
}

class Room {
    private RoomDetails roomDetails;

    Room(RoomDetails roomDetails) {
        this.roomDetails = roomDetails;
    }

    public RoomDetails getRoomDetails() {
        return roomDetails;
    }
}

class Booking {
    private Guest guest;
    private Room room;

    Booking(Guest guest, Room room) {
        this.guest = guest;
        this.room = room;
    }

    public String getGuestName() {
        return guest.getProfile().getFullName();
    }

    public String getRoomNumber() {
        return room.getRoomDetails().getRoomNumber();
    }

    public String getGuestPhone() {
        return guest.getContactInfo().getPhoneNumber();
    }
}

```

**python**

```python
class Profile:
    def __init__(self, full_name):
        self._full_name = full_name

    def get_full_name(self):
        return self._full_name


class ContactInfo:
    def __init__(self, phone_number):
        self._phone_number = phone_number

    def get_phone_number(self):
        return self._phone_number


class Guest:
    def __init__(self, profile, contact_info):
        self._profile = profile
        self._contact_info = contact_info

    def get_profile(self):
        return self._profile

    def get_contact_info(self):
        return self._contact_info


class RoomDetails:
    def __init__(self, room_number):
        self._room_number = room_number

    def get_room_number(self):
        return self._room_number


class Room:
    def __init__(self, room_details):
        self._room_details = room_details

    def get_room_details(self):
        return self._room_details


class Booking:
    def __init__(self, guest, room):
        self._guest = guest
        self._room = room

    def get_guest_name(self):
        return self._guest.get_profile().get_full_name()

    def get_room_number(self):
        return self._room.get_room_details().get_room_number()

    def get_guest_phone(self):
        return self._guest.get_contact_info().get_phone_number()


def main():
    guest = Guest(Profile("Aman Verma"), ContactInfo("9123456780"))
    room = Room(RoomDetails("304"))
    booking = Booking(guest, room)
    print("Guest: " + booking.get_guest_name())
    print("Room: " + booking.get_room_number())
    print("Phone: " + booking.get_guest_phone())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Profile {
private:
    string fullName;

public:
    Profile(string fullName) : fullName(fullName) {}

    string getFullName() const {
        return fullName;
    }
};

class ContactInfo {
private:
    string phoneNumber;

public:
    ContactInfo(string phoneNumber) : phoneNumber(phoneNumber) {}

    string getPhoneNumber() const {
        return phoneNumber;
    }
};

class Guest {
private:
    Profile profile;
    ContactInfo contactInfo;

public:
    Guest(Profile profile, ContactInfo contactInfo) : profile(profile), contactInfo(contactInfo) {}

    Profile getProfile() const {
        return profile;
    }

    ContactInfo getContactInfo() const {
        return contactInfo;
    }
};

class RoomDetails {
private:
    string roomNumber;

public:
    RoomDetails(string roomNumber) : roomNumber(roomNumber) {}

    string getRoomNumber() const {
        return roomNumber;
    }
};

class Room {
private:
    RoomDetails roomDetails;

public:
    Room(RoomDetails roomDetails) : roomDetails(roomDetails) {}

    RoomDetails getRoomDetails() const {
        return roomDetails;
    }
};

class Booking {
private:
    Guest guest;
    Room room;

public:
    Booking(Guest guest, Room room) : guest(guest), room(room) {}

    string getGuestName() {
        return guest.getProfile().getFullName();
    }

    string getRoomNumber() {
        return room.getRoomDetails().getRoomNumber();
    }

    string getGuestPhone() {
        return guest.getContactInfo().getPhoneNumber();
    }
};

int main() {
    Guest guest(Profile("Aman Verma"), ContactInfo("9123456780"));
    Room room(RoomDetails("304"));
    Booking booking(guest, room);
    cout << "Guest: " << booking.getGuestName() << endl;
    cout << "Room: " << booking.getRoomNumber() << endl;
    cout << "Phone: " << booking.getGuestPhone() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Profile
{
    private string fullName;

    public Profile(string fullName)
    {
        this.fullName = fullName;
    }

    public string GetFullName()
    {
        return fullName;
    }
}

class ContactInfo
{
    private string phoneNumber;

    public ContactInfo(string phoneNumber)
    {
        this.phoneNumber = phoneNumber;
    }

    public string GetPhoneNumber()
    {
        return phoneNumber;
    }
}

class Guest
{
    private Profile profile;
    private ContactInfo contactInfo;

    public Guest(Profile profile, ContactInfo contactInfo)
    {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile GetProfile()
    {
        return profile;
    }

    public ContactInfo GetContactInfo()
    {
        return contactInfo;
    }
}

class RoomDetails
{
    private string roomNumber;

    public RoomDetails(string roomNumber)
    {
        this.roomNumber = roomNumber;
    }

    public string GetRoomNumber()
    {
        return roomNumber;
    }
}

class Room
{
    private RoomDetails roomDetails;

    public Room(RoomDetails roomDetails)
    {
        this.roomDetails = roomDetails;
    }

    public RoomDetails GetRoomDetails()
    {
        return roomDetails;
    }
}

class Booking
{
    private Guest guest;
    private Room room;

    public Booking(Guest guest, Room room)
    {
        this.guest = guest;
        this.room = room;
    }

    public string GetGuestName()
    {
        return guest.GetProfile().GetFullName();
    }

    public string GetRoomNumber()
    {
        return room.GetRoomDetails().GetRoomNumber();
    }

    public string GetGuestPhone()
    {
        return guest.GetContactInfo().GetPhoneNumber();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Guest guest = new Guest(new Profile("Aman Verma"), new ContactInfo("9123456780"));
        Room room = new Room(new RoomDetails("304"));
        Booking booking = new Booking(guest, room);
        Console.WriteLine("Guest: " + booking.GetGuestName());
        Console.WriteLine("Room: " + booking.GetRoomNumber());
        Console.WriteLine("Phone: " + booking.GetGuestPhone());
    }
}

```

**go**

```go
package main

import "fmt"

type Profile struct {
	fullName string
}

func newProfile(fullName string) *Profile {
	return &Profile{fullName: fullName}
}

func (p *Profile) getFullName() string {
	return p.fullName
}

type ContactInfo struct {
	phoneNumber string
}

func newContactInfo(phoneNumber string) *ContactInfo {
	return &ContactInfo{phoneNumber: phoneNumber}
}

func (c *ContactInfo) getPhoneNumber() string {
	return c.phoneNumber
}

type Guest struct {
	profile     *Profile
	contactInfo *ContactInfo
}

func newGuest(profile *Profile, contactInfo *ContactInfo) *Guest {
	return &Guest{profile: profile, contactInfo: contactInfo}
}

func (g *Guest) getProfile() *Profile {
	return g.profile
}

func (g *Guest) getContactInfo() *ContactInfo {
	return g.contactInfo
}

type RoomDetails struct {
	roomNumber string
}

func newRoomDetails(roomNumber string) *RoomDetails {
	return &RoomDetails{roomNumber: roomNumber}
}

func (r *RoomDetails) getRoomNumber() string {
	return r.roomNumber
}

type Room struct {
	roomDetails *RoomDetails
}

func newRoom(roomDetails *RoomDetails) *Room {
	return &Room{roomDetails: roomDetails}
}

func (r *Room) getRoomDetails() *RoomDetails {
	return r.roomDetails
}

type Booking struct {
	guest *Guest
	room  *Room
}

func newBooking(guest *Guest, room *Room) *Booking {
	return &Booking{guest: guest, room: room}
}

func (b *Booking) getGuestName() string {
	return b.guest.getProfile().getFullName()
}

func (b *Booking) getRoomNumber() string {
	return b.room.getRoomDetails().getRoomNumber()
}

func (b *Booking) getGuestPhone() string {
	return b.guest.getContactInfo().getPhoneNumber()
}

func main() {
	guest := newGuest(newProfile("Aman Verma"), newContactInfo("9123456780"))
	room := newRoom(newRoomDetails("304"))
	booking := newBooking(guest, room)
	fmt.Println("Guest: " + booking.getGuestName())
	fmt.Println("Room: " + booking.getRoomNumber())
	fmt.Println("Phone: " + booking.getGuestPhone())
}

```

##### Step 2: Simplify`NotificationService`

**java**

```java
public class Main {
    public static void main(String[] args) {
        Guest guest = new Guest(new Profile("Aman Verma"), new ContactInfo("9123456780"));
        Room room = new Room(new RoomDetails("304"));
        Booking booking = new Booking(guest, room);
        new NotificationService().sendBookingConfirmation(booking);
    }
}

class Profile {
    private String fullName;

    Profile(String fullName) {
        this.fullName = fullName;
    }

    public String getFullName() {
        return fullName;
    }
}

class ContactInfo {
    private String phoneNumber;

    ContactInfo(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }
}

class Guest {
    private Profile profile;
    private ContactInfo contactInfo;

    Guest(Profile profile, ContactInfo contactInfo) {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile getProfile() {
        return profile;
    }

    public ContactInfo getContactInfo() {
        return contactInfo;
    }
}

class RoomDetails {
    private String roomNumber;

    RoomDetails(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getRoomNumber() {
        return roomNumber;
    }
}

class Room {
    private RoomDetails roomDetails;

    Room(RoomDetails roomDetails) {
        this.roomDetails = roomDetails;
    }

    public RoomDetails getRoomDetails() {
        return roomDetails;
    }
}

class Booking {
    private Guest guest;
    private Room room;

    Booking(Guest guest, Room room) {
        this.guest = guest;
        this.room = room;
    }

    public String getGuestName() {
        return guest.getProfile().getFullName();
    }

    public String getRoomNumber() {
        return room.getRoomDetails().getRoomNumber();
    }

    public String getGuestPhone() {
        return guest.getContactInfo().getPhoneNumber();
    }
}

class NotificationService {
    public void sendBookingConfirmation(Booking booking) {
        String guestName = booking.getGuestName();
        String roomNumber = booking.getRoomNumber();
        String phone = booking.getGuestPhone();

        String message = String.format(
            "Dear %s, your room %s is ready. Contact: %s",
            guestName, roomNumber, phone);
        System.out.println("SMS to " + phone + ": " + message);
    }
}

```

**python**

```python
class Profile:
    def __init__(self, full_name):
        self._full_name = full_name

    def get_full_name(self):
        return self._full_name


class ContactInfo:
    def __init__(self, phone_number):
        self._phone_number = phone_number

    def get_phone_number(self):
        return self._phone_number


class Guest:
    def __init__(self, profile, contact_info):
        self._profile = profile
        self._contact_info = contact_info

    def get_profile(self):
        return self._profile

    def get_contact_info(self):
        return self._contact_info


class RoomDetails:
    def __init__(self, room_number):
        self._room_number = room_number

    def get_room_number(self):
        return self._room_number


class Room:
    def __init__(self, room_details):
        self._room_details = room_details

    def get_room_details(self):
        return self._room_details


class Booking:
    def __init__(self, guest, room):
        self._guest = guest
        self._room = room

    def get_guest_name(self):
        return self._guest.get_profile().get_full_name()

    def get_room_number(self):
        return self._room.get_room_details().get_room_number()

    def get_guest_phone(self):
        return self._guest.get_contact_info().get_phone_number()


class NotificationService:
    def send_booking_confirmation(self, booking):
        guest_name = booking.get_guest_name()
        room_number = booking.get_room_number()
        phone = booking.get_guest_phone()

        message = "Dear %s, your room %s is ready. Contact: %s" % (
            guest_name, room_number, phone)
        print("SMS to " + phone + ": " + message)


def main():
    guest = Guest(Profile("Aman Verma"), ContactInfo("9123456780"))
    room = Room(RoomDetails("304"))
    booking = Booking(guest, room)
    NotificationService().send_booking_confirmation(booking)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Profile {
private:
    string fullName;

public:
    Profile(string fullName) : fullName(fullName) {}

    string getFullName() const {
        return fullName;
    }
};

class ContactInfo {
private:
    string phoneNumber;

public:
    ContactInfo(string phoneNumber) : phoneNumber(phoneNumber) {}

    string getPhoneNumber() const {
        return phoneNumber;
    }
};

class Guest {
private:
    Profile profile;
    ContactInfo contactInfo;

public:
    Guest(Profile profile, ContactInfo contactInfo) : profile(profile), contactInfo(contactInfo) {}

    Profile getProfile() const {
        return profile;
    }

    ContactInfo getContactInfo() const {
        return contactInfo;
    }
};

class RoomDetails {
private:
    string roomNumber;

public:
    RoomDetails(string roomNumber) : roomNumber(roomNumber) {}

    string getRoomNumber() const {
        return roomNumber;
    }
};

class Room {
private:
    RoomDetails roomDetails;

public:
    Room(RoomDetails roomDetails) : roomDetails(roomDetails) {}

    RoomDetails getRoomDetails() const {
        return roomDetails;
    }
};

class Booking {
private:
    Guest guest;
    Room room;

public:
    Booking(Guest guest, Room room) : guest(guest), room(room) {}

    string getGuestName() {
        return guest.getProfile().getFullName();
    }

    string getRoomNumber() {
        return room.getRoomDetails().getRoomNumber();
    }

    string getGuestPhone() {
        return guest.getContactInfo().getPhoneNumber();
    }
};

class NotificationService {
public:
    void sendBookingConfirmation(Booking booking) {
        string guestName = booking.getGuestName();
        string roomNumber = booking.getRoomNumber();
        string phone = booking.getGuestPhone();

        string message = "Dear " + guestName + ", your room " + roomNumber +
                          " is ready. Contact: " + phone;
        cout << "SMS to " << phone << ": " << message << endl;
    }
};

int main() {
    Guest guest(Profile("Aman Verma"), ContactInfo("9123456780"));
    Room room(RoomDetails("304"));
    Booking booking(guest, room);
    NotificationService().sendBookingConfirmation(booking);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Profile
{
    private string fullName;

    public Profile(string fullName)
    {
        this.fullName = fullName;
    }

    public string GetFullName()
    {
        return fullName;
    }
}

class ContactInfo
{
    private string phoneNumber;

    public ContactInfo(string phoneNumber)
    {
        this.phoneNumber = phoneNumber;
    }

    public string GetPhoneNumber()
    {
        return phoneNumber;
    }
}

class Guest
{
    private Profile profile;
    private ContactInfo contactInfo;

    public Guest(Profile profile, ContactInfo contactInfo)
    {
        this.profile = profile;
        this.contactInfo = contactInfo;
    }

    public Profile GetProfile()
    {
        return profile;
    }

    public ContactInfo GetContactInfo()
    {
        return contactInfo;
    }
}

class RoomDetails
{
    private string roomNumber;

    public RoomDetails(string roomNumber)
    {
        this.roomNumber = roomNumber;
    }

    public string GetRoomNumber()
    {
        return roomNumber;
    }
}

class Room
{
    private RoomDetails roomDetails;

    public Room(RoomDetails roomDetails)
    {
        this.roomDetails = roomDetails;
    }

    public RoomDetails GetRoomDetails()
    {
        return roomDetails;
    }
}

class Booking
{
    private Guest guest;
    private Room room;

    public Booking(Guest guest, Room room)
    {
        this.guest = guest;
        this.room = room;
    }

    public string GetGuestName()
    {
        return guest.GetProfile().GetFullName();
    }

    public string GetRoomNumber()
    {
        return room.GetRoomDetails().GetRoomNumber();
    }

    public string GetGuestPhone()
    {
        return guest.GetContactInfo().GetPhoneNumber();
    }
}

class NotificationService
{
    public void SendBookingConfirmation(Booking booking)
    {
        string guestName = booking.GetGuestName();
        string roomNumber = booking.GetRoomNumber();
        string phone = booking.GetGuestPhone();

        string message = string.Format(
            "Dear {0}, your room {1} is ready. Contact: {2}",
            guestName, roomNumber, phone);
        Console.WriteLine("SMS to " + phone + ": " + message);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Guest guest = new Guest(new Profile("Aman Verma"), new ContactInfo("9123456780"));
        Room room = new Room(new RoomDetails("304"));
        Booking booking = new Booking(guest, room);
        new NotificationService().SendBookingConfirmation(booking);
    }
}

```

**go**

```go
package main

import "fmt"

type Profile struct {
	fullName string
}

func newProfile(fullName string) *Profile {
	return &Profile{fullName: fullName}
}

func (p *Profile) getFullName() string {
	return p.fullName
}

type ContactInfo struct {
	phoneNumber string
}

func newContactInfo(phoneNumber string) *ContactInfo {
	return &ContactInfo{phoneNumber: phoneNumber}
}

func (c *ContactInfo) getPhoneNumber() string {
	return c.phoneNumber
}

type Guest struct {
	profile     *Profile
	contactInfo *ContactInfo
}

func newGuest(profile *Profile, contactInfo *ContactInfo) *Guest {
	return &Guest{profile: profile, contactInfo: contactInfo}
}

func (g *Guest) getProfile() *Profile {
	return g.profile
}

func (g *Guest) getContactInfo() *ContactInfo {
	return g.contactInfo
}

type RoomDetails struct {
	roomNumber string
}

func newRoomDetails(roomNumber string) *RoomDetails {
	return &RoomDetails{roomNumber: roomNumber}
}

func (r *RoomDetails) getRoomNumber() string {
	return r.roomNumber
}

type Room struct {
	roomDetails *RoomDetails
}

func newRoom(roomDetails *RoomDetails) *Room {
	return &Room{roomDetails: roomDetails}
}

func (r *Room) getRoomDetails() *RoomDetails {
	return r.roomDetails
}

type Booking struct {
	guest *Guest
	room  *Room
}

func newBooking(guest *Guest, room *Room) *Booking {
	return &Booking{guest: guest, room: room}
}

func (b *Booking) getGuestName() string {
	return b.guest.getProfile().getFullName()
}

func (b *Booking) getRoomNumber() string {
	return b.room.getRoomDetails().getRoomNumber()
}

func (b *Booking) getGuestPhone() string {
	return b.guest.getContactInfo().getPhoneNumber()
}

type NotificationService struct{}

func (n *NotificationService) sendBookingConfirmation(booking *Booking) {
	guestName := booking.getGuestName()
	roomNumber := booking.getRoomNumber()
	phone := booking.getGuestPhone()

	message := fmt.Sprintf(
		"Dear %s, your room %s is ready. Contact: %s",
		guestName, roomNumber, phone)
	fmt.Println("SMS to " + phone + ": " + message)
}

func main() {
	guest := newGuest(newProfile("Aman Verma"), newContactInfo("9123456780"))
	room := newRoom(newRoomDetails("304"))
	booking := newBooking(guest, room)
	service := &NotificationService{}
	service.sendBookingConfirmation(booking)
}

```

## 7. Why This Works

**Single point of change.** If `Room` restructures how it stores room numbers, you update `Booking.getRoomNumber()` only. Nothing else breaks.

**Easy to test.** To test `NotificationService` you only mock `Booking` with three simple return values. No chain of mocks needed.

**Self documenting.** Method names like `getGuestName()` and `getRoomNumber()` clearly describe what is being retrieved without exposing how it is obtained.

**Contained ripple effects.** Internal changes inside `Guest`, `Room`, or `ContactInfo` stay contained within the classes that own them.
