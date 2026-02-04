const ERROR_MESSAGES = {
  1: "Location access was denied.",
  2: "Location information unavailable.",
  3: "Request timed out."
}

export function formatGeolocationError(error) {
  return "Could not get your location. " + (ERROR_MESSAGES[error.code] || "Unknown error.")
}
