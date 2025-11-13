importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-messaging.js");

firebase.initializeApp({
  apiKey: "AIzaSyC7I3nHJWB0r7KT4F0EfMtherX7UDfAF3I",
    authDomain: "erizo-8eb3e.firebaseapp.com",
    projectId: "erizo-8eb3e",
    storageBucket: "erizo-8eb3e.firebasestorage.app",
    messagingSenderId: "806333927569",
    appId: "1:806333927569:web:c956e3992e1a5e43fb6f30",
    measurementId: "G-TMHZRMXQRJ"
});

const messaging = firebase.messaging();

messaging.setBackgroundMessageHandler(function (payload) {
    const promiseChain = clients
        .matchAll({
            type: "window",
            includeUncontrolled: true
        })
        .then(windowClients => {
            for (let i = 0; i < windowClients.length; i++) {
                const windowClient = windowClients[i];
                windowClient.postMessage(payload);
            }
        })
        .then(() => {
            const title = payload.notification.title;
            const options = {
                body: payload.notification.score
              };
            return registration.showNotification(title, options);
        });
    return promiseChain;
});
self.addEventListener('notificationclick', function (event) {
    console.log('notification received: ', event)
});