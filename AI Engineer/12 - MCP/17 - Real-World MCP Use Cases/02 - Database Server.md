# Database Server

*AI Engineer › MCP › Real-World MCP Use Cases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/database-server

The previous lesson covered the file system server which gives an agent sandboxed access to files on disk. This lesson covers the database server: an MCP server that lets an agent query a real database safely without handing it a raw database connection it could misuse.

![An AI agent calling a database MCP server that runs scoped queries against a SQL database and returns rows](../images/database-server/1785839927079-836279819.png)

*A database MCP server sits between the agent and the database exposing query and schema tools while enforcing what the agent is allowed to run.*

---

## 1. Introduction

### 1.1 What is it?

A database MCP server is an MCP server that exposes database access as tools an AI agent can call: running a query listing tables and reading a schema. Instead of the agent connecting directly to the database with full credentials it calls a tool like run_query and the server executes that query under a controlled scoped connection.

### 1.2 Why does it exist?

Databases hold the information most business questions actually need such as orders users inventory and logs. But letting an agent run arbitrary SQL against a production database directly is risky because one wrong statement can delete rows or expose data it should not see. The database server exists to give agents useful query access while keeping strict control over what they can run and what they can see.

### 1.3 Why should you learn it?

Answering questions from real data is one of the most requested agent capabilities and it almost always means talking to a database. Learning how a database server scopes access (read only versus write scoped) and how it validates queries before running them is essential for building any agent that works with structured data safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A support team wants an AI assistant that can answer how many orders shipped late last week by looking directly at the orders database. Without a database server someone has to manually run the query and paste results into the chat. With a database server exposing a read only run_query tool the assistant writes and runs the query itself and answers directly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Companies want agents that can answer data questions instantly but they cannot hand out production database credentials to every assistant that might need them. A database server solves this by giving the agent a scoped tool often read only against a replica or a limited set of tables instead of a live production connection.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a structured database server teams either avoid giving agents database access at all or build a one off unaudited integration for each use case. A standard MCP database server means query access validation and logging are handled once consistently and every agent that connects gets the same safety guarantees.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| run_query | Tool that executes a SQL statement and returns the resulting rows |
| get_schema | Tool that returns table and column definitions so the agent knows what exists |
| Read only mode | A server configuration that only allows select statements blocking any write |
| Query validator | The component that checks a statement is allowed before it reaches the database |
| Connection pool | A managed set of reusable database connections the server draws from |
| Row limit | A cap on how many rows a single query can return to the agent |

### 3.2 Fundamental principles

The core principle is least privilege enforced in layers. The server should connect with the narrowest database user it can (ideally one that has only SELECT grants on a few tables or views) and it should also validate every incoming statement before running it. The database level limit is the one that matters most: a validator in application code can have bugs but a read only user simply cannot write. This is very different from handing an agent a raw connection string where the only limit is whatever that account happens to allow.

![A server with raw write access risking accidental data loss compared with a server that scopes access to allowed statements and tables](../images/database-server/1785839929256-604159173.png)

*Scoping the database connection and validating statements before execution is what keeps a database server safe to expose to an agent.*

### 3.3 Important components

- Tool registry typically run_query get_schema and list_tables.
- Query validator checking statement type table names and row limits before execution.
- Connection pool managing database connections efficiently and safely.
- Access scope defining which tables and which statement types select only or select plus insert and update are permitted.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent calls a tool for example run_query with a SQL statement as the argument.
> - The server parses the statement and checks its type against the access scope for example rejecting anything that is not a select.
> - The server checks the statement only touches tables it is allowed to access.
> - The server runs the statement using a connection from its pool and applies a row limit.
> - The server returns the rows or an error if the statement was rejected back to the agent.

### 4.2 Internal processing

Internally the server keeps a pool of open connections rather than opening a new one per call that keeps latency low. Each query still goes through the same validation step regardless of how busy the pool is there is no fast path that skips the access scope check.

### 4.3 Data flow

A query flows from the agent through the validator into the connection pool and the database itself and back as rows or an error. If validation fails the flow stops before any connection is used so a rejected query never touches the database at all.

![A query flowing through an access scope check before reaching the database with rejected statements returning an error immediately](../images/database-server/1785839931398-608418088.png)

*The access scope check sits directly in the query path so a disallowed statement never reaches the database.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A database server typically has a tool registry a query validator backed by an access scope a connection pool and the database itself often a read replica rather than the primary write database.

![A database MCP server built from a query validator and access scope a tool registry and a connection pool pointed at a production database](../images/database-server/1785839933559-445456320.png)

*Every query passes through the validator before the connection pool sends it to the database.*

### 5.2 Component interaction

- The MCP host sends a tool call for example run_query with a SQL string to the server.
- The query validator checks the statement type and target tables against the access scope.
- The connection pool provides a database connection for the validated statement.
- The tool registry formats the returned rows or error into the MCP tool result.

### 5.3 Scalability considerations

Connection pooling matters more here than in most MCP servers since databases have hard limits on concurrent connections. A row limit on every query protects both the agent that does not need thousands of rows to answer a question and the database that should not be asked to stream unbounded results.

### 5.4 Where it fits in production

In production a database server usually points at a read replica rather than the primary database especially for read only use cases so agent queries cannot compete with or slow down live application traffic. Write scoped versions when needed are usually limited to a small set of explicitly approved tables.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a read only server against a small reporting database exposing run_query and get_schema. An agent can look up the schema then write and run a select statement to answer a question.

### 6.2 Intermediate example

An intermediate example adds an access scope limiting queries to a handful of named tables and enforces a row limit of a few hundred rows per query so an agent exploring the data cannot accidentally pull an entire table.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support analytics assistant is connected to a database server pointed at a read replica of the orders database scoped to select only queries on a handful of tables. When a manager asks how many refunds happened this month the assistant calls get_schema to confirm column names then run_query to compute the answer entirely within its allowed scope.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below implements a small read only database MCP server in Python on the MCP Python SDK version 2 (MCPServer) with SQLite. It uses two layers of protection: a quick check that the statement starts with SELECT or WITH and a connection opened in SQLite’s read only mode so the database itself refuses any write. It also enforces a row limit and reads the schema with a bound parameter instead of string formatting.

```python
import sqlite3

from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

DB_PATH = "reports.db"
ALLOWED_TABLES = {"orders"}
ROW_LIMIT = 100

mcp = MCPServer("reports-db")


def get_connection() -> sqlite3.Connection:
    # mode=ro opens the file read only, so even a write that slips past
    # the checks below is refused by SQLite itself.
    return sqlite3.connect(f"file:{DB_PATH}?mode=ro", uri=True)


@mcp.tool()
def run_query(sql: str) -> dict[str, list]:
    """Run one read only SELECT statement and return at most 100 rows."""
    first_word = sql.strip().split(None, 1)[0].lower() if sql.strip() else ""
    if first_word not in {"select", "with"}:
        raise ToolError(f"Only SELECT queries are allowed, got: {first_word or 'empty'}")
    conn = get_connection()
    try:
        cursor = conn.execute(sql)  # sqlite3 refuses more than one statement
        rows = cursor.fetchmany(ROW_LIMIT)
        columns = [d[0] for d in cursor.description]
    except sqlite3.Error as e:
        raise ToolError(f"Query failed: {e}")
    finally:
        conn.close()
    return {"columns": columns, "rows": rows}


@mcp.tool()
def get_schema(table_name: str) -> list[dict]:
    """Return the columns of an allowed table."""
    if table_name not in ALLOWED_TABLES:
        raise ToolError(f"Unknown or restricted table: {table_name}")
    conn = get_connection()
    try:
        # Bound parameter instead of an f-string, so the name cannot inject SQL.
        cursor = conn.execute("SELECT name, type FROM pragma_table_info(?)", (table_name,))
        return [{"name": n, "type": t} for n, t in cursor.fetchall()]
    finally:
        conn.close()


if __name__ == "__main__":
    mcp.run()

```

This test script builds a sample database and then calls the tools through an in memory MCP client. Save the server as db_server.py and run the script next to it.

```python
import sqlite3

import anyio
from mcp import Client

from db_server import DB_PATH, mcp

# Build a small sample database once (this setup connection can write).
with sqlite3.connect(DB_PATH) as setup:
    setup.execute("DROP TABLE IF EXISTS orders")
    setup.execute("CREATE TABLE orders (id INTEGER, status TEXT)")
    setup.executemany("INSERT INTO orders VALUES (?, ?)", [(1, "shipped"), (2, "pending")])


async def main():
    async with Client(mcp) as client:
        r = await client.call_tool("get_schema", {"table_name": "orders"})
        print(r.structured_content)
        r = await client.call_tool("run_query", {"sql": "SELECT * FROM orders WHERE status = 'pending'"})
        print(r.structured_content)
        r = await client.call_tool("run_query", {"sql": "DELETE FROM orders"})
        print(r.is_error, r.content[0].text)
        r = await client.call_tool("run_query", {"sql": "SELECT 1; DELETE FROM orders"})
        print(r.is_error, r.content[0].text)
        r = await client.call_tool("run_query", {"sql": "WITH x AS (SELECT 1) DELETE FROM orders"})
        print(r.is_error, r.content[0].text)


anyio.run(main)

# Output:
# {'result': [{'name': 'id', 'type': 'INTEGER'}, {'name': 'status', 'type': 'TEXT'}]}
# {'columns': ['id', 'status'], 'rows': [[2, 'pending']]}
# True Error executing tool run_query: Only SELECT queries are allowed, got: delete
# True Error executing tool run_query: Query failed: You can only execute one statement at a time.
# True Error executing tool run_query: Query failed: attempt to write a readonly database

```

Look at the last line of the output. WITH x AS (SELECT 1) DELETE FROM orders starts with an allowed word so the prefix check lets it through but the read only connection stops it. That is exactly why a keyword check must never be the only guard.

### 7.2 Code explanation

- run_query rejects statements that do not start with SELECT or WITH and returns the error to the agent through ToolError so it can fix its query.
- The connection string file:reports.db?mode=ro opens SQLite read only so writes fail inside the database even if they pass the keyword check. On Postgres or MySQL the same role is played by a database user with only SELECT grants.
- fetchmany with ROW_LIMIT keeps result sizes bounded regardless of how large the underlying table is.
- get_schema checks the table name against ALLOWED_TABLES and passes it as a bound parameter to pragma_table_info. The original f-string version would let a crafted table name inject SQL.
- ALLOWED_TABLES is enforced only in get_schema here. Enforcing a table allow list inside run_query needs a real SQL parser such as sqlglot or database grants and views that expose only approved tables.

### 7.3 Best coding practices

- Validate statement type and target tables before opening or reusing a connection.
- Always enforce a row limit even for queries the agent claims are small.
- Use a dedicated least privilege database user for the server connection not an admin account.
- Log every executed query with a timestamp and the calling agent identity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ready made MCP database servers such as Google’s MCP Toolbox for Databases the Supabase MCP server and the MongoDB MCP server.
- SQLAlchemy or a plain driver such as psycopg in Python and Prisma or node-postgres in Node to manage connections and run validated queries.
- sqlglot or sqlparse in Python for inspecting statement type and referenced tables before allowing a query through.

### 8.2 Frameworks

The MCP Python SDK and MCP TypeScript SDK covered in the previous module provide the protocol layer while the actual query execution typically goes through a standard database driver or ORM configured with a scoped least privilege user.

### 8.3 Tools

Most managed databases such as Amazon RDS Cloud SQL and Azure Database support read replicas. Pointing a read only database MCP server at a replica keeps agent queries away from the primary that serves live traffic.

### 8.4 When to use each

Use a read only server against a replica for reporting and question answering use cases. Reserve write scoped access for narrow well tested workflows such as an agent updating a status field never for open ended write access.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets an agent answer real data questions directly instead of relying on someone running queries manually.
- Scoped access and validation keep production data safe from accidental or malicious queries.
- Every query is logged giving a full audit trail of what the agent asked and received.

### 9.2 Drawbacks

- Adds a layer between the agent and the database that can slow down very latency sensitive workloads.
- A poorly designed access scope can still be too permissive or in the opposite direction too restrictive to be useful.
- Complex analytical questions may need queries beyond what a simple validator can safely allow.

### 9.3 Trade-offs

Read only access is safest but limits the agent to answering questions not taking action. Write scoped access is more powerful but requires much more careful validation and testing. Most teams start read only against a replica and only add scoped writes for specific well understood workflows.

### 9.4 Common mistakes

- Connecting the server with a full admin database user instead of a scoped least privilege one.
- Skipping a row limit and letting a single query return an entire table.
- Pointing the server at the primary production database instead of a read replica for read heavy workloads.
- Relying only on a keyword check such as startswith select. A WITH clause or a database function can still write so the database user itself must be read only.

---

## 10. Best Practices

### 10.1 Industry standards

The common standard is read only access against a replica by default with an explicit allow list of tables and statement types and a hard row limit on every query.

### 10.2 Optimization techniques

Reuse connections through a pool rather than opening one per query and add indexes on columns the agent is likely to filter or sort by often since agent generated queries can be less predictable than hand tuned application queries.

### 10.3 Performance recommendations

Set a query timeout so a slow or accidentally expensive statement cannot hang the connection pool and monitor average query latency separately for agent traffic versus regular application traffic.

---

## 11. Real Company Usage

### 11.1 Google MCP Toolbox for Databases

Google’s open source MCP Toolbox for Databases lets teams define tools in a YAML file as named parameterized SQL statements for Postgres MySQL Cloud SQL AlloyDB Spanner BigQuery and more. The agent fills in parameters but never writes free form SQL which is the strictest form of access scope.

### 11.2 Supabase

The official Supabase MCP server can be started in read only mode and scoped to a single project. In read only mode queries run as a read only Postgres user so the limit is enforced by the database not by the agent.

### 11.3 MongoDB

MongoDB publishes an official MCP server for MongoDB and Atlas with a read only option that disables create update and delete tools. It shows the same pattern for a document database.

### 11.4 Amazon Web Services

The AWS Labs MCP servers on GitHub include servers for Aurora PostgreSQL and MySQL and DynamoDB. They are designed to run with scoped IAM credentials so permissions are controlled through AWS rather than in the agent prompt.

### 11.5 Microsoft

Microsoft’s Azure MCP Server includes tools for Azure databases such as Cosmos DB and Azure Database for PostgreSQL. Access is governed by the caller’s Azure identity and role assignments.

### 11.6 A cautionary reference server

The early reference Postgres server from the MCP project ran each query inside a read only transaction. It has since been archived and security researchers showed that sending several statements in one call could end that transaction and run writes. The lesson is the one from section 7: enforce read only with database permissions not only in server code.

### 11.7 Production architecture

Across these products the shared pattern is a controlled query layer between any AI system and the real database. It is read only by default scoped to specific tables or predefined queries backed by database level permissions and logged for review which is exactly what a database MCP server provides.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small read only database MCP server against a sample SQLite database of orders and customers then connect it to an agent and ask questions like how many orders are pending.

### 12.2 Step-by-step implementation

1. Create a SQLite database with an orders table and a customers table and add sample rows.
2. Implement run_query and get_schema following the code implementation section above rejecting anything that is not a select.
3. Register the tools on an MCPServer from the MCP Python SDK covered in the previous module and start it over stdio.
4. Connect an agent host to the server and ask it a question that requires joining orders and customers.
5. Confirm the agent used get_schema before writing its query and that the row limit is respected.

### 12.3 Production-ready approach

For production connect against a read replica with a dedicated read only database user add a query timeout and row limit and log every query with the requesting agent identity for audit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a statement type check that only looks at the first word of a query. It misses writes hidden inside a WITH clause and on some drivers several statements separated by semicolons. Parse the SQL when you need table level rules and always back the check with a read only database user so a validator bug cannot turn into data loss.

### 13.2 Debugging techniques

Log the raw statement the validation decision and the execution time for every call during development so a rejected or slow query is easy to trace back to its source.

### 13.3 Monitoring

Monitor query latency row counts returned and rejection rate. A rising rejection rate can mean the agent is confused about what is allowed or that someone is probing the boundaries of the access scope.

### 13.4 Logging

Log every executed query its result size and the calling agent identity and keep these logs long enough to support a security review if a data issue is ever reported.

### 13.5 Security

Use a least privilege database user prefer read replicas and consider parameterized query support for any scoped write use cases to avoid injection issues even though the agent is generating the statement rather than an end user.

### 13.6 Cost optimization

Row limits and query timeouts double as cost controls since a single unbounded query against a large table can be far more expensive than a model call. Cache frequent schema lookups instead of hitting the database for get_schema on every call.

---

## 14. Summary

### 14.1 Key takeaways

- A database server exposes scoped validated query access as MCP tools instead of a raw database connection.
- Read only access against a replica with an allow list of tables and a row limit is the safe default.
- The next lesson covers the GitHub server exposing repositories issues and pull requests as MCP tools.

### 14.2 Important points to remember

- Always validate statement type and target tables before executing never trust the agent to only ask for what is allowed.
- Use a least privilege database user and enforce row limits and query timeouts.
- The next lesson covers the GitHub server applying the same scoped access idea to source code and collaboration data.

### 14.3 Quick revision

The database server gives an agent scoped validated query access run_query and get_schema typically read only against a replica with a row limit and full logging. The next lesson covers the GitHub server exposing repos issues and pull requests as MCP tools.

![A stadium shape for this lesson on the database server pointing to a circle for the next lesson on the GitHub server](../images/database-server/1785839937993-666206199.png)

*This lesson covered the database server. The next lesson moves to the GitHub server covering repos issues and pull requests.*

