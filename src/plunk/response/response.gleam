import gleam/option.{type Option}
import plunk/response/error

/// Represents pagination information for paginated responses.
/// Plunk supports both cursor-based and page-based pagination.
pub type Pagination {
  CursorPagination(cursor: Option(String), has_more: Bool, total: Int)

  PagePagination(page: Int, page_size: Int, total: Int)
}

/// Represents the different types of responses that can
/// be returned from an API call.
pub type Response(data) {
  Success(data)
  PaginatedSuccess(data: List(data), pagination: Pagination)
  Error(error.ApiError)
}
