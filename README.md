# Lost & Found

A Flutter app where students pin what they **lost** or **found** on campus,
like sticky notes on a corkboard.

## Run the demo

```bash
flutter pub get
flutter run -t lib/main_demo.dart          # phone/emulator
flutter run -d chrome -t lib/main_demo.dart  # browser
```

Demo mode keeps everything in memory with sample posts. Any email and an
8+ character password signs you in.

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



## Project layout

```
lib/
  main.dart / main_demo.dart   real app / demo entry points
  firebase_options.dart        placeholder, replaced by flutterfire configure
  demo/demo_mode.dart          in-memory stand-in for Firebase
  models/                      Post, Category, UserProfile (fromJson/toJson)
  services/                    auth_service, firestore_service, photo_service, category_cache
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
