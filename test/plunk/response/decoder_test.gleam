/// These tests are entirely LLM-generated and based on both source code and available API and error documentations at:
/// - https://docs.useplunk.com/api-reference/overview.md
/// - https://docs.useplunk.com/api-reference/errors.md
import gleam/dict
import gleam/dynamic/decode.{type Decoder}
import gleam/json
import gleam/option.{None, Some}
import gleeunit/should
import plunk/response/decoder
import plunk/response/error
import plunk/response/response

/// A representative resource used to test generic response decoders.
type Contact {
  Contact(id: String, email: String)
}

/// Decodes a representative contact resource.
fn contact_decoder() -> Decoder(Contact) {
  use id <- decode.field("id", decode.string)
  use email <- decode.field("email", decode.string)

  decode.success(Contact(id:, email:))
}

/// Returns a representative contact JSON object.
fn contact_json() -> String {
  "{
    \"id\": \"cnt_123\",
    \"email\": \"user@example.com\"
  }"
}

/// Returns a representative decoded contact.
fn contact() -> Contact {
  Contact(id: "cnt_123", email: "user@example.com")
}

/// Returns a minimal authentication error response.
fn auth_error_json() -> String {
  "{
    \"success\": false,
    \"error\": {
      \"code\": \"INVALID_API_KEY\",
      \"message\": \"Invalid API key\",
      \"statusCode\": 401,
      \"requestId\": \"req_123\"
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"
}

/// Tests decoding a direct resource response.
pub fn direct_response_test() {
  json.parse(contact_json(), decoder.direct_response(contact_decoder()))
  |> should.equal(Ok(response.Success(contact())))
}

/// Tests decoding a wrapped public API response.
pub fn wrapped_response_test() {
  let body = "{
    \"success\": true,
    \"data\": " <> contact_json() <> "
  }"

  json.parse(body, decoder.wrapped_response(contact_decoder()))
  |> should.equal(Ok(response.Success(contact())))
}

/// Tests that wrapped responses require a data field.
pub fn wrapped_missing_data_test() {
  let body = "{\"success\": true}"

  json.parse(body, decoder.wrapped_response(contact_decoder()))
  |> should.be_error
}

/// Tests rejection of resources containing incorrect field types.
pub fn direct_invalid_data_test() {
  let body =
    "{
    \"id\": 123,
    \"email\": \"user@example.com\"
  }"

  json.parse(body, decoder.direct_response(contact_decoder()))
  |> should.be_error
}

/// Tests rejection of resources with missing required fields.
pub fn direct_missing_field_test() {
  let body = "{\"id\": \"cnt_123\"}"

  json.parse(body, decoder.direct_response(contact_decoder()))
  |> should.be_error
}

/// Tests decoding a cursor-paginated response.
pub fn cursor_paginated_response_test() {
  let body = "{
    \"data\": [" <> contact_json() <> "],
    \"cursor\": \"next_cursor\",
    \"hasMore\": true,
    \"total\": 100
  }"

  let expected =
    response.PaginatedSuccess(
      data: [contact()],
      pagination: response.CursorPagination(
        cursor: Some("next_cursor"),
        has_more: True,
        total: 100,
      ),
    )

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests decoding the final page with a null cursor.
pub fn cursor_paginated_final_page_test() {
  let body = "{
    \"data\": [" <> contact_json() <> "],
    \"cursor\": null,
    \"hasMore\": false,
    \"total\": 0
  }"

  let expected =
    response.PaginatedSuccess(
      data: [contact()],
      pagination: response.CursorPagination(
        cursor: None,
        has_more: False,
        total: 0,
      ),
    )

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests decoding an empty response with no cursor.
pub fn cursor_paginated_empty_test() {
  let body =
    "{
    \"data\": [],
    \"hasMore\": false,
    \"total\": 0
  }"

  let expected =
    response.PaginatedSuccess(
      data: [],
      pagination: response.CursorPagination(
        cursor: None,
        has_more: False,
        total: 0,
      ),
    )

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests decoding multiple resources in the same page.
pub fn cursor_paginated_multiple_items_test() {
  let body = "{
    \"data\": [" <> contact_json() <> ", " <> contact_json() <> "],
    \"cursor\": \"next_cursor\",
    \"hasMore\": true,
    \"total\": 10
  }"

  let expected =
    response.PaginatedSuccess(
      data: [contact(), contact()],
      pagination: response.CursorPagination(
        cursor: Some("next_cursor"),
        has_more: True,
        total: 10,
      ),
    )

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests rejection of responses missing pagination metadata.
pub fn cursor_paginated_missing_metadata_test() {
  let body = "{\"data\": [], \"total\": 0}"

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.be_error
}

/// Tests rejection of incorrectly typed pagination metadata.
pub fn cursor_paginated_invalid_metadata_test() {
  let body =
    "{
    \"data\": [],
    \"cursor\": null,
    \"hasMore\": \"false\",
    \"total\": 0
  }"

  json.parse(body, decoder.cursor_paginated(contact_decoder()))
  |> should.be_error
}

/// Tests decoding a page-paginated response.
pub fn page_paginated_response_test() {
  let body = "{
    \"data\": [" <> contact_json() <> "],
    \"page\": 1,
    \"pageSize\": 20,
    \"total\": 100
  }"

  let expected =
    response.PaginatedSuccess(
      data: [contact()],
      pagination: response.PagePagination(page: 1, page_size: 20, total: 100),
    )

  json.parse(body, decoder.page_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests decoding an empty page.
pub fn page_paginated_empty_test() {
  let body =
    "{
    \"data\": [],
    \"page\": 1,
    \"pageSize\": 20,
    \"total\": 0
  }"

  let expected =
    response.PaginatedSuccess(
      data: [],
      pagination: response.PagePagination(page: 1, page_size: 20, total: 0),
    )

  json.parse(body, decoder.page_paginated(contact_decoder()))
  |> should.equal(Ok(expected))
}

/// Tests rejection of missing page size.
pub fn page_paginated_missing_page_size_test() {
  let body =
    "{
    \"data\": [],
    \"page\": 1,
    \"total\": 0
  }"

  json.parse(body, decoder.page_paginated(contact_decoder()))
  |> should.be_error
}

/// Tests rejection of incorrectly typed page metadata.
pub fn page_paginated_invalid_metadata_test() {
  let body =
    "{
    \"data\": [],
    \"page\": \"1\",
    \"pageSize\": 20,
    \"total\": 0
  }"

  json.parse(body, decoder.page_paginated(contact_decoder()))
  |> should.be_error
}

/// Tests decoding an authentication error with no optional fields.
pub fn api_error_test() {
  let expected =
    error.ApiError(
      request_id: "req_123",
      code: error.Auth(error.InvalidApiKey),
      status_code: 401,
      message: "Invalid API key",
      errors: [],
      details: None,
      suggestion: None,
      timestamp: "2025-11-30T10:30:00.000Z",
    )

  json.parse(auth_error_json(), decoder.api_error())
  |> should.equal(Ok(expected))
}

/// Tests decoding a validation error with field-level errors.
pub fn api_validation_error_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"VALIDATION_ERROR\",
      \"message\": \"Validation failed\",
      \"statusCode\": 422,
      \"requestId\": \"req_123\",
      \"errors\": [
        {
          \"field\": \"email\",
          \"message\": \"Invalid email\",
          \"code\": \"invalid_string\"
        },
        {
          \"field\": \"subscribed\",
          \"message\": \"Expected boolean\",
          \"code\": \"invalid_type\"
        }
      ],
      \"suggestion\": \"Check the supplied fields\"
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"

  let expected =
    error.ApiError(
      request_id: "req_123",
      code: error.Validation(error.Generic),
      status_code: 422,
      message: "Validation failed",
      errors: [
        error.ValidationError(
          field: "email",
          message: "Invalid email",
          code: error.InvalidString,
        ),
        error.ValidationError(
          field: "subscribed",
          message: "Expected boolean",
          code: error.InvalidType,
        ),
      ],
      details: None,
      suggestion: Some("Check the supplied fields"),
      timestamp: "2025-11-30T10:30:00.000Z",
    )

  json.parse(body, decoder.api_error())
  |> should.equal(Ok(expected))
}

/// Tests decoding API errors introduced after the SDK was released.
pub fn api_unknown_error_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"FUTURE_ERROR\",
      \"message\": \"Unknown error\",
      \"statusCode\": 400,
      \"requestId\": \"req_123\"
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"

  let assert Ok(decoded) = json.parse(body, decoder.api_error())

  decoded.code
  |> should.equal(error.Unknown("FUTURE_ERROR"))
}

/// Tests preservation of unknown field-level validation codes.
pub fn unknown_field_error_test() {
  let body =
    "{
    \"field\": \"email\",
    \"message\": \"Invalid value\",
    \"code\": \"future_validation_code\"
  }"

  let expected =
    error.ValidationError(
      field: "email",
      message: "Invalid value",
      code: error.UnknownFieldError("future_validation_code"),
    )

  json.parse(body, decoder.validation_error())
  |> should.equal(Ok(expected))
}

/// Tests decoding additional error context containing mixed JSON types.
pub fn api_error_details_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"RATE_LIMIT_EXCEEDED\",
      \"message\": \"Too many requests\",
      \"statusCode\": 429,
      \"requestId\": \"req_123\",
      \"details\": {
        \"limit\": 1000,
        \"retryAfter\": 60,
        \"retryable\": true
      }
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"

  let assert Ok(decoded) = json.parse(body, decoder.api_error())
  let assert Some(details) = decoded.details

  let assert Ok(limit) = dict.get(details, "limit")
  let assert Ok(retry_after) = dict.get(details, "retryAfter")
  let assert Ok(retryable) = dict.get(details, "retryable")

  decode.run(limit, decode.int)
  |> should.equal(Ok(1000))

  decode.run(retry_after, decode.int)
  |> should.equal(Ok(60))

  decode.run(retryable, decode.bool)
  |> should.equal(Ok(True))
}

/// Tests explicitly null optional error fields.
pub fn api_error_null_optional_fields_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"BAD_REQUEST\",
      \"message\": \"Bad request\",
      \"statusCode\": 400,
      \"requestId\": \"req_123\",
      \"details\": null,
      \"suggestion\": null
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"

  let assert Ok(decoded) = json.parse(body, decoder.api_error())

  decoded.details |> should.equal(None)
  decoded.suggestion |> should.equal(None)
  decoded.errors |> should.equal([])
}

/// Tests rejection of errors missing required fields.
pub fn api_error_missing_fields_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"BAD_REQUEST\"
    }
  }"

  json.parse(body, decoder.api_error())
  |> should.be_error
}

/// Tests rejection of incorrectly typed optional fields.
pub fn api_error_invalid_optional_fields_test() {
  let body =
    "{
    \"success\": false,
    \"error\": {
      \"code\": \"BAD_REQUEST\",
      \"message\": \"Bad request\",
      \"statusCode\": 400,
      \"requestId\": \"req_123\",
      \"suggestion\": 123
    },
    \"timestamp\": \"2025-11-30T10:30:00.000Z\"
  }"

  json.parse(body, decoder.api_error())
  |> should.be_error
}

/// Tests selecting the success decoder for HTTP 200.
pub fn from_response_success_test() {
  let response_decoder =
    decoder.from_response(200, decoder.direct_response(contact_decoder()))

  json.parse(contact_json(), response_decoder)
  |> should.equal(Ok(response.Success(contact())))
}

/// Tests selecting the success decoder for HTTP 201.
pub fn from_response_created_test() {
  let response_decoder =
    decoder.from_response(201, decoder.direct_response(contact_decoder()))

  json.parse(contact_json(), response_decoder)
  |> should.equal(Ok(response.Success(contact())))
}

/// Tests selecting the API error decoder for unsuccessful responses.
pub fn from_response_error_test() {
  let response_decoder =
    decoder.from_response(401, decoder.direct_response(contact_decoder()))

  let assert Ok(response.Error(decoded)) =
    json.parse(auth_error_json(), response_decoder)

  decoded.code
  |> should.equal(error.Auth(error.InvalidApiKey))

  decoded.status_code
  |> should.equal(401)
}

/// Tests that error responses are not decoded as successful resources.
pub fn from_response_unexpected_success_body_test() {
  let response_decoder =
    decoder.from_response(500, decoder.direct_response(contact_decoder()))

  json.parse(contact_json(), response_decoder)
  |> should.be_error
}

/// Tests handling of non-JSON responses from proxies or servers.
pub fn from_response_non_json_test() {
  let response_decoder =
    decoder.from_response(502, decoder.direct_response(contact_decoder()))

  json.parse("<html>Bad Gateway</html>", response_decoder)
  |> should.be_error
}

/// Tests handling of malformed JSON.
pub fn from_response_malformed_json_test() {
  let response_decoder =
    decoder.from_response(200, decoder.direct_response(contact_decoder()))

  json.parse("{\"id\":", response_decoder)
  |> should.be_error
}

/// Tests handling of empty response bodies.
pub fn from_response_empty_body_test() {
  let response_decoder =
    decoder.from_response(200, decoder.direct_response(contact_decoder()))

  json.parse("", response_decoder)
  |> should.be_error
}
