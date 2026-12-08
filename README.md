# Firestore Campaign Reader

A server-side Google Tag Manager variable from Duga Digital.

## How it works

The variable reads the event's `user_data`, then looks up the Firestore document whose `email` field matches the SHA-256 hash of the normalised email. If there's no match, it tries `phone_number` with the hashed phone number. It returns the first matching document, or `false`.

Use it with the [Firestore Document Writer](https://github.com/duga-digital-public/gtm-template-firestore-writer), which stores the web session, and as the **Firestore variable** in the [Data Manager API Conversions tag](https://github.com/duga-digital-public/gtm-template-dm-api-conversions) for offline conversions.

## Setup

1. Turn on Firestore (Native mode) in your Google Cloud project.
2. Give the server container's service account the **Cloud Datastore Viewer** role on that project, so the template can read from Firestore. On Cloud Run this is the Cloud Run service's own service account. On other hosts (for example Stape or Addingwell) it is the service account whose key is set through `GOOGLE_APPLICATION_CREDENTIALS`.
3. In the template, enter your project ID in **Project ID** and your collection in **Firestore collection name**.

If the service account has no access, the template doesn't show an error in the GTM interface. The request fails and the failure is only logged in the server container's console.

## Licence

Apache 2.0. See [LICENSE](LICENSE).
