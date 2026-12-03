# GraphQL

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/graphql

REST gives each resource its own URL and a fixed reply. **GraphQL** offers one endpoint and a typed schema that lists every type and field the server can send. Each client sends a query naming the exact fields it needs and gets a reply in the same shape. The server designer now designs a schema and resolvers and guards one very flexible door.

![Three clients post to one GraphQL endpoint. The server checks the query against the schema and its limits. A bad query gets an errors array while a good one runs resolvers with batched loaders and gets JSON shaped like the query](../images/graphql/overview.png)

*One endpoint for all and the schema decides what can be asked.*

This lesson takes the server side. It covers the schema and nullability and resolvers and N+1 queries with batching. Then come guards for costly queries and errors and schema changes and when REST is the better pick. A kabaddi scoring startup in Burhanpur and a hand rolled executor in Node.js tie it together.

---

## 1. Understanding the Words

These terms come up all the time.

- **Schema:** The typed contract of every type and field the server supports.
- **SDL:** Schema Definition Language. The text format for writing a schema.
- **Resolver:** A function that returns the value of one field.
- **Non null:** A type marked with `!` that promises a value is always there.
- **N+1 problem:** One database query for a list and then one more for each item.
- **DataLoader:** A utility that gathers keys for a moment and loads them in one batch.
- **Persisted query:** A query stored on the server ahead of time and called by its id.

> 💡 **Think of It Like This**
> 
> Think about a paint shop before Diwali. It has one counter and a shade card on the wall that lists every colour by code with its tin sizes. Nobody can order a colour that is not on the card.
> 
> You hand over a slip with exactly the shades and litres you want and each line goes to its own worker. A careless helper walks to the godown once per line while a smart one brings every tin in one trip. In the rush the owner refuses a slip asking for 400 shades.
> 
> **The counter is the single endpoint and the shade card is the typed schema. The slip is the query and each worker is a resolver. One godown trip for the whole slip is batching. Refusing the giant slip is a cost limit.**

---

## 2. One Endpoint and Three Parts

Facebook built GraphQL in 2012 for its mobile apps and released it in 2015. Every GraphQL API has three parts.

| Part | What It Is | The Server's Job |
|---|---|---|
| One endpoint | Usually POST /graphql for everything | Route every operation to one handler |
| Typed schema | Types and fields written in SDL | Decide what clients may ask for |
| Query language | Text that picks fields and passes arguments | Parse it and validate it and run it |

Here is a request on the wire and its reply.

```plaintext
POST /graphql HTTP/1.1
Host: api.kabaddi.example.in
Content-Type: application/json

{"query":"query LiveScores { liveMatches { mat homeScore awayScore home { name } away { name } } }","operationName":"LiveScores"}

HTTP/1.1 200 OK
Content-Type: application/json

{"data":{"liveMatches":[{"mat":1,"homeScore":24,"awayScore":19,"home":{"name":"Shahpur"},"away":{"name":"Nepanagar"}}]}}
```

The `data` key mirrors the query field for field. Writes use POST and some servers accept queries over GET so a CDN can cache them.

---

## 3. Writing the Schema in SDL

The schema is the contract. The server rejects any field it does not list before running code.

```plaintext
type Match {
  id: ID!
  mat: Int!
  status: MatchStatus!
  homeScore: Int!
  awayScore: Int!
  home: Team!
  away: Team!
  viewers: Int
}

type Team {
  id: ID!
  name: String!
  players(first: Int = 12): [Player!]!
}

type Player {
  id: ID!
  jersey: Int!
  team: Team!
  raidPoints: Int!
}

enum MatchStatus { SCHEDULED LIVE FINISHED }
enum RaidResult { TOUCH BONUS TACKLED EMPTY }

input RecordRaidInput {
  matchId: ID!
  raiderId: ID!
  points: Int!
  result: RaidResult!
}

type Query {
  liveMatches(first: Int = 20): [Match!]!
  match(id: ID!): Match
}

type Mutation {
  recordRaid(input: RecordRaidInput!): Match!
}

type Subscription {
  scoreChanged(matchId: ID!): Match!
}
```

| Root Type | Purpose | Example |
|---|---|---|
| Query | Reads with no side effects | liveMatches |
| Mutation | Writes whose top level fields run in order | recordRaid |
| Subscription | A stream that pushes events over a WebSocket | scoreChanged |

An `input` type groups the arguments of a write because output types cannot be arguments. Enums such as `RaidResult` allow only known values.

| Type | What It Promises |
|---|---|
| `Int` | May be null |
| `Int!` | Always has a value |
| `[Player]` | The list and its items may be null |
| `[Player!]!` | The list is always there and holds no nulls |

When a non null field fails the executor cannot put null there. The null moves up to the nearest nullable parent and that parent loses its good data too.

> **Golden Rule**
> 
> Mark an output field non null only when it can never fail. A field that calls a slow service should stay nullable so its failure stays small.

---

## 4. Resolvers and How a Query Runs

Each field can have a resolver. A field without one uses the default resolver which reads the property of the same name from its parent.

```js
const resolvers = {
  Query: {
    liveMatches: (_, { first }, ctx) => ctx.db.matches.findLive(first),
    match: (_, { id }, ctx) => ctx.db.matches.findById(id),
  },
  Match: {
    home: (match, _, ctx) => ctx.db.teams.findById(match.homeTeamId),
    away: (match, _, ctx) => ctx.db.teams.findById(match.awayTeamId),
  },
  Team: {
    players: (team, { first }, ctx) => ctx.db.players.findByTeam(team.id, first),
  },
  Mutation: {
    recordRaid: async (_, { input }, ctx) => {
      ctx.auth.requireScorerFor(input.matchId);
      await ctx.db.raids.insert(input);
      return ctx.db.matches.findById(input.matchId);
    },
  },
};
```

A resolver receives the parent value and the arguments and a per request context and an info object. The context holds the signed in user and the database and the loaders.

The server parses and validates the text first. Then it walks down from the root resolvers. A child runs only when its parent value is ready and siblings in a query may run together.

![Query liveMatches makes one database call. Match home and Match away make one call per match. Team name uses the default resolver while Team players makes one call per team and Player raidPoints one per player](../images/graphql/execution.png)

*One call for the list and then a fresh call for every object below it.*

---

## 5. The N+1 Problem and Batching

Two matches with player stats already need 17 queries. Twelve matches with seven players a side need 217.

DataLoader is a small library first released by Facebook. A loader collects every key asked for during one tick of the event loop and calls your batch function once with all of them.

```js
const makeLoaders = (db) => ({
  team: new DataLoader(async (ids) => {
    const rows = await db.query("SELECT * FROM teams WHERE id = ANY($1)", [ids]);
    const byId = new Map(rows.map((row) => [row.id, row]));
    return ids.map((id) => byId.get(id) ?? null);
  }),
});

app.post("/graphql", async (req, res) => {
  const ctx = { user: req.user, db, loaders: makeLoaders(db) };
  res.json(await runQuery(req.body, ctx));
});

const matchResolvers = {
  home: (match, _, ctx) => ctx.loaders.team.load(match.homeTeamId),
  away: (match, _, ctx) => ctx.loaders.team.load(match.awayTeamId),
};
```

- Return one value per key in the same order as the keys.
- Build loaders per request. A shared one could serve one user's rows to another.
- Loaders batch HTTP calls to other services as well as SQL.

![Without a loader there is 1 call for matches and 4 for teams and 4 for players and 8 for stats. With a loader each level makes one IN query](../images/graphql/batching.png)

*The count follows the depth of the query and not the number of rows.*

---

## 6. Guarding One Flexible Endpoint

An endpoint that runs any query lets one request ask for a huge tree. Cycles make it easy because a team has players and each player has a team.

```plaintext
query {
  liveMatches {
    home { players { team { players { team { players { jersey } } } } } }
  }
}
```

| Guard | What It Stops | Typical Setting |
|---|---|---|
| Depth limit | Deep nesting through cycles | 6 to 10 levels |
| List cap and cost limit | Wide queries full of big lists | At most 100 per list and a points budget |
| Persisted queries | Unknown queries posing as your apps | Only ids registered at build time |
| Timeouts | One slow resolver holding a request | A time budget per request |
| Introspection off | Strangers mapping a private schema | Off in production |

A simple cost model charges one point per object and multiplies by each list's `first`. The query `liveMatches(first: 20) { home { players(first: 12) { jersey } } }` costs 20 plus 20 plus 240 for 280 points. GitHub's public GraphQL API caps every list at 100 and charges each query against an hourly points budget.

For your own apps a build step stores every operation under its hash. The app sends only the id and the server runs only ids it knows. Automatic persisted queries accept any new query on first sight so they save bytes but protect nothing.

![Unknown persisted ids and queries that are too deep or too costly are refused. Only then do resolvers run with a time budget](../images/graphql/guards.png)

*Cheap checks on the query text run before any resolver touches data.*

---

## 7. Errors, HTTP 200 and Partial Data

A reply can succeed for some fields and fail for others. So failures go in an `errors` array next to `data`.

```json
{
  "data": { "match": { "mat": 1, "homeScore": 24, "viewers": null } },
  "errors": [
    {
      "message": "analytics service timed out",
      "path": ["match", "viewers"],
      "extensions": { "code": "UPSTREAM_TIMEOUT" }
    }
  ]
}
```

The `path` points at the failed field and `extensions.code` gives clients a stable value. Keep stack traces and SQL out of messages and log them with a request id.

| Kind of Failure | What the Reply Holds | Usual HTTP Status |
|---|---|---|
| Parse or validation error | Errors and no data key | 200 with application/json or 400 with application/graphql-response+json |
| A resolver throws | Null at that path plus an error | 200 |
| Server down | No GraphQL body | 500 or 503 |

Since most replies are 200 your alerts must count errors by operation name and code. Expected business failures fit better as data. A union such as `union RecordRaidResult = RaidRecorded | MatchNotLive` lets a scorer app treat a closed mat as a normal result.

---

## 8. Evolving the Schema Without Versions

GraphQL APIs rarely ship a v2. Clients get only the fields they ask for so a new field breaks nobody.

```plaintext
type Player {
  id: ID!
  jersey: Int!
  points: Int! @deprecated(reason: "Use raidPoints and tacklePoints. Removed after app 5.0 is the minimum.")
  raidPoints: Int!
  tacklePoints: Int!
}
```

| Change | Effect on Clients |
|---|---|
| Add a type or field or optional argument | Safe |
| Remove or rename a field | Breaking |
| Change an output field from Int! to Int | Breaking because clients never expected null |
| Add an enum value | Risky because old clients may not handle it |

Every operation has a name so the server can log which fields each client still reads. Remove a deprecated field only when its usage reaches zero.

---

## 9. When GraphQL Fits and When REST Wins

GraphQL solves many clients wanting many shapes and it costs server work.

- **GraphQL Fits**: Many clients read the same related data in different shapes and screens change often. The team can run loaders and cost limits.
- **REST Fits Better**: Public data that should cache in CDNs. Simple CRUD for one client. Uploads and webhooks and server to server calls.

Many companies run both. A BFF from the previous lesson still fits when clients differ in login or app versions.

---

## 10. A Real Story: The Kabaddi Final That Froze the Scores

Burhanpur sits on the Tapti river in southern Madhya Pradesh. Its Mughal era underground water system Kundi Bhandara still draws visitors. After the harvest village kabaddi tournaments fill school grounds across the district.

A startup there runs live scoring for these tournaments across the Nimar region. Founder Mukund Dabhade once raided for his district. Scorers use tablets beside the mat while fans follow on an app and six news portals embed scorecards. In 2025 developer Sabiha Kazi replaced eleven REST endpoints with one GraphQL API.

The closing weekend of the league in January 2026 had 12 matches live at once and about 3,000 fans refreshing the live screen every 10 seconds. Its query asked for both teams with seven players each and their raid points. Each refresh ran 217 SQL queries. One fetched the matches and the rest fetched 24 teams and 24 squads and 168 player stats one by one.

At 4 PM a news portal shipped a widget whose query nested team and players nine levels deep. The database reached 100 percent CPU and scores froze for 14 minutes. The viewers field was non null so each analytics timeout blanked a whole match card. No alert fired because every reply was 200.

![Twelve live matches and 3,000 fans meant 217 SQL queries per refresh and a partner query nine levels deep added more. CPU hit 100 percent and scores froze for 14 minutes](../images/graphql/incident.png)

*Two kinds of query cost met on one afternoon.*

Sabiha fixed it over the next week.

> 💡 **Step by Step**
> 
> - Per request loaders cut each refresh to 4 queries.
> - A depth limit of 6 and a cost limit of 2,000 points with every list capped at 50.
> - Persisted queries for the fan app and the scorer tablets.
> - Approved operations and a rate limit by key for partners.
> - A nullable viewers field so a timeout hides only that count.
> - Alerts on errors per operation and not only on HTTP status.

The next match day the live screen answered in about 300 ms. The portal fixed its widget within an hour of seeing the depth error.

---

## 11. A Tiny GraphQL Server in Node.js

This demo hand rolls a small executor with no GraphQL library. It compares bytes and counts database queries with and without batching. Then it shows partial data and two refused queries.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const teams = [
  { id: "T1", name: "Shahpur", city: "Shahpur", coach: "Coach A", colours: ["orange", "white"], logoUrl: "https://cdn.example.com/t/t1.png", founded: 2011 },
  { id: "T2", name: "Nepanagar", city: "Nepanagar", coach: "Coach B", colours: ["green", "white"], logoUrl: "https://cdn.example.com/t/t2.png", founded: 2014 },
  { id: "T3", name: "Khaknar", city: "Khaknar", coach: "Coach C", colours: ["blue", "yellow"], logoUrl: "https://cdn.example.com/t/t3.png", founded: 2016 },
  { id: "T4", name: "Lalbagh", city: "Burhanpur", coach: "Coach D", colours: ["red", "black"], logoUrl: "https://cdn.example.com/t/t4.png", founded: 2009 },
];
const players = teams.flatMap((t, i) => [
  { id: `P${i * 2 + 1}`, teamId: t.id, jersey: 7, role: "raider" },
  { id: `P${i * 2 + 2}`, teamId: t.id, jersey: 4, role: "defender" },
]);
const stats = players.map((p, i) => ({ playerId: p.id, raidPoints: [9, 1, 6, 0, 11, 2, 4, 1][i], tacklePoints: [0, 4, 1, 3, 0, 5, 1, 2][i] }));
const raids = (n) => [1, 2, 3, 4, 5].map((k) => ({ raid: n - 5 + k, side: k % 2 ? "home" : "away", points: k % 3, result: k % 3 ? "touch" : "empty" }));
const matches = [
  { id: "M1", status: "live", mat: 1, round: "Semi final", homeTeamId: "T1", awayTeamId: "T2", homeScore: 24, awayScore: 19, half: 2, venue: "Lalbagh ground", streamUrl: "https://cdn.example.com/live/m1.m3u8", lastRaids: raids(61) },
  { id: "M2", status: "live", mat: 2, round: "Semi final", homeTeamId: "T3", awayTeamId: "T4", homeScore: 18, awayScore: 21, half: 2, venue: "Lalbagh ground", streamUrl: "https://cdn.example.com/live/m2.m3u8", lastRaids: raids(55) },
];

const schema = {
  Query: {
    liveMatches: { type: "[Match]", resolve: (_, a, ctx) => ctx.liveMatches() },
    match: { type: "Match", resolve: (_, a, ctx) => ctx.liveMatches().find((m) => m.id === a.id) },
  },
  Match: {
    id: "ID", mat: "Int", homeScore: "Int", awayScore: "Int",
    home: { type: "Team", resolve: (m, a, ctx) => ctx.team(m.homeTeamId) },
    away: { type: "Team", resolve: (m, a, ctx) => ctx.team(m.awayTeamId) },
    viewers: { type: "Int", resolve: () => Promise.reject(new Error("analytics service timed out")) },
  },
  Team: {
    id: "ID", name: "String",
    players: { type: "[Player]", resolve: (t, a, ctx) => ctx.playersOf(t.id) },
  },
  Player: {
    id: "ID", jersey: "Int",
    team: { type: "Team", resolve: (p, a, ctx) => ctx.team(p.teamId) },
    raidPoints: { type: "Int", resolve: async (p, a, ctx) => (await ctx.statsOf(p.id)).raidPoints },
  },
};
const fieldDef = (type, name) => {
  const f = schema[type][name];
  return typeof f === "string" ? { type: f } : f;
};
const named = (type) => type.replace(/[[\]!]/g, "");

const parse = (src) => {
  const tokens = src.match(/[{}():]|"[^"]*"|\w+/g);
  let i = 0;
  const selectionSet = () => {
    i++;
    const fields = [];
    while (tokens[i] !== "}") {
      const field = { name: tokens[i++], args: {}, selections: null };
      if (tokens[i] === "(") {
        for (i++; tokens[i] !== ")"; i += 3) field.args[tokens[i]] = JSON.parse(tokens[i + 2]);
        i++;
      }
      if (tokens[i] === "{") field.selections = selectionSet();
      fields.push(field);
    }
    i++;
    return fields;
  };
  while (tokens[i] !== "{") i++;
  return selectionSet();
};

const MAX_DEPTH = 5;
const validate = (type, fields, depth = 1) => {
  let max = depth;
  for (const f of fields) {
    if (!schema[type][f.name]) throw new Error(`Cannot query field ${f.name} on type ${type}`);
    const inner = named(fieldDef(type, f.name).type);
    if (schema[inner] && !f.selections) throw new Error(`Field ${f.name} needs a selection of fields`);
    if (schema[inner]) max = Math.max(max, validate(inner, f.selections, depth + 1));
  }
  return max;
};

const execute = async (type, parent, fields, ctx, path) =>
  Object.fromEntries(await Promise.all(fields.map(async (f) => {
    const def = fieldDef(type, f.name);
    const at = [...path, f.name];
    try {
      const value = def.resolve ? await def.resolve(parent, f.args, ctx) : parent[f.name];
      return [f.name, await complete(def.type, value, f, ctx, at)];
    } catch (e) {
      ctx.errors.push({ message: e.message, path: at });
      return [f.name, null];
    }
  })));
const complete = (type, value, f, ctx, path) => {
  if (value == null) return null;
  if (type.startsWith("[")) return Promise.all(value.map((v, i) => complete(named(type), v, f, ctx, [...path, i])));
  return schema[type] ? execute(type, value, f.selections, ctx, path) : value;
};

const context = (batching) => {
  const log = [];
  const source = (table, column, key, rows, many) => {
    const pick = (k) => (many ? rows.filter((r) => r[key] === k) : rows.find((r) => r[key] === k));
    if (!batching) return async (k) => (log.push(`SELECT * FROM ${table} WHERE ${column} = '${k}'`), pick(k));
    let queue = [];
    const cache = new Map();
    return (k) => {
      if (!cache.has(k)) cache.set(k, new Promise((resolve) => {
        if (!queue.length) setImmediate(() => {
          const batch = queue;
          queue = [];
          log.push(`SELECT * FROM ${table} WHERE ${column} IN (${batch.map((b) => `'${b.k}'`).join(", ")})`);
          batch.forEach((b) => b.resolve(pick(b.k)));
        });
        queue.push({ k, resolve });
      }));
      return cache.get(k);
    };
  };
  return {
    log,
    errors: [],
    liveMatches: () => (log.push("SELECT * FROM matches WHERE status = 'live'"), matches),
    team: source("teams", "id", "id", teams, false),
    playersOf: source("players", "team_id", "teamId", players, true),
    statsOf: source("player_stats", "player_id", "playerId", stats, false),
  };
};

let lastLog = [];
const send = (res, body, log = []) => {
  lastLog = log;
  res.writeHead(200, { "content-type": "application/json", "x-db-queries": log.length });
  res.end(JSON.stringify(body));
};
const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  if (url.pathname === "/matches/live") {
    const full = matches.map((m) => ({ ...m, home: teams.find((t) => t.id === m.homeTeamId), away: teams.find((t) => t.id === m.awayTeamId) }));
    return send(res, full);
  }
  let body = "";
  for await (const chunk of req) body += chunk;
  const ctx = context(url.searchParams.get("batch") !== "off");
  let fields;
  try {
    fields = parse(JSON.parse(body).query);
    const depth = validate("Query", fields);
    if (depth > MAX_DEPTH) throw new Error(`Query depth ${depth} is over the limit of ${MAX_DEPTH}`);
  } catch (e) {
    return send(res, { errors: [{ message: e.message }] });
  }
  const data = await execute("Query", null, fields, ctx, []);
  send(res, ctx.errors.length ? { data, errors: ctx.errors } : { data }, ctx.log);
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const base = `http://127.0.0.1:${server.address().port}`;

const gql = async (query, path = "/graphql") => {
  const res = await fetch(base + path, { method: "POST", body: JSON.stringify({ query }) });
  const text = await res.text();
  return { status: res.status, bytes: Buffer.byteLength(text), queries: Number(res.headers.get("x-db-queries")), body: JSON.parse(text), text };
};
const byTable = (log) => {
  const counts = {};
  for (const sql of log) counts[sql.split(" ")[3]] = (counts[sql.split(" ")[3]] ?? 0) + 1;
  return Object.entries(counts).map(([table, n]) => `${table} ${n}`).join("  ");
};

console.log("1. REST sends the whole match row");
const rest = await fetch(`${base}/matches/live`);
const restText = await rest.text();
console.log(`GET /matches/live  ${rest.status}  bytes ${Buffer.byteLength(restText).toLocaleString("en-IN")}  fields per match ${Object.keys(JSON.parse(restText)[0]).length}`);

console.log("\n2. GraphQL sends only the fields the query names");
const scoreQuery = "{ liveMatches { mat homeScore awayScore home { name } away { name } } }";
const exact = await gql(scoreQuery);
console.log(scoreQuery);
console.log(`POST /graphql  ${exact.status}  bytes ${exact.bytes}`);
console.log(exact.text);

const squadQuery = "{ liveMatches { mat home { name players { jersey raidPoints } } away { name players { jersey raidPoints } } } }";
console.log("\n3. Nested query with one database call per object");
console.log(squadQuery);
const naive = await gql(squadQuery, "/graphql?batch=off");
console.log(`POST /graphql?batch=off  ${naive.status}  database queries ${naive.queries}`);
console.log(`by table  ${byTable(lastLog)}`);

console.log("\n4. The same query with batched loaders");
const batched = await gql(squadQuery);
console.log(`POST /graphql  ${batched.status}  database queries ${batched.queries}  same data ${JSON.stringify(batched.body) === JSON.stringify(naive.body) ? "yes" : "no"}`);
lastLog.forEach((sql) => console.log(sql));

console.log("\n5. One field fails and the rest still arrives");
const partial = await gql('{ match(id: "M1") { mat homeScore viewers } }');
console.log(`POST /graphql  ${partial.status}`);
console.log(partial.text);

console.log("\n6. Bad queries are stopped before any resolver runs");
const unknown = await gql("{ liveMatches { home { name coach } } }");
console.log(`unknown field  ${unknown.status}  database queries ${unknown.queries}  ${unknown.body.errors[0].message}`);
const deep = await gql("{ liveMatches { home { players { team { players { team { name } } } } } } }");
console.log(`deep query     ${deep.status}  database queries ${deep.queries}  ${deep.body.errors[0].message}`);

server.closeAllConnections();
server.close();
```

Save the file as graphql_server.mjs and run `node graphql_server.mjs` in a terminal.

```plaintext
1. REST sends the whole match row
GET /matches/live  200  bytes 1,626  fields per match 14

2. GraphQL sends only the fields the query names
{ liveMatches { mat homeScore awayScore home { name } away { name } } }
POST /graphql  200  bytes 212
{"data":{"liveMatches":[{"mat":1,"homeScore":24,"awayScore":19,"home":{"name":"Shahpur"},"away":{"name":"Nepanagar"}},{"mat":2,"homeScore":18,"awayScore":21,"home":{"name":"Khaknar"},"away":{"name":"Lalbagh"}}]}}

3. Nested query with one database call per object
{ liveMatches { mat home { name players { jersey raidPoints } } away { name players { jersey raidPoints } } } }
POST /graphql?batch=off  200  database queries 17
by table  matches 1  teams 4  players 4  player_stats 8

4. The same query with batched loaders
POST /graphql  200  database queries 4  same data yes
SELECT * FROM matches WHERE status = 'live'
SELECT * FROM teams WHERE id IN ('T1', 'T2', 'T3', 'T4')
SELECT * FROM players WHERE team_id IN ('T1', 'T2', 'T3', 'T4')
SELECT * FROM player_stats WHERE player_id IN ('P1', 'P2', 'P3', 'P4', 'P5', 'P6', 'P7', 'P8')

5. One field fails and the rest still arrives
POST /graphql  200
{"data":{"match":{"mat":1,"homeScore":24,"viewers":null}},"errors":[{"message":"analytics service timed out","path":["match","viewers"]}]}

6. Bad queries are stopped before any resolver runs
unknown field  200  database queries 0  Cannot query field coach on type Team
deep query     200  database queries 0  Query depth 7 is over the limit of 5
```

Here is what each part of the code does.

1. **schema.** Each field is a scalar type name or an object with a type and a resolver.
2. **parse and validate.** Turn the text into a field tree and check fields and depth before any resolver runs.
3. **execute and complete.** Call resolvers field by field and turn a thrown error into a null value with a path.
4. **source.** Without batching it sends one query per key. With batching it queues keys until setImmediate and sends one IN query.
5. **The calls.** One for each numbered part of the output.

Notice the REST reply is 1,626 bytes while the GraphQL reply is 212 bytes with the same scores and team names. Batching drops 17 queries to 4 for identical data. The failed viewers field carries a path while other fields still arrive and both bad queries cost zero database queries.

Try these changes yourself.

1. Add a third live match and watch only the unbatched count grow.
2. Add a cost check that refuses queries over 100 points.
3. Mark viewers as non null and make its failure clear the whole match object.

---

## 12. Common Mistakes

These mistakes make GraphQL servers slow or unsafe.

- Resolvers that query the database once per item.
- No depth or cost limit on an endpoint open to partners.
- Treating automatic persisted queries as an allow list.
- Alerts that watch only HTTP status.
- Non null fields that depend on slow services.
- Authorization only at the gateway and never in resolvers.

---

## 13. Interview Questions

GraphQL server questions come up in backend and system design rounds.

| Question | Short Answer |
|---|---|
| What is GraphQL? | One endpoint and a typed schema where each query names the fields it wants. |
| What is the N+1 problem in GraphQL? | One query for a list and one per item for a child field. A loader batches them. |
| Why build DataLoader per request? | Its cache holds rows read with one user's rights. Sharing it leaks data. |
| How do you stop costly queries? | Depth and list caps and cost limits plus persisted queries. |
| Why does GraphQL return 200 with errors? | A reply can hold partial data. Each error carries a path and a code. |
| How do you version a GraphQL API? | Add fields and deprecate old ones and remove them when usage is zero. |
| When is REST the better pick? | Cacheable public data and simple CRUD and file transfers and webhooks. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- GraphQL is one endpoint with a typed schema and a query language.
- SDL defines the Query and Mutation and Subscription roots plus input types.
- A failed non null field passes its null up to a nullable parent.
- Resolvers run field by field and per request loaders batch child lookups.
- Depth and cost limits and persisted ids protect the endpoint.
- Errors sit beside partial data and usually come with HTTP 200.
- Add fields and use @deprecated instead of new versions.

The next lesson **gRPC** looks at a contract first style built on Protocol Buffers and HTTP/2 for fast calls between services.
