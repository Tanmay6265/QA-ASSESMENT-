# Algohire QA Engineer Take-Home Assessment

**Candidate:** Tanmay Dubey  
**Role:** QA Engineer (Fresher, 0–1 year)  
**Assessment date:** 5–6 December 2026

This repository contains my work for the Algohire QA Engineer take-home assessment. It covers website exploratory testing, test case design, manual API testing with Postman, SQL validation using PostgreSQL, defect documentation, and a recommended test strategy.

## Application and test environment

| Item | Details |
|---|---|
| Website under test | https://automationintesting.online |
| API under test | https://restful-booker.herokuapp.com |
| API documentation | https://restful-booker.herokuapp.com/apidoc/index.html |
| Database | PostgreSQL assessment dataset |
| Browser | Mozilla Firefox 161.0 (64-bit) |
| Operating system | Windows 11 |
| Device | Desktop |
| API tool | Postman |
| Database client | pgAdmin 4 |

**Data scope:** The supplied PostgreSQL dataset is separate from the live website and API. SQL findings are described as findings in that dataset and are not presented as proof of defects in the live application.

## Repository contents

```text
.
├── README.md
├── report/
│   ├── report.md
│   └── report.pdf
├── test-cases/
│   └── test-cases.xlsx
├── api/
│   ├── collection.json
│   └── README.md
├── sql/
│   └── queries.sql
├── evidence/
│   └── screenshots and test evidence
└── automation/
    ├── package.json
    ├── playwright.config.js
    ├── README.md
    └── tests/
        └── smoke.spec.js
```

The tree above describes the intended project layout. Refer to the files actually present in each folder.

## Assessment summary

### Website exploratory testing

I explored the homepage, room listings, room details, booking flow, contact form, admin area, and Amenities page.

Key observations:
- The homepage loaded and room listings were displayed.
- A room details page opened successfully.
- Booking submission did not complete during the recorded test. Loading continued, a browser page-load error appeared, and no booking confirmation was observed.
- The contact form displayed a success message after submission.
- An admin page-load/access issue was observed; successful login and management were not verified.
- The Amenities page was observed not loading.

### Test case design

I prepared **35 test cases** covering UI, usability, functional, negative/edge-case, integration, and non-functional scenarios. Actual results and execution statuses are recorded in `test-cases/test-cases.xlsx`.

Only executed cases with recorded results should be marked Pass or Fail. Unexecuted cases remain **Not Run**.

### API testing

I executed **16 Postman requests** covering booking retrieval, creation, update, partial update, deletion, and authentication.

Key findings:
1. Creating a booking with required fields omitted returned HTTP 500.
2. Creating a booking with check-out earlier than check-in returned HTTP 200. A subsequent retrieval confirmed that the invalid date range had been stored.

Initial authentication issues during update and delete testing were resolved by generating a fresh token and correcting the authentication configuration. Final results are documented in the assessment report.

### Database testing

I used PostgreSQL and pgAdmin 4 to query the supplied assessment dataset. Checks included invalid booking dates, missing room references, overlapping confirmed bookings, duplicate booking IDs, guest references, payment amounts, and booking totals.

These database findings relate to the supplied dataset, which is separate from the live website and API.

## Deliverables

| Deliverable | File or folder |
|---|---|
| Full written report | `report/report.md` |
| Formatted report | `report/report.pdf` |
| 35 test cases | `test-cases/test-cases.xlsx` |
| Postman collection | `api/collection.json` |
| API instructions | `api/README.md` |
| PostgreSQL queries | `sql/queries.sql` |
| Screenshots and supporting evidence | `evidence/` |
| Playwright starter sample | `automation/` |

## Walkthrough video

[**Watch my Algohire QA assessment walkthrough**](https://drive.google.com/file/d/1y3vo85-5Q9wW9EzIriPjgfnuIWWzETa9/view?usp=sharing)

The walkthrough demonstrates the website observations, test case spreadsheet, Postman API tests, PostgreSQL checks, assessment report, and evidence folder.

## Reviewing the project

1. Start with `report/report.md` for the detailed assessment.
2. Open `report/report.pdf` for the formatted version.
3. Review `test-cases/test-cases.xlsx` for scenarios, actual results, and execution statuses.
4. Import `api/collection.json` into Postman to inspect the API requests.
5. Review `sql/queries.sql` for the database validation queries.
6. Review `evidence/` for supporting screenshots and recordings.
7. Read `automation/README.md` before running the Playwright sample.

## Running the Playwright sample

The `automation/` folder contains a supplementary Playwright starter sample. If Node.js is installed, run:

```bash
cd automation
npm install
npx playwright install
npx playwright test
```

The automation sample is supplementary. No successful automation execution is claimed unless the tests have actually been run and the results verified.

## Evidence, test data, and limitations

- Evidence references in the report and spreadsheet should match the actual filenames in `evidence/`.
- Use fictional test data only. Do not commit passwords, access tokens, private credentials, or real customer information.
- Admin login and management were not fully verified.
- The website booking flow did not produce a successful booking confirmation during the recorded test.
- Any test case that was not executed should remain Not Run.
- A data anomaly in the supplied PostgreSQL dataset is not automatically a confirmed defect in the live application.
- Severity and priority values marked provisional in the report should be interpreted accordingly.
- Before uploading, ensure the Amenities screenshot filename referenced in the report matches the actual file in `evidence/`.

## AI assistance disclosure

AI assistance was used to help organize test ideas, documentation, and report wording. I reviewed and adapted the generated material. Website observations, API requests and responses, SQL execution results, and supporting screenshots were collected during my assessment work. Findings are presented according to the evidence available.
