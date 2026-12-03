# DynamoDB

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-dynamodb

Aadhya was a backend and DevOps engineer at a fantasy cricket startup in Mumbai. Every user picked a team of eleven players, and after every ball the app recalculated points for every team in that match. The team had moved this data from MySQL to Amazon DynamoDB the season before, because MySQL could not keep up with the write load. The new table used `match_id` as the partition key and `user_id` as the sort key. It looked tidy, and in testing with 5,000 users it was fast.

Then came the IPL final. 12 lakh users joined contests for one match. Every point update went to the same partition key value, so every write landed on the same physical partition. The app started seeing `ProvisionedThroughputExceededException` errors at about 1,000 writes a second, even though the table had 20,000 write capacity units provisioned. Points on the leaderboard ran 9 minutes behind the live match, and support received 2,600 angry messages before the second innings ended.

Nothing was wrong with DynamoDB. The key design was wrong. This lesson explains how DynamoDB really stores data, so you can avoid Aadhya's mistake.

![Map of this topic. A black header node named DynamoDB points to six parts. Keys and partitions, where every item lives, in yellow. Capacity modes, on demand or provisioned, in yellow. Hands on CLI, put, query and update. Indexes and streams, new access patterns. Aadhya's IPL final, a hot partition fixed. Interview questions, what they really ask, in grey.](../images/aws-dynamodb/1796033638852-671693905.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DynamoDB Actually Is

> 💡 **In one line**
> 
> Amazon DynamoDB is a fully managed, serverless key value and document database that spreads your data across partitions by key and gives single digit millisecond reads and writes at almost any scale, as long as you design the keys around how you read the data.

There are no servers to pick, no patching and no storage to size. You create a **table**, write **items** (rows, up to 400 KB each) and each item has **attributes** (fields). Apart from the key, items in the same table can have completely different attributes.

- **Partition key:** a required attribute. DynamoDB hashes it to decide which partition stores the item.
- **Sort key:** optional. Items with the same partition key are stored together, sorted by this key, which makes range queries cheap.
- **Primary key:** the partition key alone, or the partition key plus sort key. It must be unique for every item.

The big mindset change from SQL: in DynamoDB you design the table from your **access patterns** first. There are no joins, and queries are only efficient when they use a key.

---

## 2. How Partitions Work

DynamoDB stores data in partitions, each backed by SSD storage and replicated across three Availability Zones in the Region. When you write an item, DynamoDB hashes the partition key and the hash decides the partition.

![How DynamoDB places an item. A new item with partition key USER#u1042 goes through a hash of the partition key, in yellow, which decides the partition. Partition 1 holds USER#u0007 and USER#u3310. Partition 2, in yellow, is where USER#u1042 lands. Partition 3 holds USER#u8890 and USER#u5521. Partition 2 then shows the per partition limit in black: about 3,000 reads and 1,000 writes a second.](../images/aws-dynamodb/1796033640133-605511892.png)

*The partition key hash picks the partition. A good key spreads load evenly.*

Each partition can serve roughly 3,000 read capacity units and 1,000 write capacity units a second and holds about 10 GB. DynamoDB adds partitions as a table grows, and adaptive capacity shifts throughput toward busy partitions. But a single partition key value can never go past the per partition limit. That is exactly what hit Aadhya: one `match_id`, one partition, about 1,000 writes a second, no matter how much capacity the table had.

> **Note**
> 
> A good partition key has many distinct values that are used evenly, like a user ID or order ID. A bad one has few values or one very popular value, like a date, a status or a single match.

---

## 3. Capacity Modes and Units

DynamoDB measures work in capacity units.

- **One read capacity unit (RCU):** one strongly consistent read a second of an item up to 4 KB, or two eventually consistent reads.
- **One write capacity unit (WCU):** one write a second of an item up to 1 KB. A 3.5 KB item costs 4 WCUs per write.
- **Transactions:** TransactWriteItems and TransactGetItems cost twice the normal units.

|  | On demand | Provisioned |
|---|---|---|
| How you pay | Per read and write request | Per hour for the RCUs and WCUs you set |
| Scaling | Automatic, no planning | You set numbers, auto scaling adjusts them |
| Best for | New, spiky or unknown traffic | Steady, predictable traffic |
| Throttling risk | Low, except hot keys or sudden huge jumps | When traffic passes the set capacity |
| CLI flag | --billing-mode PAY_PER_REQUEST | --billing-mode PROVISIONED |

AWS now recommends on demand for most new workloads. Neither mode fixes a hot partition key, because the per partition limit applies to both.

---

## 4. Hands On With the AWS CLI

Here is the table Aadhya rebuilt. The partition key is the user, and the sort key is the match, so every user's writes go to a different place.

```bash
aws dynamodb create-table \
  --table-name team-points \
  --attribute-definitions AttributeName=pk,AttributeType=S AttributeName=sk,AttributeType=S \
  --key-schema AttributeName=pk,KeyType=HASH AttributeName=sk,KeyType=RANGE \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

*HASH is the partition key and RANGE is the sort key. Only key attributes go in attribute-definitions.*

#### Write and read items

```bash
aws dynamodb put-item --table-name team-points \
  --item '{"pk":{"S":"USER#u1042"},"sk":{"S":"MATCH#ipl-final"},"points":{"N":"86"},"captain":{"S":"Gill"}}'

aws dynamodb query --table-name team-points \
  --key-condition-expression "pk = :u AND begins_with(sk, :m)" \
  --expression-attribute-values '{":u":{"S":"USER#u1042"},":m":{"S":"MATCH#"}}'
```

*Every value carries its type: S for string, N for number. A query must give the exact partition key.*

Run against a real table, the query prints JSON like this; your items will differ.

```plaintext
{
    "Items": [
        {
            "pk": { "S": "USER#u1042" },
            "sk": { "S": "MATCH#ipl-final" },
            "points": { "N": "86" },
            "captain": { "S": "Gill" }
        }
    ],
    "Count": 1,
    "ScannedCount": 1,
    "ConsumedCapacity": null
}
```

#### Update safely

```bash
aws dynamodb update-item --table-name team-points \
  --key '{"pk":{"S":"USER#u1042"},"sk":{"S":"MATCH#ipl-final"}}' \
  --update-expression "ADD points :p" \
  --condition-expression "attribute_exists(pk)" \
  --expression-attribute-values '{":p":{"N":"4"}}' \
  --return-values UPDATED_NEW
```

*ADD changes the number on the server, so two updates at the same moment never overwrite each other. The condition stops it creating a new item by mistake.*

```plaintext
{
    "Attributes": {
        "points": { "N": "90" }
    }
}
```

**Query** reads only the items under one partition key. **Scan** reads the whole table and filters afterwards, so you pay for every item it reads. On a 50 GB table a scan can cost thousands of times more than a query, so keep scans for rare admin jobs.

---

## 5. The Same Table in Terraform

```hcl
resource "aws_dynamodb_table" "team_points" {
  name         = "team-points"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"
  range_key    = "sk"

  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  attribute {
    name = "phone"
    type = "S"
  }

  global_secondary_index {
    name            = "phone-index"
    projection_type = "KEYS_ONLY"

    key_schema {
      attribute_name = "phone"
      key_type       = "HASH"
    }
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  deletion_protection_enabled = true
}
```

*One block declares the keys, an index, TTL, backups, a stream and deletion protection.*

- **attribute blocks:** only for attributes used in the table key or an index, never for every field.
- **global_secondary_index:** lets the login service look up a user by phone number. Recent AWS provider versions set index keys with a `key_schema` block.
- **ttl:** DynamoDB deletes items after the Unix time in `expires_at`, usually within a few days, at no write cost.
- **point_in_time_recovery:** lets you restore the table to any second in the recovery window, up to 35 days.

---

## 6. Indexes, Streams and Global Tables

Sometimes you need to read data by something other than the primary key. That is what secondary indexes are for.

| Feature | What it does | Things to know |
|---|---|---|
| Global secondary index (GSI) | A new partition key and sort key over the same data | Add any time, eventually consistent, up to 20 per table by default |
| Local secondary index (LSI) | Same partition key, different sort key | Only at table creation, up to 5 per table |
| DynamoDB Streams | An ordered log of item changes | Kept for 24 hours, often read by Lambda |
| Global tables | Active active copies in several Regions | Replication usually within a second |
| DAX | In memory cache in front of the table | Microsecond reads for read heavy apps |

![Streams flow in two rows. Top row: the app writes an item using PutItem or UpdateItem. The table, in yellow, stores the change. DynamoDB Streams keeps the change for 24 hours. Bottom row: a Lambda function, in yellow, reads the stream in batches. It runs side effects in black: notify users, write an audit trail or update a search index.](../images/aws-dynamodb/1796033641020-38444545.png)

*Streams let other systems react to changes without the app calling them directly.*

Aadhya used a stream to send a push notification whenever a user's team crossed 100 points. The scoring service only writes the item. A Lambda function handles notifications, so a slow notification service never delays scoring.

---

## 7. DynamoDB Compared With Relational Databases

|  | RDS or Aurora | DynamoDB |
|---|---|---|
| Data model | Tables with fixed schema, joins | Items with flexible attributes, no joins |
| Design starts from | Entities and relationships | Access patterns |
| Scaling | Bigger instances, read replicas | Automatic partitions |
| Servers to manage | Instances, versions, maintenance windows | None |
| Ad hoc queries | Easy with SQL | Hard, needs a key or an index |
| Typical latency | Milliseconds, varies with load | Single digit milliseconds at scale |

> 💡 **A simple rule**
> 
> If you know your access patterns and need huge scale with steady latency, DynamoDB fits. If you need flexible reporting, joins and many unknown queries, stay relational.

---

## 8. Mistakes and Myths

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Low cardinality partition key | One partition takes all the load and throttles | Use a key with many evenly used values, or add a shard suffix |
| Using Scan for normal reads | Slow and expensive as the table grows | Design keys or a GSI so every read is a Query |
| Read then write in app code | Two updates race and one is lost | Use ADD, SET with conditions, or transactions |
| Designing tables like SQL | Many tables, many calls, no joins to save you | List access patterns first, then design keys |
| Forgetting point in time recovery | One bad script wipes data with no way back | Turn on PITR for every production table |

#### Common myths

**✅ Pros**

- Reality: DynamoDB scales only as well as your partition key spreads the load.
- Reality: strongly consistent reads and ACID transactions are available when you need them.
- Reality: careful key design is required; it is schemaless, not designless.
- Reality: TTL deletes and on demand mode can keep small tables very cheap.

**❌ Cons**

- Myth: DynamoDB scales forever no matter how you design it.
- Myth: DynamoDB is only eventually consistent and has no transactions.
- Myth: no schema means no design work.
- Myth: DynamoDB is always expensive at small scale.

---

## 9. Aadhya's Fix, Step by Step

1. **List access patterns:** update one user's points, show one user's teams, find a user by phone.
2. **Change the key:** partition key `USER#id`, sort key `MATCH#id`, so 12 lakh users spread across many partitions.
3. **Switch to on demand:** no more guessing capacity before big matches.
4. **Use atomic updates:** `ADD points :p` with a condition, so no update is lost.
5. **Move the leaderboard out:** ranking for one match is a read heavy, sorted view, so it moved to an in memory cache built from the stream.
6. **Load test:** replay last season's final at 2x speed before the new season.

In the next season's final, the table took a peak of 31,000 writes a second with zero throttled requests, and p99 write latency stayed at 7 ms. The leaderboard was never more than 2 seconds behind the live match.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you choose a partition key? | High cardinality, even access, based on access patterns |
| What is a hot partition? | One key value exceeding about 1,000 WCU or 3,000 RCU a second |
| Query vs Scan? | Query uses the key and reads only matching items; Scan reads everything |
| GSI vs LSI? | GSI any time with new keys; LSI same partition key, only at creation |
| On demand vs provisioned? | Spiky or unknown traffic versus steady and predictable |

#### A weak answer and a strong one

> DynamoDB is a NoSQL database from AWS that is very fast and scales automatically.

> DynamoDB hashes the partition key to place each item, and each partition handles about 1,000 writes and 3,000 reads a second. So I design keys from access patterns and make sure no single key gets most of the traffic. In a fantasy sports app we had match ID as the key and throttled during a final; switching to user ID plus match ID as the sort key took us to 31,000 writes a second with no throttling.

---

## 11. Try This Today

You can practise with no AWS account using DynamoDB Local, a free downloadable version for development.

- **Start it:** `docker run -d -p 8000:8000 amazon/dynamodb-local`
- **Point the CLI at it:** add `--endpoint-url http://localhost:8000` to every command. Any dummy access keys work.
- **Build:** create the `team-points` table from this lesson, then put five items for two users.
- **Compare:** run a `query` for one user and a `scan` of the whole table, and compare `Count` and `ScannedCount`.
- **Race it:** run the `ADD points` update twice and confirm both additions are kept.

---

## 12. Key Takeaways

- DynamoDB is a serverless key value and document database with single digit millisecond latency.
- The partition key hash decides the partition, and each partition has its own throughput limit.
- Design tables from access patterns, and pick partition keys with many evenly used values.
- Use Query, not Scan, and atomic updates instead of read then write.
- GSIs, Streams, TTL, PITR and global tables cover most production needs.
- Next up is **ElastiCache**, which adds an in memory Redis compatible cache for sub millisecond reads like live leaderboards.
