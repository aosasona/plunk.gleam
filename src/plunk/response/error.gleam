import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/option.{type Option}
import gleam/string

/// All documented authentication-related error codes.
pub type AuthErrorCode {
  Unauthorized
  InvalidCredentials
  MissingAuth
  InvalidApiKey
  Forbidden
  ProjectAccessDenied
  ProjectDisabled
  EmailVerificationRequired
}

/// All documented validation-related error codes.
pub type ValidationErrorCode {
  BadRequest
  Generic
  InvalidEmail
  InvalidRequestBody
  MissingRequiredField
}

/// All documented resource-related error codes.
pub type ResourceErrorCode {
  ResourceNotFound
  ContactNotFound
  TemplateNotFound
  CampaignNotFound
  WorkflowNotFound
  Conflict
  EmailNotScheduled
}

/// All documented billing-related error codes.
pub type BillingErrorCode {
  RateLimitExceeded
  BillingLimitExceeded
  UpgradeRequired
}

/// All documented server-related error codes.
pub type ServerErrorCode {
  InternalServerError
  DatabaseError
  ExternalServiceError
}

/// All documented error codes, categorized by their type (authentication, validation, resource, billing, server).
/// An `Unknown` variant is included to handle any error codes in the future before the library is updated.
pub type ErrorCode {
  Auth(AuthErrorCode)
  Validation(ValidationErrorCode)
  Resource(ResourceErrorCode)
  Billing(BillingErrorCode)
  Server(ServerErrorCode)
  Unknown(String)
}

pub type FieldErrorCode {
  InvalidString
  InvalidType
  UnknownFieldError(String)
}

/// Represents a validation error with details about the field, message, and error code.
pub type ValidationError {
  ValidationError(field: String, message: String, code: FieldErrorCode)
}

/// Represents a structured error returned by the Plunk API.
pub type ApiError {
  ApiError(
    request_id: String,
    code: ErrorCode,
    status_code: Int,
    message: String,
    errors: List(ValidationError),
    details: Option(Dict(String, Dynamic)),
    suggestion: Option(String),
    timestamp: String,
  )
}

/// Converts a field-level error code to its string representation.
pub fn field_code_to_string(code: FieldErrorCode) -> String {
  case code {
    InvalidString -> "invalid_string"
    InvalidType -> "invalid_type"
    UnknownFieldError(code) -> code
  }
}

/// Converts a string into its corresponding field-level error code.
pub fn string_to_field_code(code: String) -> FieldErrorCode {
  case code {
    "invalid_string" -> InvalidString
    "invalid_type" -> InvalidType
    _ -> UnknownFieldError(code)
  }
}

/// Converts an authentication error code to its string representation.
pub fn auth_code_to_string(code: AuthErrorCode) -> String {
  case code {
    Unauthorized -> "UNAUTHORIZED"
    InvalidCredentials -> "INVALID_CREDENTIALS"
    MissingAuth -> "MISSING_AUTH"
    InvalidApiKey -> "INVALID_API_KEY"
    Forbidden -> "FORBIDDEN"
    ProjectAccessDenied -> "PROJECT_ACCESS_DENIED"
    ProjectDisabled -> "PROJECT_DISABLED"
    EmailVerificationRequired -> "EMAIL_VERIFICATION_REQUIRED"
  }
}

/// Converts a validation error code to its string representation.
pub fn validation_code_to_string(code: ValidationErrorCode) -> String {
  case code {
    BadRequest -> "BAD_REQUEST"
    Generic -> "VALIDATION_ERROR"
    InvalidEmail -> "INVALID_EMAIL"
    InvalidRequestBody -> "INVALID_REQUEST_BODY"
    MissingRequiredField -> "MISSING_REQUIRED_FIELD"
  }
}

/// Converts a resource error code to its string representation.
pub fn resource_code_to_string(code: ResourceErrorCode) -> String {
  case code {
    ResourceNotFound -> "RESOURCE_NOT_FOUND"
    ContactNotFound -> "CONTACT_NOT_FOUND"
    TemplateNotFound -> "TEMPLATE_NOT_FOUND"
    CampaignNotFound -> "CAMPAIGN_NOT_FOUND"
    WorkflowNotFound -> "WORKFLOW_NOT_FOUND"
    Conflict -> "CONFLICT"
    EmailNotScheduled -> "EMAIL_NOT_SCHEDULED"
  }
}

/// Converts a billing error code to its string representation.
pub fn billing_code_to_string(code: BillingErrorCode) -> String {
  case code {
    RateLimitExceeded -> "RATE_LIMIT_EXCEEDED"
    BillingLimitExceeded -> "BILLING_LIMIT_EXCEEDED"
    UpgradeRequired -> "UPGRADE_REQUIRED"
  }
}

/// Converts a server error code to its string representation.
pub fn server_code_to_string(code: ServerErrorCode) -> String {
  case code {
    InternalServerError -> "INTERNAL_SERVER_ERROR"
    DatabaseError -> "DATABASE_ERROR"
    ExternalServiceError -> "EXTERNAL_SERVICE_ERROR"
  }
}

/// Converts any error code to its string representation.
pub fn error_code_to_string(code: ErrorCode) -> String {
  case code {
    Auth(code) -> auth_code_to_string(code)
    Validation(code) -> validation_code_to_string(code)
    Resource(code) -> resource_code_to_string(code)
    Billing(code) -> billing_code_to_string(code)
    Server(code) -> server_code_to_string(code)
    Unknown(code) -> code
  }
}

/// Converts a string representation into its corresponding error code.
/// Unrecognized codes are preserved as Unknown.
pub fn string_to_error_code(code: String) -> ErrorCode {
  case string.uppercase(code) {
    // Authentication & Authorization
    "UNAUTHORIZED" -> Auth(Unauthorized)
    "INVALID_CREDENTIALS" -> Auth(InvalidCredentials)
    "MISSING_AUTH" -> Auth(MissingAuth)
    "INVALID_API_KEY" -> Auth(InvalidApiKey)
    "FORBIDDEN" -> Auth(Forbidden)
    "PROJECT_ACCESS_DENIED" -> Auth(ProjectAccessDenied)
    "PROJECT_DISABLED" -> Auth(ProjectDisabled)
    "EMAIL_VERIFICATION_REQUIRED" -> Auth(EmailVerificationRequired)

    // Validation & Input Errors
    "BAD_REQUEST" -> Validation(BadRequest)
    "VALIDATION_ERROR" -> Validation(Generic)
    "INVALID_EMAIL" -> Validation(InvalidEmail)
    "INVALID_REQUEST_BODY" -> Validation(InvalidRequestBody)
    "MISSING_REQUIRED_FIELD" -> Validation(MissingRequiredField)

    // Resource Errors
    "RESOURCE_NOT_FOUND" -> Resource(ResourceNotFound)
    "CONTACT_NOT_FOUND" -> Resource(ContactNotFound)
    "TEMPLATE_NOT_FOUND" -> Resource(TemplateNotFound)
    "CAMPAIGN_NOT_FOUND" -> Resource(CampaignNotFound)
    "WORKFLOW_NOT_FOUND" -> Resource(WorkflowNotFound)
    "CONFLICT" -> Resource(Conflict)
    "EMAIL_NOT_SCHEDULED" -> Resource(EmailNotScheduled)

    // Rate Limiting & Billing
    "RATE_LIMIT_EXCEEDED" -> Billing(RateLimitExceeded)
    "BILLING_LIMIT_EXCEEDED" -> Billing(BillingLimitExceeded)
    "UPGRADE_REQUIRED" -> Billing(UpgradeRequired)

    // Server Errors
    "INTERNAL_SERVER_ERROR" -> Server(InternalServerError)
    "DATABASE_ERROR" -> Server(DatabaseError)
    "EXTERNAL_SERVICE_ERROR" -> Server(ExternalServiceError)

    _ -> Unknown(code)
  }
}

/// Converts a string representation into a validation error code.
pub fn string_to_validation_code(code: String) -> ValidationErrorCode {
  case string_to_error_code(code) {
    Validation(code) -> code
    _ -> Generic
  }
}
