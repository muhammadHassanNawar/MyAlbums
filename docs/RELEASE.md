# Release checklist

Nothing in this repository uploads a build. The steps below are done by hand by the owner of the Apple Developer account.

## Apple Developer account

- [ ] Join the Apple Developer Program and accept the latest agreements
- [ ] Register the App ID `com.muhammadhassannawar.MyAlbums`. It needs no extra capabilities
- [ ] Create `Config/Signing.local.xcconfig` with `DEVELOPMENT_TEAM = YOUR_TEAM_ID`
- [ ] Sign in to Xcode with the same account. Automatic signing then creates the distribution certificate and profile

## Archive

- [ ] Set `MARKETING_VERSION` and raise `CURRENT_PROJECT_VERSION`. Every upload needs a new build number
- [ ] Choose **Any iOS Device** and run **Product › Archive**
- [ ] In the Organizer, choose **Validate App** and fix what it reports

## App Store Connect

- [ ] Create the app with the name, bundle ID, primary language English and a SKU
- [ ] Add the Arabic localization, and copy both descriptions from [APP_STORE.md](APP_STORE.md)
- [ ] Publish [PRIVACY.md](PRIVACY.md) at a public address, with your contact email, and enter the address
- [ ] App Privacy: choose **Data Not Collected**
- [ ] Age rating: answer the questionnaire. The app has no objectionable content
- [ ] Export compliance: the app only uses the encryption of the system (HTTPS), and `ITSAppUsesNonExemptEncryption` is set to `NO`
- [ ] Upload screenshots for iPhone 6.9" and iPad 13" in both languages
- [ ] Add review notes: the reviewer can choose **Explore the Demo** and needs no account
- [ ] Upload the build from the Organizer, then add testers in TestFlight

## Permission texts

| Key | English | Arabic |
| --- | --- | --- |
| `NSPhotoLibraryUsageDescription` | My Albums shows your albums and changes them when you ask it to. Your photos never leave this device. | يعرض تطبيق «ألبوماتي» ألبوماتك ويعدّلها عندما تطلب ذلك. صورك لا تغادر هذا الجهاز أبدًا. |
