# Entity and Attributes

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/entity-and-attributes

Every database begins with a question that has nothing to do with SQL. What does this business need to remember? A hospital remembers patients and doctors and visits. Each of those things is an entity and the facts you keep about each one are its attributes. Get them right and the tables almost design themselves. Get them wrong and you spend years fixing a column with three phone numbers in it.

![Patient entity where patient_id becomes the PRIMARY KEY and address becomes one column per part. Phone numbers get their own table and age is worked out in a query](../images/entity-and-attributes/overview.png)

*Each kind of attribute lands in the schema in its own way.*

This lesson starts Module 2 on data modelling. You will learn what an entity is and how to find entities in plain requirements. It covers strong and weak entities and every kind of attribute with the table design each one needs. A story from a pathology lab in Davangere shows the harm a stored age causes. The demo builds the fixed design in SQLite.

---

## 1. Understanding the Words

Data modelling has a small vocabulary that textbooks and interviewers share.

| Term | Meaning | Lab Example |
|---|---|---|
| Entity | A real world thing the business keeps facts about | Patient |
| Entity type | The definition shared by all things of one kind | Patient with name and address |
| Entity instance | One particular thing of that type | Nagaraj K |
| Entity set | All instances of a type at one moment | Every patient row today |
| Attribute | One fact kept about each instance | Date of birth |
| Domain | The values an attribute may take | Six digit pincodes |
| Key attribute | Unique for every instance | Patient id |
| Weak entity | Cannot be identified without its owner | A tube inside a booking |

People often say entity when they mean entity type. Just remember that a type becomes a table and an instance becomes a row.

> 💡 **Think of It Like This**
> 
> Think about a family ration card. Every card in the state has the same format. It shows a card number and an address with house and village and pincode. Inside is a list of members with a serial number and a date of birth for each.
> 
> Member 2 means nothing until you say member 2 on card 4471. If the card is cancelled its members leave the scheme too. Nobody prints a member's age because it would be wrong next year.
> 
> **The card format is the entity type and each family's card is an instance. The card number is the key attribute and the address is a composite attribute. Members behave like a weak entity with the serial number as the partial key. Age is derived from the stored date of birth.**

---

## 2. Finding Entities in Requirements

Business people never hand you a list of tables. They describe their work in sentences and you pick out the nouns. Here is how a lab owner might put it.

```plaintext
A patient books one or more tests at a collection centre or asks for home collection.
Each booking gets a booking number. Our staff draw blood into tubes and every tube
label carries the booking number and a tube number. We print a report with the
patient's name and age and the result of each test next to its reference range.
```

Test each noun with two questions. Can you point at one and tell it apart from the rest? Is it created and changed and closed on its own? If yes it is an entity. If it only describes some other noun it is an attribute.

![A noun with its own identity and life is an entity and gets a table. A noun that describes another noun is an attribute and gets a column. Anything else such as the lab itself is not stored](../images/entity-and-attributes/finder.png)

*Two questions sort almost every noun.*

| Noun | Verdict | Why |
|---|---|---|
| patient | Entity | Has an identity and returns for years |
| test | Entity | Has a code and a price and a reference range |
| booking | Entity | Created and paid and cancelled on its own |
| tube | Weak entity | Only makes sense inside its booking |
| booking number | Key attribute | Identifies one booking |
| report | Depends | A printout is not an entity but a signed report that gets amended is one |
| lab | Not stored | There is only one so nothing needs telling apart |

The result belongs to a pair of one booking and one test. Facts like that live on relationships which the coming lessons handle.

> **Golden Rule**
> 
> A noun is an entity when the business must tell one from another and follow its life. A noun that only describes something is an attribute.

---

## 3. Strong and Weak Entities

Most entities can identify themselves. Some can only be identified through an owner.

- **Strong Entity**: Has its own key like booking_no and exists even when nothing points to it.
- **Weak Entity**: A tube is only tube 2 of booking B2611. Its key is the owner key plus a partial key and it cannot exist without that owner.

![A Booking owns one to many Sample tubes. The tube key is booking_id plus tube_no. Cancelling the booking removes its tubes](../images/entity-and-attributes/weak.png)

*A weak entity borrows its identity from the owner.*

The owner is called the identifying entity. In SQL the primary key of the weak table includes the owner key and the foreign key usually has `ON DELETE CASCADE`.

```sql
CREATE TABLE sample_tubes (
  booking_id INTEGER NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  tube_no    INTEGER NOT NULL,
  cap_colour TEXT    NOT NULL,
  PRIMARY KEY (booking_id, tube_no)
);
```

Loan instalments and invoice lines and hostel rooms work the same way. Room 12 means nothing until you name the block. Some teams give a weak table its own surrogate id because their framework prefers one. Keep a UNIQUE rule on owner key plus partial key or two rows for tube 2 can sneak into one booking.

---

## 4. Kinds of Attributes

Attributes come in three pairs plus keys. Each pair answers a different question about the value.

| Kind | Meaning | Lab Example |
|---|---|---|
| Simple | Cannot be split into useful parts | pincode |
| Composite | Made of parts you may need alone | address with house and city and pincode |
| Single valued | One value per instance | date of birth |
| Multivalued | Many values for one instance | phone numbers |
| Stored | Saved as it is | date of birth |
| Derived | Worked out from other data | age or tubes per booking |
| Key | Unique for every instance | booking_no |
| Partial key | Unique only inside one owner | tube_no |

One attribute can be several kinds at once. A home address plus an office address is composite and multivalued together and textbooks call that a complex attribute.

- **Composite is a choice.** Split an address only if the business uses the parts. A lab that plans home visits by pincode needs pincode as its own column.
- **Names are tricky in India.** Many people have one name or go by initials. Separate first and last name columns break for them so one full_name column is often safer.
- **Multivalued hides in plain sight.** Phones and email addresses and allergies all look like one box on a paper form.

In Chen notation an entity is a rectangle and a weak entity is a double rectangle. Attributes are ovals with key names underlined. A double oval marks a multivalued attribute and a dashed oval marks a derived one. The next lesson draws full diagrams.

---

## 5. Turning Attributes Into Tables

Each kind has a standard way into a relational schema. Simple attributes become columns and keys become PRIMARY KEY or UNIQUE. Composite and multivalued and derived ones need more thought.

![A first design puts two phones in one text column and keeps a typed age. After mapping there is a phones table with split address columns and a computed age](../images/entity-and-attributes/mapping.png)

*Patient facts before and after mapping.*

On the left no query can group the address by pincode and the typed age never moves. The right side splits the composite and moves the multivalued phones out.

```sql
CREATE TABLE patients (
  id            INTEGER PRIMARY KEY,
  full_name     TEXT NOT NULL,
  date_of_birth TEXT NOT NULL,
  house         TEXT NOT NULL,
  area          TEXT NOT NULL,
  city          TEXT NOT NULL,
  pincode       TEXT NOT NULL
);

CREATE TABLE patient_phones (
  patient_id INTEGER NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  phone      TEXT    NOT NULL,
  PRIMARY KEY (patient_id, phone)
);
```

Why not phone1 and phone2 and phone3 columns? A fourth number has nowhere to go and every search must check three places. The rule that one cell holds one value is first normal form and Module 4 covers it.

Derived attributes are usually computed. Work out age from the date of birth and the report date.

```sql
SELECT full_name,
       (CAST(strftime('%Y', :report_date) AS INTEGER)
        - CAST(strftime('%Y', date_of_birth) AS INTEGER))
       - (strftime('%m-%d', :report_date) < strftime('%m-%d', date_of_birth)) AS age
FROM patients;
```

PostgreSQL shortens this with `date_part('year', age(report_date, date_of_birth))`. A generated column suits values built from the same row such as a full address. It cannot hold age because age depends on the date you ask.

Store a derived value only for speed or when it is a fact frozen at a moment. A bill keeps the amount it charged because test prices will change later.

---

## 6. Choosing Data Types and Domains

Every attribute needs a type and a domain. The type says how the value is stored and the domain says which values make sense.

| Attribute | Type | Domain |
|---|---|---|
| full_name | VARCHAR(100) | Not empty |
| date_of_birth | DATE | A real date not in the future |
| pincode | CHAR(6) | Six digits and the first is not zero |
| phone | VARCHAR(10) | Ten digits starting with 6 or 7 or 8 or 9 |
| cap_colour | VARCHAR(10) | lavender or yellow or blue or grey |
| fee | NUMERIC(10,2) | Zero or more |

- Keep codes you never do sums on as text because a number type drops leading zeros.
- Use a real date type. SQLite has none so store ISO text like 2007-03-14 and check it.
- Never use FLOAT for money. Use NUMERIC or whole paise in an integer.
- Write the domain into the schema with NOT NULL and CHECK. The Database Constraints lesson at the end of this module lists every kind of rule.

> **Golden Rule**
> 
> Choose a type from what you do with the value and not from how it looks. A pincode looks like a number but nobody adds two pincodes.

---

## 7. A Real Story: The Patient Who Never Aged

Davangere sits in the middle of Karnataka and draws patients from many nearby towns.

A pathology lab in Davangere had three collection centres and a home visit service. Owner Dr Shwetha Halappa had about 38,000 patients on record. Its old patients table had one column each for name and age and phone and address.

One morning a nephrologist called. His patient was 61 but the kidney report said 58. The report used age to work out a kidney function score and the wrong age made the kidneys look healthier than they were. The age had been typed at the first visit three years earlier.

![Age typed as 58 at the first visit was saved as a number. Three years later the report still said 58 and the kidney score used it](../images/entity-and-attributes/stale-age.png)

*A derived value stored once and never refreshed.*

There was more. The phone column held entries like 9845012345 / 9900123456. A patient calling from the second number was not found so the desk created a fresh record. The pincode sat buried in one address line so staff planned visit routes by hand.

Developer Girish Hosmani was asked to fix the model before a fourth centre opened.

> 💡 **Step by Step**
> 
> - He listed every noun in the way staff described their work.
> - Patient and test and centre and booking became entities. Sample tubes became a weak entity owned by the booking.
> - The age column was replaced by date_of_birth and reports worked out age on the day.
> - Address was split into house and area and city and pincode.
> - Phone numbers moved to their own table with a row per number.
> - Domain checks were added for pincodes and phones and dates.
> - About 1,900 duplicate patients turned up by matching phones. Staff merged them by hand because couples often share a number.

The next kidney report printed the right age. Route planning became a query that runs in a second. A patient calling from any of their numbers was found on the first search.

---

## 8. Build the Lab Model in SQLite

This demo builds the fixed design from the story. It finds patients by any phone and works out age at each booking. Then it groups visits by pincode and tests the weak entity and the domain rules.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE patients (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    date_of_birth TEXT NOT NULL CONSTRAINT dob_is_a_real_date CHECK (date(date_of_birth) IS date_of_birth),
    house TEXT NOT NULL,
    area TEXT NOT NULL,
    city TEXT NOT NULL,
    pincode TEXT NOT NULL CONSTRAINT pincode_six_digits CHECK (pincode GLOB '[1-9][0-9][0-9][0-9][0-9][0-9]')
  );
  CREATE TABLE patient_phones (
    patient_id INTEGER NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
    phone TEXT NOT NULL CONSTRAINT indian_mobile CHECK (phone GLOB '[6-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    PRIMARY KEY (patient_id, phone)
  );
  CREATE TABLE bookings (
    id INTEGER PRIMARY KEY,
    booking_no TEXT NOT NULL UNIQUE,
    patient_id INTEGER NOT NULL REFERENCES patients(id),
    booked_on TEXT NOT NULL,
    home_collection INTEGER NOT NULL CHECK (home_collection IN (0, 1))
  );
  CREATE TABLE sample_tubes (
    booking_id INTEGER NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    tube_no INTEGER NOT NULL CHECK (tube_no BETWEEN 1 AND 9),
    cap_colour TEXT NOT NULL CHECK (cap_colour IN ('lavender', 'yellow', 'blue', 'grey')),
    PRIMARY KEY (booking_id, tube_no)
  );

  INSERT INTO patients VALUES
    (1, 'Nagaraj K', '1965-06-02', '14 2nd Cross', 'MCC B Block', 'Davangere', '577004'),
    (2, 'Shobha N', '1970-09-18', '14 2nd Cross', 'MCC B Block', 'Davangere', '577004'),
    (3, 'Spandana R', '2007-03-14', '7 Temple Road', 'Vidyanagar', 'Davangere', '577005');
  INSERT INTO patient_phones VALUES (1, '9845012345'), (1, '9900123456'), (2, '9845012345'), (3, '7760012345');
  INSERT INTO bookings VALUES
    (1, 'B2401', 1, '2024-01-10', 0),
    (2, 'B2611', 1, '2026-11-01', 1),
    (3, 'B2612', 2, '2026-11-01', 1),
    (4, 'B2613', 3, '2026-11-01', 1);
  INSERT INTO sample_tubes VALUES (2, 1, 'lavender'), (2, 2, 'yellow'), (3, 1, 'grey');
`);

const run = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};

const count = (sql) => db.prepare(sql).get().n;

console.log(`patient instances: ${count("SELECT COUNT(*) AS n FROM patients")}`);
for (const r of db.prepare("SELECT id, full_name, area, pincode FROM patients").all()) {
  console.log(`  ${r.id}  ${r.full_name}  ${r.area}  ${r.pincode}`);
}
console.log("");

console.log("phones stored as one row per number:");
for (const r of db.prepare("SELECT p.full_name, group_concat(ph.phone, ' and ') AS phones FROM patients p JOIN patient_phones ph ON ph.patient_id = p.id GROUP BY p.id").all()) {
  console.log(`  ${r.full_name}: ${r.phones}`);
}
const findByPhone = db.prepare("SELECT group_concat(p.full_name, ' and ') AS names FROM patient_phones ph JOIN patients p ON p.id = ph.patient_id WHERE ph.phone = ?");
for (const phone of ["9900123456", "9845012345"]) console.log(`  search ${phone} finds ${findByPhone.get(phone).names}`);
console.log("");

console.log("age derived from date_of_birth at each booking:");
const ageSql = `SELECT b.booking_no, p.full_name,
  (CAST(strftime('%Y', b.booked_on) AS INTEGER) - CAST(strftime('%Y', p.date_of_birth) AS INTEGER))
  - (strftime('%m-%d', b.booked_on) < strftime('%m-%d', p.date_of_birth)) AS age
  FROM bookings b JOIN patients p ON p.id = b.patient_id ORDER BY b.id`;
for (const r of db.prepare(ageSql).all()) console.log(`  ${r.booking_no}  ${r.full_name}  age ${r.age}`);
console.log("");

console.log("home collections grouped by pincode:");
for (const r of db.prepare("SELECT p.pincode, COUNT(*) AS n FROM bookings b JOIN patients p ON p.id = b.patient_id WHERE b.home_collection = 1 GROUP BY p.pincode ORDER BY p.pincode").all()) {
  console.log(`  ${r.pincode}: ${r.n} ${r.n === 1 ? "visit" : "visits"}`);
}
console.log("");

console.log("sample tubes are a weak entity:");
for (const r of db.prepare("SELECT b.booking_no, t.tube_no, t.cap_colour FROM sample_tubes t JOIN bookings b ON b.id = t.booking_id ORDER BY b.id, t.tube_no").all()) {
  console.log(`  ${r.booking_no} tube ${r.tube_no}  ${r.cap_colour}`);
}
run("tube 2 again for B2611", "INSERT INTO sample_tubes VALUES (2, 2, 'blue')");
run("tube 1 for booking id 9", "INSERT INTO sample_tubes VALUES (9, 1, 'blue')");
db.exec("DELETE FROM bookings WHERE booking_no = 'B2611'");
console.log(`  tubes left after B2611 is cancelled: ${count("SELECT COUNT(*) AS n FROM sample_tubes WHERE booking_id = 2")}`);
console.log("");

console.log("domain checks:");
run("pincode 57700", "INSERT INTO patients VALUES (4, 'Test', '1990-01-01', '1', 'Area', 'Davangere', '57700')");
run("date of birth 14/03/2007", "INSERT INTO patients VALUES (5, 'Test', '14/03/2007', '1', 'Area', 'Davangere', '577001')");
run("phone 1234567890", "INSERT INTO patient_phones VALUES (3, '1234567890')");
```

Save the file as entity_attributes.mjs and run `node entity_attributes.mjs` in a terminal.

```plaintext
patient instances: 3
  1  Nagaraj K  MCC B Block  577004
  2  Shobha N  MCC B Block  577004
  3  Spandana R  Vidyanagar  577005

phones stored as one row per number:
  Nagaraj K: 9845012345 and 9900123456
  Shobha N: 9845012345
  Spandana R: 7760012345
  search 9900123456 finds Nagaraj K
  search 9845012345 finds Nagaraj K and Shobha N

age derived from date_of_birth at each booking:
  B2401  Nagaraj K  age 58
  B2611  Nagaraj K  age 61
  B2612  Shobha N  age 56
  B2613  Spandana R  age 19

home collections grouped by pincode:
  577004: 2 visits
  577005: 1 visit

sample tubes are a weak entity:
  B2611 tube 1  lavender
  B2611 tube 2  yellow
  B2612 tube 1  grey
  tube 2 again for B2611: refused (UNIQUE constraint failed: sample_tubes.booking_id, sample_tubes.tube_no)
  tube 1 for booking id 9: refused (FOREIGN KEY constraint failed)
  tubes left after B2611 is cancelled: 0

domain checks:
  pincode 57700: refused (CHECK constraint failed: pincode_six_digits)
  date of birth 14/03/2007: refused (CHECK constraint failed: dob_is_a_real_date)
  phone 1234567890: refused (CHECK constraint failed: indian_mobile)
```

Here is what each part of the code does.

1. **patients.** One row per instance with the address split into parts and a checked date of birth.
2. **patient_phones.** The multivalued attribute in its own table keyed by patient plus number.
3. **sample_tubes.** A weak entity keyed by booking plus tube number that goes when its booking goes.
4. **The age query.** Works out age from date_of_birth and the booking date. No column stores it.
5. **run.** Tries one statement and prints whether it was saved or refused.

Nobody edited the record of Nagaraj K yet his age moved from 58 to 61. Searching 9845012345 returns two people so a phone number cannot be the key of a person. Cancelling B2611 removed its tubes because a weak entity cannot outlive its owner.

Try these changes yourself.

1. Add a second address for a patient and decide whether addresses now need their own table.
2. Add a tube_count column to bookings and watch it drift after one more tube is inserted.
3. Give sample_tubes its own id column and keep a UNIQUE rule on booking_id and tube_no.

---

## 9. Common Mistakes

These show up in first schemas again and again.

- Storing age instead of date of birth.
- Packing several phone numbers into one text column.
- Adding phone1 and phone2 and phone3 columns.
- Using a phone number or an email as the key of a person.
- Storing pincodes and phone numbers as integers.
- Making a table for every noun even when it only describes another one.

---

## 10. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| What is an entity? | A real world object or event that the business stores facts about. |
| Entity type versus entity instance? | The type is the definition and becomes a table. An instance is one thing and becomes a row. |
| What is a weak entity? | One with no full key of its own that depends on an owner for identity. |
| Composite versus multivalued attribute? | Composite has parts like an address. Multivalued has many values like phone numbers. |
| How do you map a multivalued attribute? | Into a separate table holding the owner key and the value. |
| Why not store age? | It is derived from date of birth and goes stale. |
| When would you store a derived value? | For read speed or when it is a fact frozen at a moment such as a bill amount. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- An entity is something the business must remember and an instance is one of them.
- Entities are nouns with their own identity and their own life.
- Weak entities borrow the owner key and add a partial key.
- Attributes are simple or composite and single or multivalued and stored or derived.
- Composite becomes columns and multivalued becomes a table. Derived is usually computed.
- Pick types from how a value is used and enforce its domain in the schema.

The next lesson **Entity Relationship Diagrams** draws these entities and attributes as one picture and adds the relationships between them.
