# Kulineria: Agent Project Guide

> **Read this file fully before writing any code.**
> This file is the source of truth for scope. If a request, idea, or "improvement" is not covered here, **do not build it. Ask first.**
>
> Sources merged into this guide: the project proposal (`Proposal_Kulineria_Kelompok_1`), the UI kit (`Kulneria_UI_Kit.html`), and the eight screen designs (`01_Beranda` to `08_Filter_Lanjutan`). Where those sources disagree, §9 ("Conflicts between sources") says which one this guide follows and why. Items marked **ASK OWNER** are not decided yet.

---

## 1. What this project is

**Kulineria** is a **Flutter app for exploring Indonesian regional food (wisata kuliner Nusantara)**. It is a digital catalog: the user browses dishes from all over Indonesia, searches by name or region of origin, filters by category and region, opens a detail page (photo, description, main ingredients, spice level, shelf life, origin, places to eat), saves favorites, and writes private notes on dishes. Favorites and notes are stored **on the device**. There is **no backend**.

Platforms (three targets, **one codebase**):

- **Android** (primary, the proposal's target).
- **iOS** (builds from the same code, not a test priority).
- **Web, including a desktop-browser layout** (added by the owner after the proposal; see §9).

The UI is **one app that adapts to the screen width** (phone, tablet, desktop). It is not three apps.

Scale: small student project (course: Pengembangan Aplikasi Bergerak I, class SI5A, Universitas Multi Data Palembang, 4 weekly sprints, Agile). **Prefer simple, readable code over clever or scalable architecture.** The one exception is performance and stability (§7): the owner wants **no lag and no bugs**, so those rules are mandatory, not optional.

---

## 2. Tech stack (fixed)

| Layer | Decision |
|---|---|
| Framework / language | **Flutter + Dart** (latest **stable** channel at project start; record the exact Flutter version in the README and do not upgrade mid-project). Dart **null safety, sound**. |
| Targets | Android, iOS, **Web** (CanvasKit, the default `flutter build web`; the old HTML renderer no longer exists, so never rely on it) |
| UI | **Material 3** widgets, fully re-themed with the design tokens in §5 (`useMaterial3: true`, own `ColorScheme` built from tokens; no stock Material colors) |
| State management | **flutter_riverpod** (plain `Notifier` / `NotifierProvider`, `Provider`, `StreamProvider`; **no code generation**, no `riverpod_generator`, no `build_runner`) |
| Routing | **go_router** (URLs on web, deep links, redirect guard, bottom-tab shell) |
| Local storage | **shared_preferences**, using the **`SharedPreferencesWithCache`** API (load once before `runApp`, then synchronous reads). Web stores in `localStorage`. |
| Catalog data | **Bundled JSON asset** (`assets/data/dishes.json`), parsed once at startup. **No network call exists in this app.** |
| Images | **Bundled WebP assets** (thumb + hero sizes). No remote images (works offline, and avoids Flutter-web CORS failures). |
| Fonts | **Bundled font files** (declared in `pubspec.yaml`). **No `google_fonts` package, no runtime font download.** |
| Icons | **Lucide** (one community package only, see dependency rule) |
| Time | **WIB (UTC+7) for everything the user sees** (§6). No timezone package needed. |
| Backend / database / auth server | **None.** Accounts are local to the device (F1). |
| Deployment | Android APK/AAB from `flutter build`, Web build from `flutter build web`. Where the web build is hosted is **ASK OWNER** (§9). |

**Do not swap or add major technology.** No Bloc, GetX, Provider (the package), MobX, Hive, Isar, sqflite, Drift, Firebase, Supabase, `dio`/`http`, `get_it`, freezed/json_serializable code generation, or any HTML-renderer workaround unless approved.

### Dependency rule

- **`dependencies` allowed by default:** `flutter` (SDK), `flutter_localizations` (SDK package; used **only** so Flutter's own strings such as the text-selection menu and back-button tooltip appear in Indonesian: `locale: Locale('id', 'ID')`, `supportedLocales: [Locale('id', 'ID')]`, the three standard Global delegates; there is **no** language switching), `flutter_riverpod`, `go_router`, `shared_preferences`, `url_launcher`, `crypto`, and **one** Lucide package: `lucide_icons_flutter` (import `package:lucide_icons_flutter/lucide_icons.dart`). Several unofficial Lucide packages exist on pub.dev (`lucide_icons_flutter`, `flutter_lucide`, `lucide_flutter`); **pick `lucide_icons_flutter`, never mix two**, and let `flutter analyze` prove every icon name exists. If a name is missing in the installed version, use the closest icon and report it.
- **`dev_dependencies` allowed by default:** `flutter_test`, `flutter_lints`.
- **Why `url_launcher`:** the approved screens contain "Buka peta" and tappable restaurant cards, which open an external maps link (§5, Detail). **Why `crypto`:** salted password hashing for the local account (F1). No other reason.
- **Share:** the detail screen has a share icon. It **copies text to the clipboard** with Flutter's built-in `Clipboard` (no `share_plus`). See F8 / §9.
- **Do not add any other package without asking.** If you think you need one, state which one and why, then wait for approval. That includes `cached_network_image`, `flutter_svg`, `intl`, `flutter_native_splash`, `flutter_launcher_icons`, `animations`, `shimmer`, and `device_preview`.
- **No `intl`:** Indonesian dates and numbers are formatted by two small helpers in `core/format/id_format.dart` (§6).
- Commit `pubspec.lock`. Use `^` ranges, and run `flutter pub outdated` only when asked.

---

## 3. Scope

### ✅ IN SCOPE (build these)

| # | Feature | Acceptance criteria |
|---|---|---|
| F1 | **Local account (Sign Up, Sign In, session)** | Sign Up (name, email, password min. 8, terms checkbox), Sign In (email, password, "Ingat saya"), logout. **Everything requires a signed-in user** (the proposal's use case diagram has every use case `include` Login). Accounts live **only on this device**; passwords are stored as a **salted SHA-256 hash**, never plain text. Email is unique per device (case-insensitive). "Ingat saya" on = session survives app restart; off = session lasts only until the app/tab closes. **No Google sign-in and no "Lupa kata sandi?"** in this version (§9: they need a server). |
| F2 | **Home (Beranda)** | Time-of-day greeting in **WIB** ("Selamat pagi / siang / sore / malam, {first name}"), title "Mau makan apa hari ini?", theme toggle, profile button, search pill, category chips, **Kuliner Pilihan** (featured dish card), **Jelajahi Nusantara** (grid of dishes with live count). Greeting rules in §6. |
| F3 | **Catalog + Detail** | Every dish shows: photo, name, region of origin, category, description, main ingredients, flavor tags, spice level (0 to 5), shelf life (ketahanan), rating and review count (display only), origin map card, 2 or more recommended eateries (display only), and the user's own notes for the dish. |
| F4 | **Search (Cari)** | Case-insensitive **partial** match on **dish name and region of origin** (city/area and province). Debounced 300 ms. Result count, sort, "Pencarian populer" chips, empty-result state. Multi-word queries match when **every word** matches somewhere in name + region. |
| F5 | **Filter** | **Category** (Semua, Makanan Berat, Camilan, Minuman, Dessert) and **Region** (Semua, Sumatera, Jawa, Bali, Sulawesi, Kalimantan, Papua), **one value per group**, combined with the search query using AND. Two entry points that edit the **same state**: the inline chips on Cari, and the **Filter Lanjutan** bottom sheet (dialog on desktop) with a live "N kuliner cocok" count and Reset / Terapkan Filter. |
| F6 | **Favorites (Favorit)** | Heart toggle on every dish card, row, and the detail screen. The Favorit tab lists saved dishes with sort (Terbaru, Terlama, Nama A-Z) and category chips with counts. Empty state. A footnote says favorites are stored locally and work offline. **Works fully offline.** Per account. |
| F7 | **Notes (Catatan)** | Create, read, edit, delete private notes **linked to one dish**. The Catatan tab lists all notes (newest first); the detail screen lists the notes for that dish and has an input to add one. Dates are shown in WIB. Per account. **Works fully offline.** |
| F8 | **Detail actions** | Back, **share** (copies "{dish name}, {region}. Dari Kulineria" plus short text to the clipboard and shows a Toast), favorite toggle, "Buka peta" (opens an external maps link), restaurant card tap (opens an external maps search). |
| F9 | **Profile (Profil saya)** | Greeting "Halo, {first name}!", edit **name, email, domisili**, "Simpan perubahan", "Keluar dari akun" (logout), "Hapus akun" (deletes the account **and** its favorites and notes, behind a confirmation). Opened from the Beranda header button (phone) or the sidebar (desktop). |
| F10 | **Theme** | Light and dark themes, both designed (see the dark screenshot). A toggle button on Beranda (moon in light, sun in dark). Default follows the system; the user's choice is saved. |
| F11 | **Responsive web/desktop layout** | One codebase. Phone (< 600 dp): floating bottom nav, as designed. Tablet and desktop (≥ 600 dp): left sidebar, centered content column, multi-column grids, dialog instead of bottom sheet. Keyboard, mouse hover, mouse-drag scrolling, and browser back/forward all work. Rules in §5. |
| F12 | **Performance and stability** | The budgets and rules in §7 are **acceptance criteria**, not suggestions. |

### Fixed value lists

- **Categories (4):** `Makanan Berat`, `Camilan`, `Minuman`, `Dessert`.
- **Regions (6):** `Sumatera`, `Jawa`, `Bali`, `Sulawesi`, `Kalimantan`, `Papua`. Every dish belongs to **exactly one** region. **Do not add Nusa Tenggara, Maluku, or any other region and do not put dishes from them in the data** until the owner decides (§9).
- **Flavor tags** (free list shown on detail, e.g. `Gurih`, `Pedas`, `Manis`, `Asam`, `Segar`, `Kaya Rempah`): display only, **not filterable** in this version.

### ⛔ OUT OF SCOPE (do NOT build, suggest, or scaffold)

- **Any backend, API call, cloud sync, or cross-device login.** Local account only.
- **Google sign-in, Apple sign-in, any social login**, "Lupa kata sandi?" and email verification or OTP (they need a server; the screens show them, but they are deferred, see §9).
- **User reviews, ratings the user can submit, comments, likes, follow system, sharing to social SDKs.** Ratings and review counts are static catalog data.
- **Adding or editing dishes** inside the app (the catalog is read-only, bundled).
- **Real map SDKs** (Google Maps, Mapbox, `flutter_map`), GPS, location permission, "near me", routing, distance (the proposal's literature review mentions LBS, A*, SAW, K-NN; **none of it is a feature of this project**).
- **Recommendation engines, AI, scoring algorithms.**
- Push notifications, background jobs, widgets, deep-link marketing campaigns.
- Multi-language switching (Indonesian only).
- Admin panel, CMS, payments, ads, analytics, crash-reporting SDKs.
- Importing or exporting favorites and notes.
- Any feature **not listed in the IN SCOPE table**.

### 🟡 Optional extras (implement LAST, only after F1 to F12 are done and working)

| Item | Rule |
|---|---|
| Undo after removing a favorite | A Toast with "Urungkan" for 4 seconds when a favorite is removed from the Favorit list. Small, local, no new package. |
| Web `--wasm` build | Only after the normal build passes every checklist item. Same code, flag only. Do not add wasm-only code. |
| Haptics on favorite toggle | `HapticFeedback.selectionClick()` on mobile only. |

---

## 4. Access and data ownership

There are no roles. There are two states.

| State | How | Can do |
|---|---|---|
| **Signed out** | No session | Only `/login` and `/register`. Every other URL redirects to `/login`, remembering where the user wanted to go (`?from=`), and returns there after sign-in (default: Beranda). |
| **Signed in** | A valid session | Everything in §3, on **their own** data only. |

**Rules**
- **The app has no server, so "security" is only a UX gate.** Anyone with access to the device's storage can read it. Say this honestly in the README. Do not call it secure.
- Favorites and notes are **namespaced per account** (`u.<userId>.favorites`, `u.<userId>.notes`, §6). One person's data never appears for another account on the same device.
- Passwords are stored only as `salt` + `hash`. Never store, log, or print a password. Never put a password in a route, a provider's `toString`, or an error message.
- `from` (the return location) must be a **path that starts with a single `/`** and matches a known route. Anything else is ignored (go to Beranda). This prevents redirect loops and odd URLs.
- Deleting an account deletes its favorites and notes in the same operation (F9).

---

## 5. Screens

### Where each design decision comes from

| Area | Source | Rule |
|---|---|---|
| Screen layouts, copy, spacing, icons, states | The 8 screen designs (`01` to `08`) | **Build exactly this** on phone width. |
| Sign In, Sign Up, Profile | The proposal's mockups (Gambar 3.12, 3.13, 3.21) | Layout and copy from the mockups, **restyled with the current tokens** (the mockups use an older orange and pill buttons). |
| Colors | **Measured from the screenshots** (not from the kit) | See "Color tokens". The kit's walnut/flame palette is **not** used (§9, conflict 1). |
| Component behavior and accessibility rules | The UI kit (`Kulneria_UI_Kit.html`) | Focus ring, toggles with state, tabs, toast, press feedback, reduced motion. |
| Tablet and desktop layout | **This guide** (no mockups exist) | Built from the same components. Keep it simple and consistent. |

The screens are 390 px wide, so **1 px in a screenshot = 1 dp**. Measured sizes below come from them.

### Layout and navigation

**Navigation items (4 tabs):** **Beranda** (`house`), **Cari** (`search`), **Favorit** (`heart`), **Catatan** (`notebook-pen`). **Profil** is not a tab: it opens from the Beranda header (phone) or the sidebar (desktop).

**Breakpoints** (use the **available width** from `MediaQuery.sizeOf` for the shell, and `LayoutBuilder` constraints for content columns; never `MediaQuery.of(context)`):

| Name | Width | Navigation |
|---|---|---|
| `compact` (phone) | below 600 dp | floating bottom nav |
| `medium` (tablet, small desktop window) | 600 to 1023 dp | sidebar, **collapsed** (72) by default |
| `expanded` (desktop) | 1024 dp and up | sidebar, **expanded** (240) by default |

**Phone: floating bottom nav** (from the designs)
- Floating pill: margin `16` left and right, `12` above the bottom safe area, **height 64**, radius `32`, `navSurface` background, soft shadow (no blur filter).
- 4 equal cells. **Active cell** = a `soft` pill about cell width minus 4 and **52 high** (radius 26) containing the **primary** icon (24) and the label (10 px, 700, primary). **Inactive** = `muted` icon and label (10 px, 600).
- Detail, Profile, Login, Register are **outside the shell**: no bottom nav.
- **Hide the nav while the keyboard is open** (`MediaQuery.viewInsetsOf(context).bottom > 0`), or it floats over inputs.
- Every tab page ends with bottom padding `kNavClearance = 64 + 12 + 16 + safeAreaBottom`, so the last item is never hidden.
- Switching tabs keeps each tab's scroll position and state (`StatefulShellRoute.indexedStack`). Tapping the active tab scrolls it to top.

**Tablet and desktop: `Sidebar`**
- Left, full height, `navSurface` background, `1 dp line` right border, padding 12. Collapsed **72**, expanded **240**, width animates in 200 ms (none with reduced motion). It **pushes** the content; it never overlays it.
- State saved in storage key `sidebar` (`collapsed` | `expanded`). With no saved choice: collapsed in `medium`, expanded in `expanded`. A saved choice wins on every width ≥ 600.
- Top: toggle button (`panel-left-open` / `panel-left-close`, tooltip "Perluas menu" / "Ciutkan menu") and, when expanded, the brand (`flame` in a 32 px rounded `hi` square + "Kulineria").
- Items: 48 high, radius 12, icon 20, label 15 px 600. Active = `soft` background, primary icon and bold primary label. Hover = `surface`. Collapsed = icon only, with `Tooltip` and `Semantics` label.
- Order: Beranda, Cari, Favorit, Catatan. **Footer:** Profil (`user`) and the theme toggle.
- On these widths the Beranda header **does not** show the theme and profile buttons (they live in the sidebar).

**Content column** (centered, side padding 20, always inside the area right of the sidebar):

| Screen | Max width |
|---|---|
| Beranda | 1200 |
| Cari | 960 |
| Favorit, Catatan, Profil | 720 |
| Detail | 1040 |
| Login, Register | card 420 on `bg`, no app chrome |

**Dish grid columns** (by the **content column's own width**, not the screen): below 560 → **2**; 560 to 899 → **3**; 900 and up → **4**. Gaps: 12 between columns, 16 between rows.

**Detail and Profile on tablet/desktop:** also full-page (no sidebar), but with a 56 dp top bar that has the back arrow (left) and the page actions (right), instead of buttons floating on the photo. Phone keeps the designed floating buttons.

**Sheets:** Filter Lanjutan, the note editor, and the dish picker are **bottom sheets below 600 dp** and **centered dialogs (max width 480, radius 24) from 600 dp up**. Esc closes both. Use one helper (`showAdaptiveSheet`) so every sheet behaves the same.

### Screens

| # | Screen | Route | Access | Layout | Required elements |
|---|---|---|---|---|---|
| 1 | **Login** (`LoginScreen`) | `/login` | signed out | auth card | Email, password (show/hide), "Ingat saya", Masuk, link to Register |
| 2 | **Register** (`RegisterScreen`) | `/register` | signed out | auth card | Nama lengkap, email, password (min. 8, show/hide), terms checkbox, Daftar, link to Login |
| 3 | **Home** (`HomeScreen`) | `/` | signed in | tab shell | Greeting, theme + profile buttons, search pill, category chips, Kuliner Pilihan, Jelajahi Nusantara grid |
| 4 | **Search** (`SearchScreen`) | `/search` | signed in | tab shell | Search field, Kategori and Wilayah chips, result count, sort, result rows, Pencarian populer, empty state |
| 5 | **Dish Detail** (`DishDetailScreen`) | `/dish/:id` | signed in | full page | Hero, badge, rating, name, region, tags, Deskripsi, Bahan Utama, 3 stat cards, Asal Daerah, Rekomendasi Tempat Makan, Catatan Pribadi |
| 6 | **Favorites** (`FavoritesScreen`) | `/favorites` | signed in | tab shell | Count, sort, category chips with counts, rows, local-storage note, empty state |
| 7 | **Notes** (`NotesScreen`) | `/notes` | signed in | tab shell | Count, note cards, new-note input, empty state |
| 8 | **Profile** (`ProfileScreen`) | `/profile` | signed in | full page | Greeting, personal info form, Simpan perubahan, Keluar dari akun, Hapus akun |

**Not routes (sheets/dialogs):** Filter Lanjutan, note editor, dish picker, `ConfirmDialog`. Unknown URL or unknown dish id = `EmptyState` ("Halaman tidak ditemukan" / "Kuliner tidak ditemukan") with a button to Beranda; the app must never show a red error screen.

### UI language and names

**All user-visible text is Indonesian**: labels, buttons, placeholders, toasts, dialogs, empty states, errors, tooltips, and `Semantics` labels. Keep **every string in one file** (`core/constants/strings_id.dart`); **no hard-coded text in widgets**. Exception: the brand "Kulineria". Code, identifiers, and comments stay **English**.

| Route | Screen class (file `*_screen.dart`) | Nav label |
|---|---|---|
| `/` | `HomeScreen` | Beranda |
| `/search` | `SearchScreen` | Cari |
| `/dish/:id` | `DishDetailScreen` | (no label) |
| `/favorites` | `FavoritesScreen` | Favorit |
| `/notes` | `NotesScreen` | Catatan |
| `/profile` | `ProfileScreen` | Profil saya |
| `/login`, `/register` | `LoginScreen`, `RegisterScreen` | Masuk, Daftar |

Domain words stay English in code: `Dish` (kuliner), `Eatery` (tempat makan), `Note` (catatan), `Region` (wilayah), `DishCategory` (kategori).

**Exact copy from the designs** (use verbatim; strings marked *proposed* are not in any design):

| Where | Text |
|---|---|
| Beranda | "Selamat {pagi\|siang\|sore\|malam}, {nama depan}" · "Mau makan apa hari ini?" · "Cari kuliner atau daerah asal..." · "Kuliner Pilihan" · "Lihat semua" · "Terenak di Dunia" · "Jelajahi Nusantara" · "{n} kuliner" |
| Chips | "Semua", "Makanan Berat", "Camilan", "Minuman", "Dessert" · regions "Semua", "Sumatera", "Jawa", "Bali", "Sulawesi", "Kalimantan", "Papua" |
| Cari | "Cari Kuliner" · "KATEGORI" · "WILAYAH" · "{n} hasil untuk “{q}”" · "Relevansi" · "Pencarian populer" |
| Filter | "Filter Kuliner" · "Atur ulang" · "{n} kuliner cocok dengan filter ini" · "Reset" · "Terapkan Filter" |
| Detail | "Deskripsi" · "Bahan Utama" · "Kategori" · "Tingkat Pedas" · "{n} dari 5" · "Ketahanan" · "Asal Daerah" · "Buka peta" · "Rekomendasi Tempat Makan" · "Buka sekarang" · "Tutup · buka {09.00}" · "Catatan Pribadi" · "Disimpan {tanggal} · hanya untukmu" · "Tulis catatan... mis. resep dari nenek" · "{4.9} · {2.310} ulasan" |
| Favorit | "Favorit" · "{n} kuliner tersimpan" · "Terbaru" · "Semua · {n}" · "Favorit tersimpan lokal di perangkatmu — tetap bisa diakses tanpa internet." · "Belum ada favorit" · "Ketuk ikon hati pada kuliner yang menarik, dan simpan di sini untuk dicoba nanti." · "Jelajahi Kuliner" |
| Catatan | "Catatan" · "{n} catatan pribadi · tersimpan lokal" · "Tulis catatan baru..." |
| Login | "Selamat datang kembali!" · "Masuk untuk menyimpan kuliner favorit dan melanjutkan petualangan rasamu" · "Email" · "nama@email.com" · "Kata sandi" · "Masukkan kata sandi" · "Ingat saya" · "Masuk" · "Belum punya akun?" · "Daftar sekarang" |
| Register | "Kenalan dulu, yuk!" · "Buat akun untuk menyimpan favorit dan mencatat cerita kulinermu" · "Nama lengkap" · "Masukkan nama lengkap" · "Buat kata sandi, minimal 8 karakter" (the mockup says "char"; use the full word) · "Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi" · "Daftar" · "Sudah punya akun?" · "Masuk di sini" |
| Profil | "Profil saya" · "Halo, {nama depan}!" · "Atur profil dan akunmu di sini." · "Informasi pribadi" · "Nama Lengkap" · "Email" · "Domisili" · "Simpan perubahan" · "Akun" · "Keluar dari akun" · "Hapus akun" · "Akun, favorit, dan catatanmu akan dihapus permanen. Tindakan ini tidak dapat dibatalkan." |
| *Proposed* | "Perubahan disimpan" · "Info kuliner disalin" · "Gagal menyimpan. Coba lagi." · "Email atau kata sandi salah" · "Email sudah terdaftar" · "Kuliner tidak ditemukan" · "Halaman tidak ditemukan" · "Ke Beranda" · "Tidak ada hasil" · "Pilih kuliner" · "Batal" · "Hapus" · "Kuliner tidak tersedia" · "Belum ada catatan" |

### Design system (source: measured screenshots + `Kulneria_UI_Kit.html`)

The screens are the **visual reference**. When in doubt, match the screens. Do not invent new colors, fonts, radii, or component styles.

#### Color tokens (semantic)

Token names follow the kit (`--bg`, `--surface`, `--soft`, `--text`, `--muted`, `--line`, `--hi`, `--on-hi`), so the code can be compared with the kit. Values were **sampled from the screenshots**. "est." = not visible in a screenshot, estimated, tune by eye.

| Token | Role | Light | Dark |
|---|---|---|---|
| `bg` | Page background | `#FFFFFF` | `#141110` |
| `surface` | Search field, inactive chips, cards, list-row buttons | `#F4F4F5` | `#211D1A` |
| `navSurface` | Floating nav, sidebar | `#FFFFFF` (with shadow) | `#1E1A17` |
| `soft` | Active nav pill, tinted badges, favorited heart bg, note card | `#FCE8DC` | `#3B2517` |
| `text` | Main text | `#1C1917` | `#F5F3F0` |
| `muted` | Secondary text, placeholders, inactive icons | `#78716C` | `#A8A29E` |
| `line` | Borders, dividers | `#E7E5E4` | `rgba(245,243,240,.12)` est. |
| `hi` | **Primary** (active chip, buttons, links, active nav) | `#D9480F` | `#FF8A4C` |
| `onHi` | Text/icon on primary | `#FFFFFF` | `#FFFFFF` (as in the design, see §9 conflict 3) |
| `ok` | Green: "Buka sekarang", ingredient check icons, local-storage note icon | `#16A34A` | `#16A34A` |
| `bad` / `badSoft` | Danger zone "Hapus akun", destructive confirm button | `#B2291F` / `#FFF4F2` | `#F87171` / `#2A1512` est. |
| `star` | Rating star | `#F59E0B` | `#F59E0B` |
| `glass` | Badge and round buttons **on photos** (plain translucent fill, **no blur**) | `rgba(255,255,255,.88)` | `rgba(33,29,26,.60)` est. |
| `badgeText` | Text of the "Terenak di Dunia" badge on a photo | `#7C2D12` | `#FDBA74` |
| `onMedia` | Dish name and region on the featured photo | `#FFFFFF` | `#FFFFFF` |
| `scrim` | Behind sheets and dialogs | `rgba(0,0,0,.45)` | `rgba(0,0,0,.45)` |

```dart
// core/theme/app_tokens.dart  (copyWith and lerp are required by ThemeExtension)
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({required this.bg, required this.surface, required this.navSurface,
    required this.soft, required this.text, required this.muted, required this.line,
    required this.hi, required this.onHi, required this.ok, required this.bad,
    required this.badSoft, required this.star, required this.glass,
    required this.badgeText, required this.onMedia, required this.scrim});
  final Color bg, surface, navSurface, soft, text, muted, line, hi, onHi,
      ok, bad, badSoft, star, glass, badgeText, onMedia, scrim;

  static const light = AppTokens(
    bg: Color(0xFFFFFFFF), surface: Color(0xFFF4F4F5), navSurface: Color(0xFFFFFFFF),
    soft: Color(0xFFFCE8DC), text: Color(0xFF1C1917), muted: Color(0xFF78716C),
    line: Color(0xFFE7E5E4), hi: Color(0xFFD9480F), onHi: Color(0xFFFFFFFF),
    ok: Color(0xFF16A34A), bad: Color(0xFFB2291F), badSoft: Color(0xFFFFF4F2),
    star: Color(0xFFF59E0B), glass: Color(0xE0FFFFFF), badgeText: Color(0xFF7C2D12),
    onMedia: Color(0xFFFFFFFF), scrim: Color(0x73000000),
  );
  static const dark = AppTokens(
    bg: Color(0xFF141110), surface: Color(0xFF211D1A), navSurface: Color(0xFF1E1A17),
    soft: Color(0xFF3B2517), text: Color(0xFFF5F3F0), muted: Color(0xFFA8A29E),
    line: Color(0x1FF5F3F0), hi: Color(0xFFFF8A4C), onHi: Color(0xFFFFFFFF),
    ok: Color(0xFF16A34A), bad: Color(0xFFF87171), badSoft: Color(0xFF2A1512),
    star: Color(0xFFF59E0B), glass: Color(0x99211D1A), badgeText: Color(0xFFFDBA74),
    onMedia: Color(0xFFFFFFFF), scrim: Color(0x73000000),
  );
  // copyWith(...) and lerp(...) go here (use Color.lerp for every field).
}
// Access: extension on BuildContext -> AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
```

**Wiring rules**
- Build **one** `ThemeData` per brightness in `core/theme/app_theme.dart`, with the `AppTokens` extension. Map the Material `ColorScheme`: `primary = hi`, `onPrimary = onHi`, `primaryContainer = soft`, `onPrimaryContainer = hi`, `surface = bg`, `surfaceContainer = surface`, `onSurface = text`, `onSurfaceVariant = muted`, `outlineVariant = line`, `error = bad`. Set `scaffoldBackgroundColor = bg`, `splashFactory: InkRipple.splashFactory` (or `NoSplash` on web), `visualDensity: VisualDensity.standard`.
- **No hard-coded colors, font sizes, or radii inside screens or components.** Use `context.tokens`, `Theme.of(context).textTheme`, and the constants in `core/theme/dimens.dart`. (`Colors.transparent` is the only allowed literal.)
- **Green and red are functional colors only:** `ok` = open status, ingredient checks, local-storage note; `bad`/`badSoft` = destructive actions and the delete-account box. Nowhere else.
- **Theme mode:** `ThemeMode.system` until the user taps the toggle; then `light` or `dark`, saved in storage key `themeMode`. Do not rebuild `ThemeData` on every build (create the two themes once, as `final`).

#### Typography

| Use | Font | Notes |
|---|---|---|
| Headings, brand, avatar initial | **Bricolage Grotesque** (600, 700, 800) | `height: 1.1`, `letterSpacing: -0.01em` |
| Body, buttons, inputs, labels | **DM Sans** (400, 500, 600) | body `15 / 1.55` |

**The font is not confirmed.** The kit names these two fonts; the screenshots look like a rounder, slightly irregular face (it resembles **Averia Sans Libre**, but that is a visual guess). Use the kit's fonts until the owner confirms (**ASK OWNER**, §9). Fonts live in **one place** (`core/theme/typography.dart`), so swapping is a one-file change.

Sizes (approximate, taken from the 390 px screenshots; compare by eye in Phase 1, then freeze):

| Style | Size / weight |
|---|---|
| Home title ("Mau makan apa hari ini?") | 22 / 800 |
| Page title (Cari Kuliner, Favorit, Catatan) | 24 / 800 |
| Section title | 17 / 700 |
| Dish name in grid | 15 / 700 · in list row 16 / 700 · on featured card 20 / 800 |
| Body | 15 / 400, line height 1.55 |
| Greeting, meta, captions | 13 to 14 / 500, `muted` |
| Chip, tag | 13 to 14 / 600 |
| Field label caps (KATEGORI, WILAYAH) | 11 / 700, `letterSpacing 0.8`, `muted` |
| Nav label | 10 / 700 active, 600 inactive |
| Button | 15 / 700 |

**Text scale:** respect the user's setting but **clamp to 1.3** (`MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)` once, at the app root). Every screen must still work at 1.3 and at 320 dp width (no "RenderFlex overflowed").

#### Shape, spacing, motion
- **Radii:** 8 small tags · 12 buttons, thumbnails, inputs in sheets · 16 cards and photos · 20 featured card · 24 sheets and auth card · 999 pills (search field, chips, nav items).
- **Sizes (measured):** search field **44** high · chips **34** · active nav pill **52** · floating nav **64** · list thumbnail **84 × 84** · stat card **100** high · eatery card **80** high · note input **44** · round icon button **40** (32 on grid photos, hit area still 44).
- **Spacing:** page side padding **20**; section gap 24; chip gap 8; list row gap 16.
- **Focus (desktop and web):** every tappable widget shows a visible **2 dp `hi` ring with 2 dp offset** on keyboard focus (not on mouse click). Build custom tappables on `InkWell` / `FocusableActionDetector`, never a bare `GestureDetector` (it cannot be reached with Tab).
- **Motion:** 120 to 250 ms. The favorite heart "pops" (scale 1 → 1.25 → 1, 300 ms). Page transitions: platform default on Android/iOS, a short fade on web and desktop. Respect `MediaQuery.disableAnimationsOf(context)`: no animation when true.
- **Mobile:** `SafeArea` everywhere; `edgeToEdge` with transparent system bars; status bar icon brightness follows the theme (set once via `AnnotatedRegion<SystemUiOverlayStyle>`).

#### Icons
Lucide, **20 dp** (24 in the bottom nav), stroke from the package. Icons seen in the designs: `house`, `search`, `heart`, `notebook-pen`, `moon`, `sun`, `sliders-horizontal`, `trophy`, `map-pin`, `star`, `share-2`, `arrow-left`, `chevron-right`, `circle-check` (ingredients), `utensils` (Kategori), `flame` (Tingkat Pedas, brand mark), `timer` (Ketahanan), `send`, `pencil`, `trash-2`, `compass` (Jelajahi Kuliner), `arrow-up-down` (sort), `circle-x` (clear), `hard-drive` (local-storage note; closest match, check by eye), `eye` / `eye-off` (password), `log-out`, `user`, `panel-left-open` / `panel-left-close`, `info`, `check` (toast). Do not use brand logos. Icon-only buttons need a `tooltip` and `Semantics` label.

#### Components (build once, reuse everywhere)

| Component | File | Spec |
|---|---|---|
| **AppButton** | `shared/widgets/app_button.dart` | Variants `primary` (`hi` / `onHi`), `soft` (`surface` / `text`, used for "Reset"), `outline` (1.5 dp `line` border), `danger` (`bad` / white). Height 44 (default) or 48 (auth, full width), radius 12, text 15 / 700, press feedback via ink (no scale animation). Disabled = 40% opacity via color alpha, **not** the `Opacity` widget. **One primary button per view.** |
| **RoundIconButton** | `shared/widgets/round_icon_button.dart` | 40 dp circle (visible 32 on grid photos), background `surface` (on page) or `glass` (on a photo), icon 20, 44 dp hit area, `tooltip` required. |
| **CategoryChip** | `shared/widgets/app_chip.dart` | Height 34, radius pill, padding 16, 13 to 14 / 600. Off: `surface` bg, `text`. On: `hi` bg, `onHi`, bold. A count suffix is allowed ("Camilan · 1"). |
| **RegionChip** | same file | Same size. Off: `surface`. **On (Cari screen only): `soft` bg + 1.5 dp `hi` border + `hi` text** (as designed). In the Filter sheet, region chips use the solid style like categories. |
| **AppSearchField** | `shared/widgets/app_search_field.dart` | Height 44, pill, `surface` bg, leading `search` icon (muted; `hi` when focused). Focus: 1.5 dp `hi` border. When text exists, trailing `circle-x` clears it. Beranda's version is a read-only button with a trailing `sliders-horizontal` icon in `hi`. |
| **DishCard** (grid) | `features/home/widgets/dish_card.dart` | Photo (aspect **1.4**, radius 16) with a `FavoriteButton` top-right; below: name (15 / 700, **1 line, ellipsis**), then `map-pin` 14 + region (13, `muted`, 1 line). Whole card is one tap target to Detail. |
| **FeaturedDishCard** | `features/home/widgets/featured_dish_card.dart` | Aspect about **1.84** on phone (cap height 320 on wide screens), radius 20. Photo with a bottom gradient (transparent → black 55%), top-left `glass` badge (`trophy` 14 + award text in `badgeText`, shown only if the dish has an `award`), top-right `FavoriteButton`, bottom-left name (20 / 800, `onMedia`) and `map-pin` + region (`onMedia` at 80%). |
| **DishRow** (list) | `shared/widgets/dish_row.dart` | Thumbnail 84 × 84 radius 12; middle: name (16 / 700), `map-pin` + "{daerah}, {provinsi}" (13 `muted`), category tag (`surface` bg, radius 8, 12 px); right: `FavoriteButton` 40 dp (peach `soft` circle when favorited, `surface` when not). Used by Cari and Favorit. |
| **FavoriteButton** | `shared/widgets/favorite_button.dart` | Heart icon. **Favorited = `hi` stroke** (the designs show a stroked heart, not a filled one) and `Semantics(toggled: true)`; not favorited = `text` stroke. Uses `ref.watch(favoriteIdsProvider.select((ids) => ids.contains(id)))` so **only this button rebuilds**. Tooltip "Tambah ke favorit" / "Hapus dari favorit". Pop animation on toggle. |
| **StatCard** | `features/detail/widgets/stat_card.dart` | `surface`, radius 16, padding 16, min height 100: icon (`hi`, 20), label (12 `muted`), value (15 / 700, **up to 2 lines**, so "Berminggu-minggu" can wrap). Three in a `Row` of equal `Expanded`s. |
| **EateryCard** | `features/detail/widgets/eatery_card.dart` | `surface`, radius 16, height ~80, padding 16: name (15 / 700) + `star` 14 (`star`) + rating (13 / 600); address (13 `muted`, 1 line); status line: **green dot + "Buka sekarang"** (`ok`) or **grey dot + "Tutup · buka 09.00"** (`muted`); trailing `chevron-right`. Taps open an external maps search. |
| **NoteCard** | `features/notes/widgets/note_card.dart` | `surface`, radius 16, padding 16: quote text in “ ” (15 / 500), a `line` divider, then a row: dish thumbnail 28 + dish name (`hi`, 14 / 700, taps to Detail) + `chevron-right`; bottom row: date (12 `muted`) left, `pencil` and `trash-2` icon buttons (36 dp hit area) right. On Detail the "Catatan Pribadi" version uses a `soft` background and "Disimpan {tanggal} · hanya untukmu". |
| **SectionHeader** | `shared/widgets/section_header.dart` | Title (17 / 700) left, optional trailing text (`hi` link 14 / 600, or `muted` count 13). |
| **EmptyState** | `shared/widgets/empty_state.dart` | Centered: 120 dp `soft` circle with a 40 dp `hi` icon, title (18 / 700), helper text (14 `muted`, max width 320), optional primary `AppButton`. Built only from tokens. |
| **ConfirmDialog** | `shared/widgets/confirm_dialog.dart` | Dialog, max width 400, radius 24, `bg`, padding 20: title (18 / 700), one muted sentence, two buttons side by side, 44 high: **"Batal"** (`soft`) and **"Hapus"** (`danger`) (labels configurable). Default focus on "Batal". Esc and tapping outside = Batal. Used for: delete note, delete account, replace-with-nothing cases. |
| **Toast** | `shared/widgets/toast.dart` | Helper `showToast(context, message, {actionLabel, onAction})` over `ScaffoldMessenger`: floating SnackBar, background `text`, text `bg`, radius 12, `check` icon, 2 to 4 s, margin so it sits **above the bottom nav**. **Always call `hideCurrentSnackBar()` first** so toasts never queue up. |
| **BottomNav** / **Sidebar** / **AppShell** | `core/layout/` | As in "Layout and navigation". `AppShell` chooses by width and renders the active tab. |
| **AdaptiveSheet** | `shared/widgets/adaptive_sheet.dart` | `showAdaptiveSheet(context, builder)`: modal bottom sheet below 600 dp (top radius 24, 40 × 4 handle in `line`, `isScrollControlled`, `useSafeArea`, max height 85%), dialog from 600 dp up. Scrim `scrim`. |
| **UserAvatar** | `shared/widgets/user_avatar.dart` | Circle, `soft` bg, first letter of the name in `hi` (Bricolage 700). Sizes 36 (header button), 56 (profile). There are no photo avatars. |
| **ThemeToggleButton** | `shared/widgets/theme_toggle_button.dart` | `RoundIconButton`: `moon` in light, `sun` in dark; tooltip "Mode gelap" / "Mode terang". |
| **DishImage** | `shared/widgets/dish_image.dart` | The **only** way to show a dish photo. See "Images" in §7. Always has a fallback (`surface` bg + `utensils` icon). |

### Screen specs

#### Home (`/`)
- **Header.** Left: greeting line (13 to 14, `muted`: "Selamat {waktu}, {nama depan}") above the title "Mau makan apa hari ini?" (22 / 800). Phone only, right: `ThemeToggleButton` and a `UserAvatar` button (opens `/profile`). The greeting follows the **WIB rules in §6** and updates itself when the time of day changes; **only the greeting `Text` rebuilds**.
- **Search pill.** A read-only button (`AppSearchField` look). Tapping the pill goes to `/search` and focuses the field. Tapping the `sliders-horizontal` icon goes to `/search` **and opens Filter Lanjutan**. (One-shot flags in a provider; consume them after use so they never fire twice.)
- **Category chips.** One horizontally scrolling row: Semua, Makanan Berat, Camilan, Minuman, Dessert. They filter the **Jelajahi Nusantara grid** and its count. Their state is **local to Home**, not shared with Cari. "Semua" = no filter. Mouse-drag scrolling must work on web (§7).
- **Kuliner Pilihan.** Header "Kuliner Pilihan" + "Lihat semua". Below it **one** `FeaturedDishCard`: the first dish in catalog order with `featured: true`. Hide the whole section if none exists. "Lihat semua" opens the Cari tab with no query and no filters (**ASK OWNER**: should it list only featured dishes? §9).
- **Jelajahi Nusantara.** Header with the live count ("{n} kuliner"), then the `DishCard` grid (`SliverGrid`, lazy). Empty category = inline `EmptyState` ("Belum ada kuliner di kategori ini", proposed).
- Page is one `CustomScrollView` with slivers (header, chips, featured, section header, grid). No nested scroll views, no `shrinkWrap`.

#### Search (`/search`)
- Title "Cari Kuliner". `AppSearchField` (placeholder "Cari kuliner atau daerah asal...") with a trailing filter button (`sliders-horizontal`) that opens Filter Lanjutan. **The Cari screenshot shows no filter button, but the sheet has to open from somewhere** (§9, conflict 6). The clear `circle-x` appears inside the field when there is text.
- "KATEGORI" label + `CategoryChip` row. "WILAYAH" label + `RegionChip` row (selected style differs, as designed). One value per group, "Semua" = none.
- **Result header:** "{n} hasil untuk “{q}”" when there is a query; "{n} hasil" when only filters are active; "{n} kuliner" otherwise. Right side: sort menu button (`arrow-up-down` + current sort). Sort options: **Relevansi** (default), **Nama (A-Z)**, **Rating tertinggi** (the design only shows "Relevansi"; the other two are inferred).
- Results = `DishRow` list (`ListView.builder`, lazy). Tap a row → Detail.
- **Pencarian populer** (below the results): static chips `rendang`, `pempek`, `gudeg`, `es cendol`, `papeda` (the 5th is clipped in the design, "pap…"; `papeda` is inferred). Tapping one sets the query.
- **Empty result:** `EmptyState` (icon `search`, "Tidak ada hasil", "Coba kata kunci lain atau atur ulang filter.", button "Atur ulang filter"), with Pencarian populer still shown.
- Query, filters, and sort are kept in providers, so they survive tab switches. Max query length 60.

#### Filter Lanjutan (sheet / dialog)
- Header "Filter Kuliner" (18 / 700) and a "Atur ulang" text link (`hi`). Then "KATEGORI" + wrapping chips (Semua, Makanan Berat, Camilan, Minuman, Dessert), "WILAYAH" + wrapping chips (Semua, Sumatera, Jawa, Bali, Sulawesi, Kalimantan, Papua), all in the **solid** selected style.
- Info row: `info` icon + "{n} kuliner cocok dengan filter ini". **n is computed live from the draft selection plus the current search query**, using the same pure search function as the results.
- Buttons, equal width, 46 high: **Reset** (`soft`) and **Terapkan Filter** (`primary`).
- The sheet edits a **draft**. "Terapkan Filter" copies the draft into the applied state and closes. Closing any other way (swipe, scrim, Esc) discards the draft. "Atur ulang" (top) resets the **draft** to Semua / Semua and keeps the sheet open. "Reset" (bottom) resets, **applies**, and closes. (Both controls are in the design; this split is inferred.)

#### Dish Detail (`/dish/:id`)
- **Hero:** phone = full-width photo, height 240 plus the top safe area, with `glass` round buttons floating on it: back (left), share and favorite (right). Tablet/desktop = a 56 dp top bar with those same three actions and the photo below it as a rounded card (radius 20, max height 420).
- **Back button:** `context.pop()` if the stack can pop, otherwise `context.go('/')`. (On web the page can be opened directly from a URL, with nothing to pop.)
- Row: category badge (`soft` bg, `hi` text, 13 / 600) left; `star` + "{rating} · {reviews} ulasan" right (rating with a dot decimal "4.9", thousands with a dot "2.310", exactly as designed).
- Name (28 / 800). Region row: `map-pin` (`hi`) + "{area}, {province}". Flavor tags as `surface` pills.
- **Deskripsi**, then **Bahan Utama** as a list with `circle-check` (`ok`) per ingredient.
- Three `StatCard`s: Kategori (`utensils`), Tingkat Pedas (`flame`, "{n} dari 5", or "Tidak pedas" for 0), Ketahanan (`timer`, free text from data).
- **Asal Daerah** (header + "Buka peta" link): a 130 dp card, radius 16, with the bundled Indonesia map image, a `hi` pin and a `glass` label showing the **province**. The pin position comes from the dish's `mapPin` (§6). "Buka peta" opens `https://www.google.com/maps/search/?api=1&query=<url-encoded "{area}, {province}, Indonesia">` externally. If the link cannot open, show the Toast "Tidak bisa membuka peta".
- **Rekomendasi Tempat Makan:** one `EateryCard` per eatery. The open/closed status is computed in **WIB** (§6) and refreshes once a minute **only while this screen is visible**. Tapping a card opens an external maps search for "{name} {address}".
- **Catatan Pribadi:** this dish's notes (`soft` cards, newest first, with edit and delete) and an input row ("Tulis catatan... mis. resep dari nenek", 44 high, plus a 36 dp `hi` send button). Saving needs non-empty trimmed text, max 500 characters. After saving: clear the input, Toast "Catatan disimpan".
- **Share** copies "{name} - {area}, {province}. Dari Kulineria." to the clipboard and shows the Toast "Info kuliner disalin".
- Unknown id → `EmptyState` "Kuliner tidak ditemukan" with "Ke Beranda".

#### Favorites (`/favorites`)
- Title "Favorit", subtitle "{n} kuliner tersimpan", and a sort button on the right (`surface` pill, `arrow-up-down` + label). Options: **Terbaru** (most recently favorited first, default), **Terlama**, **Nama (A-Z)**.
- Chips: "Semua · {n}" plus **one chip per category that has at least one favorite** ("Makanan Berat · 1"). If the selected category loses its last item, **fall back to Semua** (no empty filtered list with a dead chip).
- `DishRow` list, then the local-storage note card (`hard-drive` in `ok` + the sentence). Tapping a heart removes the favorite at once (the row disappears; with the optional extra, a Toast offers "Urungkan").
- **Empty:** `EmptyState` (`heart`, "Belum ada favorit", the helper sentence, button "Jelajahi Kuliner" with `compass`, which goes to Beranda). No footnote when empty.

#### Notes (`/notes`)
- Title "Catatan", subtitle "{n} catatan pribadi · tersimpan lokal". `NoteCard` list, newest first.
- **New note:** the input is docked at the bottom of the content column, **16 dp above the nav** on phone. Placeholder "Tulis catatan baru...". Send is disabled while the trimmed text is empty. **A note must belong to a dish**, so tapping send opens the **dish picker** (title "Pilih kuliner": a search field plus a lazy list of dishes, thumbnail 40). Picking a dish saves the note, clears the input, and shows Toast "Catatan disimpan". Cancelling the picker keeps the typed text.
- **Edit** (`pencil`): the note editor sheet with the text prefilled, max 500, "Simpan". **Delete** (`trash-2`): `ConfirmDialog` ("Hapus catatan ini?", "Catatan ini akan dihapus permanen.").
- A note whose dish is missing from the catalog still renders, with the dish line "Kuliner tidak tersedia" (no link) and no thumbnail. It never crashes.
- **Empty:** `EmptyState` (`notebook-pen`, "Belum ada catatan", helper "Tulis kesan atau rencana kulinermu di sini.") with the input still visible.

#### Profile (`/profile`)
- Back button + title "Profil saya". "Halo, {nama depan}!" (22 / 800) and "Atur profil dan akunmu di sini.".
- **Informasi pribadi:** labeled fields (label 13 `muted`, field 48 high, `surface`, radius 12): **Nama Lengkap** (2 to 60), **Email** (valid, unique among local accounts), **Domisili** (optional, max 60). **Simpan perubahan** (full width, primary) is disabled until the form is valid **and** changed. Success: Toast "Perubahan disimpan". The greeting and the avatar initial update at once.
- **Akun:** a 48 high `surface` row "Keluar dari akun" with `log-out`. It signs out immediately (data stays on the device for the next sign-in) and goes to `/login`.
- **Hapus akun:** a `badSoft` box (radius 12, padding 16): title "Hapus akun" (`bad`, 14 / 700) and the sentence in `bad` (12). The whole box is a button that opens `ConfirmDialog` ("Hapus akun?", the same sentence, buttons Batal / Hapus). Confirmed: delete the account, its favorites, and its notes in one operation, clear the session, go to `/login`.

#### Login (`/login`) and Register (`/register`)
- No app chrome: a centered card (max 420, radius 24, padding 24, 1.5 dp `hi` border) on `bg`. Title 28 / 800, subtitle 15 `muted`, labels 14 / 700, fields 48 / `surface` / radius 12, full-width primary `AppButton` 48.
- **Login:** Email, Kata sandi (with `eye` / `eye-off`), "Ingat saya" checkbox, Masuk, "Belum punya akun? Daftar sekarang". **Register:** Nama lengkap, Email, Kata sandi, terms checkbox (required to submit), Daftar, "Sudah punya akun? Masuk di sini".
- **Not built (§9):** "Lanjutkan dengan Google" and its "atau masuk dengan" divider, "Lupa kata sandi?". The "Syarat & Ketentuan" and "Kebijakan Privasi" words are plain styled text until the owner supplies the content.
- Validation (messages are *proposed*): email "Email tidak valid"; password "Kata sandi minimal 8 karakter"; name "Nama minimal 2 karakter"; terms "Setujui syarat dan ketentuan untuk melanjutkan". Sign-in failure: one message, "Email atau kata sandi salah" (never say which one is wrong). Duplicate email at register: "Email sudah terdaftar". Show errors under the field; focus the first invalid field.
- Submit with the keyboard Enter key (important on desktop web). Use `AutofillGroup` and `AutofillHints` (`email`, `password`, `newPassword`, `name`), `TextInputAction.next` / `done`. Disable the button and show a small spinner while submitting, so a double tap cannot create two accounts.
- Success: go to `from` (validated, §4) or `/`. The register flow signs the new user in directly.

### Accessibility
- Toggle widgets (favorite, checkbox, theme) expose state through `Semantics(toggled / checked)`. The current tab exposes `selected`. Every icon-only button has a `tooltip` **and** a semantic label. Decorative images use `excludeFromSemantics`.
- Touch targets are **at least 44 × 44 dp** (the visible 32 dp heart on a grid photo sits inside a 44 dp hit area).
- Keyboard (web/desktop): Tab order follows visual order, Enter/Space activates, Esc closes sheets and dialogs, a visible focus ring everywhere.
- Contrast: use `text` / `muted` on `bg` / `surface`; `onHi` on `hi`. **Known issue:** the designed white-on-orange pairs are low-contrast (about 4.3:1 in light and 2.3:1 in dark); see §9 conflict 3. Do not "fix" it silently.
- Respect reduced motion and the text-scale clamp.

### UX rules
- Every screen handles **loading, empty, and error** states. (Catalog and storage load before the first frame, so lists have no skeletons; image placeholders are the `surface` color.)
- A failed write (storage full, blocked) shows the Toast "Gagal menyimpan. Coba lagi." and logs the error. The in-memory state stays as the user left it.
- Anything destructive (delete note, delete account) goes through `ConfirmDialog`. Logout does not need one.
- Never fail silently: if a link cannot open, say so with a Toast.

---

## 6. Data model

### Models (immutable Dart classes, hand-written `fromJson` / `toJson`; no code generation)

| Model | Fields |
|---|---|
| `Dish` (from JSON asset) | `id` (slug `[a-z0-9-]+`, unique, **never changes**), `name`, `area` (city/area, e.g. "Padang"), `province`, `region` (`Region`), `category` (`DishCategory`), `description`, `ingredients` (1+), `flavors` (0+ strings), `spiceLevel` (int 0 to 5), `shelfLife` (text), `rating` (0 to 5, one decimal), `reviewCount` (int ≥ 0), `award` (String?, e.g. "Terenak di Dunia"), `featured` (bool), `image` (base file name, e.g. `rendang`), `mapPin` (`x`, `y`, each 0 to 1), `eateries` (1+). Computed at load, **not in JSON**: `searchKey`. |
| `Eatery` | `name`, `address`, `rating` (0 to 5), `opens` ("HH:mm"), `closes` ("HH:mm"), `closedDays` (list of ISO weekdays, 1 = Monday to 7 = Sunday). `opens == closes` means open 24 hours. |
| `Note` | `id`, `dishId`, `text` (1 to 500, trimmed), `createdAt`, `updatedAt` (UTC epoch milliseconds) |
| `FavoriteEntry` | `dishId`, `addedAt` (UTC epoch ms) |
| `Account` | `id`, `name` (2 to 60), `email` (stored lowercase), `domicile` (optional, max 60), `salt`, `passwordHash`, `createdAt` |
| `Session` | `userId`, `remember` |

`Region` = `sumatera, jawa, bali, sulawesi, kalimantan, papua`. `DishCategory` = `makananBerat, camilan, minuman, dessert`. Each enum carries its Indonesian label **in one place** (the strings file). `JSON` values for enums are fixed ASCII keys, never the display label.

**Example `assets/data/dishes.json` entry**
```json
{
  "id": "rendang",
  "name": "Rendang",
  "area": "Padang",
  "province": "Sumatera Barat",
  "region": "sumatera",
  "category": "makananBerat",
  "description": "Masakan Minangkabau dari daging sapi yang dimasak perlahan dalam santan dan rempah selama berjam-jam hingga bumbu meresap dan mengering. Pernah dinobatkan sebagai makanan terenak di dunia.",
  "ingredients": ["Daging sapi pilihan", "Santan kental kelapa tua", "Cabai merah & bawang", "Lengkuas, serai, daun kunyit"],
  "flavors": ["Gurih", "Pedas", "Kaya Rempah"],
  "spiceLevel": 4,
  "shelfLife": "Berminggu-minggu",
  "rating": 4.9,
  "reviewCount": 2310,
  "award": "Terenak di Dunia",
  "featured": true,
  "image": "rendang",
  "mapPin": { "x": 0.18, "y": 0.52 },
  "eateries": [
    { "name": "RM Sederhana", "address": "Jl. Juanda No. 12, Padang", "rating": 4.8, "opens": "09:00", "closes": "21:00", "closedDays": [] },
    { "name": "RM Simpang Raya", "address": "Jl. Proklamasi No. 4, Bukittinggi", "rating": 4.6, "opens": "09:00", "closes": "20:00", "closedDays": [] }
  ]
}
```
The sample values (names, addresses, ratings, review counts) come from the designs. **The real catalog content, and the real eateries, are ASK OWNER** (§9). The designs show only a handful of dishes and the counter "128 kuliner", so the data team must write the rest. Never invent ratings or addresses to fill gaps without telling the owner.

### Local storage keys (`SharedPreferencesWithCache`, one wrapper class `LocalStore`, the **only** code that touches the plugin)

| Key | Value | Notes |
|---|---|---|
| `schemaVersion` | int `1` | Check at startup. A future migration lives in `LocalStore.migrate()`. |
| `themeMode` | `"light"` / `"dark"` | Absent = follow the system. |
| `sidebar` | `"collapsed"` / `"expanded"` | Absent = default by width. |
| `accounts` | JSON list of `Account` | |
| `session` | JSON `Session` | Written **only** when "Ingat saya" is on. |
| `u.<userId>.favorites` | JSON list of `FavoriteEntry` | |
| `u.<userId>.notes` | JSON list of `Note` | |

**Rules**
- **The catalog is never stored.** It is an asset.
- **Single source of truth:** favorites and notes store **only `dishId`**. Name, photo, region, and category are looked up from the catalog at read time. **Never copy dish data into a note or favorite.** An unknown `dishId` must not crash anything (see Notes).
- **Defensive decode:** wrap every JSON decode in `try/catch`. A corrupt value is logged and treated as empty; it is **not** overwritten until the user makes a real change.
- **Write order:** update in-memory state first (the UI reacts at once), then persist **without blocking the UI** (`unawaited` with an explicit `catchError` that triggers the failure Toast). The plugin does not guarantee a write reaches disk before the call returns, so keep this data non-critical and never rely on read-after-write across app kills.
- **Per-account providers:** `favoritesProvider` and `notesProvider` **watch the current user id**. On sign-out or user change they rebuild from storage for the new user, so **one user's data can never leak into another's state**.
- **Passwords:** `passwordHash = base64(sha256(utf8('$salt:$password')))` with a random 16-byte salt per account (`Random.secure()`). Compare hashes in constant time. This is a local gate, not real security (§4).
- IDs for notes and accounts: `DateTime.now().microsecondsSinceEpoch.toRadixString(36)` plus 4 random base-36 characters. No `uuid` package.

### Time: everything the user sees is WIB (UTC+7)

WIB has **no daylight saving**, so a fixed `+7` is exact and needs no package. **Never use `DateTime.now().hour` directly and never call `.toLocal()` for display**: that uses the device timezone, which is wrong for a user outside WIB.

```dart
// core/time/wib_clock.dart
const Duration kWibOffset = Duration(hours: 7);

/// Wall-clock time in WIB. The value is flagged isUtc, but its fields
/// (year, month, day, hour, minute, weekday) ARE the WIB wall clock.
/// Read only those fields. Never compare it with a real UTC DateTime.
DateTime nowWib() => DateTime.now().toUtc().add(kWibOffset);

DateTime wibFromEpochMs(int utcMs) =>
    DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true).add(kWibOffset);
```

- Store timestamps as **UTC epoch milliseconds** (`DateTime.now().millisecondsSinceEpoch`), show them through `wibFromEpochMs`.
- All code gets "now" from **one injectable provider** (`final nowProvider = Provider<DateTime Function()>((_) => nowWib)`), so tests can fake the clock.

**Greeting by time of day (WIB)**

| WIB time | Greeting | Meaning |
|---|---|---|
| 04:00 to 10:59 | **Selamat pagi** | morning |
| 11:00 to 14:59 | **Selamat siang** | afternoon |
| 15:00 to 17:59 | **Selamat sore** | evening |
| 18:00 to 23:59 and 00:00 to 03:59 | **Selamat malam** | night and midnight |

The designs show "Selamat siang, Dita". Midnight uses "Selamat malam" (no separate "dini hari" greeting; changing it is a one-line edit in the constants, **ASK OWNER** if wanted).

```dart
enum DayPart { pagi, siang, sore, malam }

DayPart dayPartOf(DateTime wib) {
  final h = wib.hour;
  if (h >= 4 && h < 11) return DayPart.pagi;
  if (h >= 11 && h < 15) return DayPart.siang;
  if (h >= 15 && h < 18) return DayPart.sore;
  return DayPart.malam; // 18:00 to 03:59, midnight included
}

/// Time until the next greeting change. Boundaries are 04:00, 11:00, 15:00, 18:00 WIB.
Duration untilNextDayPart(DateTime wib) {
  const boundaries = [4, 11, 15, 18];
  for (final b in boundaries) {
    if (wib.hour < b) return DateTime.utc(wib.year, wib.month, wib.day, b).difference(wib);
  }
  return DateTime.utc(wib.year, wib.month, wib.day + 1, 4).difference(wib); // day + 1 overflows correctly
}
```

**Live updates (no polling).** `greetingProvider` computes the current `DayPart`, schedules **one** `Timer` for `untilNextDayPart(now) + 1 s`, and when it fires it updates the state and schedules the next one. It cancels the timer in `ref.onDispose`. It also listens to `AppLifecycleListener(onResume: ...)` and **recomputes on resume**, because timers do not run while the app is in the background. Only the greeting `Text` watches it (`select` the `DayPart`).

**First name:** the first whitespace-separated word of the account name. If the name is empty, show only "Selamat siang" (no trailing comma).

**Formatting helpers** (`core/format/id_format.dart`, no `intl`):
- `formatDateId(wib)` → "12 Mei 2025": day without leading zero, **full** month name from a 12-item table (Januari, Februari, Maret, April, Mei, Juni, Juli, Agustus, September, Oktober, November, Desember), 4-digit year.
- `formatThousandsId(2310)` → "2.310" (dot as the thousands separator).
- `formatRating(4.9)` → "4.9" (`toStringAsFixed(1)`; the design uses a dot decimal).
- `formatClockId("09:00")` → "09.00" (the design writes eatery times with a dot).

**Eatery open or closed (computed in WIB, pure function `eateryStatusAt(eatery, wib)`)**
- Minutes of day = `hour * 60 + minute`. Weekday = `wib.weekday` (1 = Monday).
- Normal hours (`opens < closes`): open if the day is not in `closedDays` and `opens <= now < closes`.
- **Overnight hours (`closes < opens`, for example 18:00 to 02:00):** open if (today is not closed and `now >= opens`) **or** (yesterday is not closed and `now < closes`). `closedDays` refers to the day the opening starts.
- `opens == closes` = always open.
- If closed, find the next opening: later today ("Tutup · buka 09.00"), else tomorrow ("Tutup · buka besok 09.00"), else the next open weekday ("Tutup · buka Senin 09.00"). Weekday names are Senin, Selasa, Rabu, Kamis, Jumat, Sabtu, Minggu.
- Limitation: every eatery is judged in **WIB**, even in WITA/WIT regions (Bali, Sulawesi, Papua), because the owner asked for WIB (§9).
- Refresh: a single `minuteTickProvider` (`StreamProvider.autoDispose`) emits at each minute boundary and is watched **only by the Detail eatery list**, so nothing ticks while the screen is closed.

### Search and filter rules
- `normalize(s)` = lowercase, trim, collapse repeated spaces. `searchKey = normalize('$name $area $province')`, built once at load.
- A dish matches when **every word of the query** is contained in its `searchKey` (case-insensitive, partial). The query is **plain text; never build a RegExp from it**. Search fields are **name and region of origin only** (not ingredients, not description).
- Category and region filters are exact matches, combined with the query using AND. `null` = "Semua".
- **Relevance order** (lower is better), then rating (high to low), then name (A to Z): 0 = name starts with the whole query · 1 = a word in the name starts with the first query word · 2 = name contains the query · 3 = only area or province matched. With an **empty query**, relevance order is **catalog order**.
- The whole search is one pure function `searchDishes(catalog, query, filter, sort)` in `features/search/search_logic.dart`. The results list, the result count, and the live count in Filter Lanjutan all call **this same function**. It runs on the UI isolate (the catalog is small) and is memoized by the provider on its inputs.
- Debounce the typed query by **300 ms** (a `Timer` in the notifier, cancelled on dispose). Filter taps apply immediately.

### Local repositories (no HTTP)

| Repository | Methods |
|---|---|
| `CatalogRepository` | `all`, `byId(id)` (in-memory, from the parsed asset) |
| `AccountRepository` | `register`, `signIn`, `signOut`, `restoreSession`, `updateProfile`, `deleteAccount` |
| `FavoritesRepository` | `entries(userId)`, `toggle(userId, dishId)` |
| `NotesRepository` | `all(userId)`, `add`, `update`, `delete` |

Screens never touch `LocalStore` directly: screens → providers → repositories → `LocalStore`.

---

## 7. Architecture, conventions, and performance

### Folder structure
```text
kulineria/
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   ├── data/dishes.json
│   ├── images/
│   │   ├── dishes/thumb/<id>.webp     # 480 px wide, aim <= 40 KB
│   │   ├── dishes/hero/<id>.webp      # 1080 px wide, aim <= 150 KB
│   │   └── map/indonesia.webp
│   └── fonts/                         # font files + their license files
├── lib/
│   ├── main.dart                      # bootstrap only (see below)
│   ├── app.dart                       # MaterialApp.router, themes, scroll behavior, text-scale clamp
│   ├── core/
│   │   ├── constants/                 # strings_id.dart, limits.dart (max lengths, popular searches)
│   │   ├── format/                    # id_format.dart
│   │   ├── layout/                    # breakpoints.dart, app_shell.dart, bottom_nav.dart, sidebar.dart, nav_insets.dart
│   │   ├── router/                    # app_router.dart (provider), routes.dart (typed paths), redirect logic
│   │   ├── theme/                     # app_tokens.dart, app_theme.dart, typography.dart, dimens.dart
│   │   └── time/                      # wib_clock.dart, day_part.dart, greeting_provider.dart, minute_tick.dart
│   ├── data/
│   │   ├── models/                    # dish.dart, eatery.dart, note.dart, favorite_entry.dart, account.dart, session.dart
│   │   ├── local/                     # local_store.dart (the ONLY plugin wrapper), catalog_source.dart
│   │   └── repositories/              # catalog, account, favorites, notes repositories
│   ├── features/
│   │   ├── auth/                      # login_screen.dart, register_screen.dart, auth_providers.dart
│   │   ├── home/                      # home_screen.dart, providers, widgets/ (dish_card, featured_dish_card)
│   │   ├── search/                    # search_screen.dart, search_logic.dart (pure), filter_sheet.dart, providers
│   │   ├── detail/                    # dish_detail_screen.dart, widgets/ (stat_card, eatery_card, origin_map_card)
│   │   ├── favorites/                 # favorites_screen.dart, providers
│   │   ├── notes/                     # notes_screen.dart, note_editor_sheet.dart, dish_picker_sheet.dart, widgets/note_card.dart
│   │   └── profile/                   # profile_screen.dart
│   └── shared/widgets/                # components from §5, used by more than one feature
├── test/                              # mirrors lib/
├── web/                               # index.html, manifest.json, favicon, icons
├── design/                            # UI kit HTML, the 8 screenshots, the proposal (do NOT ship)
└── kulineria.md                       # this file
```

### Bootstrap (`main.dart` does only this, in this order)
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled: $error'); // never rethrow, never crash silently
    return true;
  };
  if (kReleaseMode) ErrorWidget.builder = (details) => const FriendlyErrorBox(); // no red/grey error screen
  final store = await LocalStore.createOrFallback(); // never throws; falls back to memory
  final catalog = await CatalogSource.load();        // parsed once via compute(); skips bad entries
  runApp(ProviderScope(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      catalogProvider.overrideWithValue(catalog),
    ],
    child: const KulineriaApp(),
  ));
}
```
Nothing else runs before the first frame. If `LocalStore` falls back to memory (for example, browser storage is blocked), show the Toast "Penyimpanan dinonaktifkan. Data tidak akan tersimpan." once, and keep working.

### State and navigation conventions
- **Riverpod:** `Provider` for derived data (cached, never computed in `build`), `NotifierProvider` for state with actions, `StreamProvider.autoDispose` for timers. `ref.watch` in `build`, `ref.read` in callbacks, `ref.listen` for side effects (toasts, navigation). **Never `ref.read` inside `build` for something the UI shows.** Never pass `BuildContext` into providers or repositories.
- `catalogProvider`, `localStoreProvider`, session, favorites, notes, theme: **not** `autoDispose`. Screen-scoped state (minute tick, a sheet's draft filter): `autoDispose`.
- **go_router:** create the `GoRouter` **once** inside a provider that stays alive (never inside `build`, or every rebuild resets navigation). Use `StatefulShellRoute.indexedStack` with 4 branches (Beranda, Cari, Favorit, Catatan). `/dish/:id` and `/profile` are **top-level routes with `parentNavigatorKey: rootNavigatorKey`** (full page, no bottom nav). Tabs change with `context.go`; Detail and Profile open with `context.push`, so Back returns to the same tab, same scroll position.
- **Redirect** is synchronous and cheap, driven by `refreshListenable` on the session:
  ```dart
  String? redirect(Ref ref, GoRouterState state) {
    final signedIn = ref.read(sessionProvider) != null;
    final loc = state.matchedLocation;
    final isAuth = loc == '/login' || loc == '/register';
    if (!signedIn && !isAuth) return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
    if (signedIn && isAuth) return safeFrom(state.uri.queryParameters['from']) ?? '/';
    return null;
  }
  ```
  `safeFrom` accepts only a string that starts with exactly one `/` and matches a known route.
- Typed path helpers in `routes.dart` (`AppRoutes.dish(id)`), no string literals scattered in widgets.

### Web setup (one `AppScrollBehavior`, set on `MaterialApp.router`)
```dart
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch, PointerDeviceKind.mouse,
        PointerDeviceKind.stylus, PointerDeviceKind.trackpad,
      };
}
```
Without this, **horizontal chip rows cannot be dragged with a mouse** on web and desktop. Other web rules:
- `web/index.html`: `<html lang="id">`, title "Kulineria", the viewport meta tag, theme color `#D9480F`, and a tiny inline CSS splash (brand color and "Kulineria" text) so the first paint happens before the Flutter engine finishes loading.
- **URL strategy: the default hash strategy (`/#/search`).** It works on any static host with no rewrite rules. Switch to the path strategy only after the owner picks a host that supports an `index.html` fallback (§9).
- `localStorage` belongs to an origin (host **and port**). `flutter run -d chrome` uses a random port, so data seems to "vanish" between runs. **Always run with `--web-port=5000`.**
- The renderer is Flutter's default CanvasKit. Do not use `--web-renderer`. Do not import `dart:html`.
- Offline caching of the web app itself (PWA) is **not** a requirement. Favorites and notes work offline because they are local; the page still has to load once.
- Browser Back and Forward work (go_router). Reloading `/#/dish/rendang` works. A session without "Ingat saya" ends on reload (documented, expected).

### Images (`DishImage`, the only way to show a dish photo)
- **Bundled `Image.asset` only.** Never `Image.network`. Two sizes per dish: **thumb** (480 px wide) for grid, rows, pickers, note thumbnails; **hero** (1080 px wide) for the featured card and Detail. WebP.
- **Decode at display size.** The parent passes `cacheWidth` (logical width × device pixel ratio, rounded, max 1200). This keeps decoded bitmaps small and is the single biggest memory and jank saver.
  ```dart
  Image.asset(path,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => const DishImageFallback()); // surface bg + utensils icon
  ```
- Compute `cacheWidth` **once per grid or list** (one `LayoutBuilder` at the column root), not per item.
- After the first frame, `precacheImage` **only** the featured hero. No other precaching.
- Do not tune `ImageCache` sizes unless profiling shows a problem.
- Image budget: total image assets about 20 MB or less. If the real set is bigger, ask before shipping.

### Performance and stability rules (mandatory; these are acceptance criteria for F12)

**Targets** (measure in `--profile` mode on a mid-range Android phone and in Chrome on a laptop; debug mode is not a measurement):
- Cold start to the first usable frame: **2.5 s or less** on the phone.
- Scrolling the Beranda grid and the Cari list: **no visible jank**; average build and raster time each **8 ms or less**; no frame over 16 ms during normal scrolling (a few during the first image decodes are tolerable).
- Tab switch: **100 ms or less**. Search results update within one frame after the 300 ms debounce. The Filter sheet's live count updates within one frame.
- Memory is flat: no steady growth after 3 minutes of scrolling and tab switching.
- Stability: **zero** uncaught exceptions and **zero** "RenderFlex overflowed" messages across the manual checklist (§11), including at 320 dp width and 1.3 text scale.

**Rules**
1. **`const` everywhere it is possible.** Split big `build` methods into **small widget classes** (not helper methods that return widgets), so Flutter can skip unchanged subtrees.
2. **Lists and grids are lazy:** `ListView.builder`, `SliverList`, `SliverGrid`. Never a `Column` of N items inside a scroll view. **Never `shrinkWrap: true`** on a list or grid. One `CustomScrollView` per page, no nested vertical scrollers. Give list items a `ValueKey(dish.id)`.
3. **Rebuild only what changed.** Use `select` (the favorite heart watches one boolean, the greeting watches one `DayPart`). A heart tap must not rebuild the grid. Use `MediaQuery.sizeOf`, `MediaQuery.viewInsetsOf`, `MediaQuery.paddingOf`, **never `MediaQuery.of(context)`** (it rebuilds on every keyboard animation frame).
4. **No heavy work in `build`.** Sorting, filtering, JSON decoding, and string normalization happen in providers or at load time, never in `build` or in an item builder.
5. **No expensive effects.** No `BackdropFilter`, `ShaderMask`, `Opacity` widget, `ClipRRect` with `Clip.antiAliasWithSaveLayer`, or `saveLayer`-triggering widgets over images or inside lists. Fade by color alpha. Shadows only on the nav, sheets, and dialogs (blur 16 or less), not on every card. No blur on the nav pill.
6. **Animations are small and local:** `AnimatedBuilder` with a `child`, `TweenAnimationBuilder` on one widget, `AnimatedContainer` on small boxes. Nothing animates a whole list. Page transitions are the cheap defaults (§5). Tabs switch with no animation.
7. **Lifecycle discipline.** Every `TextEditingController`, `FocusNode`, `ScrollController`, `Timer`, `StreamSubscription`, `AppLifecycleListener`, and `AnimationController` is created in `initState` and **disposed in `dispose()`**. After every `await`, check `context.mounted` (or `mounted`) before touching `context` or calling `setState`. Every `Timer` is cancelled.
8. **No unhandled futures.** Fire-and-forget calls use `unawaited(...)` **with** a `catchError`. Storage and `url_launcher` calls are wrapped in `try/catch`. The user sees a Toast on failure; the app does not crash.
9. **No network, no plugin surprises.** The app makes no HTTP calls. `url_launcher` opens external links only after a user tap.
10. **Startup stays light** (see Bootstrap). Fonts are bundled, so text never flashes in a fallback font.
11. **Null safety discipline.** No `dynamic`, no `!` without a one-line reason, no `late` except for objects created in `initState`. Use exhaustive `switch` expressions on enums **without a default**, so the analyzer flags a missing case.
12. **Defensive data.** Bad catalog entries are skipped (and fail the catalog test). Unknown `dishId` in a note or favorite renders a fallback. A corrupt storage value is treated as empty.
13. **Text overflow is a bug.** Every `Text` inside a `Row` is in `Expanded` / `Flexible` with `maxLines` and `overflow: TextOverflow.ellipsis` (except where a design wraps on purpose, like the stat card value). Chip rows scroll horizontally. Test at 320 dp and 1.3 text scale.
14. **Keyboard.** Hide the floating nav while the keyboard is open. Inputs scroll into view. Do not rebuild list pages on `viewInsets` changes (read insets only in small widgets).
15. **One tap, one effect.** Disable a button while its async action runs (sign in, sign up, delete). Debounce nothing except the search query.

**How to check** (Phase 7): run `flutter run --profile`, open DevTools → Performance, scroll Beranda and Cari for 30 seconds, tab-switch 20 times, open and close 20 Detail pages, then check the frame chart, the memory chart, and the console. Use the performance overlay (`showPerformanceOverlay`) in a local, uncommitted change if needed.

### Coding rules
- **Language:** Dart with **sound null safety**. Code, identifiers, and comments in **English**. User-visible text only from `strings_id.dart`.
- **Analyzer:** `flutter analyze` must report **zero issues**. Do not silence lints with `// ignore:` to get a green run. `analysis_options.yaml`:
  ```yaml
  include: package:flutter_lints/flutter.yaml
  analyzer:
    language:
      strict-casts: true
      strict-inference: true
      strict-raw-types: true
  linter:
    rules:
      - always_declare_return_types
      - avoid_dynamic_calls
      - avoid_print
      - cancel_subscriptions
      - close_sinks
      - prefer_const_constructors
      - prefer_const_declarations
      - prefer_final_locals
      - unawaited_futures
      - use_build_context_synchronously
  ```
- **Separation:** screens → providers → repositories → `LocalStore`. Pure logic (search, greeting, eatery status, formatting, validation) lives in plain functions in `*_logic.dart` / `core/` files with **unit tests**. Widgets contain layout only.
- **Reuse components:** build `DishCard`, `DishRow`, `FavoriteButton`, `EmptyState`, `AppButton` once and reuse them. Do not copy-paste UI.
- **Naming:** files `snake_case.dart`; one public widget or class per file; screens `*_screen.dart`; providers in `*_providers.dart`. A file passing about **300 lines** is split.
- **No dead code, no commented-out code, no TODO spam, no `print`, no unused packages, no unused assets.**
- **Do not edit generated or platform files** (`.dart_tool/`, `build/`, `GeneratedPluginRegistrant`, `*.g.dart`) except `AndroidManifest.xml`, `Info.plist`, and `web/` files when a task requires it. Never run `flutter create` over an existing project. Never run `flutter pub upgrade` without being asked.
- **Responsive:** no fixed-pixel page layouts. Page structure follows the breakpoints in §5.
- **Secrets:** there are none (no backend). Do not add API keys.

### Tests (required, they gate each phase)
| Area | What to test |
|---|---|
| WIB time | `dayPartOf` at 03:59, 04:00, 10:59, 11:00, 14:59, 15:00, 17:59, 18:00, 23:59, 00:00; `untilNextDayPart` across the 18:00 → 04:00 day rollover and at month end; `wibFromEpochMs` (for example 2026-12-09 17:30 UTC → 2026-12-10 00:30 WIB). The result must **not** depend on the machine's timezone (run once with `TZ=Asia/Tokyo` and once with `TZ=UTC`). |
| Formatting | `formatDateId`, `formatThousandsId`, `formatRating`, `formatClockId` |
| Search | "sate" returns exactly the sate dishes; multi-word; region-only match; AND with filters; ranking order; sort options; empty query; filter combinations; characters like `(` `*` `\` in the query do not throw |
| Eatery status | normal hours, boundaries (exactly open, exactly close), overnight hours, `closedDays`, next-open labels, 24 hours |
| Catalog integrity | ids unique and slug-shaped; enums valid; `spiceLevel` 0 to 5; `rating` 0 to 5; at least 1 ingredient and 1 eatery; `mapPin` within 0 to 1; **every `image` has both a thumb and a hero file listed in `pubspec.yaml`**; every dish has exactly one of the 6 regions |
| Account | register, duplicate email (case-insensitive), wrong password, remember-me on/off, update profile, **delete account removes its favorites and notes**, password never stored in plain text |
| Isolation | two accounts on one device never see each other's favorites or notes; sign-out clears in-memory state |
| Storage | corrupt JSON is tolerated; storage failure triggers the failure path, not a crash |
| Router | signed-out redirect with `from`; signed-in visit to `/login` redirects; unsafe `from` is ignored; unknown dish id shows the empty state |
| Widgets | greeting text for a faked WIB clock (four times of day); `FavoriteButton` rebuilds only itself; Filter sheet count; Profile save disabled until changed |

---

## 8. Commands

```bash
# setup (once)
flutter pub get

# every change
flutter analyze                         # must show: No issues found
dart format --set-exit-if-changed .     # must pass
flutter test                            # must pass

# run
flutter run -d chrome --web-port=5000   # fixed port keeps localStorage between runs
flutter run -d <android-device-id>      # list devices: flutter devices

# measure performance (never in debug)
flutter run --profile -d <device-id>

# build
flutter build web --release             # output: build/web/
flutter build apk --release
flutter build appbundle --release

# check the web build locally (hash URLs need no rewrite rules)
python3 -m http.server 8080 -d build/web
```

---

## 9. Open decisions (defaults the agent must follow until told otherwise)

### Conflicts between sources and how this guide resolves them

| # | Conflict | Decision | Why |
|---|---|---|---|
| 1 | **Palette.** The UI kit defines walnut `#724319` (light primary) and flame `#DE602A` (dark primary). The screenshots and the proposal mockups use **`#D9480F`** (light) and **`#FF8A4C`** (dark), with a neutral stone background. | Follow the **screenshots** (measured pixel values, §5). Keep the **kit's token names and structure**. | The screens are the actual design, and two of three sources agree. Swapping to the kit palette is a change in `app_tokens.dart` only. **ASK OWNER** to confirm. |
| 2 | **Typeface.** The kit says Bricolage Grotesque + DM Sans. The screenshots look like a different, rounder, slightly irregular face (resembles Averia Sans Libre; **unconfirmed**). | Use the **kit's fonts** for now. | Only the kit names fonts. One-file change once the owner gives the real name. **ASK OWNER.** |
| 3 | **Text on primary.** Screenshot 04 shows **white** text on `#FF8A4C` (about 2.3:1, fails WCAG AA). Light mode white on `#D9480F` is about 4.3:1 (borderline for small text). | Build **as designed** (white). Flagged in §5. | A silent change would diverge from the approved design. If approved, setting dark `onHi` to `#141110` (about 8:1) is a one-token fix. **ASK OWNER.** |
| 4 | **Platform scope.** The proposal says platform = mobile only (Bab 1.4 a, Bab 1.3). The owner now wants a **desktop web version**. | Include web and a desktop layout (F11). | Owner request. **The proposal text (Ruang Lingkup, Output, Bab 3) should be updated to mention web.** Also note the schedule: web, auth, profile, and dark mode are **not** in the proposal's 4 sprints. |
| 5 | **Auth vs "no backend".** The proposal and mockups show Sign In, Sign Up, **Google sign-in**, **Lupa kata sandi?**, **Hapus akun**, and profile management, but the proposal also says everything is stored locally and the budget is Rp 0. | **Local accounts** (F1, F9). **Hide** Google sign-in and "Lupa kata sandi?" (they cannot work without a server). Delete account is local. | Showing a dead button is a faked feature. **ASK OWNER**: approve a backend (for example Firebase Auth) or accept local-only. |
| 6 | **Filter trigger.** The sheet (screenshot 08) opens over Cari, but screenshot 02 has **no filter button**. | Add a `sliders-horizontal` button beside the search field on Cari (and the Beranda pill icon already opens it). | The sheet has to open from somewhere. **ASK OWNER** if another trigger is preferred. |
| 7 | **Navigation.** The kit's sample nav ("Home, Explore, Saved, Profile", "Liked", a floating "+" button, top navbar) is a demo of components, not the app's navigation. | Use the designs' 4 tabs: **Beranda, Cari, Favorit, Catatan**. No FAB. Profile via the header/sidebar. | The screens are the source of truth for navigation. |
| 8 | **Button shape.** The kit and the auth/profile mockups use pill buttons; the 8 newer screens use **radius 12**. | Radius 12 everywhere. | Newer screens win; consistent look. |
| 9 | **Profile has no entry point** in the designs (4 tabs only), but the proposal requires profile management. | Avatar button in the Beranda header (phone), Profil item in the sidebar (desktop). | Smallest change to the approved screens. **ASK OWNER.** |
| 10 | **Notes entry.** The Catatan tab has a free "Tulis catatan baru..." input, but the proposal says a note belongs to **one specific dish**. | A note **requires** a dish; sending opens a dish picker. | Keeps the data model consistent with the proposal. |
| 11 | **Extra tech in the proposal's literature review** (LBS, GIS, Google Maps API, Euclidean distance, A*, SAW, K-NN). | **Not features.** Out of scope (§3). | The proposal's scope (Bab 1.4, Tabel 3.1) lists none of them. The map card is a static image plus an external link. |
| 12 | **Designs not in the proposal's functional table:** dark mode, share button, rating and review count, eatery recommendations, sort menus. | Built as **display-only or small local features** (F8, F10); sort options inferred (§5). | They are in the approved screens. |

### Defaults table

| Topic | Default |
|---|---|
| **Accounts** | Local, multiple per device, data namespaced per account (§6). Honest "not secure" note in the README. |
| **Ingat saya** | On = session saved; off = session in memory only (ends on restart or reload). |
| **Catalog** | Bundled JSON, read-only, parsed once at startup. Content and eateries come from the owner (**ASK OWNER**: who writes the 128 entries; start with a sample set of at least 12 so every screen can be built and tested). |
| **Dish photos** | Bundled WebP (thumb + hero). **ASK OWNER: where the photos come from and their license**; the screenshots look like stock photos that cannot be shipped without rights. |
| **Regions** | Exactly six (§3). **ASK OWNER** if Nusa Tenggara and Maluku should be added. |
| **Ratings, review counts, eateries** | Static catalog data, display only. No user reviews. |
| **Greeting** | By WIB hour: pagi 04:00 to 10:59, siang 11:00 to 14:59, sore 15:00 to 17:59, malam 18:00 to 03:59. Midnight = "Selamat malam". |
| **Time zone** | **WIB (UTC+7) for everything displayed** (greeting, note dates, eatery open status). Eateries in WITA/WIT are judged in WIB too. **ASK OWNER** if per-region time zones are wanted. |
| **Kuliner Pilihan** | One card: the first `featured` dish in catalog order. "Lihat semua" opens Cari with everything. **ASK OWNER** if "Lihat semua" should show only featured dishes. |
| **Home category chips** | Filter the Home grid only; not shared with Cari. |
| **Search** | Name + region of origin only, all words must match, relevance ranking (§6). Sort: Relevansi, Nama (A-Z), Rating tertinggi. |
| **Filter** | One value per group, "Semua" = none; sheet edits a draft; live count includes the query. |
| **Favorites sort** | Terbaru (default), Terlama, Nama (A-Z). Category chips only for categories that have favorites. |
| **Share** | Copies text to the clipboard (no `share_plus`). |
| **Maps** | Static Indonesia map image with a pin; "Buka peta" and eatery taps open a Google Maps **search URL** externally (no API key, no SDK). |
| **Favorited heart** | Stroked `hi` heart, as designed. (A filled heart would be clearer for color-blind users; **ASK OWNER**.) |
| **Detail and Profile on desktop** | Full page without the sidebar, with a top bar. |
| **Sidebar** | Collapsed 72 in `medium`, expanded 240 in `expanded`; saved choice wins. |
| **URL strategy (web)** | Hash. Path strategy only after the host supports an `index.html` fallback. |
| **Web hosting** | **ASK OWNER.** Until decided, the web build is only verified locally (§8). |
| **Terms / privacy text** | **ASK OWNER** for the text. Until then, the words are not links. |
| **App identity** | **ASK OWNER**: application ID / bundle ID (for example `id.ac.mdp.kulineria`), app icon, and store name. Do not ship with the `com.example` placeholder. |
| **Storage failure** | Fall back to in-memory storage plus a one-time Toast. |
| **Text scale** | Clamped to 1.3. |
| **State library** | Riverpod without code generation. Changing it needs approval. |

If a decision here changes, the team updates this table. **Do not silently deviate.**

---

## 10. Build order (follow the phases)

Rough mapping to the proposal's sprints: Phase 1 to 2 ≈ Sprint 1 to 2, Phase 3 to 5 ≈ Sprint 2 to 3, Phase 6 to 8 ≈ Sprint 4 (testing and polish). Auth, profile, dark mode, and web are additions to the proposal (§9, conflict 4), so plan time for them.

1. **Phase 1: Foundation.** `flutter create` (org: **ASK OWNER**; platforms `android,ios,web`), `pubspec.yaml` (dependencies, assets, bundled fonts), `analysis_options.yaml`, **design tokens for both themes**, `strings_id.dart`, **WIB time and format helpers with their tests**, `LocalStore` (with fallback), `AppShell` with `BottomNav` and `Sidebar` (placeholder tabs), router with the sign-in guard, error handling in `main.dart`, `web/index.html` splash, `AppScrollBehavior`, and the base components (`AppButton`, `RoundIconButton`, chips, `AppSearchField`, `EmptyState`, `Toast`, `ConfirmDialog`, `AdaptiveSheet`, `DishImage`).
2. **Phase 2: Account (F1, F9).** Models, `AccountRepository`, hashing, Login, Register, session restore, route guard, Profile screen (edit, logout, delete). Tests for account and isolation.
3. **Phase 3: Catalog, Home, Detail (F2, F3, F8).** JSON schema, sample data (12+ dishes) and assets, `CatalogSource`, the **catalog integrity test**, Home (greeting, chips, featured, grid), Detail (all sections, notes input, share, maps links, eatery status).
4. **Phase 4: Search and Filter (F4, F5).** `searchDishes` with tests, Search screen, Filter Lanjutan sheet, sort, popular searches, empty state.
5. **Phase 5: Favorites and Notes (F6, F7).** Repositories, per-account providers, Favorit screen, Catatan screen, note editor, dish picker, Detail notes list.
6. **Phase 6: Theme and responsive web (F10, F11).** Theme toggle and persistence, desktop layouts for every screen, sheet-to-dialog behavior, keyboard and mouse behavior, hover and focus states.
7. **Phase 7: Performance and stability pass (F12).** Profile-mode runs on a phone and in Chrome (§7 "How to check"), fix every jank source and overflow, run the full checklist at 320 dp, 390 dp, 768 dp, 1280 dp, and 1.3 text scale, light and dark.
8. **Phase 8: Release.** Application ID, icons, Android signing, release builds, optional web hosting, README (how to run, known limits, the "local accounts are not secure" note).

Do not start a later phase before the earlier one passes `flutter analyze` and `flutter test` with zero issues.

---

## 11. Definition of done (per feature)

- [ ] Matches the acceptance criteria in §3 and the screen specs in §5
- [ ] Looks like the designs at phone width, in **light and dark**; tokens only, no hard-coded colors, sizes, or strings
- [ ] Works at 320, 390, 768, 1280 dp and at 1.3 text scale with **no overflow**
- [ ] Loading, empty, and error states handled; destructive actions confirmed
- [ ] No uncaught exception; storage and link failures show a Toast
- [ ] Keyboard and mouse work on web and desktop (Tab, Enter, Esc, visible focus, drag scroll)
- [ ] `flutter analyze` shows **no issues**, `dart format` is clean, `flutter test` passes
- [ ] No `dynamic`, no unexplained `!`, no `print`, no `// ignore:`
- [ ] Follows the performance rules in §7 (no `shrinkWrap` lists, `select` used, controllers disposed, `mounted` checked)
- [ ] No out-of-scope code or packages introduced

### Manual test checklist (Phase 7 and 8)

**Account**
- [ ] First launch with no account opens Login; "Daftar sekarang" opens Register and back
- [ ] Register with a valid name, email, password (8+), terms checked: signs in and lands on Beranda
- [ ] Register is blocked without the terms checkbox, with a short password, with a bad email, and with an email that already exists (also with different letter case)
- [ ] Login with wrong password shows one generic message; correct password works; Enter key submits
- [ ] "Ingat saya" on: close and reopen the app (or reload the page): still signed in. Off: signed out after restart or reload
- [ ] Signed out, typing `/#/favorites` redirects to Login and returns to Favorit after sign-in
- [ ] Two accounts on one device: each sees only their own favorites and notes
- [ ] Profile: save is disabled until valid and changed; name change updates the greeting and avatar at once; duplicate email is rejected
- [ ] Keluar dari akun signs out and keeps the data; signing back in shows it again
- [ ] Hapus akun asks for confirmation, then removes the account, favorites, and notes; registering again with the same email starts empty

**WIB greeting and time**
- [ ] The greeting matches the table in §6 at 03:59, 04:00, 10:59, 11:00, 14:59, 15:00, 17:59, 18:00, 23:59, and 00:00 **WIB** (change the device clock to test)
- [ ] Set the device timezone to Asia/Tokyo, then Europe/London, then Asia/Makassar: the greeting follows **WIB**, not the device zone
- [ ] Keep Beranda open across a boundary (for example 10:59 → 11:00): the greeting changes on its own, without leaving the screen
- [ ] Background the app across a boundary and return: the greeting is correct
- [ ] Note dates are shown in WIB (a note created at 23:30 WIB shows that day, not the next)
- [ ] Eatery status: "Buka sekarang" inside hours, "Tutup · buka 09.00" before opening, "Tutup · buka besok ..." after closing, closed days handled, overnight hours handled; it updates while the Detail screen stays open

**Home, Search, Filter**
- [ ] Beranda shows greeting, title, theme and profile buttons (phone), search pill, chips, featured card, grid with the correct count
- [ ] Category chips filter the grid and update the count; an empty category shows the inline empty state
- [ ] The search pill opens Cari with the keyboard; the sliders icon opens Filter Lanjutan
- [ ] Search "sate" shows only sate dishes; "padang" matches by region too; "sate madura" (two words) works; an unknown word shows the empty state; `(` or `*` typed in the box does not crash
- [ ] Result count text matches the three cases (query, filters only, none)
- [ ] Kategori and Wilayah chips combine with the query; sort changes the order; "Pencarian populer" chips set the query
- [ ] Filter sheet: the live count matches what Terapkan Filter then shows; closing without applying discards the draft; "Atur ulang" resets the draft; "Reset" resets and applies
- [ ] Search text, filters, and sort survive a tab switch

**Detail, Favorites, Notes**
- [ ] Detail shows every section; the back button returns to the same scroll position; opening `/#/dish/<id>` directly and pressing Back goes to Beranda
- [ ] Unknown dish id shows "Kuliner tidak ditemukan"
- [ ] Favorite toggles from the grid, featured card, Cari row, Detail, and Favorit list, and **every place stays in sync**
- [ ] Favorit: count, sort (3 options), category chips with counts, fallback to Semua when the last item of the selected category is removed, empty state, footnote
- [ ] Favorites and notes survive an app restart and a page reload, and work with the network off
- [ ] Notes: add from Detail; add from Catatan through the picker; edit; delete with confirmation; cancel the picker keeps the typed text; 500-character limit; empty text cannot be sent
- [ ] A note whose dish no longer exists in the catalog still renders
- [ ] Share copies the text and shows the Toast; "Buka peta" and eatery taps open the maps site; a blocked link shows a Toast

**Theme and layout**
- [ ] Theme toggle switches light and dark, the choice survives restart, first launch follows the system
- [ ] Phone: floating nav hides while the keyboard is open; the last list item is never hidden behind the nav
- [ ] 600 dp and up: sidebar appears (collapsed at 600 to 1023, expanded from 1024), the toggle and saved choice work; grid columns are 2, 3, 4 by content width; sheets become dialogs; Esc closes them
- [ ] Web: horizontal chip rows drag with the mouse; Tab reaches every control with a visible ring; browser Back and Forward work; reload keeps the route
- [ ] Browser storage blocked (private mode, or storage disabled): the app still runs and shows the one-time storage Toast

**Performance and stability** (profile mode)
- [ ] Beranda grid and Cari list scroll without visible jank on a mid-range Android phone and in Chrome
- [ ] Cold start meets the target; memory is flat after 3 minutes of use
- [ ] 20 tab switches and 20 Detail open/close cycles leave no leaks (controllers disposed, no console errors)
- [ ] Zero "RenderFlex overflowed" and zero uncaught exception messages in the console during the whole checklist
- [ ] Release APK installs and runs; release web build runs from a static server

---

## 12. Agent behavior rules

1. **Stay in scope.** Build only what §3 lists. When unsure whether something is in scope, assume it is **not** and ask.
2. **No surprise dependencies, no surprise architecture changes.** The dependency list in §2 is the whole list.
3. **Follow the screens, the route table, the layout rules, and the tokens.** Do not rename routes, add screens, or change flows. Do not invent colors, fonts, radii, or component styles.
4. **Keep it simple**, except for the performance and stability rules in §7, which are mandatory.
5. **Do not build backlog items.** No backend, Google sign-in, password reset, real maps, reviews, or recommendations. Do not scaffold or stub them either.
6. **Be honest about gaps.** If something can't be done within scope (or a design shows something that needs a server), say so instead of faking it. Never show a button that does nothing.
7. **Change only what was asked.** When fixing a bug or building one feature, don't refactor unrelated files.
8. **After every change** run `flutter analyze`, `dart format`, and `flutter test`. Fix the cause; never silence a lint or delete a failing test to get green.
9. **Report at the end of each task:** what changed, which files, how to run or verify it (including the checklist items covered), and anything that needs a decision.
10. **Never delete or overwrite** user data, the data schema, or user-facing strings in bulk without confirmation. If the storage schema changes, bump `schemaVersion` and write a migration.
11. **Ask the owner** about anything marked "ASK OWNER" or listed in §9 before building around it.
12. **Time is WIB.** Never read the device's local hour or call `.toLocal()` for anything shown to the user.
13. **The sources are style and requirements, not feature lists.** The UI kit and the screenshots define how things look; the proposal defines what the app does. If they disagree, use the table in §9 and ask.
