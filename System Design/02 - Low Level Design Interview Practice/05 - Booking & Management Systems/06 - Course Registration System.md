# Course Registration System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Low** · Companies: Coursera, Udemy, Unacademy · Full Access

Source: https://algorithmxlr8.io/lld-problems/course-registration-system

## Content

## 1. Problem Statement

Design a **Course Registration System** that lets students enroll in course sections. A section has a fixed weekly meeting time and a seat capacity. Enrollment must be blocked when a student has **not completed the course's prerequisite**, or when the section's meeting time **overlaps** with a section the student is already enrolled in. When a section is full but eligible, the student joins a **FIFO waitlist** and is automatically promoted if a seat later frees up through another student dropping.- **Actors:** Student (enrolls, drops), CourseRegistrationService (the core orchestrator).
- **Scope:** single-semester registration with prerequisite validation, cross-section schedule-conflict detection, and capacity waitlisting.

The distinguishing mechanic here is checking a NEW section's time slot against every section a student is ALREADY enrolled in, plus a prerequisite gate, layered before the familiar capacity-and-waitlist mechanic already used by Concert Ticketing and Airline Management.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Course catalog:** define courses, each with at most one prerequisite course.
- **Section offerings:** define sections of a course with a weekly meeting time (day, start hour, end hour) and a seat capacity.
- **Enrollment:** a student requests to enroll in a section; the system validates prerequisites and schedule conflicts before checking capacity.
- **Waitlist:** if the section is eligible but full, the student joins a FIFO waitlist.
- **Drop:** dropping a confirmed enrollment frees the seat and automatically promotes the longest-waiting waitlisted student, if any.
- **Rejection:** ineligible enrollment attempts are rejected immediately with a specific reason.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/course-registration-system/1784902220267-745976297.png)

- **Scalability:** supporting many courses, sections, and students must not require touching existing enrollment logic.
- **Extensibility:** new eligibility rules (e.g., minimum GPA, class standing) should plug in without rewriting the service.
- **Maintainability:** eligibility checking, notification, and section creation are isolated in their own classes.
- **Performance:** the schedule-conflict check is O(number of sections the student is already enrolled in), which stays small in practice.
- **Thread safety:** two students enrolling in the last seat of a section concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Can a course have more than one prerequisite, or is it always at most one for this design?
- Should a schedule conflict be checked against sections in the same term only, or across a whole enrollment history?
- Should the eligibility recheck happen again at waitlist-promotion time, in case the student's schedule changed while waiting?
- Is there a maximum number of credits or sections a student can be enrolled in simultaneously?
- Should instructors or capacity changes be modeled, or is the section's capacity fixed once created?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Each course has at most one direct prerequisite; multi-level prerequisite chains are not walked recursively (the student is simply marked as having completed a given course id).
- A section meets once a week on a single day, with a single start and end hour; multi-day or multi-slot sections are out of scope.
- **Eligibility (prerequisite and schedule conflict) is checked only at initial enrollment time, not re-checked when a waitlisted student is later promoted**, since the assumption is that the student's eligibility does not change while waiting, which is reasonable within a single registration window.
- Waitlist capacity is unbounded in this design (any number of students may wait), unlike the bounded overbooking waitlist used in Airline Management System.

---

## 6. Core Entities

The design centers on **five core entities**:

![](../images/course-registration-system/1784902221744-324878743.png)

- **Course:** a catalog entry with an optional prerequisite course id.
- **Section:** a scheduled offering of a course with a day/hour slot and capacity.
- **Student:** tracks which courses they have completed.
- **Enrollment:** ties a student to a section, confirmed or waitlisted.
- **Waitlist:** a FIFO queue of enrollments per section, used once capacity is reached.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/course-registration-system/1784902223138-25772085.png)

- **Course to Section** is one-to-many.
- **Course to Course (prerequisite)** is zero-or-one, self-referencing.
- **Student to Enrollment** is one-to-many.
- **Enrollment to Section** is many-to-one.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/course-registration-system/1784902237610-239407868.png)

---

## 9. Design Patterns Used

Three patterns keep eligibility checking, notification, and section creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Enrollment Eligibility)

**Why needed:** what makes an enrollment attempt eligible (prerequisites, schedule conflicts, and potentially future rules like GPA minimums) is a business rule set that evolves independently of the enrollment workflow itself.

![](../images/course-registration-system/1784902224766-551137667.png)

**Why it is the best fit:** a new eligibility rule is a new strategy implementation (or a decorator over the existing one), with zero changes to CourseRegistrationService. **What it solves:** it isolates frequently-revised academic policy from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** confirmations, rejections, waitlisting, promotions, and drops are all events a real registrar system would want to react to (email, transcripts, billing).

![](../images/course-registration-system/1784902226442-925249148.png)

**Why it is the best fit:** CourseRegistrationService does not need to know who is listening. **What it solves:** it decouples the core enrollment workflow from side effects.

### 9.3 Factory Pattern (Section Creation)

**Why needed:** section id generation should not be scattered across catalog setup code.

![](../images/course-registration-system/1784902228586-86079176.png)

**Why it is the best fit:** standing up a new term's sections becomes a handful of factory calls. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Course:** attributes courseId, title, prerequisiteCourseId; responsibility: describe a catalog entry.
- **Section:** attributes sectionId, courseId, dayOfWeek, startHour, endHour, capacity; responsibility: describe one scheduled offering.
- **SectionFactory:** method createSections(course, count, capacity, day, startHour, endHour); responsibility: generate sequential section ids.
- **Student:** attributes studentId, name, completedCourses; responsibility: track academic history relevant to eligibility.
- **Enrollment:** attributes enrollmentId, studentId, sectionId, status; responsibility: capture one enrollment end-to-end.
- **CourseRegistrationService:** the orchestrator; responsibility: check eligibility, assign or waitlist seats, process drops and promotions, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/course-registration-system/1784902230172-30466913.png)

- **EnrollmentEligibilityStrategy:** checkEligibility(student, course, section, currentSections): returns null if eligible, or a rejection reason string.
- **EnrollmentObserver:** onEnrollmentConfirmed / onEnrollmentRejected / onWaitlisted / onWaitlistPromoted / onEnrollmentDropped: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful enrollment**, a **rejection due to schedule conflict** (after the prerequisite is already satisfied), and a **waitlist promotion triggered by a drop**.

### 12.1 Successful Enrollment

![](../images/course-registration-system/1784902239611-278343497.png)

### 12.2 Rejected for Schedule Conflict

![](../images/course-registration-system/1784902242950-643929585.png)

### 12.3 Waitlist Promotion Triggered by a Drop

![](../images/course-registration-system/1784902244797-803330681.png)

---

## 13. Important Workflows

The **end-to-end happy path**, alongside its rejection and waitlist branches, looks like this:

![](../images/course-registration-system/1784902231804-117587931.png)

- **Happy path:** enroll → prerequisite satisfied → no schedule conflict → seat free → CONFIRMED.
- **Rejection paths:** enroll → prerequisite missing → rejected, or → schedule conflict found → rejected.
- **Waitlist path:** enroll → eligible → no seat free → join FIFO waitlist → WAITLISTED.
- **Drop path:** drop → free the seat → if waitlist non-empty, promote the longest-waiting entry into the freed seat.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **enroll(studentId, sectionId):** validates eligibility, then assigns a seat or joins the waitlist, or throws if ineligible or completely full.
- **dropEnrollment(enrollmentId):** frees a confirmed enrollment's seat (or removes a waitlisted entry) and triggers waitlist promotion if applicable.
- **markCourseCompleted(studentId, courseId):** records that a student has finished a course, satisfying it as a future prerequisite.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/course-registration-system/1784902233644-979472266.png)

- **EnrollmentNotEligibleException:** thrown for both prerequisite-not-met and schedule-conflict rejections, carrying the specific reason.
- **SectionFullException:** the section has no free seat and this design's unbounded waitlist logic still applies (this exception exists for a future bounded-waitlist variant).
- **InvalidEnrollmentException:** dropEnrollment is called with an unknown or already-dropped enrollment id.

---

## 16. Concurrency Considerations

The **critical race** is two students enrolling in the last available seat of a section at the same moment.

![](../images/course-registration-system/1784902236077-25550590.png)

Synchronizing the seat-count-check-and-assign step per section ensures the check and the status update happen **atomically**, so only one enrollment can ever claim the last seat.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new eligibility rule (minimum GPA, class standing, corequisites) is a new EnrollmentEligibilityStrategy implementation, or a decorator wrapping the existing one.
- A new notification channel (SMS, transcript system) is a new EnrollmentObserver implementation.
- Recursive multi-level prerequisite chains can be added inside the existing strategy without touching the service.
- A bounded waitlist (like Airline Management System's overbooking limit) can be added by capping queue size in the enroll method.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Section tracks scheduling data, EnrollmentEligibilityStrategy decides eligibility, EnrollmentObserver reacts to events, each for one reason to change.
- **Open/Closed:** new eligibility or notification behavior extends via new classes, not edits to CourseRegistrationService.
- **Liskov Substitution:** any EnrollmentEligibilityStrategy or EnrollmentObserver implementation can replace another without breaking the service.
- **Interface Segregation:** EnrollmentObserver exposes only the five lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** CourseRegistrationService depends on the EnrollmentEligibilityStrategy and EnrollmentObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A student enrolling in a section that ends exactly when another begins on the same day is not a conflict (strict overlap check, back-to-back slots allowed).
- Dropping a waitlisted (not yet seated) enrollment simply removes it from the queue, no seat to free.
- Dropping the same enrollment twice throws InvalidEnrollmentException on the second call.
- A course with no prerequisite always passes the prerequisite check.

---

## 20. Complexity Analysis

- **enroll:** O(k) for the schedule-conflict check, where k is the number of sections the student is already enrolled in; O(1) for the seat-count check.
- **dropEnrollment:** O(1) to free the seat plus O(1) to pop the head of the waitlist queue.
- **Space:** O(sections + enrollments + waitlisted) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/course-registration-system/1784902246859-628681515.png)

- An index on Enrollment(studentId, status) speeds up building a student's current-sections list for conflict checking.
- An index on Enrollment(sectionId, status) speeds up counting confirmed seats per section.

---

## 22. Improvements & Follow-Up Questions

- Re-check eligibility at waitlist-promotion time in case the student's schedule changed while waiting.
- Support recursive multi-level prerequisite chains instead of a single direct prerequisite.
- Add a maximum credit-hour or maximum-section-count cap per student per term.
- In a distributed deployment, move seat-count locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

Course, Section and SectionFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Course intro = new Course("CS101", "Intro to Programming", null);
        Course dataStructures = new Course("CS201", "Data Structures", "CS101");
        describe(intro);
        describe(dataStructures);

        SectionFactory factory = new SectionFactory();
        java.util.List<Section> mondays = factory.createSections("CS101", 2, 30, "MONDAY", 9, 11);
        Section afterIntro = factory.createSections("CS201", 1, 25, "MONDAY", 11, 12).get(0);
        Section wednesday = factory.createSections("CS201", 1, 20, "WEDNESDAY", 9, 11).get(0);

        java.util.List<Section> all = new java.util.ArrayList<>(mondays);
        all.add(afterIntro);
        all.add(wednesday);
        for (Section s : all) {
            System.out.println(s.getSectionId() + " " + s.getCourseId() + " " + s.getDayOfWeek() + " "
                    + s.getStartHour() + "-" + s.getEndHour() + " seats " + s.getCapacity());
        }

        Section first = mondays.get(0);
        System.out.println("SEC1 overlaps SEC2: " + first.overlaps(mondays.get(1)));
        System.out.println("SEC1 overlaps SEC3: " + first.overlaps(afterIntro));
        System.out.println("SEC1 overlaps SEC4: " + first.overlaps(wednesday));
    }

    static void describe(Course course) {
        if (course.getPrerequisiteCourseId() == null) {
            System.out.println(course.getCourseId() + " " + course.getTitle() + " has no prerequisite");
        } else {
            System.out.println(course.getCourseId() + " " + course.getTitle() + " requires " + course.getPrerequisiteCourseId());
        }
    }
}

// A catalog entry, optionally requiring another course first.
class Course {
    private final String courseId;             // unique id, e.g. CS101
    private final String title;                // display title
    private final String prerequisiteCourseId;  // null if no prerequisite

    public Course(String courseId, String title, String prerequisiteCourseId) {
        this.courseId = courseId;                 // store id
        this.title = title;                        // store title
        this.prerequisiteCourseId = prerequisiteCourseId; // store prerequisite, may be null
    }

    public String getCourseId() { return courseId; }                       // id getter
    public String getTitle() { return title; }                            // title getter
    public String getPrerequisiteCourseId() { return prerequisiteCourseId; } // prerequisite getter
}

// One scheduled weekly offering of a course.
class Section {
    private final String sectionId;   // unique id, e.g. SEC1
    private final String courseId;    // which course this offers
    private final String dayOfWeek;   // e.g. "MONDAY"
    private final int startHour;      // 24-hour clock start
    private final int endHour;        // 24-hour clock end
    private final int capacity;       // total seats

    public Section(String sectionId, String courseId, String dayOfWeek, int startHour, int endHour, int capacity) {
        this.sectionId = sectionId;   // store id
        this.courseId = courseId;     // store course
        this.dayOfWeek = dayOfWeek;   // store day
        this.startHour = startHour;   // store start hour
        this.endHour = endHour;       // store end hour
        this.capacity = capacity;     // store capacity
    }

    public String getSectionId() { return sectionId; }  // id getter
    public String getCourseId() { return courseId; }     // course getter
    public String getDayOfWeek() { return dayOfWeek; }   // day getter
    public int getStartHour() { return startHour; }      // start getter
    public int getEndHour() { return endHour; }          // end getter
    public int getCapacity() { return capacity; }        // capacity getter

    // True if this section's weekly slot overlaps another one.
    public boolean overlaps(Section other) {
        if (!this.dayOfWeek.equals(other.dayOfWeek)) return false; // different days never conflict
        return this.startHour < other.endHour && other.startHour < this.endHour; // strict interval overlap
    }
}

// Creates sections with sequential ids for a course.
class SectionFactory {
    private int counter = 0; // running id counter across all sections created

    public java.util.List<Section> createSections(String courseId, int count, int capacity,
                                                    String dayOfWeek, int startHour, int endHour) {
        java.util.List<Section> created = new java.util.ArrayList<>(); // result list
        for (int i = 0; i < count; i++) {                                // create 'count' sections
            counter++;                                                    // bump id counter
            created.add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity)); // e.g. SEC1
        }
        return created; // hand back the new sections
    }
}

```

**python**

```python
# A catalog entry, optionally requiring another course first.
class Course:
    def __init__(self, course_id, title, prerequisite_course_id):
        self.course_id = course_id                       # unique id, e.g. CS101
        self.title = title                                 # display title
        self.prerequisite_course_id = prerequisite_course_id  # None if no prerequisite

# One scheduled weekly offering of a course.
class Section:
    def __init__(self, section_id, course_id, day_of_week, start_hour, end_hour, capacity):
        self.section_id = section_id     # unique id, e.g. SEC1
        self.course_id = course_id       # which course this offers
        self.day_of_week = day_of_week   # e.g. "MONDAY"
        self.start_hour = start_hour     # 24-hour clock start
        self.end_hour = end_hour         # 24-hour clock end
        self.capacity = capacity         # total seats

    def overlaps(self, other):
        if self.day_of_week != other.day_of_week:  # different days never conflict
            return False
        return self.start_hour < other.end_hour and other.start_hour < self.end_hour  # strict interval overlap

# Creates sections with sequential ids for a course.
class SectionFactory:
    def __init__(self):
        self.counter = 0  # running id counter across all sections created

    def create_sections(self, course_id, count, capacity, day_of_week, start_hour, end_hour):
        created = []                                          # result list
        for _ in range(count):                                 # create 'count' sections
            self.counter += 1                                    # bump id counter
            created.append(Section(f"SEC{self.counter}", course_id, day_of_week, start_hour, end_hour, capacity))  # e.g. SEC1
        return created  # hand back the new sections


def describe(course):
    if course.prerequisite_course_id is None:
        print(f"{course.course_id} {course.title} has no prerequisite")
    else:
        print(f"{course.course_id} {course.title} requires {course.prerequisite_course_id}")


def main():
    intro = Course("CS101", "Intro to Programming", None)
    data_structures = Course("CS201", "Data Structures", "CS101")
    describe(intro)
    describe(data_structures)

    factory = SectionFactory()
    mondays = factory.create_sections("CS101", 2, 30, "MONDAY", 9, 11)
    after_intro = factory.create_sections("CS201", 1, 25, "MONDAY", 11, 12)[0]
    wednesday = factory.create_sections("CS201", 1, 20, "WEDNESDAY", 9, 11)[0]

    for s in mondays + [after_intro, wednesday]:
        print(f"{s.section_id} {s.course_id} {s.day_of_week} {s.start_hour}-{s.end_hour} seats {s.capacity}")

    first = mondays[0]
    print(f"SEC1 overlaps SEC2: {str(first.overlaps(mondays[1])).lower()}")
    print(f"SEC1 overlaps SEC3: {str(first.overlaps(after_intro)).lower()}")
    print(f"SEC1 overlaps SEC4: {str(first.overlaps(wednesday)).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// A catalog entry, optionally requiring another course first.
class Course {
public:
    string courseId;              // unique id, e.g. CS101
    string title;                  // display title
    string prerequisiteCourseId;   // empty if no prerequisite

    Course() {}
    Course(string id, string t, string prereq) : courseId(id), title(t), prerequisiteCourseId(prereq) {}
    // constructor stores id, title, and optional prerequisite
};

// One scheduled weekly offering of a course.
class Section {
public:
    string sectionId;   // unique id, e.g. SEC1
    string courseId;    // which course this offers
    string dayOfWeek;    // e.g. "MONDAY"
    int startHour;        // 24-hour clock start
    int endHour;           // 24-hour clock end
    int capacity;          // total seats

    Section() {}
    Section(string id, string course, string day, int start, int end, int cap)
        : sectionId(id), courseId(course), dayOfWeek(day), startHour(start), endHour(end), capacity(cap) {}
    // constructor stores the full weekly slot and capacity

    bool overlaps(const Section& other) const {
        if (dayOfWeek != other.dayOfWeek) return false;             // different days never conflict
        return startHour < other.endHour && other.startHour < endHour; // strict interval overlap
    }
};

// Creates sections with sequential ids for a course.
class SectionFactory {
    int counter = 0; // running id counter across all sections created

public:
    vector<Section> createSections(string courseId, int count, int capacity,
                                    string dayOfWeek, int startHour, int endHour) {
        vector<Section> created;             // result list
        for (int i = 0; i < count; i++) {      // create 'count' sections
            counter++;                           // bump id counter
            created.push_back(Section("SEC" + to_string(counter), courseId, dayOfWeek, startHour, endHour, capacity)); // e.g. SEC1
        }
        return created; // hand back the new sections
    }
};

void describe(const Course& course) {
    if (course.prerequisiteCourseId.empty()) {
        cout << course.courseId << " " << course.title << " has no prerequisite" << endl;
    } else {
        cout << course.courseId << " " << course.title << " requires " << course.prerequisiteCourseId << endl;
    }
}

int main() {
    Course intro("CS101", "Intro to Programming", "");
    Course dataStructures("CS201", "Data Structures", "CS101");
    describe(intro);
    describe(dataStructures);

    SectionFactory factory;
    vector<Section> mondays = factory.createSections("CS101", 2, 30, "MONDAY", 9, 11);
    Section afterIntro = factory.createSections("CS201", 1, 25, "MONDAY", 11, 12)[0];
    Section wednesday = factory.createSections("CS201", 1, 20, "WEDNESDAY", 9, 11)[0];

    vector<Section> all = mondays;
    all.push_back(afterIntro);
    all.push_back(wednesday);
    for (const Section& s : all) {
        cout << s.sectionId << " " << s.courseId << " " << s.dayOfWeek << " "
             << s.startHour << "-" << s.endHour << " seats " << s.capacity << endl;
    }

    const Section& first = mondays[0];
    cout << boolalpha;
    cout << "SEC1 overlaps SEC2: " << first.overlaps(mondays[1]) << endl;
    cout << "SEC1 overlaps SEC3: " << first.overlaps(afterIntro) << endl;
    cout << "SEC1 overlaps SEC4: " << first.overlaps(wednesday) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        Course intro = new Course("CS101", "Intro to Programming", null);
        Course dataStructures = new Course("CS201", "Data Structures", "CS101");
        Describe(intro);
        Describe(dataStructures);

        SectionFactory factory = new SectionFactory();
        List<Section> mondays = factory.CreateSections("CS101", 2, 30, "MONDAY", 9, 11);
        Section afterIntro = factory.CreateSections("CS201", 1, 25, "MONDAY", 11, 12)[0];
        Section wednesday = factory.CreateSections("CS201", 1, 20, "WEDNESDAY", 9, 11)[0];

        List<Section> all = new List<Section>(mondays);
        all.Add(afterIntro);
        all.Add(wednesday);
        foreach (Section s in all)
        {
            Console.WriteLine(s.SectionId + " " + s.CourseId + " " + s.DayOfWeek + " "
                + s.StartHour + "-" + s.EndHour + " seats " + s.Capacity);
        }

        Section first = mondays[0];
        Console.WriteLine("SEC1 overlaps SEC2: " + Bool(first.Overlaps(mondays[1])));
        Console.WriteLine("SEC1 overlaps SEC3: " + Bool(first.Overlaps(afterIntro)));
        Console.WriteLine("SEC1 overlaps SEC4: " + Bool(first.Overlaps(wednesday)));
    }

    static string Bool(bool value)
    {
        return value ? "true" : "false";
    }

    static void Describe(Course course)
    {
        if (course.PrerequisiteCourseId == null)
        {
            Console.WriteLine(course.CourseId + " " + course.Title + " has no prerequisite");
        }
        else
        {
            Console.WriteLine(course.CourseId + " " + course.Title + " requires " + course.PrerequisiteCourseId);
        }
    }
}

class Course
{
    public string CourseId { get; private set; }
    public string Title { get; private set; }
    public string PrerequisiteCourseId { get; private set; }

    public Course(string courseId, string title, string prerequisiteCourseId)
    {
        CourseId = courseId;
        Title = title;
        PrerequisiteCourseId = prerequisiteCourseId;
    }
}

class Section
{
    public string SectionId { get; private set; }
    public string CourseId { get; private set; }
    public string DayOfWeek { get; private set; }
    public int StartHour { get; private set; }
    public int EndHour { get; private set; }
    public int Capacity { get; private set; }

    public Section(string sectionId, string courseId, string dayOfWeek, int startHour, int endHour, int capacity)
    {
        SectionId = sectionId;
        CourseId = courseId;
        DayOfWeek = dayOfWeek;
        StartHour = startHour;
        EndHour = endHour;
        Capacity = capacity;
    }

    public bool Overlaps(Section other)
    {
        if (DayOfWeek != other.DayOfWeek) return false;
        return StartHour < other.EndHour && other.StartHour < EndHour;
    }
}

class SectionFactory
{
    private int counter = 0;

    public List<Section> CreateSections(string courseId, int count, int capacity,
                                        string dayOfWeek, int startHour, int endHour)
    {
        List<Section> created = new List<Section>();
        for (int i = 0; i < count; i++)
        {
            counter++;
            created.Add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
}

```

**go**

```go
package main

import "fmt"

type Course struct {
	CourseID             string
	Title                string
	PrerequisiteCourseID string
}

func NewCourse(courseID, title, prerequisiteCourseID string) *Course {
	return &Course{CourseID: courseID, Title: title, PrerequisiteCourseID: prerequisiteCourseID}
}

type Section struct {
	SectionID string
	CourseID  string
	DayOfWeek string
	StartHour int
	EndHour   int
	Capacity  int
}

func NewSection(sectionID, courseID, dayOfWeek string, startHour, endHour, capacity int) *Section {
	return &Section{SectionID: sectionID, CourseID: courseID, DayOfWeek: dayOfWeek, StartHour: startHour, EndHour: endHour, Capacity: capacity}
}

func (s *Section) Overlaps(other *Section) bool {
	if s.DayOfWeek != other.DayOfWeek {
		return false
	}
	return s.StartHour < other.EndHour && other.StartHour < s.EndHour
}

type SectionFactory struct {
	counter int
}

func (f *SectionFactory) CreateSections(courseID string, count, capacity int, dayOfWeek string, startHour, endHour int) []*Section {
	created := []*Section{}
	for i := 0; i < count; i++ {
		f.counter++
		created = append(created, NewSection(fmt.Sprintf("SEC%d", f.counter), courseID, dayOfWeek, startHour, endHour, capacity))
	}
	return created
}

func describe(course *Course) {
	if course.PrerequisiteCourseID == "" {
		fmt.Println(course.CourseID + " " + course.Title + " has no prerequisite")
	} else {
		fmt.Println(course.CourseID + " " + course.Title + " requires " + course.PrerequisiteCourseID)
	}
}

func main() {
	intro := NewCourse("CS101", "Intro to Programming", "")
	dataStructures := NewCourse("CS201", "Data Structures", "CS101")
	describe(intro)
	describe(dataStructures)

	factory := &SectionFactory{}
	mondays := factory.CreateSections("CS101", 2, 30, "MONDAY", 9, 11)
	afterIntro := factory.CreateSections("CS201", 1, 25, "MONDAY", 11, 12)[0]
	wednesday := factory.CreateSections("CS201", 1, 20, "WEDNESDAY", 9, 11)[0]

	all := append([]*Section{}, mondays...)
	all = append(all, afterIntro, wednesday)
	for _, s := range all {
		fmt.Printf("%s %s %s %d-%d seats %d\n", s.SectionID, s.CourseID, s.DayOfWeek, s.StartHour, s.EndHour, s.Capacity)
	}

	first := mondays[0]
	fmt.Printf("SEC1 overlaps SEC2: %t\n", first.Overlaps(mondays[1]))
	fmt.Printf("SEC1 overlaps SEC3: %t\n", first.Overlaps(afterIntro))
	fmt.Printf("SEC1 overlaps SEC4: %t\n", first.Overlaps(wednesday))
}

```

EnrollmentEligibilityStrategy, PrerequisiteAndScheduleEligibilityStrategy, Student and Enrollment:

**java**

```java
public class Main {
    public static void main(String[] args) {
        EnrollmentEligibilityStrategy strategy = new PrerequisiteAndScheduleEligibilityStrategy();
        Course intro = new Course("CS101", "Intro to Programming", null);
        Course dataStructures = new Course("CS201", "Data Structures", "CS101");
        Section introMonday = new Section("SEC1", "CS101", "MONDAY", 9, 10, 30);
        Section dsMonday = new Section("SEC2", "CS201", "MONDAY", 9, 10, 30);
        Section dsWednesday = new Section("SEC3", "CS201", "WEDNESDAY", 9, 10, 30);

        Student alice = new Student("S1", "Alice");
        java.util.List<Section> current = new java.util.ArrayList<>();

        report(alice, introMonday, strategy.checkEligibility(alice, intro, introMonday, current));
        Enrollment enrollment = new Enrollment("ENR-1", alice.getStudentId(), introMonday.getSectionId());
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " starts as " + enrollment.getStatus());
        enrollment.setStatus("CONFIRMED");
        current.add(introMonday);
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " for " + enrollment.getStudentId()
                + " in " + enrollment.getSectionId() + " is " + enrollment.getStatus());

        report(alice, dsMonday, strategy.checkEligibility(alice, dataStructures, dsMonday, current));
        alice.markCompleted("CS101");
        System.out.println(alice.getName() + " completed " + alice.getCompletedCourses().size() + " course(s)");
        report(alice, dsMonday, strategy.checkEligibility(alice, dataStructures, dsMonday, current));
        report(alice, dsWednesday, strategy.checkEligibility(alice, dataStructures, dsWednesday, current));
    }

    static void report(Student student, Section section, String reason) {
        System.out.println(student.getName() + " -> " + section.getSectionId() + ": " + (reason == null ? "eligible" : reason));
    }
}

// Strategy interface: decides whether a student may enroll in a section.
interface EnrollmentEligibilityStrategy {
    // Returns null if eligible, or a rejection reason string if not.
    String checkEligibility(Student student, Course course, Section section, java.util.List<Section> currentSections);
}

// Checks prerequisite completion, then schedule conflicts against current sections.
class PrerequisiteAndScheduleEligibilityStrategy implements EnrollmentEligibilityStrategy {
    @Override
    public String checkEligibility(Student student, Course course, Section section, java.util.List<Section> currentSections) {
        String prereq = course.getPrerequisiteCourseId();               // this course's prerequisite, may be null
        if (prereq != null && !student.getCompletedCourses().contains(prereq)) {
            return "Prerequisite not completed: " + prereq;                // fails prerequisite check
        }
        for (Section existing : currentSections) {                        // check every currently-enrolled section
            if (existing.overlaps(section)) {                               // time slot overlaps
                return "Schedule conflict with section " + existing.getSectionId(); // fails schedule check
            }
        }
        return null; // eligible: no prerequisite issue, no schedule conflict
    }
}

// A student and the courses they have already completed.
class Student {
    private final String studentId;                                   // unique id
    private final String name;                                        // display name
    private final java.util.Set<String> completedCourses = new java.util.HashSet<>(); // finished course ids

    public Student(String studentId, String name) {
        this.studentId = studentId; // store id
        this.name = name;            // store name
    }

    public String getStudentId() { return studentId; }               // id getter
    public String getName() { return name; }                          // name getter
    public java.util.Set<String> getCompletedCourses() { return completedCourses; } // completed set getter
    public void markCompleted(String courseId) { completedCourses.add(courseId); }   // record a completed course
}

// A single enrollment, confirmed or waitlisted.
class Enrollment {
    private final String enrollmentId; // unique id
    private final String studentId;    // who enrolled
    private final String sectionId;    // which section
    private String status;             // CONFIRMED, WAITLISTED, DROPPED

    public Enrollment(String enrollmentId, String studentId, String sectionId) {
        this.enrollmentId = enrollmentId; // store id
        this.studentId = studentId;        // store student
        this.sectionId = sectionId;        // store section
        this.status = "PENDING";            // set properly right after construction
    }

    public String getEnrollmentId() { return enrollmentId; } // id getter
    public String getStudentId() { return studentId; }        // student getter
    public String getSectionId() { return sectionId; }        // section getter
    public String getStatus() { return status; }               // status getter
    public void setStatus(String status) { this.status = status; } // status setter
}

class Course {
    private final String courseId;
    private final String title;
    private final String prerequisiteCourseId;

    public Course(String courseId, String title, String prerequisiteCourseId) {
        this.courseId = courseId;
        this.title = title;
        this.prerequisiteCourseId = prerequisiteCourseId;
    }

    public String getCourseId() { return courseId; }
    public String getTitle() { return title; }
    public String getPrerequisiteCourseId() { return prerequisiteCourseId; }
}

class Section {
    private final String sectionId;
    private final String courseId;
    private final String dayOfWeek;
    private final int startHour;
    private final int endHour;
    private final int capacity;

    public Section(String sectionId, String courseId, String dayOfWeek, int startHour, int endHour, int capacity) {
        this.sectionId = sectionId;
        this.courseId = courseId;
        this.dayOfWeek = dayOfWeek;
        this.startHour = startHour;
        this.endHour = endHour;
        this.capacity = capacity;
    }

    public String getSectionId() { return sectionId; }
    public String getCourseId() { return courseId; }
    public String getDayOfWeek() { return dayOfWeek; }
    public int getStartHour() { return startHour; }
    public int getEndHour() { return endHour; }
    public int getCapacity() { return capacity; }

    public boolean overlaps(Section other) {
        if (!this.dayOfWeek.equals(other.dayOfWeek)) return false;
        return this.startHour < other.endHour && other.startHour < this.endHour;
    }
}

```

**python**

```python
# Strategy interface: decides whether a student may enroll in a section.
class EnrollmentEligibilityStrategy:
    def check_eligibility(self, student, course, section, current_sections):
        raise NotImplementedError  # returns None if eligible, else a rejection reason string

# Checks prerequisite completion, then schedule conflicts against current sections.
class PrerequisiteAndScheduleEligibilityStrategy(EnrollmentEligibilityStrategy):
    def check_eligibility(self, student, course, section, current_sections):
        prereq = course.prerequisite_course_id  # this course's prerequisite, may be None
        if prereq is not None and prereq not in student.completed_courses:
            return f"Prerequisite not completed: {prereq}"  # fails prerequisite check
        for existing in current_sections:          # check every currently-enrolled section
            if existing.overlaps(section):            # time slot overlaps
                return f"Schedule conflict with section {existing.section_id}"  # fails schedule check
        return None  # eligible: no prerequisite issue, no schedule conflict

# A student and the courses they have already completed.
class Student:
    def __init__(self, student_id, name):
        self.student_id = student_id       # unique id
        self.name = name                     # display name
        self.completed_courses = set()      # finished course ids

    def mark_completed(self, course_id):
        self.completed_courses.add(course_id)  # record a completed course

# A single enrollment, confirmed or waitlisted.
class Enrollment:
    def __init__(self, enrollment_id, student_id, section_id):
        self.enrollment_id = enrollment_id  # unique id
        self.student_id = student_id        # who enrolled
        self.section_id = section_id        # which section
        self.status = "PENDING"             # set properly right after construction


class Course:
    def __init__(self, course_id, title, prerequisite_course_id):
        self.course_id = course_id
        self.title = title
        self.prerequisite_course_id = prerequisite_course_id

class Section:
    def __init__(self, section_id, course_id, day_of_week, start_hour, end_hour, capacity):
        self.section_id = section_id
        self.course_id = course_id
        self.day_of_week = day_of_week
        self.start_hour = start_hour
        self.end_hour = end_hour
        self.capacity = capacity

    def overlaps(self, other):
        if self.day_of_week != other.day_of_week:
            return False
        return self.start_hour < other.end_hour and other.start_hour < self.end_hour


def report(student, section, reason):
    print(f"{student.name} -> {section.section_id}: {'eligible' if reason is None else reason}")


def main():
    strategy = PrerequisiteAndScheduleEligibilityStrategy()
    intro = Course("CS101", "Intro to Programming", None)
    data_structures = Course("CS201", "Data Structures", "CS101")
    intro_monday = Section("SEC1", "CS101", "MONDAY", 9, 10, 30)
    ds_monday = Section("SEC2", "CS201", "MONDAY", 9, 10, 30)
    ds_wednesday = Section("SEC3", "CS201", "WEDNESDAY", 9, 10, 30)

    alice = Student("S1", "Alice")
    current = []

    report(alice, intro_monday, strategy.check_eligibility(alice, intro, intro_monday, current))
    enrollment = Enrollment("ENR-1", alice.student_id, intro_monday.section_id)
    print(f"Enrollment {enrollment.enrollment_id} starts as {enrollment.status}")
    enrollment.status = "CONFIRMED"
    current.append(intro_monday)
    print(f"Enrollment {enrollment.enrollment_id} for {enrollment.student_id} in {enrollment.section_id} is {enrollment.status}")

    report(alice, ds_monday, strategy.check_eligibility(alice, data_structures, ds_monday, current))
    alice.mark_completed("CS101")
    print(f"{alice.name} completed {len(alice.completed_courses)} course(s)")
    report(alice, ds_monday, strategy.check_eligibility(alice, data_structures, ds_monday, current))
    report(alice, ds_wednesday, strategy.check_eligibility(alice, data_structures, ds_wednesday, current))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <set>
#include <vector>
using namespace std;

class Course {
public:
    string courseId;
    string title;
    string prerequisiteCourseId;

    Course() {}
    Course(string id, string t, string prereq) : courseId(id), title(t), prerequisiteCourseId(prereq) {}
};

class Section {
public:
    string sectionId;
    string courseId;
    string dayOfWeek;
    int startHour;
    int endHour;
    int capacity;

    Section() {}
    Section(string id, string course, string day, int start, int end, int cap)
        : sectionId(id), courseId(course), dayOfWeek(day), startHour(start), endHour(end), capacity(cap) {}

    bool overlaps(const Section& other) const {
        if (dayOfWeek != other.dayOfWeek) return false;
        return startHour < other.endHour && other.startHour < endHour;
    }
};

// A student and the courses they have already completed.
class Student {
public:
    string studentId;              // unique id
    string name;                    // display name
    set<string> completedCourses;  // finished course ids

    Student() {}
    Student(string id, string n) : studentId(id), name(n) {}
    // constructor stores id and name; completedCourses starts empty

    void markCompleted(string courseId) { completedCourses.insert(courseId); } // record a completed course
};

// A single enrollment, confirmed or waitlisted.
class Enrollment {
public:
    string enrollmentId; // unique id
    string studentId;      // who enrolled
    string sectionId;      // which section
    string status;          // CONFIRMED, WAITLISTED, DROPPED

    Enrollment() {}
    Enrollment(string id, string studId, string secId)
        : enrollmentId(id), studentId(studId), sectionId(secId), status("PENDING") {}
    // constructor stores all fields and starts as PENDING
};

// Strategy interface: decides whether a student may enroll in a section.
class EnrollmentEligibilityStrategy {
public:
    // Returns empty string if eligible, or a rejection reason string if not.
    virtual string checkEligibility(const Student& student, const Course& course,
                                     const Section& section, const vector<Section>& currentSections) = 0;
    virtual ~EnrollmentEligibilityStrategy() {}
};

// Checks prerequisite completion, then schedule conflicts against current sections.
class PrerequisiteAndScheduleEligibilityStrategy : public EnrollmentEligibilityStrategy {
public:
    string checkEligibility(const Student& student, const Course& course,
                             const Section& section, const vector<Section>& currentSections) override {
        string prereq = course.prerequisiteCourseId;              // this course's prerequisite, may be empty
        if (!prereq.empty() && student.completedCourses.find(prereq) == student.completedCourses.end()) {
            return "Prerequisite not completed: " + prereq;         // fails prerequisite check
        }
        for (auto& existing : currentSections) {                    // check every currently-enrolled section
            if (existing.overlaps(section)) {                         // time slot overlaps
                return "Schedule conflict with section " + existing.sectionId; // fails schedule check
            }
        }
        return ""; // eligible: no prerequisite issue, no schedule conflict
    }
};

void report(const Student& student, const Section& section, const string& reason) {
    cout << student.name << " -> " << section.sectionId << ": " << (reason.empty() ? "eligible" : reason) << endl;
}

int main() {
    PrerequisiteAndScheduleEligibilityStrategy prerequisiteAndSchedule;
    EnrollmentEligibilityStrategy& strategy = prerequisiteAndSchedule;
    Course intro("CS101", "Intro to Programming", "");
    Course dataStructures("CS201", "Data Structures", "CS101");
    Section introMonday("SEC1", "CS101", "MONDAY", 9, 10, 30);
    Section dsMonday("SEC2", "CS201", "MONDAY", 9, 10, 30);
    Section dsWednesday("SEC3", "CS201", "WEDNESDAY", 9, 10, 30);

    Student alice("S1", "Alice");
    vector<Section> current;

    report(alice, introMonday, strategy.checkEligibility(alice, intro, introMonday, current));
    Enrollment enrollment("ENR-1", alice.studentId, introMonday.sectionId);
    cout << "Enrollment " << enrollment.enrollmentId << " starts as " << enrollment.status << endl;
    enrollment.status = "CONFIRMED";
    current.push_back(introMonday);
    cout << "Enrollment " << enrollment.enrollmentId << " for " << enrollment.studentId
         << " in " << enrollment.sectionId << " is " << enrollment.status << endl;

    report(alice, dsMonday, strategy.checkEligibility(alice, dataStructures, dsMonday, current));
    alice.markCompleted("CS101");
    cout << alice.name << " completed " << alice.completedCourses.size() << " course(s)" << endl;
    report(alice, dsMonday, strategy.checkEligibility(alice, dataStructures, dsMonday, current));
    report(alice, dsWednesday, strategy.checkEligibility(alice, dataStructures, dsWednesday, current));
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        EnrollmentEligibilityStrategy strategy = new PrerequisiteAndScheduleEligibilityStrategy();
        Course intro = new Course("CS101", "Intro to Programming", null);
        Course dataStructures = new Course("CS201", "Data Structures", "CS101");
        Section introMonday = new Section("SEC1", "CS101", "MONDAY", 9, 10, 30);
        Section dsMonday = new Section("SEC2", "CS201", "MONDAY", 9, 10, 30);
        Section dsWednesday = new Section("SEC3", "CS201", "WEDNESDAY", 9, 10, 30);

        Student alice = new Student("S1", "Alice");
        List<Section> current = new List<Section>();

        Report(alice, introMonday, strategy.CheckEligibility(alice, intro, introMonday, current));
        Enrollment enrollment = new Enrollment("ENR-1", alice.StudentId, introMonday.SectionId);
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " starts as " + enrollment.Status);
        enrollment.Status = "CONFIRMED";
        current.Add(introMonday);
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " for " + enrollment.StudentId
            + " in " + enrollment.SectionId + " is " + enrollment.Status);

        Report(alice, dsMonday, strategy.CheckEligibility(alice, dataStructures, dsMonday, current));
        alice.MarkCompleted("CS101");
        Console.WriteLine(alice.Name + " completed " + alice.CompletedCourses.Count + " course(s)");
        Report(alice, dsMonday, strategy.CheckEligibility(alice, dataStructures, dsMonday, current));
        Report(alice, dsWednesday, strategy.CheckEligibility(alice, dataStructures, dsWednesday, current));
    }

    static void Report(Student student, Section section, string reason)
    {
        Console.WriteLine(student.Name + " -> " + section.SectionId + ": " + (reason == null ? "eligible" : reason));
    }
}

interface EnrollmentEligibilityStrategy
{
    string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections);
}

class PrerequisiteAndScheduleEligibilityStrategy : EnrollmentEligibilityStrategy
{
    public string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections)
    {
        string prereq = course.PrerequisiteCourseId;
        if (prereq != null && !student.CompletedCourses.Contains(prereq))
        {
            return "Prerequisite not completed: " + prereq;
        }
        foreach (Section existing in currentSections)
        {
            if (existing.Overlaps(section))
            {
                return "Schedule conflict with section " + existing.SectionId;
            }
        }
        return null;
    }
}

class Student
{
    private readonly HashSet<string> completedCourses = new HashSet<string>();

    public string StudentId { get; private set; }
    public string Name { get; private set; }
    public HashSet<string> CompletedCourses { get { return completedCourses; } }

    public Student(string studentId, string name)
    {
        StudentId = studentId;
        Name = name;
    }

    public void MarkCompleted(string courseId)
    {
        completedCourses.Add(courseId);
    }
}

class Enrollment
{
    public string EnrollmentId { get; private set; }
    public string StudentId { get; private set; }
    public string SectionId { get; private set; }
    public string Status { get; set; }

    public Enrollment(string enrollmentId, string studentId, string sectionId)
    {
        EnrollmentId = enrollmentId;
        StudentId = studentId;
        SectionId = sectionId;
        Status = "PENDING";
    }
}

class Course
{
    public string CourseId { get; private set; }
    public string Title { get; private set; }
    public string PrerequisiteCourseId { get; private set; }

    public Course(string courseId, string title, string prerequisiteCourseId)
    {
        CourseId = courseId;
        Title = title;
        PrerequisiteCourseId = prerequisiteCourseId;
    }
}

class Section
{
    public string SectionId { get; private set; }
    public string CourseId { get; private set; }
    public string DayOfWeek { get; private set; }
    public int StartHour { get; private set; }
    public int EndHour { get; private set; }
    public int Capacity { get; private set; }

    public Section(string sectionId, string courseId, string dayOfWeek, int startHour, int endHour, int capacity)
    {
        SectionId = sectionId;
        CourseId = courseId;
        DayOfWeek = dayOfWeek;
        StartHour = startHour;
        EndHour = endHour;
        Capacity = capacity;
    }

    public bool Overlaps(Section other)
    {
        if (DayOfWeek != other.DayOfWeek) return false;
        return StartHour < other.EndHour && other.StartHour < EndHour;
    }
}

```

**go**

```go
package main

import "fmt"

type EnrollmentEligibilityStrategy interface {
	CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string
}

type PrerequisiteAndScheduleEligibilityStrategy struct{}

func (PrerequisiteAndScheduleEligibilityStrategy) CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string {
	prereq := course.PrerequisiteCourseID
	if prereq != "" && !student.CompletedCourses[prereq] {
		return "Prerequisite not completed: " + prereq
	}
	for _, existing := range currentSections {
		if existing.Overlaps(section) {
			return "Schedule conflict with section " + existing.SectionID
		}
	}
	return ""
}

type Student struct {
	StudentID        string
	Name             string
	CompletedCourses map[string]bool
}

func NewStudent(studentID, name string) *Student {
	return &Student{StudentID: studentID, Name: name, CompletedCourses: map[string]bool{}}
}

func (s *Student) MarkCompleted(courseID string) {
	s.CompletedCourses[courseID] = true
}

type Enrollment struct {
	EnrollmentID string
	StudentID    string
	SectionID    string
	Status       string
}

func NewEnrollment(enrollmentID, studentID, sectionID string) *Enrollment {
	return &Enrollment{EnrollmentID: enrollmentID, StudentID: studentID, SectionID: sectionID, Status: "PENDING"}
}

type Course struct {
	CourseID             string
	Title                string
	PrerequisiteCourseID string
}

func NewCourse(courseID, title, prerequisiteCourseID string) *Course {
	return &Course{CourseID: courseID, Title: title, PrerequisiteCourseID: prerequisiteCourseID}
}

type Section struct {
	SectionID string
	CourseID  string
	DayOfWeek string
	StartHour int
	EndHour   int
	Capacity  int
}

func NewSection(sectionID, courseID, dayOfWeek string, startHour, endHour, capacity int) *Section {
	return &Section{SectionID: sectionID, CourseID: courseID, DayOfWeek: dayOfWeek, StartHour: startHour, EndHour: endHour, Capacity: capacity}
}

func (s *Section) Overlaps(other *Section) bool {
	if s.DayOfWeek != other.DayOfWeek {
		return false
	}
	return s.StartHour < other.EndHour && other.StartHour < s.EndHour
}

func report(student *Student, section *Section, reason string) {
	if reason == "" {
		reason = "eligible"
	}
	fmt.Println(student.Name + " -> " + section.SectionID + ": " + reason)
}

func main() {
	var strategy EnrollmentEligibilityStrategy = PrerequisiteAndScheduleEligibilityStrategy{}
	intro := NewCourse("CS101", "Intro to Programming", "")
	dataStructures := NewCourse("CS201", "Data Structures", "CS101")
	introMonday := NewSection("SEC1", "CS101", "MONDAY", 9, 10, 30)
	dsMonday := NewSection("SEC2", "CS201", "MONDAY", 9, 10, 30)
	dsWednesday := NewSection("SEC3", "CS201", "WEDNESDAY", 9, 10, 30)

	alice := NewStudent("S1", "Alice")
	current := []*Section{}

	report(alice, introMonday, strategy.CheckEligibility(alice, intro, introMonday, current))
	enrollment := NewEnrollment("ENR-1", alice.StudentID, introMonday.SectionID)
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " starts as " + enrollment.Status)
	enrollment.Status = "CONFIRMED"
	current = append(current, introMonday)
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " for " + enrollment.StudentID +
		" in " + enrollment.SectionID + " is " + enrollment.Status)

	report(alice, dsMonday, strategy.CheckEligibility(alice, dataStructures, dsMonday, current))
	alice.MarkCompleted("CS101")
	fmt.Printf("%s completed %d course(s)\n", alice.Name, len(alice.CompletedCourses))
	report(alice, dsMonday, strategy.CheckEligibility(alice, dataStructures, dsMonday, current))
	report(alice, dsWednesday, strategy.CheckEligibility(alice, dataStructures, dsWednesday, current))
}

```

EnrollmentObserver, ConsoleEnrollmentObserver and CourseRegistrationService:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        CourseRegistrationService service = new CourseRegistrationService(new PrerequisiteAndScheduleEligibilityStrategy());
        service.addObserver(new ConsoleEnrollmentObserver());

        service.addCourse(new Course("CS101", "Intro to Programming", null));
        service.addCourse(new Course("CS201", "Data Structures", "CS101"));

        SectionFactory factory = new SectionFactory();
        Section intro = factory.createSections("CS101", 1, 1, "TUESDAY", 10, 12).get(0);
        Section dataStructures = factory.createSections("CS201", 1, 2, "THURSDAY", 14, 16).get(0);
        service.addSection(intro);
        service.addSection(dataStructures);

        service.addStudent(new Student("Alice", "Alice"));
        service.addStudent(new Student("Bob", "Bob"));
        service.addStudent(new Student("Carol", "Carol"));

        Enrollment alice = service.enroll("Alice", intro.getSectionId());
        Enrollment bob = service.enroll("Bob", intro.getSectionId());
        Enrollment carol = service.enroll("Carol", intro.getSectionId());

        try {
            service.enroll("Carol", dataStructures.getSectionId());
        } catch (EnrollmentNotEligibleException ex) {
            System.out.println("Caught expected: " + ex.getMessage());
        }

        service.dropEnrollment(carol.getEnrollmentId());
        service.dropEnrollment(alice.getEnrollmentId());

        try {
            service.dropEnrollment(alice.getEnrollmentId());
        } catch (InvalidEnrollmentException ex) {
            System.out.println("Caught expected: " + ex.getMessage());
        }
    }
}

// Observer interface: reacts to enrollment lifecycle events.
interface EnrollmentObserver {
    void onEnrollmentConfirmed(Enrollment enrollment);          // seat assigned
    void onEnrollmentRejected(String studentId, String reason);  // ineligible
    void onWaitlisted(Enrollment enrollment);                    // no seat, joined waitlist
    void onWaitlistPromoted(Enrollment enrollment);              // waitlisted enrollment got a seat
    void onEnrollmentDropped(Enrollment enrollment);             // enrollment dropped
}

// Simple observer that prints events to the console.
class ConsoleEnrollmentObserver implements EnrollmentObserver {
    @Override
    public void onEnrollmentConfirmed(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " confirmed for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onEnrollmentRejected(String studentId, String reason) {
        System.out.println("Enrollment rejected for " + studentId + ": " + reason);
    }

    @Override
    public void onWaitlisted(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " waitlisted for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onWaitlistPromoted(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " promoted for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onEnrollmentDropped(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " dropped for " + enrollment.getStudentId());
    }
}

// Custom exceptions for the realistic failure modes.
class EnrollmentNotEligibleException extends RuntimeException {
    public EnrollmentNotEligibleException(String msg) { super(msg); }
}
class SectionFullException extends RuntimeException {
    public SectionFullException(String msg) { super(msg); }
}
class InvalidEnrollmentException extends RuntimeException {
    public InvalidEnrollmentException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class CourseRegistrationService {
    private final java.util.Map<String, Course> courses = new java.util.HashMap<>();       // courseId -> Course
    private final java.util.Map<String, Section> sections = new java.util.HashMap<>();      // sectionId -> Section
    private final java.util.Map<String, Student> students = new java.util.HashMap<>();      // studentId -> Student
    private final java.util.Map<String, Enrollment> enrollments = new java.util.HashMap<>(); // enrollmentId -> Enrollment
    private final java.util.Map<String, java.util.List<Enrollment>> waitlists = new java.util.HashMap<>(); // sectionId -> FIFO queue
    private final EnrollmentEligibilityStrategy eligibilityStrategy; // pluggable eligibility rules
    private final java.util.List<EnrollmentObserver> observers = new java.util.ArrayList<>(); // listeners
    private int enrollmentCounter = 0; // simple id generator

    public CourseRegistrationService(EnrollmentEligibilityStrategy eligibilityStrategy) {
        this.eligibilityStrategy = eligibilityStrategy; // store chosen strategy
    }

    public void addCourse(Course course) { courses.put(course.getCourseId(), course); }         // register a course
    public void addSection(Section section) {
        sections.put(section.getSectionId(), section);                                            // register a section
        waitlists.put(section.getSectionId(), new java.util.ArrayList<>());                         // init its waitlist queue
    }
    public void addStudent(Student student) { students.put(student.getStudentId(), student); }   // register a student
    public void addObserver(EnrollmentObserver observer) { observers.add(observer); }              // register a listener
    public void markCourseCompleted(String studentId, String courseId) { students.get(studentId).markCompleted(courseId); } // record completion

    private java.util.List<Section> currentSectionsFor(String studentId) {
        java.util.List<Section> result = new java.util.ArrayList<>(); // sections this student is confirmed in
        for (Enrollment e : enrollments.values()) {                    // scan all enrollments
            if (e.getStudentId().equals(studentId) && "CONFIRMED".equals(e.getStatus())) {
                result.add(sections.get(e.getSectionId()));               // include this confirmed section
            }
        }
        return result; // hand back the student's current sections
    }

    private int confirmedCount(String sectionId) {
        int count = 0;                                                  // running total
        for (Enrollment e : enrollments.values()) {                      // scan all enrollments
            if (e.getSectionId().equals(sectionId) && "CONFIRMED".equals(e.getStatus())) count++; // count confirmed ones
        }
        return count; // total seats currently taken
    }

    // Enrolls a student in a section if eligible, assigning a seat or waitlisting.
    public synchronized Enrollment enroll(String studentId, String sectionId) {
        Student student = students.get(studentId);         // look up student
        Section section = sections.get(sectionId);          // look up section
        Course course = courses.get(section.getCourseId()); // look up course
        java.util.List<Section> currentSections = currentSectionsFor(studentId); // student's existing sections
        String reason = eligibilityStrategy.checkEligibility(student, course, section, currentSections); // eligibility check
        enrollmentCounter++;                                  // bump id counter
        String enrollmentId = "ENR-" + enrollmentCounter;      // build id
        if (reason != null) {                                  // not eligible
            for (EnrollmentObserver obs : observers) obs.onEnrollmentRejected(studentId, reason); // notify
            throw new EnrollmentNotEligibleException(reason);
        }
        Enrollment enrollment = new Enrollment(enrollmentId, studentId, sectionId); // build enrollment
        if (confirmedCount(sectionId) < section.getCapacity()) { // a seat is free
            enrollment.setStatus("CONFIRMED");                     // confirmed
            enrollments.put(enrollmentId, enrollment);              // store it
            for (EnrollmentObserver obs : observers) obs.onEnrollmentConfirmed(enrollment); // notify
            return enrollment; // hand back to caller
        }
        enrollment.setStatus("WAITLISTED");                       // waitlisted
        enrollments.put(enrollmentId, enrollment);                 // store it
        waitlists.get(sectionId).add(enrollment);                   // enqueue FIFO
        for (EnrollmentObserver obs : observers) obs.onWaitlisted(enrollment); // notify
        return enrollment; // hand back to caller
    }

    // Drops an enrollment; if it held a seat, promotes the next waitlisted student into it.
    public synchronized void dropEnrollment(String enrollmentId) {
        Enrollment enrollment = enrollments.get(enrollmentId); // look up enrollment
        if (enrollment == null || "DROPPED".equals(enrollment.getStatus())) {
            throw new InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
        }
        String sectionId = enrollment.getSectionId();            // section this enrollment held
        if ("WAITLISTED".equals(enrollment.getStatus())) {          // simple case: just dequeue
            waitlists.get(sectionId).remove(enrollment);              // remove from queue
            enrollment.setStatus("DROPPED");                            // mark dropped
            for (EnrollmentObserver obs : observers) obs.onEnrollmentDropped(enrollment); // notify
            return;
        }
        enrollment.setStatus("DROPPED");                            // mark dropped (frees a seat implicitly via confirmedCount)
        for (EnrollmentObserver obs : observers) obs.onEnrollmentDropped(enrollment); // notify
        java.util.List<Enrollment> queue = waitlists.get(sectionId); // this section's waitlist
        if (!queue.isEmpty()) {                                       // someone is waiting
            Enrollment promoted = queue.remove(0);                       // longest-waiting entry
            promoted.setStatus("CONFIRMED");                              // confirmed into the freed seat
            for (EnrollmentObserver obs : observers) obs.onWaitlistPromoted(promoted); // notify
        }
    }
}

class Course {
    private final String courseId;
    private final String title;
    private final String prerequisiteCourseId;

    public Course(String courseId, String title, String prerequisiteCourseId) {
        this.courseId = courseId;
        this.title = title;
        this.prerequisiteCourseId = prerequisiteCourseId;
    }

    public String getCourseId() { return courseId; }
    public String getTitle() { return title; }
    public String getPrerequisiteCourseId() { return prerequisiteCourseId; }
}

class Section {
    private final String sectionId;
    private final String courseId;
    private final String dayOfWeek;
    private final int startHour;
    private final int endHour;
    private final int capacity;

    public Section(String sectionId, String courseId, String dayOfWeek, int startHour, int endHour, int capacity) {
        this.sectionId = sectionId;
        this.courseId = courseId;
        this.dayOfWeek = dayOfWeek;
        this.startHour = startHour;
        this.endHour = endHour;
        this.capacity = capacity;
    }

    public String getSectionId() { return sectionId; }
    public String getCourseId() { return courseId; }
    public String getDayOfWeek() { return dayOfWeek; }
    public int getStartHour() { return startHour; }
    public int getEndHour() { return endHour; }
    public int getCapacity() { return capacity; }

    public boolean overlaps(Section other) {
        if (!this.dayOfWeek.equals(other.dayOfWeek)) return false;
        return this.startHour < other.endHour && other.startHour < this.endHour;
    }
}

class SectionFactory {
    private int counter = 0;

    public List<Section> createSections(String courseId, int count, int capacity,
                                         String dayOfWeek, int startHour, int endHour) {
        List<Section> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            counter++;
            created.add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
}

interface EnrollmentEligibilityStrategy {
    String checkEligibility(Student student, Course course, Section section, List<Section> currentSections);
}

class PrerequisiteAndScheduleEligibilityStrategy implements EnrollmentEligibilityStrategy {
    @Override
    public String checkEligibility(Student student, Course course, Section section, List<Section> currentSections) {
        String prereq = course.getPrerequisiteCourseId();
        if (prereq != null && !student.getCompletedCourses().contains(prereq)) {
            return "Prerequisite not completed: " + prereq;
        }
        for (Section existing : currentSections) {
            if (existing.overlaps(section)) {
                return "Schedule conflict with section " + existing.getSectionId();
            }
        }
        return null;
    }
}

class Student {
    private final String studentId;
    private final String name;
    private final Set<String> completedCourses = new HashSet<>();

    public Student(String studentId, String name) {
        this.studentId = studentId;
        this.name = name;
    }

    public String getStudentId() { return studentId; }
    public String getName() { return name; }
    public Set<String> getCompletedCourses() { return completedCourses; }
    public void markCompleted(String courseId) { completedCourses.add(courseId); }
}

class Enrollment {
    private final String enrollmentId;
    private final String studentId;
    private final String sectionId;
    private String status;

    public Enrollment(String enrollmentId, String studentId, String sectionId) {
        this.enrollmentId = enrollmentId;
        this.studentId = studentId;
        this.sectionId = sectionId;
        this.status = "PENDING";
    }

    public String getEnrollmentId() { return enrollmentId; }
    public String getStudentId() { return studentId; }
    public String getSectionId() { return sectionId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

```

**python**

```python
# Observer interface: reacts to enrollment lifecycle events.
class EnrollmentObserver:
    def on_enrollment_confirmed(self, enrollment): raise NotImplementedError
    def on_enrollment_rejected(self, student_id, reason): raise NotImplementedError
    def on_waitlisted(self, enrollment): raise NotImplementedError
    def on_waitlist_promoted(self, enrollment): raise NotImplementedError
    def on_enrollment_dropped(self, enrollment): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleEnrollmentObserver(EnrollmentObserver):
    def on_enrollment_confirmed(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} confirmed for {enrollment.student_id} in {enrollment.section_id}")

    def on_enrollment_rejected(self, student_id, reason):
        print(f"Enrollment rejected for {student_id}: {reason}")

    def on_waitlisted(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} waitlisted for {enrollment.student_id} in {enrollment.section_id}")

    def on_waitlist_promoted(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} promoted for {enrollment.student_id} in {enrollment.section_id}")

    def on_enrollment_dropped(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} dropped for {enrollment.student_id}")

# Custom exceptions for the realistic failure modes.
class EnrollmentNotEligibleException(Exception): pass
class SectionFullException(Exception): pass
class InvalidEnrollmentException(Exception): pass

# The core orchestrator tying every piece together.
class CourseRegistrationService:
    def __init__(self, eligibility_strategy):
        self.courses = {}          # courseId -> Course
        self.sections = {}         # sectionId -> Section
        self.students = {}         # studentId -> Student
        self.enrollments = {}      # enrollmentId -> Enrollment
        self.waitlists = {}        # sectionId -> FIFO queue
        self.eligibility_strategy = eligibility_strategy  # pluggable eligibility rules
        self.observers = []         # listeners
        self.enrollment_counter = 0 # simple id generator

    def add_course(self, course):
        self.courses[course.course_id] = course  # register a course

    def add_section(self, section):
        self.sections[section.section_id] = section  # register a section
        self.waitlists[section.section_id] = []        # init its waitlist queue

    def add_student(self, student):
        self.students[student.student_id] = student  # register a student

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def mark_course_completed(self, student_id, course_id):
        self.students[student_id].mark_completed(course_id)  # record completion

    def _current_sections_for(self, student_id):
        result = []                                              # sections this student is confirmed in
        for e in self.enrollments.values():                       # scan all enrollments
            if e.student_id == student_id and e.status == "CONFIRMED":
                result.append(self.sections[e.section_id])            # include this confirmed section
        return result  # hand back the student's current sections

    def _confirmed_count(self, section_id):
        count = 0                                                  # running total
        for e in self.enrollments.values():                         # scan all enrollments
            if e.section_id == section_id and e.status == "CONFIRMED":
                count += 1                                             # count confirmed ones
        return count  # total seats currently taken

    def enroll(self, student_id, section_id):
        student = self.students[student_id]              # look up student
        section = self.sections[section_id]                # look up section
        course = self.courses[section.course_id]           # look up course
        current_sections = self._current_sections_for(student_id)  # student's existing sections
        reason = self.eligibility_strategy.check_eligibility(student, course, section, current_sections)  # eligibility check
        self.enrollment_counter += 1                         # bump id counter
        enrollment_id = f"ENR-{self.enrollment_counter}"      # build id
        if reason is not None:                                 # not eligible
            for obs in self.observers:
                obs.on_enrollment_rejected(student_id, reason)  # notify
            raise EnrollmentNotEligibleException(reason)
        enrollment = Enrollment(enrollment_id, student_id, section_id)  # build enrollment
        if self._confirmed_count(section_id) < section.capacity:  # a seat is free
            enrollment.status = "CONFIRMED"                          # confirmed
            self.enrollments[enrollment_id] = enrollment               # store it
            for obs in self.observers:
                obs.on_enrollment_confirmed(enrollment)  # notify
            return enrollment  # hand back to caller
        enrollment.status = "WAITLISTED"                          # waitlisted
        self.enrollments[enrollment_id] = enrollment                # store it
        self.waitlists[section_id].append(enrollment)                # enqueue FIFO
        for obs in self.observers:
            obs.on_waitlisted(enrollment)  # notify
        return enrollment  # hand back to caller

    def drop_enrollment(self, enrollment_id):
        enrollment = self.enrollments.get(enrollment_id)  # look up enrollment
        if enrollment is None or enrollment.status == "DROPPED":
            raise InvalidEnrollmentException(f"Unknown or already-dropped enrollment: {enrollment_id}")
        section_id = enrollment.section_id  # section this enrollment held
        if enrollment.status == "WAITLISTED":  # simple case: just dequeue
            self.waitlists[section_id].remove(enrollment)  # remove from queue
            enrollment.status = "DROPPED"                     # mark dropped
            for obs in self.observers:
                obs.on_enrollment_dropped(enrollment)  # notify
            return
        enrollment.status = "DROPPED"  # mark dropped (frees a seat implicitly via confirmed_count)
        for obs in self.observers:
            obs.on_enrollment_dropped(enrollment)  # notify
        queue = self.waitlists[section_id]  # this section's waitlist
        if queue:                              # someone is waiting
            promoted = queue.pop(0)              # longest-waiting entry
            promoted.status = "CONFIRMED"          # confirmed into the freed seat
            for obs in self.observers:
                obs.on_waitlist_promoted(promoted)  # notify


class Course:
    def __init__(self, course_id, title, prerequisite_course_id):
        self.course_id = course_id
        self.title = title
        self.prerequisite_course_id = prerequisite_course_id

class Section:
    def __init__(self, section_id, course_id, day_of_week, start_hour, end_hour, capacity):
        self.section_id = section_id
        self.course_id = course_id
        self.day_of_week = day_of_week
        self.start_hour = start_hour
        self.end_hour = end_hour
        self.capacity = capacity

    def overlaps(self, other):
        if self.day_of_week != other.day_of_week:
            return False
        return self.start_hour < other.end_hour and other.start_hour < self.end_hour

class SectionFactory:
    def __init__(self):
        self.counter = 0

    def create_sections(self, course_id, count, capacity, day_of_week, start_hour, end_hour):
        created = []
        for _ in range(count):
            self.counter += 1
            created.append(Section(f"SEC{self.counter}", course_id, day_of_week, start_hour, end_hour, capacity))
        return created

class EnrollmentEligibilityStrategy:
    def check_eligibility(self, student, course, section, current_sections):
        raise NotImplementedError

class PrerequisiteAndScheduleEligibilityStrategy(EnrollmentEligibilityStrategy):
    def check_eligibility(self, student, course, section, current_sections):
        prereq = course.prerequisite_course_id
        if prereq is not None and prereq not in student.completed_courses:
            return f"Prerequisite not completed: {prereq}"
        for existing in current_sections:
            if existing.overlaps(section):
                return f"Schedule conflict with section {existing.section_id}"
        return None

class Student:
    def __init__(self, student_id, name):
        self.student_id = student_id
        self.name = name
        self.completed_courses = set()

    def mark_completed(self, course_id):
        self.completed_courses.add(course_id)

class Enrollment:
    def __init__(self, enrollment_id, student_id, section_id):
        self.enrollment_id = enrollment_id
        self.student_id = student_id
        self.section_id = section_id
        self.status = "PENDING"


def main():
    service = CourseRegistrationService(PrerequisiteAndScheduleEligibilityStrategy())
    service.add_observer(ConsoleEnrollmentObserver())

    service.add_course(Course("CS101", "Intro to Programming", None))
    service.add_course(Course("CS201", "Data Structures", "CS101"))

    factory = SectionFactory()
    intro = factory.create_sections("CS101", 1, 1, "TUESDAY", 10, 12)[0]
    data_structures = factory.create_sections("CS201", 1, 2, "THURSDAY", 14, 16)[0]
    service.add_section(intro)
    service.add_section(data_structures)

    service.add_student(Student("Alice", "Alice"))
    service.add_student(Student("Bob", "Bob"))
    service.add_student(Student("Carol", "Carol"))

    alice = service.enroll("Alice", intro.section_id)
    bob = service.enroll("Bob", intro.section_id)
    carol = service.enroll("Carol", intro.section_id)

    try:
        service.enroll("Carol", data_structures.section_id)
    except EnrollmentNotEligibleException as ex:
        print(f"Caught expected: {ex}")

    service.drop_enrollment(carol.enrollment_id)
    service.drop_enrollment(alice.enrollment_id)

    try:
        service.drop_enrollment(alice.enrollment_id)
    except InvalidEnrollmentException as ex:
        print(f"Caught expected: {ex}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <set>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <iostream>
using namespace std;

class Course {
public:
    string courseId;
    string title;
    string prerequisiteCourseId;

    Course() {}
    Course(string id, string t, string prereq) : courseId(id), title(t), prerequisiteCourseId(prereq) {}
};

class Section {
public:
    string sectionId;
    string courseId;
    string dayOfWeek;
    int startHour;
    int endHour;
    int capacity;

    Section() {}
    Section(string id, string course, string day, int start, int end, int cap)
        : sectionId(id), courseId(course), dayOfWeek(day), startHour(start), endHour(end), capacity(cap) {}

    bool overlaps(const Section& other) const {
        if (dayOfWeek != other.dayOfWeek) return false;
        return startHour < other.endHour && other.startHour < endHour;
    }
};

class SectionFactory {
    int counter = 0;

public:
    vector<Section> createSections(string courseId, int count, int capacity,
                                    string dayOfWeek, int startHour, int endHour) {
        vector<Section> created;
        for (int i = 0; i < count; i++) {
            counter++;
            created.push_back(Section("SEC" + to_string(counter), courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
};

class Student {
public:
    string studentId;
    string name;
    set<string> completedCourses;

    Student() {}
    Student(string id, string n) : studentId(id), name(n) {}

    void markCompleted(string courseId) { completedCourses.insert(courseId); }
};

class Enrollment {
public:
    string enrollmentId;
    string studentId;
    string sectionId;
    string status;

    Enrollment() {}
    Enrollment(string id, string studId, string secId)
        : enrollmentId(id), studentId(studId), sectionId(secId), status("PENDING") {}
};

class EnrollmentEligibilityStrategy {
public:
    virtual string checkEligibility(const Student& student, const Course& course,
                                     const Section& section, const vector<Section>& currentSections) = 0;
    virtual ~EnrollmentEligibilityStrategy() {}
};

class PrerequisiteAndScheduleEligibilityStrategy : public EnrollmentEligibilityStrategy {
public:
    string checkEligibility(const Student& student, const Course& course,
                             const Section& section, const vector<Section>& currentSections) override {
        string prereq = course.prerequisiteCourseId;
        if (!prereq.empty() && student.completedCourses.find(prereq) == student.completedCourses.end()) {
            return "Prerequisite not completed: " + prereq;
        }
        for (auto& existing : currentSections) {
            if (existing.overlaps(section)) {
                return "Schedule conflict with section " + existing.sectionId;
            }
        }
        return "";
    }
};

// Observer interface: reacts to enrollment lifecycle events.
class EnrollmentObserver {
public:
    virtual void onEnrollmentConfirmed(const Enrollment& enrollment) = 0;
    virtual void onEnrollmentRejected(const string& studentId, const string& reason) = 0;
    virtual void onWaitlisted(const Enrollment& enrollment) = 0;
    virtual void onWaitlistPromoted(const Enrollment& enrollment) = 0;
    virtual void onEnrollmentDropped(const Enrollment& enrollment) = 0;
    virtual ~EnrollmentObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleEnrollmentObserver : public EnrollmentObserver {
public:
    void onEnrollmentConfirmed(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " confirmed for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onEnrollmentRejected(const string& studentId, const string& reason) override {
        cout << "Enrollment rejected for " << studentId << ": " << reason << endl;
    }
    void onWaitlisted(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " waitlisted for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onWaitlistPromoted(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " promoted for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onEnrollmentDropped(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " dropped for " << enrollment.studentId << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class EnrollmentNotEligibleException : public runtime_error {
public: EnrollmentNotEligibleException(const string& msg) : runtime_error(msg) {}
};
class SectionFullException : public runtime_error {
public: SectionFullException(const string& msg) : runtime_error(msg) {}
};
class InvalidEnrollmentException : public runtime_error {
public: InvalidEnrollmentException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class CourseRegistrationService {
    map<string, Course> courses;                     // courseId -> Course
    map<string, Section> sections;                   // sectionId -> Section
    map<string, Student> students;                   // studentId -> Student
    map<string, Enrollment> enrollments;             // enrollmentId -> Enrollment
    map<string, vector<string>> waitlists;           // sectionId -> FIFO queue of enrollmentIds
    shared_ptr<EnrollmentEligibilityStrategy> eligibilityStrategy; // pluggable eligibility rules
    vector<shared_ptr<EnrollmentObserver>> observers; // listeners
    int enrollmentCounter = 0;                         // simple id generator

    vector<Section> currentSectionsFor(string studentId) {
        vector<Section> result;                          // sections this student is confirmed in
        for (auto& entry : enrollments) {                  // scan all enrollments
            if (entry.second.studentId == studentId && entry.second.status == "CONFIRMED") {
                result.push_back(sections.at(entry.second.sectionId)); // include this confirmed section
            }
        }
        return result; // hand back the student's current sections
    }

    int confirmedCount(string sectionId) {
        int count = 0;                                    // running total
        for (auto& entry : enrollments) {                    // scan all enrollments
            if (entry.second.sectionId == sectionId && entry.second.status == "CONFIRMED") count++; // count confirmed ones
        }
        return count; // total seats currently taken
    }

public:
    CourseRegistrationService(shared_ptr<EnrollmentEligibilityStrategy> strategy) : eligibilityStrategy(strategy) {}

    void addCourse(Course course) { courses.insert({course.courseId, course}); }           // register a course
    void addSection(Section section) {
        sections.insert({section.sectionId, section});                                       // register a section
        waitlists[section.sectionId] = {};                                                     // init its waitlist queue
    }
    void addStudent(Student student) { students.insert({student.studentId, student}); }    // register a student
    void addObserver(shared_ptr<EnrollmentObserver> observer) { observers.push_back(observer); } // register a listener
    void markCourseCompleted(string studentId, string courseId) { students.at(studentId).markCompleted(courseId); } // record completion

    Enrollment enroll(string studentId, string sectionId) {
        Student& student = students.at(studentId);           // look up student
        Section& section = sections.at(sectionId);             // look up section
        Course& course = courses.at(section.courseId);          // look up course
        vector<Section> current = currentSectionsFor(studentId); // student's existing sections
        string reason = eligibilityStrategy->checkEligibility(student, course, section, current); // eligibility check
        enrollmentCounter++;                                      // bump id counter
        string enrollmentId = "ENR-" + to_string(enrollmentCounter); // build id
        if (!reason.empty()) {                                     // not eligible
            for (auto& obs : observers) obs->onEnrollmentRejected(studentId, reason); // notify
            throw EnrollmentNotEligibleException(reason);
        }
        Enrollment enrollment(enrollmentId, studentId, sectionId);  // build enrollment
        if (confirmedCount(sectionId) < section.capacity) {          // a seat is free
            enrollment.status = "CONFIRMED";                           // confirmed
            enrollments.insert({enrollmentId, enrollment});              // store it
            for (auto& obs : observers) obs->onEnrollmentConfirmed(enrollment); // notify
            return enrollment; // hand back to caller
        }
        enrollment.status = "WAITLISTED";                            // waitlisted
        enrollments.insert({enrollmentId, enrollment});                // store it
        waitlists[sectionId].push_back(enrollmentId);                   // enqueue FIFO
        for (auto& obs : observers) obs->onWaitlisted(enrollment); // notify
        return enrollment; // hand back to caller
    }

    void dropEnrollment(string enrollmentId) {
        auto it = enrollments.find(enrollmentId); // look up enrollment
        if (it == enrollments.end() || it->second.status == "DROPPED") {
            throw InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
        }
        Enrollment& enrollment = it->second;
        string sectionId = enrollment.sectionId; // section this enrollment held
        if (enrollment.status == "WAITLISTED") {   // simple case: just dequeue
            auto& queue = waitlists[sectionId];
            queue.erase(remove(queue.begin(), queue.end(), enrollmentId), queue.end()); // remove from queue
            enrollment.status = "DROPPED";                                                // mark dropped
            for (auto& obs : observers) obs->onEnrollmentDropped(enrollment); // notify
            return;
        }
        enrollment.status = "DROPPED"; // mark dropped (frees a seat implicitly via confirmedCount)
        for (auto& obs : observers) obs->onEnrollmentDropped(enrollment); // notify
        auto& queue = waitlists[sectionId]; // this section's waitlist
        if (!queue.empty()) {                  // someone is waiting
            string promotedId = queue.front();   // longest-waiting entry
            queue.erase(queue.begin());            // dequeue it
            Enrollment& promoted = enrollments.at(promotedId);
            promoted.status = "CONFIRMED";           // confirmed into the freed seat
            for (auto& obs : observers) obs->onWaitlistPromoted(promoted); // notify
        }
    }
};

int main() {
    CourseRegistrationService service(make_shared<PrerequisiteAndScheduleEligibilityStrategy>());
    service.addObserver(make_shared<ConsoleEnrollmentObserver>());

    service.addCourse(Course("CS101", "Intro to Programming", ""));
    service.addCourse(Course("CS201", "Data Structures", "CS101"));

    SectionFactory factory;
    Section intro = factory.createSections("CS101", 1, 1, "TUESDAY", 10, 12)[0];
    Section dataStructures = factory.createSections("CS201", 1, 2, "THURSDAY", 14, 16)[0];
    service.addSection(intro);
    service.addSection(dataStructures);

    service.addStudent(Student("Alice", "Alice"));
    service.addStudent(Student("Bob", "Bob"));
    service.addStudent(Student("Carol", "Carol"));

    Enrollment alice = service.enroll("Alice", intro.sectionId);
    Enrollment bob = service.enroll("Bob", intro.sectionId);
    Enrollment carol = service.enroll("Carol", intro.sectionId);

    try {
        service.enroll("Carol", dataStructures.sectionId);
    } catch (EnrollmentNotEligibleException& ex) {
        cout << "Caught expected: " << ex.what() << endl;
    }

    service.dropEnrollment(carol.enrollmentId);
    service.dropEnrollment(alice.enrollmentId);

    try {
        service.dropEnrollment(alice.enrollmentId);
    } catch (InvalidEnrollmentException& ex) {
        cout << "Caught expected: " << ex.what() << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        CourseRegistrationService service = new CourseRegistrationService(new PrerequisiteAndScheduleEligibilityStrategy());
        service.AddObserver(new ConsoleEnrollmentObserver());

        service.AddCourse(new Course("CS101", "Intro to Programming", null));
        service.AddCourse(new Course("CS201", "Data Structures", "CS101"));

        SectionFactory factory = new SectionFactory();
        Section intro = factory.CreateSections("CS101", 1, 1, "TUESDAY", 10, 12)[0];
        Section dataStructures = factory.CreateSections("CS201", 1, 2, "THURSDAY", 14, 16)[0];
        service.AddSection(intro);
        service.AddSection(dataStructures);

        service.AddStudent(new Student("Alice", "Alice"));
        service.AddStudent(new Student("Bob", "Bob"));
        service.AddStudent(new Student("Carol", "Carol"));

        Enrollment alice = service.Enroll("Alice", intro.SectionId);
        Enrollment bob = service.Enroll("Bob", intro.SectionId);
        Enrollment carol = service.Enroll("Carol", intro.SectionId);

        try
        {
            service.Enroll("Carol", dataStructures.SectionId);
        }
        catch (EnrollmentNotEligibleException ex)
        {
            Console.WriteLine("Caught expected: " + ex.Message);
        }

        service.DropEnrollment(carol.EnrollmentId);
        service.DropEnrollment(alice.EnrollmentId);

        try
        {
            service.DropEnrollment(alice.EnrollmentId);
        }
        catch (InvalidEnrollmentException ex)
        {
            Console.WriteLine("Caught expected: " + ex.Message);
        }
    }
}

interface EnrollmentObserver
{
    void OnEnrollmentConfirmed(Enrollment enrollment);
    void OnEnrollmentRejected(string studentId, string reason);
    void OnWaitlisted(Enrollment enrollment);
    void OnWaitlistPromoted(Enrollment enrollment);
    void OnEnrollmentDropped(Enrollment enrollment);
}

class ConsoleEnrollmentObserver : EnrollmentObserver
{
    public void OnEnrollmentConfirmed(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " confirmed for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnEnrollmentRejected(string studentId, string reason)
    {
        Console.WriteLine("Enrollment rejected for " + studentId + ": " + reason);
    }

    public void OnWaitlisted(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " waitlisted for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnWaitlistPromoted(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " promoted for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnEnrollmentDropped(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " dropped for " + enrollment.StudentId);
    }
}

class EnrollmentNotEligibleException : Exception
{
    public EnrollmentNotEligibleException(string msg) : base(msg) { }
}

class SectionFullException : Exception
{
    public SectionFullException(string msg) : base(msg) { }
}

class InvalidEnrollmentException : Exception
{
    public InvalidEnrollmentException(string msg) : base(msg) { }
}

class CourseRegistrationService
{
    private readonly Dictionary<string, Course> courses = new Dictionary<string, Course>();
    private readonly Dictionary<string, Section> sections = new Dictionary<string, Section>();
    private readonly Dictionary<string, Student> students = new Dictionary<string, Student>();
    private readonly Dictionary<string, Enrollment> enrollments = new Dictionary<string, Enrollment>();
    private readonly Dictionary<string, List<Enrollment>> waitlists = new Dictionary<string, List<Enrollment>>();
    private readonly EnrollmentEligibilityStrategy eligibilityStrategy;
    private readonly List<EnrollmentObserver> observers = new List<EnrollmentObserver>();
    private readonly object sync = new object();
    private int enrollmentCounter = 0;

    public CourseRegistrationService(EnrollmentEligibilityStrategy eligibilityStrategy)
    {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void AddCourse(Course course) { courses[course.CourseId] = course; }

    public void AddSection(Section section)
    {
        sections[section.SectionId] = section;
        waitlists[section.SectionId] = new List<Enrollment>();
    }

    public void AddStudent(Student student) { students[student.StudentId] = student; }
    public void AddObserver(EnrollmentObserver observer) { observers.Add(observer); }
    public void MarkCourseCompleted(string studentId, string courseId) { students[studentId].MarkCompleted(courseId); }

    private List<Section> CurrentSectionsFor(string studentId)
    {
        List<Section> result = new List<Section>();
        foreach (Enrollment e in enrollments.Values)
        {
            if (e.StudentId == studentId && e.Status == "CONFIRMED")
            {
                result.Add(sections[e.SectionId]);
            }
        }
        return result;
    }

    private int ConfirmedCount(string sectionId)
    {
        int count = 0;
        foreach (Enrollment e in enrollments.Values)
        {
            if (e.SectionId == sectionId && e.Status == "CONFIRMED") count++;
        }
        return count;
    }

    public Enrollment Enroll(string studentId, string sectionId)
    {
        lock (sync)
        {
            Student student = students[studentId];
            Section section = sections[sectionId];
            Course course = courses[section.CourseId];
            List<Section> currentSections = CurrentSectionsFor(studentId);
            string reason = eligibilityStrategy.CheckEligibility(student, course, section, currentSections);
            enrollmentCounter++;
            string enrollmentId = "ENR-" + enrollmentCounter;
            if (reason != null)
            {
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentRejected(studentId, reason);
                throw new EnrollmentNotEligibleException(reason);
            }
            Enrollment enrollment = new Enrollment(enrollmentId, studentId, sectionId);
            if (ConfirmedCount(sectionId) < section.Capacity)
            {
                enrollment.Status = "CONFIRMED";
                enrollments[enrollmentId] = enrollment;
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentConfirmed(enrollment);
                return enrollment;
            }
            enrollment.Status = "WAITLISTED";
            enrollments[enrollmentId] = enrollment;
            waitlists[sectionId].Add(enrollment);
            foreach (EnrollmentObserver obs in observers) obs.OnWaitlisted(enrollment);
            return enrollment;
        }
    }

    public void DropEnrollment(string enrollmentId)
    {
        lock (sync)
        {
            Enrollment enrollment;
            if (!enrollments.TryGetValue(enrollmentId, out enrollment) || enrollment.Status == "DROPPED")
            {
                throw new InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
            }
            string sectionId = enrollment.SectionId;
            if (enrollment.Status == "WAITLISTED")
            {
                waitlists[sectionId].Remove(enrollment);
                enrollment.Status = "DROPPED";
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentDropped(enrollment);
                return;
            }
            enrollment.Status = "DROPPED";
            foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentDropped(enrollment);
            List<Enrollment> queue = waitlists[sectionId];
            if (queue.Count > 0)
            {
                Enrollment promoted = queue[0];
                queue.RemoveAt(0);
                promoted.Status = "CONFIRMED";
                foreach (EnrollmentObserver obs in observers) obs.OnWaitlistPromoted(promoted);
            }
        }
    }
}

class Course
{
    public string CourseId { get; private set; }
    public string Title { get; private set; }
    public string PrerequisiteCourseId { get; private set; }

    public Course(string courseId, string title, string prerequisiteCourseId)
    {
        CourseId = courseId;
        Title = title;
        PrerequisiteCourseId = prerequisiteCourseId;
    }
}

class Section
{
    public string SectionId { get; private set; }
    public string CourseId { get; private set; }
    public string DayOfWeek { get; private set; }
    public int StartHour { get; private set; }
    public int EndHour { get; private set; }
    public int Capacity { get; private set; }

    public Section(string sectionId, string courseId, string dayOfWeek, int startHour, int endHour, int capacity)
    {
        SectionId = sectionId;
        CourseId = courseId;
        DayOfWeek = dayOfWeek;
        StartHour = startHour;
        EndHour = endHour;
        Capacity = capacity;
    }

    public bool Overlaps(Section other)
    {
        if (DayOfWeek != other.DayOfWeek) return false;
        return StartHour < other.EndHour && other.StartHour < EndHour;
    }
}

class SectionFactory
{
    private int counter = 0;

    public List<Section> CreateSections(string courseId, int count, int capacity,
                                        string dayOfWeek, int startHour, int endHour)
    {
        List<Section> created = new List<Section>();
        for (int i = 0; i < count; i++)
        {
            counter++;
            created.Add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
}

interface EnrollmentEligibilityStrategy
{
    string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections);
}

class PrerequisiteAndScheduleEligibilityStrategy : EnrollmentEligibilityStrategy
{
    public string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections)
    {
        string prereq = course.PrerequisiteCourseId;
        if (prereq != null && !student.CompletedCourses.Contains(prereq))
        {
            return "Prerequisite not completed: " + prereq;
        }
        foreach (Section existing in currentSections)
        {
            if (existing.Overlaps(section))
            {
                return "Schedule conflict with section " + existing.SectionId;
            }
        }
        return null;
    }
}

class Student
{
    private readonly HashSet<string> completedCourses = new HashSet<string>();

    public string StudentId { get; private set; }
    public string Name { get; private set; }
    public HashSet<string> CompletedCourses { get { return completedCourses; } }

    public Student(string studentId, string name)
    {
        StudentId = studentId;
        Name = name;
    }

    public void MarkCompleted(string courseId)
    {
        completedCourses.Add(courseId);
    }
}

class Enrollment
{
    public string EnrollmentId { get; private set; }
    public string StudentId { get; private set; }
    public string SectionId { get; private set; }
    public string Status { get; set; }

    public Enrollment(string enrollmentId, string studentId, string sectionId)
    {
        EnrollmentId = enrollmentId;
        StudentId = studentId;
        SectionId = sectionId;
        Status = "PENDING";
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type EnrollmentObserver interface {
	OnEnrollmentConfirmed(enrollment *Enrollment)
	OnEnrollmentRejected(studentID, reason string)
	OnWaitlisted(enrollment *Enrollment)
	OnWaitlistPromoted(enrollment *Enrollment)
	OnEnrollmentDropped(enrollment *Enrollment)
}

type ConsoleEnrollmentObserver struct{}

func (ConsoleEnrollmentObserver) OnEnrollmentConfirmed(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " confirmed for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnEnrollmentRejected(studentID, reason string) {
	fmt.Println("Enrollment rejected for " + studentID + ": " + reason)
}

func (ConsoleEnrollmentObserver) OnWaitlisted(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " waitlisted for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnWaitlistPromoted(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " promoted for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnEnrollmentDropped(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " dropped for " + enrollment.StudentID)
}

type EnrollmentNotEligibleException struct{ msg string }

func (e *EnrollmentNotEligibleException) Error() string { return e.msg }

type SectionFullException struct{ msg string }

func (e *SectionFullException) Error() string { return e.msg }

type InvalidEnrollmentException struct{ msg string }

func (e *InvalidEnrollmentException) Error() string { return e.msg }

type CourseRegistrationService struct {
	mu                  sync.Mutex
	courses             map[string]*Course
	sections            map[string]*Section
	students            map[string]*Student
	enrollments         map[string]*Enrollment
	enrollmentOrder     []string
	waitlists           map[string][]*Enrollment
	eligibilityStrategy EnrollmentEligibilityStrategy
	observers           []EnrollmentObserver
	enrollmentCounter   int
}

func NewCourseRegistrationService(eligibilityStrategy EnrollmentEligibilityStrategy) *CourseRegistrationService {
	return &CourseRegistrationService{
		courses:             map[string]*Course{},
		sections:            map[string]*Section{},
		students:            map[string]*Student{},
		enrollments:         map[string]*Enrollment{},
		waitlists:           map[string][]*Enrollment{},
		eligibilityStrategy: eligibilityStrategy,
	}
}

func (s *CourseRegistrationService) AddCourse(course *Course) { s.courses[course.CourseID] = course }

func (s *CourseRegistrationService) AddSection(section *Section) {
	s.sections[section.SectionID] = section
	s.waitlists[section.SectionID] = []*Enrollment{}
}

func (s *CourseRegistrationService) AddStudent(student *Student) {
	s.students[student.StudentID] = student
}

func (s *CourseRegistrationService) AddObserver(observer EnrollmentObserver) {
	s.observers = append(s.observers, observer)
}

func (s *CourseRegistrationService) MarkCourseCompleted(studentID, courseID string) {
	s.students[studentID].MarkCompleted(courseID)
}

func (s *CourseRegistrationService) currentSectionsFor(studentID string) []*Section {
	result := []*Section{}
	for _, id := range s.enrollmentOrder {
		e := s.enrollments[id]
		if e.StudentID == studentID && e.Status == "CONFIRMED" {
			result = append(result, s.sections[e.SectionID])
		}
	}
	return result
}

func (s *CourseRegistrationService) confirmedCount(sectionID string) int {
	count := 0
	for _, e := range s.enrollments {
		if e.SectionID == sectionID && e.Status == "CONFIRMED" {
			count++
		}
	}
	return count
}

func (s *CourseRegistrationService) store(enrollment *Enrollment) {
	s.enrollments[enrollment.EnrollmentID] = enrollment
	s.enrollmentOrder = append(s.enrollmentOrder, enrollment.EnrollmentID)
}

func (s *CourseRegistrationService) Enroll(studentID, sectionID string) (*Enrollment, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	student := s.students[studentID]
	section := s.sections[sectionID]
	course := s.courses[section.CourseID]
	currentSections := s.currentSectionsFor(studentID)
	reason := s.eligibilityStrategy.CheckEligibility(student, course, section, currentSections)
	s.enrollmentCounter++
	enrollmentID := fmt.Sprintf("ENR-%d", s.enrollmentCounter)
	if reason != "" {
		for _, obs := range s.observers {
			obs.OnEnrollmentRejected(studentID, reason)
		}
		return nil, &EnrollmentNotEligibleException{reason}
	}
	enrollment := NewEnrollment(enrollmentID, studentID, sectionID)
	if s.confirmedCount(sectionID) < section.Capacity {
		enrollment.Status = "CONFIRMED"
		s.store(enrollment)
		for _, obs := range s.observers {
			obs.OnEnrollmentConfirmed(enrollment)
		}
		return enrollment, nil
	}
	enrollment.Status = "WAITLISTED"
	s.store(enrollment)
	s.waitlists[sectionID] = append(s.waitlists[sectionID], enrollment)
	for _, obs := range s.observers {
		obs.OnWaitlisted(enrollment)
	}
	return enrollment, nil
}

func (s *CourseRegistrationService) DropEnrollment(enrollmentID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	enrollment, ok := s.enrollments[enrollmentID]
	if !ok || enrollment.Status == "DROPPED" {
		return &InvalidEnrollmentException{"Unknown or already-dropped enrollment: " + enrollmentID}
	}
	sectionID := enrollment.SectionID
	if enrollment.Status == "WAITLISTED" {
		queue := s.waitlists[sectionID]
		for i, e := range queue {
			if e == enrollment {
				s.waitlists[sectionID] = append(queue[:i:i], queue[i+1:]...)
				break
			}
		}
		enrollment.Status = "DROPPED"
		for _, obs := range s.observers {
			obs.OnEnrollmentDropped(enrollment)
		}
		return nil
	}
	enrollment.Status = "DROPPED"
	for _, obs := range s.observers {
		obs.OnEnrollmentDropped(enrollment)
	}
	queue := s.waitlists[sectionID]
	if len(queue) > 0 {
		promoted := queue[0]
		s.waitlists[sectionID] = queue[1:]
		promoted.Status = "CONFIRMED"
		for _, obs := range s.observers {
			obs.OnWaitlistPromoted(promoted)
		}
	}
	return nil
}

type Course struct {
	CourseID             string
	Title                string
	PrerequisiteCourseID string
}

func NewCourse(courseID, title, prerequisiteCourseID string) *Course {
	return &Course{CourseID: courseID, Title: title, PrerequisiteCourseID: prerequisiteCourseID}
}

type Section struct {
	SectionID string
	CourseID  string
	DayOfWeek string
	StartHour int
	EndHour   int
	Capacity  int
}

func NewSection(sectionID, courseID, dayOfWeek string, startHour, endHour, capacity int) *Section {
	return &Section{SectionID: sectionID, CourseID: courseID, DayOfWeek: dayOfWeek, StartHour: startHour, EndHour: endHour, Capacity: capacity}
}

func (s *Section) Overlaps(other *Section) bool {
	if s.DayOfWeek != other.DayOfWeek {
		return false
	}
	return s.StartHour < other.EndHour && other.StartHour < s.EndHour
}

type SectionFactory struct {
	counter int
}

func (f *SectionFactory) CreateSections(courseID string, count, capacity int, dayOfWeek string, startHour, endHour int) []*Section {
	created := []*Section{}
	for i := 0; i < count; i++ {
		f.counter++
		created = append(created, NewSection(fmt.Sprintf("SEC%d", f.counter), courseID, dayOfWeek, startHour, endHour, capacity))
	}
	return created
}

type EnrollmentEligibilityStrategy interface {
	CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string
}

type PrerequisiteAndScheduleEligibilityStrategy struct{}

func (PrerequisiteAndScheduleEligibilityStrategy) CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string {
	prereq := course.PrerequisiteCourseID
	if prereq != "" && !student.CompletedCourses[prereq] {
		return "Prerequisite not completed: " + prereq
	}
	for _, existing := range currentSections {
		if existing.Overlaps(section) {
			return "Schedule conflict with section " + existing.SectionID
		}
	}
	return ""
}

type Student struct {
	StudentID        string
	Name             string
	CompletedCourses map[string]bool
}

func NewStudent(studentID, name string) *Student {
	return &Student{StudentID: studentID, Name: name, CompletedCourses: map[string]bool{}}
}

func (s *Student) MarkCompleted(courseID string) {
	s.CompletedCourses[courseID] = true
}

type Enrollment struct {
	EnrollmentID string
	StudentID    string
	SectionID    string
	Status       string
}

func NewEnrollment(enrollmentID, studentID, sectionID string) *Enrollment {
	return &Enrollment{EnrollmentID: enrollmentID, StudentID: studentID, SectionID: sectionID, Status: "PENDING"}
}

func main() {
	service := NewCourseRegistrationService(PrerequisiteAndScheduleEligibilityStrategy{})
	service.AddObserver(ConsoleEnrollmentObserver{})

	service.AddCourse(NewCourse("CS101", "Intro to Programming", ""))
	service.AddCourse(NewCourse("CS201", "Data Structures", "CS101"))

	factory := &SectionFactory{}
	intro := factory.CreateSections("CS101", 1, 1, "TUESDAY", 10, 12)[0]
	dataStructures := factory.CreateSections("CS201", 1, 2, "THURSDAY", 14, 16)[0]
	service.AddSection(intro)
	service.AddSection(dataStructures)

	service.AddStudent(NewStudent("Alice", "Alice"))
	service.AddStudent(NewStudent("Bob", "Bob"))
	service.AddStudent(NewStudent("Carol", "Carol"))

	alice, _ := service.Enroll("Alice", intro.SectionID)
	service.Enroll("Bob", intro.SectionID)
	carol, _ := service.Enroll("Carol", intro.SectionID)

	if _, err := service.Enroll("Carol", dataStructures.SectionID); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	service.DropEnrollment(carol.EnrollmentID)
	service.DropEnrollment(alice.EnrollmentID)

	if err := service.DropEnrollment(alice.EnrollmentID); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful enrollment, a prerequisite rejection, a schedule-conflict rejection, and a waitlist promotion triggered by a drop:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        CourseRegistrationService service = new CourseRegistrationService(new PrerequisiteAndScheduleEligibilityStrategy());
        service.addObserver(new ConsoleEnrollmentObserver());

        service.addCourse(new Course("CS101", "Intro to Programming", null));
        service.addCourse(new Course("CS201", "Data Structures", "CS101"));

        SectionFactory factory = new SectionFactory();
        Section sec1 = factory.createSections("CS101", 1, 1, "MONDAY", 9, 10).get(0);
        Section sec2 = factory.createSections("CS201", 1, 1, "MONDAY", 9, 10).get(0);
        Section sec3 = factory.createSections("CS201", 1, 1, "WEDNESDAY", 9, 10).get(0);
        service.addSection(sec1);
        service.addSection(sec2);
        service.addSection(sec3);

        service.addStudent(new Student("Alice", "Alice"));
        service.addStudent(new Student("Bob", "Bob"));
        service.markCourseCompleted("Bob", "CS101");

        Enrollment e1 = service.enroll("Alice", sec1.getSectionId());

        try {
            service.enroll("Alice", sec2.getSectionId());
        } catch (EnrollmentNotEligibleException ex) {
            System.out.println("Caught expected: " + ex.getMessage());
        }

        service.markCourseCompleted("Alice", "CS101");

        try {
            service.enroll("Alice", sec2.getSectionId());
        } catch (EnrollmentNotEligibleException ex) {
            System.out.println("Caught expected: " + ex.getMessage());
        }

        Enrollment e3 = service.enroll("Alice", sec3.getSectionId());
        Enrollment e4 = service.enroll("Bob", sec3.getSectionId());

        service.dropEnrollment(e3.getEnrollmentId());
    }
}

class Course {
    private final String courseId;
    private final String title;
    private final String prerequisiteCourseId;

    public Course(String courseId, String title, String prerequisiteCourseId) {
        this.courseId = courseId;
        this.title = title;
        this.prerequisiteCourseId = prerequisiteCourseId;
    }

    public String getCourseId() { return courseId; }
    public String getTitle() { return title; }
    public String getPrerequisiteCourseId() { return prerequisiteCourseId; }
}

class Section {
    private final String sectionId;
    private final String courseId;
    private final String dayOfWeek;
    private final int startHour;
    private final int endHour;
    private final int capacity;

    public Section(String sectionId, String courseId, String dayOfWeek, int startHour, int endHour, int capacity) {
        this.sectionId = sectionId;
        this.courseId = courseId;
        this.dayOfWeek = dayOfWeek;
        this.startHour = startHour;
        this.endHour = endHour;
        this.capacity = capacity;
    }

    public String getSectionId() { return sectionId; }
    public String getCourseId() { return courseId; }
    public String getDayOfWeek() { return dayOfWeek; }
    public int getStartHour() { return startHour; }
    public int getEndHour() { return endHour; }
    public int getCapacity() { return capacity; }

    public boolean overlaps(Section other) {
        if (!this.dayOfWeek.equals(other.dayOfWeek)) return false;
        return this.startHour < other.endHour && other.startHour < this.endHour;
    }
}

class SectionFactory {
    private int counter = 0;

    public List<Section> createSections(String courseId, int count, int capacity,
                                         String dayOfWeek, int startHour, int endHour) {
        List<Section> created = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            counter++;
            created.add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
}

interface EnrollmentEligibilityStrategy {
    String checkEligibility(Student student, Course course, Section section, List<Section> currentSections);
}

class PrerequisiteAndScheduleEligibilityStrategy implements EnrollmentEligibilityStrategy {
    @Override
    public String checkEligibility(Student student, Course course, Section section, List<Section> currentSections) {
        String prereq = course.getPrerequisiteCourseId();
        if (prereq != null && !student.getCompletedCourses().contains(prereq)) {
            return "Prerequisite not completed: " + prereq;
        }
        for (Section existing : currentSections) {
            if (existing.overlaps(section)) {
                return "Schedule conflict with section " + existing.getSectionId();
            }
        }
        return null;
    }
}

class Student {
    private final String studentId;
    private final String name;
    private final Set<String> completedCourses = new HashSet<>();

    public Student(String studentId, String name) {
        this.studentId = studentId;
        this.name = name;
    }

    public String getStudentId() { return studentId; }
    public String getName() { return name; }
    public Set<String> getCompletedCourses() { return completedCourses; }
    public void markCompleted(String courseId) { completedCourses.add(courseId); }
}

class Enrollment {
    private final String enrollmentId;
    private final String studentId;
    private final String sectionId;
    private String status;

    public Enrollment(String enrollmentId, String studentId, String sectionId) {
        this.enrollmentId = enrollmentId;
        this.studentId = studentId;
        this.sectionId = sectionId;
        this.status = "PENDING";
    }

    public String getEnrollmentId() { return enrollmentId; }
    public String getStudentId() { return studentId; }
    public String getSectionId() { return sectionId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

interface EnrollmentObserver {
    void onEnrollmentConfirmed(Enrollment enrollment);
    void onEnrollmentRejected(String studentId, String reason);
    void onWaitlisted(Enrollment enrollment);
    void onWaitlistPromoted(Enrollment enrollment);
    void onEnrollmentDropped(Enrollment enrollment);
}

class ConsoleEnrollmentObserver implements EnrollmentObserver {
    @Override
    public void onEnrollmentConfirmed(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " confirmed for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onEnrollmentRejected(String studentId, String reason) {
        System.out.println("Enrollment rejected for " + studentId + ": " + reason);
    }

    @Override
    public void onWaitlisted(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " waitlisted for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onWaitlistPromoted(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " promoted for " + enrollment.getStudentId() + " in " + enrollment.getSectionId());
    }

    @Override
    public void onEnrollmentDropped(Enrollment enrollment) {
        System.out.println("Enrollment " + enrollment.getEnrollmentId() + " dropped for " + enrollment.getStudentId());
    }
}

class EnrollmentNotEligibleException extends RuntimeException {
    public EnrollmentNotEligibleException(String msg) { super(msg); }
}
class SectionFullException extends RuntimeException {
    public SectionFullException(String msg) { super(msg); }
}
class InvalidEnrollmentException extends RuntimeException {
    public InvalidEnrollmentException(String msg) { super(msg); }
}

class CourseRegistrationService {
    private final Map<String, Course> courses = new HashMap<>();
    private final Map<String, Section> sections = new HashMap<>();
    private final Map<String, Student> students = new HashMap<>();
    private final Map<String, Enrollment> enrollments = new HashMap<>();
    private final Map<String, List<Enrollment>> waitlists = new HashMap<>();
    private final EnrollmentEligibilityStrategy eligibilityStrategy;
    private final List<EnrollmentObserver> observers = new ArrayList<>();
    private int enrollmentCounter = 0;

    public CourseRegistrationService(EnrollmentEligibilityStrategy eligibilityStrategy) {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void addCourse(Course course) { courses.put(course.getCourseId(), course); }
    public void addSection(Section section) {
        sections.put(section.getSectionId(), section);
        waitlists.put(section.getSectionId(), new ArrayList<>());
    }
    public void addStudent(Student student) { students.put(student.getStudentId(), student); }
    public void addObserver(EnrollmentObserver observer) { observers.add(observer); }
    public void markCourseCompleted(String studentId, String courseId) { students.get(studentId).markCompleted(courseId); }

    private List<Section> currentSectionsFor(String studentId) {
        List<Section> result = new ArrayList<>();
        for (Enrollment e : enrollments.values()) {
            if (e.getStudentId().equals(studentId) && "CONFIRMED".equals(e.getStatus())) {
                result.add(sections.get(e.getSectionId()));
            }
        }
        return result;
    }

    private int confirmedCount(String sectionId) {
        int count = 0;
        for (Enrollment e : enrollments.values()) {
            if (e.getSectionId().equals(sectionId) && "CONFIRMED".equals(e.getStatus())) count++;
        }
        return count;
    }

    public synchronized Enrollment enroll(String studentId, String sectionId) {
        Student student = students.get(studentId);
        Section section = sections.get(sectionId);
        Course course = courses.get(section.getCourseId());
        List<Section> currentSections = currentSectionsFor(studentId);
        String reason = eligibilityStrategy.checkEligibility(student, course, section, currentSections);
        enrollmentCounter++;
        String enrollmentId = "ENR-" + enrollmentCounter;
        if (reason != null) {
            for (EnrollmentObserver obs : observers) obs.onEnrollmentRejected(studentId, reason);
            throw new EnrollmentNotEligibleException(reason);
        }
        Enrollment enrollment = new Enrollment(enrollmentId, studentId, sectionId);
        if (confirmedCount(sectionId) < section.getCapacity()) {
            enrollment.setStatus("CONFIRMED");
            enrollments.put(enrollmentId, enrollment);
            for (EnrollmentObserver obs : observers) obs.onEnrollmentConfirmed(enrollment);
            return enrollment;
        }
        enrollment.setStatus("WAITLISTED");
        enrollments.put(enrollmentId, enrollment);
        waitlists.get(sectionId).add(enrollment);
        for (EnrollmentObserver obs : observers) obs.onWaitlisted(enrollment);
        return enrollment;
    }

    public synchronized void dropEnrollment(String enrollmentId) {
        Enrollment enrollment = enrollments.get(enrollmentId);
        if (enrollment == null || "DROPPED".equals(enrollment.getStatus())) {
            throw new InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
        }
        String sectionId = enrollment.getSectionId();
        if ("WAITLISTED".equals(enrollment.getStatus())) {
            waitlists.get(sectionId).remove(enrollment);
            enrollment.setStatus("DROPPED");
            for (EnrollmentObserver obs : observers) obs.onEnrollmentDropped(enrollment);
            return;
        }
        enrollment.setStatus("DROPPED");
        for (EnrollmentObserver obs : observers) obs.onEnrollmentDropped(enrollment);
        List<Enrollment> queue = waitlists.get(sectionId);
        if (!queue.isEmpty()) {
            Enrollment promoted = queue.remove(0);
            promoted.setStatus("CONFIRMED");
            for (EnrollmentObserver obs : observers) obs.onWaitlistPromoted(promoted);
        }
    }
}
```

**python**

```python
class Course:
    def __init__(self, course_id, title, prerequisite_course_id):
        self.course_id = course_id
        self.title = title
        self.prerequisite_course_id = prerequisite_course_id

class Section:
    def __init__(self, section_id, course_id, day_of_week, start_hour, end_hour, capacity):
        self.section_id = section_id
        self.course_id = course_id
        self.day_of_week = day_of_week
        self.start_hour = start_hour
        self.end_hour = end_hour
        self.capacity = capacity

    def overlaps(self, other):
        if self.day_of_week != other.day_of_week:
            return False
        return self.start_hour < other.end_hour and other.start_hour < self.end_hour

class SectionFactory:
    def __init__(self):
        self.counter = 0

    def create_sections(self, course_id, count, capacity, day_of_week, start_hour, end_hour):
        created = []
        for _ in range(count):
            self.counter += 1
            created.append(Section(f"SEC{self.counter}", course_id, day_of_week, start_hour, end_hour, capacity))
        return created

class EnrollmentEligibilityStrategy:
    def check_eligibility(self, student, course, section, current_sections):
        raise NotImplementedError

class PrerequisiteAndScheduleEligibilityStrategy(EnrollmentEligibilityStrategy):
    def check_eligibility(self, student, course, section, current_sections):
        prereq = course.prerequisite_course_id
        if prereq is not None and prereq not in student.completed_courses:
            return f"Prerequisite not completed: {prereq}"
        for existing in current_sections:
            if existing.overlaps(section):
                return f"Schedule conflict with section {existing.section_id}"
        return None

class Student:
    def __init__(self, student_id, name):
        self.student_id = student_id
        self.name = name
        self.completed_courses = set()

    def mark_completed(self, course_id):
        self.completed_courses.add(course_id)

class Enrollment:
    def __init__(self, enrollment_id, student_id, section_id):
        self.enrollment_id = enrollment_id
        self.student_id = student_id
        self.section_id = section_id
        self.status = "PENDING"

class EnrollmentObserver:
    def on_enrollment_confirmed(self, enrollment): raise NotImplementedError
    def on_enrollment_rejected(self, student_id, reason): raise NotImplementedError
    def on_waitlisted(self, enrollment): raise NotImplementedError
    def on_waitlist_promoted(self, enrollment): raise NotImplementedError
    def on_enrollment_dropped(self, enrollment): raise NotImplementedError

class ConsoleEnrollmentObserver(EnrollmentObserver):
    def on_enrollment_confirmed(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} confirmed for {enrollment.student_id} in {enrollment.section_id}")

    def on_enrollment_rejected(self, student_id, reason):
        print(f"Enrollment rejected for {student_id}: {reason}")

    def on_waitlisted(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} waitlisted for {enrollment.student_id} in {enrollment.section_id}")

    def on_waitlist_promoted(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} promoted for {enrollment.student_id} in {enrollment.section_id}")

    def on_enrollment_dropped(self, enrollment):
        print(f"Enrollment {enrollment.enrollment_id} dropped for {enrollment.student_id}")

class EnrollmentNotEligibleException(Exception): pass
class SectionFullException(Exception): pass
class InvalidEnrollmentException(Exception): pass

class CourseRegistrationService:
    def __init__(self, eligibility_strategy):
        self.courses = {}
        self.sections = {}
        self.students = {}
        self.enrollments = {}
        self.waitlists = {}
        self.eligibility_strategy = eligibility_strategy
        self.observers = []
        self.enrollment_counter = 0

    def add_course(self, course):
        self.courses[course.course_id] = course

    def add_section(self, section):
        self.sections[section.section_id] = section
        self.waitlists[section.section_id] = []

    def add_student(self, student):
        self.students[student.student_id] = student

    def add_observer(self, observer):
        self.observers.append(observer)

    def mark_course_completed(self, student_id, course_id):
        self.students[student_id].mark_completed(course_id)

    def _current_sections_for(self, student_id):
        result = []
        for e in self.enrollments.values():
            if e.student_id == student_id and e.status == "CONFIRMED":
                result.append(self.sections[e.section_id])
        return result

    def _confirmed_count(self, section_id):
        count = 0
        for e in self.enrollments.values():
            if e.section_id == section_id and e.status == "CONFIRMED":
                count += 1
        return count

    def enroll(self, student_id, section_id):
        student = self.students[student_id]
        section = self.sections[section_id]
        course = self.courses[section.course_id]
        current_sections = self._current_sections_for(student_id)
        reason = self.eligibility_strategy.check_eligibility(student, course, section, current_sections)
        self.enrollment_counter += 1
        enrollment_id = f"ENR-{self.enrollment_counter}"
        if reason is not None:
            for obs in self.observers:
                obs.on_enrollment_rejected(student_id, reason)
            raise EnrollmentNotEligibleException(reason)
        enrollment = Enrollment(enrollment_id, student_id, section_id)
        if self._confirmed_count(section_id) < section.capacity:
            enrollment.status = "CONFIRMED"
            self.enrollments[enrollment_id] = enrollment
            for obs in self.observers:
                obs.on_enrollment_confirmed(enrollment)
            return enrollment
        enrollment.status = "WAITLISTED"
        self.enrollments[enrollment_id] = enrollment
        self.waitlists[section_id].append(enrollment)
        for obs in self.observers:
            obs.on_waitlisted(enrollment)
        return enrollment

    def drop_enrollment(self, enrollment_id):
        enrollment = self.enrollments.get(enrollment_id)
        if enrollment is None or enrollment.status == "DROPPED":
            raise InvalidEnrollmentException(f"Unknown or already-dropped enrollment: {enrollment_id}")
        section_id = enrollment.section_id
        if enrollment.status == "WAITLISTED":
            self.waitlists[section_id].remove(enrollment)
            enrollment.status = "DROPPED"
            for obs in self.observers:
                obs.on_enrollment_dropped(enrollment)
            return
        enrollment.status = "DROPPED"
        for obs in self.observers:
            obs.on_enrollment_dropped(enrollment)
        queue = self.waitlists[section_id]
        if queue:
            promoted = queue.pop(0)
            promoted.status = "CONFIRMED"
            for obs in self.observers:
                obs.on_waitlist_promoted(promoted)

def main():
    service = CourseRegistrationService(PrerequisiteAndScheduleEligibilityStrategy())
    service.add_observer(ConsoleEnrollmentObserver())

    service.add_course(Course("CS101", "Intro to Programming", None))
    service.add_course(Course("CS201", "Data Structures", "CS101"))

    factory = SectionFactory()
    sec1 = factory.create_sections("CS101", 1, 1, "MONDAY", 9, 10)[0]
    sec2 = factory.create_sections("CS201", 1, 1, "MONDAY", 9, 10)[0]
    sec3 = factory.create_sections("CS201", 1, 1, "WEDNESDAY", 9, 10)[0]
    service.add_section(sec1)
    service.add_section(sec2)
    service.add_section(sec3)

    service.add_student(Student("Alice", "Alice"))
    service.add_student(Student("Bob", "Bob"))
    service.mark_course_completed("Bob", "CS101")

    e1 = service.enroll("Alice", sec1.section_id)

    try:
        service.enroll("Alice", sec2.section_id)
    except EnrollmentNotEligibleException as e:
        print(f"Caught expected: {e}")

    service.mark_course_completed("Alice", "CS101")

    try:
        service.enroll("Alice", sec2.section_id)
    except EnrollmentNotEligibleException as e:
        print(f"Caught expected: {e}")

    e3 = service.enroll("Alice", sec3.section_id)
    e4 = service.enroll("Bob", sec3.section_id)

    service.drop_enrollment(e3.enrollment_id)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

class Course {
public:
    string courseId;
    string title;
    string prerequisiteCourseId;

    Course() {}
    Course(string id, string t, string prereq) : courseId(id), title(t), prerequisiteCourseId(prereq) {}
};

class Section {
public:
    string sectionId;
    string courseId;
    string dayOfWeek;
    int startHour;
    int endHour;
    int capacity;

    Section() {}
    Section(string id, string course, string day, int start, int end, int cap)
        : sectionId(id), courseId(course), dayOfWeek(day), startHour(start), endHour(end), capacity(cap) {}

    bool overlaps(const Section& other) const {
        if (dayOfWeek != other.dayOfWeek) return false;
        return startHour < other.endHour && other.startHour < endHour;
    }
};

class SectionFactory {
    int counter = 0;

public:
    vector<Section> createSections(string courseId, int count, int capacity,
                                    string dayOfWeek, int startHour, int endHour) {
        vector<Section> created;
        for (int i = 0; i < count; i++) {
            counter++;
            created.push_back(Section("SEC" + to_string(counter), courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
};

class Student {
public:
    string studentId;
    string name;
    set<string> completedCourses;

    Student() {}
    Student(string id, string n) : studentId(id), name(n) {}

    void markCompleted(string courseId) { completedCourses.insert(courseId); }
};

class Enrollment {
public:
    string enrollmentId;
    string studentId;
    string sectionId;
    string status;

    Enrollment() {}
    Enrollment(string id, string studId, string secId)
        : enrollmentId(id), studentId(studId), sectionId(secId), status("PENDING") {}
};

class EnrollmentEligibilityStrategy {
public:
    virtual string checkEligibility(const Student& student, const Course& course,
                                     const Section& section, const vector<Section>& currentSections) = 0;
    virtual ~EnrollmentEligibilityStrategy() {}
};

class PrerequisiteAndScheduleEligibilityStrategy : public EnrollmentEligibilityStrategy {
public:
    string checkEligibility(const Student& student, const Course& course,
                             const Section& section, const vector<Section>& currentSections) override {
        string prereq = course.prerequisiteCourseId;
        if (!prereq.empty() && student.completedCourses.find(prereq) == student.completedCourses.end()) {
            return "Prerequisite not completed: " + prereq;
        }
        for (auto& existing : currentSections) {
            if (existing.overlaps(section)) {
                return "Schedule conflict with section " + existing.sectionId;
            }
        }
        return "";
    }
};

class EnrollmentObserver {
public:
    virtual void onEnrollmentConfirmed(const Enrollment& enrollment) = 0;
    virtual void onEnrollmentRejected(const string& studentId, const string& reason) = 0;
    virtual void onWaitlisted(const Enrollment& enrollment) = 0;
    virtual void onWaitlistPromoted(const Enrollment& enrollment) = 0;
    virtual void onEnrollmentDropped(const Enrollment& enrollment) = 0;
    virtual ~EnrollmentObserver() {}
};

class ConsoleEnrollmentObserver : public EnrollmentObserver {
public:
    void onEnrollmentConfirmed(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " confirmed for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onEnrollmentRejected(const string& studentId, const string& reason) override {
        cout << "Enrollment rejected for " << studentId << ": " << reason << endl;
    }
    void onWaitlisted(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " waitlisted for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onWaitlistPromoted(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " promoted for " << enrollment.studentId << " in " << enrollment.sectionId << endl;
    }
    void onEnrollmentDropped(const Enrollment& enrollment) override {
        cout << "Enrollment " << enrollment.enrollmentId << " dropped for " << enrollment.studentId << endl;
    }
};

class EnrollmentNotEligibleException : public runtime_error {
public: EnrollmentNotEligibleException(const string& msg) : runtime_error(msg) {}
};
class SectionFullException : public runtime_error {
public: SectionFullException(const string& msg) : runtime_error(msg) {}
};
class InvalidEnrollmentException : public runtime_error {
public: InvalidEnrollmentException(const string& msg) : runtime_error(msg) {}
};

class CourseRegistrationService {
    map<string, Course> courses;
    map<string, Section> sections;
    map<string, Student> students;
    map<string, Enrollment> enrollments;
    map<string, vector<string>> waitlists;
    shared_ptr<EnrollmentEligibilityStrategy> eligibilityStrategy;
    vector<shared_ptr<EnrollmentObserver>> observers;
    int enrollmentCounter = 0;

    vector<Section> currentSectionsFor(string studentId) {
        vector<Section> result;
        for (auto& entry : enrollments) {
            if (entry.second.studentId == studentId && entry.second.status == "CONFIRMED") {
                result.push_back(sections.at(entry.second.sectionId));
            }
        }
        return result;
    }

    int confirmedCount(string sectionId) {
        int count = 0;
        for (auto& entry : enrollments) {
            if (entry.second.sectionId == sectionId && entry.second.status == "CONFIRMED") count++;
        }
        return count;
    }

public:
    CourseRegistrationService(shared_ptr<EnrollmentEligibilityStrategy> strategy) : eligibilityStrategy(strategy) {}

    void addCourse(Course course) { courses.insert({course.courseId, course}); }
    void addSection(Section section) {
        sections.insert({section.sectionId, section});
        waitlists[section.sectionId] = {};
    }
    void addStudent(Student student) { students.insert({student.studentId, student}); }
    void addObserver(shared_ptr<EnrollmentObserver> observer) { observers.push_back(observer); }
    void markCourseCompleted(string studentId, string courseId) { students.at(studentId).markCompleted(courseId); }

    Enrollment enroll(string studentId, string sectionId) {
        Student& student = students.at(studentId);
        Section& section = sections.at(sectionId);
        Course& course = courses.at(section.courseId);
        vector<Section> current = currentSectionsFor(studentId);
        string reason = eligibilityStrategy->checkEligibility(student, course, section, current);
        enrollmentCounter++;
        string enrollmentId = "ENR-" + to_string(enrollmentCounter);
        if (!reason.empty()) {
            for (auto& obs : observers) obs->onEnrollmentRejected(studentId, reason);
            throw EnrollmentNotEligibleException(reason);
        }
        Enrollment enrollment(enrollmentId, studentId, sectionId);
        if (confirmedCount(sectionId) < section.capacity) {
            enrollment.status = "CONFIRMED";
            enrollments.insert({enrollmentId, enrollment});
            for (auto& obs : observers) obs->onEnrollmentConfirmed(enrollment);
            return enrollment;
        }
        enrollment.status = "WAITLISTED";
        enrollments.insert({enrollmentId, enrollment});
        waitlists[sectionId].push_back(enrollmentId);
        for (auto& obs : observers) obs->onWaitlisted(enrollment);
        return enrollment;
    }

    void dropEnrollment(string enrollmentId) {
        auto it = enrollments.find(enrollmentId);
        if (it == enrollments.end() || it->second.status == "DROPPED") {
            throw InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
        }
        Enrollment& enrollment = it->second;
        string sectionId = enrollment.sectionId;
        if (enrollment.status == "WAITLISTED") {
            auto& queue = waitlists[sectionId];
            queue.erase(remove(queue.begin(), queue.end(), enrollmentId), queue.end());
            enrollment.status = "DROPPED";
            for (auto& obs : observers) obs->onEnrollmentDropped(enrollment);
            return;
        }
        enrollment.status = "DROPPED";
        for (auto& obs : observers) obs->onEnrollmentDropped(enrollment);
        auto& queue = waitlists[sectionId];
        if (!queue.empty()) {
            string promotedId = queue.front();
            queue.erase(queue.begin());
            Enrollment& promoted = enrollments.at(promotedId);
            promoted.status = "CONFIRMED";
            for (auto& obs : observers) obs->onWaitlistPromoted(promoted);
        }
    }
};

int main() {
    auto service = CourseRegistrationService(make_shared<PrerequisiteAndScheduleEligibilityStrategy>());
    service.addObserver(make_shared<ConsoleEnrollmentObserver>());

    service.addCourse(Course("CS101", "Intro to Programming", ""));
    service.addCourse(Course("CS201", "Data Structures", "CS101"));

    SectionFactory factory;
    Section sec1 = factory.createSections("CS101", 1, 1, "MONDAY", 9, 10)[0];
    Section sec2 = factory.createSections("CS201", 1, 1, "MONDAY", 9, 10)[0];
    Section sec3 = factory.createSections("CS201", 1, 1, "WEDNESDAY", 9, 10)[0];
    service.addSection(sec1);
    service.addSection(sec2);
    service.addSection(sec3);

    service.addStudent(Student("Alice", "Alice"));
    service.addStudent(Student("Bob", "Bob"));
    service.markCourseCompleted("Bob", "CS101");

    Enrollment e1 = service.enroll("Alice", sec1.sectionId);

    try {
        service.enroll("Alice", sec2.sectionId);
    } catch (EnrollmentNotEligibleException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.markCourseCompleted("Alice", "CS101");

    try {
        service.enroll("Alice", sec2.sectionId);
    } catch (EnrollmentNotEligibleException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Enrollment e3 = service.enroll("Alice", sec3.sectionId);
    Enrollment e4 = service.enroll("Bob", sec3.sectionId);

    service.dropEnrollment(e3.enrollmentId);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        CourseRegistrationService service = new CourseRegistrationService(new PrerequisiteAndScheduleEligibilityStrategy());
        service.AddObserver(new ConsoleEnrollmentObserver());

        service.AddCourse(new Course("CS101", "Intro to Programming", null));
        service.AddCourse(new Course("CS201", "Data Structures", "CS101"));

        SectionFactory factory = new SectionFactory();
        Section sec1 = factory.CreateSections("CS101", 1, 1, "MONDAY", 9, 10)[0];
        Section sec2 = factory.CreateSections("CS201", 1, 1, "MONDAY", 9, 10)[0];
        Section sec3 = factory.CreateSections("CS201", 1, 1, "WEDNESDAY", 9, 10)[0];
        service.AddSection(sec1);
        service.AddSection(sec2);
        service.AddSection(sec3);

        service.AddStudent(new Student("Alice", "Alice"));
        service.AddStudent(new Student("Bob", "Bob"));
        service.MarkCourseCompleted("Bob", "CS101");

        Enrollment e1 = service.Enroll("Alice", sec1.SectionId);

        try
        {
            service.Enroll("Alice", sec2.SectionId);
        }
        catch (EnrollmentNotEligibleException ex)
        {
            Console.WriteLine("Caught expected: " + ex.Message);
        }

        service.MarkCourseCompleted("Alice", "CS101");

        try
        {
            service.Enroll("Alice", sec2.SectionId);
        }
        catch (EnrollmentNotEligibleException ex)
        {
            Console.WriteLine("Caught expected: " + ex.Message);
        }

        Enrollment e3 = service.Enroll("Alice", sec3.SectionId);
        Enrollment e4 = service.Enroll("Bob", sec3.SectionId);

        service.DropEnrollment(e3.EnrollmentId);
    }
}

class Course
{
    public string CourseId { get; private set; }
    public string Title { get; private set; }
    public string PrerequisiteCourseId { get; private set; }

    public Course(string courseId, string title, string prerequisiteCourseId)
    {
        CourseId = courseId;
        Title = title;
        PrerequisiteCourseId = prerequisiteCourseId;
    }
}

class Section
{
    public string SectionId { get; private set; }
    public string CourseId { get; private set; }
    public string DayOfWeek { get; private set; }
    public int StartHour { get; private set; }
    public int EndHour { get; private set; }
    public int Capacity { get; private set; }

    public Section(string sectionId, string courseId, string dayOfWeek, int startHour, int endHour, int capacity)
    {
        SectionId = sectionId;
        CourseId = courseId;
        DayOfWeek = dayOfWeek;
        StartHour = startHour;
        EndHour = endHour;
        Capacity = capacity;
    }

    public bool Overlaps(Section other)
    {
        if (DayOfWeek != other.DayOfWeek) return false;
        return StartHour < other.EndHour && other.StartHour < EndHour;
    }
}

class SectionFactory
{
    private int counter = 0;

    public List<Section> CreateSections(string courseId, int count, int capacity,
                                        string dayOfWeek, int startHour, int endHour)
    {
        List<Section> created = new List<Section>();
        for (int i = 0; i < count; i++)
        {
            counter++;
            created.Add(new Section("SEC" + counter, courseId, dayOfWeek, startHour, endHour, capacity));
        }
        return created;
    }
}

interface EnrollmentEligibilityStrategy
{
    string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections);
}

class PrerequisiteAndScheduleEligibilityStrategy : EnrollmentEligibilityStrategy
{
    public string CheckEligibility(Student student, Course course, Section section, List<Section> currentSections)
    {
        string prereq = course.PrerequisiteCourseId;
        if (prereq != null && !student.CompletedCourses.Contains(prereq))
        {
            return "Prerequisite not completed: " + prereq;
        }
        foreach (Section existing in currentSections)
        {
            if (existing.Overlaps(section))
            {
                return "Schedule conflict with section " + existing.SectionId;
            }
        }
        return null;
    }
}

class Student
{
    private readonly HashSet<string> completedCourses = new HashSet<string>();

    public string StudentId { get; private set; }
    public string Name { get; private set; }
    public HashSet<string> CompletedCourses { get { return completedCourses; } }

    public Student(string studentId, string name)
    {
        StudentId = studentId;
        Name = name;
    }

    public void MarkCompleted(string courseId)
    {
        completedCourses.Add(courseId);
    }
}

class Enrollment
{
    public string EnrollmentId { get; private set; }
    public string StudentId { get; private set; }
    public string SectionId { get; private set; }
    public string Status { get; set; }

    public Enrollment(string enrollmentId, string studentId, string sectionId)
    {
        EnrollmentId = enrollmentId;
        StudentId = studentId;
        SectionId = sectionId;
        Status = "PENDING";
    }
}

interface EnrollmentObserver
{
    void OnEnrollmentConfirmed(Enrollment enrollment);
    void OnEnrollmentRejected(string studentId, string reason);
    void OnWaitlisted(Enrollment enrollment);
    void OnWaitlistPromoted(Enrollment enrollment);
    void OnEnrollmentDropped(Enrollment enrollment);
}

class ConsoleEnrollmentObserver : EnrollmentObserver
{
    public void OnEnrollmentConfirmed(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " confirmed for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnEnrollmentRejected(string studentId, string reason)
    {
        Console.WriteLine("Enrollment rejected for " + studentId + ": " + reason);
    }

    public void OnWaitlisted(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " waitlisted for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnWaitlistPromoted(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " promoted for " + enrollment.StudentId + " in " + enrollment.SectionId);
    }

    public void OnEnrollmentDropped(Enrollment enrollment)
    {
        Console.WriteLine("Enrollment " + enrollment.EnrollmentId + " dropped for " + enrollment.StudentId);
    }
}

class EnrollmentNotEligibleException : Exception
{
    public EnrollmentNotEligibleException(string msg) : base(msg) { }
}

class SectionFullException : Exception
{
    public SectionFullException(string msg) : base(msg) { }
}

class InvalidEnrollmentException : Exception
{
    public InvalidEnrollmentException(string msg) : base(msg) { }
}

class CourseRegistrationService
{
    private readonly Dictionary<string, Course> courses = new Dictionary<string, Course>();
    private readonly Dictionary<string, Section> sections = new Dictionary<string, Section>();
    private readonly Dictionary<string, Student> students = new Dictionary<string, Student>();
    private readonly Dictionary<string, Enrollment> enrollments = new Dictionary<string, Enrollment>();
    private readonly Dictionary<string, List<Enrollment>> waitlists = new Dictionary<string, List<Enrollment>>();
    private readonly EnrollmentEligibilityStrategy eligibilityStrategy;
    private readonly List<EnrollmentObserver> observers = new List<EnrollmentObserver>();
    private readonly object sync = new object();
    private int enrollmentCounter = 0;

    public CourseRegistrationService(EnrollmentEligibilityStrategy eligibilityStrategy)
    {
        this.eligibilityStrategy = eligibilityStrategy;
    }

    public void AddCourse(Course course) { courses[course.CourseId] = course; }

    public void AddSection(Section section)
    {
        sections[section.SectionId] = section;
        waitlists[section.SectionId] = new List<Enrollment>();
    }

    public void AddStudent(Student student) { students[student.StudentId] = student; }
    public void AddObserver(EnrollmentObserver observer) { observers.Add(observer); }
    public void MarkCourseCompleted(string studentId, string courseId) { students[studentId].MarkCompleted(courseId); }

    private List<Section> CurrentSectionsFor(string studentId)
    {
        List<Section> result = new List<Section>();
        foreach (Enrollment e in enrollments.Values)
        {
            if (e.StudentId == studentId && e.Status == "CONFIRMED")
            {
                result.Add(sections[e.SectionId]);
            }
        }
        return result;
    }

    private int ConfirmedCount(string sectionId)
    {
        int count = 0;
        foreach (Enrollment e in enrollments.Values)
        {
            if (e.SectionId == sectionId && e.Status == "CONFIRMED") count++;
        }
        return count;
    }

    public Enrollment Enroll(string studentId, string sectionId)
    {
        lock (sync)
        {
            Student student = students[studentId];
            Section section = sections[sectionId];
            Course course = courses[section.CourseId];
            List<Section> currentSections = CurrentSectionsFor(studentId);
            string reason = eligibilityStrategy.CheckEligibility(student, course, section, currentSections);
            enrollmentCounter++;
            string enrollmentId = "ENR-" + enrollmentCounter;
            if (reason != null)
            {
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentRejected(studentId, reason);
                throw new EnrollmentNotEligibleException(reason);
            }
            Enrollment enrollment = new Enrollment(enrollmentId, studentId, sectionId);
            if (ConfirmedCount(sectionId) < section.Capacity)
            {
                enrollment.Status = "CONFIRMED";
                enrollments[enrollmentId] = enrollment;
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentConfirmed(enrollment);
                return enrollment;
            }
            enrollment.Status = "WAITLISTED";
            enrollments[enrollmentId] = enrollment;
            waitlists[sectionId].Add(enrollment);
            foreach (EnrollmentObserver obs in observers) obs.OnWaitlisted(enrollment);
            return enrollment;
        }
    }

    public void DropEnrollment(string enrollmentId)
    {
        lock (sync)
        {
            Enrollment enrollment;
            if (!enrollments.TryGetValue(enrollmentId, out enrollment) || enrollment.Status == "DROPPED")
            {
                throw new InvalidEnrollmentException("Unknown or already-dropped enrollment: " + enrollmentId);
            }
            string sectionId = enrollment.SectionId;
            if (enrollment.Status == "WAITLISTED")
            {
                waitlists[sectionId].Remove(enrollment);
                enrollment.Status = "DROPPED";
                foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentDropped(enrollment);
                return;
            }
            enrollment.Status = "DROPPED";
            foreach (EnrollmentObserver obs in observers) obs.OnEnrollmentDropped(enrollment);
            List<Enrollment> queue = waitlists[sectionId];
            if (queue.Count > 0)
            {
                Enrollment promoted = queue[0];
                queue.RemoveAt(0);
                promoted.Status = "CONFIRMED";
                foreach (EnrollmentObserver obs in observers) obs.OnWaitlistPromoted(promoted);
            }
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type Course struct {
	CourseID             string
	Title                string
	PrerequisiteCourseID string
}

func NewCourse(courseID, title, prerequisiteCourseID string) *Course {
	return &Course{CourseID: courseID, Title: title, PrerequisiteCourseID: prerequisiteCourseID}
}

type Section struct {
	SectionID string
	CourseID  string
	DayOfWeek string
	StartHour int
	EndHour   int
	Capacity  int
}

func NewSection(sectionID, courseID, dayOfWeek string, startHour, endHour, capacity int) *Section {
	return &Section{SectionID: sectionID, CourseID: courseID, DayOfWeek: dayOfWeek, StartHour: startHour, EndHour: endHour, Capacity: capacity}
}

func (s *Section) Overlaps(other *Section) bool {
	if s.DayOfWeek != other.DayOfWeek {
		return false
	}
	return s.StartHour < other.EndHour && other.StartHour < s.EndHour
}

type SectionFactory struct {
	counter int
}

func (f *SectionFactory) CreateSections(courseID string, count, capacity int, dayOfWeek string, startHour, endHour int) []*Section {
	created := []*Section{}
	for i := 0; i < count; i++ {
		f.counter++
		created = append(created, NewSection(fmt.Sprintf("SEC%d", f.counter), courseID, dayOfWeek, startHour, endHour, capacity))
	}
	return created
}

type EnrollmentEligibilityStrategy interface {
	CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string
}

type PrerequisiteAndScheduleEligibilityStrategy struct{}

func (PrerequisiteAndScheduleEligibilityStrategy) CheckEligibility(student *Student, course *Course, section *Section, currentSections []*Section) string {
	prereq := course.PrerequisiteCourseID
	if prereq != "" && !student.CompletedCourses[prereq] {
		return "Prerequisite not completed: " + prereq
	}
	for _, existing := range currentSections {
		if existing.Overlaps(section) {
			return "Schedule conflict with section " + existing.SectionID
		}
	}
	return ""
}

type Student struct {
	StudentID        string
	Name             string
	CompletedCourses map[string]bool
}

func NewStudent(studentID, name string) *Student {
	return &Student{StudentID: studentID, Name: name, CompletedCourses: map[string]bool{}}
}

func (s *Student) MarkCompleted(courseID string) {
	s.CompletedCourses[courseID] = true
}

type Enrollment struct {
	EnrollmentID string
	StudentID    string
	SectionID    string
	Status       string
}

func NewEnrollment(enrollmentID, studentID, sectionID string) *Enrollment {
	return &Enrollment{EnrollmentID: enrollmentID, StudentID: studentID, SectionID: sectionID, Status: "PENDING"}
}

type EnrollmentObserver interface {
	OnEnrollmentConfirmed(enrollment *Enrollment)
	OnEnrollmentRejected(studentID, reason string)
	OnWaitlisted(enrollment *Enrollment)
	OnWaitlistPromoted(enrollment *Enrollment)
	OnEnrollmentDropped(enrollment *Enrollment)
}

type ConsoleEnrollmentObserver struct{}

func (ConsoleEnrollmentObserver) OnEnrollmentConfirmed(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " confirmed for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnEnrollmentRejected(studentID, reason string) {
	fmt.Println("Enrollment rejected for " + studentID + ": " + reason)
}

func (ConsoleEnrollmentObserver) OnWaitlisted(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " waitlisted for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnWaitlistPromoted(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " promoted for " + enrollment.StudentID + " in " + enrollment.SectionID)
}

func (ConsoleEnrollmentObserver) OnEnrollmentDropped(enrollment *Enrollment) {
	fmt.Println("Enrollment " + enrollment.EnrollmentID + " dropped for " + enrollment.StudentID)
}

type EnrollmentNotEligibleException struct{ msg string }

func (e *EnrollmentNotEligibleException) Error() string { return e.msg }

type SectionFullException struct{ msg string }

func (e *SectionFullException) Error() string { return e.msg }

type InvalidEnrollmentException struct{ msg string }

func (e *InvalidEnrollmentException) Error() string { return e.msg }

type CourseRegistrationService struct {
	mu                  sync.Mutex
	courses             map[string]*Course
	sections            map[string]*Section
	students            map[string]*Student
	enrollments         map[string]*Enrollment
	enrollmentOrder     []string
	waitlists           map[string][]*Enrollment
	eligibilityStrategy EnrollmentEligibilityStrategy
	observers           []EnrollmentObserver
	enrollmentCounter   int
}

func NewCourseRegistrationService(eligibilityStrategy EnrollmentEligibilityStrategy) *CourseRegistrationService {
	return &CourseRegistrationService{
		courses:             map[string]*Course{},
		sections:            map[string]*Section{},
		students:            map[string]*Student{},
		enrollments:         map[string]*Enrollment{},
		waitlists:           map[string][]*Enrollment{},
		eligibilityStrategy: eligibilityStrategy,
	}
}

func (s *CourseRegistrationService) AddCourse(course *Course) { s.courses[course.CourseID] = course }

func (s *CourseRegistrationService) AddSection(section *Section) {
	s.sections[section.SectionID] = section
	s.waitlists[section.SectionID] = []*Enrollment{}
}

func (s *CourseRegistrationService) AddStudent(student *Student) {
	s.students[student.StudentID] = student
}

func (s *CourseRegistrationService) AddObserver(observer EnrollmentObserver) {
	s.observers = append(s.observers, observer)
}

func (s *CourseRegistrationService) MarkCourseCompleted(studentID, courseID string) {
	s.students[studentID].MarkCompleted(courseID)
}

func (s *CourseRegistrationService) currentSectionsFor(studentID string) []*Section {
	result := []*Section{}
	for _, id := range s.enrollmentOrder {
		e := s.enrollments[id]
		if e.StudentID == studentID && e.Status == "CONFIRMED" {
			result = append(result, s.sections[e.SectionID])
		}
	}
	return result
}

func (s *CourseRegistrationService) confirmedCount(sectionID string) int {
	count := 0
	for _, e := range s.enrollments {
		if e.SectionID == sectionID && e.Status == "CONFIRMED" {
			count++
		}
	}
	return count
}

func (s *CourseRegistrationService) store(enrollment *Enrollment) {
	s.enrollments[enrollment.EnrollmentID] = enrollment
	s.enrollmentOrder = append(s.enrollmentOrder, enrollment.EnrollmentID)
}

func (s *CourseRegistrationService) Enroll(studentID, sectionID string) (*Enrollment, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	student := s.students[studentID]
	section := s.sections[sectionID]
	course := s.courses[section.CourseID]
	currentSections := s.currentSectionsFor(studentID)
	reason := s.eligibilityStrategy.CheckEligibility(student, course, section, currentSections)
	s.enrollmentCounter++
	enrollmentID := fmt.Sprintf("ENR-%d", s.enrollmentCounter)
	if reason != "" {
		for _, obs := range s.observers {
			obs.OnEnrollmentRejected(studentID, reason)
		}
		return nil, &EnrollmentNotEligibleException{reason}
	}
	enrollment := NewEnrollment(enrollmentID, studentID, sectionID)
	if s.confirmedCount(sectionID) < section.Capacity {
		enrollment.Status = "CONFIRMED"
		s.store(enrollment)
		for _, obs := range s.observers {
			obs.OnEnrollmentConfirmed(enrollment)
		}
		return enrollment, nil
	}
	enrollment.Status = "WAITLISTED"
	s.store(enrollment)
	s.waitlists[sectionID] = append(s.waitlists[sectionID], enrollment)
	for _, obs := range s.observers {
		obs.OnWaitlisted(enrollment)
	}
	return enrollment, nil
}

func (s *CourseRegistrationService) DropEnrollment(enrollmentID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	enrollment, ok := s.enrollments[enrollmentID]
	if !ok || enrollment.Status == "DROPPED" {
		return &InvalidEnrollmentException{"Unknown or already-dropped enrollment: " + enrollmentID}
	}
	sectionID := enrollment.SectionID
	if enrollment.Status == "WAITLISTED" {
		queue := s.waitlists[sectionID]
		for i, e := range queue {
			if e == enrollment {
				s.waitlists[sectionID] = append(queue[:i:i], queue[i+1:]...)
				break
			}
		}
		enrollment.Status = "DROPPED"
		for _, obs := range s.observers {
			obs.OnEnrollmentDropped(enrollment)
		}
		return nil
	}
	enrollment.Status = "DROPPED"
	for _, obs := range s.observers {
		obs.OnEnrollmentDropped(enrollment)
	}
	queue := s.waitlists[sectionID]
	if len(queue) > 0 {
		promoted := queue[0]
		s.waitlists[sectionID] = queue[1:]
		promoted.Status = "CONFIRMED"
		for _, obs := range s.observers {
			obs.OnWaitlistPromoted(promoted)
		}
	}
	return nil
}

func main() {
	service := NewCourseRegistrationService(PrerequisiteAndScheduleEligibilityStrategy{})
	service.AddObserver(ConsoleEnrollmentObserver{})

	service.AddCourse(NewCourse("CS101", "Intro to Programming", ""))
	service.AddCourse(NewCourse("CS201", "Data Structures", "CS101"))

	factory := &SectionFactory{}
	sec1 := factory.CreateSections("CS101", 1, 1, "MONDAY", 9, 10)[0]
	sec2 := factory.CreateSections("CS201", 1, 1, "MONDAY", 9, 10)[0]
	sec3 := factory.CreateSections("CS201", 1, 1, "WEDNESDAY", 9, 10)[0]
	service.AddSection(sec1)
	service.AddSection(sec2)
	service.AddSection(sec3)

	service.AddStudent(NewStudent("Alice", "Alice"))
	service.AddStudent(NewStudent("Bob", "Bob"))
	service.MarkCourseCompleted("Bob", "CS101")

	service.Enroll("Alice", sec1.SectionID)

	if _, err := service.Enroll("Alice", sec2.SectionID); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	service.MarkCourseCompleted("Alice", "CS101")

	if _, err := service.Enroll("Alice", sec2.SectionID); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	e3, _ := service.Enroll("Alice", sec3.SectionID)
	service.Enroll("Bob", sec3.SectionID)

	service.DropEnrollment(e3.EnrollmentID)
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/registration/
  Course.java
  Section.java
  SectionFactory.java
  EnrollmentEligibilityStrategy.java
  PrerequisiteAndScheduleEligibilityStrategy.java
  Student.java
  Enrollment.java
  EnrollmentObserver.java
  ConsoleEnrollmentObserver.java
  CourseRegistrationService.java
  exceptions/
    EnrollmentNotEligibleException.java
    SectionFullException.java
    InvalidEnrollmentException.java
  Main.java
```

**python**

```python
registration/
  __init__.py
  course.py
  section.py
  section_factory.py
  eligibility_strategy.py
  student.py
  enrollment.py
  enrollment_observer.py
  exceptions.py
  course_registration_service.py
  main.py
```

**cpp**

```cpp
registration/
  include/
    Course.h
    Section.h
    SectionFactory.h
    EnrollmentEligibilityStrategy.h
    Student.h
    Enrollment.h
    EnrollmentObserver.h
    Exceptions.h
    CourseRegistrationService.h
  src/
    SectionFactory.cpp
    PrerequisiteAndScheduleEligibilityStrategy.cpp
    CourseRegistrationService.cpp
    main.cpp
```

**csharp**

```csharp
registration/
  Course.cs
  Section.cs
  SectionFactory.cs
  EligibilityStrategy.cs
  Student.cs
  Enrollment.cs
  EnrollmentObserver.cs
  Exceptions.cs
  CourseRegistrationService.cs
  Program.cs
```

**go**

```go
registration/
  course.go
  section.go
  section_factory.go
  eligibility_strategy.go
  student.go
  enrollment.go
  enrollment_observer.go
  exceptions.go
  course_registration_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/registration/
              Course.java
              Section.java
              SectionFactory.java
              EnrollmentEligibilityStrategy.java
              PrerequisiteAndScheduleEligibilityStrategy.java
              Student.java
              Enrollment.java
              EnrollmentObserver.java
              ConsoleEnrollmentObserver.java
              CourseRegistrationService.java
              exceptions/
                EnrollmentNotEligibleException.java
                SectionFullException.java
                InvalidEnrollmentException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why is eligibility a single strategy checking two rules rather than two separate strategies? Because both rules must both pass together for one enrollment attempt, so a single composed check keeps the short-circuit order (cheap prerequisite check before the more expensive schedule scan) explicit and simple; a chain-of-responsibility of individual rule objects is a reasonable alternative if the rule set grows large.
- Why does Section.overlaps use a strict less-than on both sides? So that back-to-back sections (one ending exactly when another begins) are correctly treated as non-conflicting.
- How would you support a student enrolled in overlapping sections across different terms? Scope currentSectionsFor to only the active term's confirmed enrollments.

---

## Trade-offs & Alternative Designs

- **Single direct prerequisite vs recursive chain:** a single direct prerequisite is simple to check and reason about, at the cost of not enforcing multi-level chains automatically; a production registrar would likely need to walk the full chain.
- **Eligibility rechecked only at initial enrollment vs also at promotion:** skipping the recheck at promotion time keeps the drop path simple and fast, at the cost of theoretically promoting a student into a now-conflicting schedule; re-checking at promotion trades simplicity for correctness.
- **Unbounded waitlist vs bounded overbooking waitlist:** unbounded matches how most universities actually run registration (no cap on how many students can wait), unlike Airline Management System's bounded overbooking limit which reflects a physically constrained aircraft.

---

## Production Considerations & Best Practices

- Persist courses, sections, students, and enrollments in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit enrollment/waitlist/drop events to a message queue so downstream systems (billing, transcripts, notifications) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to enroll so retried network requests cannot create duplicate enrollments.
- Expose metrics on waitlist length per section to help academic departments plan additional section capacity ahead of the next term.
