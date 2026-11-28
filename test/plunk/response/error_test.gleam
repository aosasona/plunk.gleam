/// These tests are entirely LLM-generated and based on both source code and available API and error documentations at:
/// - https://docs.useplunk.com/api-reference/overview.md
/// - https://docs.useplunk.com/api-reference/errors.md
import gleam/list
import gleeunit/should
import plunk/response/error

/// Returns all documented API error codes and their string representations.
fn error_codes() -> List(#(error.ErrorCode, String)) {
  [
    // Authentication & Authorization
    #(error.Auth(error.Unauthorized), "UNAUTHORIZED"),
    #(error.Auth(error.InvalidCredentials), "INVALID_CREDENTIALS"),
    #(error.Auth(error.MissingAuth), "MISSING_AUTH"),
    #(error.Auth(error.InvalidApiKey), "INVALID_API_KEY"),
    #(error.Auth(error.Forbidden), "FORBIDDEN"),
    #(error.Auth(error.ProjectAccessDenied), "PROJECT_ACCESS_DENIED"),
    #(error.Auth(error.ProjectDisabled), "PROJECT_DISABLED"),
    #(
      error.Auth(error.EmailVerificationRequired),
      "EMAIL_VERIFICATION_REQUIRED",
    ),

    // Validation & Input
    #(error.Validation(error.BadRequest), "BAD_REQUEST"),
    #(error.Validation(error.Generic), "VALIDATION_ERROR"),
    #(error.Validation(error.InvalidEmail), "INVALID_EMAIL"),
    #(error.Validation(error.InvalidRequestBody), "INVALID_REQUEST_BODY"),
    #(error.Validation(error.MissingRequiredField), "MISSING_REQUIRED_FIELD"),

    // Resource
    #(error.Resource(error.ResourceNotFound), "RESOURCE_NOT_FOUND"),
    #(error.Resource(error.ContactNotFound), "CONTACT_NOT_FOUND"),
    #(error.Resource(error.TemplateNotFound), "TEMPLATE_NOT_FOUND"),
    #(error.Resource(error.CampaignNotFound), "CAMPAIGN_NOT_FOUND"),
    #(error.Resource(error.WorkflowNotFound), "WORKFLOW_NOT_FOUND"),
    #(error.Resource(error.Conflict), "CONFLICT"),
    #(error.Resource(error.EmailNotScheduled), "EMAIL_NOT_SCHEDULED"),

    // Rate Limiting & Billing
    #(error.Billing(error.RateLimitExceeded), "RATE_LIMIT_EXCEEDED"),
    #(error.Billing(error.BillingLimitExceeded), "BILLING_LIMIT_EXCEEDED"),
    #(error.Billing(error.UpgradeRequired), "UPGRADE_REQUIRED"),

    // Server
    #(error.Server(error.InternalServerError), "INTERNAL_SERVER_ERROR"),
    #(error.Server(error.DatabaseError), "DATABASE_ERROR"),
    #(error.Server(error.ExternalServiceError), "EXTERNAL_SERVICE_ERROR"),
  ]
}

/// Tests serialization of every documented API error code.
pub fn error_code_to_string_test() {
  error_codes()
  |> list.each(fn(entry) {
    let #(code, expected) = entry

    error.error_code_to_string(code)
    |> should.equal(expected)
  })
}

/// Tests deserialization of every documented API error code.
pub fn string_to_error_code_test() {
  error_codes()
  |> list.each(fn(entry) {
    let #(expected, code) = entry

    error.string_to_error_code(code)
    |> should.equal(expected)
  })
}

/// Tests that error codes survive a serialization round trip.
pub fn error_code_round_trip_test() {
  error_codes()
  |> list.each(fn(entry) {
    let #(code, _) = entry

    code
    |> error.error_code_to_string
    |> error.string_to_error_code
    |> should.equal(code)
  })
}

/// Tests case-insensitive API error code parsing.
pub fn lowercase_error_code_test() {
  error.string_to_error_code("invalid_api_key")
  |> should.equal(error.Auth(error.InvalidApiKey))
}

/// Tests that unknown API error codes are preserved.
pub fn unknown_error_code_test() {
  error.string_to_error_code("FUTURE_ERROR")
  |> should.equal(error.Unknown("FUTURE_ERROR"))
}

/// Tests serialization of unknown API error codes.
pub fn unknown_error_code_to_string_test() {
  error.error_code_to_string(error.Unknown("FUTURE_ERROR"))
  |> should.equal("FUTURE_ERROR")
}

/// Tests that unknown error codes retain their original casing.
pub fn unknown_error_code_preserves_case_test() {
  error.string_to_error_code("Future_Error")
  |> should.equal(error.Unknown("Future_Error"))
}

/// Tests that unknown error codes survive a serialization round trip.
pub fn unknown_error_code_round_trip_test() {
  let code = error.Unknown("Future_Error")

  code
  |> error.error_code_to_string
  |> error.string_to_error_code
  |> should.equal(code)
}

/// Tests serialization and deserialization of known field-level error codes.
pub fn field_error_codes_test() {
  let codes = [
    #(error.InvalidString, "invalid_string"),
    #(error.InvalidType, "invalid_type"),
  ]

  codes
  |> list.each(fn(entry) {
    let #(code, expected) = entry

    error.field_code_to_string(code)
    |> should.equal(expected)

    error.string_to_field_code(expected)
    |> should.equal(code)
  })
}

/// Tests that undocumented field-level errors are preserved.
pub fn unknown_field_error_code_test() {
  let code = error.UnknownFieldError("future_field_error")

  error.string_to_field_code("future_field_error")
  |> should.equal(code)

  error.field_code_to_string(code)
  |> should.equal("future_field_error")
}

/// Tests that unknown field-level errors survive a serialization round trip.
pub fn unknown_field_error_round_trip_test() {
  let code = error.UnknownFieldError("future_field_error")

  code
  |> error.field_code_to_string
  |> error.string_to_field_code
  |> should.equal(code)
}
