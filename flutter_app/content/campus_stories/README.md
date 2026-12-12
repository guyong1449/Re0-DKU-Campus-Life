# Campus stories

Edit the JSON here. Each theme keeps separate `queued.json` and
`scheduled.json` files. `kind` selects behavior and `order` preserves the
draw order within each kind independently of file or theme. Keep event and choice IDs
stable. Localized pairs are always [English, Chinese].

Every queued story declares one `activityTab` for its card and notification.
Choose the tab based on the story's activity. `actionId` is used for gameplay
and `sceneSource` supplies scene context.

From the Flutter app directory, run:

```
dart run tool/build_campus_story_catalog.dart
dart run tool/build_campus_story_catalog.dart --check
```

Commit the JSON and generated Dart together. The generated catalog embeds
the JSON so both the UI and game isolate can read it without Flutter asset
initialization. The runtime decoder and standalone generation check are
independent of how the game is launched. Eligibility predicates remain in
`lib/domain/events/story_eligibility.dart`.

Course/major metadata, IF copy and relationship milestone copy are
maintained in `content/campus_metadata/`. The same command refreshes both
embedded catalogs; no new runtime asset directory is required.
