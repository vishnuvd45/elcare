// web/firebase-messaging-sw.js
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDwddJMY4e8KKbo8VKFlDZfc4MOSAYb9nc",
  authDomain: "elcare-ccede.firebaseapp.com",
  projectId: "elcare-ccede",
  storageBucket: "elcare-ccede.appspot.com",
  messagingSenderId: "852960999716",
  appId: "1:852960999716:android:ccb77aa4025a4c35e91bb1"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const { title, body } = payload.notification;
  self.registration.showNotification(title, { body, icon: "/icons/Icon-192.png" });
});
