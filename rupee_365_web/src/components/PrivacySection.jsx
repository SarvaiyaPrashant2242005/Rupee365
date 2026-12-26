import { IconDatabase, IconShield, IconSmartphone, IconWifiOff } from './Icons'
import Tilt3D from './Tilt3D'

const PILLARS = [
  {
    icon: <IconWifiOff size={20} />,
    title: 'Completely Offline',
    text: 'No internet connection required. Open Rupee365 anywhere — on a train, in flight, or without mobile data.',
  },
  {
    icon: <IconDatabase size={20} />,
    title: 'Local SQLite Only',
    text: 'Every challenge, entry, and setting lives strictly inside your device’s local SQLite database and preferences.',
  },
  {
    icon: <IconShield size={20} />,
    title: 'Zero Tracking or Ads',
    text: 'Zero login, zero Firebase, zero analytics SDKs. We never collect, transmit, or sell your personal data.',
  },
  {
    icon: <IconSmartphone size={20} />,
    title: 'Built for Android',
    text: 'Lightweight Flutter app tuned for smooth performance, local reminders, and crisp Light & Dark modes on Android.',
  },
]

export default function PrivacySection() {
  return (
    <section id="privacy" className="section privacy-band">
      <div className="privacy-grid-bg" aria-hidden="true" />
      <div className="container" style={{ position: 'relative', zIndex: 1 }}>
        <div className="section-head" data-reveal="up">
          <div className="eyebrow">
            <span className="eyebrow-dot" />
            Privacy First
          </div>
          <h2 className="section-title">Your savings progress belongs only to you</h2>
          <p className="section-desc">
            We believe a personal saving tracker should never demand your phone number, bank login,
            or browsing history.
          </p>
        </div>

        <div className="privacy-grid">
          {PILLARS.map((pillar, i) => (
            <div key={pillar.title} data-reveal="tilt" style={{ '--reveal-d': `${i * 80}ms` }}>
              <Tilt3D maxTilt={7} className="tilt-fill">
                <div className="privacy-card">
                  <div className="privacy-card-icon">{pillar.icon}</div>
                  <h3>{pillar.title}</h3>
                  <p>{pillar.text}</p>
                </div>
              </Tilt3D>
            </div>
          ))}
        </div>

        <div className="disclaimer-box" role="note" data-reveal="up" style={{ '--reveal-d': '180ms' }}>
          <span className="disclaimer-icon">
            <IconShield size={20} />
          </span>
          <div>
            <strong>Important Disclaimer:</strong> Rupee365 is strictly a personal savings{' '}
            <strong>tracking</strong> application. It does not connect to bank accounts, transfer,
            hold, or invest actual money. Keep your actual savings in the bank, piggy bank, or
            deposit account you trust.
          </div>
        </div>
      </div>
    </section>
  )
}
