<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Docs/icon-dark.png">
    <img src="Docs/icon-light.png" width="128" alt="Life Timer app icon">
  </picture>
</p>

<h1 align="center">Life Timer</h1>

<p align="center">How long ago did it last happen?</p>

<p align="center">
  <img src="Docs/screenshot-light.png" width="45%" alt="Life Timer on iPhone Duo, light appearance">
  <img src="Docs/screenshot-dark.png" width="45%" alt="Life Timer on iPhone Duo, dark appearance">
</p>

A list of things and the time since each last happened. Tap a title to rename it, the timestamp to change it,
the elapsed time to reset it to now. Syncs via iCloud. English and German. iPhone, iOS 26 or later.

A revival of an iPhone OS 2 app of the same name.

## Development

Open `Life Timer.xcodeproj` in Xcode 27 and run the scheme `Life Timer iOS`. Tests:

```sh
xcodebuild test -project "Life Timer.xcodeproj" -scheme "Life Timer iOS" \
  -destination 'platform=iOS Simulator,name=iPhone Duo' -parallel-testing-enabled NO
```

- **Version:** set `MARKETING_VERSION` only in `Config/Version.xcconfig`. The build number (`yyyyMMdd.HHmmss`)
  is written before every build by a pre-action of the scheme (`Scripts/bump_build_number.sh`); set
  `KEEP_BUILD_NUMBER = YES` in `Config/BuildNumber.xcconfig` to keep it once. New schemes need the same pre-action.
- **Sample data:** debug builds launched with `-SeedSampleData` show sample timers in a temporary store.
- **iCloud:** deploy the CloudKit schema to production before the first TestFlight or App Store build.

## License

[MIT](LICENSE)
