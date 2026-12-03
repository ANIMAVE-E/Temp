# Schema Evolution

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/schema-evolution

The last lesson made every migration run once and in order. A live system needs more. During a deploy old and new servers run side by side while old jobs read the same tables. A change that suits the new code can break all of them at once. Schema evolution changes a schema in small steps so every version keeps working.

![Add the new column and write both. Fill old rows in batches and move reads with a flag. Stop old writes and drop the column later](../images/schema-evolution/overview.png)

*Expand and contract as six small releases.*

This lesson sorts safe changes from breaking ones and walks through expand and contract. It then renames a column and adds a required one. It splits a table and widens an INT key. Flags and views and cleanup follow and a chikoo firm in Dahanu closes it.

---

## 1. Understanding the Words

These words come up whenever a live schema changes.

| Term | Meaning |
|---|---|
| Expand | Adding the new shape beside the old one |
| Contract | Removing the old shape once nothing uses it |
| Dual write | Saving one value to both the old and the new place |
| Backfill | Filling the new shape for rows that existed before it |
| Feature flag | A runtime setting that turns a code path on or off without a deploy |

> 💡 **Think of It Like This**
> 
> Think about the power company swapping the old disc meter at your house for a smart meter. The fridge must keep running.
> 
> The lineman fits the smart meter beside the old one and both count every unit for a cycle. His team copies old readings across one lane a day. Bills then come from the smart meter and an office toggle can send a house back. Later the old dial is ignored and unscrewed. Since the society office files bills by the old consumer number the new bill still prints it.
> 
> **The fridge is the live app. The new meter is expand and both meters counting is a dual write. Lane by lane copying is a batched backfill. Smart meter billing is switching reads and the toggle is a feature flag. Ignoring the old dial stops old writes and unscrewing it is the contract. The old number on the bill is a compatibility view.**

---

## 2. Old Code and New Code Share One Database

A schema change and a code change never land at the same instant. Three kinds of code meet a schema they were not built against.

- **Old servers.** A rolling deploy runs both releases for minutes.
- **Rollbacks.** The old release returns and must still work.
- **Jobs.** Cron jobs and other teams' services run their own SQL.

![A rename to crate_count suits new servers. Old servers and the Friday statement job still ask for qty and fail](../images/schema-evolution/fleet.png)

*One rename and three kinds of reader.*

Migrations run before new code rolls out so each must also suit the code about to leave.

> **Golden Rule**
> 
> Every schema change must work with the code running before it and the code running after it. If one step cannot do both then split it.

---

## 3. Safe Changes and Breaking Changes

Ask if the code already running can live with the change.

| Change | Old Code | Why |
|---|---|---|
| Add a table | Safe | Old code never asks for it |
| Add a nullable column | Safe | Old inserts leave it NULL |
| Add a column with a constant default | Safe | Old inserts get the default |
| Drop a column | Breaks | Old queries still name it |
| Rename a column | Breaks | Old queries use the old name |
| Change a type | Breaks | Old code may write values the new type refuses |
| Add NOT NULL with no default | Breaks | Old inserts skip the column |
| Tighten a CHECK | Breaks | Old code writes values that are now refused |

Additive changes ship in one release. Anything that removes or renames or tightens needs expand and contract. Even a safe column hurts sloppy code because an `INSERT` with no column list fails once a column is added.

---

## 4. Expand and Contract Step by Step

Tables and Columns sketched this pattern for one money column. It is also called parallel change.

1. **Expand.** Add the new column or table as nullable.
2. **Dual write.** Save every insert and edit to both places but keep reading the old one.
3. **Backfill.** A job copies old rows in batches and a count proves both places agree.
4. **Switch reads.** Read the new place behind a flag.
5. **Stop old writes.** Write only the new place once old readers have moved.
6. **Contract.** Drop the old column in a later release.

| Release | Writes | Reads | Rolls Back To |
|---|---|---|---|
| 1 Expand | Old | Old | Any earlier release |
| 2 Dual write | Both | Old | Release 1 |
| 3 Backfill job | Both | Old | Release 2 |
| 4 Switch reads | Both | New | Release 2 by turning the flag off |
| 5 Stop old writes | New | New | Release 4 only |
| 6 Contract | New | New | Release 5 only |

Two backfill rules matter here.

- Start only after every server dual writes. A row an old server saves behind the job stays empty.
- Select rows by `crate_count IS NULL` so a stopped job resumes and a rerun is harmless.

---

## 5. Renaming a Column Safely

Here is the rename from the story below in PostgreSQL. Each group ships in its own release or job.

```sql
ALTER TABLE pickups ADD COLUMN crate_count integer;
ALTER TABLE pickups ALTER COLUMN qty DROP NOT NULL;

UPDATE pickups SET crate_count = qty
WHERE id IN (
  SELECT id FROM pickups
  WHERE crate_count IS NULL
  ORDER BY id
  LIMIT 5000
);

SELECT count(*) FROM pickups WHERE crate_count IS DISTINCT FROM qty;

ALTER TABLE pickups ADD CONSTRAINT crate_count_filled
  CHECK (crate_count IS NOT NULL) NOT VALID;
ALTER TABLE pickups VALIDATE CONSTRAINT crate_count_filled;

ALTER TABLE pickups DROP COLUMN qty;
```

Dropping NOT NULL on qty looks odd but the release that stops writing qty would otherwise fail on every insert. The job repeats its UPDATE until nothing changes and the count must read zero before the flag flips. The constraint pair goes on once every writer sends crate_count and the DROP ships weeks later.

A trigger can copy the value across in place of app code. That also catches old scripts that still write qty.

---

## 6. Adding a NOT NULL Column

A new required column is a breaking change in disguise. Old code never sends it so a bare NOT NULL fails every old insert.

1. Add it as nullable.
2. Ship code that always writes it.
3. Backfill old rows.
4. Add a CHECK marked NOT VALID and then validate it.

Tables and Columns showed the statements. The new part is order since the rule waits until every writer sends the column. A constant default is a shortcut only when it is true for old rows. A default weight of 0 fills the table with wrong answers.

---

## 7. Splitting One Table Into Two

A split is the same pattern with a new table in place of a new column. Here one grower owns three orchards and his mobile repeats in each row.

![Before the split three orchard rows repeat one owner mobile. After it growers holds that mobile once as id 17 and each orchard stores grower_id 17](../images/schema-evolution/split.png)

*The owner moves out and the orchards keep a key.*

```sql
CREATE TABLE growers (
  id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mobile       text   NOT NULL UNIQUE,
  name         text   NOT NULL,
  bank_account text
);
ALTER TABLE orchards ADD COLUMN grower_id bigint REFERENCES growers (id);

INSERT INTO growers (mobile, name, bank_account)
SELECT DISTINCT ON (owner_mobile) owner_mobile, owner_name, bank_account
FROM orchards
ORDER BY owner_mobile, id DESC
ON CONFLICT (mobile) DO NOTHING;

UPDATE orchards o SET grower_id = g.id
FROM growers g
WHERE g.mobile = o.owner_mobile AND o.grower_id IS NULL;
```

- **Dual write.** Saving an orchard upserts its grower and sets grower_id while still filling the owner columns.
- **Backfill.** The INSERT keeps the newest row per mobile and skips growers already added. Batch the UPDATE on big tables.
- **Contract.** Reads move to a join behind a flag and the owner columns go last.

---

## 8. Widening an INT Key to BIGINT Online

Data Types warned that `ALTER COLUMN id TYPE bigint` rewrites the table under a lock. The online route runs the pattern on the key itself. Say crate_scans has used 1.7 billion of its 2.1 billion INTEGER ids and scan_photos points at it.

![A trigger fills id_new while a backfill runs. Then one short transaction swaps it in and foreign keys return as NOT VALID](../images/schema-evolution/bigint.png)

*Widening a key without rewriting the table.*

```sql
ALTER TABLE crate_scans ADD COLUMN id_new bigint;

CREATE FUNCTION crate_scans_copy_id() RETURNS trigger AS $$
BEGIN
  NEW.id_new := NEW.id;
  RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER crate_scans_copy_id BEFORE INSERT OR UPDATE ON crate_scans
FOR EACH ROW EXECUTE FUNCTION crate_scans_copy_id();

UPDATE crate_scans SET id_new = id
WHERE id BETWEEN 1 AND 50000 AND id_new IS NULL;

CREATE UNIQUE INDEX CONCURRENTLY crate_scans_id_new_key ON crate_scans (id_new);
ALTER TABLE crate_scans ADD CONSTRAINT id_new_filled
  CHECK (id_new IS NOT NULL) NOT VALID;
ALTER TABLE crate_scans VALIDATE CONSTRAINT id_new_filled;

BEGIN;
ALTER TABLE scan_photos DROP CONSTRAINT scan_photos_scan_id_fkey;
ALTER TABLE crate_scans DROP CONSTRAINT crate_scans_pkey;
ALTER TABLE crate_scans ALTER COLUMN id DROP DEFAULT;
ALTER TABLE crate_scans ALTER COLUMN id DROP NOT NULL;
ALTER TABLE crate_scans RENAME COLUMN id TO id_old;
ALTER TABLE crate_scans RENAME COLUMN id_new TO id;
DROP TRIGGER crate_scans_copy_id ON crate_scans;
ALTER TABLE crate_scans ADD CONSTRAINT crate_scans_pkey
  PRIMARY KEY USING INDEX crate_scans_id_new_key;
ALTER SEQUENCE crate_scans_id_seq AS bigint OWNED BY crate_scans.id;
ALTER TABLE crate_scans ALTER COLUMN id SET DEFAULT nextval('crate_scans_id_seq');
ALTER TABLE scan_photos ADD CONSTRAINT scan_photos_scan_id_fkey
  FOREIGN KEY (scan_id) REFERENCES crate_scans (id) NOT VALID;
COMMIT;

ALTER TABLE scan_photos VALIDATE CONSTRAINT scan_photos_scan_id_fkey;
```

- **Child columns first.** scan_photos.scan_id goes through the same steps before the swap.
- **The sequence.** A serial sequence is INTEGER too. `AS bigint` lifts its limit and `OWNED BY` keeps it when id_old goes.
- **The app.** node-postgres returns BIGINT as a string unless told otherwise.

id_old goes in a later release. Module 15 explains how these statements avoid long locks.

---

## 9. Feature Flags Separate Deploy From Switching Reads

Putting code on servers and turning it on are separate events. A flag ships the new read path switched off.

```js
const crateTotal = async (db, flags, centreId) => {
  const col = flags.isOn("read_crate_count", centreId) ? "crate_count" : "qty";
  const { rows } = await db.query(
    `SELECT COALESCE(SUM(${col}), 0) AS n FROM pickups WHERE centre_id = $1`,
    [centreId],
  );
  return rows[0].n;
};
```

- **Deploy**: New code reaches every server with the flag off. Users notice no change.
- **Release**: The flag turns on for one centre and then all. Turning it off takes seconds with no deploy.

Delete the flag and the old branch once reads have moved.

---

## 10. Views Keep Old Readers Working

Some readers cannot move on your schedule. A vendor's report may need weeks.

```sql
CREATE VIEW pickups_v1 AS
SELECT id, centre_id, picked_on, crate_count AS qty
FROM pickups;
```

Point the old reader at pickups_v1 and it survives the drop of qty. PostgreSQL even accepts writes through a simple view of one table. If its SQL cannot change give it a login and schema of its own.

```sql
CREATE SCHEMA legacy;
CREATE VIEW legacy.pickups AS
SELECT id, centre_id, picked_on, crate_count AS qty
FROM public.pickups;
ALTER ROLE statement_job SET search_path = legacy, public;
```

For that login the bare name pickups now finds the view first. PostgreSQL also refuses to drop a column that a view still reads unless you add CASCADE. Give every such view an owner and an end date.

---

## 11. How Long to Keep the Old Shape

Dropping is the one step you cannot undo. Wait for proof and not a date.

- No server or worker touches the old column.
- No rollback will bring back a release that reads it.
- Weekly and month end jobs have run on the new shape.
- pg_stat_statements shows nobody naming it for a full cycle.

Expect two to four weeks for a column and longer for a shared table.

> **Golden Rule**
> 
> Remove the old shape on evidence that nothing reads it and never on the day the new code ships.

---

## 12. Write the Plan Next to the Migrations

The change now spans weeks and people. Keep the plan in the repo beside its files.

```plaintext
db/migrations/
  V140__expand_pickups_add_crate_count.sql
  V143__pickups_crate_count_filled_check.sql
db/evolutions/
  qty_to_crate_count.md

Change   pickups.qty becomes crate_count
Step 1   V140 adds crate_count                  release 41   done
Step 2   App writes both columns                release 42   done
Step 3   Backfill until mismatch count is 0     job          done
Step 4   Flag read_crate_count on everywhere    release 43   done
Step 5   V143 check and app stops writing qty   release 44   done
Step 6   V147 drops qty                         after the month end statements
Readers  statement_job reads legacy.pickups until the vendor moves
```

Keep the contract file off the main branch until its step is due. A drop merged early runs on the next deploy.

---

## 13. A Real Story: The Morning qty Vanished

Dahanu on the Palghar coast of Maharashtra grows much of the chikoo sold in Mumbai.

A dispatch firm there collects chikoo from about 700 orchards at 7 village centres. Owner Zarine Bharucha runs it and developer Hrishikesh Churi built its app on Node.js and PostgreSQL. Pickers record each pickup on a phone between 6 and 10 AM. Every Friday a vendor's job reads the pickups table and sends each grower a crate statement.

In November the firm added 5 kg boxes and qty no longer said what it counted. Hrishikesh shipped a rename to crate_count with the new code.

The migration ran at 7:10 AM and the release began replacing four servers one by one. Each one still on the old release failed every pickup with `column "qty" of relation "pickups" does not exist`. At 7:16 Hrishikesh renamed the column back so the new server failed instead. By 7:19 he had rolled it back and pickers had written 96 pickups on paper.

![A 7:10 AM rename fails old servers. Renaming it back at 7:16 fails the new one. The 7:19 rollback leaves 96 pickups on paper](../images/schema-evolution/story.png)

*Nine minutes of failed pickups.*

Zarine asked for one rule. No release may stop a picker in the morning.

> 💡 **Step by Step**
> 
> - Release 41 added crate_count as nullable and dropped NOT NULL on qty.
> - Release 42 wrote both columns and still read qty.
> - A 4 PM job filled 18 lakh old rows 5,000 at a time with 0 mismatches.
> - A flag moved Bordi reads first and its total disagreed on 37 edited pickups because the edit screen wrote only qty. The flag went off until a fix and a second backfill landed.
> - A view in a legacy schema kept the statement job running unchanged.
> - Release 44 stopped writing qty and V147 dropped it after the month end statements.

Six steps shipped over five weeks of peak season without one failed pickup.

---

## 14. Replay the Rename in SQLite

This demo replays the Dahanu rename in memory. An old app and a new app share one pickups table that a statement job also reads.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const CENTRES = ["Bordi", "Gholvad", "Kosbad", "Chinchani", "Vangaon", "Saravali", "Agar"];
const BATCH = 1000;

const seed = () => {
  const db = new DatabaseSync(":memory:");
  db.exec(`CREATE TABLE pickups (
    id     INTEGER PRIMARY KEY,
    centre TEXT NOT NULL,
    qty    INTEGER
  )`);
  const add = db.prepare("INSERT INTO pickups (centre, qty) VALUES (?, ?)");
  db.exec("BEGIN");
  for (let i = 1; i <= 2400; i++) add.run(CENTRES[i % CENTRES.length], (i * 7) % 40 + 5);
  db.exec("COMMIT");
  return db;
};

const oldApp = (db, centre, crates) => {
  db.prepare("INSERT INTO pickups (centre, qty) VALUES (?, ?)").run(centre, crates);
  return db.prepare("SELECT SUM(qty) AS n FROM pickups WHERE centre = ?").get(centre).n;
};

const newApp = (db, centre, crates, release) => {
  const cols = release.writeQty ? ["centre", "qty", "crate_count"] : ["centre", "crate_count"];
  const vals = release.writeQty ? [centre, crates, crates] : [centre, crates];
  db.prepare(`INSERT INTO pickups (${cols.join(", ")}) VALUES (${cols.map(() => "?").join(", ")})`).run(...vals);
  const col = release.readCrateCount ? "crate_count" : "qty";
  return db.prepare(`SELECT SUM(${col}) AS n FROM pickups WHERE centre = ?`).get(centre).n;
};

const statementJob = (db, source) => db.prepare(`SELECT SUM(qty) AS n FROM ${source}`).get().n;

const show = (label, fn) => {
  try {
    console.log(`  ${label}: ${fn()}`);
  } catch (e) {
    console.log(`  ${label}: failed (${e.message})`);
  }
};

const one = (db, sql) => Object.values(db.prepare(sql).get())[0];
const columns = (db) => one(db, "SELECT group_concat(name, ', ') FROM pragma_table_info('pickups')");

console.log("1. Rename in one step while an old server is still running");
const broken = seed();
broken.exec("ALTER TABLE pickups RENAME COLUMN qty TO crate_count");
show("old app saves 12 crates at Bordi", () => oldApp(broken, "Bordi", 12));
show("new app saves 12 crates at Bordi", () => newApp(broken, "Bordi", 12, { writeQty: false, readCrateCount: true }));

console.log("\n2. Expand by adding crate_count with NULL allowed");
const db = seed();
db.exec("ALTER TABLE pickups ADD COLUMN crate_count INTEGER");
console.log(`  columns: ${columns(db)}`);
show("old app saves 12 crates at Bordi", () => oldApp(db, "Bordi", 12));

console.log("\n3. Dual write during the rolling deploy");
const dual = { writeQty: true, readCrateCount: false };
show("old server saves 9 crates at Gholvad", () => oldApp(db, "Gholvad", 9));
show("new server saves 9 crates at Gholvad", () => newApp(db, "Gholvad", 9, dual));
console.log(`  rows: ${one(db, "SELECT count(*) FROM pickups")} and missing crate_count: ${one(db, "SELECT count(*) FROM pickups WHERE crate_count IS NULL")}`);

console.log(`\n4. Backfill in batches of ${BATCH} after every server writes both`);
const fill = db.prepare(`UPDATE pickups SET crate_count = qty
  WHERE id IN (SELECT id FROM pickups WHERE crate_count IS NULL AND qty IS NOT NULL ORDER BY id LIMIT ?)`);
let batch = 0;
for (let done = Number(fill.run(BATCH).changes); done > 0; done = Number(fill.run(BATCH).changes)) {
  batch++;
  console.log(`  batch ${batch}: ${done} rows filled and ${one(db, "SELECT count(*) FROM pickups WHERE crate_count IS NULL")} left`);
}
console.log(`  rows where qty and crate_count differ: ${one(db, "SELECT count(*) FROM pickups WHERE crate_count IS NOT qty")}`);

console.log("\n5. Switch reads with a flag");
const match = one(db, `SELECT count(*) FROM (SELECT centre FROM pickups GROUP BY centre HAVING SUM(qty) = SUM(crate_count))`);
console.log(`  centres whose two totals match: ${match} of ${CENTRES.length}`);
show("flag off and Kosbad total read from qty", () => newApp(db, "Kosbad", 20, dual));
show("flag on and Kosbad total read from crate_count", () => newApp(db, "Kosbad", 20, { ...dual, readCrateCount: true }));

console.log("\n6. A view keeps the old statement job working");
db.exec("CREATE VIEW pickups_v1 AS SELECT id, centre, crate_count AS qty FROM pickups");
show("statement job on the table", () => statementJob(db, "pickups"));
show("statement job on pickups_v1", () => statementJob(db, "pickups_v1"));

console.log("\n7. Stop writing qty");
const latest = { writeQty: false, readCrateCount: true };
show("new app saves 15 crates at Agar", () => newApp(db, "Agar", 15, latest));
show("statement job on the table", () => statementJob(db, "pickups"));
show("statement job on pickups_v1", () => statementJob(db, "pickups_v1"));

console.log("\n8. Contract by dropping qty in a later release");
db.exec("ALTER TABLE pickups DROP COLUMN qty");
console.log(`  columns: ${columns(db)}`);
show("old app saves 12 crates at Bordi", () => oldApp(db, "Bordi", 12));
show("statement job on the table", () => statementJob(db, "pickups"));
show("statement job on pickups_v1", () => statementJob(db, "pickups_v1"));
show("new app saves 15 crates at Agar", () => newApp(db, "Agar", 15, latest));
```

Save the file as schema_evolution.mjs and run `node schema_evolution.mjs` in a terminal.

```plaintext
1. Rename in one step while an old server is still running
  old app saves 12 crates at Bordi: failed (table pickups has no column named qty)
  new app saves 12 crates at Bordi: 8399

2. Expand by adding crate_count with NULL allowed
  columns: id, centre, qty, crate_count
  old app saves 12 crates at Bordi: 8399

3. Dual write during the rolling deploy
  old server saves 9 crates at Gholvad: 8402
  new server saves 9 crates at Gholvad: 8411
  rows: 2403 and missing crate_count: 2402

4. Backfill in batches of 1000 after every server writes both
  batch 1: 1000 rows filled and 1402 left
  batch 2: 1000 rows filled and 402 left
  batch 3: 402 rows filled and 0 left
  rows where qty and crate_count differ: 0

5. Switch reads with a flag
  centres whose two totals match: 7 of 7
  flag off and Kosbad total read from qty: 8414
  flag on and Kosbad total read from crate_count: 8434

6. A view keeps the old statement job working
  statement job on the table: 58870
  statement job on pickups_v1: 58870

7. Stop writing qty
  new app saves 15 crates at Agar: 8413
  statement job on the table: 58870
  statement job on pickups_v1: 58885

8. Contract by dropping qty in a later release
  columns: id, centre, crate_count
  old app saves 12 crates at Bordi: failed (table pickups has no column named qty)
  statement job on the table: failed (no such column: qty)
  statement job on pickups_v1: 58885
  new app saves 15 crates at Agar: 8428
```

Here is what each part of the code does.

1. **seed.** Builds 2,400 pickups across 7 centres. qty allows NULL since SQLite cannot drop NOT NULL in place.
2. **oldApp.** Saves into qty and sums qty.
3. **newApp.** A release setting picks which columns it writes and reads.
4. **statementJob.** The vendor's query that knows only qty.
5. **fill.** Fills up to 1,000 empty rows per run until nothing changes.
6. **pickups_v1.** Shows crate_count under the old name.

Part 1 breaks the old app at once. Part 7 is quieter and worse because the job on the table says 58870 while the view says 58885. A reader left on an old column gets wrong numbers before it gets an error.

Try these changes yourself.

1. Run the backfill before the old server saves its Gholvad pickup and watch that row stay empty.
2. Let the old app edit a Kosbad row after the backfill and count mismatches again.
3. Swap the dual write in newApp for a SQLite trigger.

---

## 15. Common Mistakes

Each of these has broken a live release.

- Renaming or dropping in the same release as the code change.
- Backfilling while some servers still write only one column.
- Switching reads without counting mismatches.
- Forgetting edit screens and scripts that write the old column.
- Merging the contract file early.
- Widening a key but not its child columns.

---

## 16. Interview Questions

These come up in backend and database design rounds.

| Question | Short Answer |
|---|---|
| Why is renaming a column a breaking change? | Running servers and jobs still ask for the old name. |
| What is expand and contract? | Add the new shape and dual write and backfill and switch reads. Then end old writes and remove the old column later. |
| How do you add a NOT NULL column to a big live table? | Add it nullable and ship code that writes it. Backfill and then add the rule. |
| Why backfill only after dual writes are live? | Rows that old servers save behind the job would stay empty. |
| How do you widen an INT key online? | A trigger fills a BIGINT copy during a backfill. One short transaction then swaps it in with the foreign keys. |
| How does an old reader survive a dropped column? | A view shows the new column under the old name. |

---

## 17. Quick Revision

Here is the whole lesson in a few lines.

- Adding is safe while drops and renames and type changes break code that is still running.
- Expand and dual write and backfill. Switch reads and stop old writes and contract.
- Required columns start nullable and table splits and BIGINT keys use the same steps.
- Flags switch reads and views keep old readers alive.
- Wait for proof before the drop and keep the plan beside the migrations.

This completes Module 6. The next lesson **What is Indexing?** starts Module 7 and shows how a database finds rows without reading the whole table.
