import { useCallback, useRef } from 'react'

/**
 * Reusable GPU-accelerated 3D perspective tilt wrapper with cursor-tracking glare.
 * Automatically gentle on desktop and harmless on touch devices.
 */
export default function Tilt3D({
  children,
  className = '',
  maxTilt = 7,
  scale = 1.018,
  glare = true,
  perspective = 1100,
  style,
}) {
  const ref = useRef(null)

  const handleMove = useCallback(
    (e) => {
      const el = ref.current
      if (!el || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
      const rect = el.getBoundingClientRect()
      const px = (e.clientX - rect.left) / rect.width
      const py = (e.clientY - rect.top) / rect.height
      const rx = (0.5 - py) * 2 * maxTilt
      const ry = (px - 0.5) * 2 * maxTilt

      el.style.setProperty('--rx', `${rx.toFixed(2)}deg`)
      el.style.setProperty('--ry', `${ry.toFixed(2)}deg`)
      el.style.setProperty('--scale', `${scale}`)
      el.style.setProperty('--gx', `${(px * 100).toFixed(1)}%`)
      el.style.setProperty('--gy', `${(py * 100).toFixed(1)}%`)
      el.style.setProperty('--glare-o', '1')
    },
    [maxTilt, scale]
  )

  const handleLeave = useCallback(() => {
    const el = ref.current
    if (!el) return
    el.style.setProperty('--rx', '0deg')
    el.style.setProperty('--ry', '0deg')
    el.style.setProperty('--scale', '1')
    el.style.setProperty('--glare-o', '0')
  }, [])

  return (
    <div
      ref={ref}
      className={`tilt-3d ${className}`}
      style={{ perspective: `${perspective}px`, ...style }}
      onPointerMove={handleMove}
      onPointerLeave={handleLeave}
    >
      <div className="tilt-3d-inner">
        {children}
        {glare && <span className="tilt-3d-glare" aria-hidden="true" />}
      </div>
    </div>
  )
}
