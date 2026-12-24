# Front Row for iOS (Swift)

The native rebuild of Front Row. It lives beside the Expo app until it replaces it.

- **Open it:** `FrontRow.xcodeproj` in Xcode 27 or later, then press Run.
- **Supports:** iPhone and iPad, iOS 26 and later.
- **Installs as:** "Front Row Beta" (`app.frontrow.live.beta`), so it sits next to the App Store app and leaves its data alone.

This folder is named `swift-app`, not `ios`, because Expo treats a root `ios` folder as its own native project and would stop building the current app correctly.

## Where things are

| Folder | What it holds |
| --- | --- |
| `FrontRow/App` | Launch and the glass tab bar |
| `FrontRow/Home` | Home, filters, ticket cards and the Upcoming page |
| `FrontRow/EventDetail` | The event page |
| `FrontRow/Profile` | Profile for guests and members |
| `FrontRow/Model` | Events, teams and the rules for what Home shows |
| `FrontRow/Design` | Colors, fonts, artwork and the ticket shape |
| `Config` | App settings and font licenses |

## Not built yet

Events are samples. Saving, sync, sign-in, adding events, the map and Stats come next. Sharing is planned for after the first release.

## Artwork

Card art is drawn in code (`FrontRow/Design/EventArtwork.swift`). The Expo app's team logos, stadium photos and category backgrounds are left out on purpose, because we don't have rights to use the first two and haven't confirmed the third.
