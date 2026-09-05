# MyTodo — Görev Yönetim Uygulaması

MyTodo, kullanıcıların görev ve listelerini yönetebileceği, Microsoft hesabı ile giriş yapabilen ve verileri Firestore'da saklayan bir Flutter tabanlı yapılacaklar (To‑Do) uygulamasıdır. Uygulama Material 3 tasarım diline uygun, karanlık/aydınlık/sistem teması desteğiyle birlikte Android, iOS ve Web platformlarında çalışır.

---

## 🎯 Özellikler

- **Microsoft hesabı ile kimlik doğrulama** — Firebase Authentication üzerinden popup ve redirect destekli OAuth akışı
- **Firestore ile gerçek zamanlı senkronizasyon** — Görevler ve listeler anlık stream dinleyicileri ile güncellenir
- **Firebase App Check** — Uygulama güvenlik katmanı (debug modda Android & Apple provider)
- **Çoklu liste yönetimi** — Özel ikon ve renk seçilebilen, özelleştirilebilir listeler
- **Görev kategorileri** — Günüm, Önemli, Planlanan, Görevler + kullanıcı tanımlı özel listeler
- **Görev detay düzenleme** — Başlık, açıklama, önem derecesi, tamamlanma durumu ve bitiş tarihi
- **Sıralama & arama** — Önem, son tarih, oluşturulma tarihi ve alfabetik sıralama; tüm kategorilerde arama
- **Tema yönetimi** — Karanlık / Aydınlık / Sistem Teması, Firebase'de kullanıcıya özel saklanır
- **Sayfa bazlı arka plan özelleştirme** — Her sayfa için özelleştirilebilir arka plan görseli (asset veya yerel dosya)
- **Görev paylaşma** — Görev listesini metin formatında sistem paylaşım sheet'i üzerinden paylaşma
- **PDF yazdırma** — Görev listesini PDF olarak oluşturup yazdırma
- **Türkçe yerelleştirme** — Uygulama varsayılan dili Türkçe, İngilizce destekli
- **Otomatik temizlik** — Süresi geçmiş planlanan ve günlük görevler otomatik silinir

---

## 🏗️ Mimari Genel Bakış

Uygulama **katmanlı mimari** (Layered Architecture) prensibine dayanır ve durum yönetimi için **Riverpod** kullanır:

```
┌──────────────────────────────────────────┐
│                  UI Layer                │
│   pages/ · widgets/ · mixins/            │
├──────────────────────────────────────────┤
│             State Management             │
│              providers/                  │
│  (Riverpod StreamProvider / Notifier)    │
├──────────────────────────────────────────┤
│             Business Logic               │
│     services/ · helpers/ · config/       │
├──────────────────────────────────────────┤
│              Data Layer                  │
│  models/ · Firebase (Auth/Firestore/     │
│            Storage/App Check)            │
└──────────────────────────────────────────┘
```

---

## 🗂️ Proje Yapısı

```
lib/
├── config/
│   ├── firebase_config.dart          # Firestore koleksiyon yapısı, kullanıcı doküman yönetimi, persistence
│   └── popup_menu_config.dart        # Sayfa bazlı popup menü konfigürasyonları
├── helpers/
│   └── task_sort_helper.dart         # Görev sıralama algoritmaları (önem, tarih, alfabe)
├── mixins/
│   ├── background_mixin.dart         # Sayfa bazlı arka plan yönetimi (Firestore'a kaydet/yükle)
│   └── share_print_mixin.dart        # Görev listesi paylaşma ve PDF yazdırma
├── models/
│   ├── task_model.dart               # Görev veri modeli (Firestore/JSON serialization, copyWith)
│   └── todo_list_model.dart          # Liste modeli (ikon/renk, 35+ ikon seçeneği, geriye uyumluluk)
├── pages/
│   ├── ayarlar.dart                  # Ayarlar sayfası (tema, hesap yönetimi)
│   ├── custom_list_page.dart         # Kullanıcı tanımlı özel liste sayfası
│   ├── gorevler_page.dart            # Görevler kategorisi sayfası
│   ├── gunum_page.dart               # Günüm (bugünün görevleri) sayfası
│   ├── hesap_ekle.dart               # Microsoft hesabı ekleme / giriş sayfası
│   ├── hesap_yonet.dart              # Hesap yönetim sayfası
│   ├── home_page.dart                # Ana sayfa (kategori listesi, görev sayaçları)
│   ├── onemli_page.dart              # Önemli (yıldızlı) görevler sayfası
│   ├── planlanan_page.dart           # Planlanan görevler (son tarihi olan) sayfası
│   └── task_detail_page.dart         # Görev detay ve düzenleme sayfası
├── providers/
│   ├── auth_provider.dart            # Firebase Auth stream (authStateProvider, currentUserProvider)
│   ├── task_provider.dart            # Görev stream provider'ları (kategoriye göre, önemli, bugün, planlanan)
│   ├── theme_provider.dart           # Tema modu yönetimi (ThemeModeNotifier — Firebase backed)
│   └── todo_list_provider.dart       # Özel liste stream provider'ı
├── services/
│   ├── auth_service.dart             # Microsoft OAuth (web popup/redirect + mobil), kullanıcı profili oluşturma
│   ├── task_service.dart             # CRUD + sıralama + istatistik + real-time listener'lar
│   ├── theme_service.dart            # Tema durumu Firebase'de saklama ve yükleme
│   └── todo_list_service.dart        # Özel liste CRUD + real-time listener
├── theme/
│   ├── app_colors.dart               # Uygulama renk paleti (açık/koyu tema, kategori, semantik renkler)
│   └── app_theme.dart                # Material 3 tema tanımlamaları (light & dark, tüm widget tema'ları)
├── widgets/
│   ├── background_theme_dialog.dart  # Arka plan görseli seçim dialog'u
│   ├── common_task_widgets.dart      # Ortak görev UI bileşenleri (görev kartı, tamamlama vb.)
│   ├── custom_popup_menu.dart        # Özelleştirilmiş popup menü widget'ı
│   ├── custom_search_delegate.dart   # Tüm kategorilerde arama (SearchDelegate)
│   ├── my_drawer.dart                # Yan menü (drawer) — hesap bilgileri, ayarlar, navigasyon
│   ├── new_list_creator.dart         # Yeni liste oluşturma dialog'u (ikon/renk/arka plan seçimi)
│   └── sort_dialog_widget.dart       # Sıralama seçenekleri dialog'u
├── firebase_options.dart             # FlutterFire CLI ile otomatik oluşturulmuş platform yapılandırmaları
└── main.dart                         # Uygulama giriş noktası — Firebase init, App Check, ProviderScope, AuthWrapper
```

---

## 🔥 Firestore Veri Yapısı

```
users/
└── {uid}/
    ├── email, displayName, photoURL, createdAt, updatedAt
    ├── backgroundImage_gorevler, backgroundImage_gunum, ...  (sayfa arka planları)
    │
    ├── tasks/                         (alt koleksiyon)
    │   └── {taskId}/
    │       ├── title, description, isCompleted, isImportant
    │       ├── createdAt, dueDate, category, originalTaskId, userId
    │
    ├── todo_lists/                    (alt koleksiyon)
    │   └── {listId}/
    │       ├── title, iconKey, colorValue, isDefault
    │       ├── backgroundImage, userId
    │
    ├── user_data/                     (alt koleksiyon)
    │   ├── profile/
    │   │   └── displayName, email, photoURL, createdAt, updatedAt
    │   └── settings/
    │       └── theme, language, notifications, soundEnabled
    │
    └── settings/                      (tema tercihi)
        └── theme/
            └── themeMode, isDark, lastUpdated
```

---

## ⚙️ State Management — Riverpod

| Provider | Tür | Açıklama |
|----------|-----|----------|
| `authStateProvider` | `StreamProvider<User?>` | Firebase Auth akışını dinler |
| `currentUserProvider` | `Provider<User?>` | Mevcut kullanıcıyı senkron döner |
| `isSignedInProvider` | `Provider<bool>` | Oturum açık mı kontrolü |
| `tasksByCategoryProvider` | `StreamProvider.family` | Kategoriye göre gerçek zamanlı görev listesi |
| `plannedTasksProvider` | `StreamProvider` | Son tarihi olan tüm görevler |
| `importantTasksProvider` | `StreamProvider` | Yıldızlı görevler |
| `todayTasksProvider` | `StreamProvider` | Bugünkü görevler |
| `allTasksProvider` | `StreamProvider` | Tüm görevler |
| `themeModeProvider` | `NotifierProvider` | Tema modu (dark/light/system) yönetimi |
| `todoListsProvider` | `StreamProvider` | Kullanıcının özel listeleri |
| `customListsProvider` | `Provider` | UI için hazır `CustomList` listesi |

---

## 🧰 Kurulum & Çalıştırma

### Ön Gereksinimler

- Flutter SDK `^3.8.1`
- Dart SDK `^3.8.1`
- Firebase CLI & FlutterFire CLI
- Bir Firebase projesi (Firestore, Authentication ve Storage etkin)

### Adımlar

1. **Repo'yu klonla:**
   ```bash
   git clone https://github.com/Erentnc/mytodo.git
   cd mytodo
   ```

2. **Paketleri indir:**
   ```bash
   flutter pub get
   ```

3. **Firebase yapılandırması:**
   - Firebase konsolunda yeni bir proje oluştur veya mevcut projeyi kullan
   - **Authentication** bölümünde Microsoft sign-in provider'ı etkinleştir
   - **Firestore Database** oluştur ve güvenlik kurallarını yapılandır
   - FlutterFire CLI ile yapılandır:
     ```bash
     flutterfire configure
     ```
   - Ya da manuel olarak:
     - Android: `google-services.json` → `android/app/`
     - iOS: `GoogleService-Info.plist` → `ios/Runner/`

4. **Uygulamayı çalıştır:**
   ```bash
   # Varsayılan cihaz
   flutter run

   # Web
   flutter run -d chrome

   # Release APK
   flutter build apk --release
   ```

---

## 💻 Teknolojiler & Paketler

### Temel
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `flutter` | SDK | UI framework |
| `flutter_riverpod` | ^3.3.2 | Reaktif state management |
| `riverpod_annotation` | ^4.0.3 | Riverpod code generation desteği |

### Firebase
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `firebase_core` | ^3.14.0 | Firebase başlatma |
| `firebase_auth` | ^5.6.0 | Microsoft OAuth kimlik doğrulama |
| `cloud_firestore` | ^5.6.9 | Gerçek zamanlı veritabanı |
| `firebase_storage` | ^12.4.7 | Dosya depolama |
| `firebase_app_check` | ^0.3.2+7 | Uygulama güvenlik doğrulaması |

### UI & Yardımcılar
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `cupertino_icons` | ^1.0.8 | iOS tarzı ikonlar |
| `font_awesome_flutter` | ^10.8.0 | FontAwesome ikon seti |
| `intl` | ^0.20.2 | Tarih/sayı formatları, yerelleştirme |
| `flutter_localizations` | SDK | Materyal yerelleştirme |
| `image_picker` | ^1.1.2 | Galeriden görsel seçme |
| `url_launcher` | ^6.3.1 | Harici URL açma |

### Paylaşım & Yazdırma
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `share_plus` | ^11.0.0 | Sistem paylaşım sheet'i |
| `printing` | ^5.14.2 | PDF yazdırma dialog'u |
| `pdf` | ^3.11.3 | PDF belge oluşturma |

### Diğer
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `uuid` | ^4.5.1 | Benzersiz ID üretimi |
| `path` | ^1.9.1 | Dosya yolu işlemleri |
| `http` | ^1.4.0 | HTTP istekleri |
| `json_annotation` | ^4.9.0 | JSON serialization notasyonları |
| `web` | ^1.1.1 | Web platform desteği |

### Dev Dependencies
| Paket | Sürüm | Kullanım |
|-------|-------|----------|
| `flutter_lints` | ^6.0.0 | Lint kuralları |
| `json_serializable` | ^6.9.5 | JSON code generation |
| `build_runner` | ^2.5.2 | Code generation çalıştırıcı |
| `flutter_launcher_icons` | ^0.14.4 | Uygulama ikonu oluşturma |

---

## 📱 Uygulama Akışı

```
Uygulama Başlatma
    │
    ├─ Firebase.initializeApp()
    ├─ Firestore persistence yapılandır
    ├─ Firebase App Check aktif et
    ├─ Auth redirect sonucunu kontrol et
    │
    └─ AuthWrapper
         │
         ├── Kullanıcı giriş yapmamış → HomePage (giriş yap butonu, drawer'da hesap ekleme)
         │
         └── Kullanıcı giriş yapmış → HomePage
              │
              ├── Günüm → Bugünkü görevler (son tarihi bugün olan)
              ├── Önemli → Yıldızlı görevler
              ├── Planlanan → Son tarihi belirlenmiş tüm görevler
              ├── Görevler → Genel görev kategorisi
              ├── [Özel Listeler] → Kullanıcı tanımlı listeler
              │
              ├── Görev Detay → Başlık/açıklama düzenleme, tarih, tamamlama, önem, silme
              │
              ├── Drawer → Hesap bilgileri, ayarlar, tema, hesap yönetimi
              └── Alt Bar → Yeni liste oluştur (ikon/renk/arka plan seçimi)
```

---

## 🔐 Kimlik Doğrulama

- **Provider:** Microsoft OAuth 2.0 (Firebase Authentication)
- **Web:** Popup ile giriş, başarısız olursa redirect'e geçiş
- **Mobil:** `signInWithProvider` ile native OAuth akışı
- **Scope'lar:** `openid`, `profile`, `email`, `User.Read`
- **İlk giriş:** Kullanıcı profili, varsayılan ayarlar ve doküman yapısı otomatik oluşturulur
- **Hata yönetimi:** 12+ farklı Firebase Auth hata kodu için Türkçe kullanıcı dostu mesajlar

---

## 🎨 Tema Sistemi

- **Material 3** tabanlı, `ColorScheme` destekli
- **Açık Tema:** Teal 600 primary, Slate tonları arka plan
- **Koyu Tema:** OLED-dostu siyahımsı antrasit, canlı Teal vurgular
- **Sistem Teması:** Cihaz varsayılan temasını takip eder
- Tema tercihi **Firebase Firestore**'da kullanıcıya özel saklanır
- `AppColors` sınıfı ile merkezi renk yönetimi (kategori renkleri, semantik renkler)
- Tüm ana widget'lar (AppBar, Card, Button, Input, Dialog, PopupMenu, BottomSheet, Switch, FAB) tema'ya uygun

---

## 🤝 Katkıda Bulunma

1. Repo'yu fork'la
2. Yeni bir branch oluştur (`feature/…`)
3. Değişikliklerini küçük ve anlamlı commit'lerle yap
4. Pull Request gönder
5. Lütfen kod stiline dikkat et, var olan mimari yapı ile uyumlu ol
6. Yeni özellikler için uygun provider ve service katmanlarını oluştur

---

## 🛠️ Gelecek Geliştirme Fikirleri

- [ ] Görev hatırlatıcı bildirimleri (push notification)
- [ ] Alt görev yapısı (checklist / subtask)
- [ ] Görev etiketleri (tag) desteği
- [ ] Görevlere dosya/resim/ses ekleme (Firebase Storage entegrasyonu)
- [ ] Offline veri senkronizasyonu (SQLite / Hive + Firestore offline sync)
- [ ] Sürükle-bırak ile görev sıralama
- [ ] Görev tekrarlama (recurring tasks)
- [ ] Kullanıcılar arası liste paylaşımı / ortak çalışma

---

## 📝 Notlar

- `firebase_options.dart`, `google-services.json` ve `GoogleService-Info.plist` dosyaları hassas bilgiler içerir — public repo'ya push etmeden önce `.gitignore`'a ekleyin.
- Microsoft OAuth provider'ı Firebase konsolundan etkinleştirilmelidir (Authentication → Sign-in method → Microsoft).
- Firestore güvenlik kurallarında her kullanıcının yalnızca kendi verilerine erişebildiğinden emin olun.
- Firebase App Check, üretim ortamında `AndroidProvider.playIntegrity` ve `AppleProvider.appAttest` olarak güncellenmelidir.
- `flutter_launcher_icons` ile uygulama ikonu `assets/images/simge.png` dosyasından üretilir.

---

**Geliştirici:** Eren Tunç
**Repo:** [Erentnc/mytodo](https://github.com/Erentnc/mytodo)
