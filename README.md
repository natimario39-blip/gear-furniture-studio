# GEAR FURNITURE STUDIO

Furniture design, cutting optimisation, remnant inventory and workshop management, built mobile-first for Android.
Company: GEAR Electromechanical Engineering.

## What is in this package

| Path | What it is |
|---|---|
| `src/core.js` | Calculation engine, no dependencies: design generators for 23 furniture categories, panel and edge-banding calculator, hardware calculator, manufacturing checks, 2D sheet cutting optimiser (guillotine for panel saws and MaxRects nesting for CNC), 1D solid-wood optimiser, remnant matching, serial numbers, costing, QR encoder, Ethiopian phone and calendar, roles, license states |
| `src/app.js`, `src/index.html` | The mobile app (English and Amharic, light and dark themes) |
| `src/sw.js`, `src/manifest.webmanifest`, `src/icon.svg` | PWA: offline app shell, installable |
| `build.mjs` | Bundles everything into `www/index.html` |
| `db/schema.sql` | Multi-tenant PostgreSQL schema with Row-Level Security, license enforcement, the 5-device limit, remnant serials, optimistic versioning for offline sync, audit triggers |
| `db/test_rls.sql`, `db/run_db_tests.sh` | Security tests that run against a real PostgreSQL server |
| `test/core.test.js` | Automated tests for calculations and the optimiser |
| `capacitor.config.json`, `package.json`, `.github/workflows/android-apk.yml` | Android APK packaging (Capacitor) and a GitHub Actions build |
| `.env.example` | Server-side settings needed for the cloud version |

## Run it

```bash
node build.mjs            # creates www/index.html
# open www/index.html in Chrome, or serve the folder:
npx serve www             # (any static server) then open on your phone on the same Wi-Fi
```

Run the tests:

```bash
node --test test/         # 25 engine tests
bash db/run_db_tests.sh   # needs PostgreSQL 14+ installed (initdb, pg_ctl, psql)
```

## Build the Android APK

**On GitHub (no computer setup):** push this folder to a GitHub repository. The workflow in `.github/workflows/android-apk.yml` runs the tests, builds the app, creates the Android project, adds the camera permission and builds a debug APK. Download it from the run's **Artifacts** section.

**On your computer** (Node 20, JDK 17, Android SDK):

```bash
npm install
npx cap add android
npm run android:apk       # APK: android/app/build/outputs/apk/debug/app-debug.apk
```

For Play Store release, create a signing key and run `./gradlew assembleRelease` with signing settings in `android/app/build.gradle`.

## Status

### Working now (tested)
- **Designer:** 23 templates (kitchen base/wall/run, wardrobes incl. sliding, TV stand, shoe cabinet, bookshelf, office/bathroom/display cabinets, dresser, shop counter, reception and office desks, dining table and chair, bed frame, interior and panel doors, door frame, window frame, custom). Exact millimetre sizes, partitions, shelves, doors, drawers, plinth, materials per part group.
- **Editable geometry:** every panel is a real 3D box; tap to select, edit position/size/material, add, duplicate, delete. Touch 3D viewer (rotate, pinch zoom, front/side/top/3D views, hide doors). Warning parts outlined red.
- **2D drawings** with overall and shelf-spacing dimensions; SVG and DXF export.
- **Calculator:** cut list with grain and edge banding, edge-banding metres with waste, drawer box sizes from slide length and clearance, hinge count and positions, handles, slides, shelf pins, screws, cam fittings, production time, full cost and price with margin, discount and 15% VAT (all configurable).
- **Checks:** long unsupported shelves, thin carcass, wide doors, door thickness for cup hinges, hinge-table limits, door overlap, drawer clearance and slide depth, panels larger than the sheet, unplaced parts. Shown as guidance, not certification.
- **Cutting optimiser:** a genuine 2D bin-packing engine. Panel-saw mode makes guillotine-cuttable layouts (verified by test) with ordered cut instructions; CNC mode uses MaxRects nesting. Kerf, edge trim, grain (no rotation), stored remnants first, defect areas avoided, several heuristics tried and the best kept. Per-sheet visual layouts, sheets needed, usage, waste and kept offcuts. CSV and DXF export, printable cutting list. Solid wood gets 1D length optimisation.
- **Remnants:** serials like `MDF-18-WH-000125`, all requested fields, photo, defects, statuses, rack/shelf map, search by material and minimum size, parent-child history, QR labels (encoder verified with OpenCV), scan by camera (Android Chrome/APK via BarcodeDetector), from photo, or typed serial. Photo-only sizes are flagged unverified. Reserve remnants for a project; "Cutting done" marks them Used, deducts sheets from stock and registers new offcuts with new serials linked to their parent.
- **Inventory:** stock items, purchases, use, adjustments, reorder alerts, movement history, sheet material sizes and prices, CSV export.
- **Production:** 13 stages, assignee, dates, status, progress, notes, photos; workers see only jobs for their role; managers see all.
- **Customers and sales:** Ethiopian phone validation, project history, quotations, convert to invoice, deposits and payments, balances, printable quotation and invoice (Save as PDF), customer approval moves the job forward.
- **Reports:** sales by month, cost, profit, stage distribution, waste per project, remnant reuse, staff activity, date filters, CSV.
- **Staff:** 9 roles with permissions, invitation, owner activation.
- **Assistant:** answers in English or Amharic from the project's real data and your rules: dimension review, waste reduction (tries the other machine mode), hardware, materials, cutting plan, quote summary.
- **Offline:** everything is stored on the phone (IndexedDB); every change gets a version number and goes into a sync queue; backup and restore as JSON.
- **Database security (tested on PostgreSQL):** tenant reads and writes isolated by RLS, cross-tenant insert/update/delete blocked, cross-tenant foreign keys blocked, no data without tenant context, unpaid workshops cannot write, 6th device rejected, stale offline edits rejected as conflicts, audit log, Super Admin can manage licenses but cannot read workshop business data, monthly payment approval extends the license by the months paid (1, 3, 6 or 12).

### Added in this round
- **Edge-banding thickness deduction:** cut sizes subtract the banding (fronts 2 mm, carcass 1 mm by default, configurable, can be switched off) so finished sizes are exact. The parts list shows both cut and finished sizes.
- **Panel labels:** one printable label per cut panel with a QR code, part number and colour (matching the cutting map), cut and finished size, edge-banding diagram, grain and material. Scanning a panel label opens its project.
- **Full Amharic:** part names, checks, cutting instructions, stock categories, permissions, colours and the sample data switch with the language. The Amharic font is bundled into the APK build when `@fontsource/noto-sans-ethiopic` is installed (done automatically by `npm install`).

### Interactive designer (cabinets, wardrobes, shelving, kitchen units)
- **Front-view editor with dimensions on the drawing:** overall width, height and depth, every section width and every shelf gap; tap any number to change it (mm or cm).
- **Per section:** shelves − / +, shelf depth (full, 40, 30, 20 or any value; at the back or front), drag a shelf to move it, drawers − / + (outside or behind a door, height adjustable), door none / full / top / bottom / two, overlay or inset, opening side, glass, hanging rail, fixed or automatic width; add or remove sections; undo.
- **3D:** rotate, front / side / back views, open the doors and pull the drawers, hinge cups and plates at their real positions, handles, legs and decoration drawn on the model.
- **Fittings catalogue:** handles, hinges, slides, legs, edge banding (fronts and carcass separately, thickness feeds the cut sizes), wardrobe rail and decoration, each with a picture and price; add your own items with a photo.
- **Colour / laminate:** separate carcass, front and back colours; add new laminate colours.
- Everything flows into the cut list, cutting plan, offcut matching and price.

### Not built yet
- **The cloud API server** (sign-in, password hashing, sessions, file storage, the sync endpoint). The database it would use is done and tested; the app currently runs as a single-workshop offline app. The sync queue is filled but nothing sends it yet.
- **Super Admin dashboard UI.** The database functions and permissions exist (`approve_payment`, `license_status`, `gfs_admin` role); the screens do not.
- **Real payment verification.** Payments are recorded for manual review. Telebirr/bank automatic verification needs a provider API and credentials.
- **Cloud AI model** for free-form questions (needs an API key on the server). The built-in assistant works offline from project data.
- **CNC machine postprocessors** (G-code). DXF export exists; machine-specific output must be added per machine and verified before production.
- **Ethiopian calendar** is used for date display in Amharic mode; date entry is still Gregorian.
- **Automated backups** of the cloud database (configure at the hosting provider).

### Known limitations
- In this preview, downloads, printing and the live camera may be blocked; they work in the installed APK / PWA. A copy-to-clipboard fallback is shown.
- Seeded demo data (customers, projects, remnants, prices) is sample data. Reset or replace it under More → Backup.
- "Acting as" in More switches roles on one device for demonstration; with the server each person signs in separately.
- Engineering checks are configurable guidance and are not a structural certification.

## Test results (this build)
- `node --test test/` — 25 passed, 0 failed (includes 50 randomised optimiser runs checked for overlaps, kerf, bounds and guillotine-cuttability).
- `db/run_db_tests.sh` — 12 security checks passed on PostgreSQL.
- QR encoder — 120 payload lengths decoded correctly with OpenCV.
- Headless browser walkthrough at 390×844 — every tab, editor pane, cutting completion, remnant registration, scan by serial, customer and payment, stage advance, assistant, role switch, Amharic, reload persistence and dark theme ran with no script errors.
