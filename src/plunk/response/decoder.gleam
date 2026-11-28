import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode.{type Decoder}
import gleam/option.{type Option, None}
import plunk/response/error
import plunk/response/response.{type Response}

/// Decodes an API-level error code.
pub fn error_code() -> Decoder(error.ErrorCode) {
  decode.string
  |> decode.map(error.string_to_error_code)
}

/// Decodes a field-level validation error code.
pub fn field_error_code() -> Decoder(error.FieldErrorCode) {
  decode.string
  |> decode.map(error.string_to_field_code)
}

/// Decodes an individual field-level validation error.
pub fn validation_error() -> Decoder(error.ValidationError) {
  use field <- decode.field("field", decode.string)
  use message <- decode.field("message", decode.string)
  use code <- decode.field("code", field_error_code())

  decode.success(error.ValidationError(field:, message:, code:))
}

/// Decodes additional context associated with an API error.
fn error_details() -> Decoder(Option(Dict(String, Dynamic))) {
  decode.optional(decode.dict(decode.string, decode.dynamic))
}

/// Decodes the complete API error envelope.
pub fn api_error() -> Decoder(error.ApiError) {
  use timestamp <- decode.field("timestamp", decode.string)

  use api_error <- decode.field("error", {
    use request_id <- decode.field("requestId", decode.string)
    use code <- decode.field("code", error_code())
    use status_code <- decode.field("statusCode", decode.int)
    use message <- decode.field("message", decode.string)
    use errors <- decode.optional_field(
      "errors",
      [],
      decode.list(validation_error()),
    )
    use details <- decode.optional_field("details", None, error_details())
    use suggestion <- decode.optional_field(
      "suggestion",
      None,
      decode.optional(decode.string),
    )

    error.ApiError(
      request_id: request_id,
      code: code,
      status_code: status_code,
      message: message,
      errors: errors,
      details: details,
      suggestion: suggestion,
      timestamp: timestamp,
    )
    |> decode.success
  })

  decode.success(api_error)
}

/// Decodes cursor-based pagination metadata.
pub fn cursor_pagination() -> Decoder(response.Pagination) {
  use cursor <- decode.optional_field(
    "cursor",
    None,
    decode.optional(decode.string),
  )
  use has_more <- decode.field("hasMore", decode.bool)
  use total <- decode.field("total", decode.int)

  decode.success(response.CursorPagination(cursor:, has_more:, total:))
}

/// Decodes page-based pagination metadata.
pub fn page_pagination() -> Decoder(response.Pagination) {
  use page <- decode.field("page", decode.int)
  use page_size <- decode.field("pageSize", decode.int)
  use total <- decode.field("total", decode.int)

  decode.success(response.PagePagination(page:, page_size:, total:))
}

/// Decodes a wrapped public API response.
pub fn wrapped_response(
  data_decoder: Decoder(data),
) -> Decoder(Response(data)) {
  use data <- decode.field("data", data_decoder)

  decode.success(response.Success(data))
}

/// Decodes a response containing a resource directly.
pub fn direct_response(data_decoder: Decoder(data)) -> Decoder(Response(data)) {
  data_decoder
  |> decode.map(response.Success)
}

/// Decodes a cursor-paginated response.
pub fn cursor_paginated(
  data_decoder: Decoder(data),
) -> Decoder(Response(data)) {
  use data <- decode.field("data", decode.list(data_decoder))
  use pagination <- decode.then(cursor_pagination())

  decode.success(response.PaginatedSuccess(data:, pagination:))
}

/// Decodes a page-paginated response.
pub fn page_paginated(data_decoder: Decoder(data)) -> Decoder(Response(data)) {
  use data <- decode.field("data", decode.list(data_decoder))
  use pagination <- decode.then(page_pagination())

  decode.success(response.PaginatedSuccess(data:, pagination:))
}

/// Decodes an API response using its HTTP status code.
///
/// Successful responses are decoded using the supplied decoder.
/// Unsuccessful responses are decoded using the standard API error decoder.
pub fn from_response(
  status_code: Int,
  success_decoder: Decoder(Response(data)),
) -> Decoder(Response(data)) {
  case status_code >= 200 && status_code < 300 {
    True -> success_decoder
    False -> api_error() |> decode.map(response.Error)
  }
}
