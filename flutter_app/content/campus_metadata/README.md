# Campus metadata

Edit the JSON; do not edit the embedded `.g.dart` file. Run these from
`flutter_app`:

```text
dart run tool/build_campus_story_catalog.dart
dart run tool/build_campus_story_catalog.dart --check
```

| Change | Source |
| --- | --- |
| Major and course descriptions | `academic_metadata/` |
| Core classes and their outcome copy | `core_courses/` |
| Course backdrop by exact course ID | `classroom_scenes/` |
| IF stages, route labels and choice variants | `if_copy/` |
| Endings, epigraphs and ending variants | `endings/` |
| Contacts, meetings, invitations and dining venues | `social_catalog/` |
| Workshop rooms, topics and scheduled presentation order | `workshops/` |
| Shop items by item category | `items/` |
| Coursework by discipline | `coursework/` |
| Relationship milestones by exact role | `milestone_copy/` |
| Invitations, activity and relationship data | `invitations/`, `weekly_tasks/`, `fixed_route_tasks/`, `relationship_stories/`, `first_meetings.json`, `relationship_outings.json` |
| Standalone story events | `../campus_stories/<theme>/{queued,scheduled}.json` |

Each metadata group is either one JSON object or one folder of JSON
objects with disjoint top-level keys, never both. For an ordered collection, the shards hold records keyed by ID and
`00-order.json` records their exact runtime order. Do not reorder seeded
rotations merely to make a diff prettier.

A dynamic activity's occurrence ID is not a visual binding. Assign its
stable scene key when constructing the activity and register it only
once. Course codes used as aliases are listed explicitly in the
classroom data. Reuse the same scene specification in the game and in
the preview catalogue.
