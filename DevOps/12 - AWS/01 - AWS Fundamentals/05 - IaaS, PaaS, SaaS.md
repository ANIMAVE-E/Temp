# IaaS, PaaS, SaaS

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iaas-paas-saas

Yuvan was the first backend engineer at an online test prep startup in Hyderabad, and by default also its only DevOps person. The mock test API, a Flask app, ran on three EC2 instances that Yuvan had set up by hand: Ubuntu, nginx, gunicorn, a Let's Encrypt certificate and a cron job for backups. A fourth VM ran a self hosted helpdesk for student complaints. Keeping all of it alive took about 10 hours of Yuvan's week.

Then came the Saturday before a state level engineering entrance mock exam. Around 18,000 students tried to log in at 9 AM. The certificate had expired at midnight because the renewal timer had been broken since an OS upgrade, and one of the three servers was stuck after a kernel update. The API was down for 3 hours, and the helpdesk VM, also running out of disk, could not even record the complaints.

On Monday the CTO asked a blunt question: "We are a test prep company. Why are we running servers at all?" The honest answer needed three words every cloud engineer should be able to explain: IaaS, PaaS and SaaS.

![Map of this topic. A black header node reads IaaS, PaaS, SaaS and points to six parts. Who manages what, the layer split. SaaS and the middle, Fargate, Lambda and Gmail. IaaS hands on, an EC2 server you run. Choosing a model, Yuvan's exam weekend. PaaS hands on, an Elastic Beanstalk deploy. Interview questions, what they really ask.](../images/aws-iaas-paas-saas/1796033044689-265642836.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Three Models Actually Are

> 💡 **In one line**
> 
> IaaS, PaaS and SaaS are cloud service models that differ in how much of the stack the provider runs for you: IaaS gives you virtual servers and network, PaaS also runs the operating system and runtime so you only bring code, and SaaS gives you a finished application you simply use.

- **Infrastructure as a Service (IaaS):** you rent virtual machines, disks and networks. Amazon EC2, EBS and VPC are the classic AWS examples. You install and patch everything above the hypervisor.
- **Platform as a Service (PaaS):** you hand over your code and the platform runs it, including the OS, language runtime, load balancing and scaling. AWS Elastic Beanstalk, Heroku and Google App Engine are examples.
- **Software as a Service (SaaS):** you log in and use a complete product. Gmail, Microsoft 365, Salesforce, Zoho Books, Slack and Freshdesk are examples. You manage only your users, settings and data.

The previous topic asked *whose hardware* runs your workload. This one asks *how much of the work* you hand over. The two ideas combine: you can run PaaS on a public cloud or on a private one.

---

## 2. Who Manages What

The easiest way to remember the models is to stack the layers of any application and draw a line where your job stops.

| Layer | On premises | IaaS (EC2) | PaaS (Elastic Beanstalk) | SaaS (Gmail) |
|---|---|---|---|---|
| Application code | You | You | You | Provider |
| Data and user access | You | You | You | You |
| Runtime and middleware | You | You | Provider | Provider |
| Operating system and patches | You | You | Provider (managed updates) | Provider |
| Virtualisation | You | Provider | Provider | Provider |
| Servers, storage, network | You | Provider | Provider | Provider |
| Data centre, power, cooling | You | Provider | Provider | Provider |

![Stack of layers from top to bottom. Your code and data, highlighted in yellow, which you manage in both IaaS and PaaS. Runtime and middleware, managed by you in IaaS and by the provider in PaaS. Operating system, managed by you in IaaS and by the provider in PaaS. At the bottom, in black, virtualisation, servers and network, always managed by the provider.](../images/aws-iaas-paas-saas/1796033045652-756794739.png)

*Moving from IaaS to PaaS hands the middle two layers to the provider.*

Notice one row never moves: **data and user access** stay yours even in SaaS. If someone shares a Google Drive folder with "anyone with the link", that is the customer's mistake, not Google's.

---

## 3. IaaS Hands On: A Server You Run

This is roughly how Yuvan had launched each API server. The command picks the latest Ubuntu 24.04 image through a public SSM parameter, so no AMI ID needs to be hard coded.

```bash
aws ec2 run-instances \
  --image-id resolve:ssm:/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
  --instance-type t3.small \
  --key-name yuvan-key \
  --security-group-ids sg-0d41a7c2e9b35f816 \
  --subnet-id subnet-07e2b9c4a1d6f3058 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=exam-api}]' \
  --query 'Instances[0].[InstanceId,State.Name]' \
  --output text
```

*IaaS gives you exactly this: a running virtual machine with an OS image and nothing else.*

```plaintext
i-0c3f9a1b2d4e5f678	pending
```

From here every layer above the hypervisor is Yuvan's job. On the new server:

```bash
sudo apt update && sudo apt -y upgrade
sudo apt -y install python3-venv nginx certbot python3-certbot-nginx
sudo python3 -m venv /opt/exam-api/venv
sudo /opt/exam-api/venv/bin/pip install -r /opt/exam-api/requirements.txt
sudo systemctl enable --now exam-api
sudo certbot --nginx -d api.example.in
```

*Install the runtime and web server, set up the app, start it as a systemd service and get a TLS certificate.*

And the list does not end at launch. With IaaS you also own OS patching and reboots, certificate renewal, log rotation, disk alerts, scaling the number of servers, and putting a load balancer in front. None of it is hard on its own. Together it was 10 hours a week.

---

## 4. PaaS Hands On: Elastic Beanstalk

With PaaS, Yuvan only keeps the application files. Here is the whole project for the same API.

```python
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/health")
def health():
    return jsonify(status="ok")


@app.route("/exams/<int:exam_id>")
def exam(exam_id):
    return jsonify(id=exam_id, title="Mock Test 12", questions=50)
```

*`app.py`: the API itself.*

```plaintext
Flask==3.1.2
gunicorn==23.0.0
```

*`requirements.txt`: Elastic Beanstalk installs these for you.*

```plaintext
web: gunicorn --bind :8000 --workers 3 app:app
```

*`Procfile`: tells the platform how to start the app. Its built in nginx forwards traffic to port 8000.*

A small configuration file turns on the things Yuvan used to do by hand: weekly platform updates and a minimum of two instances.

```yaml
option_settings:
  aws:elasticbeanstalk:healthreporting:system:
    SystemType: enhanced
  aws:elasticbeanstalk:managedactions:
    ManagedActionsEnabled: true
    PreferredStartTime: "Sun:20:30"
  aws:elasticbeanstalk:managedactions:platformupdate:
    UpdateLevel: minor
  aws:autoscaling:asg:
    MinSize: 2
    MaxSize: 6
```

*`.ebextensions/updates.config`: managed updates run every Sunday at 20:30 UTC, which is 2 AM IST on Monday.*

#### Deploying it

```bash
pip install awsebcli
eb init -p python-3.12 exam-api --region ap-south-1
eb create exam-api-prod --instance_type t3.small --elb-type application
eb deploy
eb status
```

*`eb init` picks the platform, `eb create` builds the environment, and `eb deploy` ships each new version.*

On a real environment in the Mumbai Region, `eb status` prints something like this; IDs and version numbers will differ.

```plaintext
Environment details for: exam-api-prod
  Application name: exam-api
  Region: ap-south-1
  Deployed Version: app-261118_142233
  Environment ID: e-mp3kq2xv9a
  Platform: arn:aws:elasticbeanstalk:ap-south-1::platform/Python 3.12 running on 64bit Amazon Linux 2023/4.7.1
  Tier: WebServer-Standard-1.0
  CNAME: exam-api-prod.eba-7xk2p9qm.ap-south-1.elasticbeanstalk.com
  Updated: 2026-11-18 08:53:10.512000+00:00
  Status: Ready
  Health: Green
```

![Elastic Beanstalk deployment in two rows. Top row from left to right: eb deploy zips your project, an S3 bucket keeps the app version, and Elastic Beanstalk, highlighted in yellow, rolls it out. Second row: EC2 instances run the new code, the load balancer checks each one, and the final black node reads Health Green, new version live.](../images/aws-iaas-paas-saas/1796033046553-709259294.png)

*Behind the scenes Elastic Beanstalk still uses EC2, an Auto Scaling group and a load balancer. It just runs them for you.*

> **Note**
> 
> PaaS does not hide the servers completely. Elastic Beanstalk creates real EC2 instances in your account, and you pay normal EC2 and load balancer prices. The service itself has no extra charge.

---

## 5. SaaS and the Models in Between

With SaaS there is nothing to deploy. You sign up, add users, connect single sign on and configure settings. Yuvan's team replaced the helpdesk VM with a SaaS helpdesk in one afternoon. The real DevOps work in SaaS is access control, integrations through APIs and webhooks, and making sure data can be exported.

Real platforms also sit between the classic three. Containers and functions are often called CaaS and FaaS.

| Model | AWS examples | You bring | The provider runs |
|---|---|---|---|
| IaaS | EC2, EBS, VPC | OS setup, runtime, code | Hardware and hypervisor |
| Containers (CaaS) | ECS on Fargate, EKS | Container images and task settings | Servers and, on Fargate, the OS |
| PaaS | Elastic Beanstalk, RDS for databases | Code or schema and settings | OS, runtime, patches, scaling |
| Functions (FaaS) | Lambda | Small functions and triggers | Everything else, billed per request and duration |
| SaaS | Gmail, Slack, Salesforce | Users, settings, data | The whole application |

---

## 6. How to Choose

The further you move from IaaS towards SaaS, the less you manage and the less you can customise.

- **Pick IaaS:** when you need full control: a custom kernel module, a GPU driver, licensed software tied to an OS, or an unusual network setup.
- **Pick PaaS or containers:** for most web apps and APIs, where the value is in the code, not in tuning Ubuntu.
- **Pick SaaS:** for anything that is not your core product, such as email, chat, helpdesk, payroll and CRM.

> 💡 **Spend your hours on what makes you different**
> 
> A test prep company wins on question quality and exam experience, not on how well it patches nginx. Every layer you hand to a provider is time back for the product, as long as you accept its limits.

---

## 7. Yuvan's Exam Weekend, Replayed Properly

1. **Sort the workloads:** the API went to PaaS, the helpdesk to SaaS, and a video transcoding job that needed a specific FFmpeg build stayed on IaaS.
2. **Package the API:** `app.py`, `requirements.txt` and a `Procfile`, with no server setup scripts.
3. **Create the environment:** `eb create` in `ap-south-1` with a load balancer and at least two instances.
4. **Turn on managed updates:** weekly minor platform updates at 2 AM IST on Mondays.
5. **Put TLS on the load balancer:** a free AWS Certificate Manager certificate that renews automatically.
6. **Move the helpdesk:** export old tickets, import them into the SaaS tool and shut down the VM.

Six weeks later the next mock exam drew 22,000 students at 9 AM. The environment scaled from 2 to 5 instances and back, the certificate was not anyone's job any more, and Yuvan's weekly ops time dropped from 10 hours to about 2.

---

## 8. Common Myths

**✅ Pros**

- Reality: PaaS still runs on servers; the provider just patches and scales them for you.
- Reality: in SaaS you still own users, permissions and your data.
- Reality: PaaS can cost more per unit of compute, but often less once your own hours are counted.
- Reality: most companies mix all three models, often within one product.

**❌ Cons**

- Myth: PaaS means there are no servers at all.
- Myth: with SaaS, security is fully the vendor's problem.
- Myth: IaaS is always the cheapest option because you control everything.
- Myth: a company must pick one model and use it everywhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running everything on EC2 by habit | Hours lost to patching and certificates | Default to PaaS or containers for web apps |
| SSHing into Elastic Beanstalk instances to fix things | Changes vanish when instances are replaced | Change code or .ebextensions and redeploy |
| Hosting your own tools like helpdesk or wiki | Another server to patch and back up | Use SaaS for non core tools |
| Ignoring export options in SaaS | Data is stuck if you ever need to leave | Check export and API access before signing up |
| Thinking IaaS vs PaaS is about public vs private | Muddled answers in interviews | Service model is how much is managed, not where |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain IaaS, PaaS and SaaS. | Layer split, one AWS example each, what stays yours |
| Is RDS IaaS or PaaS? | Managed service, provider patches the engine and OS, you own schema, users and settings |
| Where do Lambda and Fargate fit? | FaaS and serverless containers, between PaaS and SaaS in effort |
| When would you still choose EC2? | Custom OS needs, GPU drivers, licences, special networking |
| What do you still own in SaaS? | Users, access, configuration and data |

#### A weak answer and a strong one

> IaaS is infrastructure, PaaS is platform and SaaS is software. Like EC2, Beanstalk and Gmail.

> They differ in how much of the stack the provider manages. With IaaS like EC2 I manage the OS, runtime and app. With PaaS like Elastic Beanstalk the provider patches the OS and runtime and I bring code. With SaaS like Gmail I only manage users and data. In my last project we moved a Flask API from hand built EC2 servers to Elastic Beanstalk with managed updates and cut our weekly ops time from 10 hours to about 2.

The first answer only expands the acronyms. The second explains the layer split and proves it with a real migration and a number.

---

## 11. Try This Today

Deploy the Flask API above on Elastic Beanstalk in about 30 minutes, using the free tier or the credits a new AWS account gets.

- **Prepare:** create a folder with `app.py`, `requirements.txt` and the `Procfile` from section 4.
- **Install:** run `pip install awsebcli` and configure the AWS CLI with your own user.
- **Deploy:** run `eb init -p python-3.12 exam-api --region ap-south-1` then `eb create exam-api-test --single` for one instance without a load balancer.
- **Test:** run `eb open` and add `/health` to the URL.
- **Clean up:** run `eb terminate exam-api-test` so nothing keeps billing.

---

## 12. Key Takeaways

- IaaS, PaaS and SaaS differ in how much of the stack the provider manages for you.
- With IaaS like EC2 you own the OS, runtime and app; with PaaS like Elastic Beanstalk you bring code.
- In every model, including SaaS, your data and user access stay your responsibility.
- Containers and functions, such as Fargate and Lambda, sit between the classic three.
- Hand over the layers that do not make your product different, and keep IaaS for real control needs.
- Next up is **Shared Responsibility Model**, which spells out exactly which security tasks belong to AWS and which belong to you in each of these models.
