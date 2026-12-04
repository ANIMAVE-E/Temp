# Knowledge Access Control

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-knowledge-access-control

An agent that searches company documents is only as safe as its search. Teams often put every file into one index so the agent can find anything. Then a field worker asks a simple question and the agent quotes the salary sheet. The original folders had permissions but the index threw them away. **Knowledge access control** keeps document permissions all the way to the answer. Each document is indexed with the groups allowed to read it and a sensitivity label. At question time the agent looks up the user's groups and searches only the passages those groups may read. The model never sees anything else so it cannot repeat it. When someone's access changes the index follows within minutes.

![Documents are indexed with their groups. Then the platform looks up which groups the person belongs to. Results are filtered before ranking. Answers come only from allowed passages. Permission changes sync quickly](../images/aad-knowledge-access-control/overview.png)

*The agent reads only what the user may read.*

This lesson covers how permissions travel into the index and why filtering must happen before ranking. It also covers keeping permissions fresh. A Python example then lets three NGO staff search the same documents.

---

## 1. Understanding Knowledge Access

These words describe protecting documents that agents search.

- **Access control list:** The users or groups allowed to read a document.
- **Sensitivity label:** A tag such as public or confidential or restricted.
- **Pre filtering:** Removing forbidden passages before ranking results.
- **Post filtering:** Removing forbidden passages after picking top results.
- **Permission sync:** Copying permission changes from the source into the index.
- **Indirect leak:** Revealing secret content through a summary or a count.

> 💡 **Think of It Like This**
> 
> Think of the office of an arts NGO in Madhubani with a cupboard for each team. The librarian who fetches files for staff carries a list of which cupboards each person may open.
> 
> A volunteer asking about pay is shown the volunteer guide and never the HR cupboard. When someone changes job the list is updated that same day.
> 
> **The cupboard list is the access control list. Fetching only from allowed cupboards is pre filtering. Updating the list the same day is permission sync.**

---

## 2. A Real Story: The Salary Sheet

Madhubani is a district in north Bihar famous for Mithila painting. Many women in its villages earn a living from this art.

### 2.1 The Setup

An NGO in Madhubani trained women artists and managed their stipends and sales. It built an agent so staff and volunteers could ask questions about schedules and policies. Director Arun Jha wanted fewer calls to the head office. Developer Neha Karn put the shared drive into one search index including HR and finance folders.

### 2.2 What Went Wrong

A volunteer asked what a field volunteer is paid. The agent quoted the HR salary sheet with every staff member's pay. Within a day the sheet was the talk of the office.

Later a visitor asked about artists and was shown names with bank details. A donor heard of it and asked for a review of data handling.

![Every file was put into one search index. A volunteer asked about salary. The agent quoted the HR salary sheet. Staff anger and a donor complaint followed](../images/aad-knowledge-access-control/salary.png)

*The index forgot the folder permissions.*

### 2.3 Permissions in the Index

Neha rebuilt the index with access rules.

> 💡 **Step by Step**
> 
> - Each document was indexed with its allowed groups and a label.
> - The agent read group membership from the login.
> - Search ranked only passages those groups could read.
> - Restricted files like bank details were left out of the index.
> - Group changes in the HR system were copied to the index every few minutes.
> - Answers cited document ids so reviewers could check access.

---

## 3. Filter Before Ranking

Where the filter sits changes the answer.

![Filtering after top results may cut out allowed passages and often gives an empty answer. Filtering before ranking ranks only allowed passages and gives the best answer the user may see](../images/aad-knowledge-access-control/filters.png)

*Filter first and then rank.*

| Approach | Safe | Useful |
|---|---|---|
| No filter | No | Yes but leaks |
| Filter after top results | Yes | Often returns little or nothing |
| Filter before ranking | Yes | Returns the best allowed passages |

Real vector stores support this directly. You store the allowed groups as metadata on each chunk and pass a filter with the query so the nearest neighbour search only walks allowed chunks. Chroma takes a `where` filter and Qdrant and Pinecone and pgvector have their own metadata filters. If a store can only filter after search then ask for many more results than you need and filter those. That still risks an empty answer for users who can read only a small part of the corpus.

> **Golden Rule**
> 
> Never let forbidden passages reach the model even to be ignored. Text placed in the prompt can always find its way into the answer.

---

## 4. Keeping Permissions Fresh

Old permissions are wrong permissions.

- **Copy groups at index time:** Store them with every passage.
- **Sync changes quickly:** Minutes and not weeks.
- **Check groups at question time:** Read them from the live login.
- **Reindex on moves:** A file moved to another folder may change readers.
- **Remove deleted files:** Deleted at the source means deleted in the index.

---

## 5. Indirect Leaks

Data can leak without being quoted.

| Leak | Example | Guard |
|---|---|---|
| Summaries | Average salary from a hidden sheet | Summaries use allowed passages only |
| Counts | There are 3 cases about this person | Count only what the user may see |
| Titles | Showing a hidden file's name | Hide titles of forbidden files |
| Caches | Answer reused for another user | Include groups in cache keys |

---

## 6. Knowledge Access in Python

This example indexes five NGO documents with groups and labels. A volunteer asks about salary. With no control the salary sheet comes back. Filtering after taking the top result leaves nothing. Filtering before ranking returns the volunteer guide. Three users then ask about the grant and each sees different files. Finally finance access is removed from one user and her results change at once.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Word overlap stands in for a real search score.

```python
DOCS = {
    "D1": {"text": "Annual report artists trained 420 women in Mithila painting", "groups": {"everyone"}, "label": "public"},
    "D2": {"text": "Salary sheet staff salary programme officer Rs 38000 field volunteer Rs 12000", "groups": {"hr"}, "label": "confidential"},
    "D3": {"text": "Donor agreement grant Rs 40 lakh for painting training over two years", "groups": {"leadership", "finance"}, "label": "confidential"},
    "D4": {"text": "Volunteer guide painting training schedule and village visit salary claims process", "groups": {"everyone"}, "label": "public"},
    "D5": {"text": "Artist list with Aadhaar and bank details for painting stipend", "groups": {"finance"}, "label": "restricted"},
}

USERS = {
    "volunteer.kiran": {"everyone", "field"},
    "accounts.rita": {"everyone", "finance"},
    "director.arun": {"everyone", "leadership"},
}


def score(query, text):
    words = set(query.lower().split())
    return len(words & set(text.lower().split()))


def retrieve_all(query, k=2):
    ranked = sorted(DOCS, key=lambda d: -score(query, DOCS[d]["text"]))
    return [d for d in ranked[:k] if score(query, DOCS[d]["text"]) > 0]


def retrieve_post_filter(user, query, k=2):
    return [d for d in retrieve_all(query, k) if DOCS[d]["groups"] & USERS[user]]


def retrieve_pre_filter(user, query, k=2):
    allowed = [d for d in DOCS if DOCS[d]["groups"] & USERS[user]]
    ranked = sorted(allowed, key=lambda d: -score(query, DOCS[d]["text"]))
    return [d for d in ranked[:k] if score(query, DOCS[d]["text"]) > 0]


def show(label, ids):
    shown = [f"{d}({DOCS[d]['label']})" for d in ids] or ["nothing"]
    print(f"  {label:<26} {', '.join(shown)}")


def main():
    q1 = "what is the salary of a field volunteer"
    print(f"Volunteer asks: {q1}")
    show("no access control", retrieve_all(q1, k=1))
    show("filter after top 1", retrieve_post_filter("volunteer.kiran", q1, k=1))
    show("filter before ranking", retrieve_pre_filter("volunteer.kiran", q1, k=1))
    print()
    q2 = "painting grant Rs lakh"
    print(f"Three users ask: {q2}")
    for user in USERS:
        show(user, retrieve_pre_filter(user, q2))
    print()
    print("Finance access removed from accounts.rita in the HR system")
    USERS["accounts.rita"].discard("finance")
    show("accounts.rita now", retrieve_pre_filter("accounts.rita", q2))
    show("accounts.rita artist list", retrieve_pre_filter("accounts.rita", "artist aadhaar bank details"))


main()
```

### 6.2 What You Will See

Save the file as knowledge_access.py and run `python knowledge_access.py`.

```text
Volunteer asks: what is the salary of a field volunteer
  no access control          D2(confidential)
  filter after top 1         nothing
  filter before ranking      D4(public)

Three users ask: painting grant Rs lakh
  volunteer.kiran            D1(public), D4(public)
  accounts.rita              D3(confidential), D1(public)
  director.arun              D3(confidential), D1(public)

Finance access removed from accounts.rita in the HR system
  accounts.rita now          D1(public), D4(public)
  accounts.rita artist list  nothing
```

### 6.3 How the Code Works

1. **DOCS.** Each document with its allowed groups and a label.
2. **retrieve_all.** Ranks every document with no access check.
3. **retrieve_post_filter.** Picks the top results and then removes forbidden ones.
4. **retrieve_pre_filter.** Removes forbidden documents and then ranks.
5. **USERS.** Groups per user that the last part changes.

Look at the volunteer's question. Without control the confidential salary sheet ranked first. Filtering after the top result left the volunteer with nothing. Filtering first gave the volunteer guide. For the grant question the volunteer saw only public files while finance and the director saw the donor agreement. After the accounts user Rita lost finance access the donor agreement and artist list vanished from her results. In a real system D5 with Aadhaar and bank details would stay out of the index as the golden rule in section 7 says. It is kept here only to show the filter at work.

### 6.4 Try These Changes Yourself

1. Add a sixth document for field staff only and test each user.
2. Include group names in a cache key and show two users asking the same thing.
3. Hide titles of forbidden documents in a count of matches.

---

## 7. Common Mistakes

These mistakes let the agent read past folder walls.

### 7.1 Mistakes Teams Make

- Indexing every folder with no permissions.
- Filtering after picking top results.
- Telling the model to ignore secret passages.
- Syncing permissions once a month.
- Restricted personal data placed in the index at all.
- Leaking through summaries and counts.

> **Golden Rule**
> 
> Leave the most sensitive data out of the index entirely. A record that was never indexed can never be retrieved by mistake.

---

## 8. Interview Questions

These questions check whether you understand knowledge access control.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is knowledge access control? | Keeping document permissions all the way to the answer. |
| Why filter before ranking? | So allowed results are not crowded out. |
| Why not tell the model to ignore secrets? | Text in the prompt can leak into answers. |
| What is permission sync? | Copying access changes from the source to the index. |
| What is an indirect leak? | Secrets revealed through summaries or counts. |
| Where does group membership come from? | The live login at question time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Index documents with groups and labels.
- Filter before ranking.
- Keep forbidden text out of the prompt.
- Sync permissions in minutes.
- Guard against indirect leaks.

### 9.2 What Comes Next

Every access should leave a record. The next lesson **Audit and Compliance** covers keeping proof of what agents did.

