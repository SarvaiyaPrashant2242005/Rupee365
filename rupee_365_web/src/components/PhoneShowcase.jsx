import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { formatCurrency, getCurrencyInfo, triangularTarget } from '../utils/currency'
import AnimatedNumber from './AnimatedNumber'
import { IconCalendar, IconCheckCircle, IconClock, IconFlame, IconLock } from './Icons'

const DEMO_NUMBERS = [
  1, 5, 10, 15, 20,
  25, 30, 50, 75, 100,
  125, 150, 200, 300, 365,
]

const INITIAL_LOCKED = [100, 200, 365]
const INITIAL_UNDOABLE = [25, 50]

export default function PhoneShowcase({ currencyCode = 'INR' }) {
  const [lockedNumbers] = useState(() => new Set(INITIAL_LOCKED))
  const [savedNumbers, setSavedNumbers] = useState(() => new Set(INITIAL_UNDOABLE))
  const [pendingNumbers, setPendingNumbers] = useState(() => new Set([10]))
  const [toast, setToast] = useState(null)
  const toastTimer = useRef(null)
  const stageRef = useRef(null)

  const symbol = getCurrencyInfo(currencyCode).symbol
  const totalTarget = triangularTarget(365)

  useEffect(() => {
    return () => {
      if (toastTimer.current) clearTimeout(toastTimer.current)
    }
  }, [])

  const handleStageMove = useCallback((e) => {
    const el = stageRef.current
    if (!el || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
    const rect = el.getBoundingClientRect()
    const px = (e.clientX - rect.left) / rect.width - 0.5
    const py = (e.clientY - rect.top) / rect.height - 0.5
    el.style.setProperty('--phone-rx', `${(-py * 10).toFixed(2)}deg`)
    el.style.setProperty('--phone-ry', `${(px * 13).toFixed(2)}deg`)
    el.style.setProperty('--px', `${(px * 18).toFixed(1)}px`)
    el.style.setProperty('--py', `${(py * 14).toFixed(1)}px`)
  }, [])

  const handleStageLeave = useCallback(() => {
    const el = stageRef.current
    if (!el) return
    el.style.setProperty('--phone-rx', '3deg')
    el.style.setProperty('--phone-ry', '-7deg')
    el.style.setProperty('--px', '0px')
    el.style.setProperty('--py', '0px')
  }, [])

  const showToast = (msg) => {
    setToast(msg)
    if (toastTimer.current) clearTimeout(toastTimer.current)
    toastTimer.current = setTimeout(() => setToast(null), 2600)
  }

  const baselineOtherEntries = 48
  const baselineOtherAmount = 14890

  const currentSavings = useMemo(() => {
    let sum = baselineOtherAmount
    lockedNumbers.forEach((n) => { sum += n })
    savedNumbers.forEach((n) => { sum += n })
    return sum
  }, [lockedNumbers, savedNumbers])

  const completedEntries = baselineOtherEntries + lockedNumbers.size + savedNumbers.size
  const remainingSavings = Math.max(0, totalTarget - currentSavings)
  const progressPct = Math.min(100, (currentSavings / totalTarget) * 100)

  const pendingTotal = useMemo(() => {
    let sum = 0
    pendingNumbers.forEach((n) => { sum += n })
    return sum
  }, [pendingNumbers])

  const todaySavedList = useMemo(() => {
    return Array.from(savedNumbers).sort((a, b) => b - a)
  }, [savedNumbers])

  const todayTotal = todaySavedList.reduce((acc, n) => acc + n, 0)

  const handleTileClick = (num) => {
    if (lockedNumbers.has(num)) {
      showToast(`Locked — ${symbol}${num} passed the 18-hour undo window.`)
      return
    }
    if (savedNumbers.has(num)) {
      const next = new Set(savedNumbers)
      next.delete(num)
      setSavedNumbers(next)
      showToast(`Undid ${symbol}${num} (within 18h undo window).`)
      return
    }
    const next = new Set(pendingNumbers)
    if (next.has(num)) {
      next.delete(num)
    } else {
      next.add(num)
    }
    setPendingNumbers(next)
  }

  const handleSavePending = () => {
    if (pendingNumbers.size === 0) return
    const nextSaved = new Set(savedNumbers)
    const count = pendingNumbers.size
    const amount = pendingTotal
    pendingNumbers.forEach((n) => nextSaved.add(n))
    setSavedNumbers(nextSaved)
    setPendingNumbers(new Set())
    showToast(`Saved ${count} ${count === 1 ? 'number' : 'numbers'} (+${formatCurrency(amount, currencyCode)}).`)
  }

  return (
    <div
      ref={stageRef}
      className="phone-stage"
      onPointerMove={handleStageMove}
      onPointerLeave={handleStageLeave}
    >
      <div className="phone-glow" aria-hidden="true" />
      <div className="phone-orbit-ring" aria-hidden="true" />

      {/* 3D Floating Gold Coins */}
      <div className="coin-3d coin-3d-lg" aria-hidden="true">
        <span className="coin-face">{symbol}</span>
      </div>
      <div className="coin-3d coin-3d-sm" aria-hidden="true">
        <span className="coin-face">{symbol}</span>
      </div>

      <div className="phone-3d-assembly">
        <div className="float-card float-card-top" aria-hidden="true">
          <div className="float-icon gold">
            <IconFlame size={18} />
          </div>
          <div>
            <div className="float-title">12-Day Streak</div>
            <div className="float-sub">Best record: 19 days</div>
          </div>
        </div>

        <div className="phone-frame" aria-label="Interactive preview of the Rupee365 mobile dashboard">
          <div className="phone-shine" aria-hidden="true" />
          <div className="phone-notch" aria-hidden="true" />
          <div className="phone-screen">
            <div className="phone-topbar">
              <div className="phone-brand">
                <img src="/rupee365_logo.png" alt="" width="28" height="28" />
                <div>
                  <div className="phone-brand-title">365-Day Challenge</div>
                  <div className="phone-brand-sub">Offline SQLite • Local</div>
                </div>
              </div>
              <span className="phone-interactive-badge">
                <span className="pulse-dot" />
                Tap tiles
              </span>
            </div>

            <div className="summary-card">
              <div className="summary-card-sheen" aria-hidden="true" />
              <div className="summary-top">
                <span className="summary-label">Current Savings</span>
                <span className="summary-date-pill">
                  <IconCalendar size={10} />
                  Started Jan 12
                </span>
              </div>

              <div className="summary-amount-row">
                <div className="summary-amount">
                  <AnimatedNumber value={currentSavings} currencyCode={currencyCode} />
                </div>
                <div className="summary-best">Best 19d</div>
              </div>

              <div className="summary-bar" role="progressbar" aria-valuenow={Math.round(progressPct)} aria-valuemin={0} aria-valuemax={100}>
                <div className="summary-bar-fill" style={{ width: `${progressPct.toFixed(1)}%` }} />
              </div>

              <div className="summary-bar-meta">
                <span className="summary-pct">{progressPct.toFixed(1)}% completed</span>
                <span className="summary-entries">{completedEntries} / 365 entries</span>
              </div>

              <div className="summary-metrics">
                <div className="summary-metric">
                  <div className="summary-metric-label">Target</div>
                  <div className="summary-metric-val">
                    {formatCurrency(totalTarget, currencyCode)}
                  </div>
                </div>
                <div className="summary-metric">
                  <div className="summary-metric-label">Remaining</div>
                  <div className="summary-metric-val gold">
                    <AnimatedNumber value={remainingSavings} currencyCode={currencyCode} />
                  </div>
                </div>
                <div className="summary-metric">
                  <div className="summary-metric-label">Streak</div>
                  <div className="summary-metric-val">
                    <span className="flame-flicker" style={{ color: 'var(--gold)', display: 'inline-flex' }}>
                      <IconFlame size={12} />
                    </span>
                    12 days
                  </div>
                </div>
              </div>
            </div>

            <div className="phone-section-label">
              <span>Quick Number Grid</span>
              <span className="phone-section-hint">Tap to stage or undo</span>
            </div>

            <div className="mini-grid">
              {DEMO_NUMBERS.map((num) => {
                const isLocked = lockedNumbers.has(num)
                const isSaved = savedNumbers.has(num)
                const isPending = pendingNumbers.has(num)
                const stateClass = isLocked
                  ? 'locked'
                  : isSaved
                    ? 'saved'
                    : isPending
                      ? 'pending'
                      : ''

                return (
                  <button
                    key={num}
                    type="button"
                    className={`mini-tile ${stateClass}`}
                    onClick={() => handleTileClick(num)}
                    aria-label={
                      isLocked
                        ? `${symbol}${num} saved and locked`
                        : isSaved
                          ? `${symbol}${num} saved, tap to undo`
                          : isPending
                            ? `${symbol}${num} selected`
                            : `${symbol}${num} available`
                    }
                  >
                    {num}
                    {isLocked && (
                      <span className="tile-badge-corner" aria-hidden="true">
                        <IconLock size={9} />
                      </span>
                    )}
                    {isSaved && (
                      <span className="tile-badge-corner" aria-hidden="true">
                        <IconCheckCircle size={9} />
                      </span>
                    )}
                    {isPending && <span className="tile-pending-dot" aria-hidden="true" />}
                  </button>
                )
              })}
            </div>

            {pendingNumbers.size > 0 && (
              <div className="phone-save-bar">
                <span>
                  {pendingNumbers.size} selected •{' '}
                  <strong>
                    <AnimatedNumber value={pendingTotal} currencyCode={currencyCode} duration={260} />
                  </strong>
                </span>
                <button type="button" className="phone-save-btn" onClick={handleSavePending}>
                  Save
                </button>
              </div>
            )}

            <div className="phone-section-label">
              <span>Recent Activity</span>
              <span className="phone-section-hint">Grouped by date</span>
            </div>

            <div className="mini-activity">
              <div className="mini-activity-row">
                <div className="mini-date-badge">
                  <span>DEC</span>
                  <span>26</span>
                </div>
                <div className="mini-activity-info">
                  <div className="mini-activity-day">
                    Today
                    <span className="mini-activity-count">
                      {todaySavedList.length} {todaySavedList.length === 1 ? 'entry' : 'entries'}
                    </span>
                  </div>
                  <div className="mini-pills">
                    {todaySavedList.length > 0 ? (
                      todaySavedList.slice(0, 4).map((n) => (
                        <span key={n} className="mini-pill">
                          {symbol}{n}
                        </span>
                      ))
                    ) : (
                      <span className="mini-pill">Tap a number above</span>
                    )}
                    {todaySavedList.length > 4 && (
                      <span className="mini-pill">+{todaySavedList.length - 4}</span>
                    )}
                  </div>
                </div>
                <div>
                  <div className="mini-activity-amount">
                    +<AnimatedNumber value={todayTotal} currencyCode={currencyCode} duration={300} />
                  </div>
                  <div className="mini-activity-sub">Saved</div>
                </div>
              </div>

              <div className="mini-activity-row">
                <div className="mini-date-badge">
                  <span>DEC</span>
                  <span>24</span>
                </div>
                <div className="mini-activity-info">
                  <div className="mini-activity-day">
                    2 days ago
                    <span className="mini-activity-count">3 entries</span>
                  </div>
                  <div className="mini-pills">
                    <span className="mini-pill">{symbol}365</span>
                    <span className="mini-pill">{symbol}200</span>
                    <span className="mini-pill">{symbol}100</span>
                  </div>
                </div>
                <div>
                  <div className="mini-activity-amount">
                    +{formatCurrency(665, currencyCode)}
                  </div>
                  <div className="mini-activity-sub">Locked</div>
                </div>
              </div>
            </div>

            {toast && (
              <div className="phone-toast" role="status" aria-live="polite">
                {toast}
              </div>
            )}
          </div>
        </div>

        <div className="float-card float-card-bottom" aria-hidden="true">
          <div className="float-icon emerald">
            <IconClock size={18} />
          </div>
          <div>
            <div className="float-title">18-Hour Undo Window</div>
            <div className="float-sub">Locks safely after 18h</div>
          </div>
        </div>
      </div>
    </div>
  )
}
