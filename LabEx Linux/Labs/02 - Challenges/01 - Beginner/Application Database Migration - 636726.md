# Application Database Migration

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Server Connection, Database Lifecycle, Elevated Privileges, User Accounts, Authentication, Privileges, Bulk Loading, Table Design, Input Redirection, File Searching, MySQL Client, Select Queries |
| Lab page | [https://labex.io/labs/application-database-migration-636726](https://labex.io/labs/application-database-migration-636726) |

> In this challenge, you will set up a database environment for a new application and migrate legacy data.

## Steps

1. Introduction
2. Create Application Database *(checked)*
3. Configure Access Control *(checked)*
4. Migrate Legacy Data *(checked)*
5. Validate Migration *(checked)*
6. Summary

---

## 1. Introduction

You are a Junior DevOps Engineer at a fast-growing tech startup. The development team has just finished the MVP (Minimum Viable Product) for a new inventory management system. They have provided a database schema dump named `schema.sql` from their local development environment.

Your mission is to prepare the production-ready database server. The database service is already installed, but you need to create a dedicated database for the application, secure it with a specific user account, and finally, restore the provided data so the application can go live. The clock is ticking, and the team is waiting for the database connection string!

In this challenge, you will demonstrate your ability to:

1. Create a new database.
2. Create a database user with specific privileges.
3. Import data from a SQL file.
4. Verify the integrity of the migration.

## 2. Create Application Database

The database engine (`mysql` service) is already installed and running on your server. Your first task is to create the specific container for the application's data. The application is configured to look for a database named `inventory`.

### Tasks

1. Log in to the MySQL shell as the `root` user.
2. Create a new database named `inventory`.

### Requirements

- The database name must be exactly `inventory`.
- You can use `sudo mysql` to log in as root (Socket authentication is enabled by default on Ubuntu).

### Examples

After creation, running `SHOW DATABASES;` in MySQL should list an entry named `inventory`.

### Hints

<details>
<summary>Hint: SQL Command</summary>

The command to create a database is `CREATE DATABASE db_name;`.

</details>

<details>
<summary>Hint: Login</summary>

Use `sudo mysql` to access the database shell as the superuser.

</details>

*This step is checked by the lab.*

## 3. Configure Access Control

For security reasons, the application should not connect to the database as the `root` user. You need to create a dedicated user account for the application manager.

### Tasks

1. Create a new database user named `manager` that can connect from `localhost`.
2. Set the password for this user to `Password123` (Case sensitive).
3. Grant this user full privileges **only** on the `inventory` database.
4. Apply restrictions.

### Requirements

- User: `manager`
- Host: `localhost`
- Password: `Password123`
- Permissions: `ALL PRIVILEGES` on `inventory.*`.

### Examples

After this step, the account `manager@localhost` should be able to connect successfully, but its permissions should be limited to the `inventory` database.

### Hints

<details>
<summary>Hint: Create User Syntax</summary>

`CREATE USER 'user'@'host' IDENTIFIED BY 'password';`

</details>

<details>
<summary>Hint: Grant Syntax</summary>

`GRANT [PRIVILEGES] ON [DB_NAME].* TO 'user'@'host';`

</details>

*This step is checked by the lab.*

## 4. Migrate Legacy Data

The developers have provided a file named `schema.sql` located in `~/project/schema.sql`. This file contains the table structure and some initial seed data. You need to import this file into your newly created `inventory` database.

### Tasks

1. Locate the `schema.sql` file.
2. Import the contents of `schema.sql` into the `inventory` database.

### Requirements

- The data must be imported into `inventory`.
- The table `products` must be created through this import.

### Examples

After the import, `inventory` should contain a table named `products`, and that table should include rows such as `Gaming Laptop`.

### Hints

<details>
<summary>Hint: Input Redirection</summary>

You can use the `<` operator to feed a file into the mysql command: `mysql ... < file.sql`.

</details>

*This step is checked by the lab.*

## 5. Validate Migration

The migration should be complete. As a final verification step, you need to independently verify that the `manager` user can access the data. This simulates the application's connection attempt.

### Tasks

1. Run a command to list the tables in the `inventory` database using the `manager` user's credentials.

### Requirements

- Use the `mysql` command line tool.
- Authenticate as `manager`.
- Connect to the `inventory` database.
- Execute `SHOW TABLES;`.

### Examples

The result should list at least one table, and `products` should appear in that output.

### Hints

<details>
<summary>Hint: One-liner</summary>

You can pass a query directly using the `-e` flag: `mysql -u user -p -D dbname -e "QUERY"`.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully prepared the database environment for the new application.

In this challenge, you learned how to:

- Create a dedicated database for an application.
- Secure the database by creating a specific user with limited privileges.
- Migrate data by restoring a SQL dump file.
- Verify the database structure and user access.

The database is now ready for the application to go live!

