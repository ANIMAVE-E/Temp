# Soft Delete

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/soft-delete

A member taps Delete and the row has to go. Or does it? Other rows point at it and support may want it back next week. Soft delete keeps the row and marks it with a timestamp. That one column brings new work. Every query must skip marked rows and unique rules stop fitting. Child rows stay live and privacy law still wants personal data erased.

![A member taps Delete profile and an UPDATE sets deleted_at and deleted_by. Reads skip the row and restore clears the mark. A purge deletes it after 90 days](../images/soft-delete/overview.png)

*One mark on the row and three ways forward.*

This lesson covers the columns and the leaks and unique rules and child rows. Restore and purging and privacy law and archive tables follow. A marriage bureau in Porbandar ties it together and a SQLite demo runs every step.

---

## 1. Understanding the Words

These words come up whenever a team argues about the Delete button.

| Term | Meaning |
|---|---|
| Hard delete | A DELETE that removes the row |
| Soft delete | An UPDATE that marks the row removed |
| deleted_at | When it was removed. NULL means live |
| deleted_by | The user or job that removed it |
| Restore | Clearing deleted_at to make the row live again |
| Purge | Hard deleting rows removed before a cutoff |
| Retention period | How long removed rows wait for the purge |
| Erasure | Removing personal data for good |

> 💡 **Think of It Like This**
> 
> Think about the computer at a small tax consultant's office. A clerk presses Delete on a client folder and it moves to the recycle bin. The folder window stops listing it but the file stays on the disk with its deletion date.
> 
> A new file can take the same name. Restore asks first if that name is taken. On Sundays the consultant empties anything older than a month. A full disk backup copies binned files too. A client who wants his papers gone needs more than the bin.
> 
> **Pressing Delete is a soft delete and the date is deleted_at. The folder window is a live view and the backup tool is a query that forgot the filter. A new file under the old name is the partial unique index at work and the clash on restore is a restore conflict. Sunday emptying is the purge after a retention period. The client's request is erasure and Shift with Delete is the hard delete that skips the bin.**

---

## 2. Hard Delete or Soft Delete

Both remove the row from what users see. They differ in what stays behind.

```sql
DELETE FROM profiles WHERE id = 7;

UPDATE profiles
SET deleted_at = now(), deleted_by = 9
WHERE id = 7 AND deleted_at IS NULL;
```

- **Hard Delete**: The row is gone and the table stays small. Foreign key actions fire and unique values are free at once. Undo needs a backup.
- **Soft Delete**: The row stays for undo and history. Every read must skip it. Unique rules and child rows and privacy need extra design.

The `deleted_at IS NULL` guard keeps the first deletion time when someone clicks twice. The CRUD Operations lesson in the API Design course covered the HTTP side.

---

## 3. deleted_at Beats is_deleted

A flag says yes or no. A timestamp says yes and when.

```sql
ALTER TABLE profiles
  ADD COLUMN deleted_at timestamptz,
  ADD COLUMN deleted_by bigint REFERENCES users (id),
  ADD CONSTRAINT profiles_deleted_pair
    CHECK ((deleted_at IS NULL) = (deleted_by IS NULL));
```

| Need | is_deleted Flag | deleted_at Timestamp |
|---|---|---|
| Live row test | is_deleted = false | deleted_at IS NULL |
| When it went | Needs another column | In the value |
| Purge after 90 days | Old and new look alike | Compare with a cutoff |
| Restore with children | Nothing to match | Match the same time |

- **deleted_by** is filled the way the Audit Columns lesson fills updated_by.
- **The CHECK** keeps both columns empty or both filled.
- **Keep NULL as the live value.** A far future date breaks every IS NULL test.

---

## 4. Every Query Must Filter

Soft delete moves the work from one DELETE into every SELECT. One forgotten filter puts removed rows back on screen.

- A new screen written in a hurry.
- A JOIN that filters one table and not the other.
- Login and password reset lookups by email.
- Search indexes and caches and analytics copies.

![Search and matches read the live_profiles view and see live rows. A similar profiles strip reads the table with no filter and shows a removed member](../images/soft-delete/leak.png)

*The strip skipped the view.*

Stop trusting each query and keep the filter in one place.

```sql
CREATE VIEW live_profiles AS
  SELECT * FROM profiles WHERE deleted_at IS NULL;
```

Screens read the view and only admin tools touch the table. A bolder move renames the table to profiles_all and gives the view its old name so every old query reads live rows at once. ORMs offer a default scope such as the Laravel SoftDeletes trait but raw SQL skips it.

PostgreSQL can also filter inside the database with row level security.

```sql
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY live_rows_only ON profiles
  FOR SELECT TO reporting
  USING (deleted_at IS NULL);
```

Once RLS is on, a role with no policy for a command sees or changes no rows. Table owners skip policies unless FORCE ROW LEVEL SECURITY is on.

> **Golden Rule**
> 
> Keep the live filter in one place such as a view or a policy. A rule every developer must remember will be forgotten by one of them.

---

## 5. Unique Constraints Break

A plain UNIQUE counts removed rows too. A member who left in August cannot sign up again in October with the same email.

![Old PB1044 has a deleted_at and new PB1046 has NULL with the same email. A plain UNIQUE refuses the signup and the partial index allows it](../images/soft-delete/unique.png)

*Only live rows reach the partial index.*

The Unique Constraints lesson first met this problem. PostgreSQL and SQLite solve it with a partial index.

```sql
CREATE UNIQUE INDEX profiles_live_email
  ON profiles (lower(email))
  WHERE deleted_at IS NULL;
```

Removed rows never enter the index so only live rows compete. Module 7 covers partial indexes in depth.

MySQL has no partial indexes. A stored generated column that holds the email only for live rows does the job because UNIQUE lets many NULLs in.

```sql
ALTER TABLE profiles
  ADD COLUMN live_email VARCHAR(255)
    GENERATED ALWAYS AS (IF(deleted_at IS NULL, email, NULL)) STORED;

ALTER TABLE profiles
  ADD UNIQUE KEY profiles_live_email (live_email);
```

- **Adding deleted_at to the key fails.** `UNIQUE (email, deleted_at)` lets two live rows share an email because their NULLs never match. It works only if live rows hold a fixed value instead of NULL.
- **The flag pair is worse.** `UNIQUE (email, is_deleted)` refuses the second deletion of the same email.

---

## 6. Child Rows and Foreign Keys

A soft delete is an UPDATE so foreign key actions on child tables never run.

- ON DELETE CASCADE leaves the photos live under a removed profile.
- Nothing stops a new child row for a removed parent. The Referential Integrity lesson used a trigger to refuse those.

![An UPDATE sets deleted_at and ON DELETE CASCADE never fires. An AFTER UPDATE trigger gives live photos the same deleted_at and restore brings back only those](../images/soft-delete/cascade.png)

*The trigger does what the key action cannot.*

Cascade the mark yourself in one transaction. PostgreSQL `now()` returns the transaction start time so parent and children match.

```sql
BEGIN;
UPDATE profiles SET deleted_at = now(), deleted_by = 9
WHERE id = 7 AND deleted_at IS NULL;

UPDATE photos SET deleted_at = now()
WHERE profile_id = 7 AND deleted_at IS NULL;
COMMIT;
```

A trigger does the same for every client including scripts.

```sql
CREATE FUNCTION cascade_profile_mark() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL THEN
    UPDATE photos SET deleted_at = NEW.deleted_at
    WHERE profile_id = NEW.id AND deleted_at IS NULL;
  ELSIF OLD.deleted_at IS NOT NULL AND NEW.deleted_at IS NULL THEN
    UPDATE photos SET deleted_at = NULL
    WHERE profile_id = NEW.id AND deleted_at = OLD.deleted_at;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER profiles_cascade_mark
AFTER UPDATE OF deleted_at ON profiles
FOR EACH ROW EXECUTE FUNCTION cascade_profile_mark();
```

The `deleted_at IS NULL` guard skips a photo removed earlier. It keeps its older time and stays hidden after a restore.

---

## 7. Restore

Restore clears the mark. A few details make it safe.

```sql
UPDATE profiles
SET deleted_at = NULL, deleted_by = NULL
WHERE id = 7 AND deleted_at IS NOT NULL;
```

- **Children return only if they left together.** Match the parent's old deleted_at.
- **The unique index can refuse it** when a new account took the email.
- **Clearing deleted_by loses who removed it.** Keep that in an audit log.
- **Set a restore window** such as 30 days and show it on the Delete screen.

---

## 8. Table Growth and Purging

Removed rows never leave on their own. Tables and indexes grow and every scan and backup carries them.

```sql
CREATE INDEX profiles_deleted_at_idx
  ON profiles (deleted_at)
  WHERE deleted_at IS NOT NULL;

DELETE FROM profiles
WHERE id IN (
  SELECT id FROM profiles
  WHERE deleted_at < now() - interval '90 days'
  ORDER BY id
  LIMIT 500
);
```

- Loop in small batches until nothing is removed. One huge delete holds locks too long and floods the log.
- MySQL accepts LIMIT on a single table DELETE so it needs no subquery.
- This is a real DELETE so ON DELETE CASCADE fires now. Photo files in storage still need the job.

---

## 9. Soft Delete Is Not Erasure

A hidden row still holds the name and phone and photos. Privacy law cares about what you store and not only what you show.

India's Digital Personal Data Protection Act 2023 gives people a right to have their personal data erased. It also expects a business to erase it once the purpose is served unless another law requires keeping it. A deleted_at mark meets neither. Copies also sit in replicas and search indexes and caches and backups and logs.

```sql
BEGIN;
DELETE FROM photos WHERE profile_id = 7;

UPDATE profiles
SET full_name  = 'Erased member',
    email      = 'erased_' || id || '@invalid',
    phone      = NULL,
    birth_date = NULL,
    about      = NULL,
    deleted_at = coalesce(deleted_at, now()),
    deleted_by = coalesce(deleted_by, 9)
WHERE id = 7;
COMMIT;
```

Scrubbing keeps the row for foreign keys while personal columns go. Records another law requires such as tax invoices keep only what that law needs. Old backups age out on a schedule you can state.

> **Golden Rule**
> 
> Soft delete hides data and erasure removes it. When a person asks to be forgotten scrub or hard delete their personal data.

---

## 10. An Archive Table Instead

Some teams move the row out instead of marking it. The live table then holds live rows only.

```sql
CREATE TABLE profiles_archive (LIKE profiles);
ALTER TABLE profiles_archive
  ADD COLUMN archived_at timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN archived_by bigint NOT NULL;

WITH moved AS (
  DELETE FROM profiles WHERE id = 7 RETURNING *
)
INSERT INTO profiles_archive
SELECT moved.*, now(), 9 FROM moved;
```

LIKE copies columns and NOT NULL rules but no unique indexes so the archive can hold one email many times.

- **Soft Delete Column**: Restore is one UPDATE. Every read needs the filter and unique rules need a partial index. Removed rows bloat the table.
- **Archive Table**: Live tables need no filter and a plain UNIQUE works. Children must move first or the key blocks the move. New columns go into both tables.

The Referential Integrity lesson moved whole trees into archive tables.

---

## 11. When Soft Delete Is the Wrong Choice

Soft delete suits rows people may want back or that other rows need. Many tables need neither.

- **Short lived rows** such as sessions and OTPs and carts. Delete or expire them.
- **Link rows** such as a shortlist. Adding and removing one pair piles up dead rows.
- **Personal data after an erasure request.**
- **Full history.** Soft delete records only the last removal so use an audit log.
- **Business states.** A cancelled order is still live data in a state.

---

## 12. A Real Story: The Photo That Came Back

Porbandar is a port town on the Saurashtra coast of Gujarat. Many families there still find matches through community marriage bureaus.

One bureau moved from printed albums to a website and now holds 52,000 profiles. Owner Chetna Kotecha added a Delete my profile button in 2023. It set `is_deleted = 1` and every list query added the opposite check by hand.

In August 2026 a new Similar profiles strip went live and its query checked no flag. A woman who had deleted her profile after her engagement saw her own photo on a cousin's phone in Mumbai. Her father called the office that evening.

Developer Kishan Odedara found more that week. A man who left in anger could not sign up again because a plain UNIQUE held his email. There were 9,400 removed profiles and 21,000 of their photos still sat in storage. Then the woman asked for all her data to be erased.

> 💡 **Step by Step**
> 
> - He added deleted_at and deleted_by and filled deleted_at from each removed row's updated_at. Then he dropped is_deleted.
> - He renamed the table to profiles_all and put a live view in its place. Every old query including the strip was filtered at once.
> - A unique index on `lower(email)` limited to live rows replaced the plain UNIQUE.
> - A trigger copied each profile's deleted_at to its photos and shortlists. Members got a Restore button for 30 days.
> - A nightly job purged profiles removed over 90 days earlier in batches of 500 with their photo files.
> - Erasure requests skipped the wait. Personal columns were scrubbed and photos removed within two days.

![A removed profile gets deleted_at and hidden photos. Restore works for 30 days and a purge after 90 days removes rows and files. Erasure scrubs data within two days](../images/soft-delete/after.png)

*Hidden at once and gone on a schedule.*

The first purge removed 8,700 profiles and 19,500 photo files. The woman got a written note that her data was gone and the strip has not shown a removed profile since.

---

## 13. Watch Soft Delete Work in SQLite

This demo replays the story on five profiles and seven photos with fixed times.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

db.exec(`
  CREATE TABLE profiles (
    id         INTEGER PRIMARY KEY,
    code       TEXT    NOT NULL,
    email      TEXT    NOT NULL,
    city       TEXT    NOT NULL,
    deleted_at TEXT,
    deleted_by INTEGER
  );
  CREATE UNIQUE INDEX profiles_email ON profiles (email);

  CREATE TABLE photos (
    id         INTEGER PRIMARY KEY,
    profile_id INTEGER NOT NULL REFERENCES profiles (id) ON DELETE CASCADE,
    file       TEXT    NOT NULL,
    deleted_at TEXT
  );

  INSERT INTO profiles (id, code, email, city) VALUES
    (1, 'PB1041', 'user41@mail.test', 'Porbandar'),
    (2, 'PB1042', 'user42@mail.test', 'Porbandar'),
    (3, 'PB1043', 'user43@mail.test', 'Porbandar'),
    (4, 'PB1044', 'user44@mail.test', 'Porbandar'),
    (5, 'PB1045', 'user45@mail.test', 'Jamnagar');

  INSERT INTO photos (id, profile_id, file) VALUES
    (1, 1, 'p1a.jpg'), (2, 2, 'p2a.jpg'), (3, 2, 'p2b.jpg'), (4, 3, 'p3a.jpg'),
    (5, 4, 'p4a.jpg'), (6, 5, 'p5a.jpg'), (7, 5, 'p5b.jpg');
`);

const n = (sql, ...params) => db.prepare(sql).get(...params).n;
const attempt = (label, sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    console.log(`  ${label}: saved`);
  } catch (e) {
    console.log(`  ${label}: refused (${e.message})`);
  }
};

const SOFT_DELETE = "UPDATE profiles SET deleted_at = ?, deleted_by = ? WHERE id = ? AND deleted_at IS NULL";
const SIGNUP = "INSERT INTO profiles (code, email, city) VALUES (?, ?, 'Porbandar')";
const RESTORE = "UPDATE profiles SET deleted_at = NULL, deleted_by = NULL WHERE id = ? AND deleted_at IS NOT NULL";

console.log("1. Hard delete against soft delete");
db.exec("CREATE TABLE hard_copy AS SELECT * FROM profiles");
db.exec("DELETE FROM hard_copy WHERE id = 2");
const gone = n("SELECT count(*) AS n FROM hard_copy WHERE id = 2") === 0;
console.log(`  hard delete on a copy: ${n("SELECT count(*) AS n FROM hard_copy")} rows left and PB1042 is ${gone ? "gone for good" : "still there"}`);
db.prepare(SOFT_DELETE).run("2026-03-10 05:30:00", 2, 2);
const r2 = db.prepare("SELECT deleted_at, deleted_by FROM profiles WHERE id = 2").get();
console.log(`  soft delete: ${n("SELECT count(*) AS n FROM profiles")} rows kept and PB1042 has deleted_at ${r2.deleted_at} by ${r2.deleted_by}`);
const livePhotos = (id) => n("SELECT count(*) AS n FROM photos WHERE profile_id = ? AND deleted_at IS NULL", id);
console.log(`  live photos of PB1042: ${livePhotos(2)} because ON DELETE CASCADE never ran`);
db.prepare("UPDATE photos SET deleted_at = ? WHERE profile_id = 2 AND deleted_at IS NULL").run(r2.deleted_at);
console.log(`  live photos after the cascade by hand: ${livePhotos(2)}`);
console.log("");

db.exec(`
  CREATE TRIGGER profiles_soft_delete
  AFTER UPDATE OF deleted_at ON profiles
  FOR EACH ROW
  WHEN OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL
  BEGIN
    UPDATE photos SET deleted_at = NEW.deleted_at
    WHERE profile_id = NEW.id AND deleted_at IS NULL;
  END;

  CREATE TRIGGER profiles_restore
  AFTER UPDATE OF deleted_at ON profiles
  FOR EACH ROW
  WHEN OLD.deleted_at IS NOT NULL AND NEW.deleted_at IS NULL
  BEGIN
    UPDATE photos SET deleted_at = NULL
    WHERE profile_id = NEW.id AND deleted_at = OLD.deleted_at;
  END;
`);

db.prepare("UPDATE photos SET deleted_at = ? WHERE id = 7").run("2026-07-01 10:00:00");
db.prepare(SOFT_DELETE).run("2026-08-20 14:10:00", 4, 4);
db.prepare(SOFT_DELETE).run("2026-09-02 06:45:00", 9, 5);

const photoTable = (title) => {
  console.log(title);
  for (const r of db.prepare(`
    SELECT ph.file, p.code, ph.deleted_at
    FROM photos ph JOIN profiles p ON p.id = ph.profile_id
    ORDER BY ph.id`).all()) {
    console.log(`  ${r.file.padEnd(9)}${r.code.padEnd(8)}${r.deleted_at ?? "live"}`);
  }
  console.log("");
};
photoTable("2. The trigger hides photos with the parent's deleted_at");

console.log("3. Similar profiles for PB1041 with the filter forgotten");
for (const r of db.prepare(`
  SELECT p.code, ph.file, p.deleted_at
  FROM profiles p JOIN photos ph ON ph.profile_id = p.id
  WHERE p.city = 'Porbandar' AND p.id <> 1
  ORDER BY ph.id`).all()) {
  console.log(`  ${r.code} ${r.file}${r.deleted_at ? `  LEAK: deleted ${r.deleted_at}` : ""}`);
}
console.log("");

db.exec(`
  CREATE VIEW live_profiles AS SELECT * FROM profiles WHERE deleted_at IS NULL;
  CREATE VIEW live_photos   AS SELECT * FROM photos   WHERE deleted_at IS NULL;
`);
console.log("4. The same query on the live views");
for (const r of db.prepare(`
  SELECT p.code, ph.file
  FROM live_profiles p JOIN live_photos ph ON ph.profile_id = p.id
  WHERE p.city = 'Porbandar' AND p.id <> 1
  ORDER BY ph.id`).all()) {
  console.log(`  ${r.code} ${r.file}`);
}
console.log("");

console.log("5. PB1044 signs up again under a plain UNIQUE on email");
attempt("new profile with user44@mail.test", SIGNUP, "PB1046", "user44@mail.test");
console.log("");

db.exec(`
  DROP INDEX profiles_email;
  CREATE UNIQUE INDEX profiles_live_email ON profiles (email) WHERE deleted_at IS NULL;
`);
console.log("6. The same signup under a partial unique index");
attempt("new profile with user44@mail.test", SIGNUP, "PB1046", "user44@mail.test");
attempt("second live profile with user41@mail.test", SIGNUP, "PB1047", "user41@mail.test");
console.log(`  rows holding user44@mail.test: ${n("SELECT count(*) AS n FROM profiles WHERE email = 'user44@mail.test'")} and live ones: ${n("SELECT count(*) AS n FROM live_profiles WHERE email = 'user44@mail.test'")}`);
console.log("");

console.log("7. Restore");
attempt("restore PB1045 deleted by staff 9 by mistake", RESTORE, 5);
attempt("restore the old PB1044", RESTORE, 4);
for (const r of db.prepare("SELECT file, deleted_at FROM photos WHERE profile_id = 5 ORDER BY id").all()) {
  console.log(`  ${r.file} of PB1045: ${r.deleted_at ? `still hidden since ${r.deleted_at}` : "live again"}`);
}
console.log("");

const CUTOFF = "2026-05-01 00:00:00";
console.log(`8. Purge profiles soft deleted before ${CUTOFF}`);
console.log(`  before: ${n("SELECT count(*) AS n FROM profiles")} profiles and ${n("SELECT count(*) AS n FROM photos")} photos`);
const purged = db.prepare("DELETE FROM profiles WHERE deleted_at < ?").run(CUTOFF);
console.log(`  purged ${purged.changes} profile and ON DELETE CASCADE removed its photos`);
console.log(`  after: ${n("SELECT count(*) AS n FROM profiles")} profiles and ${n("SELECT count(*) AS n FROM photos")} photos`);
for (const r of db.prepare("SELECT id, code, email, deleted_at, deleted_by FROM profiles ORDER BY id").all()) {
  console.log(`  ${String(r.id).padEnd(3)}${r.code.padEnd(8)}${r.email.padEnd(18)}${r.deleted_at ? `deleted ${r.deleted_at} by ${r.deleted_by}` : "live"}`);
}
```

Save the file as soft_delete.mjs and run `node soft_delete.mjs` in a terminal.

```plaintext
1. Hard delete against soft delete
  hard delete on a copy: 4 rows left and PB1042 is gone for good
  soft delete: 5 rows kept and PB1042 has deleted_at 2026-03-10 05:30:00 by 2
  live photos of PB1042: 2 because ON DELETE CASCADE never ran
  live photos after the cascade by hand: 0

2. The trigger hides photos with the parent's deleted_at
  p1a.jpg  PB1041  live
  p2a.jpg  PB1042  2026-03-10 05:30:00
  p2b.jpg  PB1042  2026-03-10 05:30:00
  p3a.jpg  PB1043  live
  p4a.jpg  PB1044  2026-08-20 14:10:00
  p5a.jpg  PB1045  2026-09-02 06:45:00
  p5b.jpg  PB1045  2026-07-01 10:00:00

3. Similar profiles for PB1041 with the filter forgotten
  PB1042 p2a.jpg  LEAK: deleted 2026-03-10 05:30:00
  PB1042 p2b.jpg  LEAK: deleted 2026-03-10 05:30:00
  PB1043 p3a.jpg
  PB1044 p4a.jpg  LEAK: deleted 2026-08-20 14:10:00

4. The same query on the live views
  PB1043 p3a.jpg

5. PB1044 signs up again under a plain UNIQUE on email
  new profile with user44@mail.test: refused (UNIQUE constraint failed: profiles.email)

6. The same signup under a partial unique index
  new profile with user44@mail.test: saved
  second live profile with user41@mail.test: refused (UNIQUE constraint failed: profiles.email)
  rows holding user44@mail.test: 2 and live ones: 1

7. Restore
  restore PB1045 deleted by staff 9 by mistake: saved
  restore the old PB1044: refused (UNIQUE constraint failed: profiles.email)
  p5a.jpg of PB1045: live again
  p5b.jpg of PB1045: still hidden since 2026-07-01 10:00:00

8. Purge profiles soft deleted before 2026-05-01 00:00:00
  before: 6 profiles and 7 photos
  purged 1 profile and ON DELETE CASCADE removed its photos
  after: 5 profiles and 5 photos
  1  PB1041  user41@mail.test  live
  3  PB1043  user43@mail.test  live
  4  PB1044  user44@mail.test  deleted 2026-08-20 14:10:00 by 4
  5  PB1045  user45@mail.test  live
  6  PB1046  user44@mail.test  live
```

Here is what each part of the code does.

1. **profiles and photos.** The mark columns on the parent and ON DELETE CASCADE on the child key.
2. **hard_copy.** A copy where a real DELETE runs for comparison.
3. **The two triggers.** Copy the parent's deleted_at to live photos and bring back only matching ones.
4. **live_profiles and live_photos.** Views that hold the filter.
5. **profiles_live_email.** Replaces the plain index and leaves removed rows out.
6. **The purge.** A real DELETE before a fixed cutoff so the cascade finally runs.

The forgotten query leaked three photos from two removed profiles. PB1045 came back with p5a while p5b stayed hidden because it was removed alone in July. The old PB1044 could not return because PB1046 now holds its email.

Try these changes yourself.

1. Index `(email, deleted_at)` instead and watch two live rows share an email.
2. Add is_deleted with `UNIQUE (email, is_deleted)` and remove two accounts that share an email.
3. Move the cutoff to `2026-09-01 00:00:00` and see what the purge takes.

---

## 14. Common Mistakes

These turn up in most schemas with a deleted_at column.

- Writing the filter by hand in every query.
- A plain UNIQUE on email that blocks fresh sign ups.
- Expecting ON DELETE CASCADE to hide child rows.
- Calling a soft delete erasure.
- Never purging so removed rows outgrow live ones.
- A PostgreSQL view with `SELECT *` that misses later columns because its list is fixed at creation.

---

## 15. Interview Questions

These come up in schema design rounds.

| Question | Short Answer |
|---|---|
| Hard delete or soft delete? | Hard removes the row. Soft sets deleted_at and keeps it. |
| Why deleted_at over is_deleted? | It records when. Purges and cascade restores need that time. |
| How do you stop removed rows leaking? | A view of live rows or a default scope or row level security. |
| How do you keep emails unique? | A partial index on live rows. In MySQL a unique generated column that is NULL for removed rows. |
| Does ON DELETE CASCADE help? | No. A soft delete is an UPDATE. Copy the mark to children in a transaction or trigger. |
| Is soft delete enough for erasure? | No. The data is still stored. |
| When is an archive table better? | When restores are rare and live tables must stay simple. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Soft delete marks a row with deleted_at and keeps it.
- A timestamp beats a flag and deleted_by names who did it.
- Keep the live filter in a view or a policy.
- Partial unique indexes free emails for fresh sign ups.
- Key actions ignore soft deletes so children need their own mark.
- Purge in batches after a set retention period.
- Soft delete is not erasure and an archive table suits rare restores.

The next lesson **Status Management** looks at rows that stay live but move through states.
