# SmartSteps

SmartSteps is a free Flutter learning app. All published lessons are available
without an account. The first visit sets up a local learning profile.
On the web, profiles and progress stay in browser localStorage.
Clearing site data removes them. They do not sync between devices.
Submitting a letter in Miu's mailbox sends feedback to Google Sheets through
Apps Script. Failed submissions are saved locally for manual retry.
Clearing site data does not erase feedback already submitted to Google Sheets.
To use your own mailbox, deploy [Code.gs](scripts/feedback/Code.gs) as a web
app after running setup, then set FEEDBACK_URL on Vercel or pass
`--dart-define=FEEDBACK_URL=<web-app-url>` when building Flutter.
Pass `--dart-define=FEEDBACK_URL=` for a local draft-only Flutter build.
The static host serves application files and may keep its own request logs.

## Run and verify

```sh
flutter pub get
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
```

Serve build/web as static files. The Vercel build uses scripts/vercel_build.sh.
No application server, database, analytics credentials or API keys are needed.

## Code map

| Area | Start here |
| --- | --- |
| Startup, splash, onboarding and app dependencies | [lib/app](lib/app) |
| Island selection and async loading | [HomeViewModel](lib/view_models/home_view_model.dart) |
| Lesson presentation | [LessonGameScreen](lib/screens/lesson/lesson_game_screen.dart) |
| Transitions, retry and restart | [LessonFlow](lib/view_models/lesson_flow.dart) |
| Mapping catalog data and narration cues | [lesson_mapper.dart](lib/data/lesson_mapper.dart) |
| Voice playback and tap-to-replay | [NarrationController](lib/services/narration_controller.dart) |
| Local progress and retries | [LessonCompletion](lib/data/lesson_completion.dart) and [skill_progress_update.dart](lib/models/skill_progress_update.dart) |
| Parent report | [ParentReportViewModel](lib/view_models/parent_report_view_model.dart) |
| Feedback delivery and local drafts | [FeedbackRepository](lib/data/feedback_repository.dart) |

Keep one LessonCompletion per playthrough. A failed write can be retried.
Create a new one on replay so another successful attempt earns points.
Preserve situation IDs and the existing local storage keys when editing content.

## Lessons and video

1. Add the lesson to [the offline catalog](lib/data/offline_situation_catalog.dart).
   Keep its island's situation count in sync. The current catalog uses the last
   two digits of the situation ID for display order.
2. Choose `LessonType.interactiveVideo` for the landscape video flow or
   `LessonType.observationChallenge` for portrait observation, video and
   an ordering challenge. Set `activity` for topic-specific artwork and steps.
3. Register new directories in pubspec.yaml. Keep media paths under assets/.
   The web player requests the selected clip when its video stage opens.
   Startup preloads images.
4. Update [catalog checks](test/offline_catalog_test.dart) and add relevant
   [flow tests](test/lesson_flow_test.dart). Run the checks above.
   On iOS Safari, check automatic narration, manual replay and leaving mid-clip.

Use MP4 with H.264 video, AAC audio and faststart. Preserve the original
aspect ratio (up to 1280 × 720 landscape or 720 × 1280 portrait).
Check that the host supports
byte ranges for MP4 and serves video/mp4. Keep individual narration clips and
the combined M4A narration for iOS web as described in AGENTS.md.

Video Studio level numbers differ from app island IDs. Keep saved progress
associated with the existing situation IDs. Map intro, wrong and true to
Intro, Story and Result respectively.

| Results folder | App ID | Video prefix | Intro version |
| --- | --- | --- | --- |
| Level2/Lession1 | 301 | crossroad | intro |
| Level2/Lession2 | 302 | supermarket | intro |
| Level2/Lession3 | 303 | pond | intro_vfx_v02 |
| Level3/Lession1 | 201 | stranger | intro_mascot_v02 |
