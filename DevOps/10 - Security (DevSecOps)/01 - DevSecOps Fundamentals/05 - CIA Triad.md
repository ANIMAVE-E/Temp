# CIA Triad

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cia-triad

Yuvan was the only DevOps engineer at a diagnostics lab startup in Pune. The company had 38 collection centres, about 1.4 lakh patients and a web portal where people downloaded their blood test reports as PDFs. In one bad quarter, three things went wrong. First, during a sales demo someone switched off *Block Public Access* on the S3 bucket holding the reports, and for six hours anyone with a link could open any patient's PDF. Second, a release tarball on the internal file server was overwritten by an older build, and for two hours 380 reports went out with outdated reference ranges. Third, the single PostgreSQL instance in one availability zone went down on a Saturday morning, and 2,100 home collection bookings failed over three hours.

The CTO called a meeting and asked a simple question: "Which of these were security incidents?" Yuvan said only the first one, because nobody had been hacked in the other two. The CTO shook their head. "All three. Patients saw wrong numbers, and patients could not book. That is security too." Yuvan went home that evening and read about a three letter model that security teams have used for decades. It changed the way Yuvan looked at every alert.

![Map of this topic. A black header box reads CIA Triad and points to six parts. Confidentiality, who can read it. Integrity, is it still correct. Availability, is it there when needed. Trade offs, when they pull apart. Security at work, Yuvan's three incidents. Interview questions, what they really ask.](../images/security-devsecops-cia-triad/1796023757368-517493249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the CIA Triad Is

> 💡 **In one line**
> 
> The CIA Triad is a model that says information is secure only when three properties hold together: Confidentiality (only authorised people can read it), Integrity (it is accurate and not changed without authorisation) and Availability (authorised people can use it when they need it).

CIA here has nothing to do with the American agency. It is a checklist for thinking. Whenever you design a system, review a pull request or handle an incident, you ask three questions about the data involved: who can see it, can anyone change it without us knowing, and will it be there when people need it?

The model is old but still the base of modern standards. The ISO/IEC 27000 family of standards, which includes ISO/IEC 27001, defines information security as preserving these three properties, and India's Digital Personal Data Protection Act expects companies to protect personal data against breaches, which covers unauthorised access, change and loss. When an auditor or interviewer asks about security fundamentals, this is where the conversation starts.

> A server that leaks data, a database that quietly corrupts data and a site that is down all fail the same test. They are just failing different corners of it.

---

## 2. The Three Properties Side by Side

Each corner of the triad protects against a different kind of harm, and each has its own controls.

![A black box at the top reads Patient lab reports, the asset you protect. It points to three yellow boxes in a row: Confidentiality, who can read it. Integrity, is it still correct. Availability, can people reach it. Below each yellow box is a white controls box: for confidentiality, IAM, encryption and TLS. For integrity, hashes, signatures and reviews. For availability, replicas, backups and Multi AZ.](../images/security-devsecops-cia-triad/1796023758639-813008796.png)

*Every asset gets all three questions, and every question has its own family of controls.*

| Property | The question it asks | Typical attack or failure | Common DevOps controls |
|---|---|---|---|
| Confidentiality | Can only the right people read this? | Public bucket, leaked API key, sniffed traffic | IAM policies, encryption at rest, TLS, secrets managers |
| Integrity | Is this exactly what it should be? | Tampered artifact, SQL injection, silent config edit | Checksums, signed commits and images, code review, audit logs |
| Availability | Can people use this right now? | DDoS, single point of failure, deleted database | Replicas, load balancers, Multi AZ, backups, rate limits |

Availability failures are often not attacks at all. A full disk, an expired certificate or a bad deploy can take a service down as well as a botnet can. The triad does not care about the cause. It cares about the harm.

---

## 3. Confidentiality in Practice

Confidentiality means data is readable only by people and systems that are allowed to read it. The main tools are access control and encryption. Access control decides who gets in. Encryption makes the data useless to anyone who gets around the access control.

#### Lock the bucket down

Yuvan's first leak came from one switch. These AWS CLI commands check and enforce the S3 Block Public Access setting on a bucket. They need valid AWS credentials, so run them only in your own account.

```bash
aws s3api put-public-access-block \
  --bucket lab-reports-prod \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api get-public-access-block --bucket lab-reports-prod
```

*The first command turns on all four protections. The second reads them back.*

When all four are on, the read back looks like this:

```plaintext
{
    "PublicAccessBlockConfiguration": {
        "BlockPublicAcls": true,
        "IgnorePublicAcls": true,
        "BlockPublicPolicy": true,
        "RestrictPublicBuckets": true
    }
}
```

New S3 buckets have Block Public Access on by default, so a public bucket today usually means someone turned it off on purpose. That is why Yuvan later added the same setting at the account level, so a single bucket change cannot expose data.

#### Check encryption in transit

```bash
openssl s_client -connect reports.example.com:443 -servername reports.example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -enddate
```

*Connects over TLS, then prints who the certificate was issued to and when it expires.*

```plaintext
subject=CN = reports.example.com
notAfter=Feb 12 09:14:03 2027 GMT
```

If that command fails or shows an expired date, data is either travelling in plain text or browsers will refuse the site. One is a confidentiality problem, the other quickly becomes an availability problem.

---

## 4. Integrity in Practice

Integrity means data and software are exactly what they are supposed to be, and any change is authorised and traceable. The core tool is a cryptographic hash. A hash like SHA 256 turns a file into a fixed length fingerprint. Change one byte and the fingerprint changes completely.

![Top row, left to right: CI builds reports-api-2.4.1.tar.gz. sha256sum writes the .sha256 file. Store both, the artifact and its hash. Bottom row: the server downloads and runs sha256sum -c, shown in yellow. If it prints OK, the deploy goes ahead, shown in black. If it prints FAILED, stop and investigate, shown in grey.](../images/security-devsecops-cia-triad/1796023760177-581947058.png)

*The hash is created once at build time and checked again on every server before deploy.*

```bash
sha256sum reports-api-2.4.1.tar.gz > reports-api-2.4.1.tar.gz.sha256
sha256sum -c reports-api-2.4.1.tar.gz.sha256
```

*The first line runs in CI. The second runs on the server before the deploy.*

On a Linux server with GNU coreutils, a good file prints this:

```plaintext
reports-api-2.4.1.tar.gz: OK
```

If someone has replaced or damaged the file, the check fails and returns a non zero exit code, which stops a deploy script that uses `set -e`:

```plaintext
reports-api-2.4.1.tar.gz: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

A plain hash proves the file did not change after the hash was made. It does not prove who made it, because an attacker who can replace the file may also replace the hash. That is why mature teams also **sign** artifacts and container images with tools like GPG or Sigstore cosign, and sign Git commits. Integrity also covers data inside the database: foreign keys, transactions and audit tables that record who changed which row.

---

## 5. Availability in Practice

Availability means authorised users can reach the system and its data when they need them. The enemy is any single point of failure. If one server, one zone or one database can take the whole service down, availability is weak no matter how good the encryption is.

On Kubernetes, availability starts with more than one replica spread across zones, a readiness probe so traffic only reaches healthy pods, and a PodDisruptionBudget so node maintenance never drains every pod at once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports-api
  namespace: reports
spec:
  replicas: 3
  selector:
    matchLabels:
      app: reports-api
  template:
    metadata:
      labels:
        app: reports-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: reports-api
      containers:
        - name: api
          image: registry.example.com/reports-api:2.4.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: reports-api-pdb
  namespace: reports
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: reports-api
```

*Three replicas spread across zones, a readiness probe on /healthz and a budget that keeps at least two pods running during voluntary disruptions.*

For the database, Yuvan's Saturday outage came from a single instance. On Amazon RDS you can check whether Multi AZ and automated backups are on:

```bash
aws rds describe-db-instances --db-instance-identifier labs-prod \
  --query "DBInstances[0].[MultiAZ,BackupRetentionPeriod]"
```

```plaintext
[
    true,
    7
]
```

That output means a standby copy exists in another zone and automated backups are kept for 7 days. Backups protect availability and integrity together: if data is deleted or corrupted, you can restore to a point before the damage.

> **Note**
> 
> A backup you have never restored is a hope, not a control. Test a restore at least once a quarter and time it, because that time is your real recovery figure.

---

## 6. When the Three Pull Against Each Other

The properties often compete. Strong security work is about choosing the balance on purpose, not maximising one corner.

| Decision | Helps | Can hurt | Sensible balance |
|---|---|---|---|
| Require MFA and VPN for every admin action | Confidentiality | Availability during an outage at 3 AM | Keep MFA, add a tested break glass account |
| Copy data to three regions | Availability | Confidentiality, more places to leak from | Encrypt every copy with keys you control |
| Block deploys until every check passes | Integrity | Availability when a hotfix is urgent | Fast required checks, slow ones run after |
| Lock accounts after 5 failed logins | Confidentiality | Availability, attackers can lock real users out | Rate limit and add CAPTCHA instead of hard locks |
| Log every request in full | Integrity and audit | Confidentiality if logs hold patient data | Mask personal data before logs are stored |

A hospital system may accept slightly weaker availability for stronger confidentiality, while a trading platform may lean the other way. Knowing which corner matters most is the real skill.

---

## 7. Yuvan's Incidents, Fixed Properly

With the triad in mind, Yuvan sorted the quarter's three incidents and fixed each at the root instead of patching symptoms.

1. **Classify:** the public bucket broke confidentiality, the overwritten tarball broke integrity and the single database broke availability.
2. **Confidentiality:** turn on S3 Block Public Access at the account level, encrypt the bucket with an AWS KMS key and serve reports through short lived pre signed URLs.
3. **Integrity:** make CI publish a `.sha256` file with every artifact, verify it with `sha256sum -c` before deploy and make the artifact store write once so old versions cannot overwrite new ones.
4. **Availability:** convert the database to Multi AZ, keep 7 days of automated backups and run three API replicas with a PodDisruptionBudget.
5. **Detect:** alert on any S3 public access change through AWS Config, on checksum failures in the deploy log and on health check failures from outside the network.
6. **Prove it:** run a restore drill and a zone failover test, and record the real recovery times.

> 💡 **What changed**
> 
> Before, Yuvan treated security as "stop hackers". After, every design review had three lines in the checklist: who can read this, how would we know if it changed, and what happens if it disappears. The next quarter had a zone outage in ap-south-1, and the portal stayed up because the database failed over in about two minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: an outage or corrupted record is a security failure even with no attacker involved.
- Reality: encryption protects confidentiality, but it does nothing for availability or for changes made by an authorised account.
- Reality: the right balance depends on the system, and the three properties often compete.
- Reality: the triad applies to code, pipelines and logs, not only to databases.

**❌ Cons**

- Myth: security only means keeping attackers out.
- Myth: if data is encrypted, it is fully secure.
- Myth: you should maximise all three properties for every system.
- Myth: the CIA Triad is only about customer data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Thinking only about confidentiality | Outages and bad data are never treated as security work | Ask all three questions in every review |
| Storing the hash next to the file with no signature | An attacker replaces both and the check still passes | Sign artifacts or store hashes in a separate trusted place |
| Running one database instance to save money | One zone failure takes the whole product down | Use Multi AZ or a tested replica for anything customer facing |
| Never testing restores | Backups turn out to be empty or too slow | Run a timed restore drill every quarter |
| Logging full request bodies | Passwords and personal data end up in log storage | Mask or drop sensitive fields before logging |

---

## 10. Interview Questions on This Topic

The triad is a favourite opener for DevSecOps and cloud security interviews because it shows whether you think beyond firewalls.

| Question | What a strong answer includes |
|---|---|
| What is the CIA Triad? | Confidentiality, integrity, availability, each with a one line definition and a control |
| Give a DevOps example of an integrity control | Checksums or signed images verified before deploy, signed commits, audit logs |
| Is a DDoS attack a confidentiality issue? | No, it targets availability; controls are CDN, WAF, rate limits, autoscaling |
| How can two properties conflict? | A concrete trade off like MFA versus emergency access, with how you balanced it |
| How does encryption relate to the triad? | It mainly protects confidentiality; signatures and MACs support integrity |

#### A weak answer and a strong one

> CIA means confidentiality, integrity and availability. It means keeping data safe from hackers.

> The CIA Triad says data is secure only when confidentiality, integrity and availability all hold. In my last role a public S3 bucket was a confidentiality failure, so we enforced Block Public Access at the account level. We protected integrity by verifying SHA 256 checksums before every deploy, and availability by moving the database to Multi AZ. The three can conflict, so for admin access we kept MFA but added a tested break glass account for outages.

The strong answer defines all three, gives a real control for each and shows awareness of trade offs. That is what separates someone who memorised the acronym from someone who uses it.

---

## 11. Try This Today

Do a small CIA review of something you already run, using only free tools. It takes about 30 minutes.

- **Pick an asset:** a personal project, a free tier S3 bucket or a GitHub repository.
- **Confidentiality:** check who has access. For a bucket, run `aws s3api get-public-access-block`. For a repo, open Settings and list collaborators and deploy keys.
- **Integrity:** create any file, run `sha256sum` on it, change one character and run `sha256sum -c` to watch it fail.
- **Availability:** list every single point of failure: one server, one region, one person who knows the password.
- **Write it down:** a three row table with one improvement per property, then make at least one of them today.

---

## 12. Key Takeaways

- The CIA Triad stands for Confidentiality, Integrity and Availability, and data is secure only when all three hold.
- Confidentiality uses access control and encryption, such as IAM, S3 Block Public Access, KMS and TLS.
- Integrity uses hashes, signatures, reviews and audit logs, such as `sha256sum -c` before deploy.
- Availability removes single points of failure with replicas, Multi AZ databases and tested backups.
- The three properties often compete, so choose the balance per system on purpose.
- Next up is **Defense in Depth**, which shows how to stack several layers of controls so one failure never exposes everything.
