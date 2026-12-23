# Step 3: things only you can do

Placeholders are written `YOUR_...`. Replace them; none of them are real values.

## 1. Package name (do this first)
- [ ] `android/` is created by `setup_and_run.bat` with `com.example.nabadwip_darshan`. Google Play rejects `com.example`. Pick the final ID (`YOUR_APPLICATION_ID`) and set both `applicationId` and `namespace` in `android/app/build.gradle(.kts)`; move `MainActivity` to the matching package folder.

## 2. Google Cloud OAuth
- [ ] Google Auth Platform: set up Branding and Audience (add test users while in Testing).
- [ ] Create a **Web** client. Keep its client ID and secret. Add redirect URI `https://YOUR_PROJECT_REF.supabase.co/auth/v1/callback`.
- [ ] Create **Android** clients with the package name and each SHA-1 (debug, release/upload, and the Play App Signing SHA-1 from Play Console).

```bat
:: debug SHA-1
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
:: create the upload (release) key once, then read its SHA-1
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
keytool -list -v -keystore upload-keystore.jks -alias upload
```
Never commit the keystore or its password.

If the Google sheet closes by itself after you pick an account, check package name, SHA-1 and Web client ID: Android reports that as "cancelled", so the app stays silent. The reason is printed in the debug log.

## 3. Supabase dashboard
- [ ] Authentication > Providers > Google: on, with the **Web** client ID and secret. Leave "Skip nonce check" off.
- [ ] Email and Phone providers: **off**. Anonymous sign-ins: **off**. "Allow new users to sign up": **on**.
- [ ] URL configuration: Site URL `https://YOUR_DOMAIN`, redirect URLs as needed.
- [ ] Data API max rows: 100. Run the Security and Performance Advisors.

## 4. Deploy the backend
```
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
supabase functions deploy delete-account
```
The function's URL and secret key are injected by Supabase; set nothing by hand. It reads `SUPABASE_SECRET_KEYS` and falls back to `SUPABASE_SERVICE_ROLE_KEY`.

## 5. Run and build the app
Copy `config/dart_defines.example.json` to `config/dart_defines.json` (git-ignored). Use the **publishable** key only.
```
flutter pub get
flutter run --dart-define-from-file=config/dart_defines.json
flutter build appbundle --dart-define-from-file=config/dart_defines.json
```
`setup_and_run.bat` passes no keys, so it runs **without** the login screen. A release build without keys stops at launch on purpose.

- [ ] Release builds: check `android/app/src/main/AndroidManifest.xml` contains `<uses-permission android:name="android.permission.INTERNET"/>` (Flutter adds it only to debug/profile by default).
- [ ] Release signing: configure `key.properties` and `signingConfigs` for the upload key.

## 6. Web pages and Play Console
- [ ] Review the DRAFT pages in `docs/web/`, replace `YOUR_SUPPORT_EMAIL` and other placeholders, and host them on HTTPS.
- [ ] Put the URLs in `PRIVACY_URL` / `TERMS_URL`.
- [ ] Play Console > Data safety: declare name, email, profile photo URL, user IDs and saved/liked places; set the deletion URL to your hosted `delete-account.html`.
- [ ] For email deletion requests: verify the sender owns the address, then delete the user in Authentication > Users.

## 7. Admin and bulk seeding
The full admin UI is Step 4. Make yourself admin (sign in once first):
```sql
insert into private.admins (user_id) select id from auth.users where email = 'YOUR_EMAIL';
```
To keep your identity in the audit log while seeding from the SQL editor:
```sql
begin;
select set_config('request.jwt.claim.sub', 'YOUR_ADMIN_UUID', true);
-- your inserts here
commit;
```
