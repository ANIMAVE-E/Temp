# Configuration Files

*CI/CD › Environment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-configuration-files

A configuration file declares application settings in a structured readable format kept separate from the actual application code itself.

This topic covers configuration files specifically complementing environment variables and secrets covered in the two previous topics.

They suit more complex structured configuration better than a flat list of individual environment variables typically can.

The next topic parameterization covers how a pipeline itself can be made reusable across different targets using a similar underlying idea.

---

## 1. What is It?

A configuration file is a structured file commonly YAML or JSON declaring application settings separately from the application code.

- Kept as a distinct file separate from the actual application source code
- Well suited to structured hierarchical configuration that a flat variable list handles poorly

![A configuration file declares application settings in a structured way separate from the code itself](../images/ci-cd-configuration-files/1785625169661-976293843.png)

*The core role this file type plays*

---

## 2. Why Do We Need It?

Complex configuration involving nested settings or lists becomes unwieldy when forced entirely into individual flat environment variables.

- Handles complex structured or hierarchical configuration far more cleanly than flat variables
- Keeps related configuration values grouped together in one clear readable place

---

## 3. Real-World Use Case

An application loads a different configuration file depending on which environment it is currently running in selected through one single variable.

```bash
$ NODE_ENV=production node server.js
// loads config/production.yaml
```

---

## 4. How It Works

![Separate configuration files exist for development staging and production environments](../images/ci-cd-configuration-files/1785625171035-385469337.png)

*A common straightforward way to organize this kind of file*

1. The application determines which environment it is currently running in
2. It loads the corresponding configuration file for that specific environment
3. Settings from that file configure the application for the remainder of its execution

---

## 5. Syntax

![A configuration file is version controlled tracked alongside the application code it actually configures](../images/ci-cd-configuration-files/1785625172467-5620432.png)

*A useful common property of this approach*

```yaml
# config/production.yaml
database:
  host: db.example.com
  poolSize: 20
logging:
  level: warn
```

- Nested structure here handles related settings far more cleanly than flat variables would
- Sensitive values within this file should still be handled as secrets not committed directly

---

## 6. Hands-On Example

- Create separate configuration files for a development and a production environment
- Configure an application to load the correct file based on its current environment
- Confirm each environment actually picks up its own distinct settings correctly

```bash
$ NODE_ENV=production node -e "console.log(require('./config'))"
```

---

## 7. Output and its Explanation

```bash
{ database: { host: 'db.example.com', poolSize: 20 } }
```

- This confirms the production configuration file was actually loaded correctly
- Running the same command with NODE_ENV=development would load a genuinely different file

---

## 8. Production Example

Production setups commonly layer a shared base configuration file with a smaller environment specific override file avoiding needless duplication between them.

```text
# base.yaml + production-override.yaml merged at load time
```

This layered approach keeps shared settings defined once while still allowing environment specific overrides where genuinely needed.

---

## 9. Best Practices

- Keep sensitive values out of configuration files using a proper secrets mechanism instead
- Layer a shared base configuration with smaller environment specific overrides
- Version control configuration files alongside the application code they actually configure

---

## 10. Common Mistakes

- Placing a sensitive value directly inside a version controlled configuration file
- Duplicating the same settings across every environment file instead of using a shared base

| Mistake | Consequence |
|---|---|
| Sensitive value in a config file | Secret exposed in version control history same risk as hardcoding it in code |
| Settings duplicated across every file | A shared setting change requires updating several files instead of just one |

---

## 11. Security Performance & Cost Optimization

Keeping configuration files free of sensitive values avoids duplicating the exact risk that a dedicated secrets mechanism already exists to solve.

---

## 12. Limitations

A configuration file typically requires an application restart to actually take effect unlike some dynamic configuration systems.

It also cannot safely hold a genuine secret that responsibility belongs to a dedicated secrets mechanism instead.

---

## 13. Debugging & Troubleshooting

![An application using the wrong settings should prompt confirming the correct configuration file actually got loaded](../images/ci-cd-configuration-files/1785625174387-420402054.png)

*The essential first step in this kind of investigation*

| Symptom | Fix |
|---|---|
| Application using unexpected settings | confirm the correct configuration file actually got loaded for this environment |
| Setting change has no effect | confirm the application was actually restarted after the file changed |

---

## 14. Key Takeaways

- A configuration file declares structured application settings separate from the code
- It handles complex hierarchical configuration far better than flat environment variables
- Sensitive values still belong in a proper secrets mechanism never directly in this file
- Wrong settings usually trace back to the wrong configuration file actually being loaded
