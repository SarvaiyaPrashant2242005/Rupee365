# Rupee365 Web

Responsive promotional landing page for the **Rupee365** mobile application (`Save a little. Achieve a lot.`).

Built with **React 19** and **Vite 8** using the official Rupee365 brand palette, typography, and logo from `../rupee365`.

## Features

- **Interactive Hero Phone Mockup**: Mirrors the real Flutter `SavingsSummaryCard`, quick number grid, and date-grouped Recent Activity feed. Tap tiles to stage, save, undo (within 18h), or inspect locked entries.
- **Target Calculator**: Preset lengths (`30`, `50`, `100`, `180`, `365`) plus custom input (`1–3,650`) and slider using `N × (N + 1) / 2`, with multi-currency switching (`INR ₹`, `USD $`, `EUR €`, `GBP £`).
- **Interactive Grid Playground**: Switch between 30-day and 50-day grids with `All / Available / Selected` filters, numeric search, multi-select staging, 18-hour undo simulation, and locked tile feedback.
- **Light & Dark Theme Toggle**: Persisted in `localStorage` and aligned with the mobile app's light and dark Material 3 themes.
- **Product Sections**: 3-step How It Works, Features Bento Grid, Traditional vs. Rupee365 Comparison, Privacy & Non-Custodial Disclaimer band, Platform Download modal, and FAQ accordion.

## Commands

```bash
npm install
npm run dev      # Start local dev server
npm run lint     # Run oxlint
npm run build    # Production build into dist/
npm run preview  # Preview production build
```

> **Direct Android Download:** `public/downloads/Rupee365.apk` (61.5 MB) is served at `/downloads/Rupee365.apk` and copied into `dist/downloads/Rupee365.apk` during `npm run build`. All navbar, hero, and download banner buttons link directly to it. Currently Android-only (`v1.0.0`).
