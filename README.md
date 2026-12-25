# The Art of War – Daily Wisdom (iPhone source)

This is the native SwiftUI iPhone app source, prepared for a cloud Mac build. It includes 365 bundled daily reflections, all 13 chapters, saved lessons, and optional daily local notifications with an adjustable time (default 7:00 am). Lesson data and saved lessons are stored locally; the app does not need internet access to read or use its content.

## Current status

- Native SwiftUI source: included.
- 365 bundled lessons: included in `ArtOfWar/Resources/lessons.json`.
- Chapters, daily lesson, favourites, settings and local reminders: implemented.
- App Store price: configure as **AUD $4.99, one-time paid app** in App Store Connect. No subscription or in-app purchase is implemented.
- App icon: still needs final artwork (the asset catalog is a placeholder).
- Signing, device testing, privacy details, screenshots and App Store submission: still require the owner's Apple accounts and approval.

## Important configuration before building

1. In `project.yml`, replace `com.yourcompany.artofwardailywisdom` with a unique Bundle ID you control. Make the same change in `codemagic.yaml` in both places.
2. In `codemagic.yaml`, replace `YOUR_APP_STORE_CONNECT_API_KEY` with the exact Codemagic App Store Connect integration name after connecting your Apple Developer account.
3. Add a finished 1024 × 1024 app icon to `ArtOfWar/Assets.xcassets/AppIcon.appiconset` and update its `Contents.json` using Xcode-compatible app icon metadata.
4. Upload this folder to the existing GitHub repository `art-of-war-daily-wisdom`.
5. Connect that repository to Codemagic, configure the App Store Connect integration and signing, then run the `ios-release` workflow.
6. Test the resulting build on a real iPhone, especially notification permission, time changes, offline launch, and the day rollover. Then configure the App Store product price to AUD $4.99 and submit for review.

## Build locally (if a Mac becomes available)

Install Xcode and XcodeGen, then run:

```sh
xcodegen generate
open ArtOfWar.xcodeproj
```

## Content note

The 365 entries are original modern reflections inspired by themes in Sun Tzu's *The Art of War*. They are not represented as verbatim quotations or as a specific published translation.
