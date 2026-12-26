import { useState } from 'react'
import { IconCheckCircle, IconChevronDown, IconDownload } from './Icons'

const APK_DOWNLOAD_URL = '/downloads/Rupee365.apk'
const APK_FILENAME = 'Rupee365.apk'
const APK_SIZE_LABEL = '61.5 MB'

const FAQ_ITEMS = [
  {
    q: 'Does Rupee365 connect to my bank account or move real money?',
    a: 'No. Rupee365 is strictly a personal savings tracker. You put real money aside wherever you prefer (your savings account, wallet, or cash jar) and simply tap the matching number in Rupee365 to record your progress.',
  },
  {
    q: 'What happens if I miss a day or two?',
    a: 'Nothing breaks! There are no penalties, resets, or failed challenges. Your challenge doesn’t even officially start until your first saved entry, and you can pick up whenever you’re ready — even logging multiple numbers on the same day.',
  },
  {
    q: 'Can I undo a number if I tapped it by mistake?',
    a: 'Yes — every newly saved entry has an 18-hour undo window. Within 18 hours, simply tap the saved number or remove its chip in History. After 18 hours, it darkens with a lock icon and is protected against accidental deletion in both the UI and database.',
  },
  {
    q: 'How is the challenge target calculated?',
    a: 'For any challenge length N (from 1 to 3,650), numbers 1 through N are generated and the total is automatically computed using the triangular formula N × (N + 1) / 2. For example, a 365-day challenge totals ₹66,795, and a 100-day challenge totals ₹5,050.',
  },
  {
    q: 'Where is my savings data stored?',
    a: 'Everything is stored locally on your Android device in a SQLite database (via Drift) with zero cloud backend, zero login, and zero analytics.',
  },
  {
    q: 'Do daily reminders work without internet?',
    a: 'Yes! Reminders are scheduled locally on your Android device (default 8:00 PM) and automatically skip today once you log a saving. They consolidate into one gentle daily reminder even if you run multiple challenges.',
  },
]

export default function DownloadAndFaq() {
  const [openIndex, setOpenIndex] = useState(0)
  const [downloadStarted, setDownloadStarted] = useState(false)

  return (
    <section id="download" className="section">
      <div className="container">
        <div className="download-banner" data-reveal="tilt">
          <span className="banner-ring banner-ring-tr" aria-hidden="true" />
          <span className="banner-ring banner-ring-bl" aria-hidden="true" />
          <span className="banner-sheen" aria-hidden="true" />

          <div className="download-banner-inner">
            <h2>Make every rupee count.</h2>
            <p>
              Bring visual clarity and flexible, offline-first tracking to your daily savings
              routine. Download Rupee365 for Android today.
            </p>

            <a
              href={APK_DOWNLOAD_URL}
              download={APK_FILENAME}
              className="download-pill-btn btn-shine"
              onClick={() => setDownloadStarted(true)}
            >
              <IconDownload size={18} />
              <span>Download {APK_FILENAME}</span>
            </a>

            <div className="download-banner-meta">
              Android APK · v1.0.0 ({APK_SIZE_LABEL}) · Free &amp; Offline-first
            </div>

            {downloadStarted && (
              <div className="download-banner-feedback" role="status" aria-live="polite">
                <IconCheckCircle size={15} />
                <span>
                  Download started — open {APK_FILENAME} and allow &ldquo;Install unknown
                  apps&rdquo; if prompted by your browser.
                </span>
              </div>
            )}
          </div>
        </div>

        <div id="faq" className="faq-wrap">
          <h3>Frequently Asked Questions</h3>
          <div className="faq-list">
            {FAQ_ITEMS.map((item, idx) => {
              const isOpen = openIndex === idx
              return (
                <div key={item.q} className={`faq-item ${isOpen ? 'open' : ''}`}>
                  <button
                    type="button"
                    className="faq-trigger"
                    aria-expanded={isOpen}
                    onClick={() => setOpenIndex(isOpen ? -1 : idx)}
                  >
                    <span>{item.q}</span>
                    <span className="faq-chevron">
                      <IconChevronDown size={18} />
                    </span>
                  </button>
                  <div className="faq-answer-wrap">
                    <div className="faq-answer">{item.a}</div>
                  </div>
                </div>
              )
            })}
          </div>
        </div>
      </div>
    </section>
  )
}
