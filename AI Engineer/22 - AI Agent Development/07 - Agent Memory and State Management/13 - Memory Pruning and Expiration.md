# Memory Pruning and Expiration

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-memory-pruning-and-expiration

Memory that only grows becomes a problem. Old session data sits around long after it is useful. Notes about products that were discontinued years ago still turn up in search. Storage costs rise and retrieval gets slower and noisier. On top of that people have the right to ask that their personal data be removed. An agent needs clear rules for when memory is thrown away and a reliable way to delete everything about a person when asked.

![A nightly pruning job goes through all memory. Items that are not past their keep period are kept and so are items past it that were used recently. Raw logs past their period are archived and anything else past its period is deleted](../images/aad-memory-pruning-and-expiration/overview.png)

*Each kind of memory has a keep period. Recent use can extend it and old raw logs are archived.*

This lesson explains how to set retention rules and how to keep items that are still in use. You will also learn how to delete every copy of a person's data when asked. That includes summaries and search index entries built from it. At the end you will run a pruning job and a deletion request in Python.

---

## 1. Understanding Pruning and Expiration

These words describe how memory is kept small and clean.

- **Pruning:** Removing memory items that are no longer useful.
- **Retention period:** How long a kind of memory is kept before it expires.
- **Cold storage:** Cheap storage for items that must be kept but are rarely read. Raw logs often go here.
- **Deletion request:** A request from a person to remove their personal data.
- **Lineage:** The record of which items were built from which. A summary built from two episodes has those two episodes in its lineage.
- **Deletion log:** A record that a deletion request was carried out. It holds the date and the scope but no personal data.

> 💡 **Think of It Like This**
> 
> Think of a blanket shop in Panipat cleaning its storeroom before Diwali. Samples nobody has asked for in a year are thrown out. Old account books go to the godown because the law says they must be kept. Samples that buyers asked for last month stay on the shelf whatever their age.
> 
> A buyer once asked the shop to remove his photo from their catalogue. The owner did not stop at the printed catalogue. He also removed it from the website and the sample album and the flyer on the counter that was made from the catalogue.
> 
> **The yearly clean out is pruning. The godown is cold storage. Keeping samples asked for last month is extending by use. Hunting down every copy made from the catalogue is following lineage.**

---

## 2. A Real Story: The Name That Would Not Go Away

Panipat exports blankets and rugs and home textiles to buyers across Europe. Many of those buyers deal with the same factory for years.

### 2.1 The Setup

A home textile exporter in Panipat runs an agent for about 300 overseas buyers. After three years its memory held hundreds of thousands of items. Session data and chat summaries and episodes and raw logs had never been removed. Search was slow and often brought back notes about products that were no longer made.

### 2.2 What Went Wrong

A buyer in Hamburg wrote that their sourcing contact Rohit Malhotra had left the company. They asked the exporter to delete his personal data. The team removed his name and phone number from the buyer profile. A month later a new contact asked to repeat last winter's order. The agent said Rohit had approved the grey sample and offered to send it to his old phone number. His name was still in two old episodes and in a chat summary built from them. It was also in the search index entries made from all three.

![A buyer chat. A new contact asks to repeat the grey fleece blanket order. The agent says Rohit Malhotra approved the grey sample and offers to send it to his phone number. Alerts say his data was deleted from the profile a month ago but copies remained in old episodes and a chat summary and the search index](../images/aad-memory-pruning-and-expiration/deletion-chat.png)

*Deleting from one store was not enough. Copies built from his data were still being used.*

### 2.3 A Policy and a Full Delete

The team wrote a retention policy and rebuilt deletion to follow lineage.

> 💡 **Step by Step**
> 
> - A nightly job checks every memory item against the keep period for its kind.
> - Sessions go after 2 days and chat summaries after 90 days.
> - Episodes go after a year unless the agent used them in the last 90 days.
> - Raw logs older than 180 days are archived in cheap storage.
> - Every item records which items it was built from.
> - A deletion request removes every item that mentions the person and then anything derived from those.
> - A log records that the request was done with the date and the stores covered.

---

## 3. A Retention Policy

Sessions and summaries and episodes each get their own keep period. The period should match how long the memory stays useful and what the law requires.

| Memory Kind | Keep For | After That |
|---|---|---|
| Session data | A few hours to a few days | Delete |
| Chat summaries | About three months | Delete |
| Episodes | About a year unless used recently | Delete or turn into facts first |
| Facts | Until replaced or the user leaves | Delete with the user |
| Raw logs | Six months in normal storage | Archive for the legal period |
| Backups | A fixed short window | Expire on their own |

Write the policy down and make the job follow it. A policy that lives only in someone's head is never applied.

> **Golden Rule**
> 
> Give every kind of memory a keep period when it is designed. Memory with no expiry grows until it hurts.

---

## 4. Keeping What Is Still Used

Age alone is a blunt rule. An old episode that the agent keeps finding useful should stay.

- **Extend by use:** Record when each item was last used. Keep old items that were used in the last few months.
- **Turn episodes into facts first:** Before old episodes are deleted run consolidation so their lessons survive as facts.
- **Cap each user:** Set a limit on items per user. When it is reached the least used items go first.
- **Never prune safety facts:** A health fact or a legal hold stays until a person removes it.

In the code below three episodes older than a year survive because the agent used them in the last 90 days.

---

## 5. Deleting Everything About a Person

Personal data spreads. A name in a profile can end up in episodes and then in summaries built from them and then in the search index.

![The profile contact p1 holds the person's data. Episodes e101 and e102 feed chat summary c201. Index entries v1 and v2 come from the episodes and v4 from the summary. All of these are marked for deletion. Episode e103 and index entry v3 hold no personal data and stay](../images/aad-memory-pruning-and-expiration/lineage.png)

*Everything that mentions the person and everything built from it is deleted. Items with no link to the person stay.*

- **Record lineage:** Every derived item stores the IDs it was built from.
- **Find direct mentions:** Search every store for the person's name and phone and email. Better still tag every item with a stable person ID when it is written so the search does not depend on spelling.
- **Follow the links:** Delete or rebuild every item whose sources include a deleted item.
- **Include the index:** Search index entries are copies too and must be removed.
- **Let backups expire:** Keep backups for a short fixed time so deleted data does not live on in them.
- **Log the request:** Record the date and the stores covered. Do not copy the personal data into the log.

A summary that mixes the person with other useful facts can be rebuilt without them rather than removed outright. The Digital Personal Data Protection Act 2023 in India gives people the right to have their data erased. The buyer here is in Hamburg so the EU GDPR right to erasure applies as well. A full delete is how an agent honours both.

> **Golden Rule**
> 
> A deletion request is done only when every copy and every item built from it is gone. Deleting from one store is not deleting.

---

## 6. Build Pruning and Deletion in Python

This example prunes a store of 192 memory items by policy. It then carries out a deletion request two ways.

### 6.1 The Full Code

```python
TODAY = 1100

POLICY = {
    "session": {"keep_days": 2},
    "chat_summary": {"keep_days": 90},
    "episode": {"keep_days": 365, "unless_used_within": 90},
    "fact": {"keep_days": None},
    "raw_log": {"keep_days": 180, "then": "archive"},
}


def build_store():
    items = []
    for i in range(40):
        items.append({"id": f"s{i}", "kind": "session", "made": TODAY - i * 3, "used": TODAY - i * 3})
    for i in range(30):
        items.append({"id": f"c{i}", "kind": "chat_summary", "made": TODAY - i * 12, "used": TODAY - i * 12})
    for i in range(60):
        used = TODAY - 30 if i % 10 == 0 else TODAY - i * 17
        items.append({"id": f"e{i}", "kind": "episode", "made": TODAY - i * 17, "used": used})
    for i in range(12):
        items.append({"id": f"f{i}", "kind": "fact", "made": TODAY - i * 80, "used": TODAY - i * 5})
    for i in range(50):
        items.append({"id": f"r{i}", "kind": "raw_log", "made": TODAY - i * 20, "used": TODAY - i * 20})
    return items


def prune(items):
    kept, deleted, archived = [], [], []
    for it in items:
        rule = POLICY[it["kind"]]
        age = TODAY - it["made"]
        recent_use = TODAY - it["used"] <= rule.get("unless_used_within", -1)
        if rule["keep_days"] is None or age <= rule["keep_days"] or recent_use:
            kept.append(it)
        elif rule.get("then") == "archive":
            archived.append(it)
        else:
            deleted.append(it)
    return kept, deleted, archived


items = build_store()
kept, deleted, archived = prune(items)
print(f"Memory items before pruning: {len(items)}")
for kind in POLICY:
    k = sum(1 for it in kept if it["kind"] == kind)
    d = sum(1 for it in deleted if it["kind"] == kind)
    a = sum(1 for it in archived if it["kind"] == kind)
    print(f"  {kind:<13} kept {k:>3}  deleted {d:>3}  archived {a:>3}")
saved_by_use = sum(1 for it in kept if it["kind"] == "episode" and TODAY - it["made"] > 365)
print(f"  old episodes kept because they were used in the last 90 days: {saved_by_use}")
print(f"Memory items after pruning: {len(kept)} active and {len(archived)} in cold storage")
print()

STORES = {
    "buyer_profile": [{"id": "p1", "text": "Contact Rohit Malhotra phone 98110 22334", "from": []}],
    "episodes": [
        {"id": "e101", "text": "Rohit Malhotra asked for 2,000 fleece blankets", "from": []},
        {"id": "e102", "text": "Rohit Malhotra approved the grey colour sample", "from": []},
        {"id": "e103", "text": "Order shipped from Panipat to Hamburg", "from": []},
    ],
    "chat_summaries": [{"id": "c201", "text": "Rohit approved samples and ordered 2,000 blankets", "from": ["e101", "e102"]}],
    "vector_index": [
        {"id": "v1", "text": "embedding of e101", "from": ["e101"]},
        {"id": "v2", "text": "embedding of e102", "from": ["e102"]},
        {"id": "v3", "text": "embedding of e103", "from": ["e103"]},
        {"id": "v4", "text": "embedding of c201", "from": ["c201"]},
    ],
}


def mentions(item, name):
    return name.split()[0] in item["text"]


def naive_delete(stores, name):
    left = {k: list(v) for k, v in stores.items()}
    left["buyer_profile"] = [it for it in left["buyer_profile"] if not mentions(it, name)]
    return left


def full_delete(stores, name):
    left = {k: list(v) for k, v in stores.items()}
    gone = set()
    changed = True
    while changed:
        changed = False
        for k, items in left.items():
            for it in list(items):
                if mentions(it, name) or set(it["from"]) & gone:
                    items.remove(it)
                    gone.add(it["id"])
                    changed = True
    return left, sorted(gone)


def copies_left(stores, removed_ids, name):
    return [f"{k}:{it['id']}" for k, items in stores.items() for it in items if mentions(it, name) or set(it["from"]) & removed_ids]


name = "Rohit Malhotra"
print(f"Deletion request: remove all personal data about {name}")
naive = naive_delete(STORES, name)
person_ids = {it["id"] for items in STORES.values() for it in items if mentions(it, name)}
print(f"  delete from the profile only: copies left {copies_left(naive, person_ids, name)}")
full, gone = full_delete(STORES, name)
print(f"  follow every copy and everything built from it: removed {gone}")
print(f"  copies left: {copies_left(full, set(gone), name)}")
print(f"  kept: {[it['id'] for items in full.values() for it in items]}")
print(f"  deletion log: request DR-17 done on day {TODAY} across {len(STORES)} stores with {len(gone)} items removed")
```

### 6.2 What You Will See

Save the file as `memory_pruning.py` and run `python memory_pruning.py`.

```text
Memory items before pruning: 192
  session       kept   1  deleted  39  archived   0
  chat_summary  kept   8  deleted  22  archived   0
  episode       kept  25  deleted  35  archived   0
  fact          kept  12  deleted   0  archived   0
  raw_log       kept  10  deleted   0  archived  40
  old episodes kept because they were used in the last 90 days: 3
Memory items after pruning: 56 active and 40 in cold storage

Deletion request: remove all personal data about Rohit Malhotra
  delete from the profile only: copies left ['episodes:e101', 'episodes:e102', 'chat_summaries:c201', 'vector_index:v1', 'vector_index:v2', 'vector_index:v4']
  follow every copy and everything built from it: removed ['c201', 'e101', 'e102', 'p1', 'v1', 'v2', 'v4']
  copies left: []
  kept: ['e103', 'v3']
  deletion log: request DR-17 done on day 1100 across 4 stores with 7 items removed
```

### 6.3 How the Code Works

1. **POLICY.** The keep period by kind. Episodes have an exception for recent use and raw logs are archived.
2. **build_store.** Makes sessions and summaries and episodes and facts and raw logs of many ages.
3. **prune.** Sorts every item into kept or deleted or archived by its kind and age and last use.
4. **STORES.** Four stores where each derived item lists the items it came from.
5. **naive_delete.** Removes the person from the profile only.
6. **full_delete.** Removes every item that mentions the person and keeps going until nothing built from a removed item is left.
7. **mentions and the log.** The demo matches on the first name to keep it short. A real system matches on a person ID. The deletion log records a request ID and counts but never the name.

### 6.4 Try These Changes Yourself

1. Change the episode exception from 90 to 30 days and count how many old episodes survive.
2. Add a fact built from e101 and check that the full delete removes it too.
3. Make the full delete rebuild c201 from e103 instead of deleting it.

---

## 7. Common Mistakes

Memory that is never pruned and data that is only half deleted are both common.

### 7.1 Mistakes Teams Make

- Shipping memory with no keep period for any kind.
- Pruning by age alone and losing items that are still used.
- Deleting old episodes without turning their lessons into facts.
- Deleting a person from the profile and forgetting summaries and the search index.
- Keeping backups for years so deleted data lives on.
- Writing personal data into the deletion log.

> **Golden Rule**
> 
> Test a deletion request end to end. After it runs search every store for the person and confirm that nothing comes back.

---

## 8. Interview Questions

These questions check whether you can keep agent memory lean and lawful.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why prune agent memory? | To keep retrieval fast and relevant and costs low and to respect data rights. |
| How do you decide what to prune? | A keep period per memory type with an exception for recent use. |
| What happens to raw logs? | They are archived for the legal period. |
| What is lineage? | The record of which items were built from which so copies can be found. |
| When is a deletion request done? | When every mention and every item built from one is gone from every store. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every memory type needs a keep period.
- Recent use can extend that period.
- Consolidate episodes into facts before deleting them.
- Record lineage so every copy can be found.
- A deletion covers every store and every derived item and is logged without personal data.

### 9.2 What Comes Next

Some memories stay but stop being correct. The next lesson **Handling Stale Information** shows how an agent notices that a memory is out of date.

