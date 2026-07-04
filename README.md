# Nepali Cinema Platform — Frontend Architecture

A universal React Native / Expo application blending Netflix-style visual design with Letterboxd-style film tracking, purpose-built for regional Nepali cinema.

---

## File Map

```
app/
├── _layout.tsx          Expo Router root layout — QueryClient, adaptive nav
├── index.tsx            → HomeScreen.tsx  (rename/re-export)
└── movie/
    └── [id].tsx         → MovieDetailScreen.tsx  (rename/re-export)

lib/
├── types.ts             All TypeScript domain interfaces
├── api.ts               Pure fetch functions — all BACKEND_LINK slots here
└── useMovieData.ts      TanStack Query hooks (no fetch logic)
```

---

## Tech Stack

| Concern              | Library                       |
|----------------------|-------------------------------|
| Framework            | Expo SDK 51+ / Expo Router v3 |
| UI                   | React Native + React Native Web |
| Styling              | NativeWind v4 (Tailwind CSS)  |
| Data Fetching        | TanStack Query v5             |
| TypeScript           | Strict mode, no `any`         |

---

## Setup

### 1. Install dependencies

```bash
npx create-expo-app@latest nepali-cinema --template blank-typescript
cd nepali-cinema

# Core routing
npx expo install expo-router

# Styling
npm install nativewind@^4.0.0
npm install --save-dev tailwindcss@^3.4.0

# Data fetching
npm install @tanstack/react-query

# Navigation (peer dep)
npm install react-native-safe-area-context react-native-screens
```

### 2. Configure NativeWind v4

```js
// tailwind.config.js
module.exports = {
  content: ['./app/**/*.{tsx,ts}', './components/**/*.{tsx,ts}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: {
        'netflix-red': '#E50914',
        'netflix-bg': '#141414',
      },
    },
  },
};
```

```js
// babel.config.js
module.exports = function (api) {
  api.cache(true);
  return {
    presets: [
      ['babel-preset-expo', { jsxImportSource: 'nativewind' }],
      'nativewind/babel',
    ],
  };
};
```

### 3. Configure Expo Router

```json
// app.json
{
  "expo": {
    "scheme": "nepalicinema",
    "web": { "bundler": "metro" },
    "plugins": ["expo-router"]
  }
}
```

### 4. Wire up screens (Expo Router file-based routing)

```tsx
// app/index.tsx
export { default } from '../lib/HomeScreen';

// app/movie/[id].tsx
export { default } from '../../lib/MovieDetailScreen';
```

---

## Going Live — BACKEND_LINK Checklist

Search every file for `// BACKEND_LINK` to find every integration point.

| File | Line | What to replace |
|------|------|-----------------|
| `api.ts` | `API_BASE` constant | Your API base URL |
| `api.ts` | `USE_MOCK = true` | Set to `false` |
| `api.ts` | `fetchMovieFeed` | `GET /v1/feed/home` |
| `api.ts` | `fetchMovieDetail` | `GET /v1/movies/:id` |
| `api.ts` | `fetchMovieReviews` | `GET /v1/movies/:id/reviews` |
| `api.ts` | `postLogReview` | `POST /v1/diary/log` (auth required) |
| `api.ts` | `fetchActorProfile` | `GET /v1/actors/:id` |
| `api.ts` | auth token slot | Wire SecureStore / AsyncStorage |
| `MovieDetailScreen.tsx` | `VideoPlayerContainer` | Install expo-video or react-native-video |
| `HomeScreen.tsx` | hero gradient comment | Install expo-linear-gradient |

---

## Responsive Breakpoints

| Breakpoint | Width    | Layout behaviour |
|------------|----------|-----------------|
| Mobile     | < 768px  | Single column, bottom tab bar |
| Tablet     | ≥ 768px  | Side-by-side video + info, top nav |
| Desktop    | ≥ 1024px | Max-width 1400px container, larger cards |

---

## Query Key Structure

All query keys are typed and centralised in `useMovieData.ts → QUERY_KEYS`.

```
['feed', 'home']              useMovieFeed
['movie', movieId]            useMovieDetail
['reviews', movieId]          useMovieReviews (infinite)
['actor', actorId]            useActorProfile
['search', 'movies', q, []]   useMovieSearch
```

---

## Design Tokens

| Token         | Value     | Usage                     |
|---------------|-----------|---------------------------|
| `#141414`     | bg        | All screen backgrounds    |
| `#E50914`     | accent    | CTAs, active stars, badges|
| `#FFFFFF`     | text-high | Titles, primary text      |
| `#A1A1AA`     | text-mid  | Metadata, subtitles       |
| `#52525B`     | text-low  | Placeholders, timestamps  |
| `#27272A`     | surface   | Cards, modals             |

Devanagari script (`नेपाली`) is used for all primary titles; Latin script is shown as a secondary subtitle in `text-zinc-400 tracking-widest uppercase`.
