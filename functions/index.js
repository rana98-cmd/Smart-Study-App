// Cloud Function (server side) that sends the push notification.
// Whenever a teacher's action creates a document in "notifications"
// (new assignment, class timing changed, new announcement, result published),
// this function sends the same title and message through Firebase Cloud
// Messaging to every device subscribed to the "students" topic.
// Note: deploying Cloud Functions needs the Firebase Blaze plan.

const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.sendPushOnNotification = onDocumentCreated('notifications/{id}', async (event) => {
  const snapshot = event.data;
  if (!snapshot) return;

  const data = snapshot.data();

  await getMessaging().send({
    topic: 'students',
    notification: {
      title: data.title || 'Smart Study',
      body: data.body || '',
    },
    data: {
      type: data.type || 'announcement',
    },
    android: {
      priority: 'high',
    },
  });
});
