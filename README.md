# quitsmoking

Ten-week stop smoking plan: quit date, craving tools, nicotine replacement guidance, money saved and a daily log, in English and Arabic.

- Package: `com.roidnet.quitsmoking`
- Name: Quit Smoking Plan / خطة الإقلاع عن التدخين
- Content: 30 guide entries in English and Arabic, 5 sections, 10 programme weeks, 5 log fields.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no network calls, no analytics, no ads.

## Checks

```
flutter pub get
flutter analyze
flutter test
```

`test/owner_rules_guard_test.dart` is the fleet guard. `test/content_test.dart` fails when a section or entry is thin, when Arabic is missing, or when the sources and disclaimer are not there.

## Sources

- NHS: Quit smoking: https://www.nhs.uk/live-well/quit-smoking/
- NICE NG209: Tobacco and vaping cessation: https://www.nice.org.uk/guidance/ng209
- NHS: What happens when you quit: https://www.nhs.uk/live-well/quit-smoking/
- CDC: Quitting smoking: https://www.cdc.gov/tobacco/quit_smoking/index.htm

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
