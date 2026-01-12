# Ghost Runner App

Aplikasi stopwatch khusus untuk **speedrunner**, **cuber**, dan profesional yang ingin mengalahkan rekor pribadi (Personal Best/PB). Fitur utama adalah indikator **"Ghost Runner"** yang menampilkan pace secara real-time—**hijau** jika lebih cepat dari target, **oranye** jika lebih lambat.

---

## Daftar Isi

1. [Struktur Proyek](#struktur-proyek)
2. [Tech Stack](#tech-stack)
3. [Penjelasan Kode](#penjelasan-kode)
   - [pubspec.yaml](#pubspecyaml)
   - [main.dart](#maindart)
   - [Models](#models)
   - [Providers](#providers)
   - [Screens](#screens)
   - [Widgets](#widgets)
   - [Theme](#theme)
4. [Cara Menjalankan Proyek](#cara-menjalankan-proyek)

---

## Struktur Proyek

```
ghost_runner_app/
├── lib/
│   ├── main.dart                  # Entry point aplikasi
│   ├── models/
│   │   ├── topic.dart             # Model topik/kategori
│   │   ├── timer_state.dart       # State stopwatch
│   │   ├── lap.dart               # Model data lap
│   │   └── attempt.dart           # Model percobaan
│   ├── providers/
│   │   ├── timer_provider.dart    # State management timer
│   │   └── topic_provider.dart    # State management topik & attempt
│   ├── screens/
│   │   ├── home_screen.dart       # Layar utama stopwatch
│   │   ├── topics_screen.dart     # Layar daftar topik
│   │   └── records_screen.dart    # Layar riwayat percobaan
│   ├── widgets/
│   │   ├── timer_display.dart     # Widget tampilan waktu
│   │   ├── ghost_indicator.dart   # Indikator pace
│   │   ├── lap_list_display.dart  # Widget daftar lap
│   │   ├── animated_button.dart   # Tombol dengan animasi
│   │   └── attempt_card.dart      # Kartu riwayat percobaan
│   └── theme/
│       ├── app_colors.dart        # Palet warna aplikasi
│       └── app_animations.dart    # Konstanta animasi
├── fonts/
│   └── InterTight-*.ttf           # Font kustom
├── pubspec.yaml                   # Konfigurasi dependencies
└── README.md
```

---

## Tech Stack

| Kategori | Library | Deskripsi |
|----------|---------|-----------|
| **Framework** | Flutter 3.x | SDK pengembangan mobile cross-platform |
| **State Management** | `flutter_riverpod` ^3.1.0 | Reactive state management modern |
| **Persistensi** | `hive_flutter` ^1.1.0 | Database key-value yang cepat |
| **UI Library** | `forui` ^0.17.0 | Komponen UI minimalis |
| **Animasi** | `flutter_animate` ^4.5.2 | Library animasi deklaratif |
| **Haptic Feedback** | `flutter_vibrate` ^1.3.0 | Feedback getaran pada aksi |
| **Wakelock** | `wakelock_plus` ^1.4.0 | Menjaga layar tetap menyala |
| **UUID** | `uuid` ^4.5.1 | Generator ID unik |
| **Font** | InterTight Variable | Tipografi presisi untuk timer |

---

## Penjelasan Kode

### pubspec.yaml

File konfigurasi utama proyek Flutter:

```yaml
name: ghost_runner_app
version: 1.0.0+1

environment:
  sdk: ^3.10.4        # Versi Dart SDK minimum

dependencies:
  flutter:
    sdk: flutter
  forui: ^0.17.0           # UI components
  flutter_riverpod: ^3.1.0 # State management
  flutter_animate: ^4.5.2  # Animasi
  hive: ^2.2.3             # Database
  hive_flutter: ^1.1.0     # Hive integration
  wakelock_plus: ^1.4.0    # Layar tetap menyala
  flutter_vibrate: ^1.3.0  # Haptic feedback
  uuid: ^4.5.1             # UUID generator
  cupertino_icons: ^1.0.8  # Ikon fallback

fonts:
  - family: InterTight
    fonts:
      - asset: fonts/InterTight-VariableFont_wght.ttf
      - asset: fonts/InterTight-Italic-VariableFont_wght.ttf
        style: italic
```

**Penjelasan:**
- **Dependencies** mendefinisikan library eksternal yang dibutuhkan
- **Environment** menentukan versi Dart SDK yang kompatibel
- **Fonts** mendaftarkan font kustom InterTight untuk tampilan angka yang presisi

---

### main.dart

Entry point aplikasi yang menginisialisasi Hive dan mengatur tema global.

**Fungsi Utama:**

1. **Inisialisasi Hive**
   ```dart
   await Hive.initFlutter();
   await Hive.openBox('topics');
   await Hive.openBox('attempts');
   ```
   Membuka dua box untuk menyimpan data topik dan percobaan secara lokal.

2. **Provider Scope**
   ```dart
   ProviderScope(child: GhostRunnerApp())
   ```
   Membungkus aplikasi dengan Riverpod untuk state management.

3. **Tema Aplikasi**
   - Dark mode dengan palet monokrom
   - Font `InterTight` untuk semua teks
   - ColorScheme berbasis `AppColors`
   - Styling konsisten untuk AppBar, Card, Dialog, Button, dan Input

---

### Models

#### `topic.dart`

Representasi kategori/topik yang akan diukur (misal: "Rubik's 3x3").

| Property | Tipe | Deskripsi |
|----------|------|-----------|
| `id` | `String` | ID unik topik |
| `name` | `String` | Nama topik |
| `targetRecord` | `Duration` | Waktu target yang ingin dikalahkan |
| `currentBest` | `Duration?` | Rekor terbaik saat ini |
| `createdAt` | `DateTime` | Tanggal pembuatan |
| `attemptIds` | `List<String>` | ID semua percobaan terkait |

**Method:**
- `toMap()` / `fromMap()` — Serialisasi untuk penyimpanan Hive
- `copyWith()` — Membuat salinan dengan modifikasi

---

#### `timer_state.dart`

State stopwatch yang dikelola oleh Riverpod.

| Property | Tipe | Deskripsi |
|----------|------|-----------|
| `elapsed` | `Duration` | Waktu yang telah berlalu |
| `status` | `TimerStatus` | `idle`, `running`, atau `paused` |
| `laps` | `List<Duration>` | Daftar waktu lap |
| `startTime` | `DateTime?` | Waktu mulai timer |

**Getter:**
- `isRunning`, `isIdle`, `isPaused` — Status timer
- `lapCount` — Jumlah lap yang tercatat

---

#### `lap.dart`

Data satu lap dalam percobaan.

| Property | Tipe | Deskripsi |
|----------|------|-----------|
| `lapNumber` | `int` | Nomor urut lap |
| `lapTime` | `Duration` | Waktu kumulatif saat lap |
| `splitTime` | `Duration` | Waktu antar lap |

---

#### `attempt.dart`

Rekaman satu percobaan lengkap.

| Property | Tipe | Deskripsi |
|----------|------|-----------|
| `id` | `String` | ID unik percobaan |
| `topicId` | `String` | ID topik terkait |
| `finalTime` | `Duration` | Waktu akhir |
| `timestamp` | `DateTime` | Waktu percobaan dilakukan |
| `beatRecord` | `bool` | Apakah mengalahkan rekor |
| `laps` | `List<Lap>` | Data semua lap |
| `targetAtTime` | `Duration?` | Target saat percobaan |
| `improvement` | `Duration?` | Selisih dengan target |

**Factory:**
- `Attempt.create()` — Membuat attempt dengan kalkulasi otomatis

---

### Providers

#### `timer_provider.dart`

Mengelola logika stopwatch dengan presisi tinggi.

**Fitur:**
- Update pada **60 FPS** menggunakan `Timer.periodic(16ms)`
- Kalkulasi waktu berbasis `DateTime.now()` delta untuk akurasi
- Penanganan pause/resume dengan `_accumulatedTime`
- Proteksi lap dalam 100ms untuk mencegah double-tap
- Maksimum 999 lap

**API:**
```dart
ref.read(timerProvider.notifier).start();
ref.read(timerProvider.notifier).stop();
ref.read(timerProvider.notifier).reset();
ref.read(timerProvider.notifier).addLap();
```

---

#### `topic_provider.dart`

Mengelola topik dan percobaan dengan persistensi Hive.

**Providers:**

| Provider | Tipe | Deskripsi |
|----------|------|-----------|
| `topicProvider` | `List<Topic>` | Daftar semua topik |
| `selectedTopicIdProvider` | `String?` | ID topik yang dipilih |
| `selectedTopicProvider` | `Topic?` | Topik yang dipilih (derived) |

**API:**
```dart
ref.read(topicProvider.notifier).addTopic(topic);
ref.read(topicProvider.notifier).updateTopic(topic);
ref.read(topicProvider.notifier).deleteTopic(topicId);
ref.read(topicProvider.notifier).addAttempt(attempt);
ref.read(topicProvider.notifier).getAttemptsForTopic(topicId);
```

---

### Screens

#### `home_screen.dart`

Layar utama aplikasi dengan stopwatch dan kontrol.

**Komponen:**
- **Header** — Navigasi ke Topics dan Records
- **Timer Display** — Tampilan waktu MM:SS:mmm
- **Ghost Indicator** — Indikator pace real-time
- **Tombol Start/Stop** — Aksi utama dengan warna dinamis
- **Tombol Lap/Reset** — Aksi sekunder
- **Lap List** — Daftar 5 lap terakhir
- **Footer** — Info target dan best time

**Fitur:**
- Wakelock untuk menjaga layar menyala
- Haptic feedback pada aksi
- Dialog saat stop dengan opsi Save/Discard
- Celebrasi animasi saat record beaten

---

#### `topics_screen.dart`

Layar untuk mengelola topik.

**Fitur:**
- Daftar topik dengan indikator seleksi
- Tombol FAB untuk menambah topik baru
- Dialog form dengan input nama dan target waktu (MM:SS:MS)
- Konfirmasi hapus dengan peringatan cascade delete
- Empty state dengan panduan pembuatan topik

---

#### `records_screen.dart`

Layar riwayat percobaan untuk topik tertentu.

**Komponen:**
- **Stats Card** — Total attempts, records beaten, best time, average time
- **Attempt List** — Daftar semua percobaan dengan `AttemptCard`
- **Empty State** — Tampilan saat belum ada percobaan

---

### Widgets

#### `timer_display.dart`

Widget tampilan waktu utama yang terpisah untuk optimasi render.

**Desain:**
- Format **MM:SS:mmm**
- Monospace font dengan `tabularFigures` untuk mencegah jitter
- Shadow glow saat timer aktif
- Border subtle dengan elevated surface

---

#### `ghost_indicator.dart`

Indikator pace "Ghost Runner" yang membandingkan waktu dengan target.

**Logika:**
- Menghitung delta antara elapsed dan target
- Menampilkan progress bar relatif terhadap target
- Warna cyan (`ahead`) jika lebih cepat, oranye (`behind`) jika lebih lambat
- Haptic feedback + glow pulse saat transisi state
- Pesan seperti "2.345s ahead" atau "1.200s behind"

---

#### `lap_list_display.dart`

Daftar lap dengan split time.

**Fitur:**
- Menampilkan maksimal 5 lap terakhir
- Highlight lap terbaru
- Indikator fastest split
- Badge "+X more laps" jika lebih dari 5

---

#### `animated_button.dart`

Tombol dengan micro-animation dan feedback.

**Varian:**
- `AnimatedButton.primary()` — Tombol aksi utama (Start/Stop)
- `AnimatedButton.secondary()` — Tombol sekunder (Lap/Reset)
- `AnimatedButton.ghost()` — Tombol text-only

**Animasi:**
- Scale 0.95 saat ditekan
- Spring back saat dilepas
- Glow shadow saat pressed

---

#### `attempt_card.dart`

Kartu untuk menampilkan satu percobaan di Records.

**Fitur:**
- Border cyan dengan glow jika record beaten
- Badge "NEW RECORD" atau "ATTEMPT"
- Expandable lap list
- Timestamp relatif (Today, Yesterday, atau tanggal)

---

### Theme

#### `app_colors.dart`

Palet warna monokrom dark theme dengan undertone biru.

**Kategori:**

| Nama | Hex | Kegunaan |
|------|-----|----------|
| `baseBackground` | `#0B0D10` | Background utama |
| `elevatedSurface` | `#12151A` | Card, dialog |
| `interactiveSurface` | `#1A1E26` | Button, input |
| `border` | `#252A35` | Border, divider |
| `textPrimary` | `#E8EAED` | Teks utama |
| `textSecondary` | `#9BA1AC` | Label, subtitle |
| `textTertiary` | `#5C6370` | Disabled, timestamp |
| `ahead` | `#2DD4BF` | Lebih cepat (cyan-teal) |
| `behind` | `#F97316` | Lebih lambat (orange) |
| `recordBeaten` | `#22D3EE` | Rekor baru (cyan terang) |
| `personalBest` | `#FBBF24` | Best time (gold) |

---

#### `app_animations.dart`

Konstanta animasi untuk konsistensi UX.

**Durasi:**
- `micro`: 100ms — Button press
- `fast`: 150ms — Quick state changes
- `standard`: 250ms — Transisi umum
- `emphasis`: 350ms — Celebrasi
- `slow`: 500ms — Efek ambient
- `extended`: 800ms — Celebrasi kompleks

**Curves:**
- `defaultCurve`: `easeInOut`
- `quickOut`: `easeOut`
- `bounceIn`: `elasticOut`
- `spring`: `easeOutBack`

---

## Cara Menjalankan Proyek

### Prasyarat

1. **Flutter SDK** versi 3.10.4 atau lebih baru
2. **Dart SDK** versi 3.10.4 atau lebih baru
3. **Android Studio** / **VS Code** dengan ekstensi Flutter
4. **Emulator** atau perangkat fisik

### Langkah-langkah

1. **Clone repository**
   ```bash
   git clone <repo-url>
   cd ghost_runner_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```
   Atau pilih device target:
   ```bash
   flutter run -d <device_id>
   ```

4. **Build APK (opsional)**
   ```bash
   flutter build apk --release
   ```

### Perintah Berguna

| Perintah | Deskripsi |
|----------|-----------|
| `flutter pub get` | Install dependencies |
| `flutter run` | Jalankan dalam mode debug |
| `flutter run --release` | Jalankan dalam mode release |
| `flutter build apk` | Build APK Android |
| `flutter build ios` | Build iOS app |
| `flutter clean` | Bersihkan build cache |
| `flutter doctor` | Cek status environment |

---

## Lisensi

Proyek ini dibuat untuk keperluan pembelajaran Mobile Programming.
