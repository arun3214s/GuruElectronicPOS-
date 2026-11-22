# Build and install Guru Electronic POS

## No Android Studio route
Use the included GitHub Actions workflow:
1. Create a new private GitHub repository named `GuruElectronicPOS`, then upload the contents of this project folder to that repository. Do not upload this project into an unrelated repository.
2. Push to `main`.
3. Open Actions → Build Guru Electronic POS APK.
4. Download the `GuruElectronicPOS-debug-apk` artifact from a successful run.
5. Extract and install `app-debug.apk` on test devices.

## Android Studio route
Open this folder in Android Studio, allow Gradle sync, then select Build → Build Bundle(s) / APK(s) → Build APK(s). The debug APK is under `app/build/outputs/apk/debug/`.

## Before staff use
Provision owner/staff Auth users and profiles as described in README.md, then test realtime product edits and staff sales on two separate devices. Do not distribute a production release until the security policies, stock flow, backup process, and device tests have been reviewed.
