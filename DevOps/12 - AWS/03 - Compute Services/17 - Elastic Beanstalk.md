# Elastic Beanstalk

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elastic-beanstalk

Charvi was the backend lead at a small invoicing SaaS in Hyderabad. The Node.js API ran on AWS Elastic Beanstalk: two t3.small instances behind a load balancer, set up in an afternoon by a founder who had since moved on to sales. It worked, and nobody touched the settings.

The trouble was deploys. Every `eb deploy` stopped the app on both instances at the same time, and for about three minutes customers saw *502 Bad Gateway*. The team shipped four times a day, so that was twelve minutes of errors daily. One Thursday a release with a missing environment variable went out and the API stayed down for 25 minutes while Charvi redeployed the old version by hand. Two clients emailed the CEO. Charvi spent the weekend learning what Beanstalk was actually doing.

![Map of this topic. Elastic Beanstalk points to six parts: platform as a service, code in and environment out; what it builds, EC2, ALB, scaling and alarms; EB CLI and config with .ebextensions and .platform; deployment policies from all at once to immutable; health and logs with eb health and eb logs; and interview questions.](../images/aws-elastic-beanstalk/1796032944746-486684147.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Elastic Beanstalk Actually Is

> 💡 **In one line**
> 
> AWS Elastic Beanstalk is a platform as a service: you upload your application code, and it creates and manages the EC2 instances, load balancer, auto scaling, monitoring and deployments needed to run it.

Beanstalk supports Node.js, Python, Java SE, Tomcat, .NET on Linux and on Windows Server, PHP, Ruby, Go and Docker. Each one comes as a **platform branch**, for example *Node.js 22 running on 64bit Amazon Linux 2023*.

Beanstalk itself costs nothing extra. You pay only for the resources it creates. And unlike a fully closed platform, every resource lives in your account, so you can open the EC2 console and see the instances it launched.

---

## 2. What Beanstalk Builds for You

Behind every environment is an AWS CloudFormation stack that Beanstalk writes and updates for you.

![What Elastic Beanstalk builds, top to bottom. eb deploy zips your source. The zip goes to an S3 bucket that stores the app version. Elastic Beanstalk, highlighted in yellow, updates a CloudFormation stack. The stack manages three things: an Auto Scaling group of EC2 instances running nginx and Node, an Application Load Balancer that health checks /health, and CloudWatch for alarms, logs and health. The Auto Scaling group and the load balancer together serve the black outcome node, invoice-prod, the live environment URL.](../images/aws-elastic-beanstalk/1796032945949-266028702.png)

*One command turns a zip file into a load balanced, monitored environment.*

| Resource | What Beanstalk uses it for |
|---|---|
| S3 bucket elasticbeanstalk-region-account | Stores every application version you upload |
| EC2 instances in an Auto Scaling group | Run your app behind nginx on the platform |
| Application Load Balancer | Spreads traffic and runs health checks |
| Security groups | Let the load balancer reach the instances |
| CloudWatch alarms | Trigger scale out and scale in |
| CloudFormation stack | Describes all of the above, named awseb-e-... |

#### Applications, environments and versions

- **Application:** a folder for everything about one app, for example `invoice-api`.
- **Application version:** one uploaded zip, labelled like `app-261130_101205`. Old versions stay in S3 so you can redeploy them.
- **Environment:** a running copy of one version, such as `invoice-prod` or `invoice-staging`.
- **Tier:** a **web server** environment takes HTTP traffic. A **worker** environment reads jobs from an SQS queue through a local daemon and can run scheduled jobs from `cron.yaml`.

---

## 3. Getting Started with the EB CLI

The EB CLI is the fastest way to work with Beanstalk. Install it with `pip install awsebcli`, then run these from the project folder.

```bash
eb init invoice-api --platform node.js-22 --region ap-south-1
eb create invoice-prod --instance_type t3.small --elb-type application --envvars NODE_ENV=production
eb status
```

*`eb init` links the folder to an application. `eb create` builds a new environment.*

`eb create` streams events while the environment comes up. A trimmed run from Charvi's laptop looked like this; your IDs and versions will differ.

```plaintext
Creating application version archive "app-261130_101205".
Uploading invoice-api/app-261130_101205.zip to S3. This may take a while.
Upload Complete.
2026-11-30 04:42:10    INFO    createEnvironment is starting.
2026-11-30 04:42:12    INFO    Using elasticbeanstalk-ap-south-1-123456789012 as Amazon S3 storage bucket for environment data.
2026-11-30 04:43:05    INFO    Created load balancer named: arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/awseb--AWSEB-1x2y3z/4d5e6f
2026-11-30 04:45:40    INFO    Instance deployment completed successfully.
2026-11-30 04:46:22    INFO    Successfully launched environment: invoice-prod
```

After that, the daily commands are short: `eb deploy` ships the current commit, `eb setenv KEY=value` changes environment variables, `eb open` opens the URL, and `eb terminate` deletes the environment and everything in it.

---

## 4. Configuring with .ebextensions and .platform

Clicking settings in the console works until someone forgets what they changed. Charvi moved every setting into files that live in Git next to the code.

```yaml
option_settings:
  aws:elasticbeanstalk:command:
    DeploymentPolicy: Immutable
  aws:autoscaling:asg:
    MinSize: 2
    MaxSize: 6
  aws:ec2:instances:
    InstanceTypes: t3.small
  aws:elasticbeanstalk:environment:process:default:
    HealthCheckPath: /health
    Port: '8080'
  aws:elasticbeanstalk:healthreporting:system:
    SystemType: enhanced
  aws:elasticbeanstalk:cloudwatch:logs:
    StreamLogs: true
    RetentionInDays: 14
```

*.ebextensions/01-settings.config. Each key under option_settings is a namespace.*

- **DeploymentPolicy:** how new versions roll out. More on this in the next section.
- **MinSize and MaxSize:** the Auto Scaling group always keeps two instances and can grow to six.
- **HealthCheckPath and Port:** the load balancer checks `/health` on port 8080, where the Node.js platform expects the app to listen through the `PORT` variable.
- **SystemType: enhanced:** turns on enhanced health reporting, which tracks request errors and latency per instance.
- **StreamLogs:** sends app and nginx logs to CloudWatch Logs and keeps them for 14 days.

On Amazon Linux 2023 platforms, the `.platform` folder handles everything at the operating system level. A `Procfile` tells the platform how to start the app with `web: node server.js`. A file in `.platform/nginx/conf.d/` extends nginx, and scripts in `.platform/hooks/` run at fixed points of each deploy.

```plaintext
client_max_body_size 20M;
```

*.platform/nginx/conf.d/upload.conf. Without it nginx rejects invoices above 1 MB with 413 Request Entity Too Large.*

```bash
#!/bin/bash
set -euo pipefail

for i in 1 2 3 4 5; do
  if curl -fsS http://localhost:8080/health > /dev/null; then
    echo "invoice-api is healthy"
    exit 0
  fi
  echo "waiting for invoice-api, attempt $i"
  sleep 3
done
echo "invoice-api did not become healthy"
exit 1
```

*.platform/hooks/postdeploy/01_check.sh. It must be executable, so run chmod +x before committing.*

---

## 5. Deployment Policies

This is the setting that caused Charvi's 502s. The policy decides how instances get the new version.

| Policy | How it works | Downtime | Rollback |
|---|---|---|---|
| All at once | Every instance updates together | Yes, a short outage | Redeploy the old version |
| Rolling | Updates instances in batches | No, but fewer instances serve during the deploy | Redeploy, batch by batch |
| Rolling with additional batch | Adds an extra batch first, then rolls | No, full capacity kept | Redeploy, batch by batch |
| Immutable | Launches fresh instances in a temporary Auto Scaling group | No | Fast, the new instances are simply terminated |
| Traffic splitting | Sends a percentage of traffic to new instances for a set time | No | Fast, traffic moves back |
| Blue/green with eb swap | Second environment, then swap the URLs | No | Swap the URLs back |

![Immutable deployment flow in two rows. First row: a temporary Auto Scaling group starts with one new instance first. Its health check passes, highlighted in yellow, then the full batch launches. The new instances join the main Auto Scaling group. Second row: the old instances are terminated. Finally the temporary Auto Scaling group is deleted and the deploy is complete, shown in black.](../images/aws-elastic-beanstalk/1796032946923-721055448.png)

*A bad version never touches the instances serving traffic until it proves it is healthy.*

Immutable deploys take longer, often eight to twelve minutes for a small app, because new instances must boot. In exchange a broken release fails on the fresh instance, Beanstalk terminates it, and customers never notice. For a database or a big platform change, blue/green with `eb swap invoice-blue --destination_name invoice-green` gives you a full copy to test before the switch.

> **Note**
> 
> Traffic splitting needs an Application Load Balancer. It works like a canary: for example 10% of traffic for 5 minutes, then the rest if health stays good.

---

## 6. Health, Logs and Debugging

With enhanced health on, `eb health` shows each instance with a status and the reason. A trimmed output from `invoice-prod`:

```bash
eb health invoice-prod
```

```plaintext
 invoice-prod                               Ok                    2026-11-30 10:20:15
WebServer                                   Node.js 22 running on 64bit Amazon Linux 2023
  total      ok    warning  degraded  severe    info   pending  unknown
    2        2        0        0         0        0        0        0

  instance-id           status     cause
  Overall               Ok
  i-0a1b2c3d4e5f60718   Ok
  i-0f1e2d3c4b5a69788   Ok
```

The colours in the console map to these statuses: green is Ok, yellow is Warning, red is Degraded or Severe, and grey means Pending or Unknown. When something is red, the logs come next.

- **eb logs:** prints the last 100 lines of the main log files from every instance.
- **eb logs --all:** downloads full logs into `.elasticbeanstalk/logs/`.
- **Where to look:** `/var/log/web.stdout.log` for your app output, `/var/log/nginx/error.log` for proxy errors and `/var/log/eb-engine.log` for deploy steps.
- **eb ssh:** opens a shell on an instance if the environment has a key pair. Session Manager works without one.

---

## 7. Charvi's Fix, Step by Step

1. **Read the current settings:** `eb config` showed `DeploymentPolicy: AllAtOnce`, the API default.
2. **Add a real health route:** `/health` checks the database connection and returns 200 only when the app can serve.
3. **Move settings into Git:** the `01-settings.config` file above, reviewed in a pull request.
4. **Switch to Immutable:** a broken version now fails on a fresh instance and is thrown away.
5. **Fail fast on config:** the app exits on start if a required variable is missing, so the health check catches it.
6. **Stream logs:** CloudWatch Logs keeps 14 days, so nobody needs to SSH in during an incident.
7. **Deploy from CI:** GitHub Actions runs tests, then `eb deploy invoice-prod`.

Two weeks later a release again shipped with a missing variable. This time the new instance never passed its health check, Beanstalk terminated it, and the old instances kept serving. The team found out from a Slack alert, not from a client. Deploys stopped causing 502s entirely.

> 💡 **What changed**
> 
> Same platform, same instances, same code. Charvi changed how Beanstalk rolls out a version and gave it an honest health check to judge by. Most Beanstalk outages are settings left at their defaults.

---

## 8. Myths and Beginner Mistakes

**✅ Pros**

- Reality: every instance, load balancer and alarm is a normal resource in your account that you can inspect.
- Reality: Beanstalk is free; you pay for the EC2, load balancer and storage it creates.
- Reality: with .ebextensions, .platform and the EB CLI, the whole setup lives in Git.
- Reality: Immutable, traffic splitting and blue/green give zero downtime deploys.

**❌ Cons**

- Myth: Beanstalk is a black box you cannot see inside.
- Myth: Beanstalk adds its own monthly charge on top of EC2.
- Myth: Beanstalk settings can only be changed by clicking in the console.
- Myth: Beanstalk deploys always cause a few minutes of downtime.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving All at once in production | Every deploy causes a short outage | Use Immutable or Rolling with additional batch |
| Health check on / with no real logic | Broken releases look healthy | Add a /health route that checks dependencies |
| App listens on a fixed port like 3000 | nginx returns 502 for every request | Read the PORT variable, 8080 by default |
| Hook scripts not executable | Deploy fails at the hook step | chmod +x and commit the mode change |
| Database created inside the environment | eb terminate deletes the database too | Create RDS separately and pass its URL |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Elastic Beanstalk? | PaaS on top of EC2, ALB, Auto Scaling and CloudFormation, no extra charge |
| Name the deployment policies. | All at once, Rolling, Rolling with additional batch, Immutable, Traffic splitting, plus blue/green |
| How do you do blue/green? | Two environments and eb swap, a URL swap at the DNS level |
| How do you customise instances? | .ebextensions option_settings, .platform hooks and nginx config, Procfile |
| Web server vs worker tier? | Worker reads SQS through a local daemon, runs cron.yaml jobs |

#### A weak answer and a strong one

> Elastic Beanstalk is an AWS service where you upload code and it deploys it for you automatically.

> Beanstalk is a PaaS that builds EC2, an Auto Scaling group, an ALB and CloudWatch alarms through CloudFormation in my own account. I keep config in .ebextensions and .platform so it lives in Git. At my last job deploys caused 502s because the policy was All at once, so I moved to Immutable with a real /health check, and a later bad release was rolled back automatically.

The strong answer explains what runs underneath and ties a setting to a measurable result.

---

## 10. Try This Today

Launch a Beanstalk environment on free tier sized resources in about 20 minutes.

- **Install:** `pip install awsebcli` and configure an AWS CLI profile.
- **Create:** in an empty folder run `eb init lab --platform node.js-22`, then `eb create lab-env --sample --single --instance_type t3.micro`. `--single` skips the load balancer.
- **Explore:** run `eb status`, `eb health` and `eb logs`, then find the CloudFormation stack and the S3 bucket Beanstalk created.
- **Change:** add an `.ebextensions` file that sets `DeploymentPolicy: Immutable`, deploy, and watch the events.
- **Clean up:** `eb terminate lab-env`.

---

## 11. Key Takeaways

- Elastic Beanstalk turns a code zip into EC2, Auto Scaling, a load balancer and alarms, all in your own account.
- It costs nothing extra; you pay for what it creates.
- Keep configuration in .ebextensions, .platform and a Procfile, not in console clicks.
- The deployment policy decides downtime; Immutable and blue/green protect users from bad releases.
- A real health check is what lets Beanstalk tell a good release from a broken one.
- Next up is **S3**, which starts the storage module with the object store that Beanstalk itself uses for every application version.
