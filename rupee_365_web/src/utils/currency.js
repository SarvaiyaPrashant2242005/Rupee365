export const CURRENCIES = [
  { code: 'INR', symbol: '₹', name: 'Indian Rupee', locale: 'en-IN' },
  { code: 'USD', symbol: '$', name: 'US Dollar', locale: 'en-US' },
  { code: 'EUR', symbol: '€', name: 'Euro', locale: 'en-IE' },
  { code: 'GBP', symbol: '£', name: 'British Pound', locale: 'en-GB' },
]

export const CHALLENGE_PRESETS = [30, 50, 100, 180, 365]

export function getCurrencyInfo(code = 'INR') {
  const upper = String(code).toUpperCase()
  return CURRENCIES.find((c) => c.code === upper) || CURRENCIES[0]
}

export function formatCurrency(amount, currencyCode = 'INR') {
  const info = getCurrencyInfo(currencyCode)
  return new Intl.NumberFormat(info.locale, {
    style: 'currency',
    currency: info.code,
    maximumFractionDigits: 0,
    minimumFractionDigits: 0,
  }).format(amount)
}

export function formatNumber(amount, currencyCode = 'INR') {
  const info = getCurrencyInfo(currencyCode)
  return new Intl.NumberFormat(info.locale).format(amount)
}

export function triangularTarget(n) {
  const safe = Math.max(0, Math.floor(Number(n) || 0))
  return (safe * (safe + 1)) / 2
}
