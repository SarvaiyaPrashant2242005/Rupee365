import { useMemo, useState } from 'react'
import {
  CHALLENGE_PRESETS,
  CURRENCIES,
  formatCurrency,
  formatNumber,
  getCurrencyInfo,
  triangularTarget,
} from '../utils/currency'
import AnimatedNumber from './AnimatedNumber'
import { IconCheckCircle, IconClock, IconLock, IconSearch, IconUndo } from './Icons'
import Tilt3D from './Tilt3D'

const FILTERS = [
  { id: 'all', label: 'All' },
  { id: 'available', label: 'Available' },
  { id: 'selected', label: 'Selected' },
]

export default function CalculatorAndGrid({ currencyCode, onCurrencyChange }) {
  const [challengeDays, setChallengeDays] = useState(365)
  const [gridSize, setGridSize] = useState(30)
  const [filter, setFilter] = useState('all')
  const [search, setSearch] = useState('')
  const [lockedSet, setLockedSet] = useState(() => new Set([3, 12, 24]))
  const [savedSet, setSavedSet] = useState(() => new Set([7, 15]))
  const [pendingSet, setPendingSet] = useState(() => new Set([1, 20]))
  const [feedback, setFeedback] = useState(
    'Tap any available number to stage multiple entries, then click Save.'
  )

  const symbol = getCurrencyInfo(currencyCode).symbol
  const safeDays = Math.min(3650, Math.max(1, Math.floor(Number(challengeDays) || 1)))
  const target = triangularTarget(safeDays)
  const averagePerEntry = Math.round(target / safeDays)
  const midpoint = Math.ceil(safeDays / 2)

  const handleCustomInput = (e) => {
    const raw = e.target.value
    if (raw === '') {
      setChallengeDays('')
      return
    }
    const parsed = parseInt(raw, 10)
    if (!Number.isNaN(parsed)) {
      setChallengeDays(Math.min(3650, Math.max(1, parsed)))
    }
  }

  const handleGridSizeChange = (size) => {
    setGridSize(size)
    setLockedSet(new Set(size === 30 ? [3, 12, 24] : [3, 12, 24, 38, 45]))
    setSavedSet(new Set([7, 15]))
    setPendingSet(new Set([1, 20]))
    setSearch('')
    setFilter('all')
    setFeedback(`Switched preview to a ${size}-day grid (${formatCurrency(triangularTarget(size), currencyCode)} target).`)
  }

  const pendingTotal = useMemo(() => {
    let total = 0
    pendingSet.forEach((n) => { total += n })
    return total
  }, [pendingSet])

  const visibleNumbers = useMemo(() => {
    const query = search.trim()
    const items = []
    for (let i = 1; i <= gridSize; i += 1) {
      if (query && !String(i).includes(query)) continue
      const isPending = pendingSet.has(i)
      const isSaved = savedSet.has(i) || lockedSet.has(i)
      if (filter === 'available' && (isPending || isSaved)) continue
      if (filter === 'selected' && !isPending && !isSaved) continue
      items.push(i)
    }
    return items
  }, [gridSize, search, filter, pendingSet, savedSet, lockedSet])

  const handleTileTap = (num) => {
    if (lockedSet.has(num)) {
      setFeedback(`Locked — ${symbol}${num} is older than 18 hours and protected from accidental deletion.`)
      return
    }
    if (savedSet.has(num)) {
      const next = new Set(savedSet)
      next.delete(num)
      setSavedSet(next)
      setFeedback(`Undid ${symbol}${num}. Entries saved within 18 hours can always be undone.`)
      return
    }
    const next = new Set(pendingSet)
    if (next.has(num)) {
      next.delete(num)
      setFeedback(`Removed ${symbol}${num} from selection.`)
    } else {
      next.add(num)
      setFeedback(`Staged ${symbol}${num}. Tap again to deselect, or save all staged numbers together.`)
    }
    setPendingSet(next)
  }

  const handleSaveSelected = () => {
    if (pendingSet.size === 0) return
    const nextSaved = new Set(savedSet)
    const count = pendingSet.size
    const amt = pendingTotal
    pendingSet.forEach((n) => nextSaved.add(n))
    setSavedSet(nextSaved)
    setPendingSet(new Set())
    setFeedback(
      `Saved ${count} ${count === 1 ? 'entry' : 'entries'} (${formatCurrency(amt, currencyCode)}). Tap any emerald tile to test 18h undo.`
    )
  }

  const handleResetDemo = () => {
    setLockedSet(new Set(gridSize === 30 ? [3, 12, 24] : [3, 12, 24, 38, 45]))
    setSavedSet(new Set([7, 15]))
    setPendingSet(new Set([1, 20]))
    setFilter('all')
    setSearch('')
    setFeedback('Grid reset! Try staging multiple numbers and saving them together.')
  }

  return (
    <section id="calculator" className="section">
      <div className="container">
        <div className="section-head" data-reveal="up">
          <div className="eyebrow">
            <span className="eyebrow-dot" />
            Interactive Preview
          </div>
          <h2 className="section-title">Calculate your goal. Test the grid.</h2>
          <p className="section-desc">
            Every challenge automatically calculates its exact total using{' '}
            <strong>N × (N + 1) / 2</strong>. Switch currencies or tap the grid below to feel how
            Rupee365 works before you even install it.
          </p>
        </div>

        <div className="lab-grid">
          {/* Calculator Card */}
          <div className="card card-elevated" data-reveal="tilt" style={{ '--reveal-d': '0ms' }}>
            <div className="calc-top">
              <h3>Target Calculator</h3>
              <div className="currency-switch" role="group" aria-label="Select currency">
                {CURRENCIES.map((cur) => (
                  <button
                    key={cur.code}
                    type="button"
                    className={`currency-btn ${currencyCode === cur.code ? 'active' : ''}`}
                    onClick={() => onCurrencyChange(cur.code)}
                  >
                    {cur.symbol} {cur.code}
                  </button>
                ))}
              </div>
            </div>

            <div className="preset-row" role="group" aria-label="Challenge length presets">
              {CHALLENGE_PRESETS.map((preset) => (
                <button
                  key={preset}
                  type="button"
                  className={`preset-chip ${safeDays === preset ? 'active' : ''}`}
                  onClick={() => setChallengeDays(preset)}
                >
                  {preset} Days
                </button>
              ))}
            </div>

            <div className="calc-input-row">
              <label htmlFor="custom-length-input" className="calc-input-label">
                Custom challenge length (1 – 3,650)
              </label>
              <input
                id="custom-length-input"
                type="number"
                min={1}
                max={3650}
                value={challengeDays}
                onChange={handleCustomInput}
                onBlur={() => setChallengeDays(safeDays)}
                className="calc-num-input"
              />
            </div>

            <input
              type="range"
              min={1}
              max={1000}
              value={Math.min(1000, safeDays)}
              onChange={(e) => setChallengeDays(Number(e.target.value))}
              className="calc-slider"
              aria-label="Challenge length slider"
            />

            <Tilt3D maxTilt={5} scale={1.01}>
              <div className="calc-result">
                <div className="calc-result-sheen" aria-hidden="true" />
                <div className="calc-result-label">
                  Total target for a {formatNumber(safeDays, currencyCode)}-day challenge
                </div>
                <div className="calc-result-value">
                  <AnimatedNumber value={target} currencyCode={currencyCode} duration={360} />
                </div>
                <code className="calc-formula">
                  {formatNumber(safeDays, currencyCode)} × ({formatNumber(safeDays, currencyCode)} + 1) / 2
                </code>
              </div>
            </Tilt3D>

            <div className="calc-stats">
              <div className="calc-stat-box">
                <span>Average per number</span>
                <strong>
                  <AnimatedNumber value={averagePerEntry} currencyCode={currencyCode} duration={320} />
                </strong>
              </div>
              <div className="calc-stat-box">
                <span>Midpoint entry</span>
                <strong>
                  <AnimatedNumber value={midpoint} currencyCode={currencyCode} duration={320} />
                </strong>
              </div>
            </div>
          </div>

          {/* Interactive Savings Grid Playground */}
          <div className="card card-elevated" data-reveal="tilt" style={{ '--reveal-d': '100ms' }}>
            <div className="playground-head">
              <h3>Savings Grid Playground</h3>
              <div className="playground-size" role="group" aria-label="Grid preview size">
                <button
                  type="button"
                  className={`size-btn ${gridSize === 30 ? 'active' : ''}`}
                  onClick={() => handleGridSizeChange(30)}
                >
                  30 Days
                </button>
                <button
                  type="button"
                  className={`size-btn ${gridSize === 50 ? 'active' : ''}`}
                  onClick={() => handleGridSizeChange(50)}
                >
                  50 Days
                </button>
              </div>
            </div>

            <div className="playground-controls">
              <div className="filter-pills" role="group" aria-label="Filter numbers">
                {FILTERS.map((f) => (
                  <button
                    key={f.id}
                    type="button"
                    className={`filter-pill ${filter === f.id ? 'active' : ''}`}
                    onClick={() => setFilter(f.id)}
                  >
                    {f.label}
                  </button>
                ))}
              </div>

              <label className="search-box">
                <IconSearch size={14} />
                <input
                  type="text"
                  inputMode="numeric"
                  placeholder="Find number…"
                  value={search}
                  onChange={(e) => setSearch(e.target.value.replace(/[^0-9]/g, ''))}
                  aria-label="Search number in grid"
                />
              </label>
            </div>

            <div className="playground-grid">
              {visibleNumbers.length === 0 ? (
                <div className="playground-empty">
                  No numbers match your current filter or search.
                </div>
              ) : (
                visibleNumbers.map((num) => {
                  const isLocked = lockedSet.has(num)
                  const isSaved = savedSet.has(num)
                  const isPending = pendingSet.has(num)
                  const cls = isLocked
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
                      className={`grid-tile ${cls}`}
                      onClick={() => handleTileTap(num)}
                      title={
                        isLocked
                          ? 'Locked after 18h'
                          : isSaved
                            ? 'Saved — tap to undo (within 18h)'
                            : isPending
                              ? 'Selected — tap to deselect'
                              : `Select ${symbol}${num}`
                      }
                    >
                      {num}
                      {isLocked && (
                        <span className="tile-icon" aria-hidden="true">
                          <IconLock size={11} />
                        </span>
                      )}
                      {isSaved && (
                        <span className="tile-icon" aria-hidden="true">
                          <IconCheckCircle size={11} />
                        </span>
                      )}
                    </button>
                  )
                })
              )}
            </div>

            <div className="grid-legend">
              <span className="legend-item">
                <span className="legend-swatch" /> Available
              </span>
              <span className="legend-item">
                <span className="legend-swatch pending" /> Staged
              </span>
              <span className="legend-item">
                <span className="legend-swatch saved" /> Saved (18h undo)
              </span>
              <span className="legend-item">
                <span className="legend-swatch locked" /> Locked (&gt;18h)
              </span>
            </div>

            <div className="playground-action-bar">
              <div className="action-bar-meta">
                {pendingSet.size > 0 ? (
                  <>
                    {pendingSet.size} staged •{' '}
                    <strong>{formatCurrency(pendingTotal, currencyCode)}</strong>
                  </>
                ) : (
                  <>Tap any white tile to stage your next save</>
                )}
              </div>
              <div style={{ display: 'flex', gap: '8px' }}>
                <button
                  type="button"
                  className="btn btn-ghost-light btn-sm"
                  onClick={handleResetDemo}
                  style={{ minHeight: '36px', padding: '0 12px', fontSize: '13px' }}
                >
                  <IconUndo size={13} />
                  Reset
                </button>
                <button
                  type="button"
                  className="btn btn-lime btn-sm"
                  onClick={handleSaveSelected}
                  disabled={pendingSet.size === 0}
                  style={{
                    minHeight: '36px',
                    padding: '0 14px',
                    fontSize: '13px',
                    opacity: pendingSet.size === 0 ? 0.5 : 1,
                    cursor: pendingSet.size === 0 ? 'not-allowed' : 'pointer',
                  }}
                >
                  Save Selected
                </button>
              </div>
            </div>

            <div className="playground-feedback" role="status" aria-live="polite">
              <IconClock size={15} />
              <span>{feedback}</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  )
}
