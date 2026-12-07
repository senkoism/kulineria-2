# Kulineria: Agent Project Guide

> **Read this file fully before writing any code.**
> This file is the source of truth for scope. If a request, idea, or "improvement" is not covered here, **do not build it. Ask first.**

---

## 1. What this project is

**Kulineria** is a Flutter mobile app that works as an **offline-first digital catalog of Indonesian (Nusantara) regional food**. A user can browse dishes, search, filter, save favorites, and write personal notes. Everything is stored **locally on the device**.

- Course project: *Pengembangan Aplikasi Bergerak I*, Universitas Multi Data Palembang (Sistem Informasi, SI5A)
- Timeline: 1 month, 4 weekly sprints (Nov to Dec 2026)
- Scale: small student project. **Prefer simple, readable code over clever or scalable architecture.**

---

## 2. Tech stack (fixed)

| Item | Decision |
|---|---|
| Framework | **Flutter** (stable channel) |
| Language | **Dart** |
| Platform | **Mobile only** (Android first) |
| Data source | **Local only**: bundled JSON in `assets/data/` plus on-device storage |
| Local persistence | One storage approach for the whole app. Default: `shared_preferences` (JSON-encoded) for favorites, notes, and profile. Use `sqflite` or `hive` only if the team agrees. **Never mix several.** |
| State management | One simple solution. Default: `provider`. Do not introduce a second one. |
| UI | Material 3 and custom widgets that follow the mockups |

**Backend: none.** No REST API, no Firebase, no cloud database, no remote server.

### Dependency rule
- Allowed by default: `provider`, `shared_preferences`, `google_fonts`, `cached_network_image` (only if images are loaded from URLs), `url_launcher`, `share_plus`, `intl`.
- **Do not add any other package without asking.** If you think you need one, state which one and why, then wait for approval.

---

## 3. Scope

### ✅ IN SCOPE (build these)

| # | Feature | Acceptance criteria |
|---|---|---|
| F1 | **Culinary list (Home)** | Shows dishes with **photo, name, region of origin**. Has a "Kuliner Pilihan" hero card and a "Jelajahi Nusantara" grid. |
| F2 | **Culinary detail** | Shows name, photo, region of origin, description, main ingredients, characteristics (tags), category, rating and review count (static values from data). |
| F3 | **Search** | Keyword search by **dish name OR region of origin**. Case-insensitive. Shows result count and an empty-result state. |
| F4 | **Filter** | Filter by **category** (Semua, Makanan Berat, Camilan, Minuman, Dessert) and **region/island** (Semua, Sumatera, Jawa, Sulawesi, ...). Both filters can combine with each other and with search. Has a reset ("Atur ulang"). |
| F5 | **Favorites** | Toggle favorite from list and detail. A Favorites screen lists them, with sorting by newest and category tabs with counts. An empty state is required. **Persisted locally**. |
| F6 | **Notes** | Full CRUD (create, read, update, delete) of personal notes attached to a dish. A Notes screen lists all notes (text, dish, date, edit, delete). Quick-add note input on the Detail screen. **Persisted locally**. |
| F7 | **Account / Profile** | Register, login, logout, view and edit profile (name, email, domicile), delete account. **Local only** (see §8, Open decisions). |

### ⛔ OUT OF SCOPE (do NOT build, suggest, or scaffold)

- Any **backend**, REST API, Firebase, Supabase, or cloud sync
- **In-app maps, GPS/location, geolocation, nearest-restaurant, route finding** (no Google Maps SDK, no A\*, no Euclidean distance logic)
- **Recommendation or decision-support algorithms** (no K-NN, no SAW, no "smart picks")
- Restaurant listings, prices, menus, ordering, payments, or e-commerce
- Users **posting public reviews/ratings**, comments, social features, or follower systems
- Halal certification data
- Admin panel, CMS, or any "add new dish" UI for end users
- Web, desktop, or iOS-specific work
- Push notifications, analytics, ads, in-app purchases
- Multi-language switching (UI is **Indonesian only**)
- Any feature **not listed in the IN SCOPE table**

> The proposal's literature review mentions LBS, GIS, A\*, K-NN, and SAW **only as background research**. They are **not features of this app**.

### 🟡 Mockup-only extras (implement LAST, only after F1 to F7 are done and working)

| Item | Rule |
|---|---|
| "Buka Peta" link on Detail | **External only.** Open a maps URL for the dish's origin with `url_launcher`. No embedded map. |
| Share button on Detail | Share dish name and short text via `share_plus`. |
| Light/Dark toggle on Home | Theme switch only. Persist the choice locally. |
| "Popular searches" chips | Static list from data or constants. No tracking logic. |
| "Lupa kata sandi?" / "Ingat saya" | UI only unless the team decides otherwise (see §8). |

---

## 4. Screens (match the mockups)

Bottom navigation (4 tabs): **Beranda · Cari · Favorit · Catatan**. Profile is opened from the avatar icon on Home. All UI text is in **Indonesian**.

| # | Screen | Required elements |
|---|---|---|
| 1 | **Sign In** | Title "Selamat datang kembali!", email, password (show/hide), "Ingat saya", "Lupa kata sandi?", **Masuk** button, divider "atau masuk dengan", **Lanjutkan dengan Google** button, link "Belum punya akun? Daftar sekarang" |
| 2 | **Sign Up** | Title "Kenalan dulu, yuk!", full name, email, password (min. 8 characters), terms and privacy checkbox, **Daftar** button, **Lanjutkan dengan Google** button, link "Sudah punya akun? Masuk di sini" |
| 3 | **Home (Beranda)** | Greeting "Selamat siang, {name}" and "Mau makan apa hari ini?", theme toggle and profile avatar, search bar with filter icon, category chips, **Kuliner Pilihan** hero card with "Lihat Semua", **Jelajahi Nusantara** 2-column grid with count (e.g. "128 kuliner"), favorite heart on cards |
| 4 | **Search (Cari)** | Title "Cari Kuliner", search input (clearable), Kategori chips, Wilayah chips, result count ("3 hasil untuk 'sate'") with Relevansi sort, result rows (photo, name, region, tag, heart), **Pencarian Populer** chips |
| 5 | **Detail** | Hero photo with back, share, favorite buttons. Category tag, rating and review count, name, region, flavor tags (e.g. Gurih, Pedas, Kaya Rempah), **Deskripsi**, **Bahan Utama** (check-list), Kategori info cards, **Asal Daerah** with "Buka Peta", quick note input with send button |
| 6 | **Favorites (Favorit)** | Title "Favorit", count ("3 kuliner tersimpan"), sort "Terbaru", category tabs with counts, rows (photo, name, region, tag, remove heart), info banner "Favorit tersimpan lokal di perangkat jadi, tetap bisa diakses tanpa internet." |
| 7 | **Favorites: empty** | Heart icon, "Belum ada favorit", helper text, **Jelajahi Kuliner** button (goes to Search or Home) |
| 8 | **Notes (Catatan)** | Title "Catatan", count ("3 catatan pribadi · tersimpan lokal"), note cards (text, dish thumbnail and name, date, edit icon, delete icon, tap opens dish), bottom input "Tulis catatan baru…" with send button |
| 9 | **Filter** | Bottom sheet "Filter Kuliner": KATEGORI chips, WILAYAH chips, match hint ("1 kuliner cocok dengan filter ini"), **Atur ulang**, apply button |
| 10 | **Profile** | "Profil saya", greeting, full name, email, domicile fields, **Simpan perubahan**, **Keluar dari akun**, danger zone **Hapus akun** ("Akun, favorit, dan catatanmu akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.") with confirmation dialog |

### Design tokens (derive from the mockups)
- Primary: **orange / deep orange-red** (buttons, active chips, active nav item, links)
- Surfaces: white and very light grey cards, **rounded corners (~12 to 20 dp)**, pill-shaped chips and buttons
- Active bottom-nav item: pill highlight with a light orange background
- Keep a single `AppTheme` and a single color file. **No hard-coded colors inside screens.**

---

## 5. Data model

### `Culinary` (read-only, seeded from `assets/data/culinaries.json`)
```json
{
  "id": "rendang",
  "name": "Rendang",
  "image": "assets/images/rendang.jpg",
  "region": "Padang",
  "province": "Sumatera Barat",
  "island": "Sumatera",
  "category": "Makanan Berat",
  "description": "…",
  "mainIngredients": ["Daging sapi pilihan", "Santan kental kelapa tua"],
  "characteristics": ["Gurih", "Pedas", "Kaya Rempah"],
  "rating": 4.9,
  "reviewCount": 2310,
  "isFeatured": true
}
```

### Local entities (persisted on device)
| Entity | Fields |
|---|---|
| `Favorite` | `culinaryId`, `createdAt` |
| `Note` | `id`, `culinaryId`, `text`, `createdAt`, `updatedAt` |
| `UserProfile` | `fullName`, `email`, `domicile` (+ whatever local auth requires) |

**Rules**
- The catalog is **read-only at runtime**. The app never creates, edits, or deletes dishes.
- `rating` and `reviewCount` are **static display values**. The user cannot change them.
- Deleting the account deletes the profile, favorites, and notes.
- Favorites and notes **must survive app restart and device reboot**.
- Seed data should cover **at least 15 to 20 dishes** across multiple islands and all four categories. Use real, accurate dish information. **Do not invent unreal dishes.**

---

## 6. Architecture & conventions

### Folder structure
```text
lib/
├── main.dart
├── app.dart                 # MaterialApp, theme, routes
├── core/
│   ├── theme/               # colors, text styles, AppTheme
│   └── constants/           # strings, asset paths
├── models/                  # culinary.dart, note.dart, user_profile.dart
├── data/
│   ├── culinary_repository.dart   # loads JSON seed
│   └── local_storage_service.dart # the ONLY file touching the storage package
├── providers/               # culinary, favorites, notes, auth, theme
├── screens/
│   ├── auth/                # sign_in_screen.dart, sign_up_screen.dart
│   ├── home/
│   ├── search/              # search_screen.dart, filter_sheet.dart
│   ├── detail/
│   ├── favorites/
│   ├── notes/
│   └── profile/
└── widgets/                 # culinary_card, category_chip, empty_state, app_bottom_nav…
assets/
├── images/
└── data/culinaries.json
```

### Coding rules
- **Dart style:** follow `flutter_lints`. Run `dart format .` before finishing.
- **Language:** code, identifiers, and comments in **English**. User-facing strings in **Indonesian** (keep them in `core/constants/strings.dart`).
- **Separation:** screens do not read storage directly. Screens → providers → repositories/services.
- **Reuse widgets:** build `CulinaryCard`, `CategoryChip`, `EmptyState`, etc. once and reuse. Don't copy-paste UI.
- **Responsive:** no fixed pixel layouts for whole screens. Use `Expanded`, `Flexible`, `LayoutBuilder`, `MediaQuery` where needed. Must work on small and large phones.
- **Null/empty/error states:** every list needs an empty state, and image loading needs a placeholder or error fallback.
- **No dead code, no TODO spam, no unused packages.**
- **Small, focused files.** If a file passes about 300 lines, split it.

---

## 7. Commands

```bash
flutter doctor                 # verify environment
flutter pub get                # install dependencies
flutter run                    # run on connected device / emulator
flutter analyze                # must pass with no errors
dart format .                  # format
flutter test                   # run tests
flutter build apk --release    # release APK → build/app/outputs/flutter-apk/
flutter clean && flutter pub get   # fix stale build / dependency issues
```

---

## 8. Open decisions (defaults the agent must follow until told otherwise)

| Topic | Default |
|---|---|
| **Authentication** | **Local-only.** Store the registered account on-device. There is no server. Validate email format and password length of at least 8. Keep a "logged in" flag locally. Do **not** add Firebase or any auth backend. |
| **Google sign-in button** | Render the button per the mockup, but it is a **non-functional placeholder** (show a "Segera hadir" snackbar). Do not integrate `google_sign_in` unless explicitly approved. |
| **"Lupa kata sandi?"** | Placeholder only (snackbar). No email flow. |
| **Dish images** | Bundled in `assets/images/`. No remote image hosting. |
| **Catalog size** | Seed JSON of 15 to 20 dishes minimum. The "128 kuliner" in mockups is placeholder text, so use the real count. |

If a decision here changes, the team updates this table. **Do not silently deviate.**

---

## 9. Build order (follow the sprints)

1. **Sprint 1: Foundation.** Project setup, theme, folder structure, models, seed JSON and assets, routing and bottom navigation shell.
2. **Sprint 2: Catalog.** Home (F1), Detail (F2), Search (F3), Filter (F4).
3. **Sprint 3: Personal data.** Favorites (F5), Notes (F6), Auth and Profile (F7).
4. **Sprint 4: Polish & test.** Empty and error states, responsiveness, bug fixes, mockup-only extras, manual functional testing, release build.

Do not start a later sprint's work before the earlier one runs without errors.

---

## 10. Definition of done (per feature)

- [ ] Matches the corresponding mockup (layout, labels, states)
- [ ] Works fully **offline**
- [ ] Persisted data survives app restart (favorites, notes, profile, theme)
- [ ] Empty, loading, and error states handled
- [ ] No overflow errors on small screens
- [ ] `flutter analyze` is clean and the code is formatted
- [ ] No out-of-scope code or packages introduced

### Manual test checklist (Sprint 4)
- [ ] Register → logout → login works
- [ ] Search by dish name and by region, plus a no-result case
- [ ] Filter by category, by region, and combined with search; reset works
- [ ] Add and remove a favorite from list and detail, with the Favorites screen in sync
- [ ] Favorites empty state appears when there are none
- [ ] Create, edit, and delete a note; the Notes screen is in sync
- [ ] Kill and relaunch the app: favorites, notes, and login persist
- [ ] Delete account clears favorites and notes
- [ ] Airplane mode: everything still works

---

## 11. Agent behavior rules

1. **Stay in scope.** Build only what §3 lists. When unsure whether something is in scope, assume it is **not** and ask.
2. **No surprise dependencies, no surprise architecture changes.**
3. **Match the mockups.** Do not redesign screens, rename tabs, or change flows.
4. **Keep it simple.** This is a one-month student project, so avoid over-engineering (no clean-architecture layers, no code generation, no DI frameworks).
5. **Be honest about gaps.** If something can't be done within scope, say so instead of faking it.
6. **Change only what was asked.** When fixing a bug or building one feature, don't refactor unrelated files.
7. **Report at the end of each task:** what changed, which files, how to run or verify it, and anything that needs a decision.
8. **Never delete or overwrite** `assets/data/culinaries.json` or user-facing strings in bulk without confirmation.
