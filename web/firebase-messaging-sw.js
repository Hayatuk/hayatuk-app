// Shows push notifications while the web app is closed. The Firebase SDK
// registers this file itself, always at /firebase-messaging-sw.js.
//
// The project config is not here: it comes from /firebase-config.js, which
// tool/use_firebase_env.sh copies from lib/firebase/web/<env>/ before a run
// or build (like google-services.json per flavor on Android).
//
// The SDK version must match the one firebase_core_web uses
// (supportedFirebaseJsSdkVersion).
importScripts('https://www.gstatic.com/firebasejs/12.13.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/12.13.0/firebase-messaging-compat.js');
importScripts('/firebase-config.js');

firebase.initializeApp(self.firebaseConfig);

// Messages with a `notification` payload are shown by the SDK itself, and a
// tap opens the link the server sets in webpush.fcm_options.link.
firebase.messaging();
