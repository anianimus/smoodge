# Smoodge

A small iPhone app for one question a day: how was it? Pick one of eleven characters, from "Absolute disaster" to "Best day of my life", and add a note if you like. You can open any earlier day to read it, change it or fill in one you missed. A calendar shows each month in the colors of its days. If you turn it on in Settings, a daily reminder asks at the time you choose, only on days you have not saved yet.

Everything stays on the iPhone. There is no account, network access, iCloud sync or analytics. Reminders are local notifications that the iPhone plans itself, and they never contain a mood or a note.

## Run

Open `MyMoods.xcodeproj` in Xcode 16 or later, pick the `MyMoods` scheme and an iPhone simulator (iOS 17 or later), then press Run. To run on your own iPhone, choose your team under Signing & Capabilities first.

The project, the scheme and the bundle identifier keep the app's first name, My Moods. A new bundle identifier would make it a different app and leave the saved days behind.

## Test

Press Command-U in Xcode, or run this with a simulator you have:

    xcodebuild test -project MyMoods.xcodeproj -scheme MyMoods -destination 'platform=iOS Simulator,name=iPhone 17'

Debug builds accept these launch arguments:

| Argument | Effect |
| --- | --- |
| `--in-memory` | Saves nothing to disk |
| `--today 2026-12-21` | Fixes today's date |
| `--demo` | Adds invented entries for November and December 2026 |
| `--store NAME` | Uses a separate store file |
| `--notifications allowed` | Replaces iOS notifications with a fake that is `allowed`, `refused` or `unasked`. When unasked, saving the reminder is allowed without an alert |

Use `--demo` with `--in-memory` or `--store`, because it writes its entries to the store that is open.

## Website

`website/` is the app's website: plain files with no build step, no cookies and no requests to other servers. Open `website/index.html` in a browser to see it, and serve the folder as it is to publish it.

- Once the app is in the App Store, set `APP_STORE_URL` in `website/script.js`. Until then the page says that the app is coming soon.
- After a change to the characters, phrases or colors, run `python3 tools/website-characters.py`.
- `website/privacy.html` is the privacy policy that App Store Connect links to. When the app starts to store, send or share something new, change the text and its date.

## Font

Familjen Grotesk, under the SIL Open Font License in `MyMoods/Fonts/OFL.txt`. The website has its own copy in `website/fonts`.
