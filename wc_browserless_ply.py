
import asyncio
import os
import requests

from playwright.async_api import async_playwright

# Target website
url = "website url"

# Read API token from environment
token = "API token"

# Browserless configuration
timeout = 5 * 60 * 100

proxy = "residential"
proxy_country = "gb"

query_params = {
    "timeout": timeout,
    "proxy": proxy,
    "proxyCountry": proxy_country,
    "proxySticky": True,
}

unblock_url = (
    f"https://production-sfo.browserless.io/chromium/unblock"
    f"?token={token}"
)

options = {
    "url": url,
    "browserWSEndpoint": True,
    "cookies": True,
    "content": True,
    "screenshot": True,
    "ttl": 5000,
}


def get_browser_session():

    print("Requesting target website browser session...")

    response = requests.post(
        unblock_url,
        json=options,
        params=query_params,
        timeout=timeout / 1000 + 30
    )

    response.raise_for_status()

    response_data = response.json()

    browser_ws_endpoint = response_data.get(
        "browserWSEndpoint"
    )

    if not browser_ws_endpoint:
        raise Exception("Browserless did not return a WebSocket endpoint")

    print("Browser session created successfully!")

    return browser_ws_endpoint


async def main(browser_ws_endpoint):

    async with async_playwright() as p:

        ws_endpoint = f"{browser_ws_endpoint}?token={token}"

        browser = await p.chromium.connect_over_cdp(ws_endpoint)

        try:
            # Get existing browser contexts
            contexts = browser.contexts

            # Find Wilson County page from existing context
            page = None

            for context in contexts:
                for existing_page in context.pages:
                    if "target website url" in existing_page.url:
                        page = existing_page
                        break

                if page:
                    break

            if not page:
                raise Exception(
                    "Wilson County page not found in browser context"
                )

            print("Target website page found!")
            print("Current URL:", page.url)

            print("Page title:", await page.title())

            # Wait for page to be ready
            await page.wait_for_load_state(
                "domcontentloaded",
                timeout=timeout
            )

            # Capture screenshot
            await page.screenshot(
                path="target_website.png",
                full_page=True
            )

            print("Loaded Page screenshot saved.")

            await page.wait_for_timeout(30000)

        finally:
            await browser.close()

if __name__ == "__main__":

    try:

        browser_ws_endpoint = get_browser_session()

        asyncio.run(main(browser_ws_endpoint))

    except Exception as e:

        print("Execution failed:", str(e))
