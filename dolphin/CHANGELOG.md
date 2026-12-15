# Dolphin Connect apps — changelog

Versions follow SemVer (`dolphin/version.txt`; owner decision D3). Customer x64, customer x86 and technician x64 are
released together. Each entry has a short Persian note for customers.

## 2.4.1 — ۲۴ آذر ۱۴۰۵ (2026-12-15) — «ارائه دمو» starts at once and connects (owner, 2026-12-13; portal ADR-0020)

Customer apps (x64) and the technician app (the x86 customer app has no demo and changes only in its version). Test build run 49509445622 succeeded; **not run on two PCs before release** (owner asked to go live). Checked: the std-only Rust tests of
`src/dolphin_demo_core.rs` (13), `cargo check --features flutter`, the Python tests (280), the Flutter tests under
`test/dolphin/demo_test.dart` and `test/dolphin/tech_ui`.

- Customer: the «دیدن» / «نه» prompt is no longer shown. When the technician starts «ارائه دمو», the PC starts its demo
  window and connects back at once (it still refuses on Windows 7/8, while paused, and during a Safe Mode restart). The
  first connection is consented to as before; the demo is still view only and has «پایان دمو».
- Technician: the wording says the demo starts («دمو شروع می‌شود…», «دمو شروع شد»), not that the customer is asked.
- The prompt's code stays, unreached.
- Customer: the demo window's «اتصال به رایانه‌ی کارشناس برقرار نشد» / «دمو تمام شد» box paints its own light ground; on a dark
  Windows theme its dark text was invisible on the dark dialog (owner's screenshot, 2026-12-15).
- **The demo's connect-back works now (the real bug).** The customer's demo window waited 18 s for a key exchange that
  our hbbs (rustdesk-server OSS 1.1.16) never sends on its TCP port and then failed with «Failed to secure tcp: deadline
  has elapsed» (owner's logs, 2026-12-15; the technician's PC never got a request). Upstream asks for that exchange for
  a connection with a switch code, which is what the demo's connect-back is; now only a token (Pro) asks. The switch
  code is a hash of the one-time uuid and the uuid only travels over the encrypted peer connection, so nothing secret
  goes in the clear. Checked: local hbbs 1.1.16 sends nothing for 6 s after a TCP connect; the rule's test; `cargo check`.
  **Not run end to end on two PCs.**

Persian: «ارائه دمو بدون پرسیدن از مشتری و بلافاصله شروع می‌شود.»

## 2.4.0 — ۱۶ آذر ۱۴۰۵ (2026-12-07)

All three apps. A design pass (portal `docs/design/DESIGN.md`) and the owner's button layout. No change to connection,
consent or the server protocol is intended. Checked with the Dart tests under `test/dolphin`; **not run on a real PC
before release**.

- Technician: one header height, aligned columns and cards, and a switch that is off looks off.
- Technician and customer x64: every button has an icon with its words. Rows of three or more small buttons are icons
  only, with the words on hover.
- Also carries the 2.3.0 customer change below (the heartbeat reports a closed window) to the customer apps.

Persian: «ظاهر برنامه مرتب‌تر شد و دکمه‌ها نماد دارند.»

## 2.3.0 — technician only (2026-12-01, portal ADR-0019); customer apps stay on 2.2.1

The owner tried the test build 2.3.0-dev.56 and asked for the technician app alone on the portal. Built again from the
same app code as exactly 2.3.0 and published as `ghcr.io/…/dolphin-connect-client-files:technician-2.3.0` (source:
git tag `technician-v2.3.0`). No GitHub release. The customer change below ships with a later release of all three,
which must be numbered above 2.3.0.

Owner's report on the technician app (2026-11-30). Needs portal 2.6.0 for the new lists. Checked: Dart analysis, the
Flutter tests under `test/dolphin`, Python tests, `dolphin_system_core.rs` tests, `cargo check --features flutter`.
Not built into an exe, not run on a PC; the x86 build was not compiled here.

- Technician: «همه‌ی برچسب‌ها» / «همه‌ی سازمان‌ها» now work, and both menus offer every choice while a filter is on.
  «برداشتن فیلترها» clears the search too.
- Technician: «افزودن رایانه» on an organization, and «تازه باز شده» on «رایانه‌ها» with «افزودن به سازمان».
- Technician: «اخیر و علاقه‌مندی» is the signed-in account's own (from the portal) and refreshes with the list. It was
  this Windows profile's session history, read once at sign-in. Offline it shows the cached favourites only.
- Technician: «اشتراک متوقف» and «برنامه بسته است» have their own status mark instead of green or «خاموش».
- **Customer apps (x64 and x86):** the heartbeat reports `dolphin_window` "closed" while an installed app would refuse a
  connection because its window is not open.
  Persian: «وضعیت «در دسترس» رایانه‌ها دقیق‌تر شد.»

## 2.2.1 — ۲۵ آبان ۱۴۰۵ (2026-11-16)

Technician fixes; the owner tried the test build 2.2.1-dev.54 (run 43841617956) on a PC and approved the release. The
customer apps have no change of their own and move to 2.2.1 with it (a release carries all three, ADR-0017). Goes with
portal 2.5.1 («سازمان تازه» needs it).

Owner's report on the technician app 2.2.0. Checked here: the Dart analysis, all Flutter tests under `test/dolphin`
(599), previews 110 and 121–128 looked at. Not built into an exe, not run on a PC.

- **«سازمان تازه»** in «سازمان‌ها» (admins only; the portal refuses anyone else): the web form's fields, the username
  follows the dealer code, «ساختن رمز» (12 characters without look-alikes, as the web) and «کپی رمز». Needs the portal's
  new `POST /api/app/v1/organizations` (next portal release).
- **The PC list refreshes**: by itself every 30 s while the portal answers (as the web's «رایانه‌ها»), also the open PC
  card; when coming back to «رایانه‌ها» and after a session window closes. A «تازه کردن» button beside فهرست / کاشی, and
  F5 / Ctrl+R refresh the section on screen. A refresh re-reads the pages already shown and swaps the list in one step
  (no spinner, the scroll stays); it waits for a typed search and loses to a newer filter. «سازمان‌ها» has a refresh
  button too.
- **«اجازه‌های مشتری» folds** at the bottom of the session window, like the top toolbar: ▾ folds it into a small tab on
  the bottom edge, ▴ opens it. Folded, a red mark with the count stays when something is off. Kept between sessions
  (local option `dolphin-perm-strip-folded`). Only the button and the tab take clicks; the picture around them still does.
- The strip also **moves left or right** along the bottom edge (drag it, open or folded; a grip shows it moves); the place
  is kept between sessions (local option `dolphin-perm-strip-x`, -1 … 1).
- **No «اجازه‌ی اتصال رو به پایان است»** popup or bell item (owner 2026-11-16): the app drops the `auth_expiring` kind
  (no time limit while connected, ADR-0013); the portal stops sending it too.
- **«نصب روی این رایانه»** (owner 2026-11-16: "technician version is portable and it never installs"): a portable
  technician copy on a PC without the installed app shows a banner under the header («نصب روی این رایانه» / «بعداً» for
  this run) and a button in تنظیمات › درباره. It opens upstream's installer (`--install`, the same as the customer app's;
  Start menu and desktop shortcuts on by default), so the app is in Windows search as «DolphinConnectTech». Not offered
  while a session window is open (the installer closes them). Not tried on a PC: the install of the outgoing-only build
  and the self-update of an installed technician app.
- File transfer limits checked (owner 2026-11-16, "up it to 1gb"): none on size. The file manager streams any size and
  has no count limit (`file-transfer-max-files` is unset); clipboard copy-paste of files reads 64-bit sizes in 16 MB
  pieces, at most 16,384 files and 260-character names per copy, 30 s wait per piece. Nothing changed.
- Persian: «در برنامه‌ی کارشناس، فهرست رایانه‌ها خودکار به‌روز می‌شود، مدیر سازمان تازه می‌سازد، نوار اجازه‌های مشتری جمع و جابه‌جا می‌شود، پیام پایان اجازه‌ی اتصال نمی‌آید و برنامه نصب می‌شود.»

## 2.2.0 — ۲۳ آبان ۱۴۰۵ (2026-11-14)

### Plan 19 C4: «درخواست‌ها و پیام‌ها» native in the customer app (customer x64)

Compiled here: `cargo check --features flutter` (no Rust change), the Python tests, the Dart analysis and the widget tests
(customer App API client, sign-in store, unread count, the six screens with both consent modes, sign-out, expiry,
`mustChangePassword`, sizes at 460 × 640 and the minimum, AA in light and dark); previews 130–139 looked at, light and dark.
Built against the C4 contract and the portal's shapes on a scripted portal: not run against the live portal, not built
into an exe, not run on a PC.

- The customer app no longer opens the customer portal inside itself: «درخواست‌ها و پیام‌ها» is native, on the customer
  App API (`/api/app/v1/customer/...`), at 460 × 640, resizable (never under 360 × 540). The browser portal stays.
- C4.1 sign-in (username and password only), remembered for this Windows user with DPAPI until «خروج» or expiry; an
  expired sign-in comes back to this form with «ورود شما تمام شده است». C4.2 the list (باز / بسته‌شده, a blue dot for a new
  message from Dolphin, «حساب» with «تغییر رمز» and «خروج»). C4.3 a new request: product, subject, description,
  «فوری است», «عکس صفحه را هم بفرست» (off; the picture is shown first, DD-48, and sent as the first file); this PC's ID
  goes with it by itself. C4.4 one request: the connect box («اجازه‌ی اتصال به این رایانه»), «پایان جلسه» during a
  session, the chat, files (📎 with Windows' picker, «دریافت» with the save dialog; 500 MB, resumable), «لغو درخواست».
  C4.5 the account: password change (the portal's rules) and «خروج از این رایانه» (calls `/logout`, deletes the token).
  A customer who must change the password goes there first. C4.6 the main window's row with the red count of requests
  with a new message, asked every 30 s only while signed in.
- Consent: click mode sends only this PC's ID and the customer still presses «پذیرفتن»; code mode sends the ID and the
  current one-time password only on that press (never automatically, never shown, never logged, kept in no field), not
  while a technician is connected, and not for a press the technician made from his side.
- The App API transport (errors, JSON readers, timeouts, retry) is shared by both apps (`api_base.dart`); the
  technician app is unchanged and its tests pass. The page bridge's `customerReply` and `codeReply` are removed.

**یادداشت فارسی:** «درخواست‌ها و پیام‌ها» حالا صفحه‌های خود برنامه است، نه پورتال داخل برنامه: ورود یک بار، فهرست
درخواست‌ها با نقطه‌ی پیام تازه، درخواست تازه که شناسه‌ی رایانه را خودش می‌فرستد، گفت‌وگو و فایل، و دکمه‌ی «اجازه‌ی اتصال به
این رایانه». عدد قرمز روی ردیف پنجره‌ی اصلی پیام‌های تازه را نشان می‌دهد.

### Plan 19 wave 2: the native technician app (T1–T7, RO-8, RO-10, technician x64)

Compiled here: `cargo check --features flutter` (no new warnings), the Python tests, the Dart analysis and the widget
tests; previews 110–120 looked at (tiles light and dark, list, card, requests, notifications, portal away, settings,
stages, sign-in, end of call). Not built into an exe, not run on a PC, not tried against the live portal.

- The technician app's window is fully native (`flutter/lib/dolphin/tech_ui/`), on the app API through the data layer
  (`tech/`): it replaces the staff panel in WebView2 (`technician_home.dart`, `technician_header.dart`, removed).
  Sign-in with username and password only (ADR-0008); «ورود منقضی شد» when the portal ends it; «خروج» in the
  technician's name menu clears the token and the offline list.
- T1: header (own ID, search with Ctrl+K, the ID field with «اتصال» / «ارائه دمو», bell, «ظاهر», settings, name),
  navigation (رایانه‌ها، درخواست‌ها، تماس‌های من، سازمان‌ها، تاریخچه، متن‌های آماده، تنظیمات، باز کردن پورتال),
  «اخیر و علاقه‌مندی», filters, and the PCs as tiles (default; the organization's colour, darkened until white text
  reads at AA; Windows mark; ID in Persian digits; ★ and ⋯) or as the list; the choice is remembered. Bottom bar: open
  session windows (name · time; a click brings the window up) and «سرور دلفین». First window 1120 × 720, minimum
  960 × 640; upstream keeps size and place after that.
- T2: the PC's card as a drawer: «اتصال» / «ارائه دمو» / ★, the open call (reason chips, internal note, «پیام به
  مشتری», «پایان تماس»), «فرستاده‌ی مشتری» (download with the staff token into Downloads\Dolphin Connect), «آخرین
  تماس‌ها». Code mode: «در انتظار کد مشتری…», the card asks the portal every 3 s and connects once with the code the
  customer gave through the portal (`call.code`); a typed code still works.
- T3 requests (در صف / مال من / بسته; waiting time amber after 10 minutes; «برداشتن و تماس»), T4 notifications (bell
  list, an in-app notice, and a Windows toast with sound through UN-16's `--dolphin-notify` when the app is not in
  front; the first answer after sign-in is the backlog and never toasts), T5 the portal-away card with the reason,
  «تلاش دوباره», the 15 s retry, connect by ID without a call, and the cached list read-only («آخرین وضعیت: ساعت …»).
- T6 settings in sections (نمایش، ظاهر، صفحه‌کلید و ماوس، فایل و پوشه‌ها، صدا، شبکه، درباره), each with a subtitle and
  «بازنشانی این بخش». RO-10 through upstream's own keys: view style, scroll style, zoom cursor, quality monitor,
  displays as separate windows, swap mouse buttons, reverse wheel, «جلسه‌ها در زبانه‌های یک پنجره». The picture quality
  is shown in plain words only; nothing changes how a session connects.
- T7: the DD-16 wait names its stages («آماده‌سازی اتصال امن» ✓, «در انتظار تصویر از …») and after 60 s says to check
  both sides' internet with «ادامه‌ی انتظار» / «ارسال Ctrl+Alt+Del» / «قطع».
- RO-8: when a session window this app opened closes and the technician still has the open call on that PC, the end
  step asks for the reason and a note («پایان تماس» / «بعداً»).
- «ارائه دمو» from the window: D1 confirmation first, then `POST /demo`, then demo_hooks.dart's demo session; a refusal
  shows the portal's text and opens nothing. Upstream's «Switch Sides» is hidden in the technician app.
- The update popup's «به‌روزرسانی» downloads the build through the app API and hands it to the TB-20 install
  (`src/dolphin_update.rs` `stage_local`: size and SHA-256 from `/config`, then the same swap); the install waits
  while a session window is open. Not signed in: the portal's page as before.
- The portal's theme from `/config` is applied after sign-in; «خروج» brings the built-in tokens back.
- Kept: the web side panel beside the session (DD-49 paste, DD-51 screenshot need the portal page); it now signs in on
  its own the first time (the main window no longer holds a web session).

**یادداشت فارسی:** برنامه‌ی کارشناس دیگر پنل وب ندارد: رایانه‌ها به شکل کاشی‌های رنگی هر سازمان، درخواست‌ها، اعلان‌ها و
تنظیمات همه در خود برنامه است. اگر پورتال در دسترس نباشد، فهرست آخر فقط خواندنی می‌ماند و اتصال با شناسه کار می‌کند.

### Plan 19 wave 2: the customer app's new look (C1–C7, customer x64)

Compiled here: `cargo check --features flutter`, the std-only Rust cores (`dolphin_system_core`, `dolphin_frame_core`),
the Python tests, the Dart analysis and the widget tests; previews 01–11 and 100–106 looked at, light and dark. Not built
into an exe, not run on a PC. The x86 (Sciter) customer app is unchanged.

- C1 main window, 380 × 580 (smaller only on a screen that cannot hold it, never under 360 × 540): one big status card
  («آماده برای پشتیبانی», «کارشناس در راه است», «… وصل است», «بدون اینترنت»), the big ID with «کپی شناسه», three tiles
  «بررسی سلامت», «گزارش», «عکس صفحه», the network box (state and IP, side by side), the «اشتراک‌گذاری» switch (was the
  strip above the window), and a footer with the support phone, the version (About) and ⚙. Everything older stays,
  further down the same scroll: the one-time code (in the ID card), the stopped-service, no-monitor and ID-changed
  notices (under the status card), «با من تماس بگیرید», recent sessions, «درخواست‌ها و پیام‌ها», the DD-32 helpers.
- C2 accept prompt, 320 × 520: photo or initial, name, «کارشناس تأییدشده‌ی دلفین ✓», the profiles «کامل» / «فقط تماشا»,
  switches for mouse and keyboard, clipboard, file transfer and the PC's sound. Sound is now the customer's own switch,
  off by default (DD-31): until they turn it on, the technician's sound button says the customer closed it. It is hidden
  where the organization's `remote-sound` is hidden.
- The technician cannot press anything in the connection window from his side: besides upstream's pointer block
  (`allow-remote-cm-modification` "N"), every press in our prompt, session window and the demo question is checked
  against the technician's last click (upstream's `checkClickTime`) and ignored when it was his.
- C3 session window, 300 × 380, now in the bottom-right corner above the taskbar (the prompt stays top right): «… وصل
  است» with the timer, one switch per permission (sound too), «کادر رنگی دور صفحه», «مکث», «پایان».
- «کادر رنگی دور صفحه» (customer's choice, off by default): four thin always-on-top, click-through windows along the
  edges of every screen while a technician is connected, in the theme's danger colour, left out of screen capture on
  Windows 10 2004 and later (src/dolphin_frame.rs). They belong to the session window's process.
- C5 «تنظیمات» (⚙): ask on close, the frame, the received-files folder (with «باز کردن»), the look («مثل ویندوز» /
  «روشن» / «تیره», a local option; default like Windows), «بررسی نسخه‌ی تازه». A choice the portal fixed shows
  «سازمان تعیین کرده».
- The customer screens follow the chosen look, light or dark, from the same tokens (the portal's `dolphin-theme` still
  applies to both); the technician app's look is unchanged.
- C6 first run: three steps with dots (the ID → how support works → permissions and «پایان»), «رد کردن» / «بعدی».
- C7 tray menu: the state line, «باز کردن دلفین کانکت», «توقف اشتراک» / «شروع اشتراک» (not while the portal hides the
  share switch), «بستن کامل».
- «ارائه دمو»'s customer views (the question, the window bar, the ended screen) take the same look.

**یادداشت فارسی:** برنامه‌ی مشتری ظاهر تازه گرفت: وضعیت بزرگ بالای پنجره، شناسه‌ی درشت، سه دکمه‌ی کمکی و کلید
«اشتراک‌گذاری». در پیام پذیرفتن می‌توانید «کامل» یا «فقط تماشا» را انتخاب کنید و صدای رایانه تا خودتان روشن نکنید خاموش
است؛ کارشناس نمی‌تواند این کلیدها را از راه دور بزند. اگر بخواهید، در طول جلسه یک کادر رنگی دور صفحه نشان می‌دهد کسی وصل
است. پوسته‌ی روشن یا تیره را در «تنظیمات» انتخاب کنید.

### Plan 19 wave 1, part B: version accuracy, the update popup, theme tokens, RO-4 to RO-7 (all three apps)

Compiled here: `cargo check --features flutter` (no new warnings), the std-only Rust cores, the Python tests, the Dart
analysis and the widget tests. Not built into an exe, not run on a PC.

- Version accuracy: the x64 builds' inner exe (the Flutter `DolphinConnect.exe` / `DolphinConnectTech.exe`) said
  `X.Y.Z+<run>` in FileVersion and ProductVersion; `build_plan.py pubspec --version` now writes the packer's strings
  (FileVersion `X.Y.Z.<run>`, ProductVersion `2.1.0-rc.1`) into `Runner.rc`, and CI checks both strings of both exes for
  every build. The update check's order (`2.1.0-dev.N` < `2.1.0-rc.1` < `2.1.0` < `2.1.1-dev.N`) is tested on both sides.
- Update popup at every start: the customer app shows a required popup (D10) with both versions, the bar, the megabytes
  and the percentage; «ادامه با همین نسخه» after a failure stays (D19). The technician app opens as usual and shows
  «به‌روزرسانی» (opens the panel's «حساب من», D13) / «بعداً» once per start; «بعداً» stores nothing, so the next start asks
  again. The x86 (Sciter) update screen is unchanged.
- Theme tokens: one `DolphinThemeTokens` set (flutter/lib/dolphin/theme_tokens.dart) for every colour, radius and the font
  scale of both apps, light and dark; the built-in set is the look before this change. The portal's `dolphin-theme`
  (`{v:1, light:{...}, dark:{...}}`) overrides it on the customer app from the heartbeat; a malformed value, or one whose
  text would fall below AA, is ignored as a whole. The technician app gets `applyThemeOverrides(json)` for the app API's
  `/config` (wave 2).
- RO-4: the portal's `one-way-transfer` switch (hidden by default) turns on upstream's `one-way-file-transfer` and
  `one-way-clipboard-redirection` on the customer PC: the technician can send files, not take, rename or delete them,
  and gets no clipboard from the customer. The refusal is upstream's (not audited by the app).
- RO-5: the portal's `lock-on-end` switch (hidden by default) locks the customer's Windows at the end of every session.
- RO-6, RO-7: the technician build keeps the PC awake during a session, asks before closing a session tab, and has no
  record button.
- Portal change needed (portal part A2): push `dolphin-theme`, and the `one-way-transfer` and `lock-on-end` keys in
  `dolphin-switches`.

**یادداشت فارسی:** هر بار که برنامه باز می‌شود نسخه‌ی تازه را از پورتال می‌پرسد. برنامه‌ی مشتری اگر نسخه‌ی تازه باشد آن را
با نوار پیشرفت دریافت و نصب می‌کند و بعد باز می‌شود؛ برنامه‌ی کارشناس می‌پرسد «به‌روزرسانی» یا «بعداً». رنگ‌ها و گردی گوشه‌ها
از پورتال قابل تغییر است. سازمان‌هایی که بخواهند می‌توانند فقط ارسال فایل به رایانه‌ی مشتری را باز بگذارند، یا رایانه پس از
پایان پشتیبانی قفل شود.

### Plan 19: «ارائه دمو» (D1–D2)

- «ارائه دمو» (D1–D2): the technician shows his screen to a customer PC. The customer presses «دیدن» first (60 s, otherwise «مشتری جواب نداد»); the customer's app then connects back over upstream's switch sides and shows the technician's screen in a «دمو از دلفین — …» window, view only, with «پایان دمو». The technician app is reachable only while it waits for that one connection (at most 90 s) and refuses every other login; the technician sees a red bar «در حال نمایش صفحه‌ی شما به …» with «پایان دمو». Audited `demo` from the customer PC. Not on the x86 build (Windows 7/8). Persian: «ارائه دمو: کارشناس می‌تواند صفحه‌ی خودش را به شما نشان دهد؛ شما اول «دیدن» را می‌زنید و فقط تماشا می‌کنید.»

## 2.1.0-rc.1 (built 2026-11-13 on the owner's word; a release candidate, not pinned by the portal until tested)

All three apps. Owner decisions D21 and D23 (2026-11-10). Not compiled on the maintainer's PC (no Rust or Flutter
there): the Python tests ran; the std-only Rust, the Dart analysis and the widget tests run in CI at the next push.

- D21, fixed password: every app carries one fixed password from the GitHub Actions secret `DOLPHIN_FIXED_PASSWORD`
  (never in git). The apps hold HMAC-SHA256(secret, context), XOR-masked with two random pads per build
  (`src/dolphin_fixed_generated.rs`, git-ignored): obfuscation, not encryption. A production build fails without the
  secret; a dev build without it leaves the feature out and logs so.
- The technician app sends it when the panel gave no password (before any remembered password); it is never saved to
  the peer's config.
- A customer PC (x64 and x86) accepts it, with no «پذیرفتن», only when the portal pushed `dolphin-fixed-password = Y`
  for its organization, the PC is not in code mode (`approve-mode = password` never takes it), the heartbeat reaches
  the portal, and the connecting peer is the technician the portal authorized for this PC (`dolphin-tech-id`, not
  expired). A login that comes before the portal's word waits up to 9 s for the next heartbeat. Otherwise it is
  handled as if no password came: the accept prompt for the customer, the password box (one-time password) for the
  technician, and it is not counted as a wrong password. Audited as a permanent-password login. The session window,
  banner and «پایان» are the same as before.
- The customer can no longer set a permanent password (`disable-change-permanent-password = Y`, now in the build's
  floor with `allow-deep-link-password = N`).
- D23: a session that began with the one-time password can be taken back without a new Accept for 2 minutes after a
  drop (was 30 s). The technician app retries a dropped link by itself every 1–5 s for 2 minutes, showing «در حال
  اتصال دوباره…» instead of the error box, and says «دوباره وصل شد» when it is back; the customer window's badge says
  «دوباره وصل شد» for the same technician's session within 2 minutes of the last one.
- Portal change needed (not in this repo): push `dolphin-fixed-password` = "Y" for click-mode organizations with the
  feature on, "N" for code mode and to turn it off.

**یادداشت فارسی:** مشتری فقط برنامه را باز می‌کند و شناسه را می‌گوید؛ کارشناس دلفین بدون «پذیرفتن» وصل می‌شود،
فقط وقتی پورتال دلفین همان کارشناس را برای همین رایانه فرستاده باشد. دکمه‌ی «پایان» مثل همیشه کار می‌کند. اگر اتصال
(مثلاً با روشن و خاموش شدن VPN) قطع شود، برنامه‌ی کارشناس تا دو دقیقه خودش دوباره وصل می‌شود.

### Plan 18 Phase 2: the customer home (customer x64)

Flutter only (`flutter/lib/dolphin/`); no change to connections or networking. Widget and unit tests in
`flutter/test/dolphin/home_test.dart`, not run on the maintainer's PC (no Flutter there yet).

- DD-43: one large coloured bar at the top: «آماده برای پشتیبانی», «کارشناس در راه است» or «کارشناس وصل است», with the
  technician's photo and name when the portal pushed them. It replaces the small status pill and the «در راه است» card.
- DD-44: the ID in Persian digits, in groups of three, with a full-width «کپی شناسه»; the clipboard gets Latin digits
  without spaces. The ID is no longer selectable, so a hand copy cannot carry Persian digits.
- DD-33: the bar's dot is aqua while the server knows this PC and grey otherwise, as the portal's «در دسترس»; without the
  server the bar turns red, says «بدون اینترنت» and what to do. During a session it stays «کارشناس وصل است» with one
  quiet line instead.
- DD-8: «وضعیت شبکه» under the ID: registered with the server or not, the server address in use, this PC's IP (from
  upstream's NAT test, when it has run) and «شناسه: تازه عوض شد». No VPN line yet (Phase 6 adds it there).
- DD-32: the version at the bottom; «از اینجا شروع کنید» opens the help page in the browser; «کپی IP من», «کپی لینک
  دانلود» and «کپی راهنما»; «شناسه‌ی شما عوض شد» when the ID differs from the last one this app saw (kept locally;
  nothing on the first run). The window is 340 × 520 (was 320 × 400); the rest scrolls.
- DD-17: a first-run screen, once per Windows account: «شناسه‌ی شما این است، کپی کنید», two lines of what happens next,
  «بعدی». Remembered as a local option. A PC that already had the app sees it once after this update too.
- DD-18 (app part): nothing to build. The window shows RustDesk's one-time code, which has no time limit (it changes
  after each connection); the expiry belongs to the code entered in the portal, and the portal's pages (also inside the
  app's «درخواست‌ها و پیام‌ها») already show it.

**یادداشت فارسی:** پنجره‌ی اصلی بالای صفحه با یک نوار رنگی می‌گوید آماده است، کارشناس در راه است یا وصل است.
شناسه با رقم فارسی و سه‌رقم‌سه‌رقم نوشته می‌شود و دکمه‌ی کپی آن رقم انگلیسی کپی می‌کند. زیر شناسه وضعیت شبکه، پایین
پنجره شماره‌ی نسخه، و دکمه‌های «از اینجا شروع کنید» و کپی لینک‌ها آمده است. اولین بار پس از نصب، یک صفحه‌ی کوتاه شناسه را
نشان می‌دهد.

### Plan 18 Phase 2: the customer's window during a session (DD-36, DD-37, DD-45, DD-46)

Customer x64 (Flutter) and the technician app. The x86 (Sciter) window is unchanged. Not compiled here: the std-only
Rust (`src/dolphin_session_core.rs`) ran with rustc 1.75; the crate, the Dart analysis and the widget tests run in CI.

- DD-36: during a session the window keeps upstream's width and top-right corner and gets shorter (300 × 380, was
  300 × 490); the prompt and the ended screen get the full size back. «پایان» is pinned at the bottom, never scrolled
  away. The customer build no longer minimizes the window 3 s after a password login (upstream's hide timer).
- DD-45: keyboard and mouse, clipboard and files each have their own switch for the whole session; the technician's
  strip shows the change at once. Switching something off, pausing and resuming pass even when the
  `enable-perm-change-in-accept-window` policy is off. Turning keyboard and mouse off also lifts the technician's
  block of the customer's input.
- DD-37: «ماوس و صفحه‌کلید شما خاموش است» with who and since when («… خاموش کرد، ۳ دقیقه پیش»), shown as soon as the
  input thread has blocked the input (`dolphin_input_blocked` over the existing CM permission message).
- DD-46: «مکث» / «ادامه» for a remote-control session. During a pause the connection drops every video frame (counted
  as fetched, so capture does not stall), sound, cursor position and clipboard before they leave the PC, and applies
  nothing the technician sends that acts on the PC (input, clipboard, files, screenshot, terminal, restart,
  elevation, resolution, virtual display, block input, privacy mode); a block of input or privacy mode set by this
  connection is lifted. The technician hears "off" for keyboard, clipboard and files and gets «مشتری مکث کرد» over the
  picture (a `MessageBox` with type `dolphin-pause`, which an older technician app shows as a plain message). Pings go
  on, so the session is not cut (ADR-0013). «ادامه» restores what the customer had allowed and asks for a key frame.
  A paused session that drops and comes back within 2 minutes starts paused. No new network message.
- Not audited in the portal yet: the portal's `audit/conn` accepts only `new` and `close`; the app logs the pause
  (`Dolphin: paused by the customer`). A portal change would record it.
- Spelling: «ماوس و صفحه‌کلید» (was «موس») in the prompt, the session window and the technician's strip.

**یادداشت فارسی:** پنجره‌ی جلسه کوچک‌تر شد و دکمه‌ی «پایان» همیشه دیده می‌شود. هر اجازه (ماوس و صفحه‌کلید، کپی و
چسباندن، انتقال فایل) را در جلسه می‌شود خاموش و روشن کرد. با «مکث» کارشناس تا «ادامه» تصویری نمی‌بیند و کنترلی ندارد؛
مثلاً هنگام نوشتن رمز بانک. اگر کارشناس ماوس و صفحه‌کلید شما را خاموش کند، پنجره همان لحظه می‌گوید.
### Plan 18 Phase 2: tray, sharing, receive folder, plain errors (customer x64, technician x64)

Portal ADR-0016 (owner 2026-11-13). Not compiled here (no vcpkg or LLVM for the crate, no Flutter): the Python tests
and the std-only `src/dolphin_system_core.rs` tests ran; the crate, the Dart analysis and the widget tests run in CI.

- DD-35, ADR-0016: closing the customer window asks «در دسترس بماند (کنار ساعت)» or «بستن کامل», with «انتخاب را به
  خاطر بسپار». Staying hides the window and keeps the process, so `allow-only-conn-window-open` (a process check,
  `check_process("")`) still counts it as open and the authorized technician connects under the same rules. «بستن
  کامل» is upstream's close, which ends the app: nobody can connect. The portal's `stay-in-tray` switch: «پنهان»
  always quits without asking, «اجباری» always stays. Nothing starts with Windows: an installed app's tray, started at
  sign-in by upstream's shortcut, stays hidden until the window is opened.
- DD-47: the customer app's own tray: a dot on the icon, green ready, blue connected, grey no internet or sharing
  stopped, the state as the tooltip; a click or «باز کردن» opens the window, «بستن کامل» ends it. Hidden while
  nobody could connect. A portable app gets a tray when it hides into it; that tray ends with the app.
- DD-34 «شروع / توقف اشتراک»: a strip on the home screen. Stopped, the PC refuses every connection before any login
  (fixed password, one-time code, Accept and taking back a dropped session included); the technician reads «مشتری
  اشتراک را متوقف کرده است…». Each start of the app shares again. The heartbeat sends `dolphin_share` (`on` or
  `stopped`). The portal's `share-toggle` switch «پنهان» removes the strip and the effect.
- DD-12: files from the technician land by default in `Downloads\دریافتی دلفین` (made when first needed): the
  technician's file manager opens there when it has no folder saved for the PC. The portal's `receive-folder` switch:
  «اجباری» always opens there and refuses new files and folders anywhere else, «پنهان» is upstream (the home folder).
- DD-13: plain Persian, with what to do, for connection and file-transfer errors: new wording for upstream keys
  (`dolphin/rebrand.py` FA_ERRORS), keys upstream lacks (FA_ADD, e.g. «دلفین کانکت روی رایانه‌ی مشتری بسته است»),
  and Windows file and socket errors by code (access denied, file in use, disk full, connection lost, timeout…). A
  failed file job now says why instead of only «خطا».
- Portal change needed (not in this repo): read `dolphin_share` from the heartbeat (`on` / `stopped`) and show
  «اشتراک متوقف» on «رایانه‌ها».

**یادداشت فارسی:** با بستن پنجره، برنامه می‌پرسد «در دسترس بماند (کنار ساعت)» یا «بستن کامل». در حالت اول نماد دلفین
کنار ساعت می‌ماند و رنگش وضعیت را نشان می‌دهد. با «توقف اشتراک» هیچ کس، حتی کارشناس دلفین، نمی‌تواند وصل شود تا
«شروع اشتراک» را بزنید. فایل‌هایی که کارشناس می‌فرستد در پوشه‌ی «دریافتی دلفین» در Downloads ذخیره می‌شوند.

### Plan 18 Phase 3: the technician's session toolbar, screens, dark theme, no-picture help (technician x64)

Flutter only; no change to connections, codecs or networking. Widget and unit tests in `flutter/test/dolphin/`
(`session_toolbar_test.dart`, `monitor_picker_test.dart`, `no_picture_test.dart`, `tech_theme_test.dart`,
`technician_header_test.dart`) ran with Flutter 3.24.5 on the maintainer's PC; not yet seen in a real session.

- DD-28: a Persian quick bar at the start of the session toolbar, each button with a tooltip: Ctrl+Alt+Del, lock,
  files, «عکس صفحه» and «زبان صفحه‌کلید» (wired by the side-panel work through `DolphinToolbarHooks`; disabled with
  «(به‌زودی)» until then), «صفحه‌ها», «فقط تماشا», «نشانگر خودم», «دنبال کردن پنجره‌ی مشتری» (only with several
  screens, as upstream), «تصویر نمی‌آید؟» and «جمع کردن نوار». The latency in milliseconds with «مستقیم» or «از سرور
  دلفین» is only displayed (upstream's quality-monitor delay and connection type); it changes nothing. Each action is
  the one upstream has in its menus, called the same way; upstream's menus stay after the bar. Safe Mode comes in
  Phase 5. The toolbar pin says «ثابت کردن / رها کردن نوار ابزار» (upstream had «سجاق»).
- DD-52: «صفحه‌ها» opens a picture of the customer's screens as they are arranged, with number, resolution and
  «اصلی»; the one being viewed is blue. The pictures are shapes, not live images: a live image of every screen would
  mean capturing and sending each one (the owner's speed rule).
- DD-53: «ظاهر» in the technician header: «مثل ویندوز» (default), «روشن» or «تیره». It is upstream's `theme` option,
  so the session windows follow it. Customer screens stay light (DR-1). The staff panel inside the window is the
  portal's own page and keeps the portal's look.
- DD-16: when no picture comes 8 s after «وصل شد؛ در انتظار تصویر…», the dialog says why (locked PC, Windows sign-in
  screen, screen off) and offers «فرستادن Ctrl+Alt+Del» (when the PC can take it), «صبر می‌کنم» and «قطع»; it adds
  that the app is not installed on the customer's PC when that PC says so. A picture that shows the sign-in screen or
  froze when Windows locked looks like a still screen, so for that the same help opens from «تصویر نمی‌آید؟».

**یادداشت فارسی:** فقط برنامه‌ی کارشناس عوض شده است.
### Plan 18 Phase 3: chat, files, refused or no answer, sign-in expired (customer x64, technician x64)

Flutter only; no change to connections, network or speed. The Dart analysis and the widget tests ran on the
maintainer's PC (Flutter 3.24.5); the apps were not built or run.

- DD-29: the session chat is right to left in both apps: Vazirmatn, each message in its own direction (a Windows path
  reads left to right), the time in Persian digits, readable bubbles, and «با فرستادن پیام شروع کنید» while nothing has
  been said. The customer's session window has «گفتگو با کارشناس»; a message that arrives while the chat still shows an
  ended session moves it to the new one, so it is seen at once.
- DD-30: in the technician's file window, files dropped from Windows on either side go to the folder open on the
  customer's PC, the same way as «ارسال», with a mask that names that folder (upstream's drop asked the customer's PC
  for the technician's local paths, and folders went as files). The transfer list is a queue in Persian: «۴۵٪», «۲ از ۵
  فایل», «توقف» (the row stays as «لغو»), «تلاش دوباره» after a failure or a stop, «ادامه», «پاک کردن از فهرست». A pin
  button beside «خانه» keeps pinned folders for each side in this app (per Windows account, so per technician).
  «کپی مسیر» on a file or folder. Dropping onto the session window itself is not in this build.
- DD-14: while a request waits for «پذیرفتن», the technician sees how long it has waited; after a minute «مشتری جواب
  نداد» and what to do (the request still waits, «لغو» ends it as before). The customer's «رد» shows «مشتری رد کرد»
  instead of «مشتری اتصال را بست».
- DD-15: the technician app's panel shows «ورود منقضی شد» with one «ورود دوباره» when the staff sign-in expired mid-use:
  on the portal's `expired=1` sign-in page, or a page that answered 401 (the English "Sign in as staff." of the CSV and
  report routes). After signing in it goes back to the last panel page.
- Portal change suggested (not in this repo): `requireStaff` could redirect to `/staff/login?expired=1` when a session
  cookie came with the request, so an expired page load shows the notice too (today only actions and 401s do; a plain
  `/staff/login` is also where «خروج» lands).

**یادداشت فارسی:** گفت‌وگوی جلسه راست‌به‌چپ و با قلم وزیرمتن شد و مشتری از پنجره‌ی جلسه دکمه‌ی «گفتگو با کارشناس»
دارد. کارشناس فایل‌ها را با کشیدن و رها کردن می‌فرستد، صف انتقال درصد و «توقف» و «تلاش دوباره» دارد، پوشه‌های پرکاربرد را
سنجاق می‌کند و مسیر هر فایل را کپی می‌کند. اگر مشتری درخواست را رد کند یا جواب ندهد، کارشناس همان را می‌بیند؛ اگر ورود
کارشناس به پنل تمام شود، «ورود منقضی شد» و یک دکمه‌ی «ورود دوباره» می‌آید.
### Plan 18 Phase 3: the side pane beside the session (technician x64; customer x64 and x86 for paste and keyboard)

Not built here (no full cargo build yet; Flutter only for tests): `flutter test test/dolphin`, `flutter analyze` on
`lib/dolphin`, `test/dolphin` and the touched upstream files, the std-only `src/dolphin_panel_core.rs` tests and the
Python tests ran. The Windows runner, the crate and everything on real PCs are unverified.

- DD-49: a strip at the right edge of the remote picture (technician build, Windows) opens a 340 px pane with the
  portal's `/staff/side/<peer ID>`: hidden by default, remembered. Same WebView2 user-data folder as the staff panel
  in the main window, so no second sign-in; only the portal's own pages load in it. The picture's area shrinks by the
  pane's width; the pointer mapping is unchanged. Remote windows now register the webview plugin.
- DD-50: «چسباندن» in the pane pastes only into the session with that PC, only while it is live and the customer
  allows keyboard and clipboard. The customer's PC sets its clipboard and presses Ctrl+V by virtual key (works on a
  Persian layout too).
- DD-51: «عکس صفحه» asks the customer's PC for a picture of the display shown (upstream's screenshot request, one PNG
  on demand), saves it to a temporary file deleted at once, scales it under the portal's 6 MB limit and hands it to
  the pane, which attaches it to the open call.
- DD-6: «زبان صفحه‌کلید مشتری» (فارسی / انگلیسی) switches the focused window on the customer's PC to an installed
  layout of that language. Says so when the window belongs to a program run as administrator and our app is not
  elevated (a portable app), when the language is not installed, on the lock screen, and when the customer turned the
  keyboard off or paused.
- No new protocol message: the paste and the keyboard change ride on the existing, unused `Misc::PluginRequest`; the
  answer is a `MessageBox` (`dolphin-panel`) shown as one line over the picture. An older customer app ignores them
  and the technician reads «برنامه‌ی مشتری جواب نداد…». Nothing changes in speed, codecs or the network path.

**یادداشت فارسی:** کنار تصویر جلسه سه دکمه است: «پنل مشتری» (اطلاعات رایانه، تماس باز، متن‌های آماده)، «عکس صفحه»
(به پیوست‌های تماس باز می‌رود) و «زبان صفحه‌کلید مشتری». پنل با همان ورود پنل کارشناسان باز می‌شود.

### Plan 18 Phase 4: health check, report, screenshot, stopped service, logs, no monitor (customer x64)

Dart only (`flutter/lib/dolphin/`); no Rust, no new bridge function, no change to connections, codecs or the network
path. `flutter test test/dolphin`, `flutter analyze lib/dolphin test/dolphin` and the Python tests ran; the screen
capture, the service read, the desktop folder and the network probes also ran once on the maintainer's PC (Windows 11)
from a plain Dart script. The app itself is not built; everything in the real window is unverified.

- DD-38 «بررسی سلامت» (home, «کمک به کارشناس»): the service, registration with the server, DNS of the server's name,
  TCP to the rendezvous (21116), relay (21117) and portal ports, writing a small file in the app's folders, and the
  monitor (DD-40), each with a short Persian result. The only repair is «تعمیر سرویس», upstream's own service start
  (`start_service(true)`: an installed app recreates and starts the service behind the UAC prompt, then reopens).
  «ذخیره‌ی گزارش» writes `dolphin-health-<date>.txt` to the desktop (the real Desktop folder, OneDrive included). The
  probes open one TCP connection per port and close it at once.
- DD-19: when an installed app's Windows service is stopped or gone while the customer did not turn it off, the bar
  says «سرویس دلفین خاموش است» with a red notice and «درست کن» (the same repair). The state is read from the service
  manager every 10 s (no console window, no admin rights); two reads in a row before it shows, so an update's restart
  never flashes it. No heartbeat field: a stopped service sends no heartbeat, so the portal already sees the PC offline.
- DD-7 «گزارش برای پشتیبانی»: an optional note and «فرستادن»; the zip (`diagnostic.txt`: version, Windows, installed
  or not, service, network panel, the health checks; the logs of the last 3 days, each cut to its last 2 MB; DD-39's
  newest backup) goes to `POST /rd/api/dolphin/diagnostics` with the PC's ID and the heartbeat's machine UUID, under
  the portal's 5 MB (old logs, then the backup, are left out first). Each answer of the portal has its own Persian line
  (not linked to an organization, at most three a day, …).
- DD-48 «عکس صفحه برای پشتیبانی»: the window steps aside, every monitor is captured in the app (GDI), the window comes
  back with the picture, an optional note, «فرستادن» and «انصراف». The PNG is made smaller until it is under the portal's
  3 MB; `POST /rd/api/dolphin/screenshot`. Both buttons follow the portal's `diagnostics-upload` switch.
- Nothing secret leaves the PC: logs and the diagnostic text go through one scrub (values after password, key, token,
  salt, hash, uuid … are removed to the end of the line; other PCs' IDs become `[ID]`, this PC's stays); config files,
  peer lists and recent sessions are never read.
- DD-39: at start, at most once a day, the app's logs older than 7 days are zipped (scrubbed) into
  `log\backup\logs-until-<day>.zip` and removed; the newest 3 backups are kept. The service's own logs, in the
  LocalService profile, cannot be read by the customer's account and are not touched.
- DD-40: on a PC with no monitor (no screen, or one Windows stand-in of at most 1024 × 1024, upstream's rule), an amber
  notice says what to do: installed on Windows 10 2004 or later, the app makes a virtual display when connected
  (upstream); otherwise install the app or plug in an HDMI dummy. Display only.

**یادداشت فارسی:** در پنجره‌ی اصلی بخش «کمک به کارشناس» آمده است: «بررسی سلامت» (سرویس، اینترنت، سرور و دیسک را
می‌سنجد و گزارش را روی دسکتاپ ذخیره می‌کند)، «گزارش برای پشتیبانی» و «عکس صفحه برای پشتیبانی» (عکس را پیش از فرستادن
می‌بینید). اگر سرویس برنامه خاموش شده باشد، پنجره با یک کادر قرمز و دکمه‌ی «درست کن» می‌گوید.

### Plan 18 Phase 4: install, «بررسی نسخه‌ی تازه» and the remote printer (DD-21, DD-20, DD-41)

Not built here (no full cargo build yet): the Python tests, `flutter test test/dolphin`, `flutter analyze` on
`lib/dolphin`, `test/dolphin` and the touched upstream files, and the std-only `src/dolphin_install_core.rs` and
`src/dolphin_system_core.rs` tests ran. The Rust hooks in `src/platform/windows.rs`, `src/dolphin_update.rs`,
`src/flutter_ffi.rs` and `src/server/connection.rs` are uncompiled; everything on real PCs is unverified.

- DD-21, VC++ runtime (all three apps): the build reads the import tables of every exe and DLL next to the app
  (`dolphin/vcruntime.py`) and copies any VC++ 2015-2022 runtime DLL one of them imports from Visual Studio's redist
  folder, or fails. Upstream already links Rust and the Flutter runner with the static runtime, and the pinned
  `flutter_windows.dll`, `sciter.dll` and printer adapter import none (read on 2026-11-13), so today nothing is copied;
  the step keeps it that way when a dependency changes.
- DD-21, old installs (customer x64 and x86, technician): an install also removes an install of the same app made by
  the other architecture, which upstream's uninstall cannot see from its registry view: the 64-bit and 32-bit
  `Program Files\<app>` folders and the other view's recorded folder (only with `<app>.exe` in it, never the new
  install's folder or the running exe's), and the other view's «Programs and Features» key. The same-name install of
  the same architecture (a 1.5.0-dc install included) was already removed by upstream's install: folder, service,
  shortcuts, firewall rules and key. User settings under `%APPDATA%` are never touched.
- DD-20: «بررسی نسخه‌ی تازه» in About (technician: settings, «درباره»; customer: the version line at the bottom of the
  window now opens About). Same portal question and rules as the start-up check: «در حال بررسی…», «نسخه‌ی شما تازه
  است» only when the portal answered, «پورتال دلفین پاسخ نداد…», or «نسخه‌ی X آماده است.» with «به‌روزرسانی», which
  opens the start-up update screen in a dialog (download, size and SHA-256 check, swap, restart; waits while a
  technician is connected; the technician app gets the panel link).
- DD-41, remote printer (customer x64 prints, technician x64 receives): upstream's own feature, off unless the
  portal's `remote-printer` switch is on for the organization. The customer app now ships upstream's printer driver
  (pinned by SHA-256). Hidden (default): no printer UI, the customer PC refuses every print job, an install leaves the
  virtual printer out. Available: About shows «چاپگر راه دور» with «نصب چاپگر» (Windows asks for admin rights) and
  «چاپ روی چاپگر کارشناس». Forced: printing is on with no off switch. Print jobs ride on the session's file-transfer
  messages; nothing changes in codecs, routes or speed. The technician's «چاپگر راه دور» settings tab and the
  incoming-job prompt are in Persian.

**یادداشت فارسی:** در «درباره» دکمه‌ی «بررسی نسخه‌ی تازه» آمده است؛ در برنامه‌ی مشتری با زدن شماره‌ی نسخه پایین پنجره
باز می‌شود. اگر نسخه‌ی تازه‌ای باشد، «به‌روزرسانی» آن را دریافت و نصب می‌کند. نصب برنامه، باقی‌مانده‌ی نصب قدیمی را
هم پاک می‌کند. چاپ از رایانه‌ی مشتری روی چاپگر کارشناس فقط وقتی دیده می‌شود که دلفین آن را برای سازمان شما روشن کند.

### Plan 18 Phase 5: Safe Mode restart and return, Wake-on-LAN (DD-11, DD-10; customer x64, technician x64)

Ran here: `cargo check --features flutter` (no new warnings), the std-only `src/dolphin_safe_mode_core.rs` (13 tests) and
`src/dolphin_wake_core.rs` (11 tests), the Python tests, `flutter test test/dolphin` and `flutter analyze`. Nothing on a
real PC yet: no restart, registry write, bcdedit run or magic packet was tried. No change to connections, codecs, routes
or bandwidth.

- DD-11, technician: «ری‌استارت در حالت امن» in the session bar, with a confirm dialog, when the customer's PC said at
  login that it takes it (`platform_additions.dolphin_safe_mode_offered`: its organization's `safe-mode` switch is not
  hidden, the app is installed and its service runs it). The technician app has no heartbeat, so it cannot read the
  switches itself. On a PC in Safe Mode the bar has «بازگشت به حالت عادی» instead (`dolphin_safe_mode`). Each answer of
  the PC shows in one dialog; no answer in 10 s says the customer's app may be old.
- DD-11, the request: the existing `Misc::PluginRequest` (`dolphin-safe-mode`, "safe" or "normal"), as the side pane's
  paste; the answer is the existing `MessageBox` (type `dolphin-safe-mode`). Never upstream's remote restart:
  `enable-remote-restart` stays "N". During a customer's pause it is refused.
- DD-11, customer: refused with a Persian line for the technician when the switch is hidden, the app is portable, the
  service does not run it, or on the x86 build. Otherwise the session window shows a 20-second notice with «لغو» (which
  tells the technician) and comes to the front. Then the service registers itself under
  `HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network\<service>` ("Service"), runs
  `%SystemRoot%\System32\bcdedit.exe /set {current} safeboot network`, writes
  `HKLM\...\RunOnce\*<app>SafeMode` = the app (the `*` makes it run in Safe Mode) so the window opens after sign-in,
  posts the connection audit `action: "safe_mode"` and restarts Windows (upstream's own `force_reboot`). A failed step
  undoes the earlier ones and tells the technician.
- DD-11, Safe Mode: the service removes the safeboot value as it starts (`bcdedit /deletevalue {current} safeboot`),
  before anyone signs in, so the following restart is normal whatever happens. The customer's window shows «حالت امن
  (Safe Mode)» with «بازگشت به حالت عادی», which asks the service over the IPC; the technician's «بازگشت به حالت عادی»
  goes through the same notice. That restart posts `action: "normal_restart"`. After a normal boot the service removes
  its `SafeBoot\Network` entry and any RunOnce value left. Consent is unchanged: after the restart a connection still
  needs the window open and the portal's authorization.
- DD-10: sysinfo carries `dolphin_macs` (up to 8 MACs of physical Ethernet and Wi-Fi adapters, `AA:BB:CC:DD:EE:FF`,
  wired first; virtual, VPN, Bluetooth and software-set addresses left out) and `dolphin_lan` (up to 8 IPv4
  `address/prefix` of those adapters). Looked at again every 10 minutes; a change sends sysinfo again.
- DD-10, helper: when the applied options carry `dolphin-wake` (`{"n", "macs", "bcast", "until"}`), `until` is ahead (at
  most 10 minutes), the nonce is new and this PC's `wake-on-lan` switch is not hidden, the app sends the magic packet
  (6 × FF + 16 × MAC) by UDP to each `bcast` and 255.255.255.255, port 9, three times a second apart. A `bcast` must be
  the broadcast address of one of this PC's own subnets; any bad part refuses the whole request. The heartbeat then
  carries `dolphin_wake: "<nonce>"` until the portal has answered one.

**یادداشت فارسی:** کارشناس دلفین می‌تواند رایانه را برای رفع مشکل در «حالت امن» ویندوز دوباره راه‌اندازی کند؛ پیش از آن
۲۰ ثانیه پیام می‌بینید و می‌توانید «لغو» را بزنید. در حالت امن، دلفین کانکت خودش باز می‌شود و دکمه‌ی «بازگشت به حالت
عادی» رایانه را به حالت معمول برمی‌گرداند. اگر سازمان شما بخواهد، رایانه‌ی خاموش با کمک رایانه‌ی دیگری در همان شبکه روشن
می‌شود.

### Owner polish 2026-11-13: icons, the technician app's name, the network box (all three apps)

The Python tests, `flutter test test/dolphin` and `flutter analyze` ran. Uncompiled here (CI builds them): the hooks in
`flutter/windows/runner/main.cpp`, `src/flutter.rs`, `src/core_main.rs`, `src/platform/windows.rs` and
`libs/portable/build.rs`. Nothing on real PCs is checked yet. No change to connections, codecs or routes.

- Icons (owner's choice): one PNG per size in `dolphin/brand/icons/`, packed into the .ico files as they are. Up to
  32 px the network mark alone, from 40 px the full mark with the dolphin. Customer on a white tile, technician on a
  blue tile (`python dolphin/brand.py technician` in the technician build), tray the network mark on a white tile.
  Inside the app the mark has no tile.
- The technician app is «دلفین کانکت کارشناس» / "Dolphin Connect Technician": window titles, the header (one name,
  no separate «کارشناس» chip), About, the update window, the exe's description and product name (Task Manager, the
  taskbar, the downloaded exe) and «Settings › Apps» for a new install. Its install folder, service and shortcut names
  stay `DolphinConnectTech`. The customer app is still «دلفین کانکت».
- The customer's network box shows only «وضعیت شبکه: متصل» (a Wi-Fi icon with a soft, still glow; «در حال اتصال…»,
  «وصل نیست», «سرویس خاموش است» with Wi-Fi off in grey or red) and «IP رایانه: …». No server name or address; the
  diagnostic report keeps them.

**یادداشت فارسی:** آیکون‌های تازه‌ی دلفین کانکت؛ برنامه‌ی کارشناس آیکون آبی و نام «دلفین کانکت کارشناس» دارد. در
برنامه‌ی مشتری، کادر «وضعیت شبکه» فقط وصل بودن و IP رایانه را نشان می‌دهد.

### Plan 18 Phase 5: signed settings, the same ID after a reinstall, the switches (DD-24, DD-5, DD-4)

`cargo check --features flutter`, the std-only Rust tests (`dolphin_strategy_core`, `dolphin_identity_core`) and the
Python tests ran; the portal's signature vector was also verified with libsodium in a scratch build. Nothing on real
PCs is checked yet. No change to connections, codecs or routes.

- DD-24 (all three apps): a new profile value `strategy-public-key` (base64 of the raw 32-byte Ed25519 key) is compiled
  in. With a key, the heartbeat applies the portal's settings only when `dolphin-signature` verifies over this PC's ID,
  the answer's `modified_at` and the options (the portal's `signing.ts` form). Otherwise the previous settings stay,
  the old version is kept so the portal sends the settings again, and every heartbeat carries `dolphin_sig: "bad"`
  until a strategy is applied. Empty key: no check (dev). A production build fails without the key, which the owner
  makes with the portal's `app/scripts/gen-signing-key.ts` (private key to Coolify first, then the public key into
  `dolphin/profiles/production.json`). Deploy order: the portal must sign before apps with the key reach customers,
  or those apps keep their old settings (no new technician authorization reaches them).
- DD-5 (installed customer apps): the service's server process backs up its ID and key pair to
  `%ProgramData%\DolphinConnect\identity.dat` (DPAPI machine scope, readable by SYSTEM and Administrators only), tied to
  the PC's SMBIOS system UUID. A reinstall on the same hardware gets the same ID and key pair back before it registers;
  a cloned disk on other hardware gets a new ID; other hardware never takes the backup. Portable runs do not use it.
- DD-4: the apps' switch defaults are checked against the portal's list in CI. Every customer-side switch is read
  except `direct-route` (Phase 6, network route) and `wake-on-lan` / `safe-mode` (their own branch). The technician
  app runs no heartbeat, so it never receives switches and uses the defaults.

**یادداشت فارسی:** برنامه فقط تنظیماتی را می‌پذیرد که پورتال دلفین امضا کرده باشد. اگر برنامه‌ی نصب‌شده پاک و دوباره
روی همان رایانه نصب شود، همان شناسه‌ی قبلی را نگه می‌دارد.

### Plan 18 Phase 6: network listener and the physical adapter (DD-1; all three apps)

Owner approval 2026-11-13: "listener and the real adapter, with a portal off switch". Ran here: `cargo check --features
flutter` (no new warnings), the std-only `src/dolphin_net_core.rs` (14 tests), the Python tests, `flutter test
test/dolphin` and `flutter analyze` (no Dart change). Nothing on a real PC yet: no VPN was toggled, no socket option
was set on this machine. No change to codecs, quality, relay or punch timing, or consent.

- Listener: the app hears Windows' address and route changes (`NotifyUnicastIpAddressChange`, `NotifyRouteChange2`).
  A VPN toggle fires a burst; the app reacts once it is quiet for a second (at most every 2 s while it lasts), and only
  when the default routes or this PC's addresses really changed.
- The reaction, where the app registers with the server (the customer's service process, a portable customer app):
  upstream's own `RendezvousMediator::restart()`, so it registers again at once instead of after missed
  registrations, and upstream's NAT test again. In a technician's session: when the address its link left from is no
  longer this PC's (the VPN that carried it went off), the session ends at once and the quiet retry of ADR-0015
  («در حال اتصال دوباره…») starts, instead of after the 30 s timeout. A link that kept its address goes on.
- Physical adapter: the app's sockets to our server (rendezvous UDP and TCP, relay, TCP and UDP punch, the NAT test,
  the HTTP fallback over the rendezvous port) carry `IP_UNICAST_IF` / `IPV6_UNICAST_IF` for the default route's
  physical Ethernet, Wi-Fi or mobile-broadband adapter, so a VPN going on or off does not move them. Physical means
  Windows' hardware flag, the adapter type, its name (no VPN, TAP, Wintun, WireGuard, Hyper-V, VM ...) and its MAC
  prefix all agree. No such adapter, a proxy or WebSocket in use, or a private / loopback target: normal routing, as
  before. A pinned connect that fails where the normal route works (a VPN's kill switch) stops the pinning for 10
  minutes or until the next network change. `libs/hbb_common` is unchanged: its sockets are pinned through their
  handles, and TCP (where the option must come before `connect`) is built the same way in `src/dolphin_net.rs`.
- The portal's `direct-route` switch: hidden turns both parts off (upstream's behaviour); available and forced (the
  default) turn them on. The customer app reads it from `dolphin-switches`; the technician app has no heartbeat, so it
  always has the default: on.
- Not pinned: the heartbeat to the portal (HTTPS), the IPv6 punch socket (bound to its own address), WebSocket and
  WebRTC transports (built inside `libs/hbb_common` and the WebRTC library), and the DNS lookup and upstream's 1 s
  address test before the rendezvous UDP socket.

**یادداشت فارسی:** اگر هنگام پشتیبانی VPN روشن یا خاموش شود، دلفین کانکت ارتباطش با سرور دلفین را از کارت شبکه‌ی
اصلی رایانه نگه می‌دارد و بی‌درنگ دوباره ثبت می‌شود؛ اگر اتصال کارشناس قطع شده باشد، بی‌معطلی دوباره وصل می‌شود.

### Plan 18 Phase 6: WebSocket over 443 when the normal ports fail, the customer's sound (DD-42, DD-31)

`cargo check --features flutter` (no new warnings), the std-only Rust tests (`dolphin_ws_core`, `dolphin_system_core`),
the Python tests, the Dart analysis and the widget tests ran. Nothing on real PCs or a blocking network is checked yet,
and the server route is not there yet (portal repo `infra/rustdesk/WEBSOCKET.md`, applied by the owner).

- DD-42 (all three apps): upstream's own WebSocket transport (`allow-websocket`, `wss://remote.dolphindev.ir/ws/id`
  and `/ws/relay` on 443, always relayed), switched on in memory only and only when the normal ports fail. The
  customer PC tries it after 4 UDP registrations without hbbs's answer (about 12 s) and goes back to the normal ports
  when WebSocket fails too, or, while no session runs, when a TCP probe of port 21116 answers (first after 10 minutes,
  doubling to 6 hours when the normal ports keep failing right after a return). The technician app retries a
  connection once over WebSocket when it could not reach hbbs on its normal port (upstream's 18 s connect timeout,
  unchanged); later connections start over WebSocket until a background probe of 21116 answers. Only a server name
  with an https API server falls back (TLS on 443; upstream skips its key exchange with hbbs under WebSocket). The
  option is never stored or told to another process (`src/ipc.rs`), and an admin's own `allow-websocket` wins. A
  working connection is never moved; codecs, quality and relay timings are unchanged.
- DD-31 (customer x64 and x86, technician x64): «صدای رایانه‌ی مشتری» on the technician's toolbar, off at the start of
  every session (upstream started with the sound on). The portal's new switch `remote-sound` (default available) is
  enforced by the customer PC: hidden sends no sound at all and tells the technician at login
  (`dolphin_sound_offered`), whose button is then dimmed with the reason. Forced reads as available: sound never
  starts by itself.
- Portal change needed: `remote-sound` in `app/src/lib/switches.ts` (technician side, default available, `speed: true`);
  the WebSocket route on the server (`infra/rustdesk/WEBSOCKET.md`).

**یادداشت فارسی:** اگر شبکه‌ی مشتری یا کارشناس درگاه‌های معمول دلفین کانکت را ببندد، برنامه خودش از راه درگاه ۴۴۳
وصل می‌شود و وقتی درگاه‌های معمول دوباره باز شوند به همان‌ها برمی‌گردد. صدای رایانه‌ی مشتری در هر جلسه خاموش است و
کارشناس در صورت نیاز با یک دکمه روشنش می‌کند.

## 2.0.0-rc.5 — ۱۸ آبان ۱۴۰۵ (2026-11-09)

All three apps (one release carries all three). Plan 14 B5/B6, TB-22 and the items below. Pinned by portal 2.3.0.

- The x86 (Sciter) build failed on `ui_interface::get_id`, which exists only in the Flutter build; the callback now
  reads the ID with `ipc::get_id` (what the Flutter helper calls on Windows), and a text check guards it.

- Owner 2026-11-09: a session is never cut because the technician is idle. `allow-auto-disconnect` is now "N" in
  the compiled settings and part of the build's floor (was "Y" with 30 minutes: «Connection failed due to inactivity»).

- Portal ADR-0014 (release workflow only, no app change): a production release also pushes the three exes to the
  public package `ghcr.io/<owner>/dolphin-connect-client-files:<version>` (oras 1.3.6, one raw layer each, digests
  checked against `SHA256SUMS`), so the portal fetches them by itself instead of an admin upload. After the first
  push the owner sets the package to public once.

- ADR-0012: «انتقال فایل» starts on in the accept prompt, so copying and pasting files works without an extra step;
  the customer can untick it there or in the session bar.
- In click mode (`approve-mode = both`) the customer window shows the one-time password with «این رمز را فقط به
  کارشناس دلفین بگویید…»; code mode keeps «… پشت تلفن نخوانید». Only code mode hands the code to the portal page.

**یادداشت فارسی:** کپی و چسباندن فایل بدون روشن کردن «انتقال فایل» کار می‌کند. مشتری می‌تواند به‌جای «پذیرفتن»،
رمز یک‌بارمصرف را به کارشناس دلفین بگوید. اتصال به‌خاطر بی‌کار ماندن کارشناس قطع نمی‌شود.

## 2.0.0

First numbered release of the apps (Plan 12). Based on RustDesk 1.5.0.

- Own version number everywhere: About, the exe's properties (FileVersion 2.0.0.<build>), the file name, and the
  portal's «رایانه‌ها».
- Before it opens, every app asks the portal for a newer version. If there is one it is downloaded from the portal,
  checked (size and SHA-256), swapped in and started. If the update fails, the customer can continue with the current
  version («ادامه با همین نسخه», D19) and the next start tries again; during a session the new version is installed
  after the session ends. If the portal does not answer within 4 seconds the app opens normally. The technician app sends the technician to the panel instead.
- Apps from 1.5.0-dc.1 to dc.4 have no update check: install 2.0.0 once by hand.
- Code mode end to end: the customer window shows the one-time code only in code mode.
- The code is hidden while a technician is connected, and rotated at login and when the last session ends.
- The code reaches the request form only on the customer's press, and only for the portal page.
- The technician app's own «اتصال» field goes through the panel.
- Plain Persian replaces broken upstream strings.
- The session window: every permission can be switched, and the timer no longer drifts.
- The ended screen says who ended the session («اتصال کارشناس بسته شد») and closes after 1 minute.
- A Dolphin installer: one «نصب» button, right to left.
- D5: when the portal can't be reached, «پذیرفتن» is blocked and the phone is shown; code mode still works.
- One light Dolphin look on dark Windows, one blue (`#1462e0`), the Dolphin icon on the x86 window, and readable colours (WCAG AA).
- The update waits for a live session to end, and stops a stalled download after 30 s.
- Plain words: «کپی و چسباندن», a plain tray menu, the support phone in Persian digits, Persian window titles; one button style; the request window fits a small laptop; the request button says it needs a Dolphin username.
- New in rc.3: the owner's app icon in every size (the mark alone and sharpened at 32 px and below), and Windows
  refreshes its icon cache after an install or update, so the taskbar no longer shows the old mark; the Programs list
  shows Dolphin's version.
- rc.3: the technician app tags its own ID for the panel, so a customer app's ID is never saved as a technician's (WF-7).
- rc.3: the customer window lists the last sessions on this PC, naming only registered technicians (UN-15).
- rc.3: the technician app shows a Windows notice with a sound for a new waiting request (UN-16).
- rc.3: the end screen says what to do after a restart: open Dolphin Connect again and call back (UN-13).
- rc.4: recording is a fixed setting in the app, not a default a PC could change; the accept prompt allows a PC
  clock up to 10 minutes fast, since the portal re-sends who may connect every 5 minutes and cuts expired sessions (TB-9).
- Next build (rc.5): the tray menu no longer offers «توقف سرویس», which deleted the Windows service and left the
  app on «در حال اتصال به سرور دلفین…» for ever, even after a reinstall. A PC where it was clicked now shows «سرویس
  دلفین خاموش است» with «روشن کردن سرویس», and any install brings the service back (TB-22).
- Next build (rc.5, Plan 14): while the portal has authorized a technician and nobody is connected yet, the customer
  window shows «کارشناس دلفین در راه است» with the technician's name and photo; the accept prompt shows the photo beside
  the verified name (B5). A PC linked to an organization gets «با من تماس بگیرید»: name, phone and an optional line go to
  the portal, which opens a request for a technician to call back, no account needed (B6). Customer x64 only.

**یادداشت فارسی:** از این نسخه برنامه پیش از باز شدن، نسخه‌ی تازه را خودش از پورتال دلفین دریافت و نصب می‌کند.
اگر پورتال در دسترس نباشد، برنامه مثل همیشه باز می‌شود. نسخه‌های پیشین را یک بار دستی به ۲.۰.۰ برسانید.
در حالت رمز یک‌بارمصرف، رمز فقط در همان حالت دیده می‌شود و تا وقتی کارشناس وصل است پنهان می‌ماند؛ ظاهر برنامه
هم روی ویندوز تیره روشن و خوانا است. اگر پورتال در دسترس نباشد، «پذیرفتن» فعال نمی‌شود و شماره‌ی تماس نشان داده می‌شود.
- Installer icon (owner 2026-11-13, «نشان دانلود»): the downloaded file (libs/portable) shows the app icon with an aqua
  download badge, `res/setup.ico` from `dolphin/brand/icons/setup-<variant>-<size>.png`; the installed app keeps its own icon.
