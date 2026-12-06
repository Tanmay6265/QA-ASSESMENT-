# Playwright automation (bonus)

## Setup
```bash
cd automation
npm install
npx playwright install chromium
```

## Run
```bash
BASE_URL=https://automationintesting.online npm test
```

## Notes
- These are starter smoke tests, not verified passing tests.
- Inspect the current DOM and replace broad selectors with stable accessible roles/labels or data-testid locators.
- Do not put credentials in source control. If an admin test is added, read credentials from environment variables.
- Save traces/screenshots for failures and record browser/OS versions.
