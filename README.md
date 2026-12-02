# Browser Automation Setup Guide for Cloudflare turnstile bypass – Python and Ruby

## 1. Overview

This guide explains how developers can configure and execute browser automation scripts using Python and Ruby with Playwright and Browserless.

Two implementations are covered:

1. **Python implementation** – Uses Python Playwright and Requests.
2. **Ruby implementation** – Uses Ruby 2.4, Playwright Ruby Client, and Node.js Playwright Core.

Both implementations connect to a remote Chromium browser through Browserless rather than launching a local browser.

**Target website:** Configure the required website URL in the respective automation script.

## 2. Common Prerequisites

The following are required for both implementations:

- Active Browserless account.
- Valid Browserless API token.
- Access to the target website.
- Internet connectivity.
- Access to the project source code.

### Browserless Configuration

The scripts use the Browserless Unblock API endpoint to initialize a browser session and obtain a WebSocket endpoint.

The general workflow is:

1. Send an HTTP POST request to the configured Browserless endpoint.
2. Receive the `browserWSEndpoint` in the response.
3. Append the Browserless token to the WebSocket endpoint as a query parameter.
4. Connect Playwright to the remote Chromium browser.
5. Locate and reuse the existing browser context and target website page.

**Security note:** Store the Browserless token in an environment variable named `BROWSERLESS_TOKEN`. Do not hardcode credentials in source files or commit them to the repository.

## 3. Python Implementation

### 3.1 Prerequisites

| Component | Requirement |
|---|---|
| Python | Python 3.x |
| pip | Available with Python |
| Playwright | Python package |
| Requests | Python HTTP library |
| Browser | Remote Browserless Chromium |

### 3.2 Environment Setup

Create and activate a virtual environment.

**Windows (PowerShell):**

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
```

**Linux:**

```bash
python3 -m venv venv
source venv/bin/activate
```

### 3.3 Install Dependencies

```bash
pip install playwright requests
```

No local Chromium installation is required when the script connects exclusively to Browserless.

### 3.4 Configure Browserless Token

**Windows (PowerShell):**

```powershell
$env:BROWSERLESS_TOKEN = "YOUR_BROWSERLESS_TOKEN"
```

**Linux:**

```bash
export BROWSERLESS_TOKEN="YOUR_BROWSERLESS_TOKEN"
```

### 3.5 Run the Python Script

Execute the Python automation script:

```bash
python <python_script_name>.py
```

Replace `<python_script_name>` with the actual script name.

## 4. Ruby Implementation

### 4.1 Prerequisites

| Component | Requirement |
|---|---|
| Ruby | Ruby 2.4.10 |
| RubyGems | Available with Ruby |
| Node.js | Node.js 22 LTS |
| npm | Installed with Node.js |
| Playwright Ruby Client | 1.47.0 |
| Playwright Core | 1.47.1 |
| Browser | Remote Browserless Chromium |

**Note:** Node.js is required by the Playwright Ruby Client to execute its Playwright driver. It is not used to implement the browser automation logic.

### 4.2 Verify Installed Software

```powershell
ruby -v
gem -v
node -v
npm -v
```

Ensure Ruby, Node.js, npm, and RubyGems are available from the terminal.

### 4.3 Install Ruby Dependencies

Install the Playwright Ruby Client:

```powershell
gem install playwright-ruby-client -v 1.47.0
```

Install the supporting dependencies:

```powershell
gem install logger -v 1.4.3
gem install concurrent-ruby -v 1.3.4
gem install mime-types -v 3.6.0
```

### 4.4 Install Playwright Core

Navigate to the Ruby project directory:

```powershell
cd path\to\project
```

Install the matching Playwright Core version:

```powershell
npm install playwright-core@1.47.1
```

This creates the local `node_modules` directory containing the Playwright CLI.

Verify the installation:

```powershell
.\node_modules\.bin\playwright-core.cmd --version
```

### 4.5 Configure Playwright in Ruby

The Ruby script must point to the locally installed Playwright Core CLI.

**Windows:**

```ruby
require 'playwright'

Playwright.create(
  playwright_cli_executable_path: './node_modules/.bin/playwright-core.cmd'
) do |playwright|

  # Browserless connection and automation logic

end
```

**Linux:**

```ruby
Playwright.create(
  playwright_cli_executable_path: './node_modules/.bin/playwright-core'
) do |playwright|

  # Browserless connection and automation logic

end
```

Run the Ruby script from the project directory so the relative CLI path resolves correctly.

### 4.6 Configure Browserless Token

**Windows (PowerShell):**

```powershell
$env:BROWSERLESS_TOKEN = "YOUR_BROWSERLESS_TOKEN"
```

**Linux:**

```bash
export BROWSERLESS_TOKEN="YOUR_BROWSERLESS_TOKEN"
```

### 4.7 Run the Ruby Script

```powershell
ruby <ruby_script_name>.rb
```

Replace `<ruby_script_name>` with the actual script name.

## 5. Browserless Connection Workflow

Both implementations follow the same high-level connection flow:

```text
Automation Script
       |
       v
Browserless Unblock API
       |
       v
Receive browserWSEndpoint
       |
       v
Append Browserless Token
       |
       v
Connect Playwright over CDP
       |
       v
Find Existing Browser Context/Page
       |
       v
Target Website

```

The Ruby implementation reuses the existing Browserless browser context and locates the target website page rather than creating an unrelated local browser session.

## 6. Important Implementation Notes

### Browserless Authentication

- The Browserless API token is required for the initial HTTP request.
- The token must also be appended to the returned WebSocket endpoint.
- Do not hardcode the token in Python or Ruby source files.
- Do not commit credentials or tokens to the repository.

### Existing Browser Context

The automation should reuse the existing browser page returned by the Browserless session.

The script should verify that the page URL matches the configured target website.

If the expected page cannot be found, the script should raise an appropriate error rather than silently creating an unrelated context.


### Timeout Configuration

Use milliseconds for Playwright timeout values.

**Python:**

```python
TIMEOUT = 30000  # 5 minutes
```

**Ruby:**

```ruby
TIMEOUT = 5 * 60 * 100
```

Choose timeouts based on the operation being performed.

## 7. Troubleshooting

| Issue | Possible Resolution |
|---|---|
| `node` is not recognized | Install Node.js and reopen PowerShell. |
| `npm` is not recognized | Verify npm was installed with Node.js and is available in PATH. |
| `fnm` is not recognized | Install Node.js directly or install fnm separately if version management is required. |
| Ruby cannot load Playwright | Verify the Playwright Ruby Client installation and Ruby gem paths. |
| Playwright CLI not found | Run npm installation from the Ruby project directory and verify `node_modules/.bin`. |
| Browserless returns 401 | Verify the token and ensure it is appended to the returned WebSocket endpoint. |
| Target website page not found | Verify the Browserless session was initialized successfully and inspect the available browser contexts and pages. |
| Cloudflare challenge appears | Complete the verification manually through the authorized browser session. |
| Ruby dependency conflicts | Verify the installed gem versions and Ruby 2.4 compatibility. |

## 8. Developer Execution Checklist

Before running either implementation:

- [ ] Verify the required runtime is installed.
- [ ] Install the implementation-specific dependencies.
- [ ] Configure `BROWSERLESS_TOKEN`.
- [ ] Verify the Browserless endpoint configuration.
- [ ] Configure the target website URL.
- [ ] Confirm network access to Browserless and the target website.
- [ ] Execute the appropriate script.
- [ ] Verify that the target website loads successfully.
- [ ] Complete any required manual verification.
- [ ] Continue with authorized login and data retrieval.

## 9. Quick Reference – Execution Commands

### Python

```bash
# Create environment
python -m venv venv

# Activate environment (Windows)
.\venv\Scripts\Activate.ps1

# Install dependencies
pip install playwright requests

# Configure token (Windows)
$env:BROWSERLESS_TOKEN = "YOUR_BROWSERLESS_TOKEN"

# Run script
python <python_script_name>.py
```

### Ruby

```powershell
# Install Ruby dependencies
gem install playwright-ruby-client -v 1.47.0
gem install logger -v 1.4.3
gem install concurrent-ruby -v 1.3.4
gem install mime-types -v 3.6.0

# Install Playwright Core
npm install playwright-core@1.47.1

# Configure token
$env:BROWSERLESS_TOKEN = "YOUR_BROWSERLESS_TOKEN"

# Run script
ruby <ruby_script_name>.rb
```

## 10. Version Compatibility Reference

| Component | Python Implementation | Ruby Implementation |
|---|---|---|
| Runtime | Python 3.x | Ruby 2.4.10 |
| Browser automation | Playwright Python | Playwright Ruby Client 1.47.0 |
| Playwright driver | Managed by Python package | Playwright Core 1.47.1 |
| Node.js | Not required by this implementation | Node.js 22 LTS |
| Browser execution | Browserless | Browserless |
| Authentication | Environment variable | Environment variable |
