# Functional Dependencies

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/functional-dependencies

Every normal form is a rule about functional dependencies. A functional dependency says that one group of columns decides another. A cab number tells you its seat count and a driver id tells you the driver's phone. Get these rules right and the tables almost draw themselves. Get one wrong and the schema promises something the business never said.

![Rows that match on X match on Y. Full dependencies stay with the key while 2NF removes partial ones and 3NF removes transitive ones](../images/functional-dependencies/overview.png)

*One idea and the three shapes it takes.*

This lesson reads dependencies from business rules and sorts them into trivial and full and partial and transitive. It derives rules with Armstrong's axioms and tests them with closure. Then it shrinks a messy rule list to a minimal cover. A cab operator in Mussoorie shows what one rule read from winter data cost.

---

## 1. Understanding the Words

These terms appear in every normalization question.

| Term | Meaning |
|---|---|
| Functional dependency | Rows that agree on X always agree on Y. Written `X → Y` |
| Determinant | The left side X |
| Dependent | The right side Y |
| Trivial dependency | Y is part of X so it always holds |
| Full dependency | Y needs every column of the key |
| Partial dependency | Y depends on part of a composite key |
| Transitive dependency | Y reaches the key only through a non key column |
| Closure X+ | Every column X can derive |
| Minimal cover | The smallest equivalent rule list |

> 💡 **Think of It Like This**
> 
> Think about a car number plate such as UK 07 AB 4321. The plate tells you the owner. Its first part UK 07 names the RTO and that RTO sits in Dehradun.
> 
> Your building's parking register has one line per car per month. Whether the fee was paid needs plate and month. The owner needs only the plate. Every car there has a UK 07 plate today but a neighbour from Nagpur may bring an MH 31 car.
> 
> **Plate to owner is a functional dependency. Plate and month to fee paid is a full dependency. Using plate and month to find the owner is partial because the month is spare. Plate to RTO to city is transitive. All UK 07 plates in one building is sample data and not a rule.**

---

## 2. What X → Y Really Means

Take the trip sheet a cab operator keeps. Each row is one cab on one day.

```plaintext
cab_no  trip_date   route_code  cab_type  seats  fare  driver_id  driver_name      driver_phone
C04     2026-04-11  DHN         SUV       7      3800  D02        Jagdish Kandari  90000 20002
C09     2026-04-11  DHN         sedan     4      2800  D07        Mahipal Rautela  90000 20007
C04     2026-04-12  KEM         SUV       7      2600  D19        Gajendra Sajwan  90000 20019
C11     2026-04-12  DHN         SUV       7      3800  D11        Kundan Pundir    90000 20011
```

`X → Y` is read as X determines Y. Any two rows with the same X must have the same Y. `cab_no → seats` holds because C04 always has 7 seats. Different X values may still share a Y. C04 and C11 both have 7.

- **Direction matters.** `cab_no → cab_type` holds but the reverse fails because many cabs are SUVs.
- **Either side can be a group.** `route_code, cab_type → fare` needs both columns to decide the fare.

A dependency is trivial when its right side sits inside its left side. `cab_no, trip_date → cab_no` always holds and says nothing. Only non trivial dependencies carry business meaning. If the two sides share no column it is completely non trivial.

---

## 3. Reading Dependencies From Business Rules

Dependencies are facts about the business. Ask its people and write each answer as a rule.

| What the Owner Said | Dependency |
|---|---|
| Each cab has a fixed type and seat count | `cab_no → cab_type, seats` |
| Every morning the dispatcher gives each cab one route and one driver | `cab_no, trip_date → route_code, driver_id` |
| The fare chart has one price per route for each cab type | `route_code, cab_type → fare` |
| A driver has one name and one phone on file | `driver_id → driver_name, driver_phone` |

Rows only tell you what has not failed yet. This query hunts for a counterexample to `cab_no → driver_id`.

```sql
SELECT cab_no, COUNT(DISTINCT driver_id) AS drivers
FROM trip_sheet
GROUP BY cab_no
HAVING COUNT(DISTINCT driver_id) > 1;
```

Winter rows return nothing because each cab kept one driver by chance. April relief drivers broke it at once.

![Winter trips of cab C04 all have D02 and an April trip has relief driver D19](../images/functional-dependencies/sample.png)

*A pattern in winter rows is not a rule.*

Winter rows also suggested `route_code → fare` because each route ran with one cab type. The real rule needs the cab type too. A missing left column is as wrong as an invented rule.

> **Golden Rule**
> 
> Write every dependency next to the sentence from the business that justifies it. A dependency with no sentence behind it is only a guess.

---

## 4. Full and Partial and Transitive Dependencies

The trip sheet is keyed by `cab_no` with `trip_date` and we call that the trip key. Other columns depend on it in three ways.

![The trip key fully decides route and driver. Cab type and seats need only cab_no. Driver details come through driver_id and the fare comes through route and cab type](../images/functional-dependencies/map.png)

*How each column depends on the trip key.*

| Dependency | Kind | Why |
|---|---|---|
| `cab_no, trip_date → route_code` | Full | A cab runs different routes on different days |
| `cab_no, trip_date → driver_id` | Full | Neither the cab nor the day alone names it |
| `cab_no → cab_type, seats` | Partial | Half of the trip key is enough |
| `driver_id → driver_phone` | Transitive | The key gives the driver and the driver gives the phone |
| `route_code, cab_type → fare` | Transitive | It goes through two columns that form no key |

A partial dependency needs a key of two or more columns. A transitive one is a chain `key → Y → Z` where Y is not a key. Both make facts repeat.

- **Partial Leads to 2NF**: Second normal form removes dependencies on part of a key.
- **Transitive Leads to 3NF**: Third normal form removes non key columns that hang off other non key columns.

---

## 5. Armstrong's Axioms

A few rules imply many more. Three axioms derive them all. They are sound since they never derive a false rule and complete since they derive every valid one.

| Axiom | Rule | Example |
|---|---|---|
| Reflexivity | If Y is inside X then `X → Y` | `cab_no, trip_date → cab_no` |
| Augmentation | If `X → Y` then `XZ → YZ` | `cab_no → seats` gives `cab_no, trip_date → seats, trip_date` |
| Transitivity | If `X → Y` and `Y → Z` then `X → Z` | The trip key gives driver_id and driver_id gives the phone |

Three shortcuts come straight from the axioms.

| Derived Rule | Rule | Example |
|---|---|---|
| Union | `X → Y` and `X → Z` give `X → YZ` | Joins the two cab rules into one |
| Decomposition | `X → YZ` gives `X → Y` and `X → Z` | The reverse of union |
| Pseudo transitivity | `X → Y` and `WY → Z` give `WX → Z` | `cab_no → cab_type` and the fare rule give `route_code, cab_no → fare` |

Here is a proof that the trip key decides the fare.

1. `cab_no → cab_type` is given.
2. Augment it with trip_date to get `cab_no, trip_date → cab_type, trip_date`. Decomposition keeps the cab_type part.
3. `cab_no, trip_date → route_code` is given.
4. Union of steps 2 and 3 gives `cab_no, trip_date → route_code, cab_type`.
5. Transitivity with `route_code, cab_type → fare` gives `cab_no, trip_date → fare`.

Decomposition works on the right side only. The fare rule never gives `route_code → fare`.

---

## 6. Attribute Closure Step by Step

Axiom proofs are slow. Closure gets the same answers with a simple loop.

1. Start the result with the columns of X.
2. Add the right side of every rule whose left side is fully in the result.
3. Repeat until a pass adds nothing.
4. The result is X+ and it holds every column that X decides.

![The trip key grows to all 9 columns while cab_no alone stops at 3](../images/functional-dependencies/closure.png)

*The trip key reaches every column while cab_no stalls.*

Closure answers three questions.

- **Does a rule follow?** `X → Y` follows exactly when Y is inside X+. The closure of cab_no has 3 columns so `cab_no → driver_id` does not follow.
- **Is X a super key?** Yes when X+ holds every column.
- **Which keys exist?** A column that no rule produces must be in every key. Here `cab_no` and `trip_date` already reach all 9 columns together so the trip key is the only key.

---

## 7. Minimal Cover

The owner and the dispatcher and the accountant gave these six overlapping rules.

```plaintext
1  cab_no                  →  cab_type, seats
2  cab_no, trip_date       →  route_code, driver_id, cab_type
3  route_code, cab_type    →  fare
4  cab_no, trip_date       →  fare
5  driver_id               →  driver_name
6  driver_id, driver_name  →  driver_phone
```

A minimal cover says the same with nothing spare. Each right side has one column and no left column is extra and no rule follows from the others.

![Splitting gives 9 rules. Trimming removes trip_date and driver_name from two left sides. Dropping the trip key fare rule leaves 7](../images/functional-dependencies/cover.png)

*Three passes and nothing spare is left.*

1. **Split right sides.** Rule 1 becomes two rules and rule 2 becomes three.
2. **Trim left sides.** Drop one left column and check by closure that the rest still reaches the right side. trip_date is spare in the cab_type part of rule 2 which then copies rule 1. driver_name is spare in rule 6 because driver_id reaches it through rule 5.
3. **Drop redundant rules.** Hide one rule and close its left side over the rest. Rule 4 goes since fare is still reached through rules 1 and 2 and 3.

```plaintext
cab_no                →  cab_type
cab_no                →  seats
cab_no, trip_date     →  route_code
cab_no, trip_date     →  driver_id
route_code, cab_type  →  fare
driver_id             →  driver_name
driver_id             →  driver_phone
```

Another checking order can give a different cover that is just as correct.

---

## 8. From Dependencies to Tables

Group the cover by left side and each group becomes a table keyed by that left side. Here is the same data before and after.

```plaintext
trip_sheet  (key: cab_no, trip_date)
cab_no  trip_date   route_code  cab_type  seats  fare  driver_id  driver_name      driver_phone
C04     2026-04-11  DHN         SUV       7      3800  D02        Jagdish Kandari  90000 20002
C04     2026-04-12  KEM         SUV       7      2600  D19        Gajendra Sajwan  90000 20019
C11     2026-04-12  DHN         SUV       7      3800  D11        Kundan Pundir    90000 20011
```

The partial dependency `cab_no → cab_type, seats` repeats SUV and 7 on every C04 trip. The transitive ones repeat each phone and each fare.

```plaintext
cabs                     fares                       drivers
cab_no  cab_type  seats  route_code  cab_type  fare  driver_id  driver_name      driver_phone
C04     SUV       7      DHN         SUV       3800  D02        Jagdish Kandari  90000 20002
C11     SUV       7      KEM         SUV       2600  D11        Kundan Pundir    90000 20011
                                                     D19        Gajendra Sajwan  90000 20019
trips
cab_no  trip_date   route_code  driver_id
C04     2026-04-11  DHN         D02
C04     2026-04-12  KEM         D19
C11     2026-04-12  DHN         D11
```

```sql
CREATE TABLE cabs (
  cab_no   TEXT    PRIMARY KEY,
  cab_type TEXT    NOT NULL,
  seats    INTEGER NOT NULL
);

CREATE TABLE fares (
  route_code TEXT    NOT NULL,
  cab_type   TEXT    NOT NULL,
  fare       INTEGER NOT NULL,
  PRIMARY KEY (route_code, cab_type)
);

CREATE TABLE drivers (
  driver_id    TEXT PRIMARY KEY,
  driver_name  TEXT NOT NULL,
  driver_phone TEXT NOT NULL
);

CREATE TABLE trips (
  cab_no     TEXT NOT NULL REFERENCES cabs (cab_no),
  trip_date  TEXT NOT NULL,
  route_code TEXT NOT NULL,
  driver_id  TEXT NOT NULL REFERENCES drivers (driver_id),
  PRIMARY KEY (cab_no, trip_date)
);
```

Declared constraints enforce `X → Y` only when X is a key of the table that holds Y. So the trip sheet accepts a second phone for D02 while drivers refuses it. The 3NF lesson shows why grouping a minimal cover this way always works.

---

## 9. Interview Exercises

Try each one before reading the answer.

**Exercise 1.** `R(ABCDEF)` has `A → BC` and `CD → E` and `E → F`. Find the key and name each dependency.

**Answer.** No rule produces A or D so every key needs both. AD+ adds B and C then E then F so AD is the only key. `A → BC` is partial. `CD → E` and `E → F` are transitive because CD and E are not keys.

**Exercise 2.** `R(ABCD)` has `AB → C` and `C → D` and `D → A`. Does `C → A` hold and what are the keys?

**Answer.** C+ is ACD so `C → A` holds. B is never produced so it sits in every key. AB and BC and BD each reach all four columns with no spare column so all three are keys.

**Exercise 3.** Find a minimal cover of `A → BC` and `B → C` and `AB → D`.

**Answer.** Split into four single rules. B is spare in `AB → D` because A+ already has B. `A → C` follows from `A → B` and `B → C` so it goes. The cover is `A → B` and `B → C` and `A → D`.

---

## 10. A Real Story: The Driver Who Was at Home

Mussoorie sits on a ridge above Dehradun and fills with families every summer. Cabs take them to Kempty Falls and Dhanaulti.

A cab operator there runs 18 cabs for about 40 hotels. Owner Trilok Panwar asked developer Deepti Mamgain for a booking app in January. Three months of trip sheets showed each cab with one driver across 640 trips. So she put driver_id on the cabs table and trip slips and guest SMS and allowances read it from there.

In April Trilok hired 6 relief drivers so everyone got a weekly day off. The dispatcher noted the real driver on paper because the app had no place for it. Guests called the number in their SMS and reached drivers sitting at home. The ₹450 allowance for 212 relief trips went to regular drivers and left the relief drivers ₹95,400 short.

![Winter trips put driver_id on the cabs table. April relief drivers led to guests calling drivers at home and 212 allowances paid to the wrong people](../images/functional-dependencies/story.png)

*A rule read from winter rows paid the wrong people.*

Trilok paid them himself and asked Deepti why.

> 💡 **Step by Step**
> 
> - She sat with Trilok and the dispatcher and wrote one sentence per rule such as a driver is given to a cab each morning.
> - Each sentence became a dependency. Cab to driver had no sentence behind it.
> - Closure found one candidate key and the minimal cover had seven rules.
> - driver_id moved to a trips table keyed by cab and date. Drivers and fares got their own tables.
> - The April register was typed in and every allowance was worked out again.
> - The dispatcher screen now records each trip's driver before the SMS goes out.

In May relief drivers drove 268 trips and every allowance reached the right person.

---

## 11. Test Dependencies and Closure in SQLite

This demo tests four dependencies on winter and April rows. It runs closure and finds the key and logs each minimal cover step. Then it splits the trip sheet and solves the exercises.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const value = (sql) => Object.values(db.prepare(sql).get())[0];

const letters = (xs) => xs.every((x) => x.length === 1);
const side = (xs, sep) => (letters(xs) ? xs.join("") : xs.join(sep));
const show = ([left, right]) => `${side(left, " + ")} → ${side(right, ", ")}`;

const COLS = ["cab_no", "trip_date", "route_code", "cab_type", "seats", "fare", "driver_id", "driver_name", "driver_phone"];
const CABS = { C04: ["SUV", 7], C09: ["sedan", 4], C11: ["SUV", 7] };
const FARES = { "DHN SUV": 3800, "DHN sedan": 2800, "KEM SUV": 2600, "KEM sedan": 1800, "DDN SUV": 2200, "DDN sedan": 1500 };
const DRIVERS = {
  D02: ["Jagdish Kandari", "90000 20002"],
  D07: ["Mahipal Rautela", "90000 20007"],
  D11: ["Kundan Pundir", "90000 20011"],
  D19: ["Gajendra Sajwan", "90000 20019"],
  D21: ["Sohan Bartwal", "90000 20021"],
};
const winter = [
  ["C04", "2026-01-10", "DHN", "D02"],
  ["C09", "2026-01-10", "KEM", "D07"],
  ["C11", "2026-01-17", "DDN", "D11"],
  ["C04", "2026-02-07", "DDN", "D02"],
  ["C09", "2026-02-07", "KEM", "D07"],
  ["C11", "2026-02-14", "DHN", "D11"],
  ["C04", "2026-03-07", "DHN", "D02"],
  ["C09", "2026-03-14", "KEM", "D07"],
];
const april = [
  ["C04", "2026-04-11", "DHN", "D02"],
  ["C09", "2026-04-11", "DHN", "D07"],
  ["C11", "2026-04-11", "KEM", "D11"],
  ["C04", "2026-04-12", "KEM", "D19"],
  ["C09", "2026-04-12", "DDN", "D21"],
  ["C11", "2026-04-12", "DHN", "D11"],
];

db.exec(`
  CREATE TABLE trip_sheet (
    cab_no       TEXT    NOT NULL,
    trip_date    TEXT    NOT NULL,
    route_code   TEXT    NOT NULL,
    cab_type     TEXT    NOT NULL,
    seats        INTEGER NOT NULL,
    fare         INTEGER NOT NULL,
    driver_id    TEXT    NOT NULL,
    driver_name  TEXT    NOT NULL,
    driver_phone TEXT    NOT NULL,
    PRIMARY KEY (cab_no, trip_date)
  ) STRICT
`);
const addTrip = db.prepare("INSERT INTO trip_sheet VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
const load = (rows) => {
  for (const [cab, day, route, driver] of rows) {
    addTrip.run(cab, day, route, ...CABS[cab], FARES[`${route} ${CABS[cab][0]}`], driver, ...DRIVERS[driver]);
  }
};

const breaks = ([left, right]) => {
  const cols = [...left, ...right].join(", ");
  const seen = new Map();
  for (const r of db.prepare(`SELECT DISTINCT ${cols} FROM trip_sheet ORDER BY ${cols}`).all()) {
    const k = left.map((c) => r[c]).join(" + ");
    seen.set(k, [...(seen.get(k) ?? []), right.map((c) => r[c]).join(" + ")]);
  }
  const bad = [...seen].find(([, vs]) => vs.length > 1);
  return bad ? `broken because ${bad[0]} has ${bad[1].join(" and ")}` : "no counterexample yet";
};
const SEEN = [
  [["cab_no"], ["driver_id"]],
  [["route_code"], ["fare"]],
  [["route_code", "cab_type"], ["fare"]],
  [["cab_no"], ["cab_type"]],
];

load(winter);
console.log(`1. Dependencies in the January to March rows (${value("SELECT COUNT(*) FROM trip_sheet")} trips)`);
for (const fd of SEEN) console.log(`  ${show(fd)}: ${breaks(fd)}`);
load(april);
console.log(`After the April rows arrive (${value("SELECT COUNT(*) FROM trip_sheet")} trips)`);
for (const fd of SEEN) console.log(`  ${show(fd)}: ${breaks(fd)}`);
console.log("");

const closure = (start, rules, log) => {
  const have = new Set(start);
  let grew = true;
  while (grew) {
    grew = false;
    for (const [left, right] of rules) {
      const added = right.filter((a) => !have.has(a));
      if (added.length && left.every((a) => have.has(a))) {
        added.forEach((a) => have.add(a));
        if (log) console.log(`  ${side(left, " + ")} is known so add ${added.join(" and ")}`);
        grew = true;
      }
    }
  }
  return [...have];
};
const ordered = (xs, attrs) => attrs.filter((a) => xs.includes(a));
const subsets = (attrs) => Array.from({ length: (1 << attrs.length) - 1 }, (_, i) => attrs.filter((_, b) => (i + 1) & (1 << b)));
const keysOf = (attrs, rules) => {
  const supers = subsets(attrs).filter((s) => closure(s, rules).length === attrs.length);
  const keys = supers.filter((k) => k.every((c) => closure(k.filter((x) => x !== c), rules).length < attrs.length));
  return { supers: supers.length, keys };
};

const RULES = [
  [["cab_no"], ["cab_type", "seats"]],
  [["cab_no", "trip_date"], ["route_code", "driver_id"]],
  [["route_code", "cab_type"], ["fare"]],
  [["driver_id"], ["driver_name", "driver_phone"]],
];
console.log("2. Closure with the four business rules");
for (const start of [["cab_no", "trip_date"], ["cab_no"], ["route_code", "cab_no"]]) {
  console.log(`Closure of ${side(start, " + ")}`);
  const got = closure(start, RULES, true);
  console.log(`  result: ${got.length} of ${COLS.length} columns`);
}
console.log("Does the rule follow?");
for (const [left, right] of [[["cab_no"], ["driver_id"]], [["cab_no", "trip_date"], ["fare"]], [["route_code"], ["fare"]], [["route_code", "cab_no"], ["fare"]]]) {
  const yes = right.every((a) => closure(left, RULES).includes(a));
  console.log(`  ${show([left, right])}: ${yes ? "yes" : "no"}`);
}
const trip = keysOf(COLS, RULES);
console.log(`Super keys: ${trip.supers} of ${(1 << COLS.length) - 1} column groups`);
console.log(`Candidate keys: ${trip.keys.map((k) => side(k, " + ")).join("  |  ")}`);
console.log("");

const minimalCover = (rules, log) => {
  let f = rules.flatMap(([l, r]) => r.map((a) => [l, [a]]));
  log(`  step 1: ${rules.length} rules split into ${f.length}`);
  f = f.map(([l, r]) => {
    let left = l;
    for (const a of l) {
      const rest = left.filter((x) => x !== a);
      if (rest.length && closure(rest, f).includes(r[0])) {
        log(`  step 2: ${a} is spare in ${show([left, r])}`);
        left = rest;
      }
    }
    return [left, r];
  });
  const seen = new Set();
  f = f.filter((fd) => {
    const k = show(fd);
    if (seen.has(k)) log(`  step 2: ${k} is now a copy so it goes`);
    return !seen.has(k) && seen.add(k);
  });
  for (let i = 0; i < f.length; ) {
    const rest = f.filter((_, j) => j !== i);
    if (closure(f[i][0], rest).includes(f[i][1][0])) {
      log(`  step 3: ${show(f[i])} follows from the rest so it goes`);
      f = rest;
    } else i++;
  }
  return f;
};
const classify = ([left, right], key) => {
  if (left.includes(right[0])) return "trivial";
  if (left.every((a) => key.includes(a))) return left.length < key.length ? "partial" : "full";
  return "transitive";
};

const COLLECTED = [
  [["cab_no"], ["cab_type", "seats"]],
  [["cab_no", "trip_date"], ["route_code", "driver_id", "cab_type"]],
  [["route_code", "cab_type"], ["fare"]],
  [["cab_no", "trip_date"], ["fare"]],
  [["driver_id"], ["driver_name"]],
  [["driver_id", "driver_name"], ["driver_phone"]],
];
console.log("3. Minimal cover of the six collected rules");
const cover = minimalCover(COLLECTED, console.log);
console.log(`Minimal cover with ${cover.length} rules`);
for (const fd of cover) console.log(`  ${show(fd).padEnd(36)} ${classify(fd, trip.keys[0])}`);
console.log("");

db.exec(`
  CREATE TABLE cabs (
    cab_no   TEXT    PRIMARY KEY,
    cab_type TEXT    NOT NULL,
    seats    INTEGER NOT NULL
  ) STRICT;
  CREATE TABLE fares (
    route_code TEXT    NOT NULL,
    cab_type   TEXT    NOT NULL,
    fare       INTEGER NOT NULL,
    PRIMARY KEY (route_code, cab_type)
  ) STRICT;
  CREATE TABLE drivers (
    driver_id    TEXT PRIMARY KEY,
    driver_name  TEXT NOT NULL,
    driver_phone TEXT NOT NULL
  ) STRICT;
  CREATE TABLE trips (
    cab_no     TEXT NOT NULL REFERENCES cabs (cab_no),
    trip_date  TEXT NOT NULL,
    route_code TEXT NOT NULL,
    driver_id  TEXT NOT NULL REFERENCES drivers (driver_id),
    PRIMARY KEY (cab_no, trip_date)
  ) STRICT;
  INSERT INTO cabs SELECT DISTINCT cab_no, cab_type, seats FROM trip_sheet;
  INSERT INTO fares SELECT DISTINCT route_code, cab_type, fare FROM trip_sheet;
  INSERT INTO drivers SELECT DISTINCT driver_id, driver_name, driver_phone FROM trip_sheet;
  INSERT INTO trips SELECT cab_no, trip_date, route_code, driver_id FROM trip_sheet;
`);
console.log("4. One table for each left side of the cover");
console.log(`  ${["cabs", "fares", "drivers", "trips"].map((t) => `${t} ${value(`SELECT COUNT(*) FROM ${t}`)} rows`).join(" | ")}`);
const differ = value(`
  SELECT COUNT(*) FROM (
    SELECT t.cab_no, t.trip_date, t.route_code, c.cab_type, c.seats, f.fare, t.driver_id, d.driver_name, d.driver_phone
    FROM trips t
    JOIN cabs c ON c.cab_no = t.cab_no
    JOIN fares f ON f.route_code = t.route_code AND f.cab_type = c.cab_type
    JOIN drivers d ON d.driver_id = t.driver_id
    EXCEPT SELECT * FROM trip_sheet
  )`);
console.log(`  joining them back gives ${value("SELECT COUNT(*) FROM trips")} rows and ${differ} differ from the trip sheet`);
console.log(`  trip sheet takes a second phone for D02: ${run("INSERT INTO trip_sheet VALUES ('C04', '2026-04-13', 'DDN', 'SUV', 7, 2200, 'D02', 'Jagdish Kandari', '90000 29999')")}`);
console.log(`  driver_id → driver_phone in the trip sheet is now ${breaks([["driver_id"], ["driver_phone"]])}`);
console.log(`  drivers takes a second phone for D02: ${run("INSERT INTO drivers VALUES ('D02', 'Jagdish Kandari', '90000 29999')")}`);
console.log(`  fares takes a second DHN SUV fare: ${run("INSERT INTO fares VALUES ('DHN', 'SUV', 4100)")}`);
console.log(`  trips takes relief driver D21 on C04: ${run("INSERT INTO trips VALUES ('C04', '2026-04-13', 'DHN', 'D21')")}`);
console.log(`  trips takes unknown driver D30: ${run("INSERT INTO trips VALUES ('C11', '2026-04-13', 'KEM', 'D30')")}`);
console.log("");

const R = (s) => s.split("");
const parse = (text) => text.split(" ").map((x) => x.split(">").map(R));
console.log("5. Interview exercises");
const e1 = parse("A>BC CD>E E>F");
const k1 = keysOf(R("ABCDEF"), e1);
console.log(`Exercise 1  R(ABCDEF) with ${e1.map(show).join(" and ")}`);
console.log(`  AD+ = ${ordered(closure(R("AD"), e1), R("ABCDEF")).join("")} and candidate keys: ${k1.keys.map((k) => k.join("")).join(" ")}`);
console.log(`  ${minimalCover(e1, () => {}).map((fd) => `${show(fd)} ${classify(fd, k1.keys[0])}`).join(" | ")}`);
const e2 = parse("AB>C C>D D>A");
console.log(`Exercise 2  R(ABCD) with ${e2.map(show).join(" and ")}`);
console.log(`  C+ = ${ordered(closure(R("C"), e2), R("ABCD")).join("")} so C → A ${closure(R("C"), e2).includes("A") ? "holds" : "does not hold"}`);
console.log(`  candidate keys: ${keysOf(R("ABCD"), e2).keys.map((k) => k.join("")).join(" ")}`);
const e3 = parse("A>BC B>C AB>D");
console.log(`Exercise 3  minimal cover of ${e3.map(show).join(" and ")}`);
const c3 = minimalCover(e3, console.log);
console.log(`  cover: ${c3.map(show).join(" and ")}`);
```

Save the file as functional_dependencies.mjs and run `node functional_dependencies.mjs` in a terminal.

```plaintext
1. Dependencies in the January to March rows (8 trips)
  cab_no → driver_id: no counterexample yet
  route_code → fare: no counterexample yet
  route_code + cab_type → fare: no counterexample yet
  cab_no → cab_type: no counterexample yet
After the April rows arrive (14 trips)
  cab_no → driver_id: broken because C04 has D02 and D19
  route_code → fare: broken because DDN has 1500 and 2200
  route_code + cab_type → fare: no counterexample yet
  cab_no → cab_type: no counterexample yet

2. Closure with the four business rules
Closure of cab_no + trip_date
  cab_no is known so add cab_type and seats
  cab_no + trip_date is known so add route_code and driver_id
  route_code + cab_type is known so add fare
  driver_id is known so add driver_name and driver_phone
  result: 9 of 9 columns
Closure of cab_no
  cab_no is known so add cab_type and seats
  result: 3 of 9 columns
Closure of route_code + cab_no
  cab_no is known so add cab_type and seats
  route_code + cab_type is known so add fare
  result: 5 of 9 columns
Does the rule follow?
  cab_no → driver_id: no
  cab_no + trip_date → fare: yes
  route_code → fare: no
  route_code + cab_no → fare: yes
Super keys: 128 of 511 column groups
Candidate keys: cab_no + trip_date

3. Minimal cover of the six collected rules
  step 1: 6 rules split into 9
  step 2: trip_date is spare in cab_no + trip_date → cab_type
  step 2: driver_name is spare in driver_id + driver_name → driver_phone
  step 2: cab_no → cab_type is now a copy so it goes
  step 3: cab_no + trip_date → fare follows from the rest so it goes
Minimal cover with 7 rules
  cab_no → cab_type                    partial
  cab_no → seats                       partial
  cab_no + trip_date → route_code      full
  cab_no + trip_date → driver_id       full
  route_code + cab_type → fare         transitive
  driver_id → driver_name              transitive
  driver_id → driver_phone             transitive

4. One table for each left side of the cover
  cabs 3 rows | fares 6 rows | drivers 5 rows | trips 14 rows
  joining them back gives 14 rows and 0 differ from the trip sheet
  trip sheet takes a second phone for D02: saved
  driver_id → driver_phone in the trip sheet is now broken because D02 has 90000 20002 and 90000 29999
  drivers takes a second phone for D02: refused (UNIQUE constraint failed: drivers.driver_id)
  fares takes a second DHN SUV fare: refused (UNIQUE constraint failed: fares.route_code, fares.cab_type)
  trips takes relief driver D21 on C04: saved
  trips takes unknown driver D30: refused (FOREIGN KEY constraint failed)

5. Interview exercises
Exercise 1  R(ABCDEF) with A → BC and CD → E and E → F
  AD+ = ABCDEF and candidate keys: AD
  A → B partial | A → C partial | CD → E transitive | E → F transitive
Exercise 2  R(ABCD) with AB → C and C → D and D → A
  C+ = ACD so C → A holds
  candidate keys: AB BC BD
Exercise 3  minimal cover of A → BC and B → C and AB → D
  step 1: 3 rules split into 4
  step 2: B is spare in AB → D
  step 3: A → C follows from the rest so it goes
  cover: A → B and B → C and A → D
```

Here is what each part of the code does.

1. **trip_sheet.** 8 winter trips and 6 April trips.
2. **breaks.** Reports the first left value that has two right values.
3. **closure.** Fires each rule whose left side is known until nothing new appears.
4. **keysOf.** Tries all 511 column groups and keeps the minimal super keys.
5. **minimalCover.** Splits and trims and drops rules with each step logged.
6. **The four tables.** One per left side. Joining them returns the trip sheet.

Winter rows back two dependencies that April breaks. Only one of 128 super keys is minimal. The trip sheet takes a second D02 phone that drivers refuses.

Try these changes yourself.

1. Add a rule that cab type decides seats and rebuild the cover.
2. Remove rule 5 and see whether rule 6 can still be trimmed.
3. Change the fare of one April DHN SUV trip and watch which dependency breaks.

---

## 12. Common Mistakes

These show up in schema reviews and in DBMS rounds.

- Reading dependencies off sample rows and building tables on them.
- Writing the arrow the wrong way round such as type decides cab.
- Splitting a left side so the fare rule turns into `route_code → fare`.
- Calling a dependency partial when the key has a single column.
- Keeping a rule in a minimal cover whose left side has a spare column.

---

## 13. Interview Questions

These come up in almost every normalization round.

| Question | Short Answer |
|---|---|
| What is a functional dependency? | `X → Y` means rows that agree on X agree on Y. |
| How is full different from partial? | Full uses the whole key. Partial uses part of a composite key. |
| What is a transitive dependency? | `key → Y → Z` where Y is not a key. |
| Name Armstrong's axioms. | Reflexivity and augmentation and transitivity. |
| How do you test whether X → Y follows? | Compute X+ and check that it contains Y. |
| What is a minimal cover? | An equivalent list with single right sides and no spare left columns or redundant rules. |
| Can sample data prove a dependency? | No. It can only show that one is broken. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- `X → Y` means equal X values force equal Y values.
- Dependencies come from business rules and rows can only refute them.
- Trivial dependencies always hold and say nothing.
- Partial dependencies lead to 2NF and transitive ones lead to 3NF.
- Armstrong's axioms derive every valid rule.
- X+ tests rules and finds keys.
- A minimal cover grouped by left side gives the tables.

The next lesson **First Normal Form (1NF)** starts the normal forms by asking for one value in every cell.
