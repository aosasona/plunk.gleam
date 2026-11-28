const default_base_url = "https://next-api.useplunk.com"

const default_authn_header_key = "Authorization"

const default_authn_header_value = "Bearer "

/// Returns the default base URL for the Plunk API.
pub fn get_default_base_url() -> String {
  default_base_url
}

/// Returns the default authentication header for the Plunk API.
pub fn get_default_authn_header_key() -> String {
  default_authn_header_key
}

/// Returns the default authentication header value prefix for the Plunk API.
pub fn get_default_authn_header_value() -> String {
  default_authn_header_value
}
