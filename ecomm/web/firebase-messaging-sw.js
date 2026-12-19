// Notifications push web (Module 10) : service worker Firebase Cloud Messaging.
// Affiche les messages reçus quand l'onglet est en arrière-plan ou fermé.
// Options identiques à `DefaultFirebaseOptions.web` (lib/firebase_options.dart).
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDVihldZaTp6IKqGSd1UIO8Ed67zHod8T8',
  appId: '1:142238723779:web:b5d09a02c9c777251cfc76',
  messagingSenderId: '142238723779',
  projectId: 'laajouzi-c3faa',
  authDomain: 'laajouzi-c3faa.firebaseapp.com',
  storageBucket: 'laajouzi-c3faa.firebasestorage.app',
});

firebase.messaging();
