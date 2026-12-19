<div align="center">

<img width="140" height="140" alt="DRAYVE Logo" src="https://github.com/user-attachments/assets/41acf461-b777-4f1c-8812-f1c3946c129d" />

# 🏎️ DRAYVE — F1 2026 Drivers & Racing Hub Community

**Platform Komunitas Digital, Statistik Klasemen, & Telemetri Interaktif Formula 1 Musim 2026**

[![Version](https://img.shields.io/badge/Version-v2.0.0-E10600?style=for-the-badge)](https://github.com/leeviray/DRAYVE/releases)
[![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android%20APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/leeviray/DRAYVE/releases/download/v2.0.0/drayve.apk)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20FCM%20%7C%20Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![REST API](https://img.shields.io/badge/API-Jolpica%20Ergast%20%2B%20OpenF1-E10600?style=for-the-badge)](https://api.jolpi.ca)

### 📦 Unduhan & Live Demo

- **Download Android APK (v2.0.0):** [Unduh Langsung (`drayve.apk`)](https://github.com/leeviray/DRAYVE/releases/download/v2.0.0/drayve.apk) · [GitHub Releases](https://github.com/leeviray/DRAYVE/releases)
- **Live Web (Firebase — Utama):** [https://drayve-l44p1.web.app/](https://drayve-l44p1.web.app/)
- **Mirror Web:**
  - GitHub Pages: [https://leeviray.github.io/DRAYVE/](https://leeviray.github.io/DRAYVE/)
  - Vercel: [https://drayve-bay.vercel.app/](https://drayve-bay.vercel.app/)
  - Cloudflare: [https://long-dust-74f7.leeviqushairi.workers.dev/](https://long-dust-74f7.leeviqushairi.workers.dev/)
  - Netlify: [https://drayve.netlify.app/](https://drayve.netlify.app/)
- **Akun Demo Pengujian:** `admin@gmail.com` / `admin123`

</div>

---

## ⚡ Highlight Fitur Utama: Web vs Android (v2.0.0)

| 🌐 Versi Web (`drayve-l44p1.web.app`)                                                                                                                                                                 | 📱 Versi Android Native (`APK v2.0.0`)                                                                                                                                                                                                                                                                                                       |
| :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **3D Perspective Tilt & Spotlight Hover** pada kartu pembalap + Liquid Glass Top Navbar<br><br><img src="docs/screenshots/01_landing_drivers.jpg" width="420" alt="Web Landing & 3D Card" />          | **Floating Glass Bottom Navbar** di Landing & Detail Page + bendera rapi tanpa celah<br><br><img src="docs/screenshots/android_home_bottomnav.jpg" width="175" alt="Android Home & Bottom Nav" />                                                                                                                                            |
| **Real-Time Fan Discussion (Web)** memicu siaran notifikasi ke perangkat Android<br><br><img src="docs/screenshots/07_fan_discussion.jpg" width="420" alt="Web Fan Discussion" />                     | **Real-Time Push Notification (FCM)** otomatis masuk di lock screen & panel notifikasi HP saat ada komentar baru<br><br><img src="docs/screenshots/android_fcm_notification.jpg" width="150" alt="Android FCM Notification" /> <img src="docs/screenshots/android_fcm_notification2.jpg" width="150" alt="Android FCM Notification Panel" /> |
| **Sliding Overlay Auth & Pop-up OAuth** dengan latar parallax animasi 4-layer<br><br><img src="docs/screenshots/13_auth_sliding.jpg" width="420" alt="Web Auth Sliding" />                            | **Native Google Sign-In (`google_sign_in`)** + _keyboard-safe layout_ & sinkron foto Gmail<br><br><img src="docs/screenshots/android_auth_login.jpg" width="150" alt="Android Auth Login" /> <img src="docs/screenshots/android_auth_login2.jpg" width="150" alt="Android Google Account Picker" />                                          |
| **Tabel Race Result 7 Kolom Penuh** & `_DesktopUiScaler` adaptif layar lebar<br><br><img src="docs/screenshots/10_race_results.jpg" width="420" alt="Web Race Results" />                             | **Race Result Mobile-First** ringkas tanpa perlu scroll horizontal di layar HP<br><br><img src="docs/screenshots/android_race_results.jpg" width="175" alt="Android Race Results" />                                                                                                                                                         |
| **Interactive Creator Card & 60fps Idle Visuals** (Radar Chart, _Favorite & Like_, _Rating_)<br><br><img src="docs/screenshots/04_driver_statistics.jpg" width="420" alt="Web Creator & Telemetry" /> | **Driver Detail Proporsional & Optimasi HP Spek Rendah:** `ImageCache` 45 MB, _cacheWidth_ terukur, anti-flicker avatar, R8 shrinking & `--split-per-abi` (~23,8 MB)<br><br><img src="docs/screenshots/android_driver_detail.jpg" width="175" alt="Android Driver Detail" />                                                                 |

---

## 📖 Deskripsi Proyek

**DRAYVE** adalah aplikasi _multi-platform_ (Web & Mobile) bergaya _motorsport_ modern yang dirancang khusus menyambut era regulasi baru **Formula 1 Musim 2026**. Aplikasi ini menggabungkan **sinkronisasi data balap _real-time_ dari dua REST API publik**, **visualisasi grafik telemetri 5-sumbu (Radar Chart)**, **mesin grafis `CustomPainter` 60 FPS**, serta **fitur sosial komunitas berbasis Cloud Firestore**.

Proyek ini dikembangkan dengan menekankan prinsip **Object-Oriented Programming (OOP)** yang ketat, arsitektur kode yang modular (_Clean Separation of Concerns_), serta pengalaman pengguna (_User Experience_) berstandar produksi.

---

## 🖼️ Visual Showcase & Antarmuka (UI/UX)

### 🎬 Live Interactive Demo (Procedural Splash Animation & UI Preview)

Animasi pembuka logo **DRAYVE** yang dilukis secara prosedural menggunakan ekstraksi vektor `PathMetric` dan titik pijar (_leading light dot_) 60 FPS sebelum masuk ke _Landing Page_:

<div align="center">

![DRAYVE Splash & Interactive Demo GIF](docs/screenshots/SPLASHSCREEN-ezgif.com-video-to-gif-converter.gif)

</div>

### 1. Landing Page — 2026 F1 Drivers Hub, Live Search & Team Filter

Menampilkan kartu pembalap dengan efek **3D Perspective Tilt**, pencahayaan _radial spotlight_, filter 11 tim F1 2026, fitur _Favorite_, serta **iOS Liquid Glassmorphism Navbar**.

![Landing Page DRAYVE](docs/screenshots/01_landing_drivers.jpg)

### 2. Constructors Championship (F1 Teams 2026) & Team Profile Detail

Direktori 11 konstruktor F1 2026 lengkap dengan visualisasi mobil berpola _halftone_, serta halaman detail tim yang menampilkan sasis, _power unit_, _speed-stripe_ miring, dan poin konstruktor _live_ dari API.

|                F1 Teams 2026 Showcase                |      Constructor Team Profile & Chassis Detail      |
| :--------------------------------------------------: | :-------------------------------------------------: |
| ![F1 Teams 2026](docs/screenshots/02_teams_2026.jpg) | ![Team Detail](docs/screenshots/09_team_detail.jpg) |

### 3. 20-Round Race Calendar, Full Race Classification & Circuit Telemetry

Kalender 20 seri Grand Prix 2026 dengan ringkasan podium (P1–P3), tabel klasifikasi hasil balapan lengkap (P1–P22, Laps, Time/Retired, Points), serta halaman telemetri sirkuit (peta lintasan Interlagos, panjang trek, rekor lap).

|              F1 2026 Race Schedule & Podiums               |        Full Race Classification Table (P1–P22)        |               Circuit Track Map & Telemetry Stats               |
| :--------------------------------------------------------: | :---------------------------------------------------: | :-------------------------------------------------------------: |
| ![F1 Schedule 2026](docs/screenshots/03_schedule_2026.jpg) | ![Race Results](docs/screenshots/10_race_results.jpg) | ![Circuit Telemetry](docs/screenshots/11_circuit_telemetry.jpg) |

### 4. Driver Detail — 5-Axis Telemetry Radar Chart & Career Biography

Halaman profil pembalap dengan _Hero Cutout Banner_ bertumpuk, **Radar Chart 5-Sumbu** (_Wins, Podiums, Top 10s, Consistency, Poles_), statistik musim & karier, serta biografi perjalanan karier yang terintegrasi dengan foto berlisensi _Wikimedia Commons_.

|              Driver Telemetry & 5-Axis Radar Chart              |           Career Biography & Wikimedia Integration            |
| :-------------------------------------------------------------: | :-----------------------------------------------------------: |
| ![Driver Statistics](docs/screenshots/04_driver_statistics.jpg) | ![Driver Biography](docs/screenshots/05_driver_biography.jpg) |

### 5. Social Updates & Real-Time Fan Discussion (Cloud Firestore)

Platform interaksi penggemar yang menyediakan _feed_ unggahan terbaru pembalap (dilengkapi _PhotoView zoom_) serta ruang obrolan diskusi _real-time_ per pembalap menggunakan `StreamBuilder` Firestore.

|               Latest Driver Social Updates                |               Real-Time Fan Discussion Room               |
| :-------------------------------------------------------: | :-------------------------------------------------------: |
| ![Latest Updates](docs/screenshots/06_latest_updates.jpg) | ![Fan Discussion](docs/screenshots/07_fan_discussion.jpg) |

### 6. Interactive Creator Card, Smart App Rating & Authentication

Kartu profil tim pengembang interaktif dengan **5-Bar Audio Wave Visualizer** yang bergerak mengikuti status _Play/Pause_, dialog penilaian bintang 5 berbasis Firestore (`app_ratings`), serta halaman autentikasi bergaya _Sliding Overlay_.

|               Interactive Music-Style Creator Card                |          Smart 5-Star App Rating Dialog           |             Sliding Overlay Login / Sign-Up & OAuth             |
| :---------------------------------------------------------------: | :-----------------------------------------------: | :-------------------------------------------------------------: |
| ![Creator Card About](docs/screenshots/08_creator_card_about.jpg) | ![App Rating](docs/screenshots/12_app_rating.jpg) | ![Authentication UI](docs/screenshots/13_auth_login_signup.png) |

### 7. Android Native App (v2.0.0) & Real-Time Push Notification

Tampilan lengkap seluruh halaman aplikasi native Android hasil kompilasi `flutter build apk --release` dengan tata letak responsif mobile dan notifikasi _real-time_ FCM:

|                                        Splash Screen Prosedural                                        |                                    Drivers Hub & Floating Bottom Nav                                     |                                      Favorite Drivers Filter                                       |
| :----------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------: |
|       <img src="docs/screenshots/android_splash.jpg" width="200" alt="Android Splash Screen" />        |   <img src="docs/screenshots/android_home_bottomnav.jpg" width="200" alt="Android Home Bottom Nav" />    |   <img src="docs/screenshots/android_favorite.jpg" width="200" alt="Android Favorite Drivers" />   |
|                                       **F1 2026 Teams Showcase**                                       |                                      **Team Detail & Chassis Info**                                      |                                     **F1 2026 Race Schedule**                                      |
|       <img src="docs/screenshots/android_teams.jpg" width="200" alt="Android Teams Showcase" />        |       <img src="docs/screenshots/android_team_detail.jpg" width="200" alt="Android Team Detail" />       |    <img src="docs/screenshots/android_schedule.jpg" width="200" alt="Android Race Schedule" />     |
|                                    **Mobile-Friendly Race Results**                                    |                                       **Circuit Map & Telemetry**                                        |                                  **Driver Detail & Radar Chart**                                   |
|     <img src="docs/screenshots/android_race_results.jpg" width="200" alt="Android Race Results" />     | <img src="docs/screenshots/android_circuit_telemetry.jpg" width="200" alt="Android Circuit Telemetry" /> |  <img src="docs/screenshots/android_driver_detail.jpg" width="200" alt="Android Driver Detail" />  |
|                                      **Driver Career Biography**                                       |                                   **Latest Updates & Fullscreen Zoom**                                   |                                    **Real-Time Fan Discussion**                                    |
| <img src="docs/screenshots/android_driver_biography.jpg" width="200" alt="Android Driver Biography" /> |    <img src="docs/screenshots/android_latest_updates.jpg" width="200" alt="Android Latest Updates" />    | <img src="docs/screenshots/android_fan_discussion.jpg" width="200" alt="Android Fan Discussion" /> |
|                                         **About App (v2.0.0)**                                         |                                   **Interactive Mobile Creator Card**                                    |                                    **Smart 5-Star App Rating**                                     |
|        <img src="docs/screenshots/android_about_app.jpg" width="200" alt="Android About App" />        |      <img src="docs/screenshots/android_creator_card.jpg" width="200" alt="Android Creator Card" />      |     <img src="docs/screenshots/android_app_rating.jpg" width="200" alt="Android App Rating" />     |
|                                         **Keyboard-Safe Auth**                                         |                                        **Google Account Picker**                                         |                                  **Profile & Gmail Avatar Sync**                                   |
|       <img src="docs/screenshots/android_auth_login.jpg" width="200" alt="Android Auth Login" />       |      <img src="docs/screenshots/android_auth_login2.jpg" width="200" alt="Android Google Picker" />      |     <img src="docs/screenshots/android_profile.jpg" width="200" alt="Android Profile Page" />      |
|                                   **FCM Notification (Lock Screen)**                                   |                                       **FCM Notification (Panel)**                                       |                                       **Photo Viewer Zoom**                                        |
| <img src="docs/screenshots/android_fcm_notification.jpg" width="200" alt="Android FCM Lock Screen" />  |     <img src="docs/screenshots/android_fcm_notification2.jpg" width="200" alt="Android FCM Panel" />     |   <img src="docs/screenshots/android_photo_viewer.jpg" width="200" alt="Android Photo Viewer" />   |

---

## 🏆 Sorotan Teknis & Arsitektur (Engineering Highlights)

### 1. 🧱 Penerapan Pilar Object-Oriented Programming (OOP) Murni

Arsitektur model data pada `lib/models/` dirancang mengimplementasikan konsep OOP secara nyata:

- **Inheritance (Pewarisan):** Class `Statistik` (`lib/models/statistik.dart`) mewarisi atribut dan perilaku dasar dari superclass `BioAtlet` (`lib/models/bio_atlet.dart`) menggunakan konstruktor `super.id`, `super.nama`, `super.negara`, `super.fotoAset`, dan `super.fotoUrl`.
- **Encapsulation (Enkapsulasi):** Data klasemen sensitif seperti `_poin`, `_podium`, `_juaraDunia`, `_posisi`, dan `_menang` dideklarasikan sebagai _private fields_ dan hanya diakses melalui _getter_ serta dimodifikasi melalui _setter_ yang memiliki validasi integritas data (`nilaiBaru >= 0`).
- **Polymorphism (Polimorfisme):** Subclass `Statistik` melakukan `@override` terhadap method `tampilkanProfil()` milik `BioAtlet` untuk menghasilkan representasi spesifik pembalap Formula 1 beserta tim, nomor mobil, dan perolehan poinnya.

```dart
// Cuplikan implementasi OOP pada lib/models/statistik.dart
class Statistik extends BioAtlet {
  final String tim;
  final int nomorMobil;
  int _poin; // Private encapsulated field

  int get poin => _poin;
  set poin(int nilaiBaru) {
    if (nilaiBaru >= 0) _poin = nilaiBaru;
  }

  @override
  String tampilkanProfil() {
    return "Pembalap F1: $nama (No. $nomorMobil) dari tim $tim. Total Poin: $_poin";
  }
}
```

### 2. 🌐 Dual REST API Parallel Synchronization & Resilient Caching

Layanan `ApiService` (`lib/services/api_services.dart`) melakukan sinkronisasi paralel menggunakan `Dio` dan `Future.wait` terhadap dua sumber data eksternal sekaligus:

1. **Jolpica F1 API (Ergast Successor):** Menarik klasemen konstruktor (`constructorStandings.json`), klasemen pembalap (`driverStandings.json`), hasil Grand Prix penuh (`results.json`), serta hasil _Sprint Race_ (`sprint.json`).
2. **OpenF1 API (`api.openf1.org`):** Menarik foto _headshot_ resmi terbaru setiap pembalap dan memodifikasi parameter transformasi Cloudinary (`3col/image.png`) secara dinamis untuk resolusi tinggi.

- **Smart Caching & Graceful Fallback:** Dilengkapi _static Future cache_ agar tidak terjadi pemanggilan API berulang saat berganti halaman, normalisasi karakter diakritik/Unicode (`_normalizeKey`), serta _automatic fallback_ ke dataset lokal (`lib/data/`) apabila jaringan terputus.

### 3. 🎨 Custom Canvas Rendering, Vector PathMetrics & 3D Matrix Projection

- **Procedural Vector Splash Animation (`lib/pages/splash_screen.dart`):** Animasi pembuka tidak menggunakan aset video/GIF, melainkan dirender secara prosedural menggunakan kurva Bézier (`Path`) pada `_DrayveLogoPainter`. Menggunakan `PathMetric.extractPath` dan `getTangentForOffset` untuk menciptakan efek garis cahaya putih dengan titik pijar (_leading dot_) di ujung tarikan garis sebelum bertransformasi menjadi logo merah F1.
- **3D Perspective Tilt Driver Cards (`lib/widgets/driver_card.dart`):** Kartu pembalap merespons koordinat kursor secara _real-time_ menggunakan transformasi perspektif 3D (`Matrix4.identity()..setEntry(3, 2, 0.001)..rotateX(tiltX)..rotateY(tiltY)`) yang dipadukan dengan _radial spotlight gradient_ mengikuti posisi mouse.
- **4-Layer Parallax Ambient Background (`lib/widgets/animated_background.dart`):** Digerakkan oleh `Ticker` khusus yang merender _breathing radial blobs_, kolase F1 hemat memori (`cacheWidth: 1920`), serta _cursor glow_ aditif (`BlendMode.plus`) yang dihaluskan dengan rumus peluruhan eksponensial.
- **iOS Liquid Glassmorphism (`lib/widgets/custom_navbar.dart`):** Mengombinasikan `BackdropFilter` blur dengan `_GlassBorderPainter` untuk menghasilkan _specular highlight border_ layaknya kaca asli.

### 4. 🖥️ Exponential Smooth Scroll Physics & Adaptive Desktop Scaler

- **Custom Scroll Physics (`lib/widgets/smooth_scroll.dart`):** Mengatasi masalah _jumping/stuttering_ bawaan _mouse wheel_ dan _trackpad_ pada Flutter Web dengan membangun `_SmoothScrollPosition` (`ScrollPositionWithSingleContext`). Seluruh delta input diakumulasikan ke satu target dan diinterpolasi setiap frame menggunakan persamaan smoothing eksponensial:
  $$\text{step} = (\text{target} - \text{pixels}) \times \left(1 - e^{-\text{smoothing} \cdot \Delta t}\right)$$
- **Proportional Desktop Viewport Scaler (`lib/main.dart`):** Widget `_DesktopUiScaler` secara otomatis menskalakan tampilan berbasis resolusi desain acuan `1920px` sehingga antarmuka pada laptop dengan _Windows Display Scaling_ 125%–150% tetap terlihat proporsional tanpa _overflow_, serta beralih ke mode responsif mobile pada lebar `< 800px`.

### 5. 🔐 Full-Stack Firebase Architecture & Hardened Security Rules

- **"Try Before You Buy" Auth Flow (`lib/providers/auth_provider.dart`):** Menggunakan `Provider` dan stream `FirebaseAuth.instance.authStateChanges()`. Pengunjung bebas mengeksplorasi seluruh statistik, jadwal, dan biografi, namun tindakan interaktif (_Favorite Driver, Like/Comment Post, Live Discussion, App Rating_) akan memicu halaman autentikasi (`AuthPage`) dengan dukungan **Email/Password**, **Reset Password**, serta **Social OAuth (Google, Facebook, X/Twitter)**.
- **Real-Time Fan Discussion (`lib/pages/discussion.dart`):** Ruang obrolan spesifik per pembalap menggunakan `StreamBuilder` Cloud Firestore dengan indikator waktu relatif (`timeago`) dan _avatar caching_.
- **Base64 Serverless Profile Picture (`lib/pages/profile_page.dart`):** Pembaruan foto profil pengguna menggunakan `image_picker` dengan kompresi terukur yang di-encode ke format Base64 langsung ke dokumen Firestore pengguna.
- **Server-Side Firestore Rules (`firestore.rules`):** Aturan keamanan ketat di sisi server yang memvalidasi kepemilikan dokumen (`request.auth.uid == userId`) serta memvalidasi skema, tipe data, rentang nilai (rating 1–5), panjang string (`<= 1000` karakter), dan waktu server (`request.time`) pada koleksi `app_ratings`.

### 6. 🔔 Real-Time Push Notification (FCM) & Optimasi Mobile Android (v2.0.0)

- **Integrasi FCM & Trigger Backend Vercel (`lib/services/notification_service.dart` & `lib/pages/discussion.dart`):** Perangkat Android berlangganan topik `drayve_discussions` melalui Firebase Cloud Messaging (FCM). Setiap komentar baru di _Fan Discussion_ (baik dikirim dari Web maupun Android) memicu _endpoint_ backend `https://drayve-notif-api.vercel.app` untuk menyiarkan notifikasi push _real-time_ ke pengguna Android.
- **Optimasi UX & Performa Khusus Android (`!kIsWeb`):** Tata letak _keyboard-safe auth layout_ pada halaman Login/Sign-Up & Profile, tata letak _mobile creator card_ dengan proporsi foto terpusat, navigasi bawah kaca transparan (_floating bottom glass navbar_), penyesuaian _bottom padding_ agar daftar **Teams** & **Schedule** tidak tertutup navbar, serta pembatasan _cache_ dekode gambar dan penghentian _idle ticker_ agar tetap ringan pada perangkat Android berspesifikasi rendah.

---

## 📦 Modul Fitur Lengkap

| Modul                                 | File Utama                                    | Deskripsi Fitur                                                                                                                                                           |
| :------------------------------------ | :-------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Drivers Hub & Filter**              | `landing_page.dart`                           | Grid responsif 22 pembalap F1 2026 dengan pencarian _real-time_ (nama, tim, nomor mobil), filter per tim, tab _Favorite_, dan efek _Shimmer Skeleton_.                    |
| **Driver Telemetry & Bio**            | `driver_detail_page.dart`, `bio.dart`         | _Hero banner_ bergradasi sesuai tim, **5-Axis Radar Chart** (`fl_chart`), statistik musim 2026 & karier, serta biografi lengkap dengan foto _Creative Commons_ Wikimedia. |
| **Social Updates & Zoom**             | `latest_post.dart`, `photo_viewer_page.dart`  | Unggahan media sosial pembalap dengan fitur _Like_ interaktif dan pratinjau gambar _pinch-to-zoom_ (`photo_view`) bertransisi `Hero`.                                     |
| **2026 Teams Showcase**               | `teams_page.dart`                             | Direktori 11 konstruktor F1 2026 (termasuk **Audi** & **Cadillac**), profil sasis & _power unit_, _halftone speed pattern_, dan navigasi langsung ke pembalap.            |
| **Race Schedule & Circuits**          | `schedule_page.dart`, `race_detail_page.dart` | Kalender 20 seri GP 2026 lengkap dengan podium P1–P3, tabel hasil penuh (P1–P22, Laps, Time/DNF, Points), peta sirkuit, statistik trek, dan FAQ interaktif.               |
| **Smart App Rating**                  | `landing_page.dart`                           | Pop-up penilaian bintang 5 cerdas yang muncul otomatis setelah 10 kali navigasi menu (dilacak via `SharedPreferences` dengan fitur tunda 7 hari).                         |
| **Interactive Creator Card**          | `aboutme_page.dart`                           | Kartu profil anggota tim bergaya _Music Player_ dengan animasi _staggered slide_, _5-bar audio visualizer_, _beat-pulsing headphones_, dan palet gradien dinamis.         |
| **Real-Time Discussion & Push Notif** | `discussion.dart`                             | Ruang diskusi penggemar _real-time_ per pembalap berbasis Cloud Firestore (`StreamBuilder` + `timeago`) yang memicu notifikasi FCM lintas platform (Web → Android).       |
| **Auth & Manajemen Profil**           | `login_signup_page.dart`, `profile_page.dart` | Sistem login _"Try Before You Buy"_ (Email/Password, Reset Password, Social OAuth) serta pengelolaan profil pengguna & unggah foto berbasis Base64 Firestore.             |

---

## 📂 Struktur Direktori Proyek

```text
lib/
├── data/
│   ├── bio_karir.dart          # Dataset biografi perjalanan karier 22 pembalap
│   ├── circuit_data.dart       # Koordinat outline & metadata sirkuit F1
│   ├── data.dart               # Dataset utama objek Statistik pembalap 2026
│   ├── data_sosmed.dart        # Data postingan & komentar sosial media pembalap
│   ├── f1_photos.dart          # Repositori URL foto Wikimedia Commons & fallback aset
│   ├── f1_teams.dart           # Dataset 11 konstruktor F1 2026, sasis, & power unit
│   ├── race_detail_data.dart   # Detail sirkuit, rekor lap, & mapping kode pembalap
│   ├── schedule_data.dart      # Kalender 20 balapan 2026 & hasil penuh P1-P22
│   └── statistikv2.dart        # Statistik mendalam musim 2026 (GP + Sprint) & karier
├── models/
│   ├── bio_atlet.dart          # Superclass BioAtlet (Base Model)
│   ├── circuit.dart            # Model data Circuit
│   └── statistik.dart          # Subclass Statistik (Inheritance, Encapsulation, Polymorphism)
├── pages/
│   ├── aboutme_page.dart       # Halaman profil aplikasi & Interactive Creator Card
│   ├── bio.dart                # Tab biografi pembalap
│   ├── discussion.dart         # Tab diskusi penggemar real-time (Cloud Firestore)
│   ├── driver_detail_page.dart # Halaman detail pembalap & 5-Axis Radar Chart
│   ├── landing_page.dart       # Halaman utama, pencarian, filter tim, & sistem rating
│   ├── latest_post.dart        # Tab unggahan sosial pembalap
│   ├── login_signup_page.dart  # Halaman autentikasi (Sliding Desktop UI & Social OAuth)
│   ├── photo_viewer_page.dart  # Halaman zoom gambar interaktif (PhotoView)
│   ├── profile_page.dart       # Manajemen akun & upload avatar Base64
│   ├── race_detail_page.dart   # Halaman detail GP (Tab Results, Circuits, About FAQ)
│   ├── schedule_page.dart      # Halaman kalender balapan 2026
│   ├── splash_screen.dart      # Animasi splash screen prosedural berbasis PathMetric
│   └── teams_page.dart         # Halaman daftar konstruktor & detail tim
├── providers/
│   ├── auth_provider.dart      # State management autentikasi & sinkronisasi profil Firebase
│   └── favorite_provider.dart  # State management pembalap favorit & like postingan (Firestore)
├── services/
│   ├── api_services.dart       # Integrasi paralel Jolpica Ergast API & OpenF1 API
│   └── notification_service.dart # Setup Firebase Cloud Messaging (FCM) & topic subscription Android
├── styles/
│   ├── app_theme.dart          # Konfigurasi tema aplikasi
│   ├── colors.dart             # Konstanta palet warna DRAYVE
│   └── text_styles.dart        # Tipografi standar aplikasi
├── widgets/
│   ├── animated_background.dart# 4-layer parallax background & cursor glow painter
│   ├── custom_navbar.dart      # iOS liquid glassmorphism navbar dengan specular border
│   ├── drayve_network_image.dart# Pemuat gambar lintas platform (Web & Native Cache)
│   ├── drayve_page_route.dart  # Custom page route transition (Fade + Scale)
│   ├── driver_avatar.dart      # Avatar pembalap pintar (OpenF1 Headshot -> Local Fallback)
│   ├── driver_card.dart        # Kartu pembalap 3D tilt & radial spotlight
│   ├── interactive.dart        # Widget animasi RevealOnce & HoverScale
│   ├── smooth_scroll.dart      # Custom exponential smooth scroll physics untuk Web
│   └── user_avatar.dart        # Avatar pengguna anti-flicker (Base64 cached + foto Gmail)
├── firebase_options.dart       # Konfigurasi platform Firebase
└── main.dart                   # Entry point, MultiProvider, & Desktop UI Scaler
```

---

## 🛠️ Teknologi & Packages Utama

- **Framework & Bahasa:** Flutter SDK & Dart (`^3.13.2`)
- **Backend & Cloud:** Firebase Core, Firebase Authentication, Cloud Firestore, Firebase Cloud Messaging (FCM), Firebase Hosting, Node.js/Express (Vercel — backend notifikasi)
- **State Management:** `provider` (`ChangeNotifierProvider`, `Consumer`)
- **Networking & Caching:** `dio`, `cached_network_image`, `shared_preferences`
- **Visualisasi & UI/Animasi:** `fl_chart` (Radar Chart), `flutter_glass_morphism`, `flutter_animate`, `shimmer`, `photo_view`
- **Tipografi:** Custom Font `Ethnocentric` & `google_fonts` (`Montserrat`, `Poppins`, `Caveat`)
- **Utilitas:** `image_picker`, `url_launcher`, `timeago`, `google_sign_in`, `share_plus`

---

## 👥 Tim Pengembang (Created By)

Proyek ini disusun dan dikembangkan oleh mahasiswa **Universitas Negeri Surabaya (UNESA)**:

| No  | Nama Lengkap                        | NIM / Email Institusi         | GitHub                                               | Instagram                                                    |
| :-: | :---------------------------------- | :---------------------------- | :--------------------------------------------------- | :----------------------------------------------------------- |
|  1  | **Leevi Qushai Ray Iftikhar**       | `25051204390@mhs.unesa.ac.id` | [@leeviray](https://github.com/leeviray)             | [@l.qushai\_](https://www.instagram.com/l.qushai_/)          |
|  2  | **Akmal Priyatama Fadilah Ramdhan** | `25051204410@mhs.unesa.ac.id` | [@fadilsss-ai](https://github.com/fadilsss-ai)       | [@faadills](https://www.instagram.com/faadills)              |
|  3  | **Gigih Juang Prananta**            | `25051204416@mhs.unesa.ac.id` | [@Gigih-Juang](https://github.com/Gigih-Juang)       | [@gihh_jprn](https://www.instagram.com/gihh_jprn)            |
|  4  | **Prawira Habib Dewangga**          | `25051204394@mhs.unesa.ac.id` | [@dewanggaJunior](https://github.com/dewanggaJunior) | [@dewasawithdewa](https://www.instagram.com/dewasawithdewa/) |
|  5  | **Anggito Satrio Wicaksono**        | `25051204428@mhs.unesa.ac.id` | [@anggitosatrio](https://github.com/anggitosatrio)   | [@angstrww](https://www.instagram.com/angstrww/)             |

---

## 🚀 Cara Menjalankan Secara Lokal

1. **Clone repositori ini:**

   ```bash
   git clone https://github.com/leeviray/DRAYVE.git
   cd DRAYVE
   ```

2. **Unduh seluruh dependensi paket:**

   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi (Web / Chrome atau Android):**

   ```bash
   flutter run -d chrome
   ```

4. **Build versi produksi (Web & Android APK):**
   ```bash
   flutter build web --release
   flutter build apk --release
   ```

### 📱 Cara Install APK Android (v2.0.0)

1. Unduh langsung file **`drayve.apk`** melalui tautan berikut: [https://github.com/leeviray/DRAYVE/releases/download/v2.0.0/drayve.apk](https://github.com/leeviray/DRAYVE/releases/download/v2.0.0/drayve.apk) (atau buka halaman [GitHub Releases](https://github.com/leeviray/DRAYVE/releases)).
2. Jika sebelumnya sudah terpasang aplikasi versi debug atau versi lama dengan _signature_ berbeda, **uninstall** terlebih dahulu agar instalasi tidak gagal.
3. Buka file `.apk` di perangkat Android (izinkan _Install from unknown sources_ jika diminta), lalu ketuk **Install**.
