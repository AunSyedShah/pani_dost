importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyCUgUv5cybnKfjn6vaiURhV19GFI8kCYqw",
  authDomain: "paanidost-water-tank.firebaseapp.com",
  projectId: "paanidost-water-tank",
  storageBucket: "paanidost-water-tank.firebasestorage.app",
  messagingSenderId: "921529566703",
  appId: "1:921529566703:web:1b377c78b3757b6518a21a"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notification = payload.notification || {};
  const data = payload.data || {};

  const title = notification.title || data.title || "Paani Dost";
  const body =
    notification.body ||
    data.body ||
    "You have a new Paani Dost update.";

  const notificationOptions = {
    body,
    icon: "/icons/Icon-192.png",
    badge: "/icons/Icon-192.png",
    data: {
      click_action: data.click_action || "/",
      notificationId: data.notificationId || "",
      orderId: data.orderId || "",
      type: data.type || ""
    }
  };

  self.registration.showNotification(title, notificationOptions);
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();

  const clickAction =
    event.notification.data && event.notification.data.click_action
      ? event.notification.data.click_action
      : "/";

  event.waitUntil(
    clients.matchAll({
      type: "window",
      includeUncontrolled: true
    }).then((clientList) => {
      for (const client of clientList) {
        if ("focus" in client) {
          return client.focus();
        }
      }

      if (clients.openWindow) {
        return clients.openWindow(clickAction);
      }

      return null;
    })
  );
});