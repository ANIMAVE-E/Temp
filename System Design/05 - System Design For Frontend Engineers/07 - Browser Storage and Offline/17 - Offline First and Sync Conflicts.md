# Offline First and Sync Conflicts

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/offline-first-and-sync-conflicts

Most apps treat the server as the truth and the device as a cache. An **offline first** app turns that around. Its screen reads and writes a database on the device while a sync engine talks to the server in the background. It opens instantly and works on a hillside with no signal. The hard part is a record that changed on the device and on the server while they were apart.

![A save lands in IndexedDB and shows at once. Later the outbox is pushed and server changes are merged](../images/offline-first-and-sync-conflicts/overview.png)

*The screen only talks to the local database. Sync runs behind it.*

This lesson covers when offline first is worth it and how sync works. Then come tombstones and conflict detection and the strategies and screens that resolve a clash. A coffee estate app from Chikkamagaluru and a Node demo with two offline devices tie it together.

---

## 1. Understanding Offline First

Learn these terms once and the rest reads easily.

- **Offline first:** The UI reads and writes only the local database. The network just syncs it.
- **Cursor:** A server sequence number that marks how far a device has pulled.
- **Version:** A number the server raises on every write to a record. An ETag carries it in a header.
- **Conflict:** One record changed on the device and on the server since the last sync.
- **Base:** The last server copy the device saw before the user edited it.
- **Tombstone:** A small record that says this id was deleted at this version.
- **CRDT:** A data type built so any two copies merge without a conflict.

> 💡 **Think of It Like This**
> 
> At breakfast a bride's mother prints the wedding guest list for two cousins who visit different sides of the family.
> 
> One cousin fixes an uncle's address and the other notes his vegetarian meal. In the evening they check each line against the breakfast print and both changes go in. If both changed one guest's table they ask the mother. A guest who cannot come is struck through and never torn out so an old copy cannot sneak him back. Sweet boxes promised on each side are simply added.
> 
> **The mother's list is the server and each sheet is a device. The breakfast print is the base. Asking the mother is the compare screen. The strike through is a tombstone and the added boxes are a counter CRDT.**

---

## 2. Online First vs Offline First

Many apps that work offline are really online first with a cache. The difference is where reads and writes go.

| Question | Online First With an Offline Cache | Offline First |
|---|---|---|
| Where reads come from | The server with the cache as a fallback | The local database every time |
| Where writes go | The server or a queue while offline | The local database and sync sends them later |
| Startup speed | Waits on the network | Instant from the device |
| How stale data can be | Fresh online and old without a warning offline | As old as the last sync shown on screen |
| How hard to build | Moderate | Hard with sync and conflicts and migrations |

Offline first costs months of extra work so the data has to earn it.

- **Worth the Cost**: Field work on estates and farms. Notes and checklists and long forms. Any app used where signal comes and goes.
- **Not Worth It**: Payments and balances. Live stock in a flash sale. Bookings with limited seats such as a bus or a doctor's slot. The server must decide these.

In an offline first screen the component never calls `fetch`. It watches a local row and saves to it.

```js
export function useBlock(id) {
  const [block, setBlock] = useState(null);
  useEffect(() => db.watch("blocks", id, setBlock), [id]);
  return block;
}

export async function saveBlock(id, fields) {
  await db.transaction(["blocks", "outbox"], async (tx) => {
    const current = await tx.blocks.get(id);
    await tx.blocks.put({ ...current, ...fields });
    await tx.outbox.add({ entity: id, fields, baseVersion: current.version });
  });
  syncSoon();
}
```

The row and its outbox entry share one transaction as **IndexedDB Design and Transactions** showed. `baseVersion` tells the server which copy the user edited.

---

## 3. The Sync Loop

Sync runs in two halves and push comes first.

1. **Push.** Send the outbox with each record's base version. **Queueing Actions While Offline** built that outbox.
2. **Pull.** Ask for every change since the saved cursor and get rows and tombstones and a new cursor.
3. **Apply.** Write the rows and the cursor in one transaction so a crash repeats the pull instead of skipping rows.

![Sync pushes the outbox with If-Match and sends a 412 to a merge. Then it pulls since the cursor and writes rows and cursor together](../images/offline-first-and-sync-conflicts/sync-loop.png)

*Push first and pull second. Save the cursor with its rows.*

```plaintext
GET /api/sync/pull?since=4182

200 OK
{
  "changes": [
    { "id": "B7", "version": 6, "pickers": 18, "status": "sprayed", "note": "Pick the lower slope first" },
    { "id": "T9", "version": 3, "deleted": true }
  ],
  "cursor": 4185,
  "hasMore": false
}
```

The cursor is a server sequence that only goes up so nothing is skipped or read twice.

Device clocks cannot order changes. They drift and people set them by hand and a dead battery can reset one by years. Only the server sees every write in one order so its versions decide.

---

## 4. Tombstones for Deletes

A delete is the easiest change to lose. If the server just drops the row then a device that missed the delete still holds the old copy. Its next edit makes the server create a fresh row. A naive sync that uploads every row the server lacks does the same.

![Without a tombstone an old phone copy creates T9 again. With one the phone gets a 412 and drops its copy](../images/offline-first-and-sync-conflicts/tombstone.png)

*Remember the delete or an old copy will undo it.*

A tombstone keeps the id with `deleted: true` and a higher version. A push with an old If-Match gets a 412 and a pull hands the tombstone to every device. Keep tombstones longer than any device stays offline. An older cursor forces a full resync after unsent edits are saved for the user.

---

## 5. Detecting a Conflict

Detection is cheap when every record carries a version. The client sends the version it started from and the server checks it.

![Both send If-Match 3. The laptop arrives first and gets 200. The phone gets a 412 with the v4 copy](../images/offline-first-and-sync-conflicts/conflict.png)

*The second writer learns about the first from the 412.*

```js
async function pushBlock(entry) {
  const res = await fetch(`/api/blocks/${entry.entity}`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json", "If-Match": `"${entry.baseVersion}"` },
    body: JSON.stringify(entry.fields),
  });
  if (res.status === 412) return resolveConflict(entry, await res.json());
  if (!res.ok) throw new Error(`push failed with ${res.status}`);
  await markSynced(entry, await res.json());
}
```

A matching version lets the write through. A mismatch returns **412 Precondition Failed** with the current copy in the body. APIs that carry the version in the body answer **409 Conflict** instead. The previous lesson sent these replies to conflict handling and this lesson is that handler.

---

## 6. Conflict Strategies

Pick a strategy per record type or per field by asking what losing a value would cost.

| Strategy | How It Works | What It Loses | Good For |
|---|---|---|---|
| Last write wins | The write that arrives last replaces the record | Every field the other side changed | Values nobody minds losing |
| Server wins | Keep the server copy | The user's offline work | Data the server owns such as prices |
| Client wins | The device copy overwrites the server | Edits other people made | Drafts only one person edits |
| Field level merge | Compare each field with the base | Nothing unless both changed one field | Forms with many separate fields |
| Keep both | Save both copies for the user | Nothing but the user must decide | Notes and text |
| Domain rules | Business logic decides | Only what the rule allows | Stock and statuses |

![Five questions asked from the top. Counters merge as CRDTs and rules come next. Different fields merge. A clash on one field goes to the user unless it is cheap to lose](../images/offline-first-and-sync-conflicts/strategies.png)

*Try the automatic answers first. Ask the user last.*

Domain rules beat generic ones. A spray status moves from scheduled to sprayed to checked and never back so the later stage wins. Fertiliser stock is sent as a change such as issue 3 bags and never as a total. The server refuses any change that would take stock below zero.

> **Golden Rule**
> 
> Never let the last write win on a whole record that two people edit. It quietly throws away every field the other person changed.

---

## 7. The Three Way Merge

A two way compare sees that the phone and the server disagree. Only the base tells who changed what.

![Pickers changed on both sides so the user decides. Status changed only on the phone and the note only on the server so both are kept](../images/offline-first-and-sync-conflicts/merge.png)

*Compare each side with the base and keep every change that does not clash.*

```js
export function mergeFields(base, mine, theirs, fields) {
  const merged = { ...theirs };
  const conflicts = [];
  for (const f of fields) {
    if (mine[f] === theirs[f] || mine[f] === base[f]) continue;
    if (theirs[f] === base[f]) merged[f] = mine[f];
    else conflicts.push({ field: f, base: base[f], mine: mine[f], theirs: theirs[f] });
  }
  return { merged, conflicts };
}
```

Fields one side changed take that side's value. A field both changed to different values is a true conflict and waits for a person. The merged copy goes back with If-Match set to the version from the 412. Store the base next to each edited record and replace it only after a successful sync.

---

## 8. Conflicts on Screen

Most conflicts should never reach the user. The rest need a screen that makes the choice easy.

| Situation | What to Do |
|---|---|
| Different fields changed or a rule decides | Merge silently and log it |
| One field changed to two values | Show a compare screen and keep the record usable |
| Deleted on another device | Say who deleted it and offer to restore the user's copy |
| A long note edited on both sides | Show both and let the user copy parts of each |

- **Both values side by side.** Mine and theirs with who changed each and when.
- **Never lose input.** The user's value stays in IndexedDB until they choose.
- **Badge and log.** A Needs review mark and lines such as Office note kept and your status kept.

---

## 9. CRDTs in Brief

Some data can be shaped so conflicts cannot happen. These are conflict free replicated data types.

- **Counters.** Each device owns one slot and the total is the sum. A merge keeps the larger value per slot.
- **Sets.** Every add carries a unique tag and a remove names the tags it saw so all devices agree.
- **Text.** Yjs and Automerge give every character an id so two typists both keep their words.

```js
const add = (counter, deviceId, n) => ({ ...counter, [deviceId]: (counter[deviceId] ?? 0) + n });

const merge = (a, b) => {
  const out = { ...a };
  for (const [id, n] of Object.entries(b)) out[id] = Math.max(out[id] ?? 0, n);
  return out;
};

const total = (counter) => Object.values(counter).reduce((sum, n) => sum + n, 0);
```

The merge gives the same answer in any order and however often it runs so a resend cannot double a count. CRDTs pay off for counters and tag lists and shared text. A form with plain fields is simpler to merge field by field. **Collaborative Editing with OT vs CRDT** covers shared text later in the course.

---

## 10. Many Devices and Many Users

Most conflicts come from one person on two devices or two colleagues on one record.

| Case | What Goes Wrong | What to Do |
|---|---|---|
| One user on a phone and a laptop | Her own edits clash and her pushes return in the pull | Tag writes with a device id and skip rows already confirmed |
| Two users on one record | One edit quietly replaces the other | Merge fields and show who changed what |
| Old offline app and a new server | A phone offline across a release pushes an old shape | Send a schema version. The server upgrades known shapes and refuses others until the app updates |

**Optimistic UI with Conflicts** covers the same clash on real time screens. **Optimistic Updates and Rollback** covered undoing a refused change while online.

---

## 11. A Real Story: The Coffee Block That Forgot Its Notes

Chikkamagaluru in Karnataka is where coffee first grew in India. Its estates climb steep hills and most blocks have no signal at all.

A software company in the town sells an estate app to growers. Supervisors log pickers and spraying and bags of cherry on phones. Managers plan on laptops where the line often drops.

The app was offline first but whole records won by device time. Product head Meghana Urs got angry calls all season. Notes from manager Nandini Thimmaiah vanished after a supervisor synced. Deleted spray tasks came back as blank rows. A block lost a gang's morning of bags and one phone ran 45 minutes fast so its old edits beat everything.

Frontend developer Chethan Somaiah rebuilt the sync in three weeks.

> 💡 **Step by Step**
> 
> - Every block carried a server version and each push sent it in If-Match.
> - Phones kept the base copy so a 412 could merge field by field.
> - Spray status followed the rule that a later stage wins.
> - Bags became a counter with one slot per device.
> - Deletes left tombstones for 45 days.
> - Pulls used a server cursor and device clocks only labelled times.
> - A compare screen handled the few true conflicts.

Field supervisor Prajwal Poojary saw that screen twice in the first month. Lost notes and ghost tasks stopped and bag totals matched the weighbridge.

---

## 12. Two Devices and One Block in JavaScript

This demo replays one estate day with a fake server and two offline devices on a fake clock. It needs Node.js 18 or newer.

```js
const FIELDS = ["pickers", "status", "note"];
const clock = { now: 0, quiet: false };
const at = (h, m) => {
  clock.now = h * 60 + m;
};
const hhmm = (t) => `${String(Math.floor(t / 60)).padStart(2, "0")}:${String(t % 60).padStart(2, "0")}`;
const log = (text) => {
  if (!clock.quiet) console.log(`${hhmm(clock.now)}  ${text}`);
};
const detail = (text) => {
  if (!clock.quiet) console.log(`         ${text}`);
};
const part = (title) => console.log(`\n${title}`);
const quietly = (fn) => {
  clock.quiet = true;
  const result = fn();
  clock.quiet = false;
  return result;
};
const pick = (row) => Object.fromEntries(Object.entries(row).filter(([k]) => !["id", "version", "stamp"].includes(k)));
const fmt = (fields) =>
  Object.entries(fields)
    .map(([k, v]) => (typeof v === "string" && v.includes(" ") ? `${k} "${v}"` : `${k} ${v}`))
    .join(", ");
const show = (row) => (row.deleted ? `${row.id} v${row.version} deleted` : `${row.id} v${row.version} ${fmt(pick(row))}`);

function save(server, row) {
  server.seq += 1;
  server.rows.set(row.id, row);
  server.changes.push({ seq: server.seq, row });
  return row;
}

function makeServer(tombstones) {
  const server = { tombstones, seq: 40, rows: new Map(), changes: [] };
  save(server, { id: "B7", version: 3, pickers: 14, status: "scheduled", note: "Berries ripe on the lower slope" });
  save(server, { id: "T9", version: 2, task: "Spray rows 4 to 6", status: "open" });
  return server;
}

function put(server, id, fields, ifMatch) {
  const current = server.rows.get(id);
  if (current && current.version !== ifMatch) return { status: 412, current };
  const row = save(server, { ...current, ...fields, id, version: (current?.version ?? 0) + 1 });
  return { status: current ? 200 : 201, row };
}

function putWhole(server, id, record, stamp) {
  const current = server.rows.get(id);
  if (current.stamp > stamp) return { kept: current };
  return { replaced: current.version, row: save(server, { ...record, id, version: current.version + 1, stamp }) };
}

function removeRow(server, id) {
  const current = server.rows.get(id);
  if (server.tombstones) return save(server, { id, version: current.version + 1, deleted: true });
  server.rows.delete(id);
  server.changes = server.changes.filter((c) => c.row.id !== id);
}

function pull(server, since) {
  const latest = new Map();
  for (const c of server.changes) if (c.seq > since) latest.set(c.row.id, c.row);
  return { changes: [...latest.values()], cursor: server.seq };
}

function makeDevice(name, skew) {
  return { name, skew, cursor: 0, base: new Map(), local: new Map(), edits: new Map(), stamps: new Map(), mergeLog: [] };
}

function syncPull(device, server) {
  const { changes, cursor } = pull(server, device.cursor);
  for (const row of changes) {
    if (row.deleted) {
      device.base.delete(row.id);
      device.local.delete(row.id);
    } else if (!device.edits.has(row.id)) {
      device.base.set(row.id, row);
      device.local.set(row.id, { ...row });
    }
  }
  log(`${device.name} pulls since ${device.cursor}: ${changes.length} ${changes.length === 1 ? "change" : "changes"} and the cursor is now ${cursor}`);
  device.cursor = cursor;
}

function edit(device, id, fields) {
  device.local.set(id, { ...device.local.get(id), ...fields });
  device.edits.set(id, { ...device.edits.get(id), ...fields });
  device.stamps.set(id, clock.now + device.skew);
  log(`${device.name} edits ${id} offline: ${fmt(fields)}`);
}

function confirm(device, row) {
  device.base.set(row.id, row);
  device.local.set(row.id, { ...row });
  device.edits.delete(row.id);
}

function send(device, server, id) {
  const ifMatch = device.base.get(id).version;
  const fields = device.edits.get(id);
  const res = put(server, id, fields, ifMatch);
  const reply =
    res.status !== 412
      ? `${res.status} and ${id} is now v${res.row.version}`
      : res.current.deleted
        ? `412 because ${id} v${res.current.version} is a tombstone`
        : `412 because the server is at v${res.current.version}`;
  log(`${device.name} sends ${fmt(fields)} for ${id} with If-Match ${ifMatch}: ${reply}`);
  if (res.status < 300) confirm(device, res.row);
  return res;
}

function lwwSend(device, server, id) {
  const stamp = device.stamps.get(id);
  const res = putWhole(server, id, pick(device.local.get(id)), stamp);
  log(`${device.name} sends all of ${id} stamped ${hhmm(stamp)}: ${res.kept ? "older stamp so the server ignores it" : `replaces v${res.replaced} and is saved as v${res.row.version}`}`);
}

function threeWay(base, mine, theirs) {
  const merged = {};
  const notes = [];
  const conflicts = [];
  for (const f of FIELDS) {
    const [b, m, t] = [base[f], mine[f], theirs[f]];
    if (m === t) {
      merged[f] = m;
      notes.push(`${f.padEnd(8)} ${m === b ? "nobody changed it" : "both made the same change"}`);
    } else if (m === b) {
      merged[f] = t;
      notes.push(`${f.padEnd(8)} only the laptop changed it so take ${fmt({ [f]: t }).slice(f.length + 1)}`);
    } else if (t === b) {
      merged[f] = m;
      notes.push(`${f.padEnd(8)} only the phone changed it so keep ${m}`);
    } else {
      merged[f] = t;
      conflicts.push({ field: f, mine: m, theirs: t });
      notes.push(`${f.padEnd(8)} both changed it to ${m} and ${t} so ask the user`);
    }
  }
  return { merged, notes, conflicts };
}

function setup(tombstones) {
  const server = makeServer(tombstones);
  const phone = makeDevice("phone", 45);
  const laptop = makeDevice("laptop", 0);
  at(7, 0);
  syncPull(phone, server);
  syncPull(laptop, server);
  return { server, phone, laptop };
}

function offlineEdits({ phone, laptop }) {
  at(11, 10);
  edit(phone, "B7", { pickers: 18, status: "sprayed" });
  at(11, 20);
  edit(laptop, "B7", { pickers: 16, note: "Pick the lower slope first" });
  log(`the phone clock runs ${phone.skew} minutes fast so its edit is stamped ${hhmm(phone.stamps.get("B7"))}`);
}

part("Part 1: Both devices load block B7 at 07:00 and then lose signal");
const first = setup(true);
log(`both hold ${show(first.phone.local.get("B7"))}`);
offlineEdits(first);

part("Part 2: The old app sends whole records and the newest device time wins");
const old = quietly(() => {
  const s = setup(false);
  offlineEdits(s);
  return s;
});
at(11, 30);
lwwSend(old.laptop, old.server, "B7");
at(11, 40);
lwwSend(old.phone, old.server, "B7");
log(`server ${show(old.server.rows.get("B7"))}`);
log("lost: the laptop note and its pickers count of 16");
log("the phone edit was made at 11:10 and still beat the laptop edit made at 11:20");

part("Part 3: Version numbers and a three way field merge");
const s3 = quietly(() => {
  const s = setup(true);
  offlineEdits(s);
  return s;
});
at(11, 30);
send(s3.laptop, s3.server, "B7");
at(11, 40);
const rejected = send(s3.phone, s3.server, "B7");
const base = s3.phone.base.get("B7");
const { merged, notes, conflicts } = threeWay(base, s3.phone.local.get("B7"), rejected.current);
log(`phone merges against its base v${base.version}`);
for (const n of notes) detail(n);
s3.phone.base.set("B7", rejected.current);
s3.phone.edits.set("B7", Object.fromEntries(FIELDS.filter((f) => merged[f] !== rejected.current[f]).map((f) => [f, merged[f]])));
send(s3.phone, s3.server, "B7");
for (const c of conflicts) log(`${c.field} stays ${c.theirs} on the server and the compare screen shows phone ${c.mine} and laptop ${c.theirs}`);
at(11, 45);
log(`Prajwal picks ${conflicts[0].mine} on the compare screen`);
s3.phone.edits.set("B7", { [conflicts[0].field]: conflicts[0].mine });
send(s3.phone, s3.server, "B7");
log(`server ${show(s3.server.rows.get("B7"))}`);
syncPull(s3.laptop, s3.server);
log(`laptop now shows ${show(s3.laptop.local.get("B7"))}`);

part("Part 4: The laptop deletes task T9 while the offline phone still edits it");
for (const tombstones of [false, true]) {
  console.log(tombstones ? "With tombstones" : "Without tombstones");
  const s = quietly(() => setup(tombstones));
  at(11, 15);
  edit(s.phone, "T9", { status: "done" });
  at(12, 0);
  removeRow(s.server, "T9");
  s.laptop.local.delete("T9");
  s.laptop.base.delete("T9");
  log(tombstones ? `laptop deletes T9 and the server keeps ${show(s.server.rows.get("T9"))}` : "laptop deletes T9 and the server forgets the row");
  at(12, 30);
  const res = send(s.phone, s.server, "T9");
  if (res.status === 201) log(`the deleted task is back as a ghost row ${show(res.row)} with no task name`);
  if (res.current?.deleted) {
    s.phone.mergeLog.push({ id: "T9", lost: s.phone.edits.get("T9") });
    s.phone.edits.delete("T9");
    s.phone.local.delete("T9");
    s.phone.base.delete("T9");
    log(`phone removes T9 and keeps ${fmt(s.phone.mergeLog[0].lost)} in its merge log`);
  }
  syncPull(s.laptop, s.server);
  log(`laptop list: ${[...s.laptop.local.keys()].join(" and ")}`);
}

part("Part 5: Bags of cherry picked on B7 and counted on both devices offline");
console.log("A plain number where the last write wins");
at(14, 0);
const plain = { bags: 40 };
const phoneTotal = plain.bags + 12;
const laptopTotal = plain.bags + 9;
log(`phone reads ${plain.bags} and adds 12 so it holds ${phoneTotal}`);
log(`laptop reads ${plain.bags} and adds 9 so it holds ${laptopTotal}`);
at(16, 0);
plain.bags = phoneTotal;
plain.bags = laptopTotal;
log(`phone sends ${phoneTotal} and then the laptop sends ${laptopTotal}`);
log(`server keeps ${plain.bags} and the 12 bags from the phone are gone`);

console.log("A counter CRDT with one slot per device");
const mergeCounts = (a, b) => Object.fromEntries([...new Set([...Object.keys(a), ...Object.keys(b)])].map((k) => [k, Math.max(a[k] ?? 0, b[k] ?? 0)]));
const sum = (c) => Object.values(c).reduce((a, b) => a + b, 0);
const slots = (c) => Object.entries(c).map(([k, v]) => `${k} ${v}`).join(", ");
const serverCount = { office: 40 };
const phoneCount = { ...serverCount, phone: 12 };
const laptopCount = { ...serverCount, laptop: 9 };
at(14, 0);
log(`phone adds 12 to its own slot: ${slots(phoneCount)}`);
log(`laptop adds 9 to its own slot: ${slots(laptopCount)}`);
at(16, 0);
let counts = mergeCounts(mergeCounts(serverCount, phoneCount), laptopCount);
log(`server takes the larger value in each slot: ${slots(counts)}`);
log(`total ${sum(counts)} bags and nothing is lost`);
counts = mergeCounts(counts, phoneCount);
log(`the phone resends its copy and the total is still ${sum(counts)}`);
```

Save it as sync_conflicts.mjs and run `node sync_conflicts.mjs` in a terminal.

```plaintext

Part 1: Both devices load block B7 at 07:00 and then lose signal
07:00  phone pulls since 0: 2 changes and the cursor is now 42
07:00  laptop pulls since 0: 2 changes and the cursor is now 42
07:00  both hold B7 v3 pickers 14, status scheduled, note "Berries ripe on the lower slope"
11:10  phone edits B7 offline: pickers 18, status sprayed
11:20  laptop edits B7 offline: pickers 16, note "Pick the lower slope first"
11:20  the phone clock runs 45 minutes fast so its edit is stamped 11:55

Part 2: The old app sends whole records and the newest device time wins
11:30  laptop sends all of B7 stamped 11:20: replaces v3 and is saved as v4
11:40  phone sends all of B7 stamped 11:55: replaces v4 and is saved as v5
11:40  server B7 v5 pickers 18, status sprayed, note "Berries ripe on the lower slope"
11:40  lost: the laptop note and its pickers count of 16
11:40  the phone edit was made at 11:10 and still beat the laptop edit made at 11:20

Part 3: Version numbers and a three way field merge
11:30  laptop sends pickers 16, note "Pick the lower slope first" for B7 with If-Match 3: 200 and B7 is now v4
11:40  phone sends pickers 18, status sprayed for B7 with If-Match 3: 412 because the server is at v4
11:40  phone merges against its base v3
         pickers  both changed it to 18 and 16 so ask the user
         status   only the phone changed it so keep sprayed
         note     only the laptop changed it so take "Pick the lower slope first"
11:40  phone sends status sprayed for B7 with If-Match 4: 200 and B7 is now v5
11:40  pickers stays 16 on the server and the compare screen shows phone 18 and laptop 16
11:45  Prajwal picks 18 on the compare screen
11:45  phone sends pickers 18 for B7 with If-Match 5: 200 and B7 is now v6
11:45  server B7 v6 pickers 18, status sprayed, note "Pick the lower slope first"
11:45  laptop pulls since 42: 1 change and the cursor is now 45
11:45  laptop now shows B7 v6 pickers 18, status sprayed, note "Pick the lower slope first"

Part 4: The laptop deletes task T9 while the offline phone still edits it
Without tombstones
11:15  phone edits T9 offline: status done
12:00  laptop deletes T9 and the server forgets the row
12:30  phone sends status done for T9 with If-Match 2: 201 and T9 is now v1
12:30  the deleted task is back as a ghost row T9 v1 status done with no task name
12:30  laptop pulls since 42: 1 change and the cursor is now 43
12:30  laptop list: B7 and T9
With tombstones
11:15  phone edits T9 offline: status done
12:00  laptop deletes T9 and the server keeps T9 v3 deleted
12:30  phone sends status done for T9 with If-Match 2: 412 because T9 v3 is a tombstone
12:30  phone removes T9 and keeps status done in its merge log
12:30  laptop pulls since 42: 1 change and the cursor is now 43
12:30  laptop list: B7

Part 5: Bags of cherry picked on B7 and counted on both devices offline
A plain number where the last write wins
14:00  phone reads 40 and adds 12 so it holds 52
14:00  laptop reads 40 and adds 9 so it holds 49
16:00  phone sends 52 and then the laptop sends 49
16:00  server keeps 49 and the 12 bags from the phone are gone
A counter CRDT with one slot per device
14:00  phone adds 12 to its own slot: office 40, phone 12
14:00  laptop adds 9 to its own slot: office 40, laptop 9
16:00  server takes the larger value in each slot: office 40, phone 12, laptop 9
16:00  total 61 bags and nothing is lost
16:00  the phone resends its copy and the total is still 61
```

Here is what each part does.

1. **put and pull.** The fake server with If-Match checks and a change log read by cursor.
2. **putWhole.** The old rule where the newest device stamp wins.
3. **removeRow.** Deletes with or without a tombstone.
4. **threeWay.** Compares each field with the base.
5. **mergeCounts.** The counter CRDT.

In Part 2 the fast phone clock wipes the laptop note. Part 3 keeps both edits while pickers waits for Prajwal. Without a tombstone T9 returns as a ghost. The plain number drops 12 bags and the counter keeps all 61.

Try these changes yourself.

1. Set the phone skew to 0 and see which edit Part 2 keeps.
2. Make the laptop also set pickers to 18 and check that no conflict appears.

---

## 13. Common Mistakes

Each looks fine until two devices meet.

- Building offline first for payments or seat bookings.
- Ordering changes by the device clock.
- Deleting server rows without a tombstone.
- Letting whole records that two people edit go to the last writer.
- Not storing the base copy.
- Discarding the user's value when a conflict appears.
- Sending totals instead of changes for stock and counts.
- Saving the cursor before the pulled rows.

---

## 14. Interview Questions

These check that you can defend a sync design.

| Question | Short Answer |
|---|---|
| What does offline first mean? | The UI reads and writes a local database and sync runs in the background. |
| When is it a bad fit? | When the server must decide such as payments or limited seats. |
| How is a conflict detected? | The base version goes in If-Match and a mismatch returns 412. |
| Why keep the base copy? | It tells the merge which side changed each field. |
| Why tombstones? | So an old copy cannot bring a deleted record back. |
| Why not order by device time? | Device clocks drift and can be set by hand. |
| When is a CRDT worth it? | For counters and sets and shared text. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- The local database is the source of truth and the network only syncs it.
- Use it for field work and forms. Skip it for money and seats.
- Push the outbox and then pull since a server cursor.
- Versions in If-Match catch conflicts with a 412.
- Merge fields against the base and ask only about true conflicts.
- Tombstones stop deleted records from coming back.
- Counters and sets can be CRDTs that never conflict.

The next lesson **Core Web Vitals** opens the Performance module with the numbers Google uses to judge how a page feels.
