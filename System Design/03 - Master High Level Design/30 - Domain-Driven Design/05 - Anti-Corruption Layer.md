# Anti-Corruption Layer

*Master High Level Design › Domain-Driven Design*

Source: https://algorithmxlr8.io/hld/anti-corruption-layer

A co-operative bank in Nanded runs its accounts on a core banking system built in 1998. It speaks fixed width text records. An account type is one letter. A status is a two digit code. Money is a 10 digit number in paise and dates look like 26304 which means day 304 of 2026.

The bank built a new loan app and a mobile app. Developers called the old system directly and those old codes slowly spread through the new code. A new engineer would see an if condition checking STAT equals 03 and have no idea it meant dormant. One team read it as closed. For months the loan app approved about 14 loans a month for dormant accounts that should have gone through a review.

By the second year 4,000 lines across the new apps knew about the old codes. Then the bank's board decided to replace the core system. The estimate to change the apps alone was 14 months. The new apps had caught the disease of the old one.

The team built one small translation layer called an **anti-corruption layer** or ACL. It alone knows about old codes and fixed width records. Everything else now speaks clean terms such as a Dormant Savings Account with an amount in rupees. The old model can no longer leak into the new one.

![The loan service with a clean domain model talks in terms of Savings Account and Money to an ACL made of a facade and translator and adapter which talks to core banking built in 1998 using fixed width records and old codes](../images/anti-corruption-layer/overview.png)

*The ACL stands between a clean model and an old one*

This topic explains the **anti-corruption layer**. You will learn when you need one and what parts it has. You will also learn how to translate codes and money and errors and how to deal with a slow or sleeping old system. Finally you will see how an ACL makes a system migration much safer.

---

## 1. What Is an ACL?

An anti-corruption layer is a translation boundary between your model and a model you do not control. All communication with the other system passes through it. It converts their concepts into yours and yours into theirs so that neither side changes.

Eric Evans named the pattern in his DDD book. The word corruption here does not mean bad data in a database. It means the slow pollution of your clean design by the concepts and names and quirks of another system. The layer exists to protect your model and your language.

> 💡 **Think of an Interpreter at a Trade Meeting**
> 
> A Tamil speaking exporter meets a buyer from Japan. A good interpreter does not swap words one by one. The interpreter knows that a polite phrase in one language may mean no in the other. Meaning is carried across and not only sounds.
> 
> The exporter does not need to learn Japanese customs and the buyer does not need to learn Tamil. Each one speaks naturally and the interpreter handles the gap.
> 
> **An ACL is that interpreter. Each system keeps its own language and the layer carries the meaning across.**

---

## 2. When You Need One

An ACL has a cost so use it where another model could really hurt yours.

| Situation | Why an ACL Helps |
|---|---|
| Old core systems | Codes and formats would otherwise spread through new code |
| Third party vendors | A vendor model may not suit yours and it can change |
| Several similar vendors | One clean idea covers many couriers or gateways |
| Mergers | Two companies have different models for one concept |
| Moving off a monolith | New services stay clean while the old system still runs |

Skip it if the other system has a clean model that suits you. The **Bounded Contexts** topic calls that choice **conformist**. Building a layer around a simple and stable API only adds work. Ask how bad the outside model is and how long you will depend on it.

---

## 3. The Parts of an ACL

An ACL is usually made of three simple parts. The first two are well known design patterns.

| Part | Job | Nanded Example |
|---|---|---|
| Facade | Offers a simple interface in your language | Account Lookup with a single get account action |
| Translator | Converts data and meaning between models | 03 becomes Dormant |
| Adapter | Handles the protocol and connection to the other system | Sends fixed width records over MQ |

The domain code calls an interface that it owns. Your domain defines what it needs and the ACL implements that need. So the dependency points inward as the **Hexagonal Architecture** topic explains. Nothing in the domain ever imports a type from the old system.

---

## 4. A Call Through the Layer

Follow one balance check from the loan service to the old core and back.

![The loan service asks the ACL for the account of customer 7741 and the ACL sends ACCT-INQ for CIF 0007741 to core banking which replies TYP S STAT 03 BAL 0001250000 DT 26304 and the ACL translates S to Savings and 03 to Dormant and paise to rupees and the date to 31 Oct 2026 and returns a Dormant Savings Account with 12,500 rupees](../images/anti-corruption-layer/translate.png)

*The ACL turns old records into clean domain objects*

1. The domain asks for an account using its own customer id.
2. The ACL finds the matching old customer number.
3. The adapter builds the old request and sends it.
4. The translator decodes the reply into a domain object.
5. The domain receives a clean result and never sees the record.

---

## 5. What Translation Really Involves

Translation is more than renaming fields. Most of the value and most of the bugs live here.

| Kind | Old Side | Clean Side |
|---|---|---|
| Codes | STAT 03 | Dormant |
| Money | 0001250000 in paise | ₹12,500 as a Money value |
| Dates | 26304 in Julian form | 31 October 2026 |
| Identity | CIF 0007741 | Customer id c-7741 through a mapping table |
| Missing values | Spaces or 99999 | No value at all |
| Errors | RC=48 | Account Not Found |
| Workflow | A single large update | Separate open and activate actions |

### 5.1 Mismatches in Meaning

The hard cases are not format changes. Sometimes concepts do not line up at all.

- **One to many:** one old customer record may hold a person and a shop. The clean model needs two things.
- **Many to one:** three old account types may all be a Savings Account for you.
- **Different life cycles:** the old system may have no draft state.
- **Unknown values:** a code you have never seen must never be guessed. Fail loudly and log it.

Write these rules down with the people who know the old system and turn every rule into a test. Often only a few senior staff remember why code 07 exists so capture that knowledge while they are still around.

---

## 6. Both Directions and Events

An ACL does not only read. It also handles commands and changes that start in the old system.

| Direction | How It Works | Example |
|---|---|---|
| Queries | Translate requests and replies | Check an account |
| Commands | Turn a clean action into old steps | Open Loan Account becomes three old transactions |
| Old events | Watch the old system and publish clean events | A status change becomes Account Went Dormant |

Old systems rarely publish events. A common trick is to read their change log with CDC or to scan a nightly file. The ACL turns those low level rows into proper domain events. The **Domain Events** topic explains how such events should look.

---

## 7. Where It Runs

An ACL is a role and it can take several forms.

| Form | Good For | Trade Off |
|---|---|---|
| A module inside one service | One consumer | Simple but the logic is repeated if others need it |
| A separate service | Many consumers | One clean API but one more thing to run |
| A shared gateway | Simple field mapping | Business meaning should not live in a gateway |
| A sidecar | Protocol conversion only | Not suited to rich domain translation |

Start with a module if only one service needs it. Move it into a service when a second consumer appears. Keep the ownership clear. The team that consumes the old system usually owns the layer because it protects their model.

### 7.1 Living With a Slow Old System

An ACL also shields you from the behaviour of the old system and not only its format.

- **Timeouts and circuit breakers:** stop a slow core from dragging down new apps.
- **Read cache:** keep recent answers so that most reads avoid the old system.
- **Rate limits:** old systems often have fixed capacity. Protect them from new traffic.
- **Batch windows:** many cores stop for hours at night. Queue commands and show the last known balance with its time.
- **Idempotency:** old systems may not handle repeats so track requests in the layer.

---

## 8. An ACL During Migration

The biggest payoff comes when you replace the old system. The rest of your code never knew what was behind the layer.

![The loan service and mobile banking both call the ACL which talks to the old core banking today and after migration talks to the new core banking](../images/anti-corruption-layer/migration.png)

*Only the ACL changes when the system behind it changes*

1. Route all access to the old system through the ACL.
2. Add the new system behind the same facade.
3. Move one product or one branch at a time.
4. Send some reads to both and compare the answers.
5. Retire the old adapter once nothing uses it.

This pairs naturally with the **Strangler Fig Pattern**. The strangler routes traffic piece by piece and the ACL hides the differences. When the old system is gone the layer may shrink to almost nothing or be removed. That is a good sign.

---

## 9. Testing the Layer

The layer holds subtle rules so it deserves strong tests.

- **Unit tests for every mapping:** every code and date and amount gets a test.
- **Golden records:** real sample records with personal data masked and their expected results.
- **Contract tests:** confirm the old system still behaves as assumed.
- **Unknown value tests:** a new code must fail clearly.
- **Parallel runs:** during migration compare old and new answers on real traffic.

---

## 10. A Worked Example

Here is the Nanded bank before and after.

> 💡 **Dry Run**
> 
> - **Before:** 3 new apps with about 4,000 lines that use old codes and formats.
> - **Wrong approvals:** about 14 loans a month on dormant accounts.
> - **Layer built:** one service with about 120 translation rules took two engineers 8 weeks.
> - **Cleanup:** the 4,000 lines were replaced over one quarter and no app now mentions STAT or CIF.
> - **Cost per call:** translation adds about 6 ms to a core call of about 180 ms.
> - **Cache:** 70 percent of balance reads come from a 30 second cache so the core sees far fewer calls.
> - **Night batch:** the core is down from 11 PM to 1 AM. Payment commands queue and apps show the last known balance with its time.
> - **Accuracy:** one tested rule now maps 03 to Dormant and wrong approvals fall to zero.
> - **Migration:** moving to a new core now means changing only the ACL. The estimate falls from 14 months to about 3 months.

| Measure | Direct Calls | With an ACL |
|---|---|---|
| Lines that know old codes | About 4,000 | Inside one service only |
| Wrong approvals per month | About 14 | Zero |
| Added latency | None | About 6 ms |
| Core replacement effort | About 14 months in the apps | About 3 months in the ACL |
| Upfront cost | None | About 8 weeks for two engineers |

---

## 11. Where You See It

The pattern appears in many industries even under other names.

| Area | How It Appears |
|---|---|
| E-commerce | One Shipment Status covers the different codes of many couriers |
| Payments | A single internal interface hides several gateways |
| Travel | Booking sites translate between airline and hotel systems |
| Healthcare | Hospitals convert HL7 messages into modern models |
| Cloud migration | AWS and Microsoft both document the pattern in their architecture guidance |

---

## 12. Comparing With Related Patterns

Several patterns look similar. The difference is their purpose.

| Pattern | Purpose | Difference From an ACL |
|---|---|---|
| Adapter | Makes one interface fit another | A part of an ACL and has no domain meaning |
| Facade | Simplifies a complex interface | A part of an ACL and does no model translation |
| API gateway | One entry point for clients | Focuses on routing and not on model protection |
| Ambassador | Handles network concerns for an app | Works on connections and not on meaning |
| Conformist | Accept the other model as it is | The opposite choice |

---

## 13. Common Mistakes

These mistakes turn a helpful layer into a new problem.

- **Leaky types:** an old field name passes through so the corruption continues.
- **Pass through mapping:** names change but the old concepts stay.
- **Business rules in the layer:** it should translate and not decide.
- **Treating unknown codes as a default:** new values silently become wrong.
- **One giant shared ACL:** many teams change it and it becomes a new monolith.
- **No owner:** nobody updates the rules when the vendor changes.
- **Building one for every small API:** clean and stable systems do not need it.

---

## 14. Questions Interviewers Ask

This pattern comes up in migration and integration questions. These answers cover the usual follow ups.

- **What is an ACL?** A translation boundary that keeps another system's model out of yours.
- **When do you need one?** With old systems and messy vendors and during migrations.
- **What are its parts?** A facade and a translator and an adapter.
- **How is it different from an API gateway?** A gateway routes traffic while an ACL translates meaning.
- **What does it do with unknown values?** It fails clearly and logs them and never guesses.
- **Who should own it?** Usually the team whose model it protects.
- **How does it help a migration?** Only the ACL changes when the system behind it is replaced.
- **What are the costs?** Extra code and a small latency and rules that need upkeep.

> **Golden Rule**
> 
> Never let an old system's words enter your code. Put one translator at the border and you can replace what lies behind it without touching the rest of your code.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | A translation boundary that protects your model |
| Named by | Eric Evans in DDD |
| Use for | Old systems and vendors and migrations |
| Parts | Facade and translator and adapter |
| Translates | Codes and money and dates and errors |
| Unknown codes | Fail loudly and never guess |
| Directions | Queries and commands and events |
| Forms | Module or service |
| Old system limits | Cache and timeouts and queues |
| Migration | Only the layer changes |
| Opposite choice | Conformist |
| Owner | The team whose model it protects |
