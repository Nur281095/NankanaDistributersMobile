# First Google Play release

This project is prepared for the first Google Play upload.

## Release identity

| Item | Value |
| --- | --- |
| App name | Al Basit Traders |
| Android package name | `com.albasit.nankanaDistributers` |
| First version name | `1.0.0` |
| First version code | `1` |
| Android target SDK | 36 (Android 16) |
| Upload artefact | `build/app/outputs/bundle/release/app-release.aab` |

For every later Play upload, increase the number after `+` in `pubspec.yaml`. For example, the next version can be `1.0.1+2`. Google Play will reject an upload whose version code is not higher than the prior uploaded bundle.

## Signing key: keep it safe

The release bundle is signed with the upload key at `android/upload-keystore.jks`; its local configuration is `android/key.properties`.

Both are deliberately ignored by Git. Back up both files together in a secure encrypted location or password manager attachment before publishing. Never commit them, email them, or put them in a public drive. Losing the key can require an upload-key reset in Play Console.

The current upload certificate SHA-1 is:

`D1:B0:B3:E4:5E:D2:FF:CE:54:EE:CE:83:D7:EF:A7:AC:7F:4F:F3:BF`

The current upload certificate SHA-256 is:

`36:ED:7A:D1:AC:BB:AC:4F:6C:63:B4:9B:6B:94:86:C6:7F:FC:B2:89:A0:74:4D:85:4E:4B:7F:EA:38:CB:35:4B`

## Build again on this Mac

Open a new terminal and run:

```bash
cd /Users/Apple/Desktop/Personal/NankanaDistributers/mobileapp
export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"
flutter analyze
flutter build appbundle --release
```

Upload the resulting `.aab`, not an APK, to Google Play.

## Before completing the Play Console forms

1. Deploy the matching backend changes before submitting the app. The live site must serve these pages:
   - `https://nankanadistributors.com/privacy-policy`
   - `https://nankanadistributors.com/terms-of-service`
   - `https://nankanadistributors.com/account-deletion`
2. In Play Console, create the app as **Al Basit Traders**, use the package name above, select the correct app category and declare it free or paid. A package name cannot be changed later.
3. Enrol in Play App Signing when prompted. Keep the local upload key even after enrolment; it signs future uploads.
4. Add the public Privacy Policy URL above. It must remain publicly accessible without login.
5. Complete Data safety accurately. This app collects account/contact data (name, phone, optional email), delivery address information, order history, and an installation/device identifier. It uses payment providers only when the user chooses their payment method. It does not request location, camera, contacts, SMS, call-log, or advertising permissions.
6. Complete the App content questionnaire honestly: content rating, target audience, ads declaration, app access, and financial features as applicable. The app requires a customer login for protected features, so provide a working reviewer account and clear test instructions if the Console asks for app access.
7. Supply listing assets you own: 512×512 app icon, feature graphic, at least two truthful phone screenshots, short description, full description, and support email. Do not use screenshots containing customer personal information.
8. Upload this AAB first to Internal testing and install it from Play on a physical Android phone. Confirm registration, login, catalog, cart, checkout, logout, legal links, and account deletion.
9. If the Play developer account is a personal account created after November 13, 2023, meet Google's closed-test requirement (12 opted-in testers for 14 continuous days) before applying for production access.

## Account deletion included in this release

The customer can use **Account → Delete Account**. It removes their profile, saved addresses, cart, notifications, device registrations, sessions, and access. Completed order/payment records are retained only where necessary for accounting, tax, fraud, dispute, or legal obligations. The public deletion page gives the same instructions and a support fallback for customers who cannot sign in.

The privacy and terms text must be reviewed by the business owner or legal adviser before public launch, especially the support email, payment providers, delivery practices, retention periods, and any local legal requirements.
