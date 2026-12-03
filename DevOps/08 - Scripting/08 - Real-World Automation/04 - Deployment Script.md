# Deployment Script

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-deployment-script

A deployment script genuinely ties together validation error handling and exit codes running sequential stages with a genuine real rollback on failure.

This topic covers deployment scripts specifically a genuinely distinct real automation task actually rolling out a new version rather than just checking one.

It directly reuses the health check script covered in the previous topic as the exact real verification step this script actually relies on.

The next topic file monitoring covers a genuinely distinct real automation task watching for a change rather than actually performing a defined action.

---

## 1. What is It?

A deployment script genuinely ties together validation error handling and exit codes running sequential stages.

- A genuine real complete script that actually rolls out a new application version following a defined real sequence
- Ties together validation error handling and exit codes every one covered in dedicated depth in an earlier module

![A deployment script genuinely actually ties together validation error handling and exit codes from earlier modules](../images/scripting-deployment-script/1785688810092-275795961.png)

*The core unifying purpose this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real manual deployment process is slow inconsistent and prone to an actual real human error.

- Replaces a genuine real slow inconsistent manual deployment process with a fast reliable actual automated one
- Directly reuses the health check script covered in the previous topic as the actual real verification step needed

---

## 3. Real-World Use Case

An organization genuinely runs an automated deployment script building deploying and verifying its real new version in one single consistent actual run.

```bash
#!/bin/bash
set -euo pipefail
npm run build
rsync -avz dist/ user@server:/var/www/app/
ssh user@server "systemctl restart myapp"
./health-check.sh || { echo "Deployment verification failed" >&2; exit 1; }
```

---

## 4. How It Works

![A deployment script genuinely actually runs build deploy and verify in that real deliberate sequential order](../images/scripting-deployment-script/1785688811628-818166363.png)

*The essential foundational structure this specific script actually follows directly*

1. A script genuinely actually builds the real new application version following the standard error handling header
2. It genuinely actually deploys this real built version to its actual target environment following an established process
3. It genuinely actually verifies this real new deployment directly reusing the health check script covered previously

---

## 5. Syntax

![A failed verification genuinely actually triggers a real automatic rollback restoring the previous known good version](../images/scripting-deployment-script/1785688813096-976217202.png)

*The essential protective safety mechanism this specific script actually should incorporate*

```bash
deploy_new_version() { rsync -avz dist/ user@server:/var/www/app/; }
rollback() { ssh user@server "systemctl start myapp-previous"; }

deploy_new_version
if ! ./health-check.sh; then
  echo "Rolling back..." >&2
  rollback
  exit 1
fi
```

- This genuine automatic rollback directly reuses rollback strategies covered in dedicated depth in the CI/CD category
- This directly reuses functions covered in dedicated depth in an earlier module of this category

---

## 6. Hands-On Example

- Write a genuine simple deployment script following the build deploy verify sequence shown in this topic
- Integrate your own real health check script from the previous topic as the actual real verification step
- Add a genuine basic rollback function testing that it actually correctly triggers on a real simulated failure

```bash
$ ./deploy.sh; echo "Exit code: $?"
```

---

## 7. Output and its Explanation

This genuine command reveals the actual real final exit code of the entire deployment script confirming success or an actual real failure.

- This directly reuses exit status covered in dedicated depth in the previous module of this category

---

## 8. Production Example

Production organizations commonly run a genuine deployment script as one real defined stage within a larger actual CI/CD pipeline.

```text
# CI/CD pipeline stage: deployment script runs,
# genuinely, actually gated by every, earlier, real pipeline check
```

This directly reuses pipeline design covered in dedicated depth in the CI/CD category earlier in this course.

---

## 9. Best Practices

- Always verify a genuine real deployment immediately after it completes following the health check pattern shown earlier
- Implement a genuine automatic rollback triggered the moment a real verification step actually fails
- Apply the standard error handling header set -euo pipefail to every single genuine deployment script

---

## 10. Common Mistakes

- Deploying a genuine new version without any real automated verification step actually following it
- Lacking a genuine automatic rollback requiring a slow real manual recovery after an actual failed deployment

| Mistake | Consequence |
|---|---|
| No verification step follows the deployment | A genuine real broken deployment could remain live undetected for a while |
| No automatic rollback mechanism exists | Recovery from a genuine real failed deployment requires a slow manual effort |

---

## 11. Security Performance & Cost Optimization

An automated genuine deployment script directly reduces the real ongoing manual effort and risk of a human actual error.

---

## 12. Limitations

A deployment script genuinely actually automates a known defined process it cannot by itself handle a genuine truly novel unforeseen failure mode.

A genuinely very large application build can take real meaningful time worth caching a dependency to speed up future runs.

---

## 13. Debugging & Troubleshooting

![A broken deployment never being rolled back reveals the deployment script genuinely actually lacked a real verification step](../images/scripting-deployment-script/1785688814607-535200910.png)

*The correct direct diagnosis for this serious entirely preventable real gap*

| Symptom | Fix |
|---|---|
| A genuine real broken deployment was never actually rolled back | a verification step was missing add one and a rollback |
| A deployment script genuinely actually fails at an unclear real stage | add logging at each stage directly reusing an earlier module |

---

## 14. Key Takeaways

- A deployment script genuinely actually ties together validation error handling and exit codes
- It genuinely actually runs build deploy and verify in that real deliberate sequential order
- A failed verification should genuinely trigger a real automatic rollback to a previous known good version
- A broken unrolled-back deployment reveals the script genuinely actually lacked a verification step
