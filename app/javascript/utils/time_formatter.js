export function formatCountdown(milliseconds) {
  if (milliseconds <= 0) return null

  const minutes = Math.floor(milliseconds / 60000)
  const seconds = Math.floor((milliseconds % 60000) / 1000)
  return `Expires in ${minutes}:${seconds.toString().padStart(2, "0")}`
}
