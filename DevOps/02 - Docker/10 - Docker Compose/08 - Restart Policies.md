# Restart Policies

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-restart-policies

Om looked after the servers at a small bus ticketing startup in Indore. Everything ran with Docker Compose on one cloud VM with 8 GB of RAM: nginx, a Python API, a payment webhook worker and Redis. Around 300 bus operators across Madhya Pradesh sold seats through it. To stay on top of security patches, the team had switched on automatic reboots after kernel updates. One Thursday at 3:10 AM, the VM installed a new kernel and rebooted.

The VM came back in 90 seconds. The containers did not. None of the services had a restart policy, so Docker started up and left every container in the `Exited` state. Nobody noticed until an operator called at 7:05 AM. Four hours of early morning bookings, about 1,100 tickets and roughly ₹2.6 lakh in sales, were simply lost.

Om's first fix was to add `restart: always` to every service, including a nightly report job. That evening the report job finished, exited cleanly, and Docker started it again. And again. Bus operators received 40 copies of the same daily report in an hour before Om pulled the plug. Restart policies are tiny settings, but picking the wrong one hurts in both directions. This topic is about picking the right one.

![Map of this topic. A black header node reads Restart Policies and points to six parts. The four policies, no, always, on-failure and unless-stopped. Crash loops, backoff and restart count. docker run and update, setting a policy. What it does not cover, boot, health and manual stop. Compose restart key, one policy per service. Interview questions, what they really ask.](../images/docker-restart-policies/1796023382107-979436270.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Restart Policy Is

> 💡 **In one line**
> 
> A restart policy is a per container rule that tells the Docker daemon whether to start a container again after it exits or after the daemon itself restarts, for example after a server reboot.

The important word is **daemon**. Restart policies are not run by Compose and not by your app. The Docker daemon, `dockerd`, watches every container. When one exits, the daemon checks that container's policy and decides whether to start it again. When the daemon starts at boot, it checks the policies again to decide which containers to bring back.

Because the policy is stored on the container, it keeps working after Compose has finished running. That is why a single line in compose.yaml decides whether your app survives a 3 AM reboot.

---

## 2. The Four Policies

Docker has exactly four restart policies. The difference between them only shows up in specific situations, so the table below lays them side by side.

| Policy | After a crash (non zero exit) | After a clean exit (code 0) | After a reboot or daemon restart |
|---|---|---|---|
| no (default) | Stays exited | Stays exited | Stays exited |
| on-failure[:N] | Restarts, at most N times if N is set | Stays exited | Not restarted |
| always | Restarts | Restarts | Restarts, even if you had stopped it |
| unless-stopped | Restarts | Restarts | Restarts, unless you had stopped it |

![Decision flow when a container exits, shown in black, from a crash, a clean exit or a kill. First question, highlighted in yellow: was it stopped by hand? If yes, it stays stopped, shown in grey, though always brings it back when the daemon restarts. If no, the second question in yellow: which policy? With no, it stays exited, the default. With on-failure, it restarts only if the exit code is not 0. With always or unless-stopped, it restarts whatever the exit code.](../images/docker-restart-policies/1796023382916-526891493.png)

*How the Docker daemon decides what to do the moment a container exits.*

#### always versus unless-stopped

These two behave the same for crashes and clean exits. The difference is a manual stop. If you run `docker stop` on an `always` container, it stays stopped only until the daemon restarts; after the next reboot it comes back, which surprises people doing maintenance. An `unless-stopped` container remembers that you stopped it on purpose and stays down after a reboot too. For long running services, `unless-stopped` is the safer default.

#### on-failure

`on-failure` reads the exit code. Code 0 means the job finished, so Docker leaves it alone. Any other code means something went wrong, so Docker tries again, optionally only up to a limit like `on-failure:5`. It is the right policy for batch jobs that should retry after a failure but stay down once they finish. It also depends on your app exiting with a non zero code on errors; an app that always exits with 0 defeats it.

---

## 3. Setting a Policy with docker run and docker update

For a single container, pass `--restart` to `docker run`.

```bash
docker run -d --name api --restart unless-stopped -p 8000:8000 busfare/api:4.8.1
docker run -d --name fare-import --restart on-failure:5 busfare/importer:4.8.1
```

*The API comes back after crashes and reboots. The nightly fare import retries up to 5 times after failures and stays down once it succeeds.*

You do not have to recreate a running container to change its policy. `docker update` changes it in place, and `docker inspect` shows the current policy and how many times Docker has restarted the container.

```bash
docker update --restart unless-stopped redis
docker inspect -f '{{.HostConfig.RestartPolicy.Name}} max={{.HostConfig.RestartPolicy.MaximumRetryCount}} restarts={{.RestartCount}}' fare-import
```

```plaintext
redis
on-failure max=5 restarts=2
```

*On Docker Engine 27 the output looks like this: update echoes the container name, inspect shows the policy, the retry limit and 2 restarts so far.*

> **Note**
> 
> A container started with `--rm` cannot have a restart policy. Docker refuses that combination, because one asks for the container to be deleted on exit and the other asks for it to come back.

---

## 4. Restart Policies in Docker Compose

In Compose, the same four policies go under the `restart` key, one per service. Here is the file Om ended up with.

```yaml
services:
  nginx:
    image: nginx:1.27
    ports:
      - "80:80"
    restart: unless-stopped
  api:
    image: busfare/api:4.8.1
    restart: unless-stopped
  worker:
    image: busfare/worker:4.8.1
    restart: unless-stopped
  redis:
    image: redis:7.4
    restart: unless-stopped
  report:
    image: busfare/report:4.8.1
    restart: "no"
    profiles: ["jobs"]
```

*Every long running service uses unless-stopped, and the report job never restarts.*

- **Quote "no":** the Compose docs write it as `"no"` because older YAML parsers read a bare no as the boolean false. Quoting is the safe habit.
- **profiles:** the report service only runs when asked, with `docker compose --profile jobs run --rm report` from a cron job, so a plain `up` never starts it.
- **deploy.restart_policy:** you may see this block with `condition`, `delay` and `max_attempts`. It comes from Docker Swarm. On a single server, the plain `restart` key is the clear choice.

Changing the `restart` value and running `docker compose up -d` recreates the affected containers with the new policy.

---

## 5. Crash Loops and Backoff

What happens when a container crashes the moment it starts, say because of a wrong database password? Docker does not restart it thousands of times a second. It waits 100 milliseconds before the first restart and doubles the delay on every failure, up to a cap of one minute. If the container then stays up for at least 10 seconds, the delay resets to 100 milliseconds.

![Backoff in two rows. First row: the container crashes with exit code 1. Docker waits 100 milliseconds, highlighted in yellow, then restarts it. It crashes again and the delay doubles. Second row: the delay grows to 200, 400 and 800 milliseconds, highlighted in yellow, capped at one minute. Once the container stays up for 10 seconds, shown in black, the delay resets to 100 milliseconds.](../images/docker-restart-policies/1796023383737-939360207.png)

*Docker slows down restarts of a crashing container instead of hammering the server.*

You can spot a crash loop straight from `docker ps`. The output below is from Om's VM during a bad worker deploy.

```bash
docker ps --filter name=worker
docker logs --tail 3 busfare-worker-1
```

```plaintext
CONTAINER ID   IMAGE                  COMMAND             CREATED         STATUS                         PORTS     NAMES
4c1e9a7b20f3   busfare/worker:4.8.1   "python worker.py"   3 minutes ago   Restarting (1) 7 seconds ago             busfare-worker-1
Traceback (most recent call last):
  File "/app/worker.py", line 12, in <module>
KeyError: 'RAZORPAY_WEBHOOK_SECRET'
```

`Restarting (1)` means the last exit code was 1. The restart policy is doing its job; the bug is a missing variable. A restart policy keeps a service alive through rare failures. It cannot fix a container that fails every single time, and with `always` or `unless-stopped` a broken container loops forever while `docker ps` keeps showing it. That is why the restart count is worth watching. For batch jobs, `on-failure:5` gives up after five tries and stays exited, which monitoring can catch.

---

## 6. What Restart Policies Do Not Cover

- **The daemon itself:** policies only work if dockerd starts at boot. On Ubuntu with the official Docker packages it does by default, but check with `systemctl is-enabled docker` and fix with `sudo systemctl enable --now docker`.
- **Unhealthy containers:** a container stuck in an `unhealthy` state is still running, so plain Docker and Compose do not restart it. Swarm replaces unhealthy tasks, and Kubernetes uses liveness probes.
- **Manual stops:** a container you stopped with `docker stop` or `docker compose stop` is not restarted by any policy until the daemon restarts, and with unless-stopped not even then.
- **Removed containers:** `docker compose down` removes containers, so there is nothing left to restart.

| Platform | Where the rule lives | Values |
|---|---|---|
| Docker run | --restart flag on the container | no, on-failure[:N], always, unless-stopped |
| Docker Compose | restart key on the service | Same four values |
| Kubernetes | restartPolicy on the pod spec | Always (default), OnFailure, Never |

> 💡 **The rule Om follows now**
> 
> Long running services get unless-stopped. Batch jobs that should retry get on-failure with a limit. One shot jobs that must never repeat get no. And the daemon must be enabled at boot, or none of it matters.

---

## 7. Om's Server, Fixed Properly

Here is the full fix Om shipped the following week. It took about an hour, including a test reboot.

1. **Check the daemon:** `systemctl is-enabled docker` printed `enabled`, so dockerd itself was fine.
2. **Set policies per service:** unless-stopped for nginx, api, the worker and redis.
3. **Move the report out of the always on stack:** it got `restart: "no"` and a `jobs` profile, and cron runs it once a night.
4. **Apply the change:** `docker compose up -d` recreated the containers with their new policies.
5. **Test a reboot on purpose:** `sudo reboot` at 2 PM on a quiet day, then `docker compose ps` showed every service Up within 40 seconds.
6. **Watch restart counts:** a small script prints each container's restart count every five minutes, and an alert fires if any number climbs.

```bash
#!/usr/bin/env bash
for c in $(docker ps -aq); do
  docker inspect -f '{{.Name}} {{.HostConfig.RestartPolicy.Name}} restarts={{.RestartCount}}' "$c"
done
```

*Prints every container's name, policy and restart count.*

```plaintext
/busfare-nginx-1 unless-stopped restarts=0
/busfare-api-1 unless-stopped restarts=0
/busfare-worker-1 unless-stopped restarts=0
/busfare-redis-1 unless-stopped restarts=0
```

Three months later the VM rebooted for another kernel patch at 2:45 AM. Every service was back in under a minute, the report ran exactly once that night, and nobody's phone rang.

---

## 8. Common Myths

**✅ Pros**

- Reality: restart policies are enforced by the Docker daemon, even after Compose has exited.
- Reality: always also restarts jobs that finished cleanly, which can repeat their work.
- Reality: plain Docker does not restart unhealthy containers; they are still running.
- Reality: a policy cannot fix a container that fails on every start; it only loops.

**❌ Cons**

- Myth: restart policies only work while docker compose up is running in a terminal.
- Myth: restart: always is the safest choice for every service.
- Myth: a healthcheck plus a restart policy restarts broken apps automatically.
- Myth: if a container keeps crashing, a restart policy will eventually fix it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No restart policy in production | Nothing comes back after a reboot | unless-stopped for long running services |
| always on one shot jobs | The job runs again and again | Use "no" or on-failure |
| always on services you stop for maintenance | They come back after the next reboot | Use unless-stopped |
| on-failure with an app that exits 0 on errors | Failures are never retried | Exit with a non zero code on errors |
| Ignoring restart counts | A crash loop hides behind Up status | Watch RestartCount and alert on it |
| Docker not enabled at boot | No policy runs after a reboot | systemctl enable --now docker |

---

## 10. Interview Questions on This Topic

Restart policies come up in Docker interviews and in on call scenario rounds.

| Question | What a strong answer includes |
|---|---|
| What restart policies does Docker support? | no, on-failure[:N], always, unless-stopped, and that no is the default |
| always vs unless-stopped? | Same for crashes; unless-stopped respects a manual stop across reboots |
| Which policy for a batch job? | on-failure with a limit, or no, never always |
| Does Docker restart an unhealthy container? | No; it is still running. Swarm or Kubernetes probes handle that |
| Who actually performs the restart? | The Docker daemon, which must start at boot |
| How do you spot a crash loop? | Restarting status in docker ps and RestartCount in docker inspect |

#### A weak answer and a strong one

> I always set restart: always so the container never goes down.

> I pick the policy per service. Long running services get unless-stopped, so they survive crashes and reboots but stay down if I stop them for maintenance. Batch jobs that should retry get on-failure with a limit, and one shot jobs get no, because always would rerun them after a clean exit. The daemon applies these, so I make sure Docker is enabled at boot, and I watch RestartCount because a policy can hide a crash loop.

The strong answer matches policies to workload types and shows awareness of what policies cannot do. That is the on call thinking interviewers want.

---

## 11. Try This Today

All you need is Docker on your laptop and 15 minutes. Nothing here costs money.

- **Watch on-failure:** run `docker run -d --name flaky --restart on-failure:3 busybox sh -c 'sleep 2; exit 1'`, wait 30 seconds, then check `docker inspect -f '{{.RestartCount}} {{.State.Status}}' flaky`. It should show 3 and exited.
- **Watch always on a clean exit:** run `docker run -d --name loop --restart always busybox sh -c 'echo done'` and see the restart count climb even though every run succeeds.
- **Compare manual stops:** start two sleeping busybox containers, one with always and one with unless-stopped, stop both, then restart Docker Desktop and see which comes back.
- **Clean up:** `docker rm -f flaky loop` and the two test containers.

---

## 12. Key Takeaways

- Docker has four restart policies: no (the default), on-failure[:N], always and unless-stopped.
- The Docker daemon applies them, so dockerd must be enabled at boot for reboots to recover.
- unless-stopped suits long running services; on-failure suits retryable batch jobs; no suits one shot jobs.
- Crash loops back off from 100 ms up to one minute; watch RestartCount to catch them.
- Policies do not restart unhealthy containers and cannot fix a container that always fails.
- Next up is **Health Checks**, which shows how to tell Compose when a service is truly working, not just running.
