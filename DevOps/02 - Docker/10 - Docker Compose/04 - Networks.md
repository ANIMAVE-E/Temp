# Networks

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-networks

Rehan was a DevOps engineer at a healthtech startup in Hyderabad that ran appointment booking for 40 clinics. The staging environment lived on a single EC2 instance: nginx as a reverse proxy, a Node.js API and PostgreSQL, all in one Compose project. It worked, so nobody looked closely at it.

Then a security review came back with a finding in red. From inside the nginx container, the reviewer had opened a direct connection to Postgres on port 5432. If anyone ever broke into the proxy, the patient database was one hop away. The same week, Rehan's teammate started a separate Compose project for Prometheus and Grafana and spent 45 minutes wondering why Prometheus kept failing with *no such host* when it tried to scrape `api:3000`. Two problems, one root cause: nobody had thought about Compose **networks**.

![Map of this topic. A black header node, Compose Networks, points to six parts. The default network, every project gets one. Joining two projects, external networks. Custom networks, frontend and backend. Drivers and modes, bridge, host, none and overlay. Isolation, internal networks and aliases. Interview questions, what they really ask.](../images/docker-networks/1796023147620-405745647.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Compose Network Is

> 💡 **In one line**
> 
> A Compose network is a Docker network that Compose creates for a project, and every service attached to it can reach the others by service name through Docker's built in DNS, while services that share no network cannot reach each other at all.

A Docker network is a virtual switch on the host. Containers plugged into the same switch get private IP addresses on the same subnet and can talk freely. Containers on different switches cannot, unless one of them is plugged into both.

Compose adds two conveniences on top. It creates and removes the networks for you with the project, and it registers each service name in Docker's embedded DNS server, which every container reaches at `127.0.0.11`. That is why an API can use `db:5432` instead of an IP address that changes every time the container is recreated.

> Networks decide who can talk to whom. Ports decide who outside Docker can get in.

---

## 2. The Default Network You Get for Free

If a Compose file says nothing about networks, Compose creates one bridge network called `project_default` and attaches every service to it. Rehan's original file looked like this.

```yaml
name: medibook

services:
  proxy:
    image: nginx:1.27-alpine
    ports:
      - "80:80"
  api:
    build: ./api
    environment:
      DATABASE_URL: postgres://medibook:medibook@db:5432/medibook
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: medibook
      POSTGRES_PASSWORD: medibook
      POSTGRES_DB: medibook
```

*No networks key anywhere, so all three services land on medibook_default.*

```bash
docker compose up -d
docker network ls
```

*List networks after the project starts.*

On an Ubuntu 24.04 EC2 instance the output looks like this; IDs will differ.

```plaintext
NETWORK ID     NAME               DRIVER    SCOPE
5c2d8f1a9b3e   bridge             bridge    local
a81f3c7d2e40   host               host      local
3b7a90c4e1d8   medibook_default   bridge    local
0d9e6b1f7c25   none               null      local
```

The first, second and fourth rows come with Docker itself. `medibook_default` is the one Compose made. It is convenient, and for a laptop that is often enough. The catch is the one the security review found: on a single flat network, *every* service can reach *every* other service, including the proxy reaching the database.

---

## 3. Custom Networks and Isolation

You fix that by declaring your own networks at the top level and attaching each service only to the networks it needs. Here is the file Rehan ended up with.

```yaml
name: medibook

services:
  proxy:
    image: nginx:1.27-alpine
    ports:
      - "80:80"
    networks:
      - frontend

  api:
    build: ./api
    environment:
      DATABASE_URL: postgres://medibook:medibook@db:5432/medibook
    networks:
      - frontend
      - backend
      - observability

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: medibook
      POSTGRES_PASSWORD: medibook
      POSTGRES_DB: medibook
    networks:
      backend:
        aliases:
          - database
    volumes:
      - dbdata:/var/lib/postgresql/data

networks:
  frontend:
  backend:
    internal: true
  observability:
    name: observability
    external: true

volumes:
  dbdata:
```

*Three networks with three different jobs. The api service is the only bridge between them.*

- **frontend:** proxy and api. The proxy can forward requests to `api:3000`.
- **backend:** api and db. Marked `internal: true`, so containers on it get no route to the internet through this network.
- **observability:** an existing network shared with another project, covered in section 5.

![Network isolation as a top to bottom chain. Users, shown in black, reach host port 80. That goes to the proxy, which is on the frontend network only. The proxy forwards to the api, shown in yellow, which is on both frontend and backend. The api reaches the db, which is on the backend network only and that network is internal. A dotted line with a cross from proxy to db is labelled no shared network.](../images/docker-networks/1796023148431-552402465.png)

*The proxy and the database share no network, so there is no path between them.*

> **Note**
> 
> Once a service lists any `networks:`, it is attached only to those. It is no longer on `project_default` unless you list `default` too. This surprises people when they add one custom network to a single service and it suddenly cannot reach the rest.

A database on an internal network needs no `ports:` entry at all. The API reaches it on the container port through the shared network. Publishing a port is only for traffic coming from outside Docker.

---

## 4. Inspecting and Testing What Can Reach What

Never trust a diagram you have not tested. These commands show who is on a network and whether a name resolves.

```bash
docker network inspect medibook_backend --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}'
```

*List containers on the backend network with their addresses.*

```plaintext
medibook-api-1 172.19.0.3/16
medibook-db-1 172.19.0.2/16
```

```bash
docker compose exec api getent hosts db database
docker compose exec proxy nc -zv -w 2 db 5432
```

*The api resolves db and its alias. The proxy should not even find the name.*

On Rehan's staging server the two commands print this; addresses will differ on yours.

```plaintext
172.19.0.2      db
172.19.0.2      database
nc: bad address 'db'
```

The last line is exactly what the security review wanted to see. The proxy is not on any network where `db` exists, so Docker's DNS has nothing to return and there is no route either.

#### Aliases

The `aliases` key gives a service extra DNS names on one specific network. Rehan added `database` because an older reporting script used that hostname. Aliases are per network, so `database` resolves only for containers on `backend`.

---

## 5. Connecting Two Compose Projects

Each Compose project gets its own networks, named with its project prefix. So the monitoring project, with its own `monitoring_default`, cannot see `api` in `medibook_default`. That was the teammate's 45 minute mystery.

The clean fix is a network that belongs to neither project. You create it once, then both files mark it `external: true`, which tells Compose to attach to it but never create or delete it.

```bash
docker network create observability
```

*Run once on the host, before either project starts.*

```yaml
name: monitoring

services:
  prometheus:
    image: prom/prometheus:v3.5.0
    ports:
      - "127.0.0.1:9090:9090"
    networks:
      - observability

networks:
  observability:
    name: observability
    external: true
```

*The monitoring project joins the same shared network. Its scrape config can now target api:3000.*

![Connecting two projects. Across the top are three nodes: a black node, docker network create observability, run once; a white node, the medibook project, whose api joins it; and a white node, the monitoring project, whose prometheus joins it. All three point to the yellow node, network observability, external to both projects. That points to a black node, Prometheus scrapes api:3000/metrics.](../images/docker-networks/1796023149341-712341351.png)

*A shared external network lets services from two projects find each other by name.*

If the network does not exist when you run `docker compose up`, Compose stops with an error saying the external network could not be found. That is a feature: it fails loudly instead of quietly creating a new, empty network.

> 💡 **Least connection**
> 
> Attach each service to the fewest networks it needs. The proxy needs the API, the API needs the database, Prometheus needs the API. Nothing else needs anything else, so nothing else should be connected.

---

## 6. Network Drivers and Modes

Compose networks use the `bridge` driver by default, which is right for almost every single host setup. The other options exist for special cases.

| Driver or mode | What it does | When to use it |
|---|---|---|
| bridge (default) | Private virtual network on one host with DNS between containers | Almost every Compose project |
| network_mode: host | Container shares the host's network stack, no isolation, ports not mapped | Rare performance or tooling needs on Linux |
| network_mode: none | Only a loopback interface, no network at all | Batch jobs that must never talk to anything |
| overlay | Network that spans several Docker hosts | Docker Swarm services, not plain Compose on one host |
| macvlan | Gives a container its own MAC and IP on the physical LAN | Legacy apps that must look like a real machine |

`network_mode` is a service level key and cannot be combined with `networks:` on the same service. A service in host mode also ignores `ports:`, because it already listens directly on the host.

---

## 7. Rehan's Fix, Step by Step

1. **Map the real traffic:** users to proxy, proxy to api, api to db, Prometheus to api. Nothing else.
2. **Declare networks for each hop:** frontend, backend and a shared observability network.
3. **Attach services narrowly:** proxy on frontend, db on backend, api on all three.
4. **Make backend internal:** the database has no reason to reach the internet.
5. **Remove the published database port:** no `5432:5432` on the host at all.
6. **Test both ways:** `getent` from api must resolve db, and `nc` from proxy must fail.

The follow up review closed the finding the same day. Prometheus scraped `api:3000/metrics` on the first try, and the 45 minute mystery became a five line change. Rehan copied the same layout to the production Compose file, where it still runs today.

---

## 8. Common Myths

**✅ Pros**

- Reality: services on one flat network can all reach each other, so a default network is not isolation.
- Reality: links are legacy; service names already resolve through Docker DNS.
- Reality: two Compose projects are isolated by default and need a shared external network.
- Reality: internal: true blocks traffic to and from outside, so published ports on it do nothing useful.

**❌ Cons**

- Myth: containers in Compose are isolated from each other unless you open ports.
- Myth: you need the links key so one service can find another.
- Myth: all containers on one host can see each other by name.
- Myth: you can publish a port from a service that is only on an internal network.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding one custom network to one service | That service leaves the default network and loses its neighbours | List default too, or move all services to custom networks |
| Keeping everything on the default network in production | A compromised proxy can reach the database | Split frontend and backend networks |
| Publishing the database port to reach it from the API | Database is exposed on the host for no reason | Use the service name and container port |
| Hard coding container IP addresses | IPs change when containers are recreated | Use service names or aliases |
| Expecting another project to see your services | no such host errors across projects | Create a shared network and mark it external |
| Using network_mode: host to fix DNS problems | You lose isolation and port mapping | Fix the network attachment instead |

---

## 10. Interview Questions on This Topic

Networking questions separate people who have only run `docker compose up` from people who have run Compose in production.

| Question | What a strong answer includes |
|---|---|
| What network does Compose create by default? | project_default, bridge driver, every service attached, DNS by service name |
| How do you stop the proxy reaching the database? | Separate frontend and backend networks; only api joins both |
| What does internal: true do? | No external connectivity for that network; good for databases |
| How do two Compose projects talk? | A pre created network marked external in both files |
| Ports vs networks? | Networks connect containers; ports publish to the host for outside traffic |

#### A weak answer and a strong one

> Compose puts containers in a network so they can talk, and you open ports to let them connect.

> Compose creates a project_default bridge network and Docker DNS resolves service names, so containers talk on container ports without publishing anything. For isolation I declare a frontend network for the proxy and api and an internal backend network for api and db. In my last role a security review found the proxy could reach Postgres; after the split, nc from the proxy could not even resolve the db name.

The strong answer separates networks from ports, gives a concrete layout and proves it with a test.

---

## 11. Try This Today

Free with Docker Desktop or Docker Engine, about 20 minutes.

- **Build the layout:** three services, `proxy` (`nginx:1.27-alpine`), `api` (`nginx:1.27-alpine` as a stand in) and `db` (`redis:7-alpine`), on frontend and backend networks as in section 3.
- **Check:** `docker compose config` and then `docker compose up -d`.
- **Prove isolation:** `docker compose exec proxy nslookup db` should fail, while `docker compose exec api nslookup db` should succeed.
- **Inspect:** `docker network ls` and `docker network inspect` on both project networks.
- **Clean up:** `docker compose down`, which also removes the networks it created.

---

## 12. Key Takeaways

- Every Compose project gets a `project_default` bridge network with DNS by service name.
- A flat network lets every service reach every other; split networks to isolate.
- A service on custom networks leaves the default network unless you list it.
- `internal: true` cuts a network off from the outside world, ideal for databases.
- Shared external networks connect two Compose projects without merging them.
- Next up is **Volumes**, which explains how Compose keeps data like your database files safe when containers are recreated.
