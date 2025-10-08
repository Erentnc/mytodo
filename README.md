# MyTodo — Görev Yönetim Uygulaması

MyTodo, kullanıcıların görev ve listelerini yönetebileceği, Microsoft hesabı ile giriş yapabilen ve verileri Firestore’da saklayan bir Flutter tabanlı yapılacaklar (To‑Do) uygulamasıdır.

---

## 🎯 Özellikler

- **Microsoft hesabı ile kimlik doğrulama** (Firebase Authentication)  
- Görev ve listelerin **Firestore’da saklanması**, senkronizasyon  
- Birden fazla liste yönetimi (özel listeler)  
- Görev detayları, açıklama, tarih, öncelik gibi özellikler  
- Görev sıralama (sort) ve arama  
- Uygulama teması değiştirme (karanlık/açık, özel tema seçenekleri)  
- Ayarlar sayfası, tema yönetimi  
- Özelleştirilebilir arayüz bileşenleri (drawer, popup menü, arama)  

---

## 🗂️ Proje Yapısı

```
lib/
├── config/
│   ├── firebase_config.dart
│   └── popup_menu_config.dart
├── helpers/
│   └── task_sort_helper.dart
├── models/
│   ├── task_model.dart
│   └── todo_list_model.dart
├── pages/
│   ├── ayarlar.dart
│   ├── custom_list_page.dart
│   ├── gorevler_page.dart
│   ├── gunum_page.dart
│   ├── hesap_ekle.dart
│   ├── hesap_yonet.dart
│   ├── home_page.dart
│   ├── onemli_page.dart
│   ├── planlanan_page.dart
│   └── task_detail_page.dart
├── services/
│   ├── auth_service.dart
│   ├── task_service.dart
│   ├── theme_service.dart
│   └── todo_list_service.dart
├── widgets/
│   ├── background_theme_dialog.dart
│   ├── common_task_widgets.dart
│   ├── custom_popup_menu.dart
│   ├── custom_search_delegate.dart
│   ├── my_drawer.dart
│   ├── new_list_creator.dart
│   └── sort_dialog_widget.dart
├── firebase_options.dart
└── main.dart
```

**Klasör / Dosya Açıklamaları**

| Dosya / Klasör | Açıklama |
|----------------|----------|
| `config/firebase_config.dart` | Firebase yapılandırma parametreleri (API anahtarları, proje kimlikleri) |
| `config/popup_menu_config.dart` | Uygulama içi popup menüler için yapılandırmalar |
| `helpers/task_sort_helper.dart` | Görev sıralama ve filtreleme algoritmaları |
| `models/task_model.dart` | Tek görev verisi yapısı (başlık, açıklama, tarih, öncelik vs.) |
| `models/todo_list_model.dart` | Görev listesi (liste adı, görevler vs.) |
| `pages/*.dart` | Uygulamadaki sayfalar: ana ekran, ayarlar, detay, özel liste sayfaları vs. |
| `services/*.dart` | Firebase, veri erişim, tema yönetimi, kimlik doğrulama servisleri |
| `widgets/*.dart` | Tekrar kullanılabilir UI bileşenleri: drawer, menüler, arama vs. |
| `firebase_options.dart` | Firebase proje seçenekleri (Google-services ve iOS/Android yapılandırmaları) |
| `main.dart` | Uygulamanın başlangıç noktası — `runApp()`, tema, yönlendirmeler vs. |

---

## 🧰 Kurulum & Çalıştırma

Aşağıdaki adımlar projeyi senin yerel makinede çalıştırmak için geçerlidir:

1. Repo’yu klonla:  
   ```bash
   git clone https://github.com/Erentnc/mytodo.git
   cd mytodo
   ```

2. Paketleri indir:  
   ```bash
   flutter pub get
   ```

3. Firebase yapılandırmasını yap:

   - Firebase konsolunda yeni bir proje oluştur (veya varsa mevcut kullan).  
   - Android için `google-services.json`, iOS için `GoogleService-Info.plist` dosyalarını ilgili platform klasörlerine ekle.  
   - `firebase_config.dart` içindeki yapılandırma değerlerini güncelle.  
   - Uygulamanın `main()` fonksiyonunda `WidgetsFlutterBinding.ensureInitialized(); await Firebase.initializeApp();` çağrıldığından emin ol.

4. Uygulamayı çalıştır:  
   ```bash
   flutter run
   ```
   Web için:
   ```bash
   flutter run -d chrome
   ```
   Release APK alma:
   ```bash
   flutter build apk --release
   ```

---

## 📱 Uygulama Akışı / Kullanım

1. Uygulama açıldığında kullanıcı Microsoft hesabıyla giriş sayfasına yönlendirilir.  
2. Giriş yaptıktan sonra ana sayfaya (Home Page) yönlendirilirsin; var olan listeler ve görevler burada görünür.  
3. Yeni liste oluşturabilir veya var olan listeye geçebilirsin.  
4. Bir liste seçtiğinde, içerideki görevleri görebilir, yeni görev ekleyebilir, detayları görebilir, düzenleyebilir ya da silebilirsin.  
5. Görevler üzerinde sıralama / filtreleme işlemi yapılabilir (tarihe göre, önem derecesine göre vs.).  
6. Ayarlar sayfasından tema (karanlık/aydınlık), hesap yönetimi gibi işlemler yapılabilir.

---

## 🔐 Kimlik Doğrulama & Veri Depolama

- Kullanıcı kimlik doğrulaması için **Microsoft hesabı (Firebase Authentication)** kullanılır.  
- Görevler ve listeler **Firestore** veri tabanında saklanır ve kullanıcıya özel koleksiyonlarla senkronize edilir.  
- `auth_service.dart`, `task_service.dart` ve `todo_list_service.dart` dosyaları bu işlemlerin mantığını içerir.

---

## 💻 Teknolojiler & Paketler

- Flutter / Dart  
- Firebase: Authentication, Firestore  
- (Muhtemel) paketler: `cloud_firestore`, `firebase_auth`, `provider` veya benzeri state management kütüphanesi  
- Tema yönetimi (theme service)  
- UI bileşenleri (Drawer, PopupMenu, SearchDelegate)

---


## 🤝 Katkıda Bulunma

1. Repo’yu fork’la  
2. Yeni bir branch oluştur (`feature/…`)  
3. Değişikliklerini küçük ve anlamlı commit’lerle yap  
4. Pull Request gönder  
5. Lütfen kod stiline dikkat et, var olan yapı ile uyumlu ol  
6. README’de giriş / yapı / modüller hakkında bilgi ver

---


## 🛠️ Gelecek Geliştirme Fikirleri

- Görev hatırlatıcı bildirimleri  
- Son teslim tarihi ekleme / hatırlatıcı  
- Dosya ekleme / görevle birlikte resim veya ses ekleme  
- Görevlerin alt görev yapısı (checklist)  
- Görev etiketleri (tag) desteği  
- Offline veri senkronizasyonu (örneğin SQLite / Hive + Firestore offline sync)

---

## 📝 Notlar

- Firebase yapılandırması hassastır — `google-services.json` veya `GoogleService-Info.plist` dosyalarını paylaşma / public repo’da bırakma.  
- Giriş ve yetkilendirme süreçlerini düzgün yönetmek için `auth_service.dart`’de hata kontrol mekanizmaları eklemelisin.  
- Firestore veri yapısını kontrol et: nasıl koleksiyon ve doküman organizasyonu yaptığın önemli (örneğin `users/{uid}/lists/{listId}/tasks/{taskId}` gibi).

---

**Geliştirici:** Eren Tunç  
**Repo:** [Erentnc/mytodo](https://github.com/Erentnc/mytodo)
