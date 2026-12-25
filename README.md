<a href="https://anianimus.github.io/smoodge/"><img src=".github/readme/hero.svg" width="100%" alt="How was your day? A row of colors and one character after another, from Absolute disaster to Best day of my life."></a>

# Smoodge

**Answer one question a day and see your calendar fill with colors.**

Smoodge is a small iPhone app. Once a day, pick the character that fits your day and add a note if you like. It’s free, and your answers stay on your iPhone.

[Website](https://anianimus.github.io/smoodge/) · [Privacy policy](https://anianimus.github.io/smoodge/privacy.html) · Coming soon to the App Store

## How it works

1. **Pick your day.** Swipe through the characters or slide along the color bar.
2. **Add a note,** or skip it.
3. **Save.** You can read it again or change it whenever you want.

<img src=".github/readme/how-it-works.png" width="100%" alt="Three iPhones: picking Wonderful day on the color bar, writing a note about coffee with an old friend, and the saved day.">

## Good days, bad days and normal ones

There is a character for each of them.

<img src=".github/readme/characters.svg" width="100%" alt="The characters: Absolute disaster, Everything went wrong, Barely got through, Heavy day, Lost in my thoughts, Just a normal day, Calm and steady, Productive day, Really good day, Wonderful day and Best day of my life.">

## Your month in colors

The calendar shows every saved day in its color. Swipe to see earlier months, and tap a day to open it.

<img src=".github/readme/calendar.png" width="100%" alt="The calendar for November and December. Each saved day has the color and the face of its character.">

## A reminder, only if you forgot

Turn it on in Settings and choose the time. It comes only on days you have not saved yet, and it never shows your mood or your notes.

<img src=".github/readme/reminder.png" width="100%" alt="The daily reminder set to 9:00 PM in Settings, and its notification: How was your day? Catch a little piece of today before it goes.">

## Use your own words

“Calm and steady” can be “Slow and cozy”. Give any day another name in Settings, and the days you already saved change too. An empty name brings the first one back.

## Take your days with you

Export every day, mood and note from Settings whenever you want: as a spreadsheet (CSV), as text to read or print (TXT), or as data for other apps and scripts (JSON).

## Good to know

<table>
  <tr>
    <td width="50%" valign="top"><img src=".github/readme/free.svg" width="72" alt=""><br><b>It’s free</b><br>No trial, no subscription, no ads, nothing to unlock.</td>
    <td width="50%" valign="top"><img src=".github/readme/private.svg" width="72" alt=""><br><b>It’s private</b><br>Everything stays on your iPhone. No account, no tracking.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src=".github/readme/missed.svg" width="72" alt=""><br><b>You can miss a day</b><br>Open it later and fill it in.</td>
    <td width="50%" valign="top"><img src=".github/readme/note.svg" width="72" alt=""><br><b>Notes are up to you</b><br>Write a line, a page or nothing at all.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src=".github/readme/offline.svg" width="72" alt=""><br><b>It works offline</b><br>The app never connects to the internet.</td>
    <td width="50%" valign="top"><img src=".github/readme/easy.svg" width="72" alt=""><br><b>It adapts to you</b><br>It works with VoiceOver, larger text and Reduce Motion.</td>
  </tr>
</table>

## For developers

The app is written in SwiftUI and has no dependencies. Everything stays on the iPhone: there is no network access, no iCloud sync and no analytics. Reminders are local notifications that the iPhone plans itself.

### Run

Open `MyMoods.xcodeproj` in Xcode 16 or later, pick the `MyMoods` scheme and an iPhone simulator (iOS 17 or later), then press Run. To run on your own iPhone, choose your team under Signing & Capabilities first.

The project, the scheme and the bundle identifier keep the app's first name, My Moods. A new bundle identifier would make it a different app and leave the saved days behind.

### Test

Press Command-U in Xcode, or run this with a simulator you have:

    xcodebuild test -project MyMoods.xcodeproj -scheme MyMoods -destination 'platform=iOS Simulator,name=iPhone 17'

`MyMoodsUITests` has one test for each main journey: log today, fill in a missed day, open a day from the calendar and set a reminder. `MyMoodsTests` checks what needs no taps, such as saving, reminders and export. Add `-only-testing:MyMoodsTests` to run only those.

Debug builds accept these launch arguments:

| Argument | Effect |
| --- | --- |
| `--in-memory` | Saves nothing to disk |
| `--today 2026-12-21` | Fixes today's date |
| `--demo` | Adds invented entries for November and December 2026 |
| `--store NAME` | Uses a separate store file |
| `--notifications allowed` | Replaces iOS notifications with a fake that is `allowed`, `refused` or `unasked`. When unasked, saving the reminder is allowed without an alert |

Use `--demo` with `--in-memory` or `--store`, because it writes its entries to the store that is open.

### Website

`website/` is the app's website: plain files with no build step, no cookies and no requests to other servers. Open `website/index.html` in a browser to see it. Every change to it on `main` goes to [anianimus.github.io/smoodge](https://anianimus.github.io/smoodge/) through `.github/workflows/website.yml`.

- Once the app is in the App Store, set `APP_STORE_URL` in `website/script.js`. Until then the page says that the app is coming soon.
- After a change to the characters, phrases or colors, run `python3 tools/website-characters.py`.
- `website/privacy.html` is the privacy policy that App Store Connect links to. When the app starts to store, send or share something new, change the text and its date.

### Font

Familjen Grotesk, under the SIL Open Font License in `MyMoods/Fonts/OFL.txt`. The website has its own copy in `website/fonts`.

### Pictures

`.github/readme` holds the pictures on this page. They show the app's own screens with invented entries.
