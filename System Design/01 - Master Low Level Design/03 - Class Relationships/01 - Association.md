# Association

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/association

In the real world, everything is connected.

- A chef cooks in a kitchen.
- A pilot flies a plane.
- A customer places an order.

**Nothing works alone**. Every object has a relationship with something else, and those relationships define how the real world actually functions.

When we design software using Object-Oriented Programming, our goal is to reflect this reality where objects don't just exist, they **communicate, collaborate, and depend on each other** to get things done.

So how do we represent these connections between objects in code?

In this chapter, we will explore the most fundamental and common of these relationships: **Association.**

****

---

## 1. What is Association?

Association is a relationship between two classes where one object needs to interact with another to get its work done.

Think of it this way:

> "I can't do my job without you."

A `Customer` needs an `Order` to buy something. A `Driver` needs a `Car` to drive somewhere. Neither object is creating the other they simply know about each other and work together when needed.

**Real-World Analogy**

Think of a Doctor and a Patient.

- A doctor treats multiple patients.
- A patient visits a doctor for treatment.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768408-96edb270.png

- A doctor can still exist without any patients.
- A patient can still exist without a specific doctor.

This is association in its simplest form:

- The relationship exists between them.
- But neither one owns the other.
- They live and operate completely independently.

---

## 2. Key Characteristics of Association

**"Has-a" or "Uses-a" relationship** A `Doctor` has `Patients`. A `Driver` uses a `Car`. One object simply knows about and works with another.

**Objects live independently** Remove the doctor and the patient still exists. Remove the patient and the doctor still exists. Neither one depends on the other to survive.

**Can go one way or both ways** Sometimes only one object knows about the other a `Customer` knows about their `Order`but the `Order` doesn't need to know about the `Customer`. Other times both know about each other. This is what we call directionality.

**Can have different quantities** One doctor can treat many patients. One student can enroll in many courses. One person can own one passport. These different quantities are what we call multiplicity.

---

## 3. UML Representation

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768507-c9fee34d.jpg

Lines and Arrows**

- **Solid line ( --- )** A connection exists between two classes. Example: `Doctor --- Patient`
- **Arrowhead ( → )** One class knows about the other but not the other way around. Example: `Customer → Order`
- **No arrowhead** Both classes know about each other. Example: `Driver --- Car`

**Multiplicity (How Many)**

- **`1`** Exactly one must exist. Each `Employee` has one `Salary`
- **`0..1`** Optional, may or may not exist. A `Student` may have a `Scholarship`
- **`*`** Zero or more. A `Hospital` can have many `Doctors`
- **`1..*`** At least one must exist. Each `Restaurant` has one or more `Chefs`
- **`0..*`** Explicitly zero or more. A `Customer` can place zero or more `Orders`
- **`m..n`**  A specific range. A `Team` must have `3..11` Players

**Visibility (Who Can Access)**

- **`+`**  Public. `+getName()` is accessible from anywhere
- **`-`** Private. `-balance` is hidden inside the class only
- **`#`** Protected. `#id` is accessible only by subclasses
- **`~`** Package. `~process()` is accessible within the same package only

**Multiplicity **tells you how many objects of one class can be linked to objects of another `class`. It is written at each end of the connection line in a UML diagram.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768649-c81768d3.png

The **solid line** is the building block of every relationship in UML. What you attach to its ends determines what kind of relationship you are looking at:

- **Line only** a plain association. Two classes that know about each other. Add an arrowhead for direction, add numbers for quantity.
- **Line + hollow triangle** inheritance. A child class extending a parent `class`.
- **Line + hollow diamond** aggregation. One class holds a reference to another but both exist independently.
- **Line + filled diamond** composition. One class fully owns another. If the owner is destroyed the other goes with it.

Every relationship in OOP starts with that same solid line the symbols just tell you how deep that relationship goes.

---

## 4. Types of Association

Associations between classes can vary depending on how objects are connected and which direction information flows.

Every association is defined by two simple questions:

- **Directionality: Who knows about whom?** Does one class know about the other, or do both know about each other?
- **Multiplicity: How many objects are connected?** Is it one to one, one to many, or many to many?

These two questions define every association in your system.

#### 1. Based on Direction (Directionality)

Every association has a direction. It answers one simple question which class knows about the other?

Sometimes only one class is aware of the other. Sometimes both are. This is what directionality is all about it tells you who holds the reference and who can initiate the interaction.

##### a. Unidirectional Association

In a unidirectional association, only one class knows about the other. The class being referenced has no idea who is using it.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768735-42f79eab.png

A`Doctor`knows about the`Patient`and can access their details. But the`Patient`has no idea which doctor is treating them.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Patient patient = new Patient();
        patient.name = "Rahul";
        patient.illness = "Fever";

        Doctor doctor = new Doctor(patient);
        doctor.treat();
    }
}

class Patient {
    String name;
    String illness;
}

class Doctor {
    private Patient patient;

    public Doctor(Patient patient) {
        this.patient = patient;
    }

    public void treat() {
        System.out.println("Treating " + patient.name
            + " for " + patient.illness);
    }
}

```

**python**

```python
class Patient:
    def __init__(self):
        self.name = ""
        self.illness = ""


class Doctor:
    def __init__(self, patient):
        self._patient = patient

    def treat(self):
        print("Treating " + self._patient.name
              + " for " + self._patient.illness)


def main():
    patient = Patient()
    patient.name = "Rahul"
    patient.illness = "Fever"

    doctor = Doctor(patient)
    doctor.treat()


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Patient {
public:
    string name;
    string illness;
};

class Doctor {
private:
    Patient* patient;

public:
    Doctor(Patient* patient) {
        this->patient = patient;
    }

    void treat() {
        cout << "Treating " << patient->name
             << " for " << patient->illness << endl;
    }
};

int main() {
    Patient patient;
    patient.name = "Rahul";
    patient.illness = "Fever";

    Doctor doctor(&patient);
    doctor.treat();

    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Patient patient = new Patient();
        patient.Name = "Rahul";
        patient.Illness = "Fever";

        Doctor doctor = new Doctor(patient);
        doctor.Treat();
    }
}

class Patient
{
    public string Name;
    public string Illness;
}

class Doctor
{
    private Patient patient;

    public Doctor(Patient patient)
    {
        this.patient = patient;
    }

    public void Treat()
    {
        Console.WriteLine("Treating " + patient.Name
            + " for " + patient.Illness);
    }
}

```

**go**

```go
package main

import "fmt"

type Patient struct {
	name    string
	illness string
}

type Doctor struct {
	patient *Patient
}

func NewDoctor(patient *Patient) *Doctor {
	return &Doctor{patient: patient}
}

func (d *Doctor) treat() {
	fmt.Println("Treating " + d.patient.name +
		" for " + d.patient.illness)
}

func main() {
	patient := &Patient{}
	patient.name = "Rahul"
	patient.illness = "Fever"

	doctor := NewDoctor(patient)
	doctor.treat()
}

```

`Doctor`holds a reference to`Patient`and uses it.`Patient`has no reference back it doesn't know or care who is treating it. That's unidirectional association.

##### b. Bidirectional Association

In a **bidirectional association**, both classes are aware of each other. Each class holds a reference to the other, enabling **two-way communication**.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768889-7242cd13.png

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Doctor doctor = new Doctor();
        doctor.name = "Dr. Mehta";

        Patient rahul = new Patient();
        rahul.name = "Rahul";
        Patient priya = new Patient();
        priya.name = "Priya";

        doctor.addPatient(rahul);
        doctor.addPatient(priya);

        System.out.println(doctor.name + " is treating " + doctor.patients.size() + " patients");
        for (Patient p : doctor.patients) {
            System.out.println("  - " + p.name + " is treated by " + p.doctor.name);
        }
    }
}

class Patient {
    String name;
    Doctor doctor;
}

class Doctor {
    String name;
    List<Patient> patients = new ArrayList<>();

    public void addPatient(Patient patient) {
        patients.add(patient);
        patient.doctor = this;
    }
}

```

**python**

```python
class Patient:
    def __init__(self):
        self.name = ""
        self.doctor = None


class Doctor:
    def __init__(self):
        self.name = ""
        self.patients = []

    def addPatient(self, patient):
        self.patients.append(patient)
        patient.doctor = self


def main():
    doctor = Doctor()
    doctor.name = "Dr. Mehta"

    rahul = Patient()
    rahul.name = "Rahul"
    priya = Patient()
    priya.name = "Priya"

    doctor.addPatient(rahul)
    doctor.addPatient(priya)

    print(doctor.name + " is treating " + str(len(doctor.patients)) + " patients")
    for p in doctor.patients:
        print("  - " + p.name + " is treated by " + p.doctor.name)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Doctor;

class Patient {
public:
    string name;
    Doctor* doctor = nullptr;
};

class Doctor {
public:
    string name;
    vector<Patient*> patients;

    void addPatient(Patient* patient) {
        patients.push_back(patient);
        patient->doctor = this;
    }
};

int main() {
    Doctor doctor;
    doctor.name = "Dr. Mehta";

    Patient rahul;
    rahul.name = "Rahul";
    Patient priya;
    priya.name = "Priya";

    doctor.addPatient(&rahul);
    doctor.addPatient(&priya);

    cout << doctor.name << " is treating " << doctor.patients.size() << " patients" << endl;
    for (Patient* p : doctor.patients) {
        cout << "  - " << p->name << " is treated by " << p->doctor->name << endl;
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
        Doctor doctor = new Doctor();
        doctor.Name = "Dr. Mehta";

        Patient rahul = new Patient();
        rahul.Name = "Rahul";
        Patient priya = new Patient();
        priya.Name = "Priya";

        doctor.AddPatient(rahul);
        doctor.AddPatient(priya);

        Console.WriteLine(doctor.Name + " is treating " + doctor.Patients.Count + " patients");
        foreach (Patient p in doctor.Patients)
        {
            Console.WriteLine("  - " + p.Name + " is treated by " + p.Doctor.Name);
        }
    }
}

class Patient
{
    public string Name;
    public Doctor Doctor;
}

class Doctor
{
    public string Name;
    public List<Patient> Patients = new List<Patient>();

    public void AddPatient(Patient patient)
    {
        Patients.Add(patient);
        patient.Doctor = this;
    }
}

```

**go**

```go
package main

import "fmt"

type Patient struct {
	name   string
	doctor *Doctor
}

type Doctor struct {
	name     string
	patients []*Patient
}

func (d *Doctor) addPatient(patient *Patient) {
	d.patients = append(d.patients, patient)
	patient.doctor = d
}

func main() {
	doctor := &Doctor{}
	doctor.name = "Dr. Mehta"

	rahul := &Patient{}
	rahul.name = "Rahul"
	priya := &Patient{}
	priya.name = "Priya"

	doctor.addPatient(rahul)
	doctor.addPatient(priya)

	fmt.Printf("%s is treating %d patients\n", doctor.name, len(doctor.patients))
	for _, p := range doctor.patients {
		fmt.Println("  - " + p.name + " is treated by " + p.doctor.name)
	}
}

```

`addPatient()` updates both sides at once the doctor gets the patient and the patient gets the doctor. Both stay in sync.

Bidirectional associations are more complex than unidirectional. Always keep both sides synchronized otherwise one side will have stale or missing data. Use them only when both sides truly need to know about each other.

> Bidirectional associations are more work to maintain. If you update one side and forget the other, your objects go out of sync.   
> Keep it simple only use bidirectional when both sides absolutely need to know about each other. If only one side needs the reference, stick with unidirectional.

#### 2. Based on Multiplicity

Multiplicity answers one simple question how many?

How many objects on one side can connect to how many objects on the other side? It defines the quantity of the relationship between two classes.

##### a. One-to-One Association

Each object of one class is linked to exactly one object of the other `class`.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245768985-2abad180.png

**java**

```java
public class Main {
    public static void main(String[] args) {
        Doctor doctor = new Doctor();
        doctor.name = "Dr. Mehta";

        MedicalLicense license = new MedicalLicense();
        license.licenseNumber = "MED-1024";

        doctor.setLicense(license);

        System.out.println(doctor.name + " holds license " + doctor.license.licenseNumber);
        System.out.println("License " + license.licenseNumber + " belongs to " + license.doctor.name);
    }
}

class MedicalLicense {
    String licenseNumber;
    Doctor doctor;
}

class Doctor {
    String name;
    MedicalLicense license;

    public void setLicense(MedicalLicense license) {
        this.license = license;
        license.doctor = this;
    }
}

```

**python**

```python
class MedicalLicense:
    def __init__(self):
        self.licenseNumber = ""
        self.doctor = None


class Doctor:
    def __init__(self):
        self.name = ""
        self.license = None

    def setLicense(self, license):
        self.license = license
        license.doctor = self


def main():
    doctor = Doctor()
    doctor.name = "Dr. Mehta"

    license = MedicalLicense()
    license.licenseNumber = "MED-1024"

    doctor.setLicense(license)

    print(doctor.name + " holds license " + doctor.license.licenseNumber)
    print("License " + license.licenseNumber + " belongs to " + license.doctor.name)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Doctor;

class MedicalLicense {
public:
    string licenseNumber;
    Doctor* doctor = nullptr;
};

class Doctor {
public:
    string name;
    MedicalLicense* license = nullptr;

    void setLicense(MedicalLicense* license) {
        this->license = license;
        license->doctor = this;
    }
};

int main() {
    Doctor doctor;
    doctor.name = "Dr. Mehta";

    MedicalLicense license;
    license.licenseNumber = "MED-1024";

    doctor.setLicense(&license);

    cout << doctor.name << " holds license " << doctor.license->licenseNumber << endl;
    cout << "License " << license.licenseNumber << " belongs to " << license.doctor->name << endl;

    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Doctor doctor = new Doctor();
        doctor.Name = "Dr. Mehta";

        MedicalLicense license = new MedicalLicense();
        license.LicenseNumber = "MED-1024";

        doctor.SetLicense(license);

        Console.WriteLine(doctor.Name + " holds license " + doctor.License.LicenseNumber);
        Console.WriteLine("License " + license.LicenseNumber + " belongs to " + license.Doctor.Name);
    }
}

class MedicalLicense
{
    public string LicenseNumber;
    public Doctor Doctor;
}

class Doctor
{
    public string Name;
    public MedicalLicense License;

    public void SetLicense(MedicalLicense license)
    {
        this.License = license;
        license.Doctor = this;
    }
}

```

**go**

```go
package main

import "fmt"

type MedicalLicense struct {
	licenseNumber string
	doctor        *Doctor
}

type Doctor struct {
	name    string
	license *MedicalLicense
}

func (d *Doctor) setLicense(license *MedicalLicense) {
	d.license = license
	license.doctor = d
}

func main() {
	doctor := &Doctor{}
	doctor.name = "Dr. Mehta"

	license := &MedicalLicense{}
	license.licenseNumber = "MED-1024"

	doctor.setLicense(license)

	fmt.Println(doctor.name + " holds license " + doctor.license.licenseNumber)
	fmt.Println("License " + license.licenseNumber + " belongs to " + license.doctor.name)
}

```

A `Doctor` handles treating patients while a `MedicalLicense` handles credentials and validity. They are tightly paired but kept separate because each has its own responsibility.

One-to-one associations make sense when two objects always belong together but serve different purposes. If you find that both objects are always created, updated, and deleted together with no independent use that's a sign they might just belong as a single `class`.

##### b. One-to-Many Association

One object is linked to multiple objects of another `class`. This is one of the most common patterns in software design.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245769083-e0ea9d1c.png

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Doctor doctor = new Doctor();
        doctor.name = "Dr. Mehta";

        Patient rahul = new Patient();
        rahul.name = "Rahul";
        Patient priya = new Patient();
        priya.name = "Priya";
        Patient aman = new Patient();
        aman.name = "Aman";

        doctor.addPatient(rahul);
        doctor.addPatient(priya);
        doctor.addPatient(aman);

        System.out.println(doctor.name + " has " + doctor.patients.size() + " patients");
        for (Patient p : doctor.patients) {
            System.out.println("  - " + p.name + " is treated by " + p.doctor.name);
        }
    }
}

class Patient {
    String name;
    Doctor doctor;
}

class Doctor {
    String name;
    List<Patient> patients = new ArrayList<>();

    public void addPatient(Patient patient) {
        patients.add(patient);
        patient.doctor = this;
    }
}

```

**python**

```python
class Patient:
    def __init__(self):
        self.name = ""
        self.doctor = None


class Doctor:
    def __init__(self):
        self.name = ""
        self.patients = []

    def addPatient(self, patient):
        self.patients.append(patient)
        patient.doctor = self


def main():
    doctor = Doctor()
    doctor.name = "Dr. Mehta"

    rahul = Patient()
    rahul.name = "Rahul"
    priya = Patient()
    priya.name = "Priya"
    aman = Patient()
    aman.name = "Aman"

    doctor.addPatient(rahul)
    doctor.addPatient(priya)
    doctor.addPatient(aman)

    print(doctor.name + " has " + str(len(doctor.patients)) + " patients")
    for p in doctor.patients:
        print("  - " + p.name + " is treated by " + p.doctor.name)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Doctor;

class Patient {
public:
    string name;
    Doctor* doctor = nullptr;
};

class Doctor {
public:
    string name;
    vector<Patient*> patients;

    void addPatient(Patient* patient) {
        patients.push_back(patient);
        patient->doctor = this;
    }
};

int main() {
    Doctor doctor;
    doctor.name = "Dr. Mehta";

    Patient rahul;
    rahul.name = "Rahul";
    Patient priya;
    priya.name = "Priya";
    Patient aman;
    aman.name = "Aman";

    doctor.addPatient(&rahul);
    doctor.addPatient(&priya);
    doctor.addPatient(&aman);

    cout << doctor.name << " has " << doctor.patients.size() << " patients" << endl;
    for (Patient* p : doctor.patients) {
        cout << "  - " << p->name << " is treated by " << p->doctor->name << endl;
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
        Doctor doctor = new Doctor();
        doctor.Name = "Dr. Mehta";

        Patient rahul = new Patient();
        rahul.Name = "Rahul";
        Patient priya = new Patient();
        priya.Name = "Priya";
        Patient aman = new Patient();
        aman.Name = "Aman";

        doctor.AddPatient(rahul);
        doctor.AddPatient(priya);
        doctor.AddPatient(aman);

        Console.WriteLine(doctor.Name + " has " + doctor.Patients.Count + " patients");
        foreach (Patient p in doctor.Patients)
        {
            Console.WriteLine("  - " + p.Name + " is treated by " + p.Doctor.Name);
        }
    }
}

class Patient
{
    public string Name;
    public Doctor Doctor;
}

class Doctor
{
    public string Name;
    public List<Patient> Patients = new List<Patient>();

    public void AddPatient(Patient patient)
    {
        Patients.Add(patient);
        patient.Doctor = this;
    }
}

```

**go**

```go
package main

import "fmt"

type Patient struct {
	name   string
	doctor *Doctor
}

type Doctor struct {
	name     string
	patients []*Patient
}

func (d *Doctor) addPatient(patient *Patient) {
	d.patients = append(d.patients, patient)
	patient.doctor = d
}

func main() {
	doctor := &Doctor{}
	doctor.name = "Dr. Mehta"

	rahul := &Patient{}
	rahul.name = "Rahul"
	priya := &Patient{}
	priya.name = "Priya"
	aman := &Patient{}
	aman.name = "Aman"

	doctor.addPatient(rahul)
	doctor.addPatient(priya)
	doctor.addPatient(aman)

	fmt.Printf("%s has %d patients\n", doctor.name, len(doctor.patients))
	for _, p := range doctor.patients {
		fmt.Println("  - " + p.name + " is treated by " + p.doctor.name)
	}
}

```

The`Doctor`holds a list of all their patients. Each`Patient`holds a reference back to their doctor. One side has many, the other has one that's a one-to-many association.

##### c. Many-to-Many Association

Multiple objects from one class are associated with multiple objects from another `class`. Common in enrollments, memberships, or tagging systems.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245769196-d2a6d9b2.png

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Doctor mehta = new Doctor();
        mehta.name = "Dr. Mehta";
        Doctor rao = new Doctor();
        rao.name = "Dr. Rao";

        Hospital city = new Hospital();
        city.name = "City Hospital";
        Hospital sunrise = new Hospital();
        sunrise.name = "Sunrise Hospital";

        mehta.joinHospital(city);
        mehta.joinHospital(sunrise);
        sunrise.addDoctor(rao);
        sunrise.addDoctor(mehta);

        for (Doctor d : new Doctor[] { mehta, rao }) {
            System.out.println(d.name + " works at:");
            for (Hospital h : d.hospitals) {
                System.out.println("  - " + h.name);
            }
        }
        for (Hospital h : new Hospital[] { city, sunrise }) {
            System.out.println(h.name + " has:");
            for (Doctor d : h.doctors) {
                System.out.println("  - " + d.name);
            }
        }
    }
}

class Doctor {
    String name;
    List<Hospital> hospitals = new ArrayList<>();

    public void joinHospital(Hospital hospital) {
        if (!hospitals.contains(hospital)) {
            hospitals.add(hospital);
            hospital.addDoctor(this);
        }
    }
}

class Hospital {
    String name;
    List<Doctor> doctors = new ArrayList<>();

    public void addDoctor(Doctor doctor) {
        if (!doctors.contains(doctor)) {
            doctors.add(doctor);
            doctor.joinHospital(this);
        }
    }
}

```

**python**

```python
class Doctor:
    def __init__(self):
        self.name = ""
        self.hospitals = []

    def joinHospital(self, hospital):
        if hospital not in self.hospitals:
            self.hospitals.append(hospital)
            hospital.addDoctor(self)


class Hospital:
    def __init__(self):
        self.name = ""
        self.doctors = []

    def addDoctor(self, doctor):
        if doctor not in self.doctors:
            self.doctors.append(doctor)
            doctor.joinHospital(self)


def main():
    mehta = Doctor()
    mehta.name = "Dr. Mehta"
    rao = Doctor()
    rao.name = "Dr. Rao"

    city = Hospital()
    city.name = "City Hospital"
    sunrise = Hospital()
    sunrise.name = "Sunrise Hospital"

    mehta.joinHospital(city)
    mehta.joinHospital(sunrise)
    sunrise.addDoctor(rao)
    sunrise.addDoctor(mehta)

    for d in [mehta, rao]:
        print(d.name + " works at:")
        for h in d.hospitals:
            print("  - " + h.name)
    for h in [city, sunrise]:
        print(h.name + " has:")
        for d in h.doctors:
            print("  - " + d.name)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

class Hospital;

class Doctor {
public:
    string name;
    vector<Hospital*> hospitals;

    void joinHospital(Hospital* hospital);
};

class Hospital {
public:
    string name;
    vector<Doctor*> doctors;

    void addDoctor(Doctor* doctor) {
        if (find(doctors.begin(), doctors.end(), doctor) == doctors.end()) {
            doctors.push_back(doctor);
            doctor->joinHospital(this);
        }
    }
};

void Doctor::joinHospital(Hospital* hospital) {
    if (find(hospitals.begin(), hospitals.end(), hospital) == hospitals.end()) {
        hospitals.push_back(hospital);
        hospital->addDoctor(this);
    }
}

int main() {
    Doctor mehta;
    mehta.name = "Dr. Mehta";
    Doctor rao;
    rao.name = "Dr. Rao";

    Hospital city;
    city.name = "City Hospital";
    Hospital sunrise;
    sunrise.name = "Sunrise Hospital";

    mehta.joinHospital(&city);
    mehta.joinHospital(&sunrise);
    sunrise.addDoctor(&rao);
    sunrise.addDoctor(&mehta);

    for (Doctor* d : {&mehta, &rao}) {
        cout << d->name << " works at:" << endl;
        for (Hospital* h : d->hospitals) {
            cout << "  - " << h->name << endl;
        }
    }
    for (Hospital* h : {&city, &sunrise}) {
        cout << h->name << " has:" << endl;
        for (Doctor* d : h->doctors) {
            cout << "  - " << d->name << endl;
        }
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
        Doctor mehta = new Doctor();
        mehta.Name = "Dr. Mehta";
        Doctor rao = new Doctor();
        rao.Name = "Dr. Rao";

        Hospital city = new Hospital();
        city.Name = "City Hospital";
        Hospital sunrise = new Hospital();
        sunrise.Name = "Sunrise Hospital";

        mehta.JoinHospital(city);
        mehta.JoinHospital(sunrise);
        sunrise.AddDoctor(rao);
        sunrise.AddDoctor(mehta);

        foreach (Doctor d in new Doctor[] { mehta, rao })
        {
            Console.WriteLine(d.Name + " works at:");
            foreach (Hospital h in d.Hospitals)
            {
                Console.WriteLine("  - " + h.Name);
            }
        }
        foreach (Hospital h in new Hospital[] { city, sunrise })
        {
            Console.WriteLine(h.Name + " has:");
            foreach (Doctor d in h.Doctors)
            {
                Console.WriteLine("  - " + d.Name);
            }
        }
    }
}

class Doctor
{
    public string Name;
    public List<Hospital> Hospitals = new List<Hospital>();

    public void JoinHospital(Hospital hospital)
    {
        if (!Hospitals.Contains(hospital))
        {
            Hospitals.Add(hospital);
            hospital.AddDoctor(this);
        }
    }
}

class Hospital
{
    public string Name;
    public List<Doctor> Doctors = new List<Doctor>();

    public void AddDoctor(Doctor doctor)
    {
        if (!Doctors.Contains(doctor))
        {
            Doctors.Add(doctor);
            doctor.JoinHospital(this);
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Doctor struct {
	name      string
	hospitals []*Hospital
}

type Hospital struct {
	name    string
	doctors []*Doctor
}

func (d *Doctor) joinHospital(hospital *Hospital) {
	for _, h := range d.hospitals {
		if h == hospital {
			return
		}
	}
	d.hospitals = append(d.hospitals, hospital)
	hospital.addDoctor(d)
}

func (h *Hospital) addDoctor(doctor *Doctor) {
	for _, d := range h.doctors {
		if d == doctor {
			return
		}
	}
	h.doctors = append(h.doctors, doctor)
	doctor.joinHospital(h)
}

func main() {
	mehta := &Doctor{name: "Dr. Mehta"}
	rao := &Doctor{name: "Dr. Rao"}

	city := &Hospital{name: "City Hospital"}
	sunrise := &Hospital{name: "Sunrise Hospital"}

	mehta.joinHospital(city)
	mehta.joinHospital(sunrise)
	sunrise.addDoctor(rao)
	sunrise.addDoctor(mehta)

	for _, d := range []*Doctor{mehta, rao} {
		fmt.Println(d.name + " works at:")
		for _, h := range d.hospitals {
			fmt.Println("  - " + h.name)
		}
	}
	for _, h := range []*Hospital{city, sunrise} {
		fmt.Println(h.name + " has:")
		for _, d := range h.doctors {
			fmt.Println("  - " + d.name)
		}
	}
}

```

Notice the `contains` check in both methods. Without it, calling `doctor.joinHospital()` would trigger `hospital.addDoctor()` which would trigger `doctor.joinHospital()` again creating an infinite loop. The check breaks the cycle.

Many-to-many associations are always bidirectional and require careful synchronization. Both sides must always stay in sync use helper methods that update both sides at the same time.

---

## 5. Example: University Enrollment System

Let's build a system that combines multiple association types in a realistic domain. A university manages professors, students, classrooms, and enrollments. The relationships between these entities demonstrate unidirectional, bidirectional, one-to-many, and many-to-many associations working together.

Here's how the classes connect:

- `Enrollment` holds a reference to a `Classroom` (unidirectional the classroom doesn't know about its enrollments)
- `Professor` has a list of `Enrollment` objects and each `Enrollment` points back to its `Professor` (bidirectional one-to-many)
- `Student` has a list of `Enrollment` objects and each `Enrollment` points back to its `Student` (bidirectional one-to-many)
- `Professor` and `Student` are connected many-to-many through `Enrollment` as an intermediary. A professor teaches many students and a student can have many professors but they don't reference each other directly.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245769399-d345121b.png

#### Step 1: Build the Classroom Class

Simple and clean. Just a location. No knowledge of any enrollments.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Classroom room = new Classroom("A101", 30);
        System.out.println("Room " + room.getRoomCode() + " seats " + room.getCapacity() + " students");
    }
}

class Classroom {
    private String roomCode;
    private int capacity;

    public Classroom(String roomCode, int capacity) {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public String getRoomCode() { return roomCode; }
    public int getCapacity() { return capacity; }
}

```

**python**

```python
class Classroom:
    def __init__(self, room_code, capacity):
        self._room_code = room_code
        self._capacity = capacity

    def getRoomCode(self):
        return self._room_code

    def getCapacity(self):
        return self._capacity


def main():
    room = Classroom("A101", 30)
    print("Room " + room.getRoomCode() + " seats " + str(room.getCapacity()) + " students")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Classroom {
private:
    string roomCode;
    int capacity;

public:
    Classroom(string roomCode, int capacity) {
        this->roomCode = roomCode;
        this->capacity = capacity;
    }

    string getRoomCode() { return roomCode; }
    int getCapacity() { return capacity; }
};

int main() {
    Classroom room("A101", 30);
    cout << "Room " << room.getRoomCode() << " seats " << room.getCapacity() << " students" << endl;

    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Classroom room = new Classroom("A101", 30);
        Console.WriteLine("Room " + room.GetRoomCode() + " seats " + room.GetCapacity() + " students");
    }
}

class Classroom
{
    private string roomCode;
    private int capacity;

    public Classroom(string roomCode, int capacity)
    {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public string GetRoomCode() { return roomCode; }
    public int GetCapacity() { return capacity; }
}

```

**go**

```go
package main

import "fmt"

type Classroom struct {
	roomCode string
	capacity int
}

func NewClassroom(roomCode string, capacity int) *Classroom {
	return &Classroom{roomCode: roomCode, capacity: capacity}
}

func (c *Classroom) getRoomCode() string {
	return c.roomCode
}

func (c *Classroom) getCapacity() int {
	return c.capacity
}

func main() {
	room := NewClassroom("A101", 30)
	fmt.Printf("Room %s seats %d students\n", room.getRoomCode(), room.getCapacity())
}

```

#### Step 2: Build the Enrollment Class

The heart of the system. Connects a `Professor`, a `Student`, and a `Classroom` together. When created it automatically registers itself with both the professor and the student.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import static java.util.stream.Collectors.toList;

public class Main {
    public static void main(String[] args) {
        Professor profJohn = new Professor("Prof. John", "Mathematics");

        Student alice = new Student("Alice");

        Classroom roomA101 = new Classroom("A101", 30);

        Enrollment enrollment = new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");

        System.out.println(enrollment.getProfessor().getName() + " teaches "
            + enrollment.getStudent().getName() + " in Room "
            + enrollment.getClassroom().getRoomCode() + " on "
            + enrollment.getSchedule());
        System.out.println(profJohn.getName() + " has " + profJohn.getEnrollments().size() + " enrollment");
        System.out.println(alice.getName() + " has " + alice.getEnrollments().size() + " enrollment");
    }
}

class Enrollment {
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private String schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, String schedule) {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.addEnrollment(this);
        student.addEnrollment(this);
    }

    public Professor getProfessor() { return professor; }
    public Student getStudent() { return student; }
    public Classroom getClassroom() { return classroom; }
    public String getSchedule() { return schedule; }
}

class Classroom {
    private String roomCode;
    private int capacity;

    public Classroom(String roomCode, int capacity) {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public String getRoomCode() { return roomCode; }
    public int getCapacity() { return capacity; }
}

class Professor {
    private String name;
    private String subject;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Professor(String name, String subject) {
        this.name = name;
        this.subject = subject;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Student> getStudents() {
        return enrollments.stream()
            .map(Enrollment::getStudent)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public String getSubject() { return subject; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

class Student {
    private String name;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Professor> getProfessors() {
        return enrollments.stream()
            .map(Enrollment::getProfessor)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

```

**python**

```python
class Enrollment:
    def __init__(self, professor, student, classroom, schedule):
        self._professor = professor
        self._student = student
        self._classroom = classroom
        self._schedule = schedule
        professor.addEnrollment(self)
        student.addEnrollment(self)

    def getProfessor(self):
        return self._professor

    def getStudent(self):
        return self._student

    def getClassroom(self):
        return self._classroom

    def getSchedule(self):
        return self._schedule


class Classroom:
    def __init__(self, room_code, capacity):
        self._room_code = room_code
        self._capacity = capacity

    def getRoomCode(self):
        return self._room_code

    def getCapacity(self):
        return self._capacity


class Professor:
    def __init__(self, name, subject):
        self._name = name
        self._subject = subject
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getStudents(self):
        result = []
        for e in self._enrollments:
            student = e.getStudent()
            if student not in result:
                result.append(student)
        return result

    def getName(self):
        return self._name

    def getSubject(self):
        return self._subject

    def getEnrollments(self):
        return self._enrollments


class Student:
    def __init__(self, name):
        self._name = name
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getProfessors(self):
        result = []
        for e in self._enrollments:
            professor = e.getProfessor()
            if professor not in result:
                result.append(professor)
        return result

    def getName(self):
        return self._name

    def getEnrollments(self):
        return self._enrollments


def main():
    profJohn = Professor("Prof. John", "Mathematics")

    alice = Student("Alice")

    roomA101 = Classroom("A101", 30)

    enrollment = Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM")

    print(enrollment.getProfessor().getName() + " teaches "
          + enrollment.getStudent().getName() + " in Room "
          + enrollment.getClassroom().getRoomCode() + " on "
          + enrollment.getSchedule())
    print(profJohn.getName() + " has " + str(len(profJohn.getEnrollments())) + " enrollment")
    print(alice.getName() + " has " + str(len(alice.getEnrollments())) + " enrollment")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

class Classroom {
private:
    string roomCode;
    int capacity;

public:
    Classroom(string roomCode, int capacity) {
        this->roomCode = roomCode;
        this->capacity = capacity;
    }

    string getRoomCode() { return roomCode; }
    int getCapacity() { return capacity; }
};

class Professor;
class Student;
class Enrollment;

class Professor {
private:
    string name;
    string subject;
    vector<Enrollment*> enrollments;

public:
    Professor(string name, string subject) {
        this->name = name;
        this->subject = subject;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Student*> getStudents();

    string getName() { return name; }
    string getSubject() { return subject; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Student {
private:
    string name;
    vector<Enrollment*> enrollments;

public:
    Student(string name) {
        this->name = name;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Professor*> getProfessors();

    string getName() { return name; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Enrollment {
private:
    Professor* professor;
    Student* student;
    Classroom* classroom;
    string schedule;

public:
    Enrollment(Professor* professor, Student* student,
               Classroom* classroom, string schedule) {
        this->professor = professor;
        this->student = student;
        this->classroom = classroom;
        this->schedule = schedule;
        professor->addEnrollment(this);
        student->addEnrollment(this);
    }

    Professor* getProfessor() { return professor; }
    Student* getStudent() { return student; }
    Classroom* getClassroom() { return classroom; }
    string getSchedule() { return schedule; }
};

vector<Student*> Professor::getStudents() {
    vector<Student*> result;
    for (Enrollment* e : enrollments) {
        Student* s = e->getStudent();
        if (find(result.begin(), result.end(), s) == result.end()) {
            result.push_back(s);
        }
    }
    return result;
}

vector<Professor*> Student::getProfessors() {
    vector<Professor*> result;
    for (Enrollment* e : enrollments) {
        Professor* p = e->getProfessor();
        if (find(result.begin(), result.end(), p) == result.end()) {
            result.push_back(p);
        }
    }
    return result;
}

int main() {
    Professor* profJohn = new Professor("Prof. John", "Mathematics");

    Student* alice = new Student("Alice");

    Classroom* roomA101 = new Classroom("A101", 30);

    Enrollment* enrollment = new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");

    cout << enrollment->getProfessor()->getName() << " teaches "
         << enrollment->getStudent()->getName() << " in Room "
         << enrollment->getClassroom()->getRoomCode() << " on "
         << enrollment->getSchedule() << endl;
    cout << profJohn->getName() << " has " << profJohn->getEnrollments().size() << " enrollment" << endl;
    cout << alice->getName() << " has " << alice->getEnrollments().size() << " enrollment" << endl;

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        Professor profJohn = new Professor("Prof. John", "Mathematics");

        Student alice = new Student("Alice");

        Classroom roomA101 = new Classroom("A101", 30);

        Enrollment enrollment = new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");

        Console.WriteLine(enrollment.GetProfessor().GetName() + " teaches "
            + enrollment.GetStudent().GetName() + " in Room "
            + enrollment.GetClassroom().GetRoomCode() + " on "
            + enrollment.GetSchedule());
        Console.WriteLine(profJohn.GetName() + " has " + profJohn.GetEnrollments().Count + " enrollment");
        Console.WriteLine(alice.GetName() + " has " + alice.GetEnrollments().Count + " enrollment");
    }
}

class Enrollment
{
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private string schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, string schedule)
    {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.AddEnrollment(this);
        student.AddEnrollment(this);
    }

    public Professor GetProfessor() { return professor; }
    public Student GetStudent() { return student; }
    public Classroom GetClassroom() { return classroom; }
    public string GetSchedule() { return schedule; }
}

class Classroom
{
    private string roomCode;
    private int capacity;

    public Classroom(string roomCode, int capacity)
    {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public string GetRoomCode() { return roomCode; }
    public int GetCapacity() { return capacity; }
}

class Professor
{
    private string name;
    private string subject;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Professor(string name, string subject)
    {
        this.name = name;
        this.subject = subject;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Student> GetStudents()
    {
        return enrollments
            .Select(e => e.GetStudent())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public string GetSubject() { return subject; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

class Student
{
    private string name;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Student(string name)
    {
        this.name = name;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Professor> GetProfessors()
    {
        return enrollments
            .Select(e => e.GetProfessor())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

```

**go**

```go
package main

import "fmt"

type Enrollment struct {
	professor *Professor
	student   *Student
	classroom *Classroom
	schedule  string
}

func NewEnrollment(professor *Professor, student *Student,
	classroom *Classroom, schedule string) *Enrollment {
	e := &Enrollment{
		professor: professor,
		student:   student,
		classroom: classroom,
		schedule:  schedule,
	}
	professor.addEnrollment(e)
	student.addEnrollment(e)
	return e
}

func (e *Enrollment) getProfessor() *Professor {
	return e.professor
}

func (e *Enrollment) getStudent() *Student {
	return e.student
}

func (e *Enrollment) getClassroom() *Classroom {
	return e.classroom
}

func (e *Enrollment) getSchedule() string {
	return e.schedule
}

type Classroom struct {
	roomCode string
	capacity int
}

func NewClassroom(roomCode string, capacity int) *Classroom {
	return &Classroom{roomCode: roomCode, capacity: capacity}
}

func (c *Classroom) getRoomCode() string {
	return c.roomCode
}

func (c *Classroom) getCapacity() int {
	return c.capacity
}

type Professor struct {
	name        string
	subject     string
	enrollments []*Enrollment
}

func NewProfessor(name, subject string) *Professor {
	return &Professor{name: name, subject: subject}
}

func (p *Professor) addEnrollment(enrollment *Enrollment) {
	p.enrollments = append(p.enrollments, enrollment)
}

func (p *Professor) getStudents() []*Student {
	var result []*Student
	seen := make(map[*Student]bool)
	for _, e := range p.enrollments {
		student := e.getStudent()
		if !seen[student] {
			seen[student] = true
			result = append(result, student)
		}
	}
	return result
}

func (p *Professor) getName() string {
	return p.name
}

func (p *Professor) getSubject() string {
	return p.subject
}

func (p *Professor) getEnrollments() []*Enrollment {
	return p.enrollments
}

type Student struct {
	name        string
	enrollments []*Enrollment
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) addEnrollment(enrollment *Enrollment) {
	s.enrollments = append(s.enrollments, enrollment)
}

func (s *Student) getProfessors() []*Professor {
	var result []*Professor
	seen := make(map[*Professor]bool)
	for _, e := range s.enrollments {
		professor := e.getProfessor()
		if !seen[professor] {
			seen[professor] = true
			result = append(result, professor)
		}
	}
	return result
}

func (s *Student) getName() string {
	return s.name
}

func (s *Student) getEnrollments() []*Enrollment {
	return s.enrollments
}

func main() {
	profJohn := NewProfessor("Prof. John", "Mathematics")

	alice := NewStudent("Alice")

	roomA101 := NewClassroom("A101", 30)

	enrollment := NewEnrollment(profJohn, alice, roomA101, "Monday 9:00 AM")

	fmt.Println(enrollment.getProfessor().getName() + " teaches " +
		enrollment.getStudent().getName() + " in Room " +
		enrollment.getClassroom().getRoomCode() + " on " +
		enrollment.getSchedule())
	fmt.Printf("%s has %d enrollment\n", profJohn.getName(), len(profJohn.getEnrollments()))
	fmt.Printf("%s has %d enrollment\n", alice.getName(), len(alice.getEnrollments()))
}

```

#### Step 3: Build the Professor Class

Holds a list of enrollments. Uses them to find all students without directly referencing the `Student` `class`.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import static java.util.stream.Collectors.toList;

public class Main {
    public static void main(String[] args) {
        Professor profJohn = new Professor("Prof. John", "Mathematics");

        Student alice = new Student("Alice");
        Student bob = new Student("Bob");

        Classroom roomA101 = new Classroom("A101", 30);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
        new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

        System.out.println(profJohn.getName() + " has " + profJohn.getEnrollments().size() + " enrollments");
        System.out.println(profJohn.getName() + "'s students:");
        for (Student s : profJohn.getStudents()) {
            System.out.println("  - " + s.getName());
        }
    }
}

class Professor {
    private String name;
    private String subject;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Professor(String name, String subject) {
        this.name = name;
        this.subject = subject;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Student> getStudents() {
        return enrollments.stream()
            .map(Enrollment::getStudent)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public String getSubject() { return subject; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

class Classroom {
    private String roomCode;
    private int capacity;

    public Classroom(String roomCode, int capacity) {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public String getRoomCode() { return roomCode; }
    public int getCapacity() { return capacity; }
}

class Enrollment {
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private String schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, String schedule) {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.addEnrollment(this);
        student.addEnrollment(this);
    }

    public Professor getProfessor() { return professor; }
    public Student getStudent() { return student; }
    public Classroom getClassroom() { return classroom; }
    public String getSchedule() { return schedule; }
}

class Student {
    private String name;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Professor> getProfessors() {
        return enrollments.stream()
            .map(Enrollment::getProfessor)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

```

**python**

```python
class Professor:
    def __init__(self, name, subject):
        self._name = name
        self._subject = subject
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getStudents(self):
        result = []
        for e in self._enrollments:
            student = e.getStudent()
            if student not in result:
                result.append(student)
        return result

    def getName(self):
        return self._name

    def getSubject(self):
        return self._subject

    def getEnrollments(self):
        return self._enrollments


class Classroom:
    def __init__(self, room_code, capacity):
        self._room_code = room_code
        self._capacity = capacity

    def getRoomCode(self):
        return self._room_code

    def getCapacity(self):
        return self._capacity


class Enrollment:
    def __init__(self, professor, student, classroom, schedule):
        self._professor = professor
        self._student = student
        self._classroom = classroom
        self._schedule = schedule
        professor.addEnrollment(self)
        student.addEnrollment(self)

    def getProfessor(self):
        return self._professor

    def getStudent(self):
        return self._student

    def getClassroom(self):
        return self._classroom

    def getSchedule(self):
        return self._schedule


class Student:
    def __init__(self, name):
        self._name = name
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getProfessors(self):
        result = []
        for e in self._enrollments:
            professor = e.getProfessor()
            if professor not in result:
                result.append(professor)
        return result

    def getName(self):
        return self._name

    def getEnrollments(self):
        return self._enrollments


def main():
    profJohn = Professor("Prof. John", "Mathematics")

    alice = Student("Alice")
    bob = Student("Bob")

    roomA101 = Classroom("A101", 30)

    Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
    Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM")
    Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM")

    print(profJohn.getName() + " has " + str(len(profJohn.getEnrollments())) + " enrollments")
    print(profJohn.getName() + "'s students:")
    for s in profJohn.getStudents():
        print("  - " + s.getName())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

class Classroom {
private:
    string roomCode;
    int capacity;

public:
    Classroom(string roomCode, int capacity) {
        this->roomCode = roomCode;
        this->capacity = capacity;
    }

    string getRoomCode() { return roomCode; }
    int getCapacity() { return capacity; }
};

class Professor;
class Student;
class Enrollment;

class Professor {
private:
    string name;
    string subject;
    vector<Enrollment*> enrollments;

public:
    Professor(string name, string subject) {
        this->name = name;
        this->subject = subject;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Student*> getStudents();

    string getName() { return name; }
    string getSubject() { return subject; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Student {
private:
    string name;
    vector<Enrollment*> enrollments;

public:
    Student(string name) {
        this->name = name;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Professor*> getProfessors();

    string getName() { return name; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Enrollment {
private:
    Professor* professor;
    Student* student;
    Classroom* classroom;
    string schedule;

public:
    Enrollment(Professor* professor, Student* student,
               Classroom* classroom, string schedule) {
        this->professor = professor;
        this->student = student;
        this->classroom = classroom;
        this->schedule = schedule;
        professor->addEnrollment(this);
        student->addEnrollment(this);
    }

    Professor* getProfessor() { return professor; }
    Student* getStudent() { return student; }
    Classroom* getClassroom() { return classroom; }
    string getSchedule() { return schedule; }
};

vector<Student*> Professor::getStudents() {
    vector<Student*> result;
    for (Enrollment* e : enrollments) {
        Student* s = e->getStudent();
        if (find(result.begin(), result.end(), s) == result.end()) {
            result.push_back(s);
        }
    }
    return result;
}

vector<Professor*> Student::getProfessors() {
    vector<Professor*> result;
    for (Enrollment* e : enrollments) {
        Professor* p = e->getProfessor();
        if (find(result.begin(), result.end(), p) == result.end()) {
            result.push_back(p);
        }
    }
    return result;
}

int main() {
    Professor* profJohn = new Professor("Prof. John", "Mathematics");

    Student* alice = new Student("Alice");
    Student* bob = new Student("Bob");

    Classroom* roomA101 = new Classroom("A101", 30);

    new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
    new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
    new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

    cout << profJohn->getName() << " has " << profJohn->getEnrollments().size() << " enrollments" << endl;
    cout << profJohn->getName() << "'s students:" << endl;
    for (Student* s : profJohn->getStudents()) {
        cout << "  - " << s->getName() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        Professor profJohn = new Professor("Prof. John", "Mathematics");

        Student alice = new Student("Alice");
        Student bob = new Student("Bob");

        Classroom roomA101 = new Classroom("A101", 30);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
        new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

        Console.WriteLine(profJohn.GetName() + " has " + profJohn.GetEnrollments().Count + " enrollments");
        Console.WriteLine(profJohn.GetName() + "'s students:");
        foreach (Student s in profJohn.GetStudents())
        {
            Console.WriteLine("  - " + s.GetName());
        }
    }
}

class Professor
{
    private string name;
    private string subject;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Professor(string name, string subject)
    {
        this.name = name;
        this.subject = subject;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Student> GetStudents()
    {
        return enrollments
            .Select(e => e.GetStudent())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public string GetSubject() { return subject; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

class Classroom
{
    private string roomCode;
    private int capacity;

    public Classroom(string roomCode, int capacity)
    {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public string GetRoomCode() { return roomCode; }
    public int GetCapacity() { return capacity; }
}

class Enrollment
{
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private string schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, string schedule)
    {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.AddEnrollment(this);
        student.AddEnrollment(this);
    }

    public Professor GetProfessor() { return professor; }
    public Student GetStudent() { return student; }
    public Classroom GetClassroom() { return classroom; }
    public string GetSchedule() { return schedule; }
}

class Student
{
    private string name;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Student(string name)
    {
        this.name = name;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Professor> GetProfessors()
    {
        return enrollments
            .Select(e => e.GetProfessor())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

```

**go**

```go
package main

import "fmt"

type Professor struct {
	name        string
	subject     string
	enrollments []*Enrollment
}

func NewProfessor(name, subject string) *Professor {
	return &Professor{name: name, subject: subject}
}

func (p *Professor) addEnrollment(enrollment *Enrollment) {
	p.enrollments = append(p.enrollments, enrollment)
}

func (p *Professor) getStudents() []*Student {
	var result []*Student
	seen := make(map[*Student]bool)
	for _, e := range p.enrollments {
		student := e.getStudent()
		if !seen[student] {
			seen[student] = true
			result = append(result, student)
		}
	}
	return result
}

func (p *Professor) getName() string {
	return p.name
}

func (p *Professor) getSubject() string {
	return p.subject
}

func (p *Professor) getEnrollments() []*Enrollment {
	return p.enrollments
}

type Classroom struct {
	roomCode string
	capacity int
}

func NewClassroom(roomCode string, capacity int) *Classroom {
	return &Classroom{roomCode: roomCode, capacity: capacity}
}

func (c *Classroom) getRoomCode() string {
	return c.roomCode
}

func (c *Classroom) getCapacity() int {
	return c.capacity
}

type Enrollment struct {
	professor *Professor
	student   *Student
	classroom *Classroom
	schedule  string
}

func NewEnrollment(professor *Professor, student *Student,
	classroom *Classroom, schedule string) *Enrollment {
	e := &Enrollment{
		professor: professor,
		student:   student,
		classroom: classroom,
		schedule:  schedule,
	}
	professor.addEnrollment(e)
	student.addEnrollment(e)
	return e
}

func (e *Enrollment) getProfessor() *Professor {
	return e.professor
}

func (e *Enrollment) getStudent() *Student {
	return e.student
}

func (e *Enrollment) getClassroom() *Classroom {
	return e.classroom
}

func (e *Enrollment) getSchedule() string {
	return e.schedule
}

type Student struct {
	name        string
	enrollments []*Enrollment
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) addEnrollment(enrollment *Enrollment) {
	s.enrollments = append(s.enrollments, enrollment)
}

func (s *Student) getProfessors() []*Professor {
	var result []*Professor
	seen := make(map[*Professor]bool)
	for _, e := range s.enrollments {
		professor := e.getProfessor()
		if !seen[professor] {
			seen[professor] = true
			result = append(result, professor)
		}
	}
	return result
}

func (s *Student) getName() string {
	return s.name
}

func (s *Student) getEnrollments() []*Enrollment {
	return s.enrollments
}

func main() {
	profJohn := NewProfessor("Prof. John", "Mathematics")

	alice := NewStudent("Alice")
	bob := NewStudent("Bob")

	roomA101 := NewClassroom("A101", 30)

	NewEnrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
	NewEnrollment(profJohn, bob, roomA101, "Monday 10:00 AM")
	NewEnrollment(profJohn, alice, roomA101, "Thursday 9:00 AM")

	fmt.Printf("%s has %d enrollments\n", profJohn.getName(), len(profJohn.getEnrollments()))
	fmt.Println(profJohn.getName() + "'s students:")
	for _, s := range profJohn.getStudents() {
		fmt.Println("  - " + s.getName())
	}
}

```

#### Step 4: Build the Student Class

Same pattern as `Professor`. Holds a list of enrollments and uses them to find all professors.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import static java.util.stream.Collectors.toList;

public class Main {
    public static void main(String[] args) {
        Professor profJohn = new Professor("Prof. John", "Mathematics");
        Professor profSarah = new Professor("Prof. Sarah", "Physics");

        Student alice = new Student("Alice");

        Classroom roomA101 = new Classroom("A101", 30);
        Classroom roomB205 = new Classroom("B205", 50);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");
        new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

        System.out.println(alice.getName() + " has " + alice.getEnrollments().size() + " enrollments");
        System.out.println(alice.getName() + "'s professors:");
        for (Professor p : alice.getProfessors()) {
            System.out.println("  - " + p.getName() + " (" + p.getSubject() + ")");
        }
    }
}

class Student {
    private String name;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Professor> getProfessors() {
        return enrollments.stream()
            .map(Enrollment::getProfessor)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

class Classroom {
    private String roomCode;
    private int capacity;

    public Classroom(String roomCode, int capacity) {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public String getRoomCode() { return roomCode; }
    public int getCapacity() { return capacity; }
}

class Enrollment {
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private String schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, String schedule) {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.addEnrollment(this);
        student.addEnrollment(this);
    }

    public Professor getProfessor() { return professor; }
    public Student getStudent() { return student; }
    public Classroom getClassroom() { return classroom; }
    public String getSchedule() { return schedule; }
}

class Professor {
    private String name;
    private String subject;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Professor(String name, String subject) {
        this.name = name;
        this.subject = subject;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Student> getStudents() {
        return enrollments.stream()
            .map(Enrollment::getStudent)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public String getSubject() { return subject; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

```

**python**

```python
class Student:
    def __init__(self, name):
        self._name = name
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getProfessors(self):
        result = []
        for e in self._enrollments:
            professor = e.getProfessor()
            if professor not in result:
                result.append(professor)
        return result

    def getName(self):
        return self._name

    def getEnrollments(self):
        return self._enrollments


class Classroom:
    def __init__(self, room_code, capacity):
        self._room_code = room_code
        self._capacity = capacity

    def getRoomCode(self):
        return self._room_code

    def getCapacity(self):
        return self._capacity


class Enrollment:
    def __init__(self, professor, student, classroom, schedule):
        self._professor = professor
        self._student = student
        self._classroom = classroom
        self._schedule = schedule
        professor.addEnrollment(self)
        student.addEnrollment(self)

    def getProfessor(self):
        return self._professor

    def getStudent(self):
        return self._student

    def getClassroom(self):
        return self._classroom

    def getSchedule(self):
        return self._schedule


class Professor:
    def __init__(self, name, subject):
        self._name = name
        self._subject = subject
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getStudents(self):
        result = []
        for e in self._enrollments:
            student = e.getStudent()
            if student not in result:
                result.append(student)
        return result

    def getName(self):
        return self._name

    def getSubject(self):
        return self._subject

    def getEnrollments(self):
        return self._enrollments


def main():
    profJohn = Professor("Prof. John", "Mathematics")
    profSarah = Professor("Prof. Sarah", "Physics")

    alice = Student("Alice")

    roomA101 = Classroom("A101", 30)
    roomB205 = Classroom("B205", 50)

    Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
    Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM")
    Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM")

    print(alice.getName() + " has " + str(len(alice.getEnrollments())) + " enrollments")
    print(alice.getName() + "'s professors:")
    for p in alice.getProfessors():
        print("  - " + p.getName() + " (" + p.getSubject() + ")")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

class Classroom {
private:
    string roomCode;
    int capacity;

public:
    Classroom(string roomCode, int capacity) {
        this->roomCode = roomCode;
        this->capacity = capacity;
    }

    string getRoomCode() { return roomCode; }
    int getCapacity() { return capacity; }
};

class Professor;
class Student;
class Enrollment;

class Professor {
private:
    string name;
    string subject;
    vector<Enrollment*> enrollments;

public:
    Professor(string name, string subject) {
        this->name = name;
        this->subject = subject;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Student*> getStudents();

    string getName() { return name; }
    string getSubject() { return subject; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Student {
private:
    string name;
    vector<Enrollment*> enrollments;

public:
    Student(string name) {
        this->name = name;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Professor*> getProfessors();

    string getName() { return name; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Enrollment {
private:
    Professor* professor;
    Student* student;
    Classroom* classroom;
    string schedule;

public:
    Enrollment(Professor* professor, Student* student,
               Classroom* classroom, string schedule) {
        this->professor = professor;
        this->student = student;
        this->classroom = classroom;
        this->schedule = schedule;
        professor->addEnrollment(this);
        student->addEnrollment(this);
    }

    Professor* getProfessor() { return professor; }
    Student* getStudent() { return student; }
    Classroom* getClassroom() { return classroom; }
    string getSchedule() { return schedule; }
};

vector<Student*> Professor::getStudents() {
    vector<Student*> result;
    for (Enrollment* e : enrollments) {
        Student* s = e->getStudent();
        if (find(result.begin(), result.end(), s) == result.end()) {
            result.push_back(s);
        }
    }
    return result;
}

vector<Professor*> Student::getProfessors() {
    vector<Professor*> result;
    for (Enrollment* e : enrollments) {
        Professor* p = e->getProfessor();
        if (find(result.begin(), result.end(), p) == result.end()) {
            result.push_back(p);
        }
    }
    return result;
}

int main() {
    Professor* profJohn = new Professor("Prof. John", "Mathematics");
    Professor* profSarah = new Professor("Prof. Sarah", "Physics");

    Student* alice = new Student("Alice");

    Classroom* roomA101 = new Classroom("A101", 30);
    Classroom* roomB205 = new Classroom("B205", 50);

    new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
    new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");
    new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

    cout << alice->getName() << " has " << alice->getEnrollments().size() << " enrollments" << endl;
    cout << alice->getName() << "'s professors:" << endl;
    for (Professor* p : alice->getProfessors()) {
        cout << "  - " << p->getName() << " (" << p->getSubject() << ")" << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        Professor profJohn = new Professor("Prof. John", "Mathematics");
        Professor profSarah = new Professor("Prof. Sarah", "Physics");

        Student alice = new Student("Alice");

        Classroom roomA101 = new Classroom("A101", 30);
        Classroom roomB205 = new Classroom("B205", 50);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");
        new Enrollment(profJohn, alice, roomA101, "Thursday 9:00 AM");

        Console.WriteLine(alice.GetName() + " has " + alice.GetEnrollments().Count + " enrollments");
        Console.WriteLine(alice.GetName() + "'s professors:");
        foreach (Professor p in alice.GetProfessors())
        {
            Console.WriteLine("  - " + p.GetName() + " (" + p.GetSubject() + ")");
        }
    }
}

class Student
{
    private string name;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Student(string name)
    {
        this.name = name;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Professor> GetProfessors()
    {
        return enrollments
            .Select(e => e.GetProfessor())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

class Classroom
{
    private string roomCode;
    private int capacity;

    public Classroom(string roomCode, int capacity)
    {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public string GetRoomCode() { return roomCode; }
    public int GetCapacity() { return capacity; }
}

class Enrollment
{
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private string schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, string schedule)
    {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.AddEnrollment(this);
        student.AddEnrollment(this);
    }

    public Professor GetProfessor() { return professor; }
    public Student GetStudent() { return student; }
    public Classroom GetClassroom() { return classroom; }
    public string GetSchedule() { return schedule; }
}

class Professor
{
    private string name;
    private string subject;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Professor(string name, string subject)
    {
        this.name = name;
        this.subject = subject;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Student> GetStudents()
    {
        return enrollments
            .Select(e => e.GetStudent())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public string GetSubject() { return subject; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

```

**go**

```go
package main

import "fmt"

type Student struct {
	name        string
	enrollments []*Enrollment
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) addEnrollment(enrollment *Enrollment) {
	s.enrollments = append(s.enrollments, enrollment)
}

func (s *Student) getProfessors() []*Professor {
	var result []*Professor
	seen := make(map[*Professor]bool)
	for _, e := range s.enrollments {
		professor := e.getProfessor()
		if !seen[professor] {
			seen[professor] = true
			result = append(result, professor)
		}
	}
	return result
}

func (s *Student) getName() string {
	return s.name
}

func (s *Student) getEnrollments() []*Enrollment {
	return s.enrollments
}

type Classroom struct {
	roomCode string
	capacity int
}

func NewClassroom(roomCode string, capacity int) *Classroom {
	return &Classroom{roomCode: roomCode, capacity: capacity}
}

func (c *Classroom) getRoomCode() string {
	return c.roomCode
}

func (c *Classroom) getCapacity() int {
	return c.capacity
}

type Enrollment struct {
	professor *Professor
	student   *Student
	classroom *Classroom
	schedule  string
}

func NewEnrollment(professor *Professor, student *Student,
	classroom *Classroom, schedule string) *Enrollment {
	e := &Enrollment{
		professor: professor,
		student:   student,
		classroom: classroom,
		schedule:  schedule,
	}
	professor.addEnrollment(e)
	student.addEnrollment(e)
	return e
}

func (e *Enrollment) getProfessor() *Professor {
	return e.professor
}

func (e *Enrollment) getStudent() *Student {
	return e.student
}

func (e *Enrollment) getClassroom() *Classroom {
	return e.classroom
}

func (e *Enrollment) getSchedule() string {
	return e.schedule
}

type Professor struct {
	name        string
	subject     string
	enrollments []*Enrollment
}

func NewProfessor(name, subject string) *Professor {
	return &Professor{name: name, subject: subject}
}

func (p *Professor) addEnrollment(enrollment *Enrollment) {
	p.enrollments = append(p.enrollments, enrollment)
}

func (p *Professor) getStudents() []*Student {
	var result []*Student
	seen := make(map[*Student]bool)
	for _, e := range p.enrollments {
		student := e.getStudent()
		if !seen[student] {
			seen[student] = true
			result = append(result, student)
		}
	}
	return result
}

func (p *Professor) getName() string {
	return p.name
}

func (p *Professor) getSubject() string {
	return p.subject
}

func (p *Professor) getEnrollments() []*Enrollment {
	return p.enrollments
}

func main() {
	profJohn := NewProfessor("Prof. John", "Mathematics")
	profSarah := NewProfessor("Prof. Sarah", "Physics")

	alice := NewStudent("Alice")

	roomA101 := NewClassroom("A101", 30)
	roomB205 := NewClassroom("B205", 50)

	NewEnrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
	NewEnrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM")
	NewEnrollment(profJohn, alice, roomA101, "Thursday 9:00 AM")

	fmt.Printf("%s has %d enrollments\n", alice.getName(), len(alice.getEnrollments()))
	fmt.Println(alice.getName() + "'s professors:")
	for _, p := range alice.getProfessors() {
		fmt.Println("  - " + p.getName() + " (" + p.getSubject() + ")")
	}
}

```

Step 5: Run Everything Together

**java**

```java
import java.util.ArrayList;
import java.util.List;
import static java.util.stream.Collectors.toList;

public class Main {
    public static void main(String[] args) {
        Professor profJohn = new Professor("Prof. John", "Mathematics");
        Professor profSarah = new Professor("Prof. Sarah", "Physics");

        Student alice = new Student("Alice");
        Student bob = new Student("Bob");

        Classroom roomA101 = new Classroom("A101", 30);
        Classroom roomB205 = new Classroom("B205", 50);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
        new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");

        System.out.println(profJohn.getName() + "'s students:");
        for (Student s : profJohn.getStudents()) {
            System.out.println("  - " + s.getName());
        }

        System.out.println(alice.getName() + "'s professors:");
        for (Professor p : alice.getProfessors()) {
            System.out.println("  - " + p.getName() + " (" + p.getSubject() + ")");
        }

        System.out.println(profJohn.getName() + "'s schedule:");
        for (Enrollment e : profJohn.getEnrollments()) {
            System.out.println("  - " + e.getSchedule() + " with "
                + e.getStudent().getName()
                + " in Room " + e.getClassroom().getRoomCode());
        }
    }
}

class Classroom {
    private String roomCode;
    private int capacity;

    public Classroom(String roomCode, int capacity) {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public String getRoomCode() { return roomCode; }
    public int getCapacity() { return capacity; }
}

class Enrollment {
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private String schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, String schedule) {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.addEnrollment(this);
        student.addEnrollment(this);
    }

    public Professor getProfessor() { return professor; }
    public Student getStudent() { return student; }
    public Classroom getClassroom() { return classroom; }
    public String getSchedule() { return schedule; }
}

class Professor {
    private String name;
    private String subject;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Professor(String name, String subject) {
        this.name = name;
        this.subject = subject;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Student> getStudents() {
        return enrollments.stream()
            .map(Enrollment::getStudent)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public String getSubject() { return subject; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

class Student {
    private String name;
    private List<Enrollment> enrollments = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public void addEnrollment(Enrollment enrollment) {
        enrollments.add(enrollment);
    }

    public List<Professor> getProfessors() {
        return enrollments.stream()
            .map(Enrollment::getProfessor)
            .distinct()
            .collect(toList());
    }

    public String getName() { return name; }
    public List<Enrollment> getEnrollments() { return enrollments; }
}

```

**python**

```python
class Classroom:
    def __init__(self, room_code, capacity):
        self._room_code = room_code
        self._capacity = capacity

    def getRoomCode(self):
        return self._room_code

    def getCapacity(self):
        return self._capacity


class Enrollment:
    def __init__(self, professor, student, classroom, schedule):
        self._professor = professor
        self._student = student
        self._classroom = classroom
        self._schedule = schedule
        professor.addEnrollment(self)
        student.addEnrollment(self)

    def getProfessor(self):
        return self._professor

    def getStudent(self):
        return self._student

    def getClassroom(self):
        return self._classroom

    def getSchedule(self):
        return self._schedule


class Professor:
    def __init__(self, name, subject):
        self._name = name
        self._subject = subject
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getStudents(self):
        result = []
        for e in self._enrollments:
            student = e.getStudent()
            if student not in result:
                result.append(student)
        return result

    def getName(self):
        return self._name

    def getSubject(self):
        return self._subject

    def getEnrollments(self):
        return self._enrollments


class Student:
    def __init__(self, name):
        self._name = name
        self._enrollments = []

    def addEnrollment(self, enrollment):
        self._enrollments.append(enrollment)

    def getProfessors(self):
        result = []
        for e in self._enrollments:
            professor = e.getProfessor()
            if professor not in result:
                result.append(professor)
        return result

    def getName(self):
        return self._name

    def getEnrollments(self):
        return self._enrollments


def main():
    profJohn = Professor("Prof. John", "Mathematics")
    profSarah = Professor("Prof. Sarah", "Physics")

    alice = Student("Alice")
    bob = Student("Bob")

    roomA101 = Classroom("A101", 30)
    roomB205 = Classroom("B205", 50)

    Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
    Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM")
    Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM")

    print(profJohn.getName() + "'s students:")
    for s in profJohn.getStudents():
        print("  - " + s.getName())

    print(alice.getName() + "'s professors:")
    for p in alice.getProfessors():
        print("  - " + p.getName() + " (" + p.getSubject() + ")")

    print(profJohn.getName() + "'s schedule:")
    for e in profJohn.getEnrollments():
        print("  - " + e.getSchedule() + " with "
              + e.getStudent().getName()
              + " in Room " + e.getClassroom().getRoomCode())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

class Classroom {
private:
    string roomCode;
    int capacity;

public:
    Classroom(string roomCode, int capacity) {
        this->roomCode = roomCode;
        this->capacity = capacity;
    }

    string getRoomCode() { return roomCode; }
    int getCapacity() { return capacity; }
};

class Professor;
class Student;
class Enrollment;

class Professor {
private:
    string name;
    string subject;
    vector<Enrollment*> enrollments;

public:
    Professor(string name, string subject) {
        this->name = name;
        this->subject = subject;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Student*> getStudents();

    string getName() { return name; }
    string getSubject() { return subject; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Student {
private:
    string name;
    vector<Enrollment*> enrollments;

public:
    Student(string name) {
        this->name = name;
    }

    void addEnrollment(Enrollment* enrollment) {
        enrollments.push_back(enrollment);
    }

    vector<Professor*> getProfessors();

    string getName() { return name; }
    vector<Enrollment*> getEnrollments() { return enrollments; }
};

class Enrollment {
private:
    Professor* professor;
    Student* student;
    Classroom* classroom;
    string schedule;

public:
    Enrollment(Professor* professor, Student* student,
               Classroom* classroom, string schedule) {
        this->professor = professor;
        this->student = student;
        this->classroom = classroom;
        this->schedule = schedule;
        professor->addEnrollment(this);
        student->addEnrollment(this);
    }

    Professor* getProfessor() { return professor; }
    Student* getStudent() { return student; }
    Classroom* getClassroom() { return classroom; }
    string getSchedule() { return schedule; }
};

vector<Student*> Professor::getStudents() {
    vector<Student*> result;
    for (Enrollment* e : enrollments) {
        Student* s = e->getStudent();
        if (find(result.begin(), result.end(), s) == result.end()) {
            result.push_back(s);
        }
    }
    return result;
}

vector<Professor*> Student::getProfessors() {
    vector<Professor*> result;
    for (Enrollment* e : enrollments) {
        Professor* p = e->getProfessor();
        if (find(result.begin(), result.end(), p) == result.end()) {
            result.push_back(p);
        }
    }
    return result;
}

int main() {
    Professor* profJohn = new Professor("Prof. John", "Mathematics");
    Professor* profSarah = new Professor("Prof. Sarah", "Physics");

    Student* alice = new Student("Alice");
    Student* bob = new Student("Bob");

    Classroom* roomA101 = new Classroom("A101", 30);
    Classroom* roomB205 = new Classroom("B205", 50);

    new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
    new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
    new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");

    cout << profJohn->getName() << "'s students:" << endl;
    for (Student* s : profJohn->getStudents()) {
        cout << "  - " << s->getName() << endl;
    }

    cout << alice->getName() << "'s professors:" << endl;
    for (Professor* p : alice->getProfessors()) {
        cout << "  - " << p->getName() << " (" << p->getSubject() << ")" << endl;
    }

    cout << profJohn->getName() << "'s schedule:" << endl;
    for (Enrollment* e : profJohn->getEnrollments()) {
        cout << "  - " << e->getSchedule() << " with "
             << e->getStudent()->getName()
             << " in Room " << e->getClassroom()->getRoomCode() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    static void Main(string[] args)
    {
        Professor profJohn = new Professor("Prof. John", "Mathematics");
        Professor profSarah = new Professor("Prof. Sarah", "Physics");

        Student alice = new Student("Alice");
        Student bob = new Student("Bob");

        Classroom roomA101 = new Classroom("A101", 30);
        Classroom roomB205 = new Classroom("B205", 50);

        new Enrollment(profJohn, alice, roomA101, "Monday 9:00 AM");
        new Enrollment(profJohn, bob, roomA101, "Monday 10:00 AM");
        new Enrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM");

        Console.WriteLine(profJohn.GetName() + "'s students:");
        foreach (Student s in profJohn.GetStudents())
        {
            Console.WriteLine("  - " + s.GetName());
        }

        Console.WriteLine(alice.GetName() + "'s professors:");
        foreach (Professor p in alice.GetProfessors())
        {
            Console.WriteLine("  - " + p.GetName() + " (" + p.GetSubject() + ")");
        }

        Console.WriteLine(profJohn.GetName() + "'s schedule:");
        foreach (Enrollment e in profJohn.GetEnrollments())
        {
            Console.WriteLine("  - " + e.GetSchedule() + " with "
                + e.GetStudent().GetName()
                + " in Room " + e.GetClassroom().GetRoomCode());
        }
    }
}

class Classroom
{
    private string roomCode;
    private int capacity;

    public Classroom(string roomCode, int capacity)
    {
        this.roomCode = roomCode;
        this.capacity = capacity;
    }

    public string GetRoomCode() { return roomCode; }
    public int GetCapacity() { return capacity; }
}

class Enrollment
{
    private Professor professor;
    private Student student;
    private Classroom classroom;
    private string schedule;

    public Enrollment(Professor professor, Student student,
                      Classroom classroom, string schedule)
    {
        this.professor = professor;
        this.student = student;
        this.classroom = classroom;
        this.schedule = schedule;
        professor.AddEnrollment(this);
        student.AddEnrollment(this);
    }

    public Professor GetProfessor() { return professor; }
    public Student GetStudent() { return student; }
    public Classroom GetClassroom() { return classroom; }
    public string GetSchedule() { return schedule; }
}

class Professor
{
    private string name;
    private string subject;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Professor(string name, string subject)
    {
        this.name = name;
        this.subject = subject;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Student> GetStudents()
    {
        return enrollments
            .Select(e => e.GetStudent())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public string GetSubject() { return subject; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

class Student
{
    private string name;
    private List<Enrollment> enrollments = new List<Enrollment>();

    public Student(string name)
    {
        this.name = name;
    }

    public void AddEnrollment(Enrollment enrollment)
    {
        enrollments.Add(enrollment);
    }

    public List<Professor> GetProfessors()
    {
        return enrollments
            .Select(e => e.GetProfessor())
            .Distinct()
            .ToList();
    }

    public string GetName() { return name; }
    public List<Enrollment> GetEnrollments() { return enrollments; }
}

```

**go**

```go
package main

import "fmt"

type Classroom struct {
	roomCode string
	capacity int
}

func NewClassroom(roomCode string, capacity int) *Classroom {
	return &Classroom{roomCode: roomCode, capacity: capacity}
}

func (c *Classroom) getRoomCode() string {
	return c.roomCode
}

func (c *Classroom) getCapacity() int {
	return c.capacity
}

type Enrollment struct {
	professor *Professor
	student   *Student
	classroom *Classroom
	schedule  string
}

func NewEnrollment(professor *Professor, student *Student,
	classroom *Classroom, schedule string) *Enrollment {
	e := &Enrollment{
		professor: professor,
		student:   student,
		classroom: classroom,
		schedule:  schedule,
	}
	professor.addEnrollment(e)
	student.addEnrollment(e)
	return e
}

func (e *Enrollment) getProfessor() *Professor {
	return e.professor
}

func (e *Enrollment) getStudent() *Student {
	return e.student
}

func (e *Enrollment) getClassroom() *Classroom {
	return e.classroom
}

func (e *Enrollment) getSchedule() string {
	return e.schedule
}

type Professor struct {
	name        string
	subject     string
	enrollments []*Enrollment
}

func NewProfessor(name, subject string) *Professor {
	return &Professor{name: name, subject: subject}
}

func (p *Professor) addEnrollment(enrollment *Enrollment) {
	p.enrollments = append(p.enrollments, enrollment)
}

func (p *Professor) getStudents() []*Student {
	var result []*Student
	seen := make(map[*Student]bool)
	for _, e := range p.enrollments {
		student := e.getStudent()
		if !seen[student] {
			seen[student] = true
			result = append(result, student)
		}
	}
	return result
}

func (p *Professor) getName() string {
	return p.name
}

func (p *Professor) getSubject() string {
	return p.subject
}

func (p *Professor) getEnrollments() []*Enrollment {
	return p.enrollments
}

type Student struct {
	name        string
	enrollments []*Enrollment
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) addEnrollment(enrollment *Enrollment) {
	s.enrollments = append(s.enrollments, enrollment)
}

func (s *Student) getProfessors() []*Professor {
	var result []*Professor
	seen := make(map[*Professor]bool)
	for _, e := range s.enrollments {
		professor := e.getProfessor()
		if !seen[professor] {
			seen[professor] = true
			result = append(result, professor)
		}
	}
	return result
}

func (s *Student) getName() string {
	return s.name
}

func (s *Student) getEnrollments() []*Enrollment {
	return s.enrollments
}

func main() {
	profJohn := NewProfessor("Prof. John", "Mathematics")
	profSarah := NewProfessor("Prof. Sarah", "Physics")

	alice := NewStudent("Alice")
	bob := NewStudent("Bob")

	roomA101 := NewClassroom("A101", 30)
	roomB205 := NewClassroom("B205", 50)

	NewEnrollment(profJohn, alice, roomA101, "Monday 9:00 AM")
	NewEnrollment(profJohn, bob, roomA101, "Monday 10:00 AM")
	NewEnrollment(profSarah, alice, roomB205, "Wednesday 2:00 PM")

	fmt.Println(profJohn.getName() + "'s students:")
	for _, s := range profJohn.getStudents() {
		fmt.Println("  - " + s.getName())
	}

	fmt.Println(alice.getName() + "'s professors:")
	for _, p := range alice.getProfessors() {
		fmt.Println("  - " + p.getName() + " (" + p.getSubject() + ")")
	}

	fmt.Println(profJohn.getName() + "'s schedule:")
	for _, e := range profJohn.getEnrollments() {
		fmt.Println("  - " + e.getSchedule() + " with " +
			e.getStudent().getName() +
			" in Room " + e.getClassroom().getRoomCode())
	}
}

```

#### Step 6: Understanding the Output

**java**

```java
Prof. John's students:
  - Alice
  - Bob
```

`profJohn.getStudents()`walks through all of Prof. John's enrollments and pulls out the student from each one. Two enrollments were created with Prof. John one with Alice and one with Bob so both names appear here.

**java**

```java
Alice's professors:
  - Prof. John (Mathematics)
  - Prof. Sarah (Physics)
```

`alice.getProfessors()`walks through all of Alice's enrollments and pulls out the professor from each one. Alice was enrolled twice once with Prof. John and once with Prof. Sarah so both professors show up with their subjects.

**java**

```java
Prof. John's schedule:
  - Monday 9:00 AM with Alice in Room A101
  - Monday 10:00 AM with Bob in Room A101
```

`profJohn.getEnrollments()`returns all enrollments belonging to Prof. John. Each enrollment carries the schedule time, the student name, and the classroom code so all three pieces of information print together in one line per enrollment.

---

## 6. Why This Design Works

The `Enrollment` class is the intermediary. Instead of `Professor` and `Student` holding direct references to each other, they connect through `Enrollment`. This keeps the many-to-many relationship clean and manageable exactly like a join table in a database.

Navigation works both ways. A professor can find all their students by walking through enrollments. A student can find all their professors the same way. Neither class needs a direct list of the other.

`Classroom` stays simple. It is just a location it doesn't need to know about enrollments. This keeps the relationship unidirectional and avoids unnecessary coupling.

Adding data to the relationship is easy. Because `Enrollment` is a full object, you can add fields like `grade`, `attendance`, or `notes`without ever touching `Professor` or `Student`.
