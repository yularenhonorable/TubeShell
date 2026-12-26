# TubeShell

YouTube's TV interface (`youtube.com/tv`) on an iPhone, shown full screen on a USB-C display.
The phone is the remote. Game controllers work too (A select, B back, X play/pause).

**Unofficial project.** Not affiliated with, endorsed by or supported by YouTube or Google.
TubeShell identifies itself to YouTube as a TV client, so YouTube can break it at any time,
and using it may conflict with YouTube's Terms of Service. Use at your own risk.

## Install

1. Download `TubeShell.ipa` from the latest release.
2. Install it with SideStore. The IPA is unsigned.
3. With a free Apple ID, refresh it in SideStore at least every 7 days.

## Use

Connect a display through USB-C (directly or through a hub with video output).
Without a display, the interface is shown on the phone above the remote.

## Known limits

- **Sign in.** As a guest, many videos failed with "This video format is not supported".
  Signing in to YouTube inside the app fixed this in testing.
- **DRM-only videos do not play.** TubeShell does not decrypt or bypass any protection.
- **Little testing.** Only tried on an iPhone 15 Pro with iOS 27. External display output
  has not been re-checked since signing in was found to fix playback.
- The app needs iOS 17 or later according to its build settings; older versions than 27 are untested.

## Credits

Inspired by [VacuumTube](https://github.com/shy1132/VacuumTube), which does this on desktop.

## Build

Every push to `main` builds an unsigned IPA with GitHub Actions and attaches it to the release for the version in `Info.plist`.

## License

MIT, see [LICENSE](LICENSE).
