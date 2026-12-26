import { IconCheckCircle, IconXCircle } from './Icons'
import Tilt3D from './Tilt3D'

const TRADITIONAL_POINTS = [
  'Forces Day 1, Day 2, Day 3 in strict sequential order',
  'One missed day can make the entire challenge feel failed',
  'Can’t knock out big amounts on payday or tiny ones when broke',
  'Many tracker apps require account sign-up, ads, or bank links',
  'Easy to accidentally erase old savings history with one mis-tap',
]

const RUPEE365_POINTS = [
  'Pick any available number in any order that fits your day',
  'Skip days freely — your challenge starts on your first saved entry',
  'Log multiple numbers on good days to build momentum faster',
  '100% offline local SQLite storage with zero login or tracking',
  '18-hour undo window for mistakes, then safely locked forever',
]

export default function ComparisonSection() {
  return (
    <section className="section">
      <div className="container">
        <div className="section-head center" data-reveal="up">
          <div className="eyebrow">
            <span className="eyebrow-dot" />
            Why It Sticks
          </div>
          <h2 className="section-title">Designed to be finished, not abandoned</h2>
          <p className="section-desc">
            Most saving challenges fail because real budgets aren’t linear. Here’s how Rupee365
            keeps you moving forward.
          </p>
        </div>

        <div className="compare-grid">
          <div data-reveal="tilt" style={{ '--reveal-d': '0ms' }}>
            <Tilt3D maxTilt={5} className="tilt-fill">
              <div className="compare-card bad">
                <span className="compare-tag">Traditional Challenges</span>
                <h3>Rigid &amp; All-or-Nothing</h3>
                <ul className="compare-list">
                  {TRADITIONAL_POINTS.map((item) => (
                    <li key={item}>
                      <span className="compare-icon-bad">
                        <IconXCircle size={17} />
                      </span>
                      <span>{item}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </Tilt3D>
          </div>

          <div data-reveal="tilt" style={{ '--reveal-d': '100ms' }}>
            <Tilt3D maxTilt={5} className="tilt-fill">
              <div className="compare-card good">
                <span className="compare-tag">Rupee365 Approach</span>
                <h3>Flexible &amp; Habit-First</h3>
                <ul className="compare-list">
                  {RUPEE365_POINTS.map((item) => (
                    <li key={item}>
                      <span className="compare-icon-good">
                        <IconCheckCircle size={17} />
                      </span>
                      <span>{item}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </Tilt3D>
          </div>
        </div>
      </div>
    </section>
  )
}
