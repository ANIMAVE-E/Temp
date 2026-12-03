# Principle of Least Privilege

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/principle-of-least-privilege

A small fintech company in Hubli offers invoice financing to traders across North Karnataka. Its invoice upload service needed to save files in one S3 bucket. A developer was in a hurry so he gave the service an AWS key with administrator rights. It worked first time and nobody went back to change it.

Two years later a contractor pushed a test script to a public GitHub repository. The script contained that key. Bots scan GitHub for keys all day and one found it within 12 minutes. The attacker listed all 40 buckets and downloaded 3 lakh documents with PAN and bank details. Then they started 60 large GPU servers to mine cryptocurrency. The company woke up to a bill of about ₹38 lakh and a data breach it had to report.

The key only ever needed to write to one bucket. If it had been limited to that one task the leak would have exposed almost nothing. The attacker could only have added files to one folder.

The company rebuilt its access around a simple rule. Every person and service gets only the access it needs for its job and only for as long as it needs it. Long lived keys were replaced with short lived roles. Engineers ask for production access when they need it and it expires on its own.

![A leaked key with admin rights reaches all 40 buckets and all databases and can delete servers while a leaked key with one task can only write to the invoices bucket and everything else is denied](../images/principle-of-least-privilege/overview.png)

*A narrow key limits the damage of a leak*

This topic explains **least privilege**. You will learn what it means and why access tends to grow over time. You will also learn how to apply it to people and services and cloud resources and databases. Finally you will see how temporary access works and how to review and remove access that nobody uses.

---

## 1. What Is Least Privilege?

The principle of least privilege says that every user and program should have only the access it needs to do its job and nothing more. Jerome Saltzer and Michael Schroeder wrote it down as a design principle in 1975. It is one of the oldest ideas in computer security and still one of the most useful.

The idea has three parts. Give the **fewest permissions** that work. Give them to the **narrowest set of resources**. Give them for the **shortest time** possible.

> 💡 **Think of Keys in a Hotel**
> 
> A hotel guest gets a card that opens one room for the days of the stay. The housekeeping staff get cards that open the rooms on their floor during their shift. Only the manager has a master key and it is kept in a safe.
> 
> If a guest loses a card a thief can open one room and only until checkout. Nobody would think of giving every guest a master key just because it is easier to make.
> 
> **Least privilege is that hotel card system. Each key opens only what its holder needs and only while they need it.**

---

## 2. Why It Matters

Least privilege does not stop a break in. It limits what the intruder can do once inside. Security teams call this the **blast radius**.

| Threat | How Least Privilege Helps |
|---|---|
| Leaked credentials | The key opens only one small area |
| Bugs in code | A buggy service cannot delete data it was never allowed to touch |
| Insider misuse | Staff can see only data needed for their work |
| Malware on a laptop | It inherits only the limited rights of that user |
| Mistakes | A wrong command cannot drop a production table |
| Moving deeper | An attacker cannot jump from one system to another easily |

Most serious breaches are not one clever trick. They are a small foothold followed by moving through systems that trusted each other too much. Least privilege breaks that chain at every step.

---

## 3. Why Access Keeps Growing

Few teams decide to give too much access. It happens slowly.

- **Speed:** admin rights make an error go away so the deadline is met.
- **Unknown needs:** nobody knows exactly which permissions a service uses.
- **Role changes:** people move teams and keep their old access.
- **Shared accounts:** one login used by many people gathers everyone's rights.
- **Wildcards:** a policy that says all actions on all resources is easy to write.
- **No cleanup:** access is granted in a minute and never reviewed.

This slow growth is called **privilege creep**. A person who has been at a company for five years often has access from every team they ever worked with. The fix is to make narrow access the easy default and to remove unused access on a schedule.

---

## 4. Applying It at Every Layer

Least privilege is not one setting. It applies everywhere that access exists.

![Six layers of least privilege from people with roles and approvals to services with one identity each to cloud with narrow IAM policies and then databases with separate logins and networks with only needed paths and containers with no root and no extra powers](../images/principle-of-least-privilege/layers.png)

*Least privilege applies at every layer of a system*

### 4.1 People

- **Role based access:** grant rights to roles such as support agent and not to individuals. The **RBAC** topic explains the model.
- **Separate admin accounts:** daily work runs on a normal account and admin work on another.
- **No shared logins:** each person has their own identity so actions can be traced.
- **Remove on exit:** an employee who leaves loses all access the same day.

### 4.2 Services

Each service gets its own identity and its own permissions. The invoice service can write invoices. The report service can read them. Neither can delete the database. In Kubernetes give each workload its own service account and never use the default one with broad rights.

### 4.3 Cloud Permissions

Cloud IAM policies have three parts. Who can act and which actions and on which resources. Narrow each one.

| Policy | Risk |
|---|---|
| Allow every action on every resource | Full account takeover if leaked |
| Allow all S3 actions on all buckets | Any bucket can be read or deleted |
| Allow PutObject on the invoices bucket | Only new invoice files can be written |
| Allow PutObject on invoices for one prefix with conditions | Narrowest and safest |

Conditions add more limits. A policy can require requests to come from inside your network or to use encryption. Tools such as AWS IAM Access Analyzer suggest narrow policies by looking at what a role actually used.

### 4.4 Databases

- Each service has its own database login.
- The app login can read and write rows but cannot drop tables or change schemas.
- Migrations run with a separate login used only by the deploy pipeline.
- Analysts use read replicas with views that hide sensitive columns.

### 4.5 Network and Containers

Allow only the network paths a service needs. The invoice service talks to its database and to S3 and to no other system. Containers should run as a non root user with a read only file system and no extra Linux capabilities. If an attacker breaks into such a container they find very little to work with. The **Zero Trust Architecture** topic covers network rules further.

---

## 5. Temporary Access

Standing access is access that exists all the time whether it is used or not. Most production access is needed only a few hours a month. **Just in time access** grants it when needed and removes it automatically.

![An engineer asks the access gateway for read access for ticket 4521 and a manager approves access for one hour then the gateway creates a temporary read only database login valid until 4 PM and the engineer runs the query through the gateway which records it and at 4 PM the login is removed](../images/principle-of-least-privilege/jit.png)

*Temporary access appears on request and disappears on its own*

- **Request with a reason:** link access to a ticket or incident.
- **Approve:** a manager or on call lead approves risky access.
- **Expire:** access ends after a set time such as one hour.
- **Record:** sessions and queries go into an audit log.
- **Break glass:** a sealed emergency account exists for outages and every use triggers an alert.

Short lived credentials help the same way. Cloud roles hand out tokens that last minutes or hours instead of keys that last years. A leaked token soon stops working. The **Token Rotation and Revocation** and **Secrets Management** topics explain how.

---

## 6. Finding the Right Permissions

The hardest part is knowing which permissions a service really needs.

1. **Start with nothing:** deny every action at first.
2. **Add as needed:** grant each permission when a real failure shows it is required.
3. **Learn from logs:** cloud audit logs such as CloudTrail show which actions were really used.
4. **Generate a policy:** tools can build a narrow policy from those logs.
5. **Test in staging:** run the full flow with the narrow policy before production.

Starting narrow is far easier than shrinking later. Removing a permission from a running service risks breaking something nobody remembered. So new services should begin with deny all.

---

## 7. Reviewing and Removing Access

Access must be checked regularly or it will grow again.

| Practice | How Often | What It Finds |
|---|---|---|
| Access review by managers | Every quarter | People with access they no longer need |
| Unused permission report | Every month | Rights that were never used in 90 days |
| Stale key scan | Every week | Keys older than 90 days or never used |
| Joiner and leaver checks | On every change | Old access after moving teams or leaving |
| Secret scanning in code | On every push | Keys committed by mistake |

GitHub secret scanning and tools such as gitleaks catch keys before they reach a public repository. That alone would have saved the Hubli company. The **Audit Logging** topic explains how to record access so that reviews have evidence.

---

## 8. Balancing Safety and Speed

Too much restriction slows teams down and pushes them to find shortcuts. People then share passwords or copy production data to their laptops. The aim is narrow access that is easy to get when truly needed.

- Make the request process fast with clear approvers.
- Allow broad access in development and test accounts.
- Keep production and customer data tightly controlled.
- Use templates so teams do not write policies from scratch.
- Explain the reason so people see it as protection and not distrust.

---

## 9. A Worked Example

Here is the Hubli company before and after.

> 💡 **Dry Run**
> 
> - **Before:** 1 admin key used by 6 services and 14 engineers with standing production access.
> - **Leak:** the key was found in 12 minutes. 3 lakh documents were copied and 60 GPU servers ran for about 20 hours.
> - **Cost:** about ₹38 lakh in cloud charges plus legal work and lost customers.
> - **After:** each of 6 services has its own role. The invoice role can only write to one bucket prefix.
> - **Same leak replayed:** the attacker can add files to one folder. Listing buckets and starting servers are denied.
> - **Keys:** long lived keys fall from 23 to 0. Services use roles with tokens that last 1 hour.
> - **Engineers:** standing production access falls from 14 people to 2 on call engineers. Others request 1 hour access.
> - **Requests:** about 30 requests a month and each is approved in about 5 minutes.
> - **Cleanup:** the first review removed 412 unused permissions.

| Measure | Before | After |
|---|---|---|
| Long lived keys | 23 | 0 |
| Rights of a leaked service key | Whole account | One bucket prefix |
| Standing production access | 14 people | 2 people |
| Damage from the same leak | About ₹38 lakh and 3 lakh documents | A few unwanted files |
| Unused permissions | Unknown | Reviewed monthly |

---

## 10. Real World Examples

Public incidents and practices show the value of narrow access.

| Case | Lesson |
|---|---|
| Capital One in 2019 | An over broad role on a server let an attacker read many S3 buckets |
| Uber in 2016 | Cloud keys in a code repository led to a large data breach |
| Google BeyondCorp | Access is granted per request based on identity and device |
| AWS IAM Access Analyzer | Generates narrow policies from real usage |
| Netflix ConsoleMe | Lets engineers request temporary cloud access through a simple tool |

---

## 11. Common Mistakes

These mistakes undo least privilege quietly.

- **Admin rights to fix an error:** the quick fix becomes permanent.
- **Wildcard policies:** a star for actions and a star for resources.
- **Shared service accounts:** one leak exposes every service.
- **Long lived keys:** a leaked key works for years.
- **Standing production access for everyone:** every laptop becomes a doorway.
- **No reviews:** privilege creep continues forever.
- **Containers running as root:** a break in gains full control of the container.
- **Blocking all access in development:** people work around the rules.

---

## 12. Questions Interviewers Ask

These questions come up in security and cloud design rounds.

- **What is the principle of least privilege?** Give each user and program only the access it needs and nothing more.
- **Why does it matter?** It limits the damage of leaked keys and bugs and insiders.
- **What is privilege creep?** Access that keeps growing as people change roles and nobody removes it.
- **What is just in time access?** Access granted on request with approval that expires automatically.
- **How do you find the permissions a service needs?** Start with none and learn from audit logs.
- **Why prefer short lived credentials?** A leaked token stops working soon.
- **What is break glass access?** A sealed emergency account whose use triggers alerts.
- **How do you keep access small over time?** Regular reviews and unused permission reports.

> **Golden Rule**
> 
> Assume every key will leak one day. Make sure that on that day it opens as little as possible and stops working soon after.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Only the access needed and nothing more |
| Three limits | Fewest rights and narrowest resources and shortest time |
| Goal | Small blast radius |
| Privilege creep | Access that only grows |
| People | Roles and separate admin accounts |
| Services | One identity each |
| Cloud | Narrow actions and resources and conditions |
| Database | Separate logins and no drop rights |
| Containers | Non root and read only |
| Just in time | Request then approve then expire |
| Credentials | Short lived tokens |
| Reviews | Remove unused access regularly |
