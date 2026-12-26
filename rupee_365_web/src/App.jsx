import { useEffect, useState } from 'react'
import AnimatedNumber from './components/AnimatedNumber'
import CalculatorAndGrid from './components/CalculatorAndGrid'
import ComparisonSection from './components/ComparisonSection'
import DownloadAndFaq from './components/DownloadAndFaq'
import FeaturesBento from './components/FeaturesBento'
import Footer from './components/Footer'
import HowItWorks from './components/HowItWorks'
import { IconArrowRight, IconCheck, IconDownload, IconShield, IconSparkles } from './components/Icons'
import Navbar from './components/Navbar'
import PhoneShowcase from './components/PhoneShowcase'
import PrivacySection from './components/PrivacySection'
import { useScrollReveal } from './hooks/useScrollReveal'

function getInitialTheme() {
  if (typeof window === 'undefined') return 'light'
  const stored = window.localStorage.getItem('rupee365_theme')
  if (stored === 'light' || stored === 'dark') return stored
  return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
}

export default function App() {
  const [theme, setTheme] = useState(getInitialTheme)
  const [currencyCode, setCurrencyCode] = useState('INR')

  useScrollReveal()

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', theme)
    window.localStorage.setItem('rupee365_theme', theme)
  }, [theme])

  const handleToggleTheme = () => {
    setTheme((prev) => (prev === 'dark' ? 'light' : 'dark'))
  }

  return (
    <div id="top" className="app-root">
      <Navbar theme={theme} onToggleTheme={handleToggleTheme} />

      <main>
        {/* Hero */}
        <section className="hero">
          <div className="hero-bg-grid" aria-hidden="true" />
          <div className="hero-orb hero-orb-1" aria-hidden="true" />
          <div className="hero-orb hero-orb-2" aria-hidden="true" />

          <div className="container hero-grid">
            <div className="hero-copy">
              <div className="hero-pill hero-enter" style={{ '--d': '0ms' }}>
                <span className="hero-pill-badge">v1.0</span>
                <span>100% Offline • Zero Bank Links • Private</span>
              </div>

              <h1 className="hero-title hero-enter" style={{ '--d': '90ms' }}>
                Save a little.
                <br />
                <span className="hero-title-accent">Achieve a lot.</span>
              </h1>

              <p className="hero-subtitle hero-enter" style={{ '--d': '170ms' }}>
                Rupee365 turns any savings goal into a flexible number grid — from 30 days to a
                full 365-day challenge. Pick any amount in any order, skip days with zero penalty,
                and watch your streak grow privately on your device.
              </p>

              <div className="hero-ctas hero-enter" style={{ '--d': '250ms' }}>
                <a
                  href="/downloads/Rupee365.apk"
                  download="Rupee365.apk"
                  className="btn btn-primary btn-shine"
                >
                  <IconDownload size={17} />
                  Download APK (61.5 MB)
                </a>
                <a href="#calculator" className="btn btn-outline">
                  Try Interactive Grid
                  <IconArrowRight size={17} />
                </a>
              </div>

              <div className="hero-trust hero-enter" style={{ '--d': '330ms' }}>
                <span className="hero-trust-item">
                  <span className="hero-trust-icon">
                    <IconCheck size={16} />
                  </span>
                  No login required
                </span>
                <span className="hero-trust-item">
                  <span className="hero-trust-icon">
                    <IconShield size={16} />
                  </span>
                  Local SQLite storage
                </span>
                <span className="hero-trust-item">
                  <span className="hero-trust-icon">
                    <IconSparkles size={16} />
                  </span>
                  Android APK • Free
                </span>
              </div>

              <div className="hero-stat-strip hero-enter" style={{ '--d': '410ms' }}>
                <div>
                  <div className="hero-stat-value">
                    <AnimatedNumber value={66795} currencyCode={currencyCode} duration={650} />
                  </div>
                  <div className="hero-stat-label">365-day target</div>
                </div>
                <div>
                  <div className="hero-stat-value">1 – 3,650</div>
                  <div className="hero-stat-label">Custom lengths</div>
                </div>
                <div>
                  <div className="hero-stat-value">18 Hours</div>
                  <div className="hero-stat-label">Safe undo window</div>
                </div>
              </div>
            </div>

            <div className="hero-enter hero-enter-phone" style={{ '--d': '180ms' }}>
              <PhoneShowcase currencyCode={currencyCode} />
            </div>
          </div>
        </section>

        <HowItWorks currencyCode={currencyCode} />
        <CalculatorAndGrid
          currencyCode={currencyCode}
          onCurrencyChange={setCurrencyCode}
        />
        <FeaturesBento currencyCode={currencyCode} />
        <ComparisonSection />
        <PrivacySection />
        <DownloadAndFaq />
      </main>

      <Footer />
    </div>
  )
}
