---
name: security-check
description: Use when writing or reviewing code that handles user input, logins, databases, file uploads, secrets, or network requests (web apps, APIs, forms). Checks for the most common vulnerabilities.
---

# Security check

Review the code that touches untrusted input. Report concrete findings with file and line, not generic advice.

## Checklist
1. **Injection**
   - SQL: queries must use parameterized statements / prepared statements, never string concatenation with user input.
   - Shell: no user input in shell commands. If unavoidable, use argument arrays, not a shell string.
   - HTML/JS output: escape user content on output (XSS). Check templates and echoed values.
2. **Authentication and sessions**
   - Passwords hashed with a modern algorithm (bcrypt, argon2, or the language's built-in `password_hash`), never plain text or fast hashes like MD5/SHA1.
   - Session cookies: HttpOnly, Secure, SameSite. Regenerate the session ID after login.
   - Login and reset endpoints have rate limiting.
3. **Authorization**
   - Every protected route checks who the user is AND whether they may touch this specific record (no "just hide the button").
   - IDs from the client are never trusted to imply ownership.
4. **Secrets**
   - No API keys, passwords, or tokens in code or git history. They belong in environment variables or an ignored config file.
   - `.env` and similar files are in `.gitignore`.
5. **Files and uploads**
   - Validate type and size server-side. Store outside the web root or with a safe generated name. Never use a user-supplied path directly (path traversal).
6. **CSRF and requests**
   - State-changing requests need CSRF protection. Validate and limit any URL the server fetches on the user's behalf (SSRF).
7. **Errors and logging**
   - Do not show stack traces or SQL errors to users. Do not log passwords or tokens.
8. **Dependencies**
   - Flag outdated or unmaintained packages if you notice them.

## Output
List findings as **High / Medium / Low** with the exact location, how it could be abused in one sentence, and the fix. If the code looks fine for an item, skip it. Do not pad the report.

Only analyze and fix code the user owns or is authorized to test.
