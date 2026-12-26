const CURRENT_YEAR = new Date().getFullYear()

export default function Footer() {
  return (
    <footer className="footer">
      <div className="container">
        <div className="footer-top">
          <div className="footer-brand">
            <a href="#top" className="brand">
              <img
                src="/rupee365_logo.png"
                alt="Rupee365 logo"
                className="brand-logo"
                width="34"
                height="34"
              />
              <span>
                Rupee<span className="brand-sub">365</span>
              </span>
            </a>
            <p>
              Save a little. Achieve a lot. A flexible, 100% offline personal savings challenge
              tracker built with Flutter.
            </p>
          </div>

          <nav className="footer-links" aria-label="Footer">
            <a href="#how-it-works">How It Works</a>
            <a href="#calculator">Calculator</a>
            <a href="#features">Features</a>
            <a href="#privacy">Privacy</a>
            <a href="#faq">FAQ</a>
          </nav>
        </div>

        <div className="footer-bottom">
          <span>© {CURRENT_YEAR} Rupee365. Strictly a personal savings tracker (no banking or transfers).</span>
          <span>App v1.0.0 • Local-first & Private</span>
        </div>
      </div>
    </footer>
  )
}
