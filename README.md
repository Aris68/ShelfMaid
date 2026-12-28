# ShelfMaid

An Android app for book lovers: search for books, rate them, organise them into lists and browse other users' profiles.

## Download

**[Download the APK](https://github.com/Aris68/ShelfMaid/releases/latest/download/app-release.apk)** (about 50 MB)

Requires Android 7.0 or newer and an internet connection.

## Install

**On a phone:** open the link above, tap the downloaded file and choose **Install**. If asked, allow installs from unknown sources. Play Protect may show a warning because the app is not on Google Play; choose to continue.

**On an emulator:** start a virtual device in Android Studio and drag the APK onto its window.

If installation fails, uninstall any older version of ShelfMaid and try again. Your account and lists are stored online.

## Use

1. **Create an account:** enter a username and a password (at least 6 characters), then tap **Register** and **Create account**. No email is needed, so a forgotten password cannot be recovered.
2. **Search:** tap the magnifying glass to find books by title or users by the start of their username.
3. **Rate and save:** open a book to give it 1–5 stars or add it to a list: bookmark for **Shelf**, heart for **Likes**, clock for **Readlist**. Tap the icon again to remove it.
4. **Profile:** see your lists, your three top-rated books and your level. Each book on your Shelf earns 10 XP, and every 100 XP is a new level, up to level 10.
5. **Settings:** tap the settings icon on your profile to change your username, password or avatar, or to sign out.

Other users can see your username, avatar and lists.

## Technical details

- Built with Flutter 3.50.4; targets API 36 (minimum API 24)
- Firebase Authentication and Cloud Firestore for accounts and lists
- Open Library API for book data
- Tested on an Android Emulator (API 37, x86_64); Google Play services are not required
