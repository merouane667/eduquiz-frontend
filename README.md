```markdown
# EduQuiz - Setup & Mock Mode

This README explains how to run the Flutter app you just copied, how to enable mock mode (no backend required), and how to configure the API base URL.

Prerequisites
- Flutter SDK installed (stable)
- Android Studio or VS Code (optional)
- CocoaPods installed for iOS (if building for iOS)

1) Install dependencies
Open a terminal at the project root and run:
```bash
flutter pub get
```

2) .env file
   Copy the example .env and adjust values:
```bash
cp .env.example .env
```
- `API_BASE_URL` : your API base URL (e.g. https://api.myserver.com)
- `USE_MOCK` : set `true` to use the built-in mock mode (no backend needed), or `false` to call real API.

3) Required dependencies
   Add these packages in pubspec.yaml (if not already present):
- flutter_riverpod
- go_router
- dio
- flutter_secure_storage
- flutter_dotenv
- shared_preferences (optional)
- flutter_svg, cached_network_image (optional)
- flutter_lints (dev)

Then run `flutter pub get`.

4) Mock mode
- To run with mock responses (recommended for development before backend is ready), set `USE_MOCK=true` in `.env`.
- Mock mode returns realistic sample payloads for endpoints:
    - /api/auth/login, /api/auth/register -> { token: 'mock_token_123' }
    - /api/auth/me -> user JSON
    - /api/categories -> categories list
    - /api/quizzes -> quizzes list
    - /api/quizzes/{id}/questions -> question list
    - /api/quizzes/{id}/play -> score result
    - /api/quizzes/{id}/top-scores -> top scores
    - /api/users/{userId}/scores -> user scores

5) Android / iOS permissions
- Android: ensure `android/app/src/main/AndroidManifest.xml` includes:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
- iOS: use HTTPS by default. If using HTTP during dev, add ATS exceptions in Info.plist (not recommended for production).

6) Running the app
- Check environment:
```bash
flutter doctor
```
- Run:
```bash
flutter run
```
- Or open the project in Android Studio and run using the IDE.

7) Switching to real API
- Set `USE_MOCK=false` in `.env` and set `API_BASE_URL` to your real API.
- The ApiClient already attaches `Authorization: Bearer <token>` header automatically when a token is stored by AuthService.
- Login will call `/api/auth/login` and store token in secure storage.

8) Troubleshooting
- If assets not found: ensure `assets/images/` is declared in pubspec.yaml and the images exist.
- If "Target of URI doesn't exist": verify file paths & imports match the actual structure.
- If Dio SSL errors: ensure API SSL cert is valid or use a dev proxy; don't disable SSL in production.

9) Next steps provided by assistant (you can ask me to):
- Generate pixel-perfect screen UI using your mockups.
- Create unit/widget tests for services & primary widgets.
- Add CI workflow (GitHub Actions) to run tests and static analysis.
- Add more mocked endpoints or adjust mock data shapes to fit your backend.

Enjoy — if you want, I can now:
- generate tests,
- create pixel-perfect UI for each screen, or
- implement additional mocked endpoints.
  Tell me which one to do next.
```