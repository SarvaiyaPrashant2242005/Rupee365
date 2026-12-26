import { useEffect, useRef, useState } from 'react'
import { formatCurrency } from '../utils/currency'

/**
 * Smoothly eases an integer currency amount from its previous value to the target.
 */
export default function AnimatedNumber({ value, currencyCode = 'INR', duration = 480 }) {
  const [display, setDisplay] = useState(value)
  const prevRef = useRef(value)

  useEffect(() => {
    const from = prevRef.current
    const to = value
    if (from === to) return undefined

    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      prevRef.current = to
      const raf = requestAnimationFrame(() => setDisplay(to))
      return () => cancelAnimationFrame(raf)
    }

    let rafId = 0
    const start = performance.now()
    const easeOutCubic = (t) => 1 - Math.pow(1 - t, 3)

    const tick = (now) => {
      const elapsed = now - start
      const progress = Math.min(1, elapsed / duration)
      const current = Math.round(from + (to - from) * easeOutCubic(progress))
      setDisplay(current)
      if (progress < 1) {
        rafId = requestAnimationFrame(tick)
      } else {
        prevRef.current = to
      }
    }

    rafId = requestAnimationFrame(tick)
    return () => cancelAnimationFrame(rafId)
  }, [value, duration])

  return <>{formatCurrency(display, currencyCode)}</>
}
