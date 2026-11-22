# Guru Electronic POS — Android + Supabase Cloud Sync

This is the source project recovered from the user's previous Guru Electronic POS work. It includes an Android WebView shell, POS interface, local cache, Supabase Auth login, product synchronization, realtime product updates, Excel/CSV import, OCR-based price/stock list import, and a staff sale stock-decrement RPC.

## Current implementation limits
- Product price/stock/product metadata sync is implemented in the client.
- Excel/CSV and OCR imports are available in the interface.
- The current code stores its offline cache on each device. It does not yet provide a fully tested cross-device image-storage workflow for product photos.
- The source ZIP is not a compiled APK. Owner/staff account provisioning and two-device testing are still required before production use.

## Supabase setup
1. The existing Supabase project has been restored and is active. The `stores`, `profiles`, and `products` tables, row-level security policies, Realtime publication entry, and stock-decrement RPC have been deployed and verified. Do not run the schema again on this existing project.
2. In Supabase Authentication → Users, create the owner and staff accounts using private credentials. Do not share passwords in chat.
3. Copy each Auth user's UUID. In Supabase SQL Editor, create one store and one profile per account, using the same store UUID. Example SQL statements are at the bottom of `supabase_schema.sql`. Set the owner's role to `owner` and the staff member's role to `staff`.
4. The app is preconfigured with this Supabase project URL and its public publishable key. Open More → Settings → Cloud sync and press Login.
5. Sign in as the owner on one device, add a test product, then sign in as staff on a second device. Verify the product appears and owner price/stock changes update on the staff device.

Never place a Supabase `service_role` or secret key in this Android app.

## Build an APK without Android Studio (GitHub Actions)
1. Create a new private GitHub repository named `GuruElectronicPOS` and upload the contents of this folder (the files inside this folder, not the enclosing folder). Do not upload this project into an unrelated repository.
2. Push the files to the `main` branch.
3. Open the repository's Actions tab. Run **Build Guru Electronic POS APK** if it did not start automatically.
4. Open the successful workflow run and download the `GuruElectronicPOS-debug-apk` artifact. Extract it to get `app-debug.apk`.
5. Install that debug APK on your test phones. Both phones must use the same Supabase project and store, but different Auth accounts.

The workflow builds a debug/test APK. A signed release APK for distribution requires a signing key and a separate release build configuration. Keep the signing key private and backed up.

## Project files
- `supabase_schema.sql` — database schema and row-level security
- `app/src/main/assets/index.html` — POS user interface and cloud client
- `app/src/main/java/.../MainActivity.kt` — Android WebView and file chooser
- `.github/workflows/build-apk.yml` — cloud APK build workflow
