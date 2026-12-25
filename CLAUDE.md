# BreakTest — E2E Test Automation Framework

## Overview

BreakTest is the end-to-end test suite for the Prosaurus application. It covers three platforms using [WebdriverIO](https://webdriver.io/) with TypeScript:

| Platform | Driver | Config |
|----------|--------|--------|
| Web (Selenium/Chrome) | WebdriverIO + ChromeDriver | `config/wdio.web.conf.ts` |
| Android (Appium) | WebdriverIO + Appium + UiAutomator2 | `config/wdio.android.conf.ts` |
| iOS (Appium) | WebdriverIO + Appium + XCUITest | `config/wdio.ios.conf.ts` |

All three platforms test the same features against the same backend (https://www.prosaurus.com/api) using the `breakroom_test` database.

## Machine-Specific Context

This repo exists on two machines. Each machine runs a subset of the tests:

| Machine | Platform | Web | Android | iOS |
|---------|----------|-----|---------|-----|
| **Windows PC** | Windows 11 | Yes | Yes | No |
| **Mac** (current) | macOS | Yes | Yes | Yes |

**iOS tests run exclusively on the Mac.** The sibling repos are kept up to date on both machines so you can look up app code, selectors, or API contracts from either machine.

### Mac-Specific Setup

**Development Environment:**
- Xcode 26.5 (required for iOS builds and simulators)
- Appium available via `npx appium` (installed as project dependency)
- iOS Simulator: iPhone 17 Pro (iOS 26.2) is the default test device

**Sibling Repo Paths (Mac):**
```
/Users/dcaley/Developer/
├── BreakTest/           # This repo
├── Breakroom/           # Web frontend + Express backend
├── Breakroom-Android/   # Android app (Kotlin)
└── Breakroom-iPhone/    # iOS app (Swift/SwiftUI)
```

**Building and Installing the iOS App:**
```bash
# In the iPhone repo
cd ../Breakroom-iPhone

# Generate Xcode project (required after pulling changes)
xcodegen generate

# Build for simulator
xcodebuild -scheme Breakroom -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  build

# Copy built app to BreakTest/apps/ (after successful build)
cp -R ~/Library/Developer/Xcode/DerivedData/Breakroom-*/Build/Products/Debug-iphonesimulator/Breakroom.app \
  ../BreakTest/apps/
```

**Switching iOS Environment:**
The iOS app environment is controlled by `switch-env.sh` in the iPhone repo:
```bash
cd ../Breakroom-iPhone
./switch-env.sh test         # For E2E tests (local backend + test database)
./switch-env.sh local-prod   # Local backend + production database
./switch-env.sh dev          # EC2 dev server
./switch-env.sh production   # EC2 production server
```

**Starting iOS Simulator Manually:**
```bash
# Boot simulator
xcrun simctl boot "iPhone 17 Pro"

# Open Simulator app
open -a Simulator
```

**Available iOS Simulators:**
- iPhone 17 Pro (iOS 26.2) — default
- iPhone 17 Pro Max (iOS 26.2)
- iPhone Air (iOS 26.2)
- iPad Pro 13-inch (M5) (iOS 26.2)

## Project Structure

```
BreakTest/
├── config/                    # WebdriverIO configurations (one per platform)
│   ├── wdio.web.conf.ts
│   ├── wdio.android.conf.ts
│   └── wdio.ios.conf.ts
├── pages/                     # Page Object Model (POM) classes
│   ├── web/                   # Web page objects (CSS selectors, WebdriverIO browser API)
│   ├── android/               # Android page objects (UiSelector resource IDs)
│   └── ios/                   # iOS page objects (XCUITest selectors)
├── test/                      # Test specs organized by platform
│   ├── web/                   # Web .spec.ts files
│   ├── android/               # Android .spec.ts files
│   ├── ios/                   # iOS .spec.ts files
│   └── data/
│       └── testUsers.ts       # Shared test credentials
├── database/                  # DB management scripts
│   ├── setup.ts               # Creates/resets breakroom_test with seed users
│   ├── sync-schema.ts         # Syncs schema from production or dev DB
│   ├── schema.sql             # Schema file written by sync-schema.ts
│   └── .db-state.json         # Tracks last sync timestamp and source
├── reporters/
│   └── BreakroomReporter.ts   # Custom WDIO reporter — posts results to Breakroom API
├── utils/
│   ├── ensureTestEnv.ts       # Checks/starts Docker test environment
│   └── testEmailReader.ts     # Reads test email accounts (for verification flows)
├── apps/                      # Mobile app binaries (not committed)
│   ├── breakroom-debug.apk        # Android debug build → http://10.0.2.2:3001/ (local Docker)
│   ├── breakroom-dev.apk          # Android dev build → https://test.dev.prosaurus.com/
│   ├── breakroom-productionTest.apk  # Android production-test build
│   └── Breakroom.app              # iOS app bundle (Mac Mini only)
├── demos/                     # Demo recording setup
├── logs/                      # Appium server logs (generated at runtime)
├── allure-results/            # Allure reporter output (generated at runtime)
└── scripts/                   # Shell helpers for environment management
```

## Related Repositories (Sibling Folders)

| Repo | Platform | Tech Stack |
|------|----------|------------|
| `../Breakroom` | Web frontend + Express backend | Vue 3 + Node.js |
| `../Breakroom-Android` | Native Android app | Kotlin + Jetpack Compose |
| `../Breakroom-iPhone` | Native iOS app | Swift 6.0 + SwiftUI |

> **Note:** On the Windows PC, the Android and iPhone repos may be named `../Android` and `../iPhone`. Use the paths listed in the Machine-Specific Context section for your current machine.

When adding or modifying tests, check the corresponding app code for current element IDs, API contracts, and feature implementations.

## Common Commands

### Run Tests

```bash
# Web
npm run test:web                  # Web tests against local environment
npm run test:web:dev              # Web tests against dev environment
npm run test:web:production       # Web tests against production
npm run test:web:headless         # Headless Chrome (CI-friendly)
npm run test:web:fresh            # Reset DB then run web:dev tests

# Android (requires connected device or emulator + APK in ./apps/)
# NOTE: Use TEST_ENV=local (debug APK + local Docker) — remote test servers are often down.
# Run via Bash tool; Windows cmd.exe does not support the TEST_ENV= prefix syntax.
TEST_ENV=local npx wdio run ./config/wdio.android.conf.ts
TEST_ENV=dev npx wdio run ./config/wdio.android.conf.ts
npm run test:android:production   # Android tests against production

# iOS (Mac Mini only — requires manual Appium start)
npm run test:ios                  # iOS tests against dev
npm run test:ios:dev
npm run test:ios:production

# All (web + android)
npm run test:all                  # Both platforms, dev
npm run test:all:production       # Both platforms, production
```

### Database

```bash
npm run db:setup                  # Drop/recreate breakroom_test + seed test users
npm run db:sync-schema            # Pull schema from dev DB into schema.sql
npm run db:sync-schema:production # Pull schema from production DB
npm run db:sync-schema:dry-run    # Preview schema changes without applying
npm run db:state                  # Show last sync timestamp and source
```

### Reporting

```bash
npm run allure:generate           # Generate Allure HTML report from allure-results/
npm run allure:open               # Open Allure report in browser
npm run allure:report             # Generate + open

npm run lint                      # TypeScript type-check (no emit)
npm run clean                     # Delete allure-results/, allure-report/, dist/, logs/
```

### iOS — Manual Appium Start (Mac Mini)

iOS does NOT auto-start Appium (unlike Android). Before running iOS tests:

```bash
npx appium --base-path / --address localhost --port 4723
```

Then in a separate terminal: `npm run test:ios`

## Testing Workflow

### Always Report Results to Production

Test results are **always** posted to `https://www.prosaurus.com` (the production Breakroom instance) regardless of which environment the tests run against. This ensures all results — whether from a dev, local, or production test run — are visible in one place at the Prosaurus admin panel (`/admin/test-results`).

The `BREAKROOM_API_URL` in each `.env.test.*` file should always point to `https://www.prosaurus.com/api/test-results`. The `TEST_ENV` variable controls *which app* is being tested; it does not affect where results are sent.

### Full Suite vs. Single-Test Iteration

**Running the full suite:**
Run all tests sequentially when doing a baseline check or after a potentially broad change. Log all passes and failures.

```bash
npm run test:web:dev
npm run test:android:dev
```

**Fixing broken tests — one at a time:**
When the full suite reveals failures, fix them one test at a time. Run only the broken spec in a tight loop — make a change, re-run that single spec, observe the result, repeat — until it passes. Do not re-run the full suite until all broken tests have been individually fixed and verified.

Run a single spec file:
```bash
# Web
wdio run config/wdio.web.conf.ts --spec test/web/login.spec.ts

# Android
wdio run config/wdio.android.conf.ts --spec test/android/login.spec.ts

# iOS (Mac Mini only)
wdio run config/wdio.ios.conf.ts --spec test/ios/login.spec.ts
```

**The rule:** If 5 out of 60 tests fail, fix test #1 completely before touching test #2. Only re-run the full suite once all 5 are individually verified green.

## Environments

The `TEST_ENV` variable selects the environment config file:

| `TEST_ENV` | Config file | Web Base URL | Android APK | Backend |
|------------|-------------|--------------|-------------|---------|
| `local` | `.env.test.local` | https://test.prosaurus.com:8443 (local Docker) | `breakroom-debug.apk` → `http://10.0.2.2:3001/` | Local Docker |
| `dev` | `.env.test.dev` | https://test.dev.prosaurus.com | `breakroom-dev.apk` → `https://test.dev.prosaurus.com/` | Dev EC2 |
| `production` | `.env.test.production` | https://test.prosaurus.com | `breakroom-productionTest.apk` → `https://test.prosaurus.com/` | Production EC2 |

All environments target `breakroom_test` as the test database.

**Recommended for Android on this PC:** `TEST_ENV=local` using the local Docker backend. The dev EC2 backend (`test.dev.prosaurus.com`) is often returning 502, and the production test server (`test.prosaurus.com`) is frequently unreachable.

**Building and installing the debug APK:**
```bash
# In the Android repo — active.properties must have: BASE_URL=http://10.0.2.2:3001/
# Mac path: ../Breakroom-Android | Windows path: ../Android
cd ../Breakroom-Android
./gradlew assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk ../BreakTest/apps/breakroom-debug.apk

# Install on the emulator (Appium with fullReset=false may not reinstall automatically)
adb install -r ../BreakTest/apps/breakroom-debug.apk
```

## Test Users

Defined in `test/data/testUsers.ts` and seeded by `database/setup.ts`:

| Role | Handle | Email | Password |
|------|--------|-------|----------|
| Admin | `testadmin` | `testadmin@test.local` | `TestPass123` |
| Standard | `testuser` | `testuser@test.local` | `TestPass123` |
| Unverified | `testunverified` | `testunverified@test.local` | `TestPass123` |
| Greywire member | `testmember` | `testmember@test.local` | `TestPass123` (owns the claimed pedal `00000000000000B1`; the only seeded Greywire member) |
| Invalid (not seeded) | `nonexistent` | `nonexistent@test.local` | `WrongPassword!` |

Always import from `test/data/testUsers.ts` — never hardcode credentials in specs.

## Test Specs

Each feature has a spec file for each active platform. All three platforms cover the same scenarios:

| Spec file | Feature |
|-----------|---------|
| `login.spec.ts` | Login form display, invalid creds, valid login (standard + admin), navigate to signup |
| `signup.spec.ts` | User registration |
| `logout.spec.ts` | Logout flow |
| `navigation.spec.ts` | Navigation between screens |
| `chat.spec.ts` | Chat functionality |
| `chat-notifications.spec.ts` | Notification behavior (web only) |
| `chat-block.spec.ts` | Blocking someone hides their messages in a room, and unblocking on Friends brings them back (web, `TEST_ENV=local` only: the other person posts through `localhost:3001`) |
| `forgot-password.spec.ts` | Password recovery |
| `sessions.spec.ts` | Sessions/activity feature |
| `collections.spec.ts` | Collections management (create, read, update, delete) |
| `widget.spec.ts` | Widget functionality |
| `greywire.spec.ts` | Greywire community (web only): any full account gets in, each pedal serial claims once, rooms and bands stay on their own site, the claim page |

### Greywire community suite

The Breakroom backend also serves the Greywire community (community.greywirestudio.com), picking the site from the Host header or an `X-Site` header. `greywire.spec.ts` needs a Greywire host to open in the browser, so it only runs where `GREYWIRE_BASE_URL` is set, and is skipped elsewhere:

- **Local Docker (`TEST_ENV=local`):** set `GREYWIRE_BASE_URL=https://local.greywirestudio.com:8443` in `.env.test.local`. The wdio web config maps `local.greywirestudio.com` to 127.0.0.1, so no hosts-file entry is needed; the test nginx and Vite accept that name.
- **API checks** go to `BASE_URL` with `X-Site: greywire`, the way a native app picks the site.
- **Test data:** the spec adds its own pedal serials (prefix `BE57`, model `BreakTest Pedal`) and removes them, any grants, Greywire room memberships and its band afterwards. The Greywire starter rooms come from `seed-data.sql`.
- **Claim limit:** the backend allows 10 failed claims per user per hour, in memory. Each run uses two of testuser's, so after five runs in an hour claims fail with "Too many attempts". Restart the `backend-test` container to reset it.

### Greywire Android suite

The Greywire Studio app (`../GreywireAndroid`, package `com.cherryblossomdev.greywire`) has its own config, `config/wdio.greywire-android.conf.ts`, specs in `test/greywire-android/` and page objects in `pages/greywire-android/` (built on `pages/android/BasePage.ts`). It installs `../GreywireAndroid/app/build/outputs/apk/debug/app-debug.apk` (or `APP_PATH`), whose backend is GreywireAndroid's `environments/active.properties`: the local Docker test backend (`http://10.0.2.2:3001/`) by default, so `TEST_ENV` defaults to `local`. Build the APK fresh first (`./gradlew.bat assembleDebug --rerun-tasks` in GreywireAndroid); a stale one fails the catalog tests.

```bash
TEST_ENV=local npx wdio run ./config/wdio.greywire-android.conf.ts
```

(`npm run test:greywire-android` does the same.) The npm scripts set `TEST_ENV` through `scripts/with-env.js`, so they work in Windows `cmd` as well as a POSIX shell.

| Spec | Covers |
|------|--------|
| `login.spec.ts` | Login screen, wrong password, sign in to Home, still signed in after a restart, sign out from Profile |
| `home.spec.ts` | Member state with the pedal (testmember), the catalog's main and upcoming pedals, My Pedals (serial, "Oct 2026"), not-a-member state (testuser) |
| `claim.spec.ts` | As testuser: an unknown serial refused, a taken serial (testmember's) offers Request a transfer, claiming `00000000000000A2` makes a member; A2 is given back before and after |
| `navigation.spec.ts` | Every bottom tab opens its screen; Back from a tab goes to Home |
| `friends.spec.ts` | As testmember, with testadmin through the API: Find, send and cancel a request, accept, decline, remove, block from the profile and unblock |
| `chat.spec.ts` | As testmember, with testuser through the API: send, edit and delete a message, a live message and reporting it, a blocked person's messages hidden until they're unblocked, a DM, its answer and a photo's preview in the list, create a room, invite and delete it, accept a room invite and leave |
| `profile.spec.ts` | As testuser: name and bio, music bio and the musician-only switch, an instrument, a profile band, a notification setting; all put back afterwards |
| `lyric-lab.spec.ts` | As testmember: a quick idea promoted to a song, a song and its lyrics, a collaborator (testadmin), a deleted song's lyrics becoming ideas, a song shared as a viewer |
| `transfers.spec.ts` | As testmember, with testadmin through the API: an unknown username, offer and cancel, accept an offer, approve and decline a request. Uses its own two pedals (model "BreakTest Transfer") |
| `sessions.spec.ts` | As testmember: play, rate, comment and reply, edit details, delete, and recording in the app then uploading. Recordings are deleted through the API, which removes their S3 files |
| `bands.spec.ts` | As testmember: create, edit and delete a band, accept and decline an invite, leave, invite by username and by email, remove a member, a set list (songs, drag to reorder, rename), the band page and publishing |

- Each run makes two failed claims as testuser, which count toward the backend's 10 per hour (see above).
- `scrollTo` in `GreywirePage.ts` swipes the middle of the window and stops when the screen stops changing: `UiScrollable.scrollIntoView` missed elements in Compose rows, and `mobile: scrollGesture` returns false on Compose screens even when it scrolled.
- `utils/greywireTestData.ts` has the database access and `ApiUser`, the person on the other side (API calls to `GREYWIRE_API_URL`, `http://localhost:3001` by default). What the specs create starts with "BreakTest", and clean-up removes only that (and friendships between the two test users).
- To check something is gone use `waitGone`, not `waitForDisplayed({ reverse: true })`: UiAutomator2 takes 10 seconds to report a stale element.
- The config sets `enforceAppInstall`: without it Appium keeps an installed app with the same version name, however old.
- **Two emulators at once** (about half the time): start both, then `scripts/run-greywire-android.sh` splits the specs, one wdio process each (`ANDROID_UDID`, `DEVICE_NAME`, `PLATFORM_VERSION`, `APPIUM_PORT`). Keep `home`, `claim` and `transfers` on the same one: they depend on who owns which pedal. Logs go to `logs/greywire-a.log` and `-b.log`; `REPORT=0` doesn't post the results.
- **Emails in tests**: with `NODE_ENV=test` the backend sends nothing. The last email to each address is at `GET /api/auth/test-emails/mail-<address>` (since 2026-12-24; the sign-up, reset and pedal transfer emails keep their own file names). Against a backend older than that, band invites send real email.
- `fill` checks what it typed: on a field that already has text the driver can type before Compose has cleared it.
- Suites are titled "Greywire Android - ..." and report with platform `android`.

## Page Object Model (POM)

Each platform has its own `BasePage` and concrete page classes in `pages/<platform>/`. Tests import singleton instances:

```typescript
import LoginPage from '../../pages/android/LoginPage';
```

### Web (`pages/web/`)
- Elements: CSS selectors via WebdriverIO `$()` / `$$()`
- Global: `browser` (WebdriverIO global)
- Base URL controlled by `baseUrl` in wdio config

### Android (`pages/android/`)
- Elements: `this.rid('resource-id')` → `UiSelector().resourceId(id)`
- The Android app sets `testTag` + `testTagsAsResourceId = true` in Compose, which maps `Modifier.testTag("foo")` directly to the resource ID `"foo"`
- Global: `driver` (Appium/WebdriverIO)
- `BasePage.dismissEulaIfPresent()` — call after login; accepts EULA if it appears for fresh users

### iOS (`pages/ios/`)
- Elements: XCUITest selectors
- Global: `driver`
- iOS test config passes launch args: `-CLEAR_AUTH_STATE YES -TEST_API_URL <url>`
- `appium:autoAcceptAlerts: true` handles OS permission dialogs automatically

## Android Test Lifecycle

Each Android spec uses this `beforeEach` pattern to reset app state:

```typescript
beforeEach(async () => {
    await driver.terminateApp('com.cherryblossomdev.breakroom');
    await driver.pause(2000); // Let ChatService and sockets fully stop
    await driver.execute('mobile: clearApp', { appId: 'com.cherryblossomdev.breakroom' });
    await driver.activateApp('com.cherryblossomdev.breakroom');
    await LoginPage.waitForScreen(90000);
});
```

`clearApp` resets runtime permissions each cycle, so the OS notification permission dialog appears on every launch. `LoginPage.waitForScreen()` grants this permission programmatically before the test runs.

## Android Capabilities

```typescript
platformName: 'Android'
appium:deviceName: 'Pixel_7_API_34'    // override with DEVICE_NAME env var
appium:platformVersion: '14'            // override with PLATFORM_VERSION env var
appium:automationName: 'UiAutomator2'
// APK selected by TEST_ENV:
//   local      → breakroom-debug.apk (http://10.0.2.2:3001/ — local Docker)
//   dev        → breakroom-dev.apk (https://test.dev.prosaurus.com/)
//   production → breakroom-productionTest.apk (https://test.prosaurus.com/)
appium:appPackage: 'com.cherryblossomdev.breakroom'
appium:appActivity: '.MainActivity'
appium:noReset: false   // clears app data each session but does NOT reinstall APK
appium:fullReset: false // set to true only if you need to force a fresh install
appium:autoGrantPermissions: true
appium:newCommandTimeout: 240
```

Appium auto-starts on port 4723 when Android tests run (via `@wdio/appium-service`).

## iOS Capabilities

```typescript
platformName: 'iOS'
appium:deviceName: 'iPhone 17 Pro'      // override with DEVICE_NAME env var
appium:platformVersion: '26.2'          // override with PLATFORM_VERSION env var
appium:automationName: 'XCUITest'
appium:app: './apps/Breakroom.app'      // override with APP_PATH env var
appium:bundleId: 'com.cherryblossomdev.Breakroom'
appium:autoAcceptAlerts: true
appium:newCommandTimeout: 240
```

Appium must be started manually before iOS tests (see above).

## Reporting

### Spec Reporter
Live terminal output during test runs.

### Allure Reporter
Writes JSON to `allure-results/`. Run `npm run allure:report` to generate and open the HTML report. Screenshots are attached automatically on test failure.

### BreakroomReporter (custom)
Posts results to the Breakroom backend after each run via `POST /api/test-results/runs/bulk`. Includes platform, environment, git branch, commit hash, and per-suite/per-test results. Configured via:

- `BREAKROOM_API_URL` — e.g. `https://www.prosaurus.com/api/test-results`
- `BREAKROOM_TEST_API_KEY` — API key for authentication

Results are visible in the Breakroom admin panel at `/admin/test-results`.

## Database Management

`breakroom_test` is an isolated copy of the production schema with seeded test data.

### setup.ts
Drops and recreates `breakroom_test` from `database/schema.sql`, inserts system data (groups, permissions, chat rooms), and seeds the three test users with SHA-256 password hashes matching the Breakroom hashing algorithm.

### sync-schema.ts
Connects to the source database (dev or production), extracts the schema, sorts tables by foreign key dependency order, and writes `database/schema.sql`. Tables excluded from sync (test infrastructure only): `test_cases`, `test_runs`, `test_suites`.

Run `db:sync-schema` whenever the production schema changes before running `db:setup`.

## TypeScript Configuration

- Target: ES2022, Module: CommonJS
- Strict mode enabled
- Source includes: `test/**`, `config/**`, `pages/**`, `database/**`
- Types: `node`, `@wdio/globals/types`, `expect-webdriverio`, `mocha`
- Run `npm run lint` to type-check without compiling

## Key Conventions

1. **Selectors live in page objects.** Never put selectors directly in spec files.
2. **Test isolation:** `beforeEach` resets app/browser state completely. Tests must not depend on prior test state.
3. **Unique identifiers:** Tests that create content (sessions, collections, etc.) use `Date.now()` in names to avoid cross-test collisions.
4. **`driver` vs `browser`:** Mobile tests use `driver`; web tests use `browser`. Both are WebdriverIO globals but refer to different sessions.
5. **Timeouts:** Web Mocha timeout is 60s; Android/iOS is 120s. `waitForDisplayed` default is 10s (web) or 30s (mobile).
6. **Platform parity:** When adding a feature test, add it to all three platforms unless the feature is platform-specific.
