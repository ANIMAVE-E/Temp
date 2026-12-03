# AWS 3-Tier Web Application

*DevOps Engineering Projects › intermediate*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-aws-3-tier-web-application

Imagine your app outgrew a single server. One EC2 instance running everything (your web server your backend code and your database all on one machine) is a single point of failure. If that one instance goes down everything goes down with it. If the database gets compromised the attacker already had a direct path to it. Nothing separated it from the internet facing part of your app.

A three tier architecture fixes both problems at once. The web tier is the only part directly reachable from the internet. The app tier sits in a private network only the web tier can reach. The database sits in an even more restricted private network only the app tier can reach. A breach of one tier does not automatically hand over the next tier.

In this project you will build this exact architecture by hand on AWS. You will create the network from scratch. You will wire three separate security boundaries together and prove real traffic can flow end to end through all three tiers. Every command and every console click is explained before you use it.

![A request passes through a load balancer into the web tier then the app tier before finally reaching the database tier](../images/devops-engineering-project-aws-3-tier-web-application/1787140983093-497971842.png)

*This layered path is what a real production web application looks like underneath.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A complete three tier AWS architecture. A public web tier behind a load balancer. A private app tier. A private multi availability zone database tier. Every layer separated by its own security group.- Design and build a VPC from scratch with public and private subnets
> - Set up an Internet Gateway and a NAT Gateway
> - Configure route tables that control exactly which traffic can go where
> - Layer four separate security groups so each tier only trusts the tier in front of it
> - Launch a bastion host as the only way in to your private network
> - Deploy a database tier using Multi-AZ RDS
> - Deploy an app tier in private subnets with no public IP at all
> - Deploy a web tier behind an Application Load Balancer
> - Wire all three tiers together into one real request path
> - Add an Auto Scaling Group so the web tier grows and shrinks with real load
> 

---

## 2. Prerequisites

- An AWS account with permission to create VPCs EC2 instances RDS databases and load balancers
- The AWS CLI installed and configured on your own laptop with valid credentials
- Basic comfort with a terminal and SSH
- A credit card on the AWS account since RDS and NAT Gateway are not part of the always free tier
- About 2 to 3 hours of free time to go through every step without rushing

> **Cost Awareness**
> 
> This project uses a NAT Gateway and a Multi-AZ RDS instance both billed hourly even at idle. Section 8 covers exactly how to remove everything when you are done to avoid an unexpected bill.

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch the AWS console. If you already design VPCs every day feel free to skip ahead to the architecture section.

### 3.1 What Is a VPC

A VPC is your own private slice of AWS networking completely isolated from every other AWS customer by default. Everything in this project (every subnet every instance and the database) lives inside one single VPC you create yourself.

Every AWS account already comes with one default VPC per region. This project deliberately builds a brand new one from scratch instead so you understand every single piece rather than inheriting settings AWS chose for you.

### 3.2 What Is a Subnet

A subnet is a smaller range of IP addresses carved out of your VPC's larger range. Every resource you launch such as an EC2 instance or an RDS database gets placed into exactly one subnet. That subnet is what determines whether it can be reached from the internet or not.

A subnet always lives entirely inside one single availability zone and can never span two. This is exactly why this project needs four separate subnets. Two per availability zone rather than just two.

### 3.3 What Is a Public Versus Private Subnet

A public subnet has a direct route to the internet through an Internet Gateway. A private subnet has no such route. Nothing about a subnet is public or private by name alone. Section 3.6 covers exactly what decides this: which route table is attached to it.

### 3.4 What Is an Internet Gateway

An Internet Gateway is the one single door between your entire VPC and the public internet. Only subnets whose route table explicitly points at this gateway can send or receive internet traffic at all.

A VPC can only ever have one Internet Gateway attached at a time. Removing an application's public access entirely can be done in one single action just by detaching this one resource.

### 3.5 What Is a NAT Gateway

A NAT Gateway lets an instance in a private subnet reach out to the internet for something like a software update without ever being reachable from the internet itself. Traffic can leave through it. Nothing unsolicited can come in through it.

A NAT Gateway is a managed AWS resource rather than something you configure by hand on an EC2 instance. Earlier self managed NAT instances required you to patch and maintain a whole separate server just to provide this one function.

### 3.6 What Is a Route Table

A route table is a list of rules deciding where traffic leaving a subnet goes. A public subnet's route table sends internet bound traffic to the Internet Gateway. A private subnet's route table instead sends that same traffic to a NAT Gateway.

### 3.7 What Is an Availability Zone

An availability zone is one physically separate data center location inside an AWS region. Spreading resources across two availability zones means a single data center failure does not take your entire application down with it.

AWS deliberately does not guarantee that us-east-1a maps to the exact same physical location for every account. This spreads load evenly across its real data centers behind the scenes.

### 3.8 What Is a Security Group

A security group is a virtual firewall attached directly to an individual resource rather than to a whole subnet. It only allows traffic explicitly permitted by its rules. By default it starts by denying everything.

A security group is stateful. A response to an allowed inbound request is automatically allowed back out without needing a matching outbound rule written by hand. The older network ACL feature instead requires both directions configured explicitly.

### 3.9 What Is a Bastion Host

A bastion host is a single small server sitting in a public subnet whose only job is letting an administrator SSH in and then jump onward into the private subnets. It is the one deliberate narrow doorway into an otherwise fully private network.

A bastion host should run nothing else. Installing an actual application on the same instance that guards access to your private network defeats the entire purpose of keeping it minimal and easy to audit.

### 3.10 What Is an Application Load Balancer

An Application Load Balancer sits in front of the web tier accepting every incoming request and spreading it across multiple healthy instances. It also gives visitors one stable address to reach even as individual instances get added or removed underneath it.

An older option called a Classic Load Balancer still exists on AWS for legacy reasons. An Application Load Balancer is the current recommended choice for HTTP and HTTPS traffic since it understands request paths and headers rather than only raw TCP connections.

### 3.11 What Is a Target Group

A target group is the list of instances a load balancer sends traffic to. It also carries the health check that decides whether each one is currently allowed to receive that traffic.

A single target group can belong to more than one load balancer at once. This project keeps a strict one to one relationship between three-tier-alb and web-tier-tg for clarity.

### 3.12 What Is a Three Tier Architecture

A three tier architecture splits an application into a web tier handling requests an app tier running business logic and a database tier storing data. Each one is isolated in its own network layer with its own security boundary.

This exact pattern scales conceptually well beyond three tiers too. A caching layer between the app and database tiers or a separate search tier are both common additions to the same underlying idea once an application grows large enough to need them.

### 3.13 What Is RDS

RDS is AWS's managed relational database service. It handles patching backups and failover for you. This removes the need to install and maintain a database engine by hand the way earlier projects installed one directly on an EC2 instance.

RDS supports several database engines beyond MySQL including PostgreSQL and SQL Server. The Multi-AZ and subnet group concepts in this project apply identically no matter which engine you choose.

### 3.14 What Is Multi-AZ for RDS

A Multi-AZ RDS instance keeps a live standby copy of your database running in a second availability zone at all times. If the primary fails AWS automatically promotes that standby with no manual intervention needed.

The standby replica in a Multi-AZ setup is never used for read queries by default. It exists purely for failover. A separate feature called a read replica is what you would add if the real goal were spreading read traffic across more than one database instance.

### 3.15 What Is an Auto Scaling Group

An Auto Scaling Group automatically launches new instances when load increases and terminates extra ones when load drops. It keeps the web tier sized to actual demand instead of a fixed guess made once at launch time.

Scaling policies can react to more than raw CPU. A target tracking policy based on request count per target is often a better fit for a web tier whose bottleneck is really request handling rather than CPU cycles.

### 3.16 What Is Sudo

Installing software and editing system files on every instance in this project still needs administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.17 What Is an Elastic IP

An Elastic IP is a fixed public IPv4 address you own until you release it. The NAT Gateway in this project uses one so its outbound address never changes even if the underlying gateway resource is recreated.

> **Unused Elastic IPs Cost Money**
> 
> AWS charges for an Elastic IP that is allocated but not actively attached to a running resource. Step 8's cleanup specifically releases the one created in step 4 to avoid this exact charge.

### 3.18 What Is a Launch Template

A launch template captures every setting an EC2 instance needs to start. That includes its AMI its instance type its security groups and its startup script saved as one reusable definition. An Auto Scaling Group uses this template to launch identical new instances automatically instead of you configuring each one by hand.

A launch template is versioned. Updating the app to a newer AMI later creates a new template version without disturbing instances already running from the previous one. This lets a rollout happen gradually rather than all at once.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> A request enters through the Internet Gateway and reaches the Application Load Balancer. The load balancer forwards it to a web tier instance in a public subnet. That web tier instance forwards it onward to an app tier instance sitting in a private subnet. The app tier queries the database tier which lives in an even more restricted private subnet reachable only from the app tier.

![A request flows from the internet gateway through the load balancer into the web tier then the app tier then the database](../images/devops-engineering-project-aws-3-tier-web-application/1787140983439-681101509.png)

*This is the exact path every request takes through the full architecture.*

### 4.1 Why Three Tiers Instead of One Server

Splitting responsibility across tiers means a compromise of the web tier does not hand an attacker direct access to your data. It also means each tier can scale independently. The web tier under heavy traffic often needs more capacity than the database sitting behind it.

| Single Server | Three Tier Architecture |
|---|---|
| One compromise exposes everything | A breach of one tier is contained by the next tier's security group |
| Everything scales together or not at all | Each tier scales independently based on its own load |
| One failure takes the whole app down | A web tier instance failing does not touch the database |
| Simple to set up initially | Reflects how production systems are really built |

### 4.2 How Traffic Flows Through Each Security Boundary

Each security group only trusts the security group directly in front of it in the chain. It never trusts the raw internet and never a tier two steps removed. The database security group only ever allows traffic from the app tier's security group specifically. It never trusts the web tier and never trusts the internet at all.

![Traffic passes through the ALB security group then the web tier security group then the app tier security group before reaching the database security group](../images/devops-engineering-project-aws-3-tier-web-application/1787140983715-643665045.png)

*Each layer here only trusts the one immediately before it.*

### 4.3 Why the Database Tier Has No Direct Internet Access

The database subnet's route table has no path to the Internet Gateway and no path to the NAT Gateway at all. Even if every security group rule were somehow misconfigured the network itself still has no route out to or in from the public internet.

### 4.4 Why the App Tier Has No Public IP At All

An instance without a public IP address is not reachable from the internet under any circumstance regardless of what its security group allows. This is a stronger guarantee than a security group rule alone. A security group can be misconfigured by a person but a missing public IP cannot be worked around from outside the network.

---

## 5. Step by Step Implementation

### Step 1: Create the VPC

Open the VPC console and create a new VPC with a large enough address range to hold every subnet this project needs.

Take a moment to plan every subnet's address range before creating anything. Resizing a VPC's CIDR block after resources already depend on it is far more disruptive than getting the plan right up front.

1. Open the VPC console and click Create VPC
2. Choose VPC only
3. Name it three-tier-vpc
4. Set the IPv4 CIDR block to 10.0.0.0/16
5. Leave everything else as default and click Create VPC

A /16 CIDR block provides over 65000 addresses far more than this project needs. It leaves comfortable room to add more subnets later without redesigning the whole network.

> 💡 **Verify**
> 
> The VPC list should show three-tier-vpc with a state of Available.

### Step 2: Create Public and Private Subnets

Create four subnets total two public and two private spread across two availability zones for the redundancy covered in section 3.7.

| Name | CIDR Block | Availability Zone | Type |
|---|---|---|---|
| public-subnet-1 | 10.0.1.0/24 | us-east-1a | Public |
| public-subnet-2 | 10.0.2.0/24 | us-east-1b | Public |
| private-subnet-1 | 10.0.11.0/24 | us-east-1a | Private |
| private-subnet-2 | 10.0.12.0/24 | us-east-1b | Private |

1. In the VPC console click Subnets then Create subnet
2. Select three-tier-vpc as the VPC
3. Add all four subnets from the table above one at a time using their exact name CIDR block and availability zone
4. Click Create subnet once all four rows are filled in

> 💡 **Verify**
> 
> The subnet list should show all four subnets with a state of Available. Two per availability zone.

![One VPC contains two public subnets and two private subnets spread across two availability zones](../images/devops-engineering-project-aws-3-tier-web-application/1787140983573-12437680.png)

*This is the exact layout the table above just created.*

### Step 3: Create and Attach an Internet Gateway

1. In the VPC console click Internet gateways then Create internet gateway
2. Name it three-tier-igw and click Create internet gateway
3. Select it then click Actions and Attach to VPC
4. Choose three-tier-vpc and click Attach internet gateway

> 💡 **Verify**
> 
> The internet gateway's state should show Attached with three-tier-vpc listed as its VPC.

### Step 4: Create a NAT Gateway

A NAT Gateway needs to live inside a public subnet since it needs its own route to the Internet Gateway to function.

1. In the VPC console click NAT gateways then Create NAT gateway
2. Name it three-tier-nat
3. Select public-subnet-1 as its subnet
4. Click Allocate Elastic IP to give it a fixed public address
5. Click Create NAT gateway

> **Billing Starts Here**
> 
> A NAT Gateway is billed per hour from the moment it is created regardless of how much traffic passes through it. This is one of the two resources section 8's cleanup specifically calls out.

Consider this the natural moment to double check your AWS account has budget alerts configured. This project's very next steps introduce the two most expensive resources it uses.

> 💡 **Verify**
> 
> The NAT gateway's state should show Available after a few minutes.

### Step 5: Configure Route Tables

Create two separate route tables. One directs traffic to the Internet Gateway and one directs traffic to the NAT Gateway. This ties back to the concept from section 3.6.

1. Create a route table named public-rt associated with three-tier-vpc
2. Add a route with destination 0.0.0.0/0 targeting the Internet Gateway
3. Associate public-rt with both public-subnet-1 and public-subnet-2
4. Create a second route table named private-rt associated with three-tier-vpc
5. Add a route with destination 0.0.0.0/0 targeting the NAT Gateway
6. Associate private-rt with both private-subnet-1 and private-subnet-2

![A public subnet routes internet bound traffic to the Internet Gateway while a private subnet routes it through the NAT Gateway instead](../images/devops-engineering-project-aws-3-tier-web-application/1787140983660-94339098.png)

*This route table assignment is exactly what makes a subnet public or private in practice.*

> 💡 **Verify**
> 
> Each subnet's Route table tab should show the correct table attached. That means public-rt for the two public subnets and private-rt for the two private subnets.

### Step 6: Create Security Groups for Each Tier

Create four separate security groups one per tier each only trusting the one immediately before it. This ties back to the concept from section 3.8.

Notice none of these four rules ever reference 0.0.0.0/0 except the very first one for alb-sg. Every other tier only ever trusts a named security group as its source and never a raw IP range.

| Security Group | Inbound Rule | Source |
|---|---|---|
| alb-sg | HTTP 80 | 0.0.0.0/0 |
| web-sg | HTTP 80 | alb-sg |
| app-sg | TCP 4000 | web-sg |
| db-sg | MySQL 3306 | app-sg |

1. In the EC2 console click Security Groups then Create security group
2. Create all four groups from the table above one at a time using their exact name and inbound rule
3. For each group also add an inbound rule allowing SSH on port 22 from your own bastion security group where relevant

### Step 7: Launch a Bastion Host

Launch a small EC2 instance into a public subnet whose only job is being the one entry point into the private network. This ties back to the concept from section 3.9.

1. Launch a t2.micro Ubuntu 22.04 instance named bastion-host
2. Place it in public-subnet-1
3. Attach a security group allowing SSH on port 22 from your own IP address only
4. Assign it a public IP address
5. Launch it with a fresh key pair named bastion-key

> 💡 **Verify**
> 
> ssh -i bastion-key.pem ubuntu@ should connect successfully.

### Step 8: Connect Through the Bastion to a Private Instance

SSH agent forwarding lets you jump from the bastion into a private instance without ever copying your private key onto the bastion itself. Copying the key there would defeat the entire point of keeping it isolated.

Without the -A flag on the first hop the bastion would have no key at all to use for the second hop. The connection to the private instance would fail immediately with a permission denied error.

```bash
ssh-add bastion-key.pem
ssh -A ubuntu@<bastion-public-ip>
```

From inside the bastion's own shell SSH onward into a private instance using that same forwarded key.

```bash
ssh ubuntu@<private-instance-ip>
```

![An admin connects to the public bastion host first then jumps onward into a private instance using the forwarded key](../images/devops-engineering-project-aws-3-tier-web-application/1787140983769-2216427.png)

*This two hop pattern is exactly what keeps your private key off the bastion server itself.*

### Step 9: Create an RDS Subnet Group

RDS needs to know which private subnets it is allowed to place database instances into.

1. In the RDS console click Subnet groups then Create DB subnet group
2. Name it three-tier-db-subnet-group
3. Select three-tier-vpc
4. Add both private-subnet-1 and private-subnet-2
5. Click Create

### Step 10: Launch a Multi-AZ RDS Instance

Launch the actual database. This ties back to the concepts from sections 3.13 and 3.14.

1. In the RDS console click Create database
2. Choose MySQL as the engine
3. Choose the Multi-AZ deployment option
4. Set the DB instance identifier to three-tier-db
5. Select three-tier-db-subnet-group as its subnet group
6. Select db-sg as its security group
7. Set Public access to No
8. Set a master username and a strong master password
9. Click Create database

> **This Takes Time**
> 
> A Multi-AZ RDS instance typically takes 10 to 15 minutes to reach the Available state. It is provisioning a live standby copy in a second availability zone at the same time.

Use this waiting period productively by moving ahead to launch the app tier instances in step 11. They do not depend on the database being ready yet. They only need to be able to reach it once it is.

> 💡 **Verify**
> 
> The database's status should eventually show Available with Multi-AZ listed as Yes.

### Step 11: Launch App Tier EC2 Instances

Launch two instances into the two private subnets one per availability zone.

1. Launch a t2.micro Ubuntu 22.04 instance named app-tier-1 in private-subnet-1
2. Launch a second identical instance named app-tier-2 in private-subnet-2
3. Attach app-sg to both instances
4. Do not assign either instance a public IP address
5. Use the same key pair as the bastion host so agent forwarding from step 8 works for both

> 💡 **Verify**
> 
> Both instances should show a state of Running with no public IPv4 address listed in the console.

### Step 12: Deploy the Backend App on the App Tier

Connect through the bastion to each app tier instance and deploy a simple Node.js app the same way earlier projects did.

A real production app would read its database connection string from an environment variable rather than hardcoding the RDS endpoint directly in source code. This is the exact same lesson the Application Logging project applied to secrets.

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install nodejs -y
mkdir ~/app && cd ~/app
npm init -y
npm install express mysql2
```

```javascript
const express = require('express');
const app = express();
const PORT = 4000;

app.get('/health', (req, res) => {
  res.status(200).send('App tier healthy');
});

app.listen(PORT, () => {
  console.log(`App tier running on port ${PORT}`);
});
```

```bash
sudo npm install -g pm2
pm2 start app.js --name apptier
```

Repeat this exact deployment on both app-tier-1 and app-tier-2 so either instance can serve a request.

### Step 13: Connect the App Tier to RDS

Confirm the app tier can reach the database over the network before writing any real queries.

```bash
sudo apt install mysql-client -y
mysql -h <rds-endpoint> -u admin -p
```

> 💡 **Verify**
> 
> This should prompt for a password and then drop into a MySQL prompt. This confirms db-sg's rule allowing traffic from app-sg is working correctly.

### Step 14: Launch Web Tier EC2 Instances

Launch two instances into the two public subnets one per availability zone.

1. Launch a t2.micro Ubuntu 22.04 instance named web-tier-1 in public-subnet-1
2. Launch a second identical instance named web-tier-2 in public-subnet-2
3. Attach web-sg to both instances
4. Assign both instances a public IP address

### Step 15: Install Nginx as a Reverse Proxy on the Web Tier

Point the web tier at the app tier using the exact reverse proxy pattern covered in the Nginx Reverse Proxy Setup project.

This is the same proxy_pass pattern from the dedicated Nginx Reverse Proxy Setup project just pointed at a private IP address instead of localhost. The app tier now lives on a completely separate instance.

```bash
sudo apt update
sudo apt install nginx -y
```

```nginx
server {
    listen 80;

    location / {
        proxy_pass http://<app-tier-private-ip>:4000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

Repeat this on both web-tier-1 and web-tier-2. Point web-tier-1 at app-tier-1's private IP and web-tier-2 at app-tier-2's private IP to keep each availability zone self contained.

### Step 16: Create a Target Group for the Web Tier

1. In the EC2 console click Target Groups then Create target group
2. Choose Instances as the target type
3. Name it web-tier-tg
4. Set the protocol to HTTP on port 80
5. Set the health check path to /health
6. Register both web-tier-1 and web-tier-2 as targets

![The load balancer only routes traffic to a target that its health check currently reports as healthy](../images/devops-engineering-project-aws-3-tier-web-application/1787140983824-685730224.png)

*This is exactly what the /health path configured above enables.*

### Step 17: Create an Application Load Balancer

1. In the EC2 console click Load Balancers then Create Load Balancer
2. Choose Application Load Balancer
3. Name it three-tier-alb
4. Set it as internet facing
5. Select both public-subnet-1 and public-subnet-2
6. Attach alb-sg as its security group
7. Set the listener to forward HTTP traffic on port 80 to web-tier-tg
8. Click Create load balancer

> 💡 **Verify**
> 
> The load balancer's state should show Active after a couple of minutes.

### Step 18: Test the Full Request Flow End to End

Visit the load balancer's own DNS name in a browser. You will find it on its details page in the console.

```bash
curl http://<load-balancer-dns-name>/health
```

> 💡 **Verify**
> 
> You should see App tier healthy in the response. This proves a request just traveled through the load balancer the web tier and the app tier successfully.

![A request flows through the internet gateway the load balancer the web tier the app tier and finally the database before a response returns](../images/devops-engineering-project-aws-3-tier-web-application/1787140983990-478708121.png)

*Every piece built across this project chained together into one working path.*

### Step 19: Set Up an Auto Scaling Group for the Web Tier

Turn the two manually launched web tier instances into a properly managed Auto Scaling Group. This ties back to the concept from section 3.15.

1. Create a launch template using web-tier-1 as its source. It captures its AMI security group and user data
2. In the EC2 console click Auto Scaling Groups then Create Auto Scaling group
3. Name it web-tier-asg and select the launch template just created
4. Select both public-subnet-1 and public-subnet-2
5. Attach it to the existing web-tier-tg target group
6. Set the desired minimum and maximum capacity to 2 4 and 6

### Step 20: Test Auto Scaling by Simulating Load

Confirm the group reacts to real load instead of only trusting the configuration.

A load test against a real load balancer generates real traffic charges and real CPU load on live EC2 instances unlike testing against a single local server. Keep the test duration short and stop it once you have confirmed a new instance launched.

```bash
sudo apt install apache2-utils -y
ab -n 100000 -c 200 http://<load-balancer-dns-name>/
```

> 💡 **Verify**
> 
> Watch the Auto Scaling Group's Activity tab. A CPU based scaling policy should launch additional instances once average CPU crosses its configured threshold.

### Step 21: Confirm Multi-AZ Failover Behavior

Understand what happens automatically if the primary database instance ever fails. This ties back to the concept from section 3.14.

![If the primary RDS instance fails the standby in the second availability zone is promoted automatically and the app tier reconnects](../images/devops-engineering-project-aws-3-tier-web-application/1787140983930-967587480.png)

*This failover happens without any manual action from you.*

AWS updates the database's DNS endpoint to point at the newly promoted standby automatically. This is exactly why the app tier's connection string never needs to change during a real failover.

### Step 22: Review the Outbound Only Nature of the NAT Gateway

Confirm the private subnets cannot be reached from the internet despite having outbound access. This ties back to the concept from section 3.5.

![A private instance can reach the internet through the NAT Gateway but an inbound connection from the internet has no path back in](../images/devops-engineering-project-aws-3-tier-web-application/1787140983877-294459569.png)

*This one way behavior is the entire point of using a NAT Gateway instead of a public IP.*

### Step 23: Tag Every Resource for Cost Tracking

A project spanning a VPC subnets EC2 instances an RDS database and a load balancer produces a lot of separate line items on a bill. A consistent tag makes them easy to find and group together.

```bash
aws ec2 create-tags --resources <resource-id> --tags Key=Project,Value=three-tier-app
```

Apply this same Project tag to every resource created across this entire project. That means the VPC the subnets both EC2 tiers the load balancer and the RDS instance so AWS Cost Explorer can show you exactly what this project costs as one group.

### Step 24: Enable Automated RDS Backups

A Multi-AZ RDS instance protects against a hardware failure but not against someone accidentally deleting real data. Automated backups protect against that separately.

1. Open the RDS instance's Modify page
2. Confirm Backup retention period is set to at least 7 days
3. Confirm a daily backup window is configured
4. Click Continue then Apply immediately

> 💡 **Verify**
> 
> The database's Maintenance and backups tab should show a backup retention period greater than zero and a recent automated snapshot listed.

### Step 25: Add a CloudWatch Alarm for the Load Balancer

Watching a dashboard by hand does not scale. A CloudWatch alarm can notify you automatically the moment something looks wrong.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name high-5xx-errors \
  --metric-name HTTPCode_ELB_5XX_Count \
  --namespace AWS/ApplicationELB \
  --statistic Sum \
  --period 60 \
  --threshold 10 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 1
```

This alarm fires the moment the load balancer itself reports more than 10 server errors within a single minute. It catches a widespread failure far faster than a human refreshing a dashboard would.

### Step 26: Verify Database Credentials Are Not Hardcoded

Confirm the app tier's database connection reads its credentials from an environment variable rather than a value typed directly into app.js.

This exact same .env pattern was covered in depth in the Application Logging and Log Rotation project's redaction step. It applies here to a real database credential instead of a demonstration password field.

```bash
cat ~/app/.env
```

> 💡 **Verify**
> 
> The RDS username and password should exist only inside this .env file and never appear as a plain string inside app.js itself when you search it.

### Step 27: Confirm the Bastion Has No Access to the Database Directly

The bastion host's own security group was never given a rule allowing it into db-sg. This confirms it is only ever a stepping stone into the app tier and not a direct path to the database.

```bash
mysql -h <rds-endpoint> -u admin -p
```

> 💡 **Verify**
> 
> Running this command from inside the bastion itself rather than from the app tier should time out completely. This proves the database only trusts app-sg and not the bastion's own security group.

---

## 6. Testing the Full Setup

Work through this checklist right after step 22 while every resource is still fresh in your mind. A gap discovered here is far easier to fix than one discovered days later after the exact configuration has been forgotten.

Before calling this project done run through every check below in order. This is exactly how a real three tier deployment gets verified before it is considered production ready.

- The load balancer's DNS name responds successfully in a browser
- curl against the /health path returns App tier healthy
- Neither app tier instance nor the database has a public IP address
- SSH access to a private instance only works through the bastion host
- The RDS instance shows Multi-AZ as Yes and a status of Available
- The Auto Scaling Group shows at least two healthy instances registered in the target group
- Simulated load triggers the Auto Scaling Group to launch additional instances

```bash
curl -I http://<load-balancer-dns-name>
```

> 💡 **Verify**
> 
> This should return status 200. This confirms the entire chain from the load balancer through both private tiers is working end to end.

---

## 7. Troubleshooting Common Issues

Every issue below traces back to a specific security group route table or subnet setting from sections 5 and 6. Working backward from the symptom to the exact rule that is missing is faster than rebuilding a piece from scratch.

1. Web tier instance times out trying to reach the app tier. Confirm app-sg's inbound rule references web-sg as its source and not a raw IP address that may have changed.
2. App tier cannot connect to RDS at all. Confirm db-sg's inbound rule references app-sg specifically and that the RDS instance's Public access setting is set to No. A Yes value here would use a completely different network path.
3. Load balancer shows every target as unhealthy. Confirm the health check path in the target group matches a route that really exists and returns a 200 status. A typo in the path is the most common cause.
4. Cannot SSH into a private instance even through the bastion. Confirm ssh-add ran successfully on your own laptop before connecting. Confirm the -A flag was included in the first SSH hop to the bastion.
5. NAT Gateway costs more than expected. A NAT Gateway bills separately for both the hours it runs and the data it processes. Confirm nothing unexpected like a large software download is routing through it repeatedly.
6. Auto Scaling Group never launches new instances under load. Confirm a scaling policy is attached to the group. Creating the group alone does not automatically add one.

---

## 8. Cleaning Up

This project's resources bill continuously until deleted. Remove them in this exact order since several depend on each other.

1. Delete the Auto Scaling Group first. This terminates its managed instances automatically
2. Delete the Application Load Balancer
3. Delete the target group
4. Terminate the bastion host and any manually launched instances still running
5. Delete the RDS instance. Uncheck any final snapshot option if you do not need one
6. Delete the NAT Gateway
7. Release the Elastic IP that was allocated to the NAT Gateway
8. Delete the VPC itself. This removes the subnets route tables and security groups together

> **Billing Reminder**
> 
> The NAT Gateway and the Multi-AZ RDS instance are the two most expensive pieces of this project if left running. Confirm both are deleted in the console after following the steps above.

> **Double Check the Region**
> 
> Confirm you are viewing the exact same AWS region every resource was created in before concluding cleanup is complete. A resource in a different region will not show up in a console view scoped to the wrong one.

---

## 9. What You Learned

This project is deliberately the most network heavy one in the entire catalog so far. Every concept here reappears in later projects covering Terraform Kubernetes and multi environment setups. Time spent understanding it fully pays off repeatedly.

This project covered a real production shaped architecture rather than a simplified toy version of one.

- How to design a VPC with public and private subnets from scratch
- How route tables determine whether a subnet is public or private
- How to layer security groups so each tier only trusts the one in front of it
- How a bastion host provides one narrow controlled entry point into a private network
- How a NAT Gateway allows outbound only internet access for private instances
- How Multi-AZ RDS provides automatic database failover
- How an Application Load Balancer and target group route traffic to healthy instances only
- How an Auto Scaling Group grows and shrinks the web tier based on real load

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Recreate this exact same architecture using Terraform instead of the console. This is covered in the Infrastructure Provisioning with Terraform project
- Add Auto Scaling to the app tier as well as the web tier
- Replace the manually deployed app tier with containers running on ECS Fargate
- Add a Multi-Environment DevOps Setup so this architecture exists separately for staging and production
