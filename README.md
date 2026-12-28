# ShelfMaid

An Android and iOS app for book lovers: search for books, rate them, organise them into lists and browse other users' profiles.

## Download

- **Android:** [Download the APK](https://github.com/Aris68/ShelfMaid/releases/latest/download/app-release.apk) (about 50 MB). Requires Android 7.0 or newer.
- **iPhone:** [Download the IPA](https://github.com/Aris68/ShelfMaid/releases/latest/download/ShelfMaid-unsigned.ipa) (about 15 MB). Requires iOS 15 or newer and a computer to install it.

Both need an internet connection.

## Install on Android

**On a phone:** open the link above, tap the downloaded file and choose **Install**. If asked, allow installs from unknown sources. Play Protect may show a warning because the app is not on Google Play; choose to continue.

**On an emulator:** start a virtual device in Android Studio and drag the APK onto its window.

If installation fails, uninstall any older version of ShelfMaid and try again. Your account and lists are stored online.

## Install on iPhone

The app is not on the App Store and the file is not signed, so you sign it with your own Apple ID. A free one is enough.

1. On a Windows PC or a Mac, install [Sideloadly](https://sideloadly.io) and download the IPA from the link above.
2. Connect the iPhone with a cable and tap **Trust** if it asks.
3. Drag the IPA into Sideloadly, enter your Apple ID and press **Start**.
4. On the iPhone, open **Settings > General > VPN & Device Management**, tap your Apple ID and trust it.
5. On iOS 16 or newer, also turn on **Settings > Privacy & Security > Developer Mode** and restart the iPhone.

With a free Apple ID the app stops opening after 7 days. Repeat step 3 to renew it. Your account and lists are not affected.

## Use

1. **Create an account:** enter a username and a password (at least 6 characters), then tap **Register** and **Create account**. No email is needed, so a forgotten password cannot be recovered.
2. **Search:** tap the magnifying glass to find books by title or users by the start of their username.
3. **Rate and save:** open a book to give it 1–5 stars or add it to a list: bookmark for **Shelf**, heart for **Likes**, clock for **Readlist**. Tap the icon again to remove it.
4. **Profile:** see your lists, your three top-rated books and your level. Each book on your Shelf earns 10 XP, and every 100 XP is a new level, up to level 10.
5. **Settings:** tap the settings icon on your profile to change your username, password or avatar, or to sign out.

Other users can see your username, avatar and lists.

## Technical details

- Built with Flutter 3.50.4
- Android: targets API 36 (minimum API 24)
- iOS: minimum iOS 15, built on GitHub Actions (`.github/workflows/ios.yml`)
- Firebase Authentication and Cloud Firestore for accounts and lists
- Open Library API for book data
- Tested on an Android Emulator (API 37, x86_64); Google Play services are not required. The iOS version has not been tested on an iPhone yet
