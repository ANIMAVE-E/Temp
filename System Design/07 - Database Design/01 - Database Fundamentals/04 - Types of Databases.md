# Types of Databases

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/types-of-databases

Twenty years ago database meant a relational database. Today there are many families and each one is shaped for a different kind of work. Some answer a lookup by key in under a millisecond. Some store billions of sensor readings. Some walk a social network or find the photo most like yours. Knowing these families lets you put each kind of data where it belongs. It also lets you answer one of the most common design interview questions with confidence.

![Nine database families. Relational for tables and joins. Document for JSON records. Key value for lookup by one key. Wide column for huge write volumes. Graph for nodes and links. Time series for values over time. Search for full text matching. Vector for finding similar items. Analytical for big reports](../images/types-of-databases/overview.png)

*Nine families and the job each one does best.*

This lesson walks through each family with real products and the job each one does best. You will learn the difference between operational and analytical databases. A real story from an auto ride app in Jodhpur shows what happens when one database is asked to do every job. Then you will run a demo that shows the core access pattern of six families in a few lines each.

---

## 1. Understanding the Words

These terms help you compare database families.

- **Data model:** The shape a database uses to store data such as tables or documents or graphs.
- **Access pattern:** How the app reads and writes the data. For example get a user by id or list the last hour of readings.
- **OLTP:** Online Transaction Processing. Many small reads and writes from live users such as placing an order.
- **OLAP:** Online Analytical Processing. Fewer but huge queries that scan lots of rows for reports.
- **Inverted index:** A map from each word to the records that contain it. Search engines are built on it.
- **Embedding:** A list of numbers that captures the meaning of a text or image so similar things get similar numbers.
- **Retention:** How long data is kept before it is deleted or summarised.
- **Polyglot persistence:** Using several database types in one system.

> 💡 **Think of It Like This**
> 
> Think about how a family home stores different things. The steel almirah has labelled shelves for documents and jewellery. A travel suitcase holds whatever you packed for one trip. The key hook by the door holds each key on its own peg.
> 
> The family tree on the wall shows who is related to whom. The electricity meter keeps a reading for every month. The phone finds a contact as soon as you type two letters. The photo gallery groups faces that look alike.
> 
> **The almirah is relational. The suitcase is a document. The key hook is key value. The family tree is a graph. The meter is time series. The phone contacts are search. The face groups are vector search. Nobody keeps keys in the suitcase.**

---

## 2. The Nine Families

Here is each family with the shape of its data and the work it does best.

| Family | How Data Looks | Best At | Popular Products |
|---|---|---|---|
| Relational | Tables of rows linked by keys | Money and orders and anything with rules | PostgreSQL and MySQL and Oracle |
| Document | JSON like records with nesting | Catalogs and profiles with varied fields | MongoDB and Couchbase and Firestore |
| Key value | One value per key | Sessions and carts and caches | Redis and DynamoDB and Memcached |
| Wide column | Rows with flexible columns spread across nodes | Huge write volumes like chat and events | Cassandra and ScyllaDB and HBase |
| Graph | Nodes and the links between them | Friends and fraud rings and routes | Neo4j and Amazon Neptune |
| Time series | Values stamped with a time | Metrics and sensors and GPS trails | TimescaleDB and InfluxDB and Prometheus |
| Search | Inverted index over text | Typo tolerant search and filters | Elasticsearch and OpenSearch and Solr |
| Vector | Embeddings as lists of numbers | Similar items and AI retrieval | pgvector and Pinecone and Milvus |
| Analytical | Columns stored together for fast scans | Dashboards and big reports | ClickHouse and BigQuery and Snowflake |

Two more words describe where a database runs rather than its family. An **in memory** database keeps data in RAM for speed as Redis does. An **embedded** database runs inside your app with no server at all as SQLite does on every Android phone.

---

## 3. Operational and Analytical Databases

Another useful split is by the kind of work. The database that serves live users and the one that serves reports are usually different.

![The app writes small rows all day into the operational OLTP database. It is copied every night into the analytical OLAP warehouse. Reports scan millions of rows there](../images/types-of-databases/oltp-olap.png)

*Live traffic and heavy reports kept apart.*

- **OLTP**: Thousands of small reads and writes every second. Each touches a few rows. Speed per request and correctness matter most. Row oriented relational databases fit well.
- **OLAP**: A few large queries that scan millions of rows such as monthly sales by city. Column oriented storage reads only the needed columns and compresses well.

Running a big monthly report on the live database slows down every user at the same time. Copying data to a warehouse keeps both sides happy.

---

## 4. Choosing by Access Pattern

Pick a database by asking how the data will be read and written. Ask these questions about every dataset in your system.

1. Do several records need to change together with strict rules? Lean relational.
2. Is it read and written as one self contained record with a varied shape? Consider document.
3. Is it always fetched by one key and fine to lose on a restart? Consider key value.
4. Is it a stream of readings with a time stamp? Consider time series.
5. Do users search it by words with typos? Add a search engine.
6. Is the question who is connected to whom through several hops? Consider graph.
7. Is it for reports over months of data? Copy it to an analytical store.

> **Golden Rule**
> 
> Start with one relational database. Add another type only when a clear access pattern needs it and you can name the problem it solves.

---

## 5. A Real Story: The Table That Ate the Disk

Jodhpur draws tourists from across the world to its blue lanes and its fort on the hill. Autos carry most of them around the old city.

A ride app in Jodhpur connected tourists with about 1200 auto drivers. Founder Bhavna Shekhawat started with one PostgreSQL database for everything. Rides and fares and payments and drivers all lived there. So did the GPS position that every auto sent every three seconds.

Each ping became a new row in one table. That came to about seventeen million rows a day. Within four months the table had two billion rows and the disk was almost full. Finding the nearest free auto meant scanning recent pings. The booking page slowed from a quarter second to almost two seconds during the evening rush.

Place search was another pain. Tourists typed Mehrangar or Umed Bhavan and got no results because the SQL query looked for exact matches.

![Before one PostgreSQL held everything. A GPS ping every 3 seconds went into a giant table. It reached 2 billion rows in four months and the booking page took 1.8 seconds. After each job got its own store. Live spots and GPS history moved out. The booking page took 120 ms](../images/types-of-databases/before-after.png)

*The relational database was doing jobs that did not suit its shape.*

Developer Aman Khandelwal gave every dataset the store that fit its access pattern.

> 💡 **Step by Step**
> 
> - Live auto positions moved to a key value store with geo commands. Each ping overwrote one key per auto.
> - GPS history moved to a time series database that kept raw points for 90 days and minute averages after that.
> - Place names went into a search engine that handled typos and both Hindi and English spellings.
> - Rides and fares and payments and driver records stayed in PostgreSQL with all their rules.
> - A nightly job copied ride data to an analytical store for the weekly city reports.

![The ride app backend uses PostgreSQL for rides and fares and payments. Live auto spots and GPS history and place names each sit in their own store](../images/types-of-databases/architecture.png)

*Four stores and each one does the job it suits best.*

The PostgreSQL database shrank from 1.4 TB to about 40 GB. The booking page now loads in about 120 ms even at the evening peak. Tourists who type Mehrangar now find the fort at once.

---

## 6. See Six Access Patterns in JavaScript

Real database products are large but each family is built around one core idea. This demo shows that idea for six families using plain JavaScript.

The code needs Node.js 18 or newer and uses no packages.

```js
const sessions = new Map([["sess_81", { rider: "R17", city: "Jodhpur" }]]);
console.log(`Key value   get sess_81 -> ${JSON.stringify(sessions.get("sess_81"))}`);

const drivers = [
  { id: "D1", name: "Ramesh", vehicle: { type: "auto", cng: true } },
  { id: "D2", name: "Salim", vehicle: { type: "cab", seats: 4 } },
  { id: "D3", name: "Gopal", vehicle: { type: "auto", cng: false } },
];
const cngAutos = drivers.filter((d) => d.vehicle.type === "auto" && d.vehicle.cng).map((d) => d.name);
console.log(`Document    autos running on CNG -> ${cngAutos.join(", ")}`);

const referrals = { Riya: ["Aman", "Neha"], Aman: ["Kabir"], Neha: ["Kabir", "Tara"], Kabir: [], Tara: [] };
const twoHops = [...new Set(referrals.Riya.flatMap((f) => referrals[f]))];
console.log(`Graph       people two referrals away from Riya -> ${twoHops.join(", ")}`);

const pings = [
  ["10:00:03", 22], ["10:00:21", 26], ["10:00:48", 30],
  ["10:01:05", 12], ["10:01:33", 8], ["10:01:57", 10],
];
const perMinute = {};
for (const [time, speed] of pings) (perMinute[time.slice(0, 5)] ??= []).push(speed);
const avg = Object.entries(perMinute).map(([m, s]) => `${m} avg ${s.reduce((a, b) => a + b) / s.length} km/h`);
console.log(`Time series ${avg.join(" | ")}`);

const places = ["Mehrangarh Fort", "Mandore Garden", "Jaswant Thada", "Umaid Bhawan Palace", "Ghanta Ghar Market"];
const index = new Map();
for (const place of places) for (const word of place.toLowerCase().split(" ")) (index.get(word) ?? index.set(word, []).get(word)).push(place);
const search = (prefix) => [...new Set([...index].filter(([w]) => w.startsWith(prefix)).flatMap(([, p]) => p))];
console.log(`Search      places with a word starting "ma" -> ${search("ma").join(", ")}`);

const vectors = { "Mehrangarh Fort": [0.9, 0.8, 0.1], "Umaid Bhawan Palace": [0.6, 0.9, 0.4], "Mandore Garden": [0.2, 0.3, 0.9] };
const cosine = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0) / (Math.hypot(...a) * Math.hypot(...b));
const query = [0.95, 0.7, 0.1];
const nearest = Object.entries(vectors).map(([k, v]) => [k, cosine(query, v)]).sort((a, b) => b[1] - a[1]);
console.log(`Vector      closest to an old fort query -> ${nearest.map(([k, s]) => `${k} ${s.toFixed(3)}`).join(" | ")}`);
```

Save the file as db_types.mjs and run `node db_types.mjs` in a terminal.

```plaintext
Key value   get sess_81 -> {"rider":"R17","city":"Jodhpur"}
Document    autos running on CNG -> Ramesh
Graph       people two referrals away from Riya -> Kabir, Tara
Time series 10:00 avg 26 km/h | 10:01 avg 10 km/h
Search      places with a word starting "ma" -> Mandore Garden, Ghanta Ghar Market
Vector      closest to an old fort query -> Mehrangarh Fort 0.996 | Umaid Bhawan Palace 0.908 | Mandore Garden 0.427
```

Here is what each part of the code does.

1. **Key value.** A Map returns a session in one step when you know its key.
2. **Document.** Drivers have nested vehicle details of different shapes. A filter reads inside the nesting.
3. **Graph.** Referrals form links. Two hops from Riya reach Kabir and Tara.
4. **Time series.** Pings are grouped by minute and averaged as a time series store does.
5. **Search.** An inverted index maps each word to the places that contain it so a prefix finds matches fast.
6. **Vector.** Cosine similarity ranks places by how close their numbers are to the query.

Each block is only a few lines because the data is shaped for the question. Try asking the graph question of the time series data and you will see why one shape cannot serve every job well.

Try these changes yourself.

1. Add a third referral hop and list everyone three steps from Riya.
2. Keep only the last two minutes of pings to copy a retention rule.
3. Add a typo rule to the search so mehran also finds Mehrangarh Fort.

---

## 7. Common Mistakes

These mistakes come from using the wrong family for the job.

- Storing high frequency sensor or GPS data in the main relational table.
- Running heavy monthly reports on the live database during peak hours.
- Using LIKE queries on the main database as a search engine.
- Keeping money in a cache that can lose data on restart.
- Adding five database types on day one before any need is proven.
- Forgetting a retention rule so old time series data grows forever.

---

## 8. Interview Questions

These questions test whether you can match data to the right store.

| Question | Short Answer |
|---|---|
| Name the main database families. | Relational and document and key value and wide column and graph and time series and search and vector and analytical. |
| Where would you store user sessions? | In a key value store such as Redis. |
| Where would you store GPS pings from thousands of vehicles? | In a time series or wide column store with a retention rule. |
| What is the difference between OLTP and OLAP? | OLTP serves many small live reads and writes. OLAP runs a few large scans for reports. |
| When would you use a graph database? | When the main questions follow links across several hops such as friends of friends or fraud rings. |
| What does a vector database do? | It stores embeddings and finds the items most similar to a query. |
| What is polyglot persistence? | Using different database types for different kinds of data in one system. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Each database family is shaped for one main access pattern.
- Relational for rules and joins and document for varied records.
- Key value for fast single key lookups and wide column for huge writes.
- Graph for links and time series for readings over time.
- Search for text and vector for similarity and analytical for reports.
- Start with one relational database and add others only for a proven need.

The next lesson **Relational Database Concepts** goes deep into tables and rows and keys that the rest of this course builds on.
