# What if you must paginate a huge dataset?

*HLD › API*

Difficulty: **Medium** · Read: 10 min · Tags: pagination, cursor, api

> Why offset pagination breaks at scale and how cursor based pagination keeps it fast and stable.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-paginate-huge-dataset

#### **Interviewer:**

What if you must paginate a huge dataset, say millions of rows?

#### **Himanshu:**

Pagination means returning results in small pages instead of all at once. The naive way uses an offset, like skip the first 100000 rows and return the next 20. This works for small data, but on a huge dataset it gets slow and unstable, because the database still has to walk and count all the skipped rows, and the results shift if data changes between pages.

Offset pagination has two big problems at scale:

- deep pages get slow because the database scans and discards everything before the offset
- if rows are inserted or deleted between requests, items can be skipped or shown twice

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a thick book where, to read page 500, you must count every page from the beginning each time. The further you go, the longer the counting takes. Now imagine someone adds or removes pages while you read, so your counting no longer lines up and you miss or repeat content.

Offset pagination is that counting from the start. Cursor pagination is like using a bookmark instead.

#### **Interviewer:**

So what is the better approach?

#### **Himanshu:**

Cursor based pagination, sometimes called keyset pagination. Instead of an offset, each page remembers the last item it returned, and the next page asks for items after that marker.

- sort by a stable, unique key such as an id or a timestamp combined with an id
- return a cursor that points to the last item on the page
- the next request fetches items where the key is greater than the cursor
- the database jumps straight to that point using the index instead of scanning from the start

#### **Interviewer:**

Why is cursor pagination faster and more stable?

#### **Himanshu:**

It is faster because the query becomes a simple index lookup for items after the cursor, so the cost is the same whether you are on page 1 or page 10000. It is more stable because the cursor points at a real item, so inserts and deletes elsewhere do not shift your position. You keep moving forward from where you actually were, not from a counted offset that can drift.

#### **Interviewer:**

Are there any trade offs with cursors?

#### **Himanshu:**

- you cannot easily jump to an arbitrary page number, you mostly go next and previous
- the sort key must be unique and stable, often a combination of fields
- offset pagination is still fine for small datasets or admin tools where simplicity matters more

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Offset pagination is simple but slow and unstable on huge datasets because it scans everything it skips.

My approach is to:

- use cursor based pagination that fetches items after the last seen key
- sort by a unique stable key so the cursor is reliable
- let the index jump straight to the page so deep pages stay fast
- keep offset pagination only for small data or simple admin views

The key idea is to remember where you stopped with a bookmark instead of counting from the beginning every time.
