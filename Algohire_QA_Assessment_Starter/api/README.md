# API testing notes

Base URL: https://restful-booker.herokuapp.com
Documentation: https://restful-booker.herokuapp.com/apidoc/index.html

## Run order
Run requests 01–04 first. Then run 05–10 in order as the chained flow. The collection stores `token` and `bookingId` as collection variables. Requests 14 and 15 are negative authorization checks and should be run before deletion if you want to test against a live booking; the supplied order places them after the chain, so create a second booking or move them before request 09.

## Important execution notes
- Verify current API documentation and current environment behaviour before treating any expectation as a defect.
- The example credentials in request 04 are common Restful-booker practice credentials; confirm they remain valid in the live environment.
- Request 15 intentionally replaces the cookie with an invalid token. Re-run request 04 before any later authenticated operation.
- The collection includes 16 requests (minimum required: 15).
- Assertions deliberately allow a small set of plausible status codes for negative cases. Record the observed response, then tighten assertions to the actual documented contract.
- Do not export a live token. Collection variables are blank by default.
