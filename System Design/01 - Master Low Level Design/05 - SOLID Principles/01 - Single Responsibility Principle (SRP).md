# Single Responsibility Principle (SRP)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/srp

You change one line. Three bugs appear. Sound familiar?

Most developers don't realize the culprit isn't their logic it's their **structure**.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245771201-0dcb7056.png

When a single class is doing too many jobs at once, it becomes a ticking time bomb. Touch any part of it, and the whole thing shakes.

This is what happens when you ignore the **Single Responsibility Principle (SRP)** the idea that every piece of code should have **one job, and one job only.**

Not because it's a rule. But because code with one responsibility is easier to read, easier to fix, and way easier to change without breaking everything around it.

Let's look at a real example and see exactly where things go wrong.

---

## 1. The Problem:

You have probably seen this kind of class before. Maybe you have even written one. It is called a God Class because it tries to do everything, and like most things that try to do everything, it does nothing particularly well.

**javascript**

```javascript
class HospitalSystem {
    private String patientName;
    private String doctorId;
    private String diagnosis;
    private Date appointmentDate;

    // Constructor, getters, setters...

    public boolean checkDoctorAvailability() {
        // Fetch doctor schedule
        // Check existing appointments
        // Return available time slots
    }

    public void maintainPatientRecords() {
        // Store diagnosis history
        // Update prescriptions
        // Archive past visits
    }

    public double calculateBilling() {
        // Add consultation fees
        // Apply insurance deductions
        // Compute final payable amount
    }

    public void dispatchAmbulance() {
        // Detect emergency flag
        // Find nearest available unit
        // Send location to driver
    }
}
```

**python**

```python
class HospitalSystem:
    """A single class doing scheduling, records, billing, and dispatch (a God Class)."""

    def __init__(self, patient_name, doctor_id, diagnosis, appointment_date):
        self.patient_name = patient_name
        self.doctor_id = doctor_id
        self.diagnosis = diagnosis
        self.appointment_date = appointment_date

    def check_doctor_availability(self):
        # Fetch doctor schedule, check existing appointments
        print(f"Checking availability for doctor: {self.doctor_id}")
        return True

    def maintain_patient_records(self):
        # Store diagnosis history, update prescriptions, archive past visits
        print(f"Saving medical record for: {self.patient_name} ({self.diagnosis})")

    def calculate_billing(self):
        consultation_fee = 100.0
        insurance_discount = 0.20 * consultation_fee
        final_amount = consultation_fee - insurance_discount
        print(f"Total bill for {self.patient_name}: ${final_amount}")
        return final_amount

    def dispatch_ambulance(self):
        # Detect emergency flag, find nearest available unit, send location to driver
        print(f"Emergency detected for: {self.patient_name}")
        print("Dispatching nearest ambulance to location...")


if __name__ == "__main__":
    system = HospitalSystem("John Doe", "DOC-101", "Fracture", "2026-07-25")
    system.check_doctor_availability()
    system.maintain_patient_records()
    system.calculate_billing()
    system.dispatch_ambulance()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        HospitalSystem system = new HospitalSystem("John Doe", "DOC-101", "Fracture", "2026-07-25");
        system.checkDoctorAvailability();
        system.maintainPatientRecords();
        system.calculateBilling();
        system.dispatchAmbulance();
    }
}

class HospitalSystem {
    private String patientName;
    private String doctorId;
    private String diagnosis;
    private String appointmentDate;

    public HospitalSystem(String patientName, String doctorId,
                           String diagnosis, String appointmentDate) {
        this.patientName = patientName;
        this.doctorId = doctorId;
        this.diagnosis = diagnosis;
        this.appointmentDate = appointmentDate;
    }

    public boolean checkDoctorAvailability() {
        // Fetch doctor schedule, check existing appointments
        System.out.println("Checking availability for doctor: " + doctorId);
        return true;
    }

    public void maintainPatientRecords() {
        // Store diagnosis history, update prescriptions, archive past visits
        System.out.println("Saving medical record for: " + patientName + " (" + diagnosis + ")");
    }

    public double calculateBilling() {
        double consultationFee = 100.0;
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        System.out.println("Total bill for " + patientName + ": $" + finalAmount);
        return finalAmount;
    }

    public void dispatchAmbulance() {
        // Detect emergency flag, find nearest available unit, send location to driver
        System.out.println("Emergency detected for: " + patientName);
        System.out.println("Dispatching nearest ambulance to location...");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <iomanip>

class HospitalSystem {
public:
    HospitalSystem(std::string patientName, std::string doctorId,
                    std::string diagnosis, std::string appointmentDate)
        : patientName(std::move(patientName)), doctorId(std::move(doctorId)),
          diagnosis(std::move(diagnosis)), appointmentDate(std::move(appointmentDate)) {}

    bool checkDoctorAvailability() {
        std::cout << "Checking availability for doctor: " << doctorId << std::endl;
        return true;
    }

    void maintainPatientRecords() {
        std::cout << "Saving medical record for: " << patientName
                   << " (" << diagnosis << ")" << std::endl;
    }

    double calculateBilling() {
        double consultationFee = 100.0;
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        std::cout << "Total bill for " << patientName << ": $" << std::fixed << std::setprecision(1) << finalAmount << std::endl;
        return finalAmount;
    }

    void dispatchAmbulance() {
        std::cout << "Emergency detected for: " << patientName << std::endl;
        std::cout << "Dispatching nearest ambulance to location..." << std::endl;
    }

private:
    std::string patientName;
    std::string doctorId;
    std::string diagnosis;
    std::string appointmentDate;
};

int main() {
    HospitalSystem system("John Doe", "DOC-101", "Fracture", "2026-07-25");
    system.checkDoctorAvailability();
    system.maintainPatientRecords();
    system.calculateBilling();
    system.dispatchAmbulance();
    return 0;
}
```

**csharp**

```csharp
using System;

class HospitalSystem
{
    private string patientName;
    private string doctorId;
    private string diagnosis;
    private string appointmentDate;

    public HospitalSystem(string patientName, string doctorId,
                          string diagnosis, string appointmentDate)
    {
        this.patientName = patientName;
        this.doctorId = doctorId;
        this.diagnosis = diagnosis;
        this.appointmentDate = appointmentDate;
    }

    public bool CheckDoctorAvailability()
    {
        Console.WriteLine("Checking availability for doctor: " + doctorId);
        return true;
    }

    public void MaintainPatientRecords()
    {
        Console.WriteLine("Saving medical record for: " + patientName + " (" + diagnosis + ")");
    }

    public double CalculateBilling()
    {
        double consultationFee = 100.0;
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        Console.WriteLine("Total bill for " + patientName + ": $" + finalAmount.ToString("0.0"));
        return finalAmount;
    }

    public void DispatchAmbulance()
    {
        Console.WriteLine("Emergency detected for: " + patientName);
        Console.WriteLine("Dispatching nearest ambulance to location...");
    }
}

class Program
{
    static void Main(string[] args)
    {
        HospitalSystem system = new HospitalSystem("John Doe", "DOC-101", "Fracture", "2026-07-25");
        system.CheckDoctorAvailability();
        system.MaintainPatientRecords();
        system.CalculateBilling();
        system.DispatchAmbulance();
    }
}
```

**go**

```go
package main

import "fmt"

type HospitalSystem struct {
	patientName     string
	doctorID        string
	diagnosis       string
	appointmentDate string
}

func NewHospitalSystem(patientName, doctorID, diagnosis, appointmentDate string) *HospitalSystem {
	return &HospitalSystem{
		patientName:     patientName,
		doctorID:        doctorID,
		diagnosis:       diagnosis,
		appointmentDate: appointmentDate,
	}
}

func (h *HospitalSystem) CheckDoctorAvailability() bool {
	fmt.Println("Checking availability for doctor: " + h.doctorID)
	return true
}

func (h *HospitalSystem) MaintainPatientRecords() {
	fmt.Println("Saving medical record for: " + h.patientName + " (" + h.diagnosis + ")")
}

func (h *HospitalSystem) CalculateBilling() float64 {
	consultationFee := 100.0
	insuranceDiscount := 0.20 * consultationFee
	finalAmount := consultationFee - insuranceDiscount
	fmt.Printf("Total bill for %s: $%.1f\n", h.patientName, finalAmount)
	return finalAmount
}

func (h *HospitalSystem) DispatchAmbulance() {
	fmt.Println("Emergency detected for: " + h.patientName)
	fmt.Println("Dispatching nearest ambulance to location...")
}

func main() {
	system := NewHospitalSystem("John Doe", "DOC-101", "Fracture", "2026-07-25")
	system.CheckDoctorAvailability()
	system.MaintainPatientRecords()
	system.CalculateBilling()
	system.DispatchAmbulance()
}
```

At first glance, this may seem convenient. Everything about hospital management sits in one place. But let's pause and examine what this class is actually doing:

- Checking doctor availability and scheduling
- Maintaining patient medical records
- Calculating bills and insurance
- Dispatching emergency ambulances

That's four distinct responsibilities rolled into one `class`. And each one introduces a separate reason for the class to change:

- If the scheduling system upgrades (e.g., moving to AI-based slot booking), this class changes.
- If medical record regulations change (e.g., new government compliance rules), this class changes.
- If the billing structure changes (e.g., adding a new insurance provider), this class changes.
- If the ambulance dispatch logic changes (e.g., integrating GPS tracking), this class changes again.

This class is tightly coupled to four different reasons to change. That's a red flag.

---

## 2. The Single Responsibility Principle

> *"A class should have one, and only one, reason to change."*

Simple idea. Huge impact.

SRP is the **"S"** in **SOLID** and it's the first principle for a reason. It's the foundation everything else is built on.

But most people misunderstand it.

SRP is **not** about having fewer methods. It is not about keeping your class small. It is about **ownership.**

Ask yourself one question:

> **How many different reasons could force me to change this class?**

If the answer is more than one your class has more than one responsibility.

One `class`. One job. One reason to change. That's it.

#### Real-World Analogy

Think of a smartphone. One device, but would you expect it to replace all of these?

- A professional DSLR camera
- A dedicated GPS navigator
- A desktop computer
- A landline phone

Even though your phone *can* do all of it engineers still build each feature as a **separate system** internally. The camera chip doesn't interfere with the GPS module. The calling software doesn't touch the navigation logic.

Each component. One job. Zero overlap.

Your code should work the exact same way.

---

## 3. Why Does SRP Matter?

**Easier to understand** Walk into any class and instantly know what it does. No guessing, no digging, no surprises buried on line 347.

**Easier to test** One responsibility means one thing to verify. You can test billing logic without spinning up a notification service or touching a database.

**Less risky to change** Fix one thing, break nothing `else`. When responsibilities are separated, a change in your SMS provider won't somehow corrupt your payment records.

**Built to reuse** A focused class fits anywhere. A standalone `InvoiceGenerator` can serve your web app, your mobile app, and your internal dashboard without dragging along unrelated baggage.

**Teams don't collide** Different teams can work on different classes simultaneously without overwriting each other's logic or causing unexpected conflicts.

The longer a project lives, the more these benefits matter. SRP codebases age gracefully. God Class codebases become graveyards.

---

## 4. Applying SRP

Time to fix our `HospitalSystem `Class. The fix is straightforward stop forcing one class to serve four masters. Give each responsibility its own home.

- Checking doctor availability is one responsibility.
- Maintaining patient records is another.
- Calculating billing is another.
- Dispatching ambulances is yet another.

Each one deserves its own focused, well-named `class`. Let's walk through each one.

#### The Core: Patient Class

Let's start by extracting a simple `Patient` data `class`. Its only job is to represent a patient.

**javascript**

```javascript
class Patient {
    private String patientName;
    private String doctorId;
    private String diagnosis;
    private Date appointmentDate;

    public Patient(String patientName, String doctorId, 
                   String diagnosis, Date appointmentDate) {
        this.patientName = patientName;
        this.doctorId = doctorId;
        this.diagnosis = diagnosis;
        this.appointmentDate = appointmentDate;
    }

    public String getPatientName() { return patientName; }
    public String getDoctorId() { return doctorId; }
    public String getDiagnosis() { return diagnosis; }
    public Date getAppointmentDate() { return appointmentDate; }
}
```

**python**

```python
from datetime import datetime


class Patient:
    """Represents a patient. Nothing more."""

    def __init__(self, patient_name, doctor_id, diagnosis, appointment_date):
        self.patient_name = patient_name
        self.doctor_id = doctor_id
        self.diagnosis = diagnosis
        self.appointment_date = appointment_date

    def get_patient_name(self):
        return self.patient_name

    def get_doctor_id(self):
        return self.doctor_id

    def get_diagnosis(self):
        return self.diagnosis

    def get_appointment_date(self):
        return self.appointment_date


if __name__ == "__main__":
    patient = Patient("Jane Smith", "DOC-204", "Migraine", datetime.now())
    print(f"Patient: {patient.get_patient_name()}")
    print(f"Doctor: {patient.get_doctor_id()}")
    print(f"Diagnosis: {patient.get_diagnosis()}")
```

**java**

```java
import java.util.Date;

public class Main {
    public static void main(String[] args) {
        Patient patient = new Patient("Jane Smith", "DOC-204", "Migraine", new Date());
        System.out.println("Patient: " + patient.getPatientName());
        System.out.println("Doctor: " + patient.getDoctorId());
        System.out.println("Diagnosis: " + patient.getDiagnosis());
    }
}

class Patient {
    private String patientName;
    private String doctorId;
    private String diagnosis;
    private Date appointmentDate;

    public Patient(String patientName, String doctorId,
                   String diagnosis, Date appointmentDate) {
        this.patientName = patientName;
        this.doctorId = doctorId;
        this.diagnosis = diagnosis;
        this.appointmentDate = appointmentDate;
    }

    public String getPatientName() { return patientName; }
    public String getDoctorId() { return doctorId; }
    public String getDiagnosis() { return diagnosis; }
    public Date getAppointmentDate() { return appointmentDate; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Patient {
public:
    Patient(std::string patientName, std::string doctorId,
            std::string diagnosis, std::string appointmentDate)
        : patientName(std::move(patientName)), doctorId(std::move(doctorId)),
          diagnosis(std::move(diagnosis)), appointmentDate(std::move(appointmentDate)) {}

    std::string getPatientName() const { return patientName; }
    std::string getDoctorId() const { return doctorId; }
    std::string getDiagnosis() const { return diagnosis; }
    std::string getAppointmentDate() const { return appointmentDate; }

private:
    std::string patientName;
    std::string doctorId;
    std::string diagnosis;
    std::string appointmentDate;
};

int main() {
    Patient patient("Jane Smith", "DOC-204", "Migraine", "2026-07-25");
    std::cout << "Patient: " << patient.getPatientName() << std::endl;
    std::cout << "Doctor: " << patient.getDoctorId() << std::endl;
    std::cout << "Diagnosis: " << patient.getDiagnosis() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Patient
{
    private string patientName;
    private string doctorId;
    private string diagnosis;
    private DateTime appointmentDate;

    public Patient(string patientName, string doctorId,
                   string diagnosis, DateTime appointmentDate)
    {
        this.patientName = patientName;
        this.doctorId = doctorId;
        this.diagnosis = diagnosis;
        this.appointmentDate = appointmentDate;
    }

    public string GetPatientName() { return patientName; }
    public string GetDoctorId() { return doctorId; }
    public string GetDiagnosis() { return diagnosis; }
    public DateTime GetAppointmentDate() { return appointmentDate; }
}

class Program
{
    static void Main(string[] args)
    {
        Patient patient = new Patient("Jane Smith", "DOC-204", "Migraine", DateTime.Now);
        Console.WriteLine("Patient: " + patient.GetPatientName());
        Console.WriteLine("Doctor: " + patient.GetDoctorId());
        Console.WriteLine("Diagnosis: " + patient.GetDiagnosis());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type Patient struct {
	patientName     string
	doctorID        string
	diagnosis       string
	appointmentDate time.Time
}

func NewPatient(patientName, doctorID, diagnosis string, appointmentDate time.Time) *Patient {
	return &Patient{
		patientName:     patientName,
		doctorID:        doctorID,
		diagnosis:       diagnosis,
		appointmentDate: appointmentDate,
	}
}

func (p *Patient) GetPatientName() string        { return p.patientName }
func (p *Patient) GetDoctorID() string           { return p.doctorID }
func (p *Patient) GetDiagnosis() string          { return p.diagnosis }
func (p *Patient) GetAppointmentDate() time.Time { return p.appointmentDate }

func main() {
	patient := NewPatient("Jane Smith", "DOC-204", "Migraine", time.Now())
	fmt.Println("Patient: " + patient.GetPatientName())
	fmt.Println("Doctor: " + patient.GetDoctorID())
	fmt.Println("Diagnosis: " + patient.GetDiagnosis())
}
```

This class now does one thing: represent a patient. It does not calculate bills, dispatch ambulances, or store records. That is the job of others.

---

#### Responsibility 1: Doctor Availability

This class handles just the logic of checking and managing doctor schedules.

**javascript**

```javascript
class AppointmentScheduler {
    public boolean checkAvailability(String doctorId, Date date) {
        if (date.before(new Date())) {
            throw new IllegalArgumentException("Cannot book a past date");
        }
        // Fetch doctor schedule and verify slot
        System.out.println("Checking availability for doctor: " + doctorId);
        return true; // Simplified for illustration
    }
}
```

**python**

```python
from datetime import datetime, timedelta


class AppointmentScheduler:
    """Handles just the logic of checking and managing doctor schedules."""

    def check_availability(self, doctor_id, date):
        if date < datetime.now():
            raise ValueError("Cannot book a past date")
        # Fetch doctor schedule and verify slot
        print(f"Checking availability for doctor: {doctor_id}")
        return True  # Simplified for illustration


if __name__ == "__main__":
    scheduler = AppointmentScheduler()
    future = datetime.now() + timedelta(days=1)
    available = scheduler.check_availability("DOC-101", future)
    print(f"Available: {str(available).lower()}")
```

**java**

```java
import java.util.Date;

public class Main {
    public static void main(String[] args) {
        AppointmentScheduler scheduler = new AppointmentScheduler();
        Date future = new Date(System.currentTimeMillis() + 86400000L);
        boolean available = scheduler.checkAvailability("DOC-101", future);
        System.out.println("Available: " + available);
    }
}

class AppointmentScheduler {
    public boolean checkAvailability(String doctorId, Date date) {
        if (date.before(new Date())) {
            throw new IllegalArgumentException("Cannot book a past date");
        }
        // Fetch doctor schedule and verify slot
        System.out.println("Checking availability for doctor: " + doctorId);
        return true; // Simplified for illustration
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <chrono>
#include <stdexcept>

class AppointmentScheduler {
public:
    bool checkAvailability(const std::string& doctorId,
                            std::chrono::system_clock::time_point date) {
        if (date < std::chrono::system_clock::now()) {
            throw std::invalid_argument("Cannot book a past date");
        }
        std::cout << "Checking availability for doctor: " << doctorId << std::endl;
        return true; // Simplified for illustration
    }
};

int main() {
    AppointmentScheduler scheduler;
    auto future = std::chrono::system_clock::now() + std::chrono::hours(24);
    bool available = scheduler.checkAvailability("DOC-101", future);
    std::cout << "Available: " << std::boolalpha << available << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class AppointmentScheduler
{
    public bool CheckAvailability(string doctorId, DateTime date)
    {
        if (date < DateTime.Now)
        {
            throw new ArgumentException("Cannot book a past date");
        }
        Console.WriteLine("Checking availability for doctor: " + doctorId);
        return true;
    }
}

class Program
{
    static void Main(string[] args)
    {
        AppointmentScheduler scheduler = new AppointmentScheduler();
        DateTime future = DateTime.Now.AddDays(1);
        bool available = scheduler.CheckAvailability("DOC-101", future);
        Console.WriteLine("Available: " + available.ToString().ToLower());
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type AppointmentScheduler struct{}

func (s *AppointmentScheduler) CheckAvailability(doctorID string, date time.Time) (bool, error) {
	if date.Before(time.Now()) {
		return false, errors.New("Cannot book a past date")
	}
	fmt.Println("Checking availability for doctor: " + doctorID)
	return true, nil
}

func main() {
	scheduler := &AppointmentScheduler{}
	future := time.Now().Add(24 * time.Hour)
	available, err := scheduler.CheckAvailability("DOC-101", future)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("Available: %t\n", available)
}
```

If the scheduling system upgrades to AI-based slot booking, we only update this `class`. Nothing else is affected.

---

#### Responsibility 2: Patient Records

The responsibility for managing medical history belongs here.

**javascript**

```javascript
class PatientRecordService {
    public void saveRecord(Patient patient) {
        // Store diagnosis, prescriptions, visit history
        System.out.println("Saving medical record for: " 
                           + patient.getPatientName());
    }
}
```

**python**

```python
class Patient:
    def __init__(self, patient_name):
        self.patient_name = patient_name

    def get_patient_name(self):
        return self.patient_name


class PatientRecordService:
    """Responsible only for storing and managing medical history."""

    def save_record(self, patient):
        # Store diagnosis, prescriptions, visit history
        print(f"Saving medical record for: {patient.get_patient_name()}")


if __name__ == "__main__":
    patient = Patient("Jane Smith")
    record_service = PatientRecordService()
    record_service.save_record(patient)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Patient patient = new Patient("Jane Smith");
        PatientRecordService recordService = new PatientRecordService();
        recordService.saveRecord(patient);
    }
}

class Patient {
    private String patientName;

    public Patient(String patientName) {
        this.patientName = patientName;
    }

    public String getPatientName() { return patientName; }
}

class PatientRecordService {
    public void saveRecord(Patient patient) {
        // Store diagnosis, prescriptions, visit history
        System.out.println("Saving medical record for: "
                           + patient.getPatientName());
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Patient {
public:
    explicit Patient(std::string patientName) : patientName(std::move(patientName)) {}
    std::string getPatientName() const { return patientName; }

private:
    std::string patientName;
};

class PatientRecordService {
public:
    void saveRecord(const Patient& patient) {
        // Store diagnosis, prescriptions, visit history
        std::cout << "Saving medical record for: " << patient.getPatientName() << std::endl;
    }
};

int main() {
    Patient patient("Jane Smith");
    PatientRecordService recordService;
    recordService.saveRecord(patient);
    return 0;
}
```

**csharp**

```csharp
using System;

class Patient
{
    private string patientName;

    public Patient(string patientName)
    {
        this.patientName = patientName;
    }

    public string GetPatientName() { return patientName; }
}

class PatientRecordService
{
    public void SaveRecord(Patient patient)
    {
        Console.WriteLine("Saving medical record for: "
                          + patient.GetPatientName());
    }
}

class Program
{
    static void Main(string[] args)
    {
        Patient patient = new Patient("Jane Smith");
        PatientRecordService recordService = new PatientRecordService();
        recordService.SaveRecord(patient);
    }
}
```

**go**

```go
package main

import "fmt"

type Patient struct {
	patientName string
}

func NewPatient(patientName string) *Patient {
	return &Patient{patientName: patientName}
}

func (p *Patient) GetPatientName() string { return p.patientName }

type PatientRecordService struct{}

func (s *PatientRecordService) SaveRecord(patient *Patient) {
	fmt.Println("Saving medical record for: " + patient.GetPatientName())
}

func main() {
	patient := NewPatient("Jane Smith")
	recordService := &PatientRecordService{}
	recordService.SaveRecord(patient)
}
```

You can change compliance rules, switch database providers, or restructure medical records entirely without touching the rest of the system.

---

#### Responsibility 3: Billing

This class handles the calculation of hospital charges.

**javascript**

```javascript
class BillingService {
    public double calculateBill(Patient patient, double consultationFee) {
        // Apply insurance deductions
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        System.out.println("Total bill for " + patient.getPatientName() 
                           + ": $" + finalAmount);
        return finalAmount;
    }
}
```

**python**

```python
class Patient:
    def __init__(self, patient_name):
        self.patient_name = patient_name

    def get_patient_name(self):
        return self.patient_name


class BillingService:
    """Handles the calculation of hospital charges, nothing else."""

    def calculate_bill(self, patient, consultation_fee):
        # Apply insurance deductions
        insurance_discount = 0.20 * consultation_fee
        final_amount = consultation_fee - insurance_discount
        print(f"Total bill for {patient.get_patient_name()}: ${final_amount}")
        return final_amount


if __name__ == "__main__":
    patient = Patient("Jane Smith")
    billing_service = BillingService()
    billing_service.calculate_bill(patient, 100.0)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Patient patient = new Patient("Jane Smith");
        BillingService billingService = new BillingService();
        billingService.calculateBill(patient, 100.0);
    }
}

class Patient {
    private String patientName;

    public Patient(String patientName) {
        this.patientName = patientName;
    }

    public String getPatientName() { return patientName; }
}

class BillingService {
    public double calculateBill(Patient patient, double consultationFee) {
        // Apply insurance deductions
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        System.out.println("Total bill for " + patient.getPatientName()
                           + ": $" + finalAmount);
        return finalAmount;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <iomanip>

class Patient {
public:
    explicit Patient(std::string patientName) : patientName(std::move(patientName)) {}
    std::string getPatientName() const { return patientName; }

private:
    std::string patientName;
};

class BillingService {
public:
    double calculateBill(const Patient& patient, double consultationFee) {
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        std::cout << "Total bill for " << patient.getPatientName()
                   << ": $" << std::fixed << std::setprecision(1) << finalAmount << std::endl;
        return finalAmount;
    }
};

int main() {
    Patient patient("Jane Smith");
    BillingService billingService;
    billingService.calculateBill(patient, 100.0);
    return 0;
}
```

**csharp**

```csharp
using System;

class Patient
{
    private string patientName;

    public Patient(string patientName)
    {
        this.patientName = patientName;
    }

    public string GetPatientName() { return patientName; }
}

class BillingService
{
    public double CalculateBill(Patient patient, double consultationFee)
    {
        double insuranceDiscount = 0.20 * consultationFee;
        double finalAmount = consultationFee - insuranceDiscount;
        Console.WriteLine("Total bill for " + patient.GetPatientName()
                          + ": $" + finalAmount.ToString("0.0"));
        return finalAmount;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Patient patient = new Patient("Jane Smith");
        BillingService billingService = new BillingService();
        billingService.CalculateBill(patient, 100.0);
    }
}
```

**go**

```go
package main

import "fmt"

type Patient struct {
	patientName string
}

func NewPatient(patientName string) *Patient {
	return &Patient{patientName: patientName}
}

func (p *Patient) GetPatientName() string { return p.patientName }

type BillingService struct{}

func (s *BillingService) CalculateBill(patient *Patient, consultationFee float64) float64 {
	insuranceDiscount := 0.20 * consultationFee
	finalAmount := consultationFee - insuranceDiscount
	fmt.Printf("Total bill for %s: $%.1f\n", patient.GetPatientName(), finalAmount)
	return finalAmount
}

func main() {
	patient := NewPatient("Jane Smith")
	billingService := &BillingService{}
	billingService.CalculateBill(patient, 100.0)
}
```

You can add new insurance providers, change tax rules, or introduce dynamic pricing without affecting scheduling, records, or emergency logic. Billing is completely isolated.

---

#### Responsibility 4: Emergency Dispatch

This class is responsible only for handling ambulance dispatch.

**javascript**

```javascript
class EmergencyDispatchService {
    public void dispatchAmbulance(Patient patient) {
        System.out.println("Emergency detected for: " + patient.getPatientName());
        System.out.println("Dispatching nearest ambulance to location...");
    }
}
```

**python**

```python
class Patient:
    def __init__(self, patient_name):
        self.patient_name = patient_name

    def get_patient_name(self):
        return self.patient_name


class EmergencyDispatchService:
    """Responsible only for handling ambulance dispatch."""

    def dispatch_ambulance(self, patient):
        print(f"Emergency detected for: {patient.get_patient_name()}")
        print("Dispatching nearest ambulance to location...")


if __name__ == "__main__":
    patient = Patient("Jane Smith")
    dispatch_service = EmergencyDispatchService()
    dispatch_service.dispatch_ambulance(patient)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Patient patient = new Patient("Jane Smith");
        EmergencyDispatchService dispatchService = new EmergencyDispatchService();
        dispatchService.dispatchAmbulance(patient);
    }
}

class Patient {
    private String patientName;

    public Patient(String patientName) {
        this.patientName = patientName;
    }

    public String getPatientName() { return patientName; }
}

class EmergencyDispatchService {
    public void dispatchAmbulance(Patient patient) {
        System.out.println("Emergency detected for: " + patient.getPatientName());
        System.out.println("Dispatching nearest ambulance to location...");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Patient {
public:
    explicit Patient(std::string patientName) : patientName(std::move(patientName)) {}
    std::string getPatientName() const { return patientName; }

private:
    std::string patientName;
};

class EmergencyDispatchService {
public:
    void dispatchAmbulance(const Patient& patient) {
        std::cout << "Emergency detected for: " << patient.getPatientName() << std::endl;
        std::cout << "Dispatching nearest ambulance to location..." << std::endl;
    }
};

int main() {
    Patient patient("Jane Smith");
    EmergencyDispatchService dispatchService;
    dispatchService.dispatchAmbulance(patient);
    return 0;
}
```

**csharp**

```csharp
using System;

class Patient
{
    private string patientName;

    public Patient(string patientName)
    {
        this.patientName = patientName;
    }

    public string GetPatientName() { return patientName; }
}

class EmergencyDispatchService
{
    public void DispatchAmbulance(Patient patient)
    {
        Console.WriteLine("Emergency detected for: " + patient.GetPatientName());
        Console.WriteLine("Dispatching nearest ambulance to location...");
    }
}

class Program
{
    static void Main(string[] args)
    {
        Patient patient = new Patient("Jane Smith");
        EmergencyDispatchService dispatchService = new EmergencyDispatchService();
        dispatchService.DispatchAmbulance(patient);
    }
}
```

**go**

```go
package main

import "fmt"

type Patient struct {
	patientName string
}

func NewPatient(patientName string) *Patient {
	return &Patient{patientName: patientName}
}

func (p *Patient) GetPatientName() string { return p.patientName }

type EmergencyDispatchService struct{}

func (s *EmergencyDispatchService) DispatchAmbulance(patient *Patient) {
	fmt.Println("Emergency detected for: " + patient.GetPatientName())
	fmt.Println("Dispatching nearest ambulance to location...")
}

func main() {
	patient := NewPatient("Jane Smith")
	dispatchService := &EmergencyDispatchService{}
	dispatchService.DispatchAmbulance(patient)
}
```

It does not touch billing or medical records. It just handles emergencies. If you integrate live GPS tracking or a new dispatch algorithm, this is the only class you touch.

## 5. Common Pitfalls While Applying SRP

SRP sounds simple on paper. But in real projects, developers fall into the same traps over and over. Here are the most common mistakes and how to avoid them.

---

##### 1. Splitting Too Much

Not every line of code deserves its own `class`. Some developers go overboard and create `AppointmentDateValidator`, `DoctorIdChecker`, `SlotAvailabilityVerifier`, and `ScheduleConflictDetector` when a single `AppointmentScheduler` would have been perfectly fine.

More classes does not mean better design. It means more files, more imports, more mental overhead, and a codebase that feels like a maze.

Group logic that **changes together** and **belongs together**. Cohesion matters as much as separation.

---

##### 2. Mistaking Methods for Responsibilities

Consider a `NotificationService` that handles multiple alert types:

**javascript**

```javascript
class NotificationService {
    public void sendAppointmentReminder() {}
    public void sendBillingAlert() {}
}
```

**python**

```python
class NotificationService:
    """Both methods share one responsibility: sending notifications."""

    def send_appointment_reminder(self, patient_name):
        print(f"Reminder: Upcoming appointment for {patient_name}")

    def send_billing_alert(self, patient_name, amount):
        print(f"Billing alert for {patient_name}: ${amount} due")


if __name__ == "__main__":
    notifier = NotificationService()
    notifier.send_appointment_reminder("Jane Smith")
    notifier.send_billing_alert("Jane Smith", 80.0)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationService notifier = new NotificationService();
        notifier.sendAppointmentReminder("Jane Smith");
        notifier.sendBillingAlert("Jane Smith", 80.0);
    }
}

class NotificationService {
    public void sendAppointmentReminder(String patientName) {
        System.out.println("Reminder: Upcoming appointment for " + patientName);
    }

    public void sendBillingAlert(String patientName, double amount) {
        System.out.println("Billing alert for " + patientName + ": $" + amount + " due");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <iomanip>

class NotificationService {
public:
    void sendAppointmentReminder(const std::string& patientName) {
        std::cout << "Reminder: Upcoming appointment for " << patientName << std::endl;
    }

    void sendBillingAlert(const std::string& patientName, double amount) {
        std::cout << "Billing alert for " << patientName << ": $" << std::fixed << std::setprecision(1) << amount << " due" << std::endl;
    }
};

int main() {
    NotificationService notifier;
    notifier.sendAppointmentReminder("Jane Smith");
    notifier.sendBillingAlert("Jane Smith", 80.0);
    return 0;
}
```

**csharp**

```csharp
using System;

class NotificationService
{
    public void SendAppointmentReminder(string patientName)
    {
        Console.WriteLine("Reminder: Upcoming appointment for " + patientName);
    }

    public void SendBillingAlert(string patientName, double amount)
    {
        Console.WriteLine("Billing alert for " + patientName + ": $" + amount.ToString("0.0") + " due");
    }
}

class Program
{
    static void Main(string[] args)
    {
        NotificationService notifier = new NotificationService();
        notifier.SendAppointmentReminder("Jane Smith");
        notifier.SendBillingAlert("Jane Smith", 80.0);
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationService struct{}

func (n *NotificationService) SendAppointmentReminder(patientName string) {
	fmt.Println("Reminder: Upcoming appointment for " + patientName)
}

func (n *NotificationService) SendBillingAlert(patientName string, amount float64) {
	fmt.Printf("Billing alert for %s: $%.1f due\n", patientName, amount)
}

func main() {
	notifier := &NotificationService{}
	notifier.SendAppointmentReminder("Jane Smith")
	notifier.SendBillingAlert("Jane Smith", 80.0)
}
```

A developer might split this into `AppointmentReminderSender` and `BillingAlertSender`. But both methods share the same core responsibility **sending notifications.** Splitting them just creates unnecessary boilerplate with zero real benefit.

If methods serve the same business purpose, they belong in the same `class`.

---

##### 3. Ignoring SRP in Small Utility Classes

Small classes feel harmless. So developers let them grow unchecked. Consider:

**javascript**

```javascript
class HospitalUtils {
    public void formatPatientReport() {}
    public void uploadRecordToCloud() {}
    public void sendDischargeSummary() {}
}
```

**python**

```python
class HospitalUtils:
    """Three unrelated reasons to change bundled into one 'harmless' utility class."""

    def format_patient_report(self, patient_name):
        print(f"Formatting report for: {patient_name}")

    def upload_record_to_cloud(self, patient_name):
        print(f"Uploading record to cloud for: {patient_name}")

    def send_discharge_summary(self, patient_name):
        print(f"Sending discharge summary to: {patient_name}")


if __name__ == "__main__":
    utils = HospitalUtils()
    utils.format_patient_report("Jane Smith")
    utils.upload_record_to_cloud("Jane Smith")
    utils.send_discharge_summary("Jane Smith")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        HospitalUtils utils = new HospitalUtils();
        utils.formatPatientReport("Jane Smith");
        utils.uploadRecordToCloud("Jane Smith");
        utils.sendDischargeSummary("Jane Smith");
    }
}

class HospitalUtils {
    public void formatPatientReport(String patientName) {
        System.out.println("Formatting report for: " + patientName);
    }

    public void uploadRecordToCloud(String patientName) {
        System.out.println("Uploading record to cloud for: " + patientName);
    }

    public void sendDischargeSummary(String patientName) {
        System.out.println("Sending discharge summary to: " + patientName);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class HospitalUtils {
public:
    void formatPatientReport(const std::string& patientName) {
        std::cout << "Formatting report for: " << patientName << std::endl;
    }

    void uploadRecordToCloud(const std::string& patientName) {
        std::cout << "Uploading record to cloud for: " << patientName << std::endl;
    }

    void sendDischargeSummary(const std::string& patientName) {
        std::cout << "Sending discharge summary to: " << patientName << std::endl;
    }
};

int main() {
    HospitalUtils utils;
    utils.formatPatientReport("Jane Smith");
    utils.uploadRecordToCloud("Jane Smith");
    utils.sendDischargeSummary("Jane Smith");
    return 0;
}
```

**csharp**

```csharp
using System;

class HospitalUtils
{
    public void FormatPatientReport(string patientName)
    {
        Console.WriteLine("Formatting report for: " + patientName);
    }

    public void UploadRecordToCloud(string patientName)
    {
        Console.WriteLine("Uploading record to cloud for: " + patientName);
    }

    public void SendDischargeSummary(string patientName)
    {
        Console.WriteLine("Sending discharge summary to: " + patientName);
    }
}

class Program
{
    static void Main(string[] args)
    {
        HospitalUtils utils = new HospitalUtils();
        utils.FormatPatientReport("Jane Smith");
        utils.UploadRecordToCloud("Jane Smith");
        utils.SendDischargeSummary("Jane Smith");
    }
}
```

**go**

```go
package main

import "fmt"

type HospitalUtils struct{}

func (u *HospitalUtils) FormatPatientReport(patientName string) {
	fmt.Println("Formatting report for: " + patientName)
}

func (u *HospitalUtils) UploadRecordToCloud(patientName string) {
	fmt.Println("Uploading record to cloud for: " + patientName)
}

func (u *HospitalUtils) SendDischargeSummary(patientName string) {
	fmt.Println("Sending discharge summary to: " + patientName)
}

func main() {
	utils := &HospitalUtils{}
	utils.FormatPatientReport("Jane Smith")
	utils.UploadRecordToCloud("Jane Smith")
	utils.SendDischargeSummary("Jane Smith")
}
```

Formatting logic changes when the report template changes. Upload logic changes when the cloud provider switches. Notification logic changes when the messaging system upgrades. Three independent reasons to change silently bundled into one "harmless" utility `class`.

Apply SRP early. Small classes become God Classes gradually, not overnight.

---

##### 4. Misreading "Reason to Change

This is the most dangerous pitfall because it feels logical on the surface.

A common bad interpretation: *"Only the hospital admin ever asks me to update this class, so it has one reason to change."*

Wrong. SRP is not about **who** requests the change. It is about **what kind** of change is being made. If your `PatientRecordService` also handles billing calculations, it has two distinct responsibilities even if the same manager asks for both updates on the same day.

Ask the right question: **Are these concerns cohesive, or are unrelated behaviors just sharing the same file?**

## 6. Common Questions About SRP

##### "Doesn't this create too many small classes?"

Yes. And that's fine.

More classes does not mean more complexity. It means complexity is **organized**. Each class is easier to read, test, and reuse. You're not adding confusion you're containing it.

---

##### "How small should a responsibility be?"

Here's a simple test:

> If you need the word **"and"** to describe your class, it has too many responsibilities.

*"This class schedules appointments **and** sends notifications."* Split it.

---

##### "Does SRP apply beyond classes?"

Absolutely. SRP works at every level:

- **Method** do one thing
- **Class** have one reason to change
- **Module** own one area of functionality
- **Service** serve one domain

It's a mindset, not just a class-level rule.

---

##### "Does SRP make testing easier?"

Much easier. When a class does one thing, you test one thing. No mocking half the system. No worrying about hidden side effects. Just clean, focused test cases.

---

##### "What if responsibilities are related?"

Related is fine. A `NotificationService` that sends appointment reminders, billing alerts, and discharge summaries that's one responsibility. But the moment it starts generating PDFs or updating records, split it up.

---

##### "Is SRP just another rule?"

No. Think of it as a **tool for managing change.**

When something breaks, SRP limits the blast radius. When requirements shift, SRP tells you exactly where to go. Use it wisely, not blindly.
