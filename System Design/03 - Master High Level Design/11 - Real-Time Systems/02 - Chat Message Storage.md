# Chat Message Storage

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/chat-message-storage

A hyperlocal community chat app in Muzaffarnagar connects farmers and traders and families across western Uttar Pradesh. It started with all messages in one MySQL table with columns for chat id and sender and text and time. Within a year the table held about 80 crore rows.

Opening an old busy group took several seconds because the database had to sort huge index ranges. Adding new messages slowed down as the table grew. One afternoon a schema change to add a reply column locked the table for twenty minutes and nobody could send anything. Backups took all night and restoring one would have taken a full day.

The team moved messages to a store designed for chat. Each conversation became its own partition and messages inside it stay sorted by a time ordered id. Recent messages are cached in memory and photos live in object storage. Opening any chat now takes about 50 ms no matter how old the group is and new features no longer need a table lock.

![The sender phone sends a message with a client id to the chat service which appends it to partition chat 7 in a wide column store sorted by message id and updates the conversation list for each user with the last message and delivers it to the receiver phone](../images/chat-message-storage/write.png)

*Each message is appended to its conversation and the inbox list is updated*

This topic explains **chat message storage**. You will learn the access patterns that shape chat storage and how to design partition keys and message ids. You will also learn which databases suit chat and how to handle large groups and media. Finally you will see retention and search and end to end encryption and what real chat systems use.

---

## 1. How Chat Data Is Used

Good storage design starts from the questions the app asks most often.

| Access Pattern | How Often | Shape |
|---|---|---|
| Append a new message | Very often | One write to one conversation |
| Load the latest 50 messages of a chat | Very often | Range read at the end of one conversation |
| Scroll up to older messages | Often | Range read before a given message |
| List my conversations with last message | Often | One row per conversation for a user |
| Search old messages | Rare | Full text across a user's chats |
| Edit or delete a message | Rare | Update one message by id |

Almost every read touches one conversation and asks for a range of recent messages. That points to a design where each conversation is stored together and kept in time order. Joins across conversations are rare.

> 💡 **Think of a Bank Passbook**
> 
> Each customer has a passbook with entries written one after another. To see recent transactions you open the last page. To see older ones you turn back. Nobody searches every passbook in the branch to find your entries.
> 
> When a passbook fills up the bank issues a new one and keeps the old one in storage. Recent books stay at the counter and very old ones go to the record room.
> 
> **A conversation partition is a passbook. New messages go on the last page and old pages move to cheaper storage.**

---

## 2. Message Ids

Message ids decide order and make paging easy.

| Id Type | Sortable by Time | Notes |
|---|---|---|
| Auto increment number | Yes | Needs one central counter and does not scale across servers |
| Random UUID | No | Unique but cannot order messages |
| Snowflake style id | Yes | Time plus machine plus sequence in 64 bits |
| ULID or UUID version 7 | Yes | Time ordered and globally unique |

Time ordered ids let the app ask for messages before id m1002 and get the right page. They also act as a natural sort key inside a partition. Twitter popularised Snowflake ids and Discord uses the same idea for message ids.

### 2.1 Client Ids for Retries

Phones on weak networks resend messages. The app gives each message a client id before sending. The server stores it and ignores a second message with the same client id. This prevents duplicate messages in the chat. The **Idempotency** topic explains the idea.

---

## 3. Partition Key Design

The partition key decides which messages live together.

![A table shows the partition key chat 7 with buckets 2026 10 and 2026 11 and message ids m 1001 and m 1002 and m 1003 sent by Asha and Ravi and Asha holding the bodies See you tomorrow and Okay done and Photo link](../images/chat-message-storage/layout.png)

*Messages are grouped by conversation and time bucket and sorted by message id*

- **Partition by conversation:** all messages of chat 7 live together so loading a chat is one range read.
- **Sort by message id:** newest messages are found quickly at the end.
- **Add a time bucket:** a group that runs for years would make one huge partition. Adding the month to the key splits it into many smaller ones.
- **Read the latest bucket first:** scrolling up moves to earlier buckets only when needed.

Discord described exactly this design. Its messages table used the channel id plus a time bucket as the partition key and the message id as the sort key. Without buckets very busy channels created partitions too large to manage. The **Hot Partitions** topic explains why giant partitions hurt.

---

## 4. Choosing a Database

Several kinds of databases can store chat.

| Database | Strengths | Weaknesses |
|---|---|---|
| Wide column such as Cassandra or ScyllaDB | Fast appends and range reads with easy horizontal scale | Limited queries and eventual consistency by default |
| HBase | Strong consistency with sorted rows | Heavier to operate |
| Sharded relational database | Familiar SQL and transactions | Manual sharding and big indexes |
| Document store such as MongoDB | Flexible message shape | Needs careful sharding for large volumes |
| Managed key value such as DynamoDB | Partition and sort keys fit chat well | Costs grow with heavy reads |

Many large chat systems choose wide column databases because chat is write heavy and reads are mostly ranges inside one partition. Facebook Messenger used HBase for years. Discord moved from MongoDB to Cassandra and later to ScyllaDB. A sharded relational database still works well for small and medium apps. The **SQL vs NoSQL** topic compares these families.

---

## 5. The Conversation List

The inbox screen shows each conversation with its last message and unread count. Computing this from messages every time would be slow.

- **Separate table per user:** one row per conversation the user belongs to.
- **Refreshed per message:** last message preview and time and unread count.
- **Sorted by last activity:** the newest conversations appear first.
- **Read markers:** the last message id each user has read decides the unread count.

This is a small denormalised view kept beside the main message store. The **Denormalization** topic explains why copying a little data saves a lot of work.

---

## 6. One to One and Groups

Groups change the write pattern.

| Approach | How It Works | Good For |
|---|---|---|
| Store once per conversation | One copy of each message in the group partition | Most apps and large groups |
| Copy into each member's inbox | Write the message once per member | Small groups that need per user state |

Storing once per conversation keeps writes small even for a group of 1,000. Per member state such as read position and deleted for me is stored separately and is small. Copying each message to 1,000 inboxes multiplies writes and storage a thousand times. The **Fan-Out and Fan-In** topic discusses this trade off for feeds.

---

## 7. Media and Large Payloads

Photos and voice notes and videos should not live inside message rows.

- **Upload media to object storage first:** the phone uploads directly with a signed URL.
- **Store a reference in the message:** a key and size and thumbnail and type.
- **Serve through a CDN:** forwarded memes are downloaded many times.
- **Deduplicate:** the same viral video forwarded a lakh times can be stored once using its hash.

This is the claim check idea applied to chat. The **Claim Check Pattern** and **Object Storage** topics explain it.

---

## 8. Hot and Cold Data

People read recent messages far more than old ones.

![Hot data from the last 30 days sits in an in memory cache and warm data from the last 2 years sits in the main message database and cold older messages move to object storage while media files go to object storage served through a CDN](../images/chat-message-storage/tiers.png)

*Keep recent messages fast and move old ones to cheaper storage*

| Tier | Data | Store |
|---|---|---|
| Hot | Latest pages of active chats | Redis or the database cache |
| Warm | Messages from recent years | Main message store |
| Cold | Very old messages | Compressed files in object storage |

Cold messages can still be loaded when a user scrolls far back. They just take a little longer. Some apps instead keep history only on the phone and in the user's own backup. WhatsApp stores messages on the server only until they are delivered and history lives on devices and in user backups.

---

## 9. Edits and Deletes and Retention

Messages are mostly append only but not entirely.

- **Edits:** update the body and keep an edited flag and time.
- **Delete for everyone:** replace the body with a tombstone marker so order and replies stay intact.
- **Delete for me:** store a per user hidden marker and keep the message for others.
- **Disappearing messages:** set a time to live on each message so the store removes it.
- **Legal retention:** some business chats must be kept for years.

Wide column stores support a time to live per row which makes disappearing messages simple. Tombstones need care because too many of them slow reads until compaction removes them.

---

## 10. Search and Encryption

Full text search does not fit the message store.

- **Separate search index:** stream messages into Elasticsearch or OpenSearch and index them per user.
- **Search only what the user can see:** filter by conversations the user belongs to.
- **End to end encryption:** the server stores only ciphertext so server side search is impossible.
- **On device search:** encrypted apps such as WhatsApp and Signal search messages on the phone.

The **Elasticsearch and Search Systems** topic explains inverted indexes. Encryption changes storage design a lot because the server cannot read or index content.

---

## 11. A Worked Example

Here is the Muzaffarnagar chat app after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 2.5 crore messages a day and about 90 crore stored in total.
> - **Before:** one MySQL table. Old busy groups took several seconds to open and a schema change locked writes for 20 minutes.
> - **Store:** ScyllaDB with partition key chat id plus month and sort key message id.
> - **Ids:** 64 bit Snowflake style ids plus a client id for deduplication.
> - **Inbox:** a per user conversation table updated on each message.
> - **Cache:** last 50 messages of active chats in Redis.
> - **Media:** object storage with a CDN and hash based deduplication. Viral forwards are stored once.
> - **Cold tier:** messages older than two years compressed into object storage.
> - **Result:** chat open time about 50 ms and no write pauses during schema changes.

| Measure | One SQL Table | Partitioned Chat Store |
|---|---|---|
| Open an old busy group | Several seconds | About 50 ms |
| Write pause for a schema change | About 20 minutes | None |
| Storage for viral media | One copy per forward | One copy per file |
| Scaling | Bigger machine | Add nodes |

---

## 12. Real World Examples

Big chat platforms have shared their designs.

| Example | Storage |
|---|---|
| Discord | Moved messages from MongoDB to Cassandra and later ScyllaDB with channel and time bucket partitions |
| Facebook Messenger | Used HBase for message storage for many years |
| Slack | Built on sharded MySQL with Vitess |
| WhatsApp | Stores messages on servers until delivery and keeps history on devices |
| Telegram | Cloud based history synced across devices |

---

## 13. Common Mistakes

These mistakes make chat storage slow or fragile.

- **One giant table with global indexes:** reads and schema changes slow down.
- **Random ids:** messages cannot be ordered or paged.
- **No time buckets:** old busy groups create enormous partitions.
- **Media inside rows:** the database fills with large blobs.
- **Copying group messages per member:** storage explodes.
- **Hard deleting messages:** replies lose their parent and order gaps appear.
- **Searching the message store directly:** slow scans instead of an index.

---

## 14. Questions Interviewers Ask

Chat storage is central in messaging system design.

- **What is the main access pattern?** Append to a conversation and read recent ranges.
- **How do you choose the partition key?** Conversation id plus a time bucket.
- **Why time ordered ids?** They order messages and make paging simple.
- **Which database fits?** Often a wide column store such as Cassandra or ScyllaDB.
- **How do you show the inbox quickly?** Keep a small inbox table for each user and refresh it as messages arrive.
- **How do you store group messages?** Once per conversation with small per user state.
- **Where do photos go?** Object storage with a reference in the message.
- **How do you support search?** A separate index or on device search when encrypted.

> **Golden Rule**
> 
> Store each conversation together in time order and split long ones into buckets. Keep media and search outside the message store and cache the pages people read most.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Pattern | Append and read recent ranges |
| Partition key | Conversation plus time bucket |
| Sort key | Time ordered message id |
| Ids | Snowflake or ULID |
| Retries | Client id for deduplication |
| Database | Wide column store often |
| Inbox | Per user conversation table |
| Groups | Store once per conversation |
| Media | Object storage and CDN |
| Tiers | Hot cache and warm store and cold files |
| Deletes | Tombstones and time to live |
| Search | Separate index or on device |
