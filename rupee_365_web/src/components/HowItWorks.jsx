import { formatCurrency } from '../utils/currency'
import { IconCalendar, IconGrid, IconShield } from './Icons'
import Tilt3D from './Tilt3D'

export default function HowItWorks({ currencyCode = 'INR' }) {
  const steps = [
    {
      num: '01',
      icon: <IconGrid size={22} />,
      title: 'Pick any number, anytime',
      description:
        'Create a challenge of any length — 30, 50, 100, 180, 365, or your own custom target up to 3,650. Choose amounts in any order that suits your wallet today.',
      highlightLabel: '365-Day Challenge Formula',
      highlightValue: `${formatCurrency(66795, currencyCode)} Total`,
      highlightCaption: `1 + 2 + 3 + … + 365 = ${formatCurrency(66795, currencyCode)}`,
    },
    {
      num: '02',
      icon: <IconCalendar size={22} />,
      title: 'No pressure, no missed penalties',
      description:
        'Save multiple numbers on a good payday or skip days freely with zero guilt. Your challenge officially starts on your very first saved entry — not when created.',
      highlightLabel: 'Flexible Selection',
      highlightValue: `360 + 5 + 100 + 1 = ${formatCurrency(466, currencyCode)}`,
      highlightCaption: 'Saved at your own pace, never forced sequentially.',
    },
    {
      num: '03',
      icon: <IconShield size={22} />,
      title: '100% private & offline',
      description:
        'Everything stays inside a local SQLite database on your phone. No logins, no bank credentials, no cloud sync, and no tracking — ever.',
      highlightLabel: 'Your Data Stays Yours',
      highlightValue: 'Local SQLite Storage',
      highlightCaption: 'Works smoothly even in airplane mode.',
    },
  ]

  return (
    <section id="how-it-works" className="section section-subtle">
      <div className="container">
        <div className="section-head center" data-reveal="up">
          <div className="eyebrow">
            <span className="eyebrow-dot" />
            How Rupee365 Works
          </div>
          <h2 className="section-title">A saving habit built for real life</h2>
          <p className="section-desc">
            Traditional daily challenges break the moment you miss a day. Rupee365 adapts to your
            cash flow so every small win counts.
          </p>
        </div>

        <div className="steps-grid">
          {steps.map((step, i) => (
            <div key={step.num} data-reveal="tilt" style={{ '--reveal-d': `${i * 90}ms` }}>
              <Tilt3D maxTilt={6} className="tilt-fill">
                <article className="step-card">
                  <div className="step-header">
                    <div className="step-icon">{step.icon}</div>
                    <span className="step-num">STEP {step.num}</span>
                  </div>
                  <h3>{step.title}</h3>
                  <p>{step.description}</p>
                  <div className="step-highlight">
                    <div className="step-highlight-label">{step.highlightLabel}</div>
                    <div className="step-highlight-val">{step.highlightValue}</div>
                    <div className="step-highlight-cap">{step.highlightCaption}</div>
                  </div>
                </article>
              </Tilt3D>
            </div>
          ))}
        </div>
      </div>
    </section>
  )
}
