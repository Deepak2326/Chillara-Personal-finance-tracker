# Chillara

A Flutter personal finance app with a FastAPI backend, Firebase authentication,
and PostgreSQL storage.

## Local setup

The root `pubspec.yaml` defines the Flutter app. Run `flutter pub get` from the
repository root. Configure your own Firebase project with FlutterFire to generate
`lib/firebase_options.dart`, `android/app/google-services.json`, and
`ios/Runner/GoogleService-Info.plist`. Enable Email/Password authentication in
Firebase. These local configuration files are intentionally ignored by Git.
The `mobile/` source tree also requires its own Firebase configuration if used.

Copy `backend/.env.example` to `backend/.env` and supply your database URLs,
a random secret key, and any server-only Gemini API key. Store the Firebase Admin
service account at `backend/firebase-service-account.json`. Never put server
credentials in Flutter code or bundled assets.

For local Docker development, copy `infra/docker/.env.example` to
`infra/docker/.env` and fill in both values with independent random secrets.
Generate each value with `python -c "import secrets; print(secrets.token_hex(32))"`.
Then run `docker compose up --build` from `infra/docker/`.
For an existing database volume, use its current password or change the database
password first; changing the environment file does not reset an existing database.

Internal plans and documentation remain local and are excluded from Git.
Keep any additional private notes in `private/`.

## Before publishing

Review `git diff --cached --stat` and the staged changes before committing.
Ignore rules do not remove files from earlier commits. If credentials were ever
committed, revoke or rotate them and clean the affected history before publishing.
