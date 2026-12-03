# Schema Registry and Schema Evolution

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/schema-registry-and-evolution

A bus ticket app in Satara sells about 40,000 seats a day across Maharashtra and Karnataka. Every booking becomes an event on a Kafka topic. The refund service and the invoice service and the analytics pipeline all read those events.

One Friday a developer on the booking team cleaned up the event. The field `fare` held rupees as a decimal. They renamed it to `fare_paise` and made it a whole number. The change looked tidy and passed their own tests. Within minutes the refund service started failing on every new event because the field it needed had vanished. The invoice service wrote zero fares into GST invoices. For three hours about 9,000 refunds failed and the analytics team later spent two days cleaning bad rows.

Nobody had done anything strange. One team changed a message format that other teams depended on and nothing stopped it. The fix was a **schema registry**. Every event format is now stored centrally with version numbers. Any new version is checked against the old ones before it can be used. A breaking change now fails in the pull request instead of in production.

![The booking service registers schema version 2 with the schema registry which checks compatibility and returns schema id 12 then the producer sends id 12 plus binary data to the Kafka bookings topic and the refund service reads the message and fetches schema 12 from the registry once and caches it](../images/schema-registry-and-evolution/overview.png)

*Producers register schemas and consumers look them up by id*

This topic explains **schema registries** and **schema evolution**. You will learn why message formats break systems and what a registry stores. You will also learn the compatibility modes and which changes are safe. Finally you will see how to roll out changes in the right order and how to handle a change that truly must break old readers.

---

## 1. Why Message Formats Break Systems

In a request and response API the caller and the server often deploy together or agree through versioned URLs. Events are different. One producer may have ten consumers owned by different teams. Old events also sit in the topic for days and get replayed months later.

| Change | What Breaks |
|---|---|
| Rename a field | Consumers looking for the old name find nothing |
| Change a type such as decimal to integer | Parsing fails or values become wrong |
| Remove a required field | Old consumers crash on new events |
| Add a required field | New consumers crash on old events still in the topic |
| Change the meaning of a field | Nothing crashes but numbers become silently wrong |

The last row is the worst because no tool can catch it. The others can all be caught automatically if the format is written down as a schema and checked on every change.

> 💡 **Think of a Railway Reservation Form**
> 
> The railway reservation form has fixed boxes for name and age and berth preference. Clerks across the country know where to look. If one station printed forms with age and name swapped then clerks everywhere would enter wrong data.
> 
> So the railway keeps a master copy of the form with a version number. A new box can be added at the bottom and old clerks simply ignore it. Moving or renaming a box needs approval and careful rollout.
> 
> **A schema registry is that master copy of every form. It allows harmless additions and blocks changes that would confuse the clerks reading old or new forms.**

---

## 2. What a Schema Registry Does

A schema registry is a small service that stores schemas and their versions. Producers and consumers talk to it through client libraries.

1. The producer serializes an event and asks the registry for the id of its schema. If the schema is new the registry checks compatibility and stores it.
2. The registry returns a short numeric id such as 12.
3. The producer writes the id and the binary data into the message.
4. The consumer reads the id from the message and fetches that schema from the registry.
5. Both sides cache schemas so the registry is called only once per schema.

In the Confluent wire format every message starts with one magic byte and then four bytes of schema id. The encoded data follows. Five bytes of overhead let any consumer decode any message even years later.

### 2.1 Subjects and Versions

Schemas are grouped into **subjects**. A subject is a named history of versions. By default the subject is the topic name plus a suffix such as `bookings-value` for message values. Each new version under a subject is checked against earlier versions in that subject.

| Naming Strategy | Subject Is | Good For |
|---|---|---|
| Topic name | One subject for each topic | One event type per topic |
| Record name | One subject for each event type | Same event type in many topics |
| Topic and record name | A subject for every type in every topic | Several event types in one topic |

---

## 3. Serialization Formats

A registry works with formats that have a formal schema.

| Format | Strengths | Weaknesses |
|---|---|---|
| Avro | Compact binary and strong evolution rules | Needs the writer schema to decode |
| Protobuf | Field numbers make evolution simple and it is popular with gRPC | Rules differ slightly from Avro |
| JSON Schema | Human readable and easy to adopt | Larger messages and weaker evolution checks |

Avro binary does not store field names. The reader needs the exact schema the writer used and that is why Avro and a registry go together. Protobuf stores field numbers so it can be decoded partly without a schema. JSON stores field names in every message which wastes space but helps debugging.

---

## 4. Compatibility Modes

Each subject has a compatibility mode. The registry rejects any new version that breaks the mode.

| Mode | Meaning | Upgrade First |
|---|---|---|
| Backward | Readers on the new schema can read data written with the previous one | Consumers |
| Backward transitive | New readers can read data from every earlier version | Consumers |
| Forward | Readers on the previous schema can read data written with the new one | Producers |
| Forward transitive | Every older reader can read the newest data | Producers |
| Full | Both backward and forward with the previous version | Either |
| Full transitive | Both directions with every earlier version | Either |
| None | No checks at all | Avoid in production |

Confluent Schema Registry uses backward mode unless told otherwise. Topics that keep data for a long time or get replayed should use a **transitive** mode. A consumer replaying a year of data meets every old version so it must be able to read all of them. The **Message Retention** topic explains why old data stays around.

---

## 5. Safe and Unsafe Changes

Most real changes are additions. The registry decides whether each one is allowed under the chosen mode.

![Schema version 1 with id route and fare evolves into version 2 by adding coupon with a default value then renaming fare to fare_paise is rejected because it breaks old readers while dropping the optional field coupon is accepted as version 3](../images/schema-registry-and-evolution/evolution.png)

*Additions with default values pass and renames are rejected*

| Change in Avro | Backward | Forward | Full |
|---|---|---|---|
| Add a field that has a default value | Yes | Yes | Yes |
| Add a field with no default value | No | Yes | No |
| Drop a field that had a default value | Yes | Yes | Yes |
| Drop a field with no default value | Yes | No | No |
| Rename a field | No | No | No |
| Widen int to long | Yes | No | No |
| Change string to int | No | No | No |

The pattern is simple. Give every field a default value and only add or drop optional fields. A rename is really a drop plus an add so it breaks both directions. Avro aliases can help a reader map an old name but the safest path is to add the new field and keep the old one for some weeks.

### 5.1 Protobuf Rules

- **Never change a field number:** the number is the real identity of the field.
- **Never reuse a number:** mark removed numbers and names as reserved.
- **Add fields freely:** old readers skip numbers they do not know.
- **Avoid required:** proto3 dropped it because it makes removal impossible.
- **Renaming is safe on the wire:** names are not sent but generated code and JSON output still change.

---

## 6. Rolling Out Changes in Order

Compatibility tells you which side must move first.

![In backward mode upgrade consumers first and then producers so new readers handle old and new data while in forward mode upgrade producers first and then consumers because old readers skip unknown fields](../images/schema-registry-and-evolution/rollout.png)

*The compatibility mode decides who upgrades first*

- **Backward:** deploy every consumer with the new schema first. They can read old data. Then let producers write the new version.
- **Forward:** producers can start writing the new version first. Old consumers ignore what they do not know. Consumers upgrade later.
- **Full:** any order works which is why many teams pick full for shared topics.

Most teams also turn off automatic registration in production. Schemas are registered by the CI pipeline after review so a stray local build cannot create a new version on a live topic.

---

## 7. The Registry in the Development Pipeline

The biggest value comes from checking early.

- **Schemas in Git:** schema files live next to the producer code.
- **Compatibility check in CI:** every pull request asks the registry whether the new schema is compatible. A failure blocks the merge.
- **Generated classes:** code is generated from schemas so producers cannot drift from them.
- **Owners for each subject:** consumers are listed so the producing team knows who to tell.
- **Documentation:** each field has a description because meaning changes cannot be caught by tools.

This turns the Satara Friday incident into a red build on Wednesday.

### 7.1 Running the Registry Reliably

The registry sits on the path of every new producer and consumer so it must stay up.

- Run at least three instances behind a load balancer.
- Confluent stores schemas in a compacted Kafka topic so the registry itself is stateless.
- Clients cache schemas by id so running services survive a short registry outage.
- A brand new consumer cannot start without the registry so monitor it like a database.

---

## 8. When a Change Must Break

Sometimes the old format is simply wrong. A breaking change can still be made safely with more steps.

1. Create a new topic such as bookings v2 with the new schema.
2. Have the producer write to both topics for a few weeks.
3. Move consumers one by one to the new topic.
4. Stop writing to the old topic once every consumer has moved.
5. Delete the old topic after its retention ends.

Another option is **upcasting**. Consumers convert old events into the new shape as they read them. This keeps one topic but puts conversion code in every consumer. The **Message Envelope** pattern in the **Command Message and Message Envelope** topic shows how a version field in a header can help readers choose the right conversion.

---

## 9. A Worked Example

Here is the Satara bus ticket app after adopting a registry.

> 💡 **Dry Run**
> 
> - **Volume:** about 40,000 booking events a day plus cancellations and refunds.
> - **Format:** moved from JSON to Avro. An average event shrank from about 900 bytes to about 320 bytes.
> - **Storage:** topic size fell by about 64 percent for the same retention.
> - **Mode:** full transitive on the bookings subject because analytics replays a full year.
> - **CI:** every pull request runs a compatibility check against the registry.
> - **Blocked changes:** 7 breaking changes were caught in the first six months including another rename.
> - **Fare fix:** the team added `fare_paise` as a new field with a default value. Producers filled both fields for two months and consumers moved one at a time. The old field was then dropped.
> - **Overhead:** 5 bytes per message and one registry call per schema per service.
> - **Result:** no format related incident since the change.

| Measure | Before | After |
|---|---|---|
| Average event size | About 900 bytes | About 320 bytes |
| Breaking changes reaching production | One costly incident | None |
| Breaking changes caught in CI | None | 7 in six months |
| Time to add a field safely | Unclear and risky | One pull request |

---

## 10. Real World Examples

Several registries are widely used.

| Registry | Notes |
|---|---|
| Confluent Schema Registry | The most common choice with Kafka and supports Avro and Protobuf and JSON Schema |
| AWS Glue Schema Registry | Managed registry for MSK and Kinesis |
| Azure Event Hubs Schema Registry | Built into Event Hubs |
| Apicurio Registry | Open source registry from Red Hat |
| Buf Schema Registry | Focused on Protobuf with breaking change detection |
| Apache Pulsar | Has a schema registry built into the broker |

---

## 11. Common Mistakes

These mistakes undo the benefits of a registry.

- **Setting the mode to none:** the registry then stores schemas but protects nothing.
- **Non transitive mode on replayed topics:** a replay meets versions that were never checked together.
- **Fields without default values:** almost every later change becomes breaking.
- **Auto registration in production:** any build can push a new version.
- **Renaming in place:** add a new field instead and retire the old one.
- **Changing meaning silently:** rupees to paise under the same name passes every check.
- **Treating the registry as optional infrastructure:** it needs replicas and monitoring.

---

## 12. Questions Interviewers Ask

Schema evolution comes up in any event driven design.

- **What is a schema registry?** A service that stores versioned schemas and checks new versions for compatibility.
- **Why do Avro messages need it?** Avro binary has no field names so readers need the writer schema.
- **What is backward compatibility?** New readers can read old data so consumers upgrade first.
- **What is forward compatibility?** Old readers can read new data so producers upgrade first.
- **Why use transitive modes?** Replays and long retention expose consumers to every old version.
- **Which changes are safe?** Adding or dropping optional fields that have default values.
- **How do you rename a field?** Add the new field and fill both for a while and then drop the old one.
- **What if the registry is down?** Running clients use cached schemas but new ones cannot start.

> **Golden Rule**
> 
> Treat event formats as public contracts. Write them as schemas and let the registry reject breaking changes in CI long before any consumer sees them.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Registry | Central store of versioned schemas |
| Wire format | Magic byte then 4 byte schema id then data |
| Subject | Named history of versions |
| Avro | Compact and needs the writer schema |
| Protobuf | Field numbers are the identity |
| Backward | New readers read old data and consumers go first |
| Forward | Old readers read new data and producers go first |
| Full | Both directions and any order |
| Transitive | Check against every earlier version |
| Safe change | Optional fields with default values |
| Rename | Add new then drop old later |
| CI | Compatibility check blocks the merge |
| Meaning | Cannot be checked so document it |
