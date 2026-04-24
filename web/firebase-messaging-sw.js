importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyBsuGnOoAUwjtjg2ocvpXT6d8X-EGccNUM",
  appId: "1:417874611608:web:802a28a331202ff4dc6fed",
  messagingSenderId: "417874611608",
  projectId: "codezy-6e42d",
  authDomain: "codezy-6e42d.firebaseapp.com",
  storageBucket: "codezy-6e42d.firebasestorage.app",
  measurementId: "G-TV9EVXN5RZ",
});

const messaging = firebase.messaging();

// Handle background messages (when tab is not focused)
messaging.onBackgroundMessage(function (payload) {
  const notificationTitle = payload.notification?.title || "Codezy";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: "/icons/Icon-192.png",
  };
  return self.registration.showNotification(notificationTitle, notificationOptions);
});
