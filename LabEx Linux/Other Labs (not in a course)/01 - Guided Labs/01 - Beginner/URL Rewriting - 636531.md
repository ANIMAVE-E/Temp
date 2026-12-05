# URL Rewriting

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Creation, Terminal File Editing, Connectivity Testing, Service Control, Elevated Privileges, Command Pipelines |
| Lab page | [https://labex.io/labs/url-rewriting-636531](https://labex.io/labs/url-rewriting-636531) |

> In this lab, you will learn how to enable the Apache mod_rewrite module and create URL rewrite rules in an .htaccess file to make URLs cleaner and more user-friendly.

## Steps

1. Introduction
2. Enable the Rewrite Module *(checked)*
3. Create a Static Rewrite Rule *(checked)*
4. Create a Dynamic Rewrite Rule *(checked)*
5. Test the Rewrite Rules *(checked)*
6. Summary

---

## 1. Introduction

Have you ever noticed that some websites have "ugly" URLs like `http://example.com/product.php?id=123`, while others have "pretty" URLs like `http://example.com/product/123`?

The secret behind this is **URL rewriting**. The web server translates a clean external URL into the internal path or script pattern the application actually uses. The user sees the readable URL, while the server handles the mapping behind the scenes.

URL rewriting became important as websites grew more dynamic. Clean URLs are easier for humans to read, easier to bookmark, and often better for site structure and search visibility.

The key idea is that the URL seen by the client does not have to match the literal filename or script path on disk. The server can translate between public URL structure and internal application routing.

In this lab, you will:

1. **Enable the Module**: Turn on `mod_rewrite`, the Apache feature that handles translation.
2. **Create a Static Rule**: Map a simple word (like `/info`) to a specific file (`info.html`).
3. **Create a Dynamic Rule**: Map a complex path (like `/product/123`) to a script with parameters (`product.php?id=123`).
4. **Test**: Verify that your rules are working correctly.

## 2. Enable the Rewrite Module

Apache uses a module called `mod_rewrite` to handle URL rewriting. By default, this module is often disabled.

This is another example of Apache's module-based architecture. Rewrite capability is not a separate server; it is an optional feature added to Apache through a module.

First, check if the module is currently active:

```bash
apache2ctl -M | grep rewrite
```

If you see no output, the module is disabled.

Enable the module using the `a2enmod` command:

```bash
sudo a2enmod rewrite
```

You should see a message confirming that the module is being enabled.

For the changes to take effect, restart Apache:

```bash
sudo service apache2 restart
```

Verify again that the module is active:

```bash
apache2ctl -M | grep rewrite
```

You should now see `rewrite_module` listed.

*This step is checked by the lab.*

## 3. Create a Static Rewrite Rule

Now we will create a simple rewrite rule. We want users to be able to access `http://localhost/info` and see the content of `info.html`.

First, create the `info.html` file in your project directory (which has been configured as the document root):

```bash
echo "<h1>This is the Info Page</h1>" > ~/project/info.html
```

Next, create an `.htaccess` file in the same directory:

```bash
nano ~/project/.htaccess
```

Add the following configuration:

```apache
RewriteEngine On
RewriteRule ^info$ info.html [L]
```

- `RewriteEngine On`: Turns on the rewriting capability for this directory.
- `RewriteRule`: The directive that defines a rule.
- `^info$`: The pattern to match. `^` means "start of string" and `$` means "end of string", so it strictly matches the URL path "info".
- `info.html`: The file to serve when the pattern matches.
- `[L]`: The "Last" flag. It tells Apache to stop processing more rules if this one matches.

This pattern-target structure is the foundation of rewrite logic. You define what incoming URL should match, and what internal path or rewritten request should replace it.

Save and exit `nano` (`Ctrl+X`, `Y`, `Enter`).

Test the rule using `curl`:

```bash
curl http://localhost/info
```

You should see "This is the Info Page".

*This step is checked by the lab.*

## 4. Create a Dynamic Rewrite Rule

Now for something more powerful: handling dynamic parameters. We want users to visit `/product/123` and have Apache serve `/product.php?id=123`.

First, create the PHP script `product.php` that will handle the request:

```bash
nano ~/project/product.php
```

Add this code:

```php
<?php
if (isset($_GET['id'])) {
    echo "Product ID: " . $_GET['id'];
} else {
    echo "No Product ID specified.";
}
?>
```

Save and exit.

Now, edit your `.htaccess` file to add the new rule:

```bash
nano ~/project/.htaccess
```

Add this line **below** `RewriteEngine On`:

```apache
RewriteRule ^product/([0-9]+)$ product.php?id=$1 [L]
```

Your file should now look like this:

```apache
RewriteEngine On
RewriteRule ^info$ info.html [L]
RewriteRule ^product/([0-9]+)$ product.php?id=$1 [L]
```

Breakdown of the new rule:

- `^product/`: Matches URLs starting with "product/".
- `([0-9]+)`: Matches one or more digits (`0-9`). The parentheses `()` capture this number so we can use it.
- `product.php?id=$1`: The target. `$1` places the captured number (the ID) into the query string.

This is where rewriting becomes more powerful than a simple redirect. Apache can internally transform a friendly path into the query-string format that the backend script expects.

Save and exit.

*This step is checked by the lab.*

## 5. Test the Rewrite Rules

Let's confirm that your dynamic rewrite rule works correctly.

Run the following command to request product ID 123:

```bash
curl http://localhost/product/123
```

You should see: `Product ID: 123`

Try another number:

```bash
curl http://localhost/product/999
```

You should see: `Product ID: 999`

Now, let's see what happens if we provide invalid input (letters instead of numbers). Since our regex `([0-9]+)` only accepts digits, this should fail to match the rule and result in a 404 error (unless there is a real file named "abc").

```bash
curl -I http://localhost/product/abc
```

You should see `HTTP/1.1 404 Not Found`.

This confirms your rule is precise and only accepts numeric IDs.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully configured URL rewriting. You learned how to:

- Enable the `mod_rewrite` module.
- Configure `.htaccess` to handle rewrite rules.
- Create static rules to map simple paths to files.
- Create dynamic rules using Regular Expressions to capture URL segments and pass them as parameters.

These techniques are standard practice for building clean, user-friendly, and SEO-optimized URLs in web applications.

