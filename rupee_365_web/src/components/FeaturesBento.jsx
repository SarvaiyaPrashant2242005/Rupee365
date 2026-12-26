import { formatCurrency, getCurrencyInfo } from '../utils/currency'
import {
  IconBell,
  IconCalendar,
  IconClock,
  IconFlame,
  IconGlobe,
  IconLayers,
  IconLock,
  IconUnlock,
} from './Icons'

export default function FeaturesBento({ currencyCode = 'INR' }) {
  const symbol = getCurrencyInfo(currencyCode).symbol

  return (
    <section id="features" className="section section-subtle">
      <div className="container">
        <div className="section-head">
          <div className="eyebrow">
            <span className="eyebrow-dot" />
            Built With Care
          </div>
          <h2 className="section-title">Everything you need to stay consistent</h2>
          <p className="section-desc">
            Thoughtful safeguards, calm reminders, and crisp progress tracking — without bloat,
            popups, or unnecessary sign-ups.
          </p>
        </div>

        <div className="bento-grid">
          {/* Featured 2-col card: 18-Hour Undo Window */}
          <article className="bento-card featured span-2">
            <div className="bento-icon">
              <IconClock size={22} />
            </div>
            <h3>18-Hour Undo Window & Permanent Lock</h3>
            <p>
              Tapped the wrong number? Undo any newly saved entry anytime within 18 hours with
              confirmation. Once 18 hours pass, entries darken with a lock icon and are protected
              at both the interface and local database layers — keeping your saving record honest.
            </p>
            <div className="undo-demo">
              <span className="demo-chip undoable">
                <IconUnlock size={14} />
                {symbol}250 • 14h 22m left to undo
              </span>
              <span className="demo-chip locked">
                <IconLock size={14} />
                {symbol}365 • Locked after 18h
              </span>
            </div>
          </article>

          {/* Smart Reminders */}
          <article className="bento-card">
            <div className="bento-icon">
              <IconBell size={22} />
            </div>
            <h3>Smart Local Reminders</h3>
            <p>
              One gentle daily reminder at your chosen time (default 8:00 PM) that automatically
              skips today once you log a saving.
            </p>
            <div className="notif-preview">
              <img src="/rupee365_logo.png" alt="" width="28" height="28" />
              <div>
                <div className="notif-preview-title">
                  <span>Rupee365 Reminder</span>
                  <span className="notif-preview-time">8:00 PM</span>
                </div>
                <div className="notif-preview-body">
                  Your savings challenge is waiting! Even a small amount counts today.
                </div>
              </div>
            </div>
          </article>

          {/* Streaks */}
          <article className="bento-card">
            <div className="bento-icon">
              <IconFlame size={22} />
            </div>
            <h3>Motivating Savings Streaks</h3>
            <p>
              Tracks both your current streak and all-time longest streak across consecutive days.
              Saving multiple numbers on one day still counts cleanly as one streak day.
            </p>
            <div className="streak-badges">
              <span className="streak-pill">
                <IconFlame size={14} />
                Current: 12 days
              </span>
              <span className="streak-pill">Best: 19 days</span>
            </div>
          </article>

          {/* Multi-challenge */}
          <article className="bento-card">
            <div className="bento-icon">
              <IconLayers size={22} />
            </div>
            <h3>Multiple Challenges</h3>
            <p>
              Run separate goals side by side — switch instantly between challenges, view day-by-day
              logs, and celebrate every finish line.
            </p>
            <div className="challenge-pills-stack">
              <div className="mini-challenge-row">
                <div>
                  <strong>Emergency Fund</strong>
                  <span>365-day • {formatCurrency(66795, currencyCode)}</span>
                </div>
                <div className="mini-challenge-pct">23%</div>
              </div>
              <div className="mini-challenge-row">
                <div>
                  <strong>Weekend Trip</strong>
                  <span>100-day • {formatCurrency(5050, currencyCode)}</span>
                </div>
                <div className="mini-challenge-pct">68%</div>
              </div>
            </div>
          </article>

          {/* Date-grouped History */}
          <article className="bento-card">
            <div className="bento-icon">
              <IconCalendar size={22} />
            </div>
            <h3>Date-Grouped History</h3>
            <p>
              Browse your entire savings log newest-first with calendar date badges, entry counts,
              daily totals, and filter by challenge.
            </p>
            <div className="currency-tags">
              <span className="currency-tag">Daily Totals</span>
              <span className="currency-tag">Entry Chips</span>
              <span className="currency-tag">Lock Indicators</span>
            </div>
          </article>

          {/* Multi-currency & Themes */}
          <article className="bento-card span-2">
            <div className="bento-icon">
              <IconGlobe size={22} />
            </div>
            <h3>Multi-Currency & Light / Dark Themes</h3>
            <p>
              Format every challenge in your preferred currency with proper locale grouping — no
              floating-point rounding glitches. Pairs seamlessly with System, Light, and Dark modes
              plus responsive layouts for phones, tablets, and desktop screens.
            </p>
            <div className="currency-tags">
              <span className="currency-tag">₹ INR — Indian Rupee</span>
              <span className="currency-tag">$ USD — US Dollar</span>
              <span className="currency-tag">€ EUR — Euro</span>
              <span className="currency-tag">£ GBP — British Pound</span>
            </div>
          </article>
        </div>
      </div>
    </section>
  )
}
