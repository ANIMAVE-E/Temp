# SQL Injection

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/sql-injection

A carrier types Krishnapatnam into a load search box and the API pastes it inside a SQL string. Someone else types `zzz' UNION SELECT load_id, carrier, rate FROM rates --` instead. Now the database runs a query you never wrote and returns every sealed rate. This is **SQL injection**. User input became part of the query's structure instead of staying a value.

![Glued input ends the string with a quote so the database parses the attacker's SQL. A bound parameter travels apart so the database parses only your SQL](../images/sql-injection/overview.png)

*Same input and two very different queries.*

This lesson walks through classic payloads and blind and second order injection. It covers bound parameters and allow lists for the parts that cannot be bound. Then come ORM escape hatches and stored procedures and least privilege users with a short look at NoSQL injection and detection. A load board in Hospet shows one carrier reading sealed rates for three weeks before a node:sqlite demo.

---

## 1. Understanding the Words

These terms come up in every injection review.

- **SQL injection:** Input that changes a query's structure instead of filling a value.
- **Payload:** The attack text such as `' OR 1=1 --`.
- **Bound parameter:** A value sent apart from the SQL text and marked by a placeholder like `?` or `$1`.
- **Prepared statement:** SQL parsed once with placeholders and run with many values.
- **Blind injection:** Nothing useful comes back so answers are read from a count or a delay.
- **Second order injection:** Input saved safely and later pasted into another query.
- **Least privilege:** The API's database user holds only the rights its queries need.

> 💡 **Think of It Like This**
> 
> Think about booking a gas cylinder by phone. A clerk writes your words on the delivery sheet and the delivery boy does whatever it says. Add that house 14 gets two free cylinders and that becomes an order too.
> 
> An IVR line was recorded before anyone called. It reads your key presses only as a consumer number. It can book cylinders but cannot change the price list.
> 
> **The delivery sheet is SQL glued from strings and the extra words are the payload. A recorded menu is a prepared statement and its number slot is a bound parameter. An IVR that cannot touch prices is a least privilege database user.**

---

## 2. How Injection Happens

The database cannot tell which characters you wrote and which ones the user wrote. It only sees one string.

```js
const sql = `SELECT name, role FROM users
  WHERE name = '${req.body.name}' AND pass_hash = '${hash(req.body.password)}'`;
```

Type `admin' --` as the name and the database receives the query below.

```sql
SELECT name, role FROM users
  WHERE name = 'admin' --' AND pass_hash = '6f1c09ab...'
```

1. The quote after admin closes the string your code opened.
2. Two dashes start a comment so the password check is never read.
3. What is left is valid SQL that returns the admin row.

The input did not break the query. It rewrote it. Any path that lets input cross from data into syntax is an injection hole.

---

## 3. Classic Payloads Step by Step

Most attacks combine four tricks.

| Payload | What It Does | When It Works |
|---|---|---|
| `' OR 1=1 --` | Adds a condition that always holds | Any string value in a WHERE clause |
| `admin' --` | Ends the string and comments out the rest | Logins and lookups |
| `' UNION SELECT name, pass_hash, role FROM users --` | Adds rows from another table | Column count and types match |
| `'; DROP TABLE loads; --` | Runs a second statement | The driver accepts several statements |

**Always true conditions.** The search `listed = 1 AND route LIKE '%...%'` becomes `listed = 1 AND route LIKE '%' OR 1=1`. AND binds tighter than OR so unlisted loads come back as well.

**UNION.** The attacker finds the column count with `ORDER BY 1` and then 2 and 3 until one fails. Then any table the database user sees is readable.

**Stacked queries.** SQL Server runs them freely and mysql2 only with `multipleStatements` on. node-postgres runs them when a call has no parameters because it then uses the simple query protocol.

**Comments.** Two dashes start a comment almost everywhere. MySQL wants a space after them and also takes `#`. An inline `/**/` replaces a space so `UNION/**/SELECT` slips past filters looking for the plain words.

---

## 4. Blind Injection

Hiding SQL errors and results feels like a fix. It only slows the attack.

![The attacker asks if letter 1 of the admin hash is above 7. A count of 4 means yes and 0 means no. Four answers fix one hex letter](../images/sql-injection/blind.png)

*One yes or no per request is enough to read any value.*

Any visible difference works as an answer. One hex letter takes four questions so a 32 letter hash takes 128 requests.

- **Boolean based**: The reply changes with the answer. A count or a page length or a 200 against a 404 is enough.
- **Time based**: The reply never changes. The probe calls `pg_sleep(3)` or `SLEEP(3)` when the guess holds and the attacker reads the delay.

> **Golden Rule**
> 
> No error on screen does not mean safe. If input can change the query an attacker can read your data one answer at a time.

---

## 5. Second Order Injection

Sometimes the attack waits in your own database. The insert was safe and a later query trusts the data.

![Signup stores the name admin'-- safely. A later password change glues the stored name into an UPDATE so the admin password changes](../images/sql-injection/second-order.png)

*The payload sleeps in a safe row until another query wakes it.*

Rows from your own tables are still user input that took a detour. Here the WHERE clause became `name = 'admin'`. Report jobs and nightly exports often hide this bug. Bind every query and key updates by the session's user id.

---

## 6. The Real Fix: Bound Parameters

Send the SQL text and the values separately. The database parses the text before it looks at any value.

```js
await pg.query("SELECT name, role FROM users WHERE name = $1 AND pass_hash = $2", [name, passHash]);

await mysql.execute("SELECT name, role FROM users WHERE name = ? AND pass_hash = ?", [name, passHash]);

db.prepare("SELECT name, role FROM users WHERE name = ? AND pass_hash = ?").all(name, passHash);
```

A value full of quotes and dashes is compared as text and matches nobody. PostgreSQL receives values in a separate Bind message so they never pass through the parser. mysql2 `query` fills placeholders on the client with tested escaping which still beats your own.

Escaping quotes by hand fails in several ways.

- **Numbers have no quotes.** `tonnes >= ${min}` lets `0 UNION SELECT ...` through untouched.
- **Backslashes.** MySQL treats a backslash as an escape so `\' OR 1=1 --` survives quote doubling.
- **Character sets.** Old encodings such as GBK once let one byte swallow the added backslash.
- **One missed spot.** Everyone must remember it everywhere forever.

> **Golden Rule**
> 
> Never build SQL text from user input. Values travel as bound parameters and names come from an allow list.

---

## 7. Parts of SQL That Cannot Be Parameters

Placeholders stand only for values. Some parts of a query are not values.

| Part | Why a Placeholder Fails | Safe Way |
|---|---|---|
| Table and column names | A bound value is a string and not a name | Map client words to fixed names |
| ORDER BY direction | ASC and DESC are keywords | Pick the keyword in code from asc or desc |
| LIMIT and OFFSET | Some MySQL drivers bind it as text and LIMIT fails | Parse an integer and clamp it |
| IN lists | One placeholder holds one value | One placeholder per item or `= ANY($1)` |

```js
const REPORTS = new Map([["loads", "loads"], ["payouts", "carrier_payouts"]]);
const DIRS = new Map([["asc", "ASC"], ["desc", "DESC"]]);

const table = REPORTS.get(req.query.report);
const dir = DIRS.get(req.query.dir ?? "desc");
if (!table || !dir) return res.status(400).json({ error: "invalid_report" });
const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);

const { rows } = await pg.query(
  `SELECT * FROM ${table} WHERE shipper_id = $1 ORDER BY created_at ${dir} LIMIT $2`,
  [shipperId, limit],
);
```

Only Map values reach the SQL text as in the Sorting lesson. Quoting a name with `format('%I')` blocks syntax tricks but still lets a client pick any table.

---

## 8. ORMs and Stored Procedures Have Escape Hatches

ORMs and query builders bind values for you until you reach for a raw helper.

| Library | Injectable | Safe |
|---|---|---|
| Prisma | `$queryRawUnsafe(`... ${q}`)` | `$queryRaw`... ${q}`` as a tagged template |
| Knex | `whereRaw(`route = '${q}'`)` | `whereRaw("route = ?", [q])` |
| Sequelize | `sequelize.query(`... ${q}`)` or `literal(q)` | `sequelize.query(sql, { bind: [q] })` with `$1` |
| TypeORM | `.where(`route = '${q}'`)` | `.where("route = :route", { route: q })` |

A tagged template is safe because the library gets the text pieces and the values apart. Without the tag the same characters build one plain string. Lint for template strings passed to query functions.

Moving SQL into a stored procedure does not help if the procedure glues strings itself.

```sql
CREATE FUNCTION loads_on(route_text text) RETURNS SETOF loads AS $$
BEGIN
  RETURN QUERY EXECUTE 'SELECT * FROM loads WHERE route = ''' || route_text || '''';
END $$ LANGUAGE plpgsql;
```

The API may bind its call yet the function pastes the value back into text. Bind inside too.

```sql
RETURN QUERY EXECUTE format('SELECT * FROM %I WHERE route = $1', 'loads') USING route_text;
```

`%I` quotes a name and `USING` binds the value. MySQL has `EXECUTE stmt USING @route` and SQL Server has `sp_executesql` with parameters.

---

## 9. Least Privilege Database Users

Parameters stop injection. Least privilege limits the damage when one query slips through.

![As the table owner injected statements read every sealed rate and drop loads and write a server file. As loadboard_api all three are refused](../images/sql-injection/privilege.png)

*The same injected statements under two database users.*

```sql
CREATE ROLE loadboard_api LOGIN PASSWORD '...';
GRANT SELECT, INSERT, UPDATE ON loads, users TO loadboard_api;
GRANT INSERT ON rates TO loadboard_api;
ALTER ROLE loadboard_api SET statement_timeout = '3s';
```

- Run migrations with a separate owner role and give reports a read only role.
- In MySQL never grant FILE so `INTO OUTFILE` and `LOAD_FILE` stay closed. In SQL Server keep `xp_cmdshell` off.
- A short statement timeout caps slow probes and heavy scans.

---

## 10. NoSQL Injection in Brief

MongoDB has no SQL text yet the same idea applies. Operators can arrive inside a JSON body.

```js
const match = await otps.findOne({ phone: req.body.phone, code: req.body.code });
```

```json
{ "phone": "9844000000", "code": { "$ne": "" } }
```

The filter now matches any code that is not empty so the attacker logs in without the SMS. `$gt` and `$regex` work the same way and `$where` even runs JavaScript inside the database.

- Check that each field is a string before it reaches a filter.
- Turn on `sanitizeFilter` in Mongoose 6 or newer so objects with $ keys get wrapped in `$eq`.
- Never pass a whole request body as a filter or as update data.

---

## 11. Detecting Attempts and the Limits of a WAF

Attacks leave traces long before they succeed. Watch for them.

- Bursts of SQL syntax errors such as PostgreSQL code 42601 from one client.
- `UNION` or `pg_sleep` or `/**/` inside query strings.
- Hundreds of near identical requests that differ by one character.
- Replies exactly three or five seconds slower than usual.

A web application firewall matches known patterns at the edge. Comments and mixed case and encoding slip past it and many skip JSON bodies. Some even block real names like D'Mello. Treat it as an early warning and not a fix.

Test your own API with sqlmap on staging.

```bash
sqlmap -u "https://staging.loadboard.example/loads?route=Hospet&min_tonnes=100" --batch --level 3 --risk 2
```

Run it only on systems you own or have written permission to test. Probing others is an offence under the IT Act in India.

---

## 12. A Real Story: The Sealed Rates One Carrier Could Read

Hospet sits near the iron ore mines of the Ballari belt. Trucks leave all day with ore for the ports.

A startup there runs a load board where 14 shippers post loads and about 600 truck owners bid a sealed rate per tonne. Founder Rukhsar Mulla once ran a transport office. Developer Chetan Badiger wrote the Node.js API on PostgreSQL.

Chetan knew about injection. His helper doubled every quote in text filters but min_tonnes was a number so it went in bare. A cloud WAF rule blocked UNION SELECT. Every query ran as the postgres superuser.

In March one carrier won 41 of 56 loads on the Hospet to Krishnapatnam route in three weeks. Each winning rate sat exactly ₹5 per tonne below the next. Other owners told Rukhsar the board was rigged.

Chetan found 3,800 requests from that account to /loads over two nights. Early ones failed with UNION column count errors. Later ones put `UNION/**/SELECT` in the number filter and got sealed rates back. A stacked query had also raised his on time score from 71 to 98 percent.

![The carrier hides UNION behind an inline comment so the WAF misses it. The quote helper has nothing to escape in a number so sealed rates come back](../images/sql-injection/story.png)

*Escaping covered every text filter and missed one number.*

Rukhsar barred the account that night and told every truck owner.

> 💡 **Step by Step**
> 
> - Every query moved to bound parameters and the quote helper was deleted.
> - min_tonnes became an integer from 1 to 2,000.
> - The API now runs as loadboard_api with no DDL rights. It can insert sealed rates but never read them.
> - A separate job opens the rates after closing.
> - Clients get a generic error with a request id.
> - Five SQL errors from one client in an hour raise an alert and sqlmap runs on staging weekly.

Wins spread across 23 carriers the next month.

---

## 13. Attack and Fix a Load API in Node.js

This demo runs each attack on an in memory SQLite load board with glued SQL and then with bound parameters.

The code needs Node.js 22.13 or newer and uses no packages.

```js
import { DatabaseSync } from "node:sqlite";
import { scryptSync } from "node:crypto";

const hash = (pass) => scryptSync(pass, "demo-salt", 16).toString("hex");
const clean = (text) => String(text).replaceAll("'", "''");

function openDb() {
  const db = new DatabaseSync(":memory:");
  db.exec(`
    CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT UNIQUE, pass_hash TEXT, role TEXT, note TEXT);
    CREATE TABLE loads (id INTEGER PRIMARY KEY, route TEXT, tonnes INTEGER, listed INTEGER);
    CREATE TABLE rates (load_id INTEGER, carrier TEXT, rate INTEGER);
  `);
  const user = db.prepare("INSERT INTO users (name, pass_hash, role) VALUES (?, ?, ?)");
  user.run("admin", hash("Pellet#Gate88"), "admin");
  user.run("shipper", hash("ore2026"), "shipper");
  user.run("carrier7", hash("tipper77"), "carrier");
  const load = db.prepare("INSERT INTO loads (route, tonnes, listed) VALUES (?, ?, ?)");
  load.run("Hospet to Krishnapatnam", 300, 1);
  load.run("Hospet to Chennai", 240, 1);
  load.run("Ballari to Krishnapatnam", 180, 1);
  load.run("Hospet to Krishnapatnam", 600, 0);
  const rate = db.prepare("INSERT INTO rates VALUES (?, ?, ?)");
  rate.run(1, "carrier3", 1610);
  rate.run(1, "carrier9", 1585);
  rate.run(2, "carrier3", 1720);
  return db;
}

const glued = {
  login: (db, name, pass) => db.prepare(`SELECT name, role FROM users WHERE name = '${name}' AND pass_hash = '${hash(pass)}'`).all(),
  search: (db, route) => db.prepare(`SELECT id, route, tonnes FROM loads WHERE listed = 1 AND route LIKE '%${route}%'`).all(),
  escaped: (db, route, min) => db.prepare(`SELECT id, route, tonnes FROM loads WHERE listed = 1 AND route LIKE '%${clean(route)}%' AND tonnes >= ${clean(min)}`).all(),
  count: (db, route) => db.prepare(`SELECT count(*) AS n FROM loads WHERE listed = 1 AND route LIKE '%${route}%'`).get().n,
  saveNote: (db, id, note) => db.exec(`UPDATE users SET note = '${note}' WHERE id = ${id}`),
  changePassword: (db, id, pass) => {
    const { name } = db.prepare("SELECT name FROM users WHERE id = ?").get(id);
    db.prepare(`UPDATE users SET pass_hash = '${hash(pass)}' WHERE name = '${name}'`).run();
  },
};

const bound = {
  login: (db, name, pass) => db.prepare("SELECT name, role FROM users WHERE name = ? AND pass_hash = ?").all(name, hash(pass)),
  search: (db, route) => db.prepare("SELECT id, route, tonnes FROM loads WHERE listed = 1 AND route LIKE '%' || ? || '%'").all(route),
  heavy: (db, route, min) => {
    const tonnes = Number(min);
    if (!Number.isInteger(tonnes) || tonnes < 1 || tonnes > 2000) return "400 min_tonnes must be a whole number from 1 to 2000";
    return db.prepare("SELECT id, route, tonnes FROM loads WHERE listed = 1 AND route LIKE '%' || ? || '%' AND tonnes >= ?").all(route, tonnes);
  },
  count: (db, route) => db.prepare("SELECT count(*) AS n FROM loads WHERE listed = 1 AND route LIKE '%' || ? || '%'").get(route).n,
  saveNote: (db, id, note) => db.prepare("UPDATE users SET note = ? WHERE id = ?").run(note, id),
  changePassword: (db, id, pass) => db.prepare("UPDATE users SET pass_hash = ? WHERE id = ?").run(hash(pass), id),
};

const show = (rows) => {
  if (typeof rows === "string") return rows;
  if (!rows.length) return "no rows";
  return rows.map((r) => Object.values(r).join(" | ")).join("\n      ");
};
const line = (label, rows) => console.log(`  ${label}\n      ${show(rows)}`);

const probe = (i, letter) => `zzz' OR substr((SELECT pass_hash FROM users WHERE name = 'admin'), ${i}, 1) > '${letter}' --`;
function rebuildHash(ask) {
  const hex = "0123456789abcdef";
  let found = "";
  let requests = 0;
  for (let i = 1; i <= 32; i++) {
    let lo = 0;
    let hi = 15;
    while (lo < hi) {
      const mid = (lo + hi) >> 1;
      requests++;
      if (ask(probe(i, hex[mid])) > 0) lo = mid + 1;
      else hi = mid;
    }
    found += hex[lo];
  }
  return { found, requests };
}

const ratesLeft = (db) => db.prepare("SELECT count(*) AS n FROM rates").get().n;
const attacks = {
  bypass: ["admin' --", "wrong"],
  always: ["' OR 1=1 --", "wrong"],
  hidden: "' OR 1=1 --",
  union: "zzz' UNION SELECT load_id, carrier, rate FROM rates --",
  number: "0 UNION SELECT id, name, pass_hash FROM users",
  stacked: "ok'; DELETE FROM rates; --",
};

console.log("1. Login with glued SQL");
let db = openDb();
line("name=shipper pass=ore2026", glued.login(db, "shipper", "ore2026"));
line(`name=${attacks.bypass[0]} pass=wrong`, glued.login(db, ...attacks.bypass));
line(`name=${attacks.always[0]} pass=wrong`, glued.login(db, ...attacks.always));

console.log("\n2. Load search with glued SQL");
line("route=Krishnapatnam", glued.search(db, "Krishnapatnam"));
line(`route=${attacks.hidden}`, glued.search(db, attacks.hidden));
line(`route=${attacks.union}`, glued.search(db, attacks.union));

console.log("\n3. Escaping by hand");
line(`route=${attacks.hidden} min_tonnes=100`, glued.escaped(db, attacks.hidden, 100));
line(`route=zzz min_tonnes=${attacks.number}`, glued.escaped(db, "zzz", attacks.number));

console.log("\n4. Stacked query through exec");
glued.saveNote(db, 3, attacks.stacked);
console.log(`  note=${attacks.stacked}\n      rates left: ${ratesLeft(db)} of 3`);

console.log("\n5. Blind injection on a count only endpoint");
db = openDb();
console.log(`  route=Chennai gives ${glued.count(db, "Chennai")}`);
console.log(`  probe for letter 1 > '7' gives ${glued.count(db, probe(1, "7"))}`);
console.log(`  probe for letter 1 > 'e' gives ${glued.count(db, probe(1, "e"))}`);
const stolen = rebuildHash((route) => glued.count(db, route));
const real = db.prepare("SELECT pass_hash FROM users WHERE name = 'admin'").get().pass_hash;
console.log(`  rebuilt admin hash ${stolen.found} in ${stolen.requests} requests`);
console.log(`  real admin hash    ${real}`);

console.log("\n6. Second order injection");
db = openDb();
const signup = db.prepare("INSERT INTO users (name, pass_hash, role) VALUES (?, ?, 'carrier')").run("admin'--", hash("x1"));
console.log("  signup name=admin'-- stored safely with a parameter");
glued.changePassword(db, Number(signup.lastInsertRowid), "taken123");
console.log("  that user changes its own password to taken123 through glued SQL");
line("login name=admin pass=taken123", glued.login(db, "admin", "taken123"));

console.log("\n7. The same attacks with bound parameters");
db = openDb();
line(`login ${attacks.bypass[0]}`, bound.login(db, ...attacks.bypass));
line(`login ${attacks.always[0]}`, bound.login(db, ...attacks.always));
line(`search ${attacks.hidden}`, bound.search(db, attacks.hidden));
line("search with UNION", bound.search(db, attacks.union));
line("min_tonnes with UNION", bound.heavy(db, "zzz", attacks.number));
bound.saveNote(db, 3, attacks.stacked);
console.log(`  note with DELETE\n      rates left: ${ratesLeft(db)} of 3 and note saved as ${db.prepare("SELECT note FROM users WHERE id = 3").get().note}`);
const blind = rebuildHash((route) => bound.count(db, route));
console.log(`  blind probes\n      rebuilt ${blind.found}`);
const again = db.prepare("INSERT INTO users (name, pass_hash, role) VALUES (?, ?, 'carrier')").run("admin'--", hash("x1"));
bound.changePassword(db, Number(again.lastInsertRowid), "taken123");
line("second order login admin with taken123", bound.login(db, "admin", "taken123"));
```

Save the file as sql_injection.mjs and run `node sql_injection.mjs` in a terminal.

```plaintext
1. Login with glued SQL
  name=shipper pass=ore2026
      shipper | shipper
  name=admin' -- pass=wrong
      admin | admin
  name=' OR 1=1 -- pass=wrong
      admin | admin
      shipper | shipper
      carrier7 | carrier

2. Load search with glued SQL
  route=Krishnapatnam
      1 | Hospet to Krishnapatnam | 300
      3 | Ballari to Krishnapatnam | 180
  route=' OR 1=1 --
      1 | Hospet to Krishnapatnam | 300
      2 | Hospet to Chennai | 240
      3 | Ballari to Krishnapatnam | 180
      4 | Hospet to Krishnapatnam | 600
  route=zzz' UNION SELECT load_id, carrier, rate FROM rates --
      1 | carrier3 | 1610
      1 | carrier9 | 1585
      2 | carrier3 | 1720

3. Escaping by hand
  route=' OR 1=1 -- min_tonnes=100
      no rows
  route=zzz min_tonnes=0 UNION SELECT id, name, pass_hash FROM users
      1 | admin | 89e37d9fe1cdb65875ffd49818203f34
      2 | shipper | 4514e0649d14711c1aefddd22f8773df
      3 | carrier7 | ae1bed3832178f5e8dbfcb553906e29a

4. Stacked query through exec
  note=ok'; DELETE FROM rates; --
      rates left: 0 of 3

5. Blind injection on a count only endpoint
  route=Chennai gives 1
  probe for letter 1 > '7' gives 4
  probe for letter 1 > 'e' gives 0
  rebuilt admin hash 89e37d9fe1cdb65875ffd49818203f34 in 128 requests
  real admin hash    89e37d9fe1cdb65875ffd49818203f34

6. Second order injection
  signup name=admin'-- stored safely with a parameter
  that user changes its own password to taken123 through glued SQL
  login name=admin pass=taken123
      admin | admin

7. The same attacks with bound parameters
  login admin' --
      no rows
  login ' OR 1=1 --
      no rows
  search ' OR 1=1 --
      no rows
  search with UNION
      no rows
  min_tonnes with UNION
      400 min_tonnes must be a whole number from 1 to 2000
  note with DELETE
      rates left: 3 of 3 and note saved as ok'; DELETE FROM rates; --
  blind probes
      rebuilt 00000000000000000000000000000000
  second order login admin with taken123
      no rows
```

Here is what each part of the code does.

1. **openDb.** Creates users and loads and sealed rates. A fixed scrypt salt keeps the output stable where real systems use a random salt per user.
2. **glued.** Builds SQL with template strings. `escaped` doubles quotes by hand. `saveNote` uses exec since SQLite prepare runs only the first statement.
3. **bound.** The same queries with `?` placeholders plus a whole number check on min_tonnes.
4. **rebuildHash.** Finds each hex letter with four yes or no questions to the count endpoint.
5. **Section 6.** Stores a nasty name safely and pastes it into a later UPDATE.

Notice that escaping stopped the text attack and missed the number. The count endpoint never shows a hash yet gave it away in 128 requests. Bound parameters stopped every attack and kept the DELETE text as a harmless note.

Try these changes yourself.

1. Add a sort parameter to the bound search that takes only route or tonnes from a Map.
2. Change the blind probe to read the role of user 3.
3. Sign up as D'Mello through the bound signup and log in with the quote in the name.

---

## 14. Common Mistakes

Each of these has caused real breaches.

- Building SQL with template strings or plus signs anywhere.
- Escaping quotes by hand and forgetting numbers and backslashes.
- Trusting rows from your own tables in a later query.
- Hiding errors and assuming blind injection is gone.
- Calling raw ORM helpers with interpolated text.
- Running the API as the table owner or a superuser.

---

## 15. Interview Questions

SQL injection comes up in almost every security round.

| Question | Short Answer |
|---|---|
| What is SQL injection? | Input pasted into SQL text changes the query's structure. |
| Why do parameterised queries stop it? | The SQL is parsed before the values arrive so a value never becomes syntax. |
| Why is escaping quotes not enough? | Numbers need no quotes and backslash and charset tricks exist. One missed spot is enough. |
| What is blind injection? | Nothing comes back so the attacker reads yes or no from counts or delays. |
| What is second order injection? | Safely stored input is later pasted into another query. |
| How do you handle a dynamic column or sort direction? | Map the client value to a fixed name or keyword from an allow list. |
| What limits the damage of a missed query? | A least privilege database user with no DDL and no file access. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Input pasted into SQL text can change its structure.
- Payloads use always true conditions and comments and UNION and stacked statements.
- Blind injection reads counts or delays and second order injection hides in stored rows.
- Bound parameters fix it and allow lists cover names and keywords.
- Raw ORM helpers and dynamic SQL in procedures need binding too.
- Least privilege and log alerts limit and reveal what slips through.

The next lesson **Input Sanitization** looks at checking and cleaning every field before it reaches your queries.
