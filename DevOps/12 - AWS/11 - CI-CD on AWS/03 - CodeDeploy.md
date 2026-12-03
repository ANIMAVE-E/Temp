# CodeDeploy

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-codedeploy

Kian was the only DevOps engineer at an edtech startup in Pune that ran live evening classes for about 14,000 students. The classroom API sat on 8 EC2 instances behind an Application Load Balancer. Releases happened through a bash loop Kian had written on day one: SSH into each server, pull the new jar from S3, restart the service. It took about 25 minutes, and nobody else on the team dared to run it.

One Thursday at 7:05 PM, five minutes after classes started, the loop pushed a build with a wrong database URL. The script did not check anything after a restart, so it happily moved on until all 8 servers were broken. Students saw 502 errors for 22 minutes while Kian rebuilt the old version by hand. The founder asked a simple question the next morning: why did one bad build take down every server at once? Kian did not have a good answer, and that week the team moved releases to AWS CodeDeploy.

![Map of this topic. A black header node reads CodeDeploy and points to six parts. Building blocks: application, deployment group and revision. Running a release: push, deploy and wait. The agent, which lives on every server. Configs and rollback, speed versus safety. AppSpec and hooks, what runs and in what order. And interview questions, what they really ask.](../images/aws-codedeploy/1796023324082-567031759.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CodeDeploy Actually Is

> 💡 **In one line**
> 
> AWS CodeDeploy is a managed deployment service that rolls a new version of your application onto EC2 instances, on premises servers, Lambda functions or ECS services, in controlled batches, with health checks and automatic rollback.

CodeDeploy does not build your code and does not decide when to release. That is the job of a build tool such as CodeBuild and a pipeline such as CodePipeline or GitHub Actions. CodeDeploy does one thing: take a finished artifact and put it on your compute safely, a few targets at a time, stopping the moment something looks wrong.

It supports three compute platforms. **EC2/On-premises** works with an agent on each server and supports in place and blue/green deployments. **AWS Lambda** and **Amazon ECS** only use blue/green, where traffic shifts from the old version to the new one. There is no extra charge for deploying to EC2, Lambda or ECS. On premises servers cost a small fee per instance update, so check the pricing page for the current rate.

> A deploy script tells you what it did. A deployment service tells you what it did, whether it worked, and undoes it when it did not.

---

## 2. The Building Blocks

Every CodeDeploy setup uses the same handful of names. Learn them once and the console, the CLI and the error messages all start to make sense.

- **Application:** a name that groups everything for one service, for example `classroom-api`, tied to one compute platform.
- **Deployment group:** the set of targets to deploy to, picked by Auto Scaling group, EC2 tags or an ECS service, plus settings like the load balancer, alarms and rollback rules. Most teams have one group per environment.
- **Revision:** the thing you deploy: a zip or tar in S3, or a commit on GitHub, that contains your files and an `appspec.yml`.
- **AppSpec file:** the instructions inside the revision: where files go and which scripts run at each lifecycle hook.
- **Deployment configuration:** how many targets can be updated at once, or how fast traffic shifts for Lambda and ECS.
- **Service role:** an IAM role CodeDeploy assumes to read your Auto Scaling groups, tags and load balancer. The managed policy `AWSCodeDeployRole` covers EC2.
- **Agent:** a small Ruby program on each EC2 or on premises server that does the actual work. Lambda and ECS need no agent.

![How CodeDeploy works on EC2, top to bottom. The build output is a zip that contains appspec.yml. It is stored in an S3 bucket as the revision. The CodeDeploy service, highlighted in yellow, picks instances according to the deployment configuration. The agent on each EC2 instance, also yellow, polls CodeDeploy, downloads the revision and runs the hooks. Finally the status is reported back, ending in success or rollback, shown as a black node.](../images/aws-codedeploy/1796023324985-945469129.png)

*CodeDeploy never SSHs into your servers. The agent pulls work from AWS over HTTPS.*

That last point matters for security. The servers make outbound HTTPS calls to CodeDeploy and S3, so you do not need to open port 22 to your build system. The instance profile on each server needs read access to the revision bucket.

---

## 3. Installing the CodeDeploy Agent

On Amazon Linux 2023 the agent needs Ruby. The install script comes from a regional S3 bucket, so use the bucket for the Region your servers are in. In production most teams bake the agent into the AMI or install it with Systems Manager, but the manual steps show what is really happening.

```bash
sudo dnf install -y ruby wget
cd /home/ec2-user
wget https://aws-codedeploy-ap-south-1.s3.ap-south-1.amazonaws.com/latest/install
chmod +x ./install
sudo ./install auto
sudo service codedeploy-agent status
```

*Install for the Mumbai Region, ap-south-1. Swap the Region in both places of the URL for other Regions.*

On a fresh Amazon Linux 2023 instance the last command prints something like this; the PID will differ.

```plaintext
The AWS CodeDeploy agent is running as PID 2741
```

When a deployment fails on one server, two log files tell you why. The agent's own log shows connection and permission problems, and the deployment log shows the output of every hook script.

```bash
sudo tail -n 50 /var/log/aws/codedeploy-agent/codedeploy-agent.log
sudo tail -n 50 /opt/codedeploy-agent/deployment-root/deployment-logs/codedeploy-agent-deployments.log
```

---

## 4. The AppSpec File and Lifecycle Hooks

The `appspec.yml` sits at the root of your revision. For EC2 the version is always `0.0`. This is the file Kian's team ships with every release.

```yaml
version: 0.0
os: linux
files:
  - source: /
    destination: /opt/classroom-api
file_exists_behavior: OVERWRITE
permissions:
  - object: /opt/classroom-api
    owner: app
    group: app
hooks:
  ApplicationStop:
    - location: scripts/stop.sh
      timeout: 60
      runas: root
  AfterInstall:
    - location: scripts/install_deps.sh
      timeout: 300
      runas: app
  ApplicationStart:
    - location: scripts/start.sh
      timeout: 60
      runas: root
  ValidateService:
    - location: scripts/health_check.sh
      timeout: 120
      runas: app
```

*files copies the bundle into place, permissions sets the owner, and hooks lists the scripts with a timeout in seconds and the user to run as.*

Hooks run in a fixed order. With a load balancer attached, CodeDeploy first takes the instance out of the target group, and only puts it back after your validation passes.

![Lifecycle of one EC2 instance in an in place deployment with a load balancer, in three rows. Row one: BlockTraffic takes the instance out of the target group, ApplicationStop runs stop.sh from the old revision, BeforeInstall prepares the server. Row two: Install, where the agent copies files, AfterInstall runs install_deps.sh, ApplicationStart runs start.sh. Row three: ValidateService runs health_check.sh, highlighted in yellow, then AllowTraffic puts the instance back in the target group, shown in black. Grey nodes are steps CodeDeploy runs itself.](../images/aws-codedeploy/1796023325805-385657430.png)

*Grey steps are run by CodeDeploy itself. White and yellow steps run your scripts.*

ValidateService is the hook that would have saved Kian's Thursday. If this script exits with a non zero code, the deployment stops on that instance and the next batch never starts.

```bash
#!/usr/bin/env bash
set -euo pipefail
for i in $(seq 1 20); do
  if curl -fsS http://localhost:8080/health > /dev/null; then
    echo "healthy after ${i} tries"
    exit 0
  fi
  sleep 3
done
echo "health check failed after 60 seconds" >&2
exit 1
```

*scripts/health_check.sh tries the health endpoint every 3 seconds for up to a minute.*

> **Note**
> 
> ApplicationStop runs the script from the *previous* successful revision, because the new files are not on the server yet. On the very first deployment there is no previous revision, and if you later break stop.sh, every deploy fails at this hook. The `--ignore-application-stop-failures` flag on create-deployment gets you out of that loop once.

---

## 5. Kian's First Real Deployment

Here is the whole setup from the AWS CLI. The IDs and account number are examples. First the application and the deployment group, with the load balancer, an alarm and automatic rollback switched on.

```bash
aws deploy create-application \
  --application-name classroom-api \
  --compute-platform Server

aws deploy create-deployment-group \
  --application-name classroom-api \
  --deployment-group-name prod \
  --service-role-arn arn:aws:iam::123456789012:role/CodeDeployServiceRole \
  --deployment-config-name CodeDeployDefault.OneAtATime \
  --auto-scaling-groups classroom-api-asg \
  --deployment-style deploymentType=IN_PLACE,deploymentOption=WITH_TRAFFIC_CONTROL \
  --load-balancer-info "targetGroupInfoList=[{name=classroom-api-tg}]" \
  --auto-rollback-configuration enabled=true,events=DEPLOYMENT_FAILURE,DEPLOYMENT_STOP_ON_ALARM \
  --alarm-configuration "enabled=true,alarms=[{name=classroom-api-5xx-high}]"
```

*The compute platform Server means EC2 or on premises. WITH_TRAFFIC_CONTROL tells CodeDeploy to use the target group.*

Then every release is three commands: bundle and upload, start the deployment, wait for it.

```bash
aws deploy push \
  --application-name classroom-api \
  --s3-location s3://classroom-releases-ap-south-1/classroom-api-v412.zip \
  --source .

aws deploy create-deployment \
  --application-name classroom-api \
  --deployment-group-name prod \
  --s3-location bucket=classroom-releases-ap-south-1,key=classroom-api-v412.zip,bundleType=zip \
  --description "v412 quiz timer fix"

aws deploy wait deployment-successful --deployment-id d-7QX2K9MBF
aws deploy get-deployment --deployment-id d-7QX2K9MBF \
  --query "deploymentInfo.[status,deploymentOverview]"
```

create-deployment returns the deployment ID. After the wait finishes, get-deployment shows the result for all 8 instances. Your ID will be different.

```plaintext
{
    "deploymentId": "d-7QX2K9MBF"
}
[
    "Succeeded",
    {
        "Pending": 0,
        "InProgress": 0,
        "Succeeded": 8,
        "Failed": 0,
        "Skipped": 0,
        "Ready": 0
    }
]
```

1. **Build:** the pipeline builds the jar and runs the tests.
2. **Push:** `aws deploy push` zips the folder with appspec.yml and uploads it to S3.
3. **Deploy:** CodeDeploy takes one instance out of the target group and updates it.
4. **Validate:** health_check.sh must pass before the instance gets traffic again.
5. **Repeat:** the next instance starts only after the previous one is healthy.
6. **Roll back:** if a hook fails or the 5xx alarm fires, CodeDeploy redeploys the last good revision.

---

## 6. Deployment Configurations and Rollback

The deployment configuration decides how much of your fleet is at risk at any moment. AWS ships ready made ones for each platform.

| Configuration | Platform | What it does |
|---|---|---|
| CodeDeployDefault.AllAtOnce | EC2/On-premises | Updates every instance together. Fastest, and the riskiest |
| CodeDeployDefault.HalfAtATime | EC2/On-premises | Keeps at least half the fleet healthy |
| CodeDeployDefault.OneAtATime | EC2/On-premises | One instance at a time. Slowest, and the safest |
| CodeDeployDefault.LambdaCanary10Percent5Minutes | Lambda | 10% of traffic first, the rest after 5 minutes |
| CodeDeployDefault.LambdaLinear10PercentEvery1Minute | Lambda | Adds 10% of traffic every minute |
| CodeDeployDefault.ECSCanary10Percent5Minutes | ECS | 10% to the new task set, the rest after 5 minutes |
| CodeDeployDefault.ECSAllAtOnce | ECS | Shifts all traffic at once after the new tasks are healthy |

OneAtATime on 8 servers was slower than Kian liked, so the team made its own config that keeps 6 of 8 instances healthy, which means two at a time.

```bash
aws deploy create-deployment-config \
  --deployment-config-name TwoAtATime \
  --minimum-healthy-hosts type=HOST_COUNT,value=6 \
  --compute-platform Server
```

Rollback in CodeDeploy is really a new deployment of the last good revision, so it goes through the same hooks and health checks. You can trigger it on `DEPLOYMENT_FAILURE`, on `DEPLOYMENT_STOP_ON_ALARM` when a CloudWatch alarm attached to the group fires, or by stopping a deployment by hand with `aws deploy stop-deployment --deployment-id d-7QX2K9MBF --auto-rollback-enabled`.

> 💡 **Why the alarm matters**
> 
> A health check only proves the app started. It cannot see that checkout errors jumped from 0.1% to 4% after the release. Attaching a CloudWatch alarm on 5xx rate to the deployment group turns real user pain into an automatic stop and rollback.

---

## 7. Common Myths

**✅ Pros**

- Reality: CodeDeploy only deploys. You still need a build step and a pipeline or CI tool to call it.
- Reality: the agent pulls work over HTTPS, so no SSH access or open port 22 is needed.
- Reality: in place deployments with a load balancer take each instance out of traffic first, so users are not hit.
- Reality: rollback is a fresh deployment of the last good revision, so your hooks must be safe to run again.

**❌ Cons**

- Myth: CodeDeploy builds and tests your code.
- Myth: CodeDeploy logs into servers with SSH keys.
- Myth: in place means users always see downtime.
- Myth: rollback magically restores the server to an old snapshot.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ValidateService hook | A broken build passes and the next batch starts | Curl a real health endpoint and exit 1 on failure |
| Instance profile cannot read the bucket | Deploy fails at DownloadBundle with access denied | Give the instance role s3:GetObject on the revision bucket |
| Agent not installed on new Auto Scaling instances | Scaled out servers run the old version or none | Bake the agent into the AMI or install it with Systems Manager |
| appspec.yml not at the bundle root | The deployment fails to find the AppSpec file | Zip from inside the project folder so appspec.yml is at the top |
| Using AllAtOnce in production | One bad build breaks every server, like Kian's Thursday | Use OneAtATime, HalfAtATime or a custom healthy host count |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CodeDeploy and where does it fit? | Deploy only service for EC2, on premises, Lambda and ECS; build and pipeline sit before it |
| Explain the EC2 lifecycle hooks. | ApplicationStop, BeforeInstall, AfterInstall, ApplicationStart, ValidateService, plus block and allow traffic with a load balancer |
| In place versus blue/green? | In place updates existing servers in batches; blue/green builds new targets and shifts traffic |
| How does automatic rollback work? | Triggers on failure or a CloudWatch alarm, then redeploys the last good revision |
| A deployment is stuck at DownloadBundle. What do you check? | Agent running, instance role S3 permissions, the bucket Region and the agent log |

#### A weak answer and a strong one

> CodeDeploy is an AWS service to deploy code to servers. You upload the code and it deploys it.

> CodeDeploy rolls a revision from S3 or GitHub onto EC2, Lambda or ECS. On EC2 an agent pulls the bundle and runs appspec hooks, and ValidateService decides if an instance can take traffic again. We deploy two servers at a time behind an ALB with a 5xx alarm attached, so a bad build stops on the first batch and rolls back on its own.

The strong answer explains the mechanism, names the hook that does the safety work and ends with a real setup the candidate can defend in follow ups.

---

## 10. Try This Today

You can do this on the AWS Free Tier in about 45 minutes.

- **Launch:** one free tier eligible Amazon Linux 2023 instance with an instance role that can read one S3 bucket, and install the agent with the commands above.
- **Bundle:** a folder with an index.html, an appspec.yml that copies it to `/usr/share/nginx/html`, and start and health check scripts for nginx.
- **Deploy:** create an application and a deployment group that selects the instance by tag, then run push and create-deployment.
- **Break it:** make health_check.sh exit 1, deploy again, and read the deployment log on the instance to see where it stopped.
- **Clean up:** terminate the instance and empty the bucket so nothing keeps running.

Three weeks after the switch, a release with a wrong config key went out at 7:10 PM. The first two servers failed ValidateService, CodeDeploy rolled them back in four minutes, and the other six never changed. Students did not notice. Kian found out from a Slack alert, not from the founder.

---

## 11. Key Takeaways

- CodeDeploy deploys finished artifacts to EC2, on premises, Lambda and ECS. It does not build or test.
- An application holds deployment groups, and each deployment ships a revision that contains appspec.yml.
- On EC2 the agent pulls the revision and runs your hook scripts in a fixed order.
- ValidateService and a CloudWatch alarm are what turn a bad release into a small, automatic rollback.
- Pick a deployment configuration that keeps enough healthy servers to carry your traffic.
- Next up is **CodePipeline**, which connects source, build, approval and CodeDeploy into one automated release flow.
