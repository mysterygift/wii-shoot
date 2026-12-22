# wii-shoot

An iPhone app and widgets that track your filming days over a year, styled after the Wii menus.
You log by department: Producing, Lighting, Cinematography and DIT / Colour.

| Widget | What it does |
| --- | --- |
| Medium, Log Today | One tap per department you worked in. |
| Large, Your Year | A square per day, coloured by department. The arrows show one department at a time. |
| Small, Daily Practice | One short exercise a day. Tapping it logs that department. |
| Lock Screen | Streak, last seven days, and days this year. |

In the app, tap a month to add or correct past days.

## Run it

Needs Xcode 16 or later and iOS 17 or later.

1. Open `WiiShoot.xcodeproj` and run the WiiShoot scheme on a simulator.
2. For your own iPhone, set `DEVELOPMENT_TEAM` in `Config/Project.xcconfig`. If Apple says the bundle ID is taken, change `APP_BUNDLE_ID` there too.
3. Touch and hold the Home Screen, tap Edit, then Add Widget, and search for Filming.

To see it with a made-up year, add the launch argument `-sample` in a debug build. This replaces the log on that device.

## Layout

- `Shared/Core`: the log, dates, streaks and exercises. Plain Swift, tested with `swift test`.
- `Shared`: storage, App Intents and the views the app and widgets share.
- `App`, `Widgets`: the two targets.

The log is stored on the phone, in the App Group. It isn't synced or backed up anywhere else by the app.
