# Optimistic vs Pessimistic Locking

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/optimistic-vs-pessimistic-locking

A bus booking company in Jodhpur sells seats on overnight sleeper buses. During Diwali week thousands of people book at once. Twice in one evening two passengers were sold the same berth number 14 on the Jodhpur to Jaipur bus. Both got a confirmation SMS and both showed up.

The same week the support team found another problem. Agent Priya updated a customer's phone number while agent Karan updated the same customer's address. Karan saved last and his screen still held the old phone number. Priya's change vanished and the customer never got the boarding SMS.

Both problems have the same root. Two people read the same data and then changed it based on what they had read without noticing each other.

![Agents Priya and Karan both read customer 81 then Priya saves a new phone and Karan saves a new address with the old phone so Priya's change is lost](../images/optimistic-vs-pessimistic-locking/lost-update.png)

*A lost update when two edits overlap*

This topic explains **pessimistic locking** and **optimistic locking**. You will learn how each works in SQL and in APIs and how to choose between them. You will also learn about deadlocks and atomic updates that need no lock at all and locking across services.

---

## 1. The Lost Update Problem

Most business logic follows a read then modify then write pattern. Read the seat. Check it is free. Mark it booked. When two requests run that pattern on the same row at the same time one of them can overwrite the other.

1. Request A reads seat 14 and sees it is free.
2. Request B reads seat 14 and also sees it is free.
3. Request A writes booked by passenger A.
4. Request B writes booked by passenger B and A's booking is silently replaced.

MVCC databases do not prevent this at the default isolation level as the **MVCC** topic explains. The application has to choose a strategy. There are two broad families.

> 💡 **Think of a Library Book and a Shared Notebook**
> 
> A rare reference book in a library can be issued to one reader at a time. Others must wait until it comes back. Nobody can ever write conflicting notes in it.
> 
> A class notebook passes around freely. Each page has a version number at the top. When you want to rewrite a page you check the number is the same as when you read it. If someone else changed the page meanwhile you read the new version and try again.
> 
> **Pessimistic locking is the issued book. Optimistic locking is the numbered notebook page.**

---

## 2. Pessimistic Locking

Pessimistic locking assumes conflicts are likely. A transaction locks the data before working on it so nobody else can change it until the transaction ends.

### 2.1 How It Works in SQL

The usual tool is SELECT with FOR UPDATE inside a transaction. It reads the row and takes an exclusive row lock. Any other transaction that tries to lock or update the same row waits until the first one commits or rolls back.

![Passenger A locks seat 14 and passenger B waits until A books and commits then B gets the lock and sees the seat is already booked](../images/optimistic-vs-pessimistic-locking/pessimistic.png)

*Pessimistic locking makes the second request wait*

The second passenger never sees stale data. When the lock is finally granted it reads the latest version of the row and finds the seat taken.

### 2.2 Lock Options

| Option | Behaviour | Use For |
|---|---|---|
| FOR UPDATE | Wait until the row is free | Short critical sections such as booking a seat |
| FOR UPDATE NOWAIT | Fail at once if the row is locked | Telling users right away that someone else is booking |
| FOR UPDATE SKIP LOCKED | Skip locked rows and return the rest | Job queues where workers grab the next free task |
| FOR SHARE | Allow other readers but block writers | Making sure a parent row is not deleted while you use it |

PostgreSQL has supported SKIP LOCKED since version 9.5 and MySQL since version 8.0. It turns an ordinary table into a reliable work queue where many workers claim different rows without blocking each other.

### 2.3 Lock Granularity

Row locks are the usual choice because they block only the rows involved. Table locks block everything and are mostly used by schema changes. PostgreSQL and MySQL also offer advisory locks. These are named locks that protect an idea instead of a row. A nightly settlement job can take an advisory lock called settlement so a second copy of the job started by mistake waits or exits.

### 2.4 The Costs

- **Waiting:** other requests queue behind the lock and latency rises under contention.
- **Deadlocks:** two transactions can each wait for a lock the other holds. Section 5 covers them.
- **Held connections:** a transaction holding a lock also holds a database connection.
- **Never across user think time:** holding a lock while a person fills a form for two minutes blocks everyone else for two minutes.

---

## 3. Optimistic Locking

Optimistic locking assumes conflicts are rare. Nobody locks anything while reading or thinking. At write time the code checks whether the data changed since it was read. If it did the write is rejected and the app retries or asks the user.

### 3.1 The Version Column

Add an integer column called version to the table. Every read returns it. Every update includes it in the WHERE clause and increments it.

![Read customer 81 with version 7 then edit for two minutes with no lock and update where version is still 7 which saves as version 8 when one row changes or reports a conflict when zero rows change](../images/optimistic-vs-pessimistic-locking/optimistic.png)

*Optimistic locking checks the version at save time*

1. Priya reads customer 81 and gets version 7.
2. Karan reads customer 81 and also gets version 7.
3. Priya saves with an update that sets the new phone and version 8 where the ID is 81 and version is 7. One row changes so her save succeeds.
4. Karan saves with the same condition on version 7. The row now has version 8 so zero rows change.
5. The app tells Karan the record was changed by someone else and shows him the latest data. He reapplies his address change on top of Priya's phone.

This is a compare and swap at the row level. The database's own row lock during the single UPDATE statement makes the check and the write happen together so no race is possible.

### 3.2 Where You Meet It

| Tool | How It Does Optimistic Locking |
|---|---|
| JPA and Hibernate | A field marked with @Version and an exception on conflict |
| HTTP APIs | The client sends If-Match with the ETag it read and the server answers 412 Precondition Failed on conflict |
| DynamoDB | A condition expression on the version attribute |
| Redis | WATCH a key and the transaction aborts if the key changed |
| MongoDB | Update with a filter on the version field and check the matched count |
| Git | A push is rejected when the remote branch moved since your last fetch |

A timestamp such as updated_at can act as the version but clocks can repeat values within the same millisecond. An integer version is safer.

### 3.3 Optimistic Locking in HTTP APIs

Optimistic locking fits web and mobile apps naturally because the gap between reading and saving spans separate HTTP requests.

1. The client fetches a customer and the response carries an ETag such as v7.
2. The client sends its update with the header If-Match set to v7.
3. The server applies the update only if the current version is still v7.
4. On a mismatch the server answers 412 Precondition Failed and the client fetches the latest data.

A server can insist on this by answering 428 Precondition Required to any update without If-Match. For conflicts the app can merge automatically when the two edits touched different fields such as phone and address. Only edits to the same field need a person to decide.

### 3.4 Retrying Well

A conflict is not an error to hide. Handle it on purpose.

- **Re-read before retrying:** the retry must start from the latest data or it will fail again.
- **Limit attempts:** three tries with a short random pause is typical. Then show the conflict to the user.
- **Retry the whole unit:** rerun every step that depended on the old read and not just the final write.

---

## 4. Choosing Between Them

The deciding factor is how often conflicts really happen and how long the work takes.

| Factor | Pessimistic Fits | Optimistic Fits |
|---|---|---|
| Conflict rate | High such as a popular seat or a hot counter | Low such as editing a profile |
| Time between read and write | Milliseconds inside one transaction | Seconds or minutes of user think time |
| Cost of a retry | High such as a payment call already made | Low such as reapplying a form edit |
| Throughput under contention | Steady but requests queue | Falls sharply as retries pile up |
| Deadlock risk | Yes | No |
| Works across HTTP requests | No | Yes with a version or ETag |

A simple way to think about it is wasted work. Optimistic locking wastes one attempt for every conflict. If 1% of saves conflict that is nearly free. If 50% conflict half of all work is thrown away and pessimistic locking or a queue does better.

A third option is to raise the isolation level to Serializable. The database then detects conflicting transactions by itself and aborts one with a serialization error. The application still needs a retry loop. It suits complex transactions where listing every row to lock is hard.

---

## 5. Deadlocks

A deadlock happens when two transactions each hold a lock the other needs. Transaction A locks seat 14 and wants seat 15. Transaction B locks seat 15 and wants seat 14. Neither can move forward.

- **Detection:** databases detect the cycle and abort one transaction with a deadlock error. PostgreSQL runs this check once a lock wait passes one second unless configured otherwise.
- **Prevention:** always lock rows in the same order such as by ascending seat number. Then a cycle cannot form.
- **Timeouts:** MySQL's InnoDB gives up on a lock wait after 50 seconds unless told otherwise. Set a lower lock timeout so requests fail fast instead of piling up.
- **Retry:** treat a deadlock error as a normal retryable failure and run the whole transaction again.

---

## 6. Atomic Updates Need No Lock

Many read then write sequences can be collapsed into one statement. The database then checks and changes the row in a single step.

| Goal | Single Statement Idea |
|---|---|
| Book seat 14 only if free | Update seats set booked_by to this passenger where id is 14 and booked_by is empty |
| Spend ₹100 only if the balance allows | Update wallets set balance to balance minus 100 where id matches and balance is at least 100 |
| Count a view | Update posts set views to views plus 1 where id matches |
| Claim the next job | Update jobs set worker to me where the status is pending using SKIP LOCKED |

Check how many rows the statement changed. One means success and zero means the condition failed such as the seat being taken. This pattern is fast and safe and needs no explicit lock or version column. Reach for it first whenever the whole decision fits in one statement.

---

## 7. Locking Across Services

Row locks work inside one database. When the work spans several services or data stores other tools are needed.

- **Distributed locks:** a lock held in Redis or ZooKeeper or etcd with an expiry. Use fencing tokens so a worker whose lock expired cannot write after a new holder takes over.
- **Conditional writes:** stores such as DynamoDB and etcd support compare and swap directly which gives optimistic locking without a separate lock service.
- **Reservations:** hold a seat for ten minutes with a status of reserved and an expiry time while the passenger pays. A background job releases expired holds.
- **Single owner:** route every request for one bus to the same worker or queue partition so only one process ever changes its seats.

Distributed locks are harder than they look because clocks drift and processes pause. Prefer conditional writes and single owner designs where possible.

---

## 8. A Worked Example

The Jodhpur app handles about 1,000 booking attempts per minute during Diwali. About 5% of attempts target a seat that someone else is booking within the same second. Booking a seat inside the database takes about 20 ms.

> 💡 **Dry Run**
> 
> - **Seat booking with no protection:** about 50 attempts a minute race with another attempt and some of them double book.
> - **Seat booking with one atomic update:** the update sets booked_by only where it is still empty. The loser sees zero rows changed and is shown another seat. No locks are held beyond the single statement.
> - **Payment step:** the seat is first marked reserved for 10 minutes using the same kind of conditional statement. The payment happens outside any database lock. A job frees reservations that were never paid.
> - **Support edits:** agents edit customer records for a minute or two. A pessimistic lock would block other agents for the whole edit. Optimistic locking with a version column adds no waiting.
> - **Conflict rate on edits:** about 30 conflicts a week out of 20,000 edits which is 0.15%. Each conflict costs one agent a reload.
> - **Seat map for a whole bus:** a group booking of four seats locks the rows in ascending seat order with FOR UPDATE so two groups cannot deadlock.

| Operation | Strategy | Why |
|---|---|---|
| Single seat booking | Atomic conditional update | One statement decides and writes |
| Group booking | Pessimistic lock in seat order | Several rows must change together |
| Agent edits | Optimistic version column | Long think time and rare conflicts |
| Payment hold | Reserved status with expiry | Payment is slow and external |

---

## 9. Common Mistakes

Locking bugs often stay hidden until traffic spikes.

- **Read then write in code with no protection:** lost updates appear under load.
- **Holding a lock during user input or an external API call:** everyone else waits behind it.
- **Locking rows in random order:** deadlocks appear at peak traffic.
- **Not checking the affected row count:** an optimistic update that changed zero rows is treated as success.
- **Unlimited retries on conflict:** a hot row turns into a retry storm.
- **Using timestamps as versions:** two updates in the same millisecond look identical.
- **Reaching for a distributed lock first:** a conditional update in the database would have been simpler and safer.

---

## 10. Questions Interviewers Ask

Locking questions appear in booking systems and payments and inventory designs. These answers cover the usual follow ups.

- **What is a lost update?** Two transactions read the same row and both write based on their read so one change silently overwrites the other.
- **How does pessimistic locking work?** Lock the row first with SELECT FOR UPDATE so others wait until you commit.
- **How does optimistic locking work?** Read a version number and update only where the version is unchanged. Zero rows changed means a conflict.
- **When do you choose optimistic?** When conflicts are rare or the gap between read and write includes user think time.
- **How do you avoid deadlocks?** Lock rows in a consistent order and keep transactions short with lock timeouts and retries.
- **How would you stop double booking a seat?** A single conditional update that books only if the seat is still free plus a unique constraint as a backstop.

> **Golden Rule**
> 
> Use one conditional update when the whole decision fits in a statement. Lock first when conflicts are frequent and work is short. Check a version at save time when conflicts are rare or people take time to decide.

---

## 11. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Lost update | Read then write races and one change vanishes |
| Pessimistic | Lock first with SELECT FOR UPDATE |
| NOWAIT | Fail at once if locked |
| SKIP LOCKED | Job queues where workers take free rows |
| Optimistic | Version column checked in the UPDATE |
| Conflict signal | Zero rows changed or 412 from If-Match |
| Choose pessimistic | Frequent conflicts and short work |
| Choose optimistic | Rare conflicts or user think time |
| Deadlock fix | Same lock order and timeouts and retries |
| Atomic update | One conditional statement with no explicit lock |
| Across services | Conditional writes or fenced distributed locks |
