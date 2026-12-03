# Environment Configuration

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-environment-configuration

Environment configuration genuinely provides distinct value for dev staging and prod tying together variables secrets and validation loaded at script startup.

This closing topic of the course covers environment configuration genuinely tying together nearly every single real category covered throughout this entire course.

It directly reuses environment variables secrets management and validation covered in dedicated depth across nearly every earlier category of this course.

This wraps up the DevOps scripting module the Scripting category and the entire course covering CI/CD Monitoring Security SRE and Scripting.

---

## 1. What is It?

Environment configuration genuinely provides distinct value for dev staging and prod loaded at script startup.

- Genuinely actually provides a distinct real appropriate value a URL a credential or a setting per environment
- Genuinely actually loaded at a script's very startup before any further real environment-dependent logic runs

![Environment configuration genuinely actually provides a distinct appropriate real value for dev staging and prod](../images/scripting-environment-configuration/1785689241538-517538378.png)

*The core defining purpose this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real script needs to actually behave appropriately differently across dev staging and an actual real production environment.

- Enables a genuine real script to actually behave appropriately across dev staging and a real production environment
- Directly reuses environment variables secrets management and validation covered throughout nearly this entire course

---

## 3. Real-World Use Case

A deployment script genuinely loads a distinct real configuration file based on its actual given target environment argument.

```bash
#!/bin/bash
set -euo pipefail
ENV=$1
source "config/${ENV}.env"
echo "Deploying to $DEPLOY_URL"
```

---

## 4. How It Works

![Environment configuration genuinely directly ties together variables secrets and validation covered throughout this entire course](../images/scripting-environment-configuration/1785689243191-251577725.png)

*The essential unifying role this closing topic actually plays across the entire complete course*

1. A script genuinely actually validates its given real environment argument directly reusing validation covered earlier
2. It genuinely actually loads the correct corresponding real configuration directly reusing environment variables
3. It genuinely actually retrieves any real required secret securely directly reusing secrets management from the Security category

---

## 5. Syntax

![Environment configuration is genuinely actually loaded at a script's very startup before any further real logic runs](../images/scripting-environment-configuration/1785689244840-713604146.png)

*The essential foundational timing this specific practice actually relies on directly*

```bash
#!/bin/bash
set -euo pipefail

if [[ ! "$1" =~ ^(dev|staging|prod)$ ]]; then
  echo "Usage: $0 <dev|staging|prod>" >&2
  exit 1
fi

ENV=$1
source "config/${ENV}.env"
DB_PASSWORD=$(aws secretsmanager get-secret-value --secret-id "${ENV}/db-password" --query SecretString --output text)
```

- This genuine complete example directly ties together validation environment variables and secrets management
- This directly reuses AWS Secrets Manager covered in dedicated depth in the Security category earlier in this course

---

## 6. Hands-On Example

- Review one of your own existing scripts for a genuine hardcoded environment-specific value worth extracting
- Extract this genuine value into a real separate configuration file per environment following this topic's pattern
- Add genuine upfront validation confirming the actual given environment argument is genuinely actually valid

```bash
$ ./deploy.sh invalid_env
```

---

## 7. Output and its Explanation

```text
Usage: ./deploy.sh <dev|staging|prod>
```

- This genuine clear immediate error confirms validation actually correctly caught this real invalid environment argument
- This directly reuses validation covered in dedicated depth in the error handling and debugging module of this category

---

## 8. Production Example

Production organizations commonly maintain a genuine separate dedicated configuration file per environment never hardcoding an environment-specific value.

```text
# production convention: dev.env, staging.env, prod.env,
# each genuinely, actually maintained separately, never hardcoded inline
```

This directly reuses environment promotion covered in dedicated depth in the CI/CD category the very first category in this course.

---

## 9. Best Practices

- Validate a genuine given environment argument at a script's very start directly reusing validation covered earlier
- Maintain a genuine separate configuration file per environment never hardcoding an environment-specific value
- Retrieve a genuine real secret securely at runtime directly reusing secrets management from the Security category

---

## 10. Common Mistakes

- Hardcoding a genuine environment-specific value directly in a script rather than actually loading it from configuration
- Never validating a genuine given environment argument allowing a real script to run against the wrong environment

| Mistake | Consequence |
|---|---|
| Environment-specific value hardcoded directly in a script | A genuine real update requires modifying and redeploying the actual script itself |
| Environment argument never validated | A genuine real script could run against the wrong unintended actual environment |

---

## 11. Security Performance & Cost Optimization

Loading a genuine secret securely at runtime rather than hardcoding it directly reuses the secrets management discipline from the Security category.

---

## 12. Limitations

Environment configuration genuinely actually provides the right value it does not by itself guarantee the underlying real environment itself is actually healthy.

A genuinely large number of environment-specific config files can drift out of sync without a real periodic consistency review.

---

## 13. Debugging & Troubleshooting

![A script running against the wrong environment reveals environment configuration was genuinely actually loaded incorrectly](../images/scripting-environment-configuration/1785689246487-131553035.png)

*The correct direct diagnosis for this serious entirely preventable real and potentially costly mistake*

| Symptom | Fix |
|---|---|
| A genuine real script ran against the wrong actual unintended environment | configuration was loaded incorrectly add validation now |
| A genuine required secret was not actually found at runtime | verify the actual correct secret name and environment scoping |

---

## 14. Key Takeaways

- Environment configuration genuinely actually provides a distinct appropriate value per environment
- It should genuinely always be validated and loaded at a script's very startup before further logic runs
- It directly ties together variables secrets management and validation covered throughout this entire course
- A script running against the wrong environment reveals configuration was genuinely actually loaded incorrectly
