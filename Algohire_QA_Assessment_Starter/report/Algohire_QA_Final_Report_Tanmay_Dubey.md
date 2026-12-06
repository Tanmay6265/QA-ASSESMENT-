# Algohire QA Engineer Take-Home Assessment

**Candidate:** Tanmay Dubey\
**Role:** QA Engineer (Fresher, 0--1 year)\
**Assessment date:** 5--6 December 2026\
**Product under test:** https://automationintesting.online\
**API under test:** https://restful-booker.herokuapp.com\
**Database:** Supplied PostgreSQL assessment dataset

> This report documents exploratory testing, test case design, API
> execution, SQL data auditing, findings, and recommended test strategy.
> Website observations, API results, and supplied-dataset findings are
> distinguished so that dataset anomalies are not misrepresented as
> confirmed live application defects.

------------------------------------------------------------------------

## 1. Product Understanding

### 1.1 Product overview

The application is a hotel and bed-and-breakfast booking platform.
Visitors can browse rooms, view room details, make reservations, and
contact the property owner. The admin area is intended to let the
property owner manage rooms, bookings, and customer messages.

### 1.2 Main user types

-   **Guest:** Browses rooms, checks room details, makes bookings, and
    contacts the owner.
-   **Property owner:** Manages room information, reservations, and
    customer enquiries through the admin area.
-   **Administrator:** Maintains booking and property information and
    monitors the system.

### 1.3 Core user flows

1.  Browse the homepage and available rooms.
2.  Open a room and review its details.
3.  Enter guest information and submit a reservation.
4.  Submit a contact form.
5.  Log in to the admin area and manage property information.

### 1.4 Main quality risks

  -----------------------------------------------------------------------
  Risk                    Potential impact        Priority
  ----------------------- ----------------------- -----------------------
  Booking submission      Guests cannot complete  High
  failure                 reservations            

  Incorrect booking date  Invalid reservations    High
  validation              may be stored           

  Amenities page          Guests cannot view      Medium
  unavailable             important property      
                          information             

  Admin area unavailable  Owner may be unable to  High
                          manage the property     

  Incorrect room-booking  Availability and        High
  data                    reservation accuracy    
                          may be affected         
  -----------------------------------------------------------------------

### 1.5 Assumptions and questions

-   Booking dates should be validated before a reservation is accepted.
-   A successful booking should provide clear confirmation.
-   Room and amenities information should be accessible to visitors.
-   Admin functions should be available to authorized users.

Questions for the product owner:

-   What are the exact booking-date validation rules?
-   Should overlapping reservations be prevented?
-   What is the expected behaviour when a required booking field is
    missing?
-   Should amenities be available for every room or property?

------------------------------------------------------------------------

## 2. Exploratory Testing

### Session 1: Homepage and room listings

**Areas explored:** Homepage, room listings, room cards, and navigation.

**Observations:** - Homepage loaded successfully. - Room listings were
displayed. - Room names and prices were visible. - Room details could be
opened.

### Session 2: Room booking

**Areas explored:** Room details, guest information, phone validation,
and booking submission.

**Observations:** - Room details page opened successfully. - Guest
information could be entered. - Phone input displayed a validation
message indicating that the value must be between 11 and 21
characters. - After clicking Reserve Now, the booking process continued
loading. - A browser page-load error appeared. - No booking confirmation
was displayed.

### Session 3: Contact form, admin, and amenities

**Observations:** - Contact form submission displayed a success
message. - Admin login page was reached, but an access/page-load error
was observed. - Amenities page was observed not loading. The exact error
or loading behaviour should be captured in the evidence.

> These are recorded observations. Features that were not fully verified
> are not reported as successful.

------------------------------------------------------------------------

## 3. Test Case Design and Execution

A total of **35 test cases** were prepared across UI, usability,
functional, negative/edge-case, integration, and non-functional testing.

### 3.1 Executed test cases

  -----------------------------------------------------------------------
  Test Case ID      Scenario          Actual result     Status
  ----------------- ----------------- ----------------- -----------------
  TC-UI-001         Home page loads   Home page loaded  Pass
                                      successfully      

  TC-FN-001         Open room details Selected room and Pass
                                      room details page 
                                      opened            
                                      successfully      

  TC-FN-002         Submit booking    Form accepted     Fail
                                      guest details,    
                                      but submission    
                                      did not complete. 
                                      Loading continued 
                                      and a browser     
                                      page-load error   
                                      appeared. No      
                                      confirmation was  
                                      displayed.        

  TC-UX-004         Submit contact    Contact form      Pass
                    form              submitted         
                                      successfully and  
                                      displayed a       
                                      success message   
  -----------------------------------------------------------------------

All other test cases remain **Not Run** unless their actual execution
results have been recorded in `test-cases/test-cases.xlsx`.

**Complete test case file:** `test-cases/test-cases.xlsx`

------------------------------------------------------------------------

## 4. API Testing

**Tool:** Postman\
**Base URL:** https://restful-booker.herokuapp.com\
**Documentation:**
https://restful-booker.herokuapp.com/apidoc/index.html

A total of 16 API requests were executed.

### 4.1 API execution summary

  ---------------------------------------------------------------------------
                    \# Request                   HTTP status Observation
  -------------------- ---------------- -------------------- ----------------
                     1 Get All Bookings                  200 Successful

                     2 Get Booking by                    200 Successful
                       ID                                    

                     3 Create Booking                    200 Successful

                     4 Get Newly                         200 Successful
                       Created Booking                       

                     5 Create                            200 Successful
                       Authentication                        
                       Token                                 

                     6 Update Booking                    200 Successful after
                       (PUT)                                 fresh token

                     7 Verify Updated                    200 Successful
                       Booking                               

                     8 Partial Update                    200 Updated
                       Booking (PATCH)                       firstname
                                                             verified

                     9 Delete Booking                    201 Successful after
                                                             correcting
                                                             authentication

                    10 Confirm Deleted                   404 Expected
                       Booking                               not-found
                                                             response

                    11 Create Booking                    500 Unexpected
                       with Missing                          server error
                       Required Fields                       

                    12 Create Booking                    200 Invalid date
                       with Invalid                          order accepted
                       Date Order                            

                    13 Get Booking with                  404 Returned not
                       Non-Numeric ID                        found

                    14 Update Booking                    403 Access denied
                       Without                               
                       Authentication                        

                    15 Update Booking                    403 Access denied
                       with Invalid                          
                       Token                                 

                    16 Get Booking with                  404 Expected
                       Unsupported                           not-found
                       Endpoint                              response
  ---------------------------------------------------------------------------

**Execution note:** Initial authentication failures during PUT and
DELETE were resolved by generating a fresh token and correcting the
authentication configuration. The final successful results are recorded
above.

### 4.2 API-01: Server error when required booking fields are missing

-   **Request:** Create Booking with Missing Required Fields
-   **Actual:** HTTP 500 Internal Server Error.
-   **Expected:** Invalid input should be handled gracefully with an
    appropriate client-side validation response, according to the API
    contract.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** Postman request body and response screenshot.

### 4.3 API-02: API accepts booking with invalid date order

**Test data:** - Check-in: `2027-01-12` - Check-out: `2027-01-10`

**Actual result:** - API returned HTTP 200. - The booking was created. -
A subsequent Get Booking by ID retrieved the same booking with the
invalid date range.

**Expected result:** A booking with checkout earlier than check-in
should be rejected.

**Impact:** Invalid booking information can be stored and may affect
booking calculations and availability.

**Severity / Priority:** High / P1.

**Evidence:** Create Booking and Get Booking by ID screenshots.

------------------------------------------------------------------------

## 5. Database Testing and SQL Verification

**Database:** PostgreSQL\
**Tool:** pgAdmin 4\
**Database name:** `qa_assessment`

The supplied SQL dataset was imported and queried independently. It is a
separate assessment dataset and is not directly connected to the live
website or Restful-booker API.

### 5.1 Record counts

  Table         Records
  ----------- ---------
  bookings           11
  guests              8
  messages            4
  payments            9
  rooms               7
  **Total**      **39**

### 5.2 SQL-01: Booking contains invalid date range

``` sql
SELECT *
FROM bookings
WHERE checkout < checkin;
```

-   **Actual:** One record returned.
-   **Expected:** Checkout should be later than check-in.
-   **Possible prevention:** Add a database CHECK constraint requiring
    checkout to be greater than check-in.

### 5.3 SQL-02: Booking references a non-existing room

``` sql
SELECT b.*
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
WHERE r.id IS NULL;
```

-   **Actual:** One record returned.
-   **Expected:** Every booking should reference an existing room.
-   **Possible prevention:** Enforce a foreign key from
    `bookings.room_id` to `rooms.id`.

### 5.4 SQL-03: Overlapping confirmed bookings

``` sql
SELECT
    b1.id AS booking_1,
    b2.id AS booking_2,
    b1.room_id,
    b1.checkin AS booking_1_checkin,
    b1.checkout AS booking_1_checkout,
    b2.checkin AS booking_2_checkin,
    b2.checkout AS booking_2_checkout
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
   AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirm'
  AND LOWER(b2.status) = 'confirm'
  AND b1.checkin < b2.checkout
  AND b1.checkout > b2.checkin
ORDER BY b1.room_id;
```

**Actual:** One overlapping pair returned.

-   Booking 1: Room ID 1, 10--14 March 2026.
-   Booking 2: Room ID 1, 12--15 March 2026.
-   Both records had status `confirm`.

**Expected:** If the business rule prohibits overlapping confirmed
reservations, these records should not coexist.

**Possible prevention:** Enforce reservation-overlap validation in the
booking service and use appropriate database-level protection against
conflicting reservations.

### 5.5 Additional data validation

  Validation                        Actual result
  --------------------------------- ---------------------------
  Duplicate booking IDs             No duplicate IDs found
  Missing guest ID                  No rows returned
  Duplicate guest emails            No duplicate emails found
  Payments with amount \<= 0        No rows returned
  Bookings with total price \<= 0   No rows returned
  Booking status values             `confirm`, `cancelled`

The executable SQL file also contains queries for: - Confirmed booking
counts and total booked value per room. - Guests with more than one
booking using GROUP BY and HAVING. - Rooms available for the specified
March 2026 date range. - Nights booked per room during March 2026.

------------------------------------------------------------------------

## 6. Bug Reports and Quality Findings

The eight findings below are drawn from website exploration, API
testing, and the supplied database audit. Database anomalies are
identified as dataset findings, not confirmed live website defects.

### BUG-01: Booking submission does not complete

-   **Type / Module:** Website functional issue / Room Booking
-   **Steps to reproduce:**
    1.  Open the website.
    2.  Select a room.
    3.  Open room details.
    4.  Enter guest information.
    5.  Click Reserve Now.
-   **Expected:** Booking should complete and display confirmation.
-   **Actual:** The page continued loading, a browser page-load error
    appeared, and no booking confirmation was displayed.
-   **Severity / Priority:** High / P1.
-   **Evidence:** Website screenshot and screen recording.

### BUG-02: Amenities page does not load

-   **Type / Module:** Website functional/availability observation /
    Amenities
-   **Steps to reproduce:**
    1.  Open the website.
    2.  Navigate to the Amenities page.
    3.  Observe the page loading behaviour.
-   **Expected:** The page should load and display available amenities
    information.
-   **Actual:** The Amenities page did not load. The exact error or
    loading behaviour needs to be captured.
-   **Severity / Priority:** Medium / P2 (provisional).
-   **Evidence:** Amenities screenshot; insert the exact saved filename.

> The evidence filename must be replaced with the exact filename from
> the evidence folder before submission. Do not claim the screenshot is
> attached unless it is present.

### BUG-03: Admin area does not load correctly

-   **Type / Module:** Website availability observation / Admin
-   **Steps to reproduce:**
    1.  Open the website.
    2.  Navigate to the admin login page.
    3.  Observe page behaviour.
-   **Expected:** Admin login page should load and allow an authorized
    administrator to proceed.
-   **Actual:** An admin page-load/access error was observed. Successful
    login and management were not verified.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** Admin page screenshot.

### BUG-04: API returns HTTP 500 for missing required booking fields

-   **Type / Module:** API validation issue / Create Booking
-   **Steps to reproduce:**
    1.  Send a Create Booking request.
    2.  Omit required booking fields.
    3.  Observe the response.
-   **Expected:** Invalid input should be handled with a suitable
    validation response rather than an internal server error.
-   **Actual:** HTTP 500 Internal Server Error.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** Postman request and response screenshot.

### BUG-05: API accepts and stores invalid booking date order

-   **Type / Module:** API validation issue / Create Booking
-   **Steps to reproduce:**
    1.  Send a Create Booking request with check-in `2027-01-12`.
    2.  Set checkout to `2027-01-10`.
    3.  Observe the response.
    4.  Retrieve the created booking by ID.
-   **Expected:** Invalid date order should be rejected.
-   **Actual:** HTTP 200 was returned, and the booking was subsequently
    retrieved with the same invalid dates.
-   **Severity / Priority:** High / P1.
-   **Evidence:** Create Booking and Get Booking by ID screenshots.

### BUG-06: Supplied dataset contains a booking with invalid date order

-   **Type / Module:** Database data-integrity finding / bookings
-   **Steps to reproduce:**
    1.  Execute the invalid date audit query.
    2.  Review the returned record.
-   **Expected:** Checkout should be later than check-in.
-   **Actual:** One record has checkout earlier than check-in.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** `SQL-01-invalid-booking-date.png`.
-   **Note:** This is a supplied dataset finding, not proof that the
    live website created the record.

### BUG-07: Supplied dataset contains a booking with a missing room reference

-   **Type / Module:** Database referential-integrity finding / bookings
    and rooms
-   **Steps to reproduce:**
    1.  Execute the LEFT JOIN query checking bookings without a matching
        room.
    2.  Review the returned record.
-   **Expected:** Every booking should reference an existing room.
-   **Actual:** One booking has no matching room record.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** `SQL-03-orphan-room-booking.png`.
-   **Note:** This is a supplied dataset finding, not a confirmed live
    application defect.

### BUG-08: Overlapping confirmed bookings exist for the same room

-   **Type / Module:** Database data-integrity finding / bookings
-   **Steps to reproduce:**
    1.  Execute the query checking overlapping confirmed bookings.
    2.  Review the returned pair.
    3.  Retrieve both records.
-   **Expected:** If overlapping confirmed reservations are prohibited
    by business rules, the same room should not have two confirmed
    bookings covering overlapping nights.
-   **Actual:** Two records for room ID 1 overlap:
    -   Booking 1: 10--14 March 2026.
    -   Booking 2: 12--15 March 2026.
-   **Severity / Priority:** High / P1 (provisional).
-   **Evidence:** `SQL-04-overlapping-confirmed-bookings.png`.
-   **Note:** This is a data anomaly in the supplied dataset. Confirm
    the business rule before classifying it as a product defect.

------------------------------------------------------------------------

## 7. API Documentation Comparison

Documentation reviewed:
https://restful-booker.herokuapp.com/apidoc/index.html

  Endpoint            Purpose                      Actual result Observation
  ------------------- -------------------------- --------------- -------------
  GET /booking        Retrieve booking IDs                   200 Matched
  GET /booking/{id}   Retrieve booking details               200 Matched
  POST /booking       Create a booking                       200 Matched

The tested endpoint paths and their basic purposes matched the
documentation. This comparison did not cover every response field,
validation rule, or error response.

------------------------------------------------------------------------

## 8. Test Strategy and Improvements

### 8.1 Recommended test pyramid

-   **Unit testing:** Validate date rules, required fields, pricing
    calculations, and booking availability. Run frequently because unit
    tests are fast and isolate logic.
-   **API testing:** Validate booking creation, retrieval, updates,
    deletion, authentication, and negative inputs. Verify status codes,
    response bodies, and persistence.
-   **UI end-to-end testing:** Verify room browsing, booking submission,
    contact form, amenities, and admin navigation. Keep the automated UI
    suite focused on critical user journeys.
-   **Manual exploratory testing:** Explore unusual user behaviour,
    navigation problems, browser issues, and unexpected loading states.

### 8.2 Smoke test suite

-   Homepage loads.
-   Room listings are visible.
-   Room details open.
-   Booking form is accessible.
-   Contact form is accessible.
-   API health and basic booking retrieval work.

### 8.3 Regression test suite

-   Booking date validation.
-   Required field validation.
-   Booking creation and retrieval.
-   PUT and PATCH operations.
-   Authentication and authorization.
-   Booking deletion.
-   Contact form submission.
-   Amenities page availability.
-   Admin navigation.

### 8.4 Release checklist

-   Critical user journeys pass.
-   No unresolved critical or high-priority defects without approval.
-   API validation and authentication work correctly.
-   Database relationships and booking dates are valid.
-   No overlapping confirmed bookings where the business rule prohibits
    them.
-   Browser compatibility and responsive layout are checked.
-   Test evidence and execution results are updated.

### 8.5 Test data and flaky test management

-   Use fictional guest details.
-   Create data during test execution instead of relying on old booking
    IDs.
-   Store credentials in environment variables.
-   Clean up created test data where permitted.
-   Avoid fixed waits; use condition-based waits in automation.
-   Keep tests independent so shared-environment resets do not break the
    entire suite.
-   Record environment details and execution results.

### 8.6 Quality measures

1.  **Defect leakage:** Issues discovered after release.
2.  **Test execution and pass rate:** Progress and stability of test
    coverage.
3.  **Defect resolution time:** Time taken to investigate and fix
    reported issues.

### 8.7 Recommended improvements

  ------------------------------------------------------------------------
               Priority Problem          Improvement      Value
  --------------------- ---------------- ---------------- ----------------
                      1 Invalid booking  Add server-side  High
                        dates may be     date validation  
                        accepted                          

                      2 Booking          Investigate      High
                        submission did   booking          
                        not complete     submission and   
                        during testing   error handling   

                      3 Booking data can Enforce          High
                        contain invalid  foreign-key      
                        references       constraints      

                      4 Amenities page   Investigate page Medium
                        did not load     availability and 
                        during           loading errors   
                        observation                       

                      5 Required-field   Add consistent   High
                        requests can     API input        
                        return HTTP 500  validation and   
                                         error handling   
  ------------------------------------------------------------------------

------------------------------------------------------------------------

## 9. Environment and Evidence

### 9.1 Environment

  Item                Details
  ------------------- ------------------------
  Browser             Mozilla Firefox
  Browser version     161.0 (64-bit)
  Operating system    Windows 11
  Device              Desktop
  Screen resolution   Not recorded
  API tool            Postman
  Database tool       pgAdmin 4 / PostgreSQL
  Execution date      5--6 December 2026

### 9.2 Evidence index

Evidence is stored in the `evidence/` folder.

Known evidence includes:

-   Website screenshots and screen recording.
-   Postman screenshots for all 16 API requests.
-   `SQL-01-invalid-booking-date.png`
-   `SQL-02-missing-guest-id-validation-passed.png`
-   `SQL-03-orphan-room-booking.png`
-   `SQL-04-overlapping-confirmed-bookings.png`
-   Screenshots for duplicate booking ID and invalid payment amount
    checks.

Add the exact Amenities screenshot filename to this index. Ensure every
evidence reference in the report matches a real file in `evidence/`.

------------------------------------------------------------------------

## 10. Limitations and Notes

-   The supplied PostgreSQL dataset is separate from the live website
    and API.
-   The website booking submission did not complete during the recorded
    test.
-   Admin login and management functions were not fully verified.
-   The Amenities page was observed not loading; detailed error
    information and screenshot evidence should be checked before
    submission.
-   Only four of the 35 test cases have confirmed execution statuses
    recorded in this report. Other cases remain Not Run unless updated
    in the spreadsheet.
-   API documentation comparison covered selected endpoint paths and
    purposes, not the complete contract.
-   Automation execution results are not claimed unless separately
    executed and verified.
-   Severity and priority values marked provisional should be reviewed
    against product requirements and business impact.

------------------------------------------------------------------------

## 11. AI Tool Usage Disclosure

AI assistance was used for organizing the report, improving test
documentation, and explaining SQL/API testing concepts. Test
observations, API requests and responses, SQL outputs, and screenshots
were collected through the candidate's own assessment work. Generated
content was reviewed against the recorded results before inclusion.
