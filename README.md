# Calley Mobile

A Flutter app following the supplied Calley flow: language selection, sign-up, OTP verification, sign-in, personal welcome, and the calling dashboard.

## Features

- Register, send/verify OTP, and sign in through Calley Mock API V2.
- Load a user's calling lists, then retrieve list counts and contacts.
- Select a calling list and view its pending, completed, and scheduled totals.
- Filter contacts by pending, called, and rescheduled status.
- View contact information and call notes.
- Pull to refresh and retry on connection errors.

## Run

Install Flutter and Android Studio, then from this directory run:

```sh
flutter pub get
flutter run
```

To build an Android debug APK:

```sh
flutter build apk --debug
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

## API note

Base URL: `https://mock-api.calleyacd.com/api`. The documented OTP endpoints send and verify codes by email, so the phone/WhatsApp elements are visual inputs from the design and aren't sent to the API. The docs don't describe a call-status update or password-reset endpoint. On Android, tapping a contact's call icon opens the system dialer; the user confirms the call there.
