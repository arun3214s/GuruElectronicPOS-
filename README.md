# Guru Electronic POS — Android + Supabase

Android POS starter app for shared inventory between an owner and staff accounts.

## Implemented in this repository
- Android WebView application shell.
- Supabase email/password sign-in.
- Owner product create, edit and delete.
- Staff product browsing and one-item sale action.
- Realtime product change subscription.
- Smart import preview for JPG/JPEG/PNG, PDF, XLS/XLSX and CSV using browser OCR/text extraction.
- Owner category selection, existing-product comparison, per-row price/stock choices, duplicate matching and explicit confirmation before database upsert.
- Product image URL field.
- GitHub Actions debug APK build (no Android Studio required).

## Important setup status
The Supabase project is configured in the app with its project URL and a public publishable key. The Supabase project was still restoring when this code was added, so its database schema and policies have **not yet been verified or deployed from this session**. Do not create owner/staff accounts or use this app with real stock until the schema is applied and tested.

After the Supabase project becomes healthy:
1. Apply `supabase_schema.sql` once to the intended Supabase project using a migration.
2. Verify the `stores`, `profiles`, and `products` tables, RLS policies, Realtime publication and `apply_sale_stock` RPC.
3. In Supabase Authentication → Users, create one owner account and one staff account. Keep passwords private.
4. Copy each Auth user's UUID. In Supabase SQL Editor, create one store and one profile per account, using the same store UUID. Example statements are at the bottom of `supabase_schema.sql`. Assign role `owner` to the owner and `staff` to the staff account.
5. Install the APK on two test devices. Sign in as owner on one and staff on the other. Test add/edit/delete, realtime updates, spreadsheet import and stock decrement before real use.

Never put a Supabase `service_role` or secret key in the Android app. The publishable/anon key is intended for client apps and relies on correctly configured RLS.

## Build APK without Android Studio
1. Open the repository's **Actions** tab.
2. Select **Build Guru Electronic POS APK** and open the latest run.
3. Wait for the run to finish successfully.
4. Download the `GuruElectronicPOS-debug-apk` artifact and extract `app-debug.apk`.
5. Install the debug APK on Android test devices.

This workflow creates a debug/test APK, not a signed production release. A release build needs a securely managed signing key and additional release configuration.

## Current limitations
- Spreadsheet imports expect headers `name`, `price`, and `stock`; optional headers include `model` and `cost`. Image/PDF OCR currently handles clearly separated text rows; complex layouts, handwriting, and uncertain OCR require manual checking and are not guaranteed to extract perfectly. No rows are saved before owner confirmation.
- The exact supplied Guru logo image is not in the repository files currently available to this session, so branding asset restoration remains blocked until the original image is provided.
- Product images are currently stored as URLs; direct image upload to Supabase Storage is not implemented.
- Offline editing, receipt printing, barcode scanning, tax/invoice configuration and full sales history are not implemented.
- The smart importer has not yet passed device-level tests for each file format or two-device end-to-end tests. The current APK build is a debug/test build. Do not treat it as production-ready until those checks pass.

## Key files
- `supabase_schema.sql` — database schema and row-level security
- `app/src/main/assets/index.html` — POS UI and Supabase client
- `app/src/main/java/com/guruelectronic/pos/MainActivity.kt` — Android WebView and file picker
- `.github/workflows/build-apk.yml` — cloud APK build
