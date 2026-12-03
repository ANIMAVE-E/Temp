# Encryption in Transit

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-encryption-in-transit

Amaira was the only DevOps engineer at a health tech startup in Pune. Their lab report app served 40 diagnostic centres and about 3 lakh patients. A large hospital chain was ready to sign a contract worth ₹1.4 crore a year, on one condition: their security team had to review the platform first. The reviewer got access to a jump box inside the VPC, ran one packet capture on an app server, and within ten minutes had patient names, phone numbers and HbA1c results scrolling across the screen in plain text.

The report was short. HTTPS ended at the load balancer, and everything behind it was readable by anyone who could see the network. Amaira's first reply was "but it is all inside our private VPC". The reviewer answered with a list: a compromised pod, a traffic mirroring session, a contractor with jump box access. Any of them could read the same thing. Amaira sat down and counted every network hop the patient data took. There were seven. Only two were encrypted. The hospital gave the team 30 days.

![Map of this topic. A black header node, Encryption in Transit, points to six parts. What it protects, data on the move. Database and cache, sslmode and TLS ports. Every hop counts, from the edge to the database. Service to service, mTLS with a mesh. The load balancer, re-encrypt to pods. Interview questions, what they really ask.](../images/security-devsecops-encryption-in-transit/1796024552402-297365384.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Encryption in Transit Means

> 💡 **In one line**
> 
> Encryption in transit means data is encrypted while it moves between two systems, so anyone watching the network sees only unreadable bytes, and each side can check who is on the other end.

You met **encryption at rest** already: it protects data sitting on a disk or in a bucket. Encryption in transit protects data on the move, over the internet, inside a VPC, between pods on the same node, or between a server and its database. A good setup gives three guarantees together.

- **Confidentiality:** nobody in the middle can read the data.
- **Integrity:** nobody in the middle can change the data without the receiver noticing.
- **Authentication:** the client knows it reached the real server, and with mutual TLS the server also knows which client called it.

The workhorse is **TLS**, the protocol behind HTTPS. SSH protects admin sessions, and IPsec or WireGuard protect whole network links such as a site to site VPN. This lesson is about where to switch encryption on. The next one opens TLS itself.

> A private network is a place, not a security control. Treat every hop as if someone is listening.

---

## 2. Every Hop Is Its Own Connection

HTTPS in the browser protects exactly one connection: phone to load balancer. Each hop after that is a new TCP connection with its own settings. This was Amaira's map before any fix.

| Hop | What it should use | Amaira's setup before |
|---|---|---|
| Phone to load balancer | HTTPS, TLS 1.2 or 1.3 | Encrypted |
| Load balancer to app pods | HTTPS to the target | Plain HTTP on port 8080 |
| App to other services | Mutual TLS (mTLS) | Plain HTTP |
| App to PostgreSQL | TLS with certificate checks | ssl = off on the server |
| App to Redis | TLS on a TLS port | Plain on port 6379 |
| Primary to standby database | TLS for replication | Plain |
| Engineer to server | SSH | Encrypted |

Here is how the reviewer saw the problem. On a Linux app server, `tcpdump` captures packets and `-A` prints their contents as text. The output below is trimmed from an Ubuntu 24.04 node; header bytes are cut short.

```bash
sudo tcpdump -i any -A -s 0 -c 5 'tcp port 8080'
```

*Capture five packets on port 8080 and print the payload as ASCII.*

```plaintext
listening on any, link-type LINUX_SLL2 (Linux cooked v2), snapshot length 262144 bytes
10:42:17.311204 eth0  In  IP 10.0.1.34.41822 > 10.0.3.12.8080: Flags [P.], seq 1:291, ack 1, win 502, length 290: HTTP: POST /api/reports HTTP/1.1
E..J..@.?..t
...
POST /api/reports HTTP/1.1
Host: reports.internal
Content-Type: application/json

{"patient":"R. Kulkarni","phone":"98XXXXXX21","test":"HbA1c","result":"7.9"}
```

With TLS on that hop, the same capture shows random looking bytes and nothing else. Capture a hop and try to read it: that is the quickest test there is.

![The path patient data takes, from top to bottom. The patient's phone talks HTTPS on port 443 to the Application Load Balancer, highlighted in yellow, where TLS ends and the balancer re-encrypts. The load balancer sends HTTPS on port 8443 to the report service pods. The pods call other services over mTLS through sidecars, and connect to PostgreSQL and Redis over TLS with the certificate verified, shown in black as the final protected stop.](../images/security-devsecops-encryption-in-transit/1796024553793-81926309.png)

*After the fix, every arrow in this path carries encrypted traffic, not just the first one.*

---

## 3. The Load Balancer: HTTPS and Re-encryption

The load balancer is where most teams stop, so start there. Two things matter: the front listener should only accept modern TLS, and the connection to the targets should be encrypted too. This Terraform sets up an AWS Application Load Balancer that way.

```hcl
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.reports.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate.reports.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.reports.arn
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.reports.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_target_group" "reports" {
  name        = "reports-https"
  port        = 8443
  protocol    = "HTTPS"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    protocol = "HTTPS"
    path     = "/healthz"
  }
}
```

*Front door on 443 with a TLS 1.3 and 1.2 policy, port 80 only redirects, and the target group talks HTTPS to the pods on 8443.*

- **ssl_policy:** `ELBSecurityPolicy-TLS13-1-2-2021-06` allows TLS 1.3 and 1.2 only. Older TLS 1.0 and 1.1 are refused.
- **certificate_arn:** a certificate from AWS Certificate Manager (ACM). Public ACM certificates are free and renew automatically.
- **HTTP listener:** never serves content. It sends a 301 redirect to HTTPS.
- **Target group protocol HTTPS:** the ALB opens a fresh TLS connection to each pod. This is called *re-encryption* or end to end TLS.

> **Note**
> 
> An ALB does not verify the certificate on its targets, so a self signed or internal CA certificate on the pods works fine. The point of this hop is that the traffic is encrypted inside the VPC, not that the ALB checks identity.

---

## 4. The Database and Cache Connections

Databases negotiate TLS on their normal port. PostgreSQL stays on 5432 and upgrades the connection when both sides agree. On the server, two files decide what is allowed.

```plaintext
ssl = on
ssl_cert_file = '/etc/postgresql/16/main/server.crt'
ssl_key_file = '/etc/postgresql/16/main/server.key'
ssl_min_protocol_version = 'TLSv1.2'
```

*postgresql.conf: switch TLS on and refuse anything older than TLS 1.2.*

```plaintext
hostssl    reports  app  10.0.0.0/16  scram-sha-256
hostnossl  all      all  0.0.0.0/0    reject
```

*pg_hba.conf: the app may connect only over TLS, and any non TLS connection is rejected.*

The client side matters just as much. libpq, the library most PostgreSQL drivers use, has an `sslmode` setting, and its default is not safe enough.

| sslmode | Encrypts? | Checks the server certificate? |
|---|---|---|
| disable | No | No |
| prefer (the default) | If the server offers it, else falls back to plain | No |
| require | Yes, or fails | No |
| verify-ca | Yes | Signed by a trusted CA |
| verify-full | Yes | Trusted CA and the host name matches |

```plaintext
postgresql://app@db.internal:5432/reports?sslmode=verify-full&sslrootcert=/etc/ssl/certs/internal-ca.pem
```

*The connection string Amaira's app uses now.*

Before the server fix, a quick test from the app server with `psql` and `sslmode=require` showed the gap clearly.

```plaintext
psql: error: connection to server at "db.internal" (10.0.2.15), port 5432 failed: server does not support SSL, but SSL was required
```

After the fix, PostgreSQL itself can tell you which sessions are encrypted.

```bash
psql -h db.internal -U app -d reports -c "SELECT a.usename, s.ssl, s.version, s.cipher FROM pg_stat_ssl s JOIN pg_stat_activity a USING (pid) WHERE a.usename = 'app';"
```

```plaintext
 usename | ssl | version |         cipher
---------+-----+---------+------------------------
 app     | t   | TLSv1.3 | TLS_AES_256_GCM_SHA384
 app     | t   | TLSv1.3 | TLS_AES_256_GCM_SHA384
(2 rows)
```

Redis 6 and later support TLS when built with it. A common pattern is `tls-port 6380` with `port 0` in `redis.conf`, which turns the plain port off. Clients then connect with `redis-cli --tls --cacert ca.crt -h redis.internal -p 6380`. On Amazon ElastiCache, in-transit encryption is an option on the cluster, and on Amazon RDS for PostgreSQL the `rds.force_ssl` parameter makes the server refuse plain connections.

---

## 5. Service to Service: Mutual TLS

Inside Kubernetes, Amaira had six services calling each other over plain HTTP. Adding certificates to each app by hand would take weeks. A service mesh such as Istio or Linkerd does it for every pod: a sidecar proxy next to each app handles TLS, and both sides present certificates. That is **mutual TLS**, or mTLS. The caller proves who it is, not only the server.

![Mutual TLS through a service mesh, in two rows. First row: the order app sends plain HTTP to localhost, its Envoy sidecar, highlighted yellow, shows its certificate, and the network carries only encrypted bytes. Second row: a grey istiod node, which issues certificates for every sidecar, points with a dashed arrow to the receiving Envoy sidecar, also yellow, which checks the caller. The report app, in black, gets the request.](../images/security-devsecops-encryption-in-transit/1796024555137-744313824.png)

*The apps still speak plain HTTP to localhost. The sidecars encrypt everything that leaves the pod.*

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: istio-system
spec:
  mtls:
    mode: STRICT
```

*Applied in the Istio root namespace, this makes every meshed workload accept only mTLS traffic.*

Istio starts in `PERMISSIVE` mode, which accepts both plain and mTLS traffic so you can migrate one service at a time. Once every pod has a sidecar, switch to `STRICT`. Linkerd turns on mTLS automatically for traffic between meshed pods. Certificates are short lived and rotated by the mesh, so nobody has to remember an expiry date.

---

## 6. Enforcing It So Nobody Slips Back

Switching encryption on is half the job. The other half is making plain connections fail, so a new service or a hurried hotfix cannot quietly skip it. This S3 bucket policy denies any request that does not use TLS.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyPlainHttp",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::lab-reports-prod",
        "arn:aws:s3:::lab-reports-prod/*"
      ],
      "Condition": {
        "Bool": { "aws:SecureTransport": "false" }
      }
    }
  ]
}
```

*aws:SecureTransport is false when a request arrives over plain HTTP, so this Deny blocks it.*

For browsers, add an HSTS header so they refuse to use plain HTTP for your domain at all. In nginx that is `add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;`. Other clouds have similar switches: Azure Storage has *Secure transfer required*, and Cloud SQL on Google Cloud can be set to allow only SSL connections.

| Protocol | Typical use | Usual port |
|---|---|---|
| HTTPS (TLS) | Browsers, APIs, load balancer to targets | 443, or 8443 inside |
| mTLS | Service to service inside a cluster | Same port as the service |
| SSH | Admin access, Git over SSH | 22 |
| PostgreSQL or MySQL with TLS | App to database | 5432 or 3306 |
| WireGuard | Encrypted tunnel between networks | 51820 UDP by convention |
| IPsec | Site to site VPN to a data centre | UDP 500 and 4500 |

---

## 7. Amaira's Fix, Step by Step

1. **Map the hops:** list every connection patient data takes, including replication and backups.
2. **Fix the edge:** TLS 1.3 policy on the ALB, port 80 redirecting, target group switched to HTTPS on 8443.
3. **Fix the database:** `ssl = on`, `hostnossl ... reject` in pg_hba.conf, and `sslmode=verify-full` in the app.
4. **Fix the cache:** Redis moved to a TLS port with the plain port disabled.
5. **Fix service to service:** Istio in PERMISSIVE mode, sidecars rolled out, then STRICT.
6. **Lock it in:** bucket policy denying plain HTTP, HSTS on the public domain.
7. **Prove it:** rerun the same tcpdump capture on every hop and check pg_stat_ssl.

It took 19 days. The reviewer ran the same capture again and saw only ciphertext. CPU on the app nodes went up by about 2%, because modern CPUs have AES instructions built in. The hospital signed the contract the following week.

> 💡 **What changed**
> 
> The data, the apps and the VPC stayed the same. Amaira stopped trusting the network and made every hop prove two things: that it is encrypted, and that the other side is who it claims to be.

---

## 8. Common Myths

**✅ Pros**

- Reality: traffic inside a VPC can be read by a compromised pod or a mirroring session, so it needs TLS too.
- Reality: HTTPS at the load balancer protects only the first hop.
- Reality: TLS cost on modern CPUs is small, usually a few percent.
- Reality: encrypting without checking the certificate still allows a man in the middle.

**❌ Cons**

- Myth: a private network is safe, so internal traffic can stay plain.
- Myth: once the site shows a padlock, all data is encrypted end to end.
- Myth: TLS everywhere will make the app noticeably slow.
- Myth: sslmode=require is as good as verify-full.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Terminating TLS at the load balancer only | Internal hops carry plaintext | Re-encrypt to targets or use mTLS |
| Leaving sslmode at prefer | Silently falls back to plain if TLS breaks | Use verify-full with a CA file |
| Keeping the plain Redis port open | Clients keep using 6379 without TLS | Set port 0 once TLS works |
| Jumping straight to STRICT mTLS | Pods without sidecars lose traffic | Start PERMISSIVE, then switch |
| Forgetting replication and backups | Full database copies travel in plain text | Turn on TLS for replication links |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Encryption at rest vs in transit? | Stored data on disk versus data moving between systems, and that you need both |
| Why encrypt inside a private VPC? | Insider access, compromised workloads, traffic mirroring, compliance |
| What does TLS termination at a load balancer mean? | TLS ends there; re-encrypt to targets or the inner hop is plain |
| What is mTLS? | Both sides present certificates, so the server knows the caller too |
| How do you prove a hop is encrypted? | Packet capture, pg_stat_ssl, openssl s_client, policies that deny plain |

#### A weak answer and a strong one

> We use HTTPS on our website, so our data is encrypted in transit.

> HTTPS covers only the hop to the load balancer. I list every hop and encrypt each one: HTTPS from the ALB to targets, mTLS between services through Istio in STRICT mode, and verify-full for PostgreSQL. Then I enforce it with pg_hba reject rules and an S3 policy on aws:SecureTransport, and I prove it with a packet capture.

The strong answer treats each hop separately, names real settings, and shows how the candidate would prove the result.

---

## 11. Try This Today

Spend 20 minutes seeing plaintext and ciphertext with your own eyes. Everything here is free on a Linux VM, WSL or a free tier instance with Docker installed.

- **Start PostgreSQL:** `docker run -d --name pg -e POSTGRES_PASSWORD=lab -p 5432:5432 postgres:16`. The official image ships with TLS off.
- **Test require:** `psql "host=localhost user=postgres sslmode=require"` and read the error.
- **Watch plaintext:** in another terminal run `sudo tcpdump -i lo -A 'tcp port 5432'` and run a query with `sslmode=disable`. Your SQL text is visible.
- **Check a public site:** `echo | openssl s_client -connect example.com:443 -brief` and note the protocol version and cipher.

---

## 12. Key Takeaways

- Encryption in transit protects data moving between systems, giving confidentiality, integrity and authentication.
- HTTPS at the edge covers one hop; every hop behind it needs its own encryption.
- Use HTTPS target groups on the load balancer, verify-full for PostgreSQL, and a TLS only port for Redis.
- A service mesh gives mTLS between services; start PERMISSIVE, end STRICT.
- Enforce it with deny rules and prove it with a packet capture.
- Next up is **TLS/SSL Basics**, which opens up the handshake, certificates and chains of trust that make all of this work.
