# ATLAS Firebase and offline storage

ATLAS saves each change to browser `localStorage` first. When online, it signs in
to Firebase anonymously (there is no login screen) and synchronizes the complete
school workspace with Firestore at `shared/atlas/appData/current`. When offline,
local work remains available and is synchronized the next time the device is
online.

## Firebase setup

The client configuration is in `js/02-storage-sync.js`. In the Firebase project configured
there:

1. Create the **Cloud Firestore** default database.
2. Under **Authentication → Sign-in method**, enable **Anonymous**.
3. Under **Authentication → Settings → Authorized domains**, add the HTTPS
   domain where ATLAS will be hosted.
4. Publish the rules in `firestore.rules`.
5. Host the app on HTTPS, or run it using `Run ATLAS Localhost.bat`.

The shared-workspace rule allows every visitor who can create an anonymous
Firebase account to read, overwrite, or delete the shared workspace. Anonymous
authentication removes the login prompt; it does **not** identify or authorize
individual teachers/admins. Do not use this configuration for sensitive data
unless that public-write risk is acceptable. To keep data private, replace the
shared rules and workspace path with a server-enforced school/user authorization
model. Concurrent edits use a shared full-workspace snapshot; coordinate edits
to avoid one device overwriting another device's latest version.

## Existing records and backups

Records created in this version synchronize from the shared ATLAS document.
Records left in a previous account-private path such as
`users/{uid}/appData/current` are not copied automatically: safely importing
them requires access to that original account. Sign in to the old build and
export its SQL/SQLite backup, then import it into this version. Keep using **Database
& Sync → Export Database (SQL / SQLite)** for backups; importing merges records into the current
workspace without overwriting existing data.

Browser-local data is scoped to the exact browser profile and website origin.
It remains usable offline, but clearing browser site data can remove the local
copy. The shared Firestore copy is also available after reconnecting.

## Run locally

Open `Run ATLAS Localhost.bat`, then visit `http://localhost:5501/`. Use the
same URL each time so the browser uses the same local workspace.


## Storage format (updated)

The offline database is stored directly in SQLite format (`edusched-database.sqlite` / `edusched:data:sqlite:v1`).
The shared workspace is saved in `shared/atlas/appData/current` (`format: "sqlite-v1"`). If it ever exceeds about 700 KB it is split into parts stored in
`shared/atlas/appChunks/c0, c1, …`; the main document is written last and carries a revision id so
readers never combine parts from different saves. The existing rule for `shared/atlas/{document=**}`
already covers the parts, so no rules change is needed. Documents written by older versions
are still read and are upgraded on the next save. Devices that are
still running an older copy of ATLAS must refresh to the new version before they can read upgraded data.
