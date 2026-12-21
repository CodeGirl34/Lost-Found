# Lost & Found Campus

A Flutter app where students pin what they **lost** or **found** on campus,
like sticky notes on a corkboard. Built on the lab 4 code (login screen,
bottom nav bar, app theme) and using only the backend the course teaches:
**Firebase Auth** and **Cloud Firestore**.

## Run it

```bash
flutter pub get
flutter run                 # phone/emulator
flutter run -d chrome       # browser
```

The app is connected to the Firebase project `lost-and-found-campus-284f4`
(see "Firebase setup" below). Sign up with a real email address and open the
verification link Firebase sends you.

## What's inside

| Tab | What it does | Firestore |
|---|---|---|
| **Lost** | Open lost items, search, category filter chips | `.where('type', isEqualTo: 'lost').where('resolved', isEqualTo: false)` |
| **Found** | Same for found items | `.where('type', isEqualTo: 'found').where('resolved', isEqualTo: false)` |
| **Post** | Lost/Found switch, camera photo, title, auto category, location, date, contact | `.doc('lost_1734...').set(...)` (custom ID) |
| **Profile** | Name, karma, stats, latest campus activity, my posts, sign out | `orderBy('date', descending: true).startAt([today]).limit(5)`, `.where('ownerId', ...)` |

* **Post details**: owner can mark it returned (`update({'resolved': true})`),
  edit it (`update`) or delete it (`delete()`).
* **Folders** (button at the end of the category chips): every category
  as a folder; open one to see a photo grid of its items
  (`.where('category', isEqualTo: name)`).
* **Categories sort themselves**: type "gold earrings" and the post goes to
  *Accessories*. Each category has keywords (`lib/models/category.dart`).
* **Your own categories**: "+ New" on the Post tab or "New category" in
  Folders saves `categories/{name}` with a name, icon, colour and keywords.
  Long-press a folder you made to delete it.
* **Photos**: camera or gallery (`image_picker`). The photo is shrunk to
  900 px JPEG and saved as base64 text in the post's `photo` field, so no
  Firebase Storage is needed (Firestore documents can hold up to 1 MB).

Auth flow: sign up (`createUserWithEmailAndPassword` + `sendEmailVerification`)
-> verify screen (`reload()` + `emailVerified`) -> app. Sign in / sign out,
and `authStateChanges()` decides which screen shows.

## Data model

```
posts/{type_millis}
  type: 'lost' | 'found'
  title, description, category, location, contact: String
  date: 'yyyy-MM-dd'      (text, so orderBy('date') sorts correctly)
  resolved: bool
  ownerId, ownerEmail: String
  photo: String           (base64 JPEG, '' if none)

users/{uid}
  name, email: String
  karma: int              (+1 each time one of your posts is resolved)

categories/{name_lowercase}
  name, keywords ('umbrella, brolly'), iconIndex, colorIndex, createdBy
```

## Firebase setup (real app)

**Already done** for project `lost-and-found-campus-284f4` (console:
https://console.firebase.google.com/project/lost-and-found-campus-284f4):
Email/Password sign-in is on, Firestore is created (europe-west1), the rules in
`firestore.rules` are published, and Web/Android/iOS apps are registered with
their keys in `lib/firebase_options.dart`. Just run `flutter run`.

To set it up again from scratch (e.g. on another account):

1. Go to https://console.firebase.google.com, **Add project**.
2. **Build > Authentication > Get started > Sign-in method**: enable
   **Email/Password**.
3. **Build > Firestore Database > Create database** (pick a location near
   you, start in **test mode** for class, or paste the rules below).
4. In a terminal, in this folder:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pick your project and Android/iOS/Web. This replaces
   `lib/firebase_options.dart`.
5. `flutter run`.

No composite indexes are needed: the two-condition `.where()` uses only
equality, and sorting by date for the boards happens on the phone.

### Security rules

The rules live in `firestore.rules` (posts: anyone signed in reads, only the
owner creates/edits/deletes, owner and type can't change, photo under 1 MB;
users: only you read/write your own profile; categories: only the creator
deletes). Publish changes with `firebase deploy --only firestore:rules`
(the repo has `firebase.json` and `.firebaserc`) or paste the file into
Firestore > Rules > Publish.

## Project layout

```
lib/
  main.dart                    starts Firebase + ALL Firebase code (Auth + Firestore)
  firebase_options.dart        Firebase keys for Web, Android and iOS
  models/                      Post, Category, UserProfile (fromJson/toJson)
  services/                    photo_service, category_cache (no Firebase code)
  screens/                     login, register, verify_email, auth_gate, bottom_nav_bar,
                               board (Lost/Found), post, post_detail, profile,
                               folders, category_folder
  widgets/                     post_card, category_chips, new_category_sheet, ...
  theme/app_theme.dart         grown from the lab 4 AppTheme
assets/  fonts (Poppins, Permanent Marker) and Lottie animations
```

Motion: `flutter_animate` (staggered note drops, shakes, stamps),
`animations` (OpenContainer card-to-detail, fade-through tabs, shared-axis
page transitions), `lottie` (jumping pin loader, heart burst when an item
is returned) and plain Flutter implicit animations (sliding nav bubble,
Lost/Found switch, colour-changing form).

Android needs no extra permission for `image_picker`. iOS camera/photo
permission texts are already in `ios/Runner/Info.plist`.
