# Build and install Guru Electronic POS

## Build without Android Studio
1. Open this repository's **Actions** tab.
2. Select **Build Guru Electronic POS APK**.
3. Open the latest run and wait for a successful result.
4. Download the `GuruElectronicPOS-debug-apk` artifact.
5. Extract and install `app-debug.apk` on Android test devices.

## Supabase setup before testing
The project was still restoring when the app source was added. First verify that the Supabase project is healthy, then apply `supabase_schema.sql` once and verify the tables, row-level security, Realtime and stock RPC. Create separate owner/staff Auth accounts and matching profiles in the same store. Never share passwords or put a service-role key in the APK.

## Test before real use
Test owner product creation/edit/deletion, staff read access, realtime updates between two devices, spreadsheet import and stock decrement. The current build is a debug/test APK. It is not a signed production release.
