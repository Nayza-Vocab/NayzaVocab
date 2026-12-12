# NayzaVocab: UI, UX va kod tahlili, tuzatish rejasi

Sana: 2026-12-11. Versiya: 1.1.0+8 (`6697072`).

## 0. Hisobot haqida

**Nima qilindi:** barcha sahifalar, widgetlar va dialoglar kodi o'qildi. Rang kontrasti WCAG formulasi bilan hisoblandi. Test variantlari va paste algoritmi alohida skriptda qayta yozilib, natijasi tekshirildi.

**Nima qilinmadi:** Flutter SDK yo'qligi uchun ilova ishga tushirilmadi, ekranlar ko'z bilan ko'rilmadi. Joy sig'masligi haqidagi bandlar o'lchamlar bo'yicha hisob, ular **[tekshirish kerak]** deb belgilangan. Kodga hech qanday o'zgarish kiritilmagan.

**Muhimlik darajasi:**

| Belgi | Ma'nosi |
| :-- | :-- |
| **P0** | Ma'lumot yo'qoladi, funksiya ishlamaydi yoki test natijasi noto'g'ri chiqadi |
| **P1** | Foydalanuvchi adashadi yoki ishi sezilarli qiyinlashadi |
| **P2** | Sayqal, izchillik, kod tozaligi |

"Store" sahifasi deganda ilovadagi **Nayza Cloud kutubxonasi** nazarda tutildi, chunki alohida do'kon sahifasi yo'q.

## 1. Qisqa xulosa

Dizayn asosi yaxshi: to'q ko'k fon va oltin urg'u taniqli ko'rinadi, matn kontrasti asosan yuqori, kod kichik fayllarga bo'lingan. Asosiy muammolar bezakda emas, mantiq va yo'l ko'rsatishda.

Birinchi navbatda tuzatiladigan 10 ta narsa:

1. **Variantli testda noto'g'ri javoblar deyarli doim bir xil** (T-1). To'g'ri javobni bilmasdan topish mumkin.
2. **Zaxiradan tiklash papka va progressni buzadi** (S-1).
3. **Flashcard'da "Qayta urinish" xato beradi, yo'nalish tanlovi ishlamaydi** (F-1, F-2).
4. **Oxirida bo'sh joy bor so'zga to'g'ri javob ham xato sanaladi** (T-2).
5. **Bir xil nomli darslar kutubxonadan yuklanmaydi** (K-1).
6. **Excel yoki Quizlet'dan paste qilingan so'zlar jimgina tashlab yuboriladi** (Y-1).
7. **Dashboard statistikasida raqamlar izohsiz** (D-1).
8. **To'plam sahifasida testni boshlash tugmasi yo'q** (P-1).
9. **Intro'da til tanlash yo'q**, ilova hammaga o'zbekcha ochiladi (I-1).
10. **Navbar'dagi markaziy tugma nima qilishi yozilmagan**, u kutubxonani ochadi (N-1).

## 2. Umumiy dizayn tizimi

### 2.1 Ranglar uyg'unligi

Kontrast natijalari (oddiy matn uchun kamida 4.5, yirik matn va ikonka uchun 3.0 kerak):

| Juftlik | Nisbat | Baho |
| :-- | :-- | :-- |
| Oq matn / asosiy fon | 17.60 | A'lo |
| Oltin / asosiy fon | 12.55 | A'lo |
| Kulrang matn (`textDim`) / karta | 6.17 | Yaxshi |
| Qizil (`error`) / karta | 4.96 | Yetarli |
| Qizil / `cardDark` | 4.30 | Kichik matnga yetmaydi |
| **Oq matn / qizil tugma** | **3.19** | Kichik matnga yetmaydi |
| **Oq matn / "Qiyin so'zlar" banneri** | **2.95 dan 1.58 gacha** | Yomon |
| **O'rnatilgan dars izohi (50% kulrang)** | **2.80** | Yomon |
| Karta foni / asosiy fon | 1.11 | Farq faqat chegara chizig'ida |

- **R-1 (P1) Oltin rang haddan tashqari ko'p.** Sarlavha, ikonka, asosiy tugma, progress, tanlangan holat va FAB bir xil rangda. Dashboard'ning o'zida to'rtta to'ldirilgan oltin tugma bor, natijada asosiy harakat ajralmaydi. **Tuzatish:** har ekranda bitta to'ldirilgan oltin tugma qoldirish, ikkinchi darajali tugmalarni chegarali (outlined) qilish, sarlavhalarni oq rangga o'tkazish.
- **R-2 (P1) Banner matni o'qilmaydi** ([difficult_words_banner.dart](lib/features/vocabulary/presentation/widgets/difficult_words_banner.dart#L24)). Pushti-sariq gradient palitradan ham tashqarida. **Tuzatish:** `surfaceNavy` fon, `error` rangli chegara va ikonka, oq matn. Gradient qolsa, matnni `darkNavy` qilish (nisbat 5.96 dan 11.15 gacha).
- **R-3 (P2) Qizil tugmadagi oq matn.** `darkNavy` matn (5.52) yoki to'qroq qizil fon ishlatish.
- **R-4 (P2) Palitradan tashqari ranglar.** `Colors.cyanAccent`, `Colors.orangeAccent`, `0xFFE5A93C`, `0xFF0D1B2E` va boshqalar widgetlarga yozib qo'yilgan. **Tuzatish:** hammasini `AppTheme`ga ko'chirish, `info` va `warning`dan foydalanish.

Tavsiya etilgan rang vazifalari:

| Rang | Faqat shu vazifada |
| :-- | :-- |
| `electricGold` | Asosiy tugma, tanlangan holat, progress |
| `success` | To'g'ri javob, o'zlashtirilgan so'z |
| `error` | Xato javob, o'chirish |
| `warning` | Qiyin so'zlar |
| `info` | Neytral ma'lumot |
| `textMain` | Sarlavha va asosiy matn |

### 2.2 Shrift, radius, masofa

- **R-5 (P2) O'lchamlar tarqoq.** Kodda 15 xil `fontSize` va 13 xil radius bor. **Tuzatish:** matn uchun 12/14/16/20/24/32, radius uchun 8/12/16/24 shkalasini `AppTheme`da belgilab, hamma joyda shundan olish.
- **R-6 (P1) Juda mayda matnlar.** 10 va 11 o'lcham 21 joyda ishlatilgan (navbar, filtr, belgilar). **Tuzatish:** minimal o'lcham 12.
- **R-7 (P1) Shrift internetdan yuklanadi.** `google_fonts` ishlatilgan, lekin Inter fayllari assets'da yo'q. Birinchi ochilish internetsiz bo'lsa, boshqa shrift ko'rinadi. "Offline-first" va'dasiga mos emas. **Tuzatish:** Inter'ni assets'ga qo'shish.

### 2.3 Tugmalar, bosish va animatsiya

| Element | Hozir | Muammo |
| :-- | :-- | :-- |
| `NayzaButton` | 0.95 gacha kichrayadi, 150 ms | Nofaol va yuklanish holati yo'q |
| Papka, to'plam, so'z kartasi | `InkWell` bor | To'lqin effekti ko'rinmaydi |
| Navbar bandlari | Effekt ataylab o'chirilgan | Bosilgani sezilmaydi |
| Test varianti | 200 ms rang o'zgarishi | Yaxshi |
| Flashcard | 3D aylanish, 400 ms | Yaxshi, lekin bosish mumkinligi yozilmagan |
| Matching | Kattalashish va yo'qolish, 300 ms | Yaxshi |
| Sahifa o'tishi | Fade va scale, 400 ms | Biroz sekin, 250 ms yetarli |
| Kutubxona skeleti | Harakatsiz | Foni bilan kontrasti 1.06, deyarli ko'rinmaydi |

- **B-1 (P1) `NayzaButton` nofaol bo'la olmaydi** ([nayza_button.dart](lib/core/widgets/nayza_button.dart#L6)). `onPressed` majburiy. Shuning uchun "EKSPORT QILISH (0)" ham faol ko'rinadi, saqlash tugmasini ikki marta bosish mumkin. **Tuzatish:** `VoidCallback?`, `isLoading` va `variant` (primary, outlined, danger) qo'shish.
- **B-2 (P1) Ekran o'quvchi tugmani tanimaydi.** `NayzaButton`, navbar markazi va matching plitkasi oddiy `GestureDetector`. Butun kodda `Semantics` bir marta ham yo'q. **Tuzatish:** Material tugma yoki `Semantics(button: true, label: ...)`.
- **B-3 (P2) Bosish effekti berkilgan.** `InkWell` ichidagi `Container`ning to'liq rangi to'lqinni yopadi (masalan [folder_card.dart](lib/features/vocabulary/presentation/widgets/folder_card.dart#L33)). **Tuzatish:** rangni `Material`ga berish yoki `Ink` ishlatish. To'g'ri namuna loyihada bor: `_RecentSetChip`.
- **B-4 (P1) Kichik bosish maydonlari.** Profil tahrirlash belgisi taxminan 30 dp, qalam 32 dp, "Barchasi" yozuvi matn balandligida. `AGENTS.md` talabi 44 dp. **Tuzatish:** hammasini kamida 48 dp qilish.
- **B-5 (P2) Tooltip kam.** 24 ta `IconButton`ning ko'pchiligida izoh yo'q. Hammasiga `tooltip` berish.

## 3. Navbar va header

**Hozirgi joylashuv:** Asosiy | markazda oltin nayza tugmasi | Profil. Sozlamalar profil ichida.

- **N-1 (P1) Markaziy tugma tushunarsiz** ([nayza_bottom_bar.dart](lib/core/widgets/nayza_bottom_bar.dart#L76)). Yozuvi ham, tooltipi ham yo'q, logotip belgisi kutubxonani bildirmaydi. Odatda markaziy tugma "yaratish" yoki "boshlash" deb o'ylanadi.
- **N-2 (P1) Tugmaning yuqori 14 pikseli bosilmaydi.** U `Stack`dan `top: -14` bilan chiqib turadi, Flutter esa ota widget chegarasidan tashqaridagi bosishni qabul qilmaydi. [qurilmada tekshirish kerak]
- **N-3 (P1) Kutubxona tab emas,** alohida sahifa bo'lib ochiladi va navbar yo'qoladi.
- **N-4 (P2) Gradient bekor.** Ikkala rangi ham bir xil (`#FFD700`).

**Tavsiya:** to'rtta yozuvli tab. Yaratish uchun FAB qoladi.

```
[ Asosiy ]   [ Mashq ]   [ Kutubxona ]   [ Profil ]
```

"Mashq" tabi to'plam tanlash, qiyin so'zlar va matching'ni bir joyga yig'adi. Dashboard yengillashadi.

**Header:**

- **H-1 (P2) Orqaga tugmasi uch xil:** standart strelka, `chevronLeft` (kutubxona), `arrowLeft` (natija). Bittasini tanlash.
- **H-2 (P2) Sarlavhalar majburan KATTA HARFDA.** Uzun papka va kitob nomi tez kesiladi. Foydalanuvchi yozgan nomni o'zgartirmasdan ko'rsatish.
- **H-3 (P2) Dashboard header'ida ovoz tugmasi.** Bu kam ishlatiladi, uni sozlamalarga o'tkazib, o'rniga qidiruv qo'yish foydaliroq.

## 4. Sahifalar bo'yicha tahlil

### 4.1 Ochilish va intro (onboarding)

**Joylashuv:** katta ikonka, sarlavha, izoh, pastda nuqtalar, "O'tkazib yuborish" va keyingi tugma. 4 slayd.
**Yaxshi:** tartib tanish, o'tkazib yuborish bor, oxirida bitta aniq tugma.

- **I-1 (P1) Til tanlash yo'q.** Standart til `uz` ([settings_provider.dart](lib/features/settings/presentation/provider/settings_provider.dart#L36)). Koreys yoki nemis foydalanuvchi tilni almashtirish uchun avval o'zbekcha menyudan Profil, keyin Sozlamalarni topishi kerak. **Tuzatish:** telefon tilini aniqlash va birinchi slaydda til tanlash.
- **I-2 (P1) Bildirishnoma ruxsati birinchi kadrda so'raladi** ([onboarding_page.dart](lib/features/vocabulary/presentation/pages/onboarding_page.dart#L26)). Sababi aytilmagani uchun ko'pchilik rad etadi. **Tuzatish:** ruxsatni faqat eslatma yoqilganda so'rash.
- **I-3 (P1) Kichik ekranda matn va tugmalar ustma-ust tushishi mumkin.** Pastki blok `Positioned`, matn esa markazda. 640 dp balandlikda hisob bo'yicha ular kesishadi. [tekshirish kerak] **Tuzatish:** `SafeArea` ichida `Column`, yuqorida `Expanded(PageView)`, pastda boshqaruv.
- **I-4 (P2) Introdan keyin bo'sh dashboard.** **Tuzatish:** oxirgi slaydda o'rganiladigan tilni so'rash va ikki yo'l berish: "Tayyor kitob yuklash" yoki "O'z to'plamimni yaratish".
- **I-5 (P2) Oq chaqnash.** Telefon yorug' rejimda bo'lsa, splash foni oq, keyin to'q ko'k ochiladi. **Tuzatish:** splash fonini `#0A192F` qilish va logotip qo'yish.
- **I-6 (P2) Kod:** Firebase, Supabase, bildirishnoma va FCM `runApp`dan oldin ketma-ket kutiladi ([main.dart](lib/main.dart#L28)). **Tuzatish:** faqat Hive va sozlamalarni kutish, qolganini ekran ochilgach boshlash.

### 4.2 Dashboard (Asosiy)

**Joylashuv:** statistika, qiyin so'zlar banneri, ikkita tugma, so'nggi to'plamlar, qidiruv, papkalar, FAB.
**Yaxshi:** umumiy progress tepada, so'nggi to'plamlar gorizontal va ixcham.

- **D-1 (P1) Statistika raqamlari izohsiz** ([dashboard_stats_card.dart](lib/features/vocabulary/presentation/widgets/dashboard_stats_card.dart)). `_StatItem` `label` oladi, lekin uni chizmaydi. Foydalanuvchi faqat ikonka va "12", "340", "25"ni ko'radi. Uchinchi izohga esa noto'g'ri matn berilgan: "O'RNATILGAN". **Tuzatish:** izohni chiqarish, uchinchisiga `masteredWords` berish.
- **D-2 (P1) Qidiruv va'dasini bajarmaydi.** Maydonda "To'plam yoki so'zni qidirish" yozilgan, aslida faqat papka nomlari filtrlanadi ([dashboard_page.dart](lib/features/vocabulary/presentation/pages/dashboard_page.dart#L66)). "Papkadan tashqarida" kartasi esa har doim ko'rinadi. **Tuzatish:** papka, to'plam va so'z bo'yicha qidirib, natijani guruhlab ko'rsatish.
- **D-3 (P1) Qidiruv juda pastda.** To'rt blokdan keyin keladi. **Tuzatish:** header'ga ko'chirish.
- **D-4 (P1) Papka amallari yashirin.** Nomini o'zgartirish va o'chirish faqat uzoq bosishda. **Tuzatish:** kartaga va papka sahifasiga uch nuqta menyusi.
- **D-5 (P2) FAB oxirgi kartani yopadi.** Pastki joy 24, FAB esa taxminan 72 dp egallaydi. Papka sahifasida ham shunday. **Tuzatish:** pastki padding 96.
- **D-6 (P2) Sarlavha mos emas.** Statistika kartasi "O'Z BILIMINGNI SINAB KO'R!" deb ataladi. "Umumiy natija" aniqroq. Matnlarda "sen" va "siz" aralash, "siz"ni tanlash kerak.
- **D-7 (P2) Bo'sh holat yo'l ko'rsatmaydi.** Faqat "To'plamlar yo'q". **Tuzatish:** ikkita tugma: "To'plam yaratish" va "Kutubxonani ochish".

**Tavsiya etilgan tartib:**

```
Header: Nayza Vocab            [qidiruv]
1. Bugungi mashq: N ta so'z    [BOSHLASH]   <- yagona oltin tugma
2. Umumiy natija: to'plam | so'z | o'zlashtirilgan
3. Qiyin so'zlar (bo'lsa)
4. So'nggi to'plamlar
5. Papkalar                    [+ papka]
FAB: yangi to'plam
```

### 4.3 Papka sahifasi va papka dialoglari

- **P-0 (P2) Papka sahifasida menyu yo'q,** faqat ro'yxat va FAB.
- **P-2 (P1) Papkani o'chirish xavfli.** Ichidagi hamma to'plam ham o'chadi, dialogda nechta ekani aytilmaydi, qaytarish yo'q. **Tuzatish:** "5 ta to'plam, 120 ta so'z o'chadi" deb yozish va "Faqat papkani o'chirish" variantini qo'shish.
- **P-3 (P1) To'plamni papkadan chiqarib bo'lmaydi.** "Papkadan tashqarida" tanlansa ham eski papka qoladi, chunki `copyWith` `null`ni e'tiborsiz qoldiradi ([vocab_set_model.dart](lib/features/vocabulary/data/models/vocab_set_model.dart#L53)). **Tuzatish:** `clearFolder` parametri.
- **P-4 (P2) Bir xil nomli papka yaratish mumkin.** Nomni tekshirib ogohlantirish.

### 4.4 To'plam sahifasi (so'zlar ro'yxati)

**Yaxshi:** progress tepada, so'z holati rangli nuqta bilan, so'zni bosib tahrirlash oson.

- **P-1 (P1) Testni boshlash tugmasi yo'q** ([set_details_screen.dart](lib/features/vocabulary/presentation/pages/set_details_screen.dart#L84)). Boshlash uchun orqaga qaytib, kartadagi ikonkani topish kerak. **Tuzatish:** pastga mahkamlangan "MASHQNI BOSHLASH" tugmasi.
- **P-5 (P1) So'z bir bosishda, so'roqsiz o'chadi.** Har qatorda qizil savat turibdi, adashib bosish oson. **Tuzatish:** surib o'chirish va "Qaytarish" tugmali SnackBar.
- **P-6 (P1) Talaffuz tugmasi yo'q.** Ro'yxatda so'zni eshitib bo'lmaydi. Savat o'rniga karnay qo'yish.
- **P-7 (P2) Rangli nuqta izohsiz,** rang ajratmaydiganlarga ma'no bermaydi. Ikonka yoki matn qo'shish.
- **P-8 (P2) Ro'yxat ichida qidiruv va saralash yo'q.** 30 tadan ko'p so'zda kerak bo'ladi.
- **P-9 (P2) Matnlar:** bitta to'plam uchun ham "TO'PLAMLARNI O'CHIRISH" yozilgan. "Nomini o'zgartirish" dialogi papkani ham o'zgartiradi, "Tahrirlash" deb atash kerak.

### 4.5 Yangi to'plam yaratish

**Joylashuv:** nom, til, papka, so'z qatorlari, pastda "Qator qo'shish" va paste ikonkasi. Saqlash faqat yuqori o'ng burchakdagi belgida.

- **Y-2 (P0) Tarjimasiz so'z saqlanadi,** faqat tarjimasi yozilgan qator esa jimgina yo'qoladi ([create_set_screen.dart](lib/features/vocabulary/presentation/pages/create_set_screen.dart#L102)). **Tuzatish:** yarim to'lgan qatorni qizil bilan ko'rsatib, saqlashni to'xtatish.
- **Y-3 (P0) Matn `trim` qilinmaydi.** Shu sabab T-2 xatosi chiqadi. **Tuzatish:** yaratish va tahrirlashda `trim()`.
- **Y-4 (P1) Klaviatura ochilganda so'zlarga joy qolmaydi.** Nom, til, papka va pastki panel doim ko'rinadi, jami taxminan 318 dp. 640 dp ekranda klaviatura bilan 260-300 dp qoladi, ya'ni sig'maydi. [tekshirish kerak] **Tuzatish:** butun formani bitta aylanadigan ro'yxat qilish, til va papkani bitta qatorga joylash.
- **Y-5 (P1) Chiqib ketilsa hamma yozilgani yo'qoladi,** ogohlantirish yo'q. **Tuzatish:** `PopScope` bilan "Saqlanmagan so'zlar bor" dialogi yoki qoralama.
- **Y-6 (P1) Saqlash tugmasi ko'zga tashlanmaydi.** **Tuzatish:** pastda asosiy "SAQLASH (12)" tugmasi, "Qator qo'shish" ikkinchi darajali bo'ladi.
- **Y-7 (P1) Klaviaturadan tez kiritish yo'q.** **Tuzatish:** Enter bilan so'zdan tarjimaga, tarjimadan yangi qatorga o'tish.
- **Y-8 (P1) Saqlashni ikki marta bosish ikkita to'plam yaratishi mumkin.** **Tuzatish:** `_isSaving` bayrog'i.
- **Y-9 (P2) Til har safar ingliz tili.** Profildagi tilni yoki oxirgi tanlovni olish.
- **Y-10 (P2) "Word" va "Translation" hintlari inglizcha qotirilgan.** Ularni l10n'ga o'tkazish.
- **Y-11 (P2) Kod:** qatorlarda `key` yo'q. O'rtadagi qator o'chirilganda fokus adashmasligi uchun `ValueKey` berish.

### 4.6 So'zlarni paste qilish (Tezkor joylash)

Tekshiruv natijasi ([smart_paste_dialog.dart](lib/features/vocabulary/presentation/dialogs/smart_paste_dialog.dart#L19) algoritmi):

| Kiritilgan qator | Natija |
| :-- | :-- |
| `apple - olma` | To'g'ri |
| `e-mail = elektron pochta` | To'g'ri |
| `book: kitob` | To'g'ri |
| `well-known: mashhur` | **Xato:** `well` / `known: mashhur` |
| `T-shirt: futbolka` | **Xato:** `T` / `shirt: futbolka` |
| `apple[TAB]olma` (Excel, Quizlet) | **Tashlab yuboriladi** |
| `apple, olma` | **Tashlab yuboriladi** |

- **Y-1 (P0) Tanilmagan qatorlar haqida xabar yo'q.** 50 qatordan 10 tasi o'tsa, foydalanuvchi 40 tasi yo'qolganini bilmaydi. Hech biri o'tmasa, dialog shunchaki yopiladi. **Tuzatish:** qo'shishdan oldin ko'rib chiqish oynasi: "40 ta tayyor, 10 ta tushunilmadi", xatolarini joyida tuzatish.
- **Y-12 (P1) Ajratgichlar tartibi.** Avval TAB, keyin bo'sh joyli belgilar, keyin `=`, `;`, `: `, eng oxirida bo'sh joysiz `-` va vergul. Yaxshisi, butun matnga bitta ajratgichni aniqlash va foydalanuvchiga almashtirish imkonini berish.
- **Y-13 (P1) Mavjud to'plamga paste qilib bo'lmaydi,** so'zlar bittalab qo'shiladi. To'plam sahifasiga ham shu dialogni ulash.
- **Y-14 (P2) Qulaylik:** buferdan avtomatik o'qish tugmasi, takroriy so'zni belgilash, "So'z va tarjima o'rnini almashtirish" tugmasi.
- **Y-15 (P2) Ikonka izohsiz.** Bu kuchli funksiya mayda ikonkada yashiringan. Yoniga "Ro'yxatni joylash" deb yozish.

### 4.7 So'z qo'shish va tahrirlash dialogi

- **Y-16 (P0) Kutubxona so'zini tahrirlash debug rejimida xato beradi.** Ularning tili `en`, ro'yxatda esa `en-US` bor ([add_edit_word_dialog.dart](lib/features/vocabulary/presentation/widgets/add_edit_word_dialog.dart#L30)). **Tuzatish:** til kodlarini bitta formatga keltirish va eski ma'lumotni moslash.
- **Y-17 (P1) Kontent aylanmaydi,** klaviatura bilan kichik ekranda sig'masligi mumkin. [tekshirish kerak] `SingleChildScrollView` yoki bottom sheet ishlatish.
- **Y-18 (P2) Bir nechta so'z qo'shishda har safar dialog qayta ochiladi.** "Saqlash va yana qo'shish" tugmasi kerak.
- **Y-19 (P1) Arabcha matn chapdan o'ngga yoziladi.** `NayzaTextField`da `isRtl` bor, lekin hech qayerda uzatilmagan. Til `ar` bo'lsa, RTL yoqish.

### 4.8 To'plam tanlash va test sozlamalari

**Yaxshi:** test turlari katta kartalarda, tanlangan holat aniq.

- **T-3 (P1) Yo'l uzun.** Dashboard, to'plam tanlash, sozlamalar, test. **Tuzatish:** oxirgi tanlovni eslab qolish va "Oxirgi sozlama bilan boshlash".
- **T-4 (P1) Savollar sonini tanlab bo'lmaydi.** 200 so'z tanlansa, 200 savol chiqadi. **Tuzatish:** 10 / 20 / 50 / Barchasi.
- **T-5 (P1) Ta'siri yo'q sozlama ko'rinadi.** Yo'nalish matching'da kerak emas, flashcard'da esa hozir ishlamaydi. Matching tanlanganda bu blokni yashirish.
- **T-6 (P2) Papkani butunlay tanlash yo'q,** faqat bittalab yoki hammasini.
- **T-7 (P2) Variantli va Matching ikonkasi bir xil** (`layoutGrid`).
- **T-8 (P2) "Boshlash" tugmasi pastda,** aylantirish kerak. Ekran pastiga mahkamlash.
- **T-9 (P2) Tarjimalar chala:** o'zbekchada "MATCHING GAME", "Matching", "Flashcard" inglizcha qolgan.

### 4.9 Variantli va yozma test

**Yaxshi:** bitta savol bitta ekran, progress bor, to'g'ri va xato javob rang hamda ikonka bilan ko'rsatiladi.

- **T-1 (P0) Noto'g'ri variantlar takrorlanadi** ([quiz_question_generator.dart](lib/features/vocabulary/presentation/pages/quiz/quiz_question_generator.dart#L72)). Chalg'ituvchilar har doim ro'yxat boshidan olinadi. 20 so'zli sinovda 4-savoldan boshlab uchta noto'g'ri javob doim bir xil chiqdi. **Tuzatish:** har savol uchun tasodifiy olish, iloji bo'lsa shu to'plamdan.
- **T-2 (P0) Bo'sh joy sabab to'g'ri javob xato sanaladi** ([quiz_screen.dart](lib/features/vocabulary/presentation/pages/quiz_screen.dart#L62)). Javob `trim` qilinadi, to'g'ri javob esa yo'q. **Tuzatish:** ikkalasini ham bitta `normalize()` funksiyasidan o'tkazish.
- **T-10 (P1) Yozma testda belgilar farqi.** `o'`, `oʻ`, `o‘`, `o’` turli belgi sanaladi, o'zbekcha uchun bu katta muammo. Bir nechta tarjima ("kitob, daftar") bo'lsa, hammasini yozish shart. **Tuzatish:** apostroflarni birxillashtirish, vergul bilan ajratilgan variantlarning birini qabul qilish.
- **T-11 (P1) Bo'sh javob ham xato bo'lib yoziladi.** "Tasdiqlash"ni maydon to'lguncha nofaol qilish, "Bilmayman" tugmasini alohida berish.
- **T-12 (P1) Xatoni o'qishga vaqt yetmaydi.** Keyingi savol 0.9 soniyada o'zi ochiladi. **Tuzatish:** to'g'ri bo'lsa avtomatik, xato bo'lsa "Davom etish" tugmasi.
- **T-13 (P1) Chiqishda so'roq yo'q.** Adashib orqaga bosilsa, test yo'qoladi. `PopScope` qo'shish.
- **T-14 (P2) O'tish paytida bosish.** Indeks darhol, sahifa esa 350 ms da almashadi. Shu orada eski variant bosilsa, u yangi savolga javob bo'lib yoziladi. Animatsiya tugaguncha bosishni bloklash.
- **T-15 (P2) Yozma testda klaviatura o'zi ochilmaydi.** Har savolda maydonga fokus berish.
- **T-16 (P2) Teskari yo'nalishda ham "Tarjimani kiriting" yoziladi,** savol tili esa doim "O'zbekcha". Foydalanuvchining o'z tili alohida saqlanishi kerak.

### 4.10 Flashcard

- **F-1 (P0) "Qayta urinish" xato beradi.** Route `QuizDirection` kutadi, `Map` keladi ([quiz_routes.dart](lib/core/router/quiz_routes.dart#L33)).
- **F-2 (P0) Yo'nalish uzatilmaydi** ([quiz_setup_screen.dart](lib/features/vocabulary/presentation/pages/quiz/quiz_setup_screen.dart#L31)). Ikkalasini ham `Map` formatiga o'tkazish.
- **F-3 (P1) "BILDIM" va "BILMADIM" bir xil oltin rangda.** Tez ishlaganda adashiladi. **Tuzatish:** bilmadim qizil chegarali, bildim yashil.
- **F-4 (P1) Kartani ochmasdan baholash mumkin.** Tugmalarni karta ochilgach chiqarish, kartaga "Ko'rish uchun bosing" deb yozish.
- **F-5 (P1) Tez ikki marta bosish so'zni o'tkazib yuboradi,** oxirgi kartada esa natija sahifasi ikki marta ochilib, xato chiqishi mumkin ([flashcard_quiz_screen.dart](lib/features/vocabulary/presentation/pages/quiz/flashcard_quiz_screen.dart#L52)). `_isProcessing` va `mounted` tekshiruvi kerak.
- **F-6 (P2) Uzun matn kartaga sig'masligi mumkin.** Matn 32 o'lchamda, moslashmaydi. [tekshirish kerak]
- **F-7 (P2) Surish (swipe) yo'q.** O'ngga bildim, chapga bilmadim.

### 4.11 Matching

- **M-1 (P1) Bir xil tarjimali ikki so'z adolatsiz xato beradi.** Faqat ID solishtiriladi ([matching_game_screen.dart](lib/features/vocabulary/presentation/pages/quiz/matching_game_screen.dart#L96)). Matn bir xil bo'lsa ham qabul qilish yoki bunday so'zlarni bitta bosqichga qo'ymaslik.
- **M-2 (P1) Uzun matn juda kichrayadi.** `FittedBox` ichida `maxLines: 2` ishlamaydi. `FittedBox`ni olib tashlash.
- **M-3 (P1) Umumiy progress yo'q.** "2-bosqich" deyiladi, jami nechta ekani aytilmaydi. "2 / 5" va progress chizig'i.
- **M-4 (P2) So'z va tarjima aralash turadi.** Boshlovchiga chap ustun so'z, o'ng ustun tarjima qulayroq.
- **M-5 (P2) Oxirgi bosqichda bitta juftlik qolishi mumkin.** So'zlarni bosqichlarga teng bo'lish.

### 4.12 Test natijasi

**Joylashuv:** kubok, "NATIJALAR", foiz, to'g'ri va xato soni, "Qayta urinish", "Tugallash".
**Yaxshi:** natijaga mos ikonka va rang, harakatlar kam va aniq.

- **E-1 (P1) Qaysi so'zlarda xato qilingani ko'rsatilmaydi.** O'rganish uchun eng foydali ma'lumot shu. **Tuzatish:** xato so'zlar ro'yxati, tarjimasi va talaffuzi bilan.
- **E-2 (P1) "QAYTA URINISH" faqat xato so'zlarni qaytaradi.** "Xatolarni takrorlash (5)" deb atash va yoniga "Hammasini qaytadan" qo'shish. Buning uchun `restartFullSession` kodda bor, lekin ulanmagan.
- **E-3 (P1) Qayta urinishda hisob eskisiga qo'shiladi.** 100% bo'lsa ham eski xatolar ko'rinadi ([quiz_provider.dart](lib/features/vocabulary/presentation/provider/quiz_provider.dart#L53)). Yangi urinishni alohida sanash.
- **E-4 (P2) Raqam takrorlanadi:** "5" ostida yana "To'g'ri: 5". Foiz esa "SIZDAGI BALL: 80%" deb ataladi.
- **E-5 (P2) "Tugallash" doim bosh sahifaga olib boradi.** To'plamdan boshlangan bo'lsa, o'sha yerga qaytarish.
- **E-6 (P2) Kontent aylanmaydi.** Hisob bo'yicha taxminan 624 dp, kichik ekran yoki katta shriftda sig'maydi. [tekshirish kerak]
- **E-7 (P2) Baho so'rovi erta.** Birinchi testdan keyin, 50% natijada chiqadi. 5 ta test va 80% dan keyin so'rash.

### 4.13 Qiyin so'zlar

- **Q-1 (P1) Savat ikonkasi qo'rqitadi.** U so'zni o'chirmaydi, faqat ro'yxatdan chiqaradi. "Belgi" (check) ikonkasiga almashtirish.
- **Q-2 (P1) Chiqarilgan so'z testda baribir keladi.** Mashq eski ro'yxat bilan boshlanadi ([difficult_set_details_screen.dart](lib/features/vocabulary/presentation/pages/difficult_set_details_screen.dart#L27)). Joriy ro'yxatni uzatish.
- **Q-3 (P2) "Hammasini mashq qilish" yo'q,** 15 talik guruhlarni bittalab ochish kerak.

### 4.14 Nayza Cloud kutubxonasi (store)

**Yaxshi:** muqova, til va mavzu belgisi, yuklash holati, xato va bo'sh holat ekranlari bor.

- **K-1 (P0) Dars faqat nomi bo'yicha tekshiriladi** ([library_book_details_screen.dart](lib/features/vocabulary/presentation/pages/library_book_details_screen.dart#L50)). Nomlar esa "1-dars" ko'rinishida. **Tuzatish:** to'plamga `sourceUnitId` saqlash.
- **K-2 (P0) "Barchasini yuklash" xatoni yashiradi.** Internet uzilsa ham muvaffaqiyat xabari chiqadi. Haqiqiy sonni ko'rsatish: "8 / 10 yuklandi".
- **K-3 (P0) Yuklangan so'zga til yozilmaydi,** arabcha so'z ham `en` bo'ladi ([library_provider.dart](lib/features/vocabulary/presentation/provider/library_provider.dart#L131)). Kitobning `target_lang` qiymatini berish.
- **K-4 (P0) Supabase sozlanmagan bo'lsa sahifa xato beradi.** Tushunarli bo'sh holat ko'rsatish.
- **K-5 (P0) "Barchasini yuklash" tugmasi debug'da xato beradi.** `ElevatedButton.icon` yozuvni o'zi `Flexible`ga o'raydi, kodda ikkinchi `Flexible` bor ([book_details_header.dart](lib/features/vocabulary/presentation/widgets/book_details_header.dart#L114)). Ichkisini olib tashlash.
- **K-6 (P1) Filtr ko'rinmay qoladi.** Qidiruv matni provider'da saqlanadi, maydon esa sahifa qayta ochilganda bo'sh. "Tozalash" ham maydondagi yozuvni o'chirmaydi. `TextEditingController` ulash.
- **K-7 (P1) Noto'g'ri tugma matni.** Natija topilmaganda "QAYTA URINISH" chiqadi, u esa filtrni tozalaydi. `clearFilters` matni tayyor, lekin ishlatilmagan.
- **K-8 (P1) Darsni yuklashdan oldin ko'rib bo'lmaydi.** Bosilganda bir necha so'z namunasini ko'rsatish.
- **K-9 (P1) O'rnatilgan dars bosilmaydi.** "Ochish" tugmasini berish.
- **K-10 (P1) Darslar yuklanmasa bo'sh sahifa chiqadi,** xato va qayta urinish yo'q.
- **K-11 (P2) Kitoblar saqlab qo'yilmaydi,** har kirishda qayta yuklanadi va internetsiz ro'yxat ko'rinmaydi.
- **K-12 (P2) "To'plam" va "dars" aralash.** Kitob ichidagi bo'lim "dars" deb atalsin.

### 4.15 Profil

**Yaxshi:** unvonlar qiziqtiradi, papka va to'plam bo'yicha progress bor.

- **O-1 (P1) Kartalar sarlavhasiz.** `_buildCard` `title` oladi, lekin chizmaydi ([profile_quick_stats.dart](lib/features/settings/presentation/widgets/profile_quick_stats.dart#L78)). Papkalar soni ostida esa "3 ta to'plam" deb noto'g'ri yozilgan.
- **O-2 (P1) Raqam ikki marta chiqadi:** "25 25 ta so'z" ([profile_folder_breakdown.dart](lib/features/settings/presentation/widgets/profile_folder_breakdown.dart#L152)).
- **O-3 (P1) Profil ma'lumoti hech narsaga ta'sir qilmaydi.** Yosh va o'rganiladigan til faqat ko'rsatiladi. Tilni yangi to'plam va kutubxona filtriga ulash, yosh maydonini olib tashlash.
- **O-4 (P1) Til ro'yxati mos emas.** Profilda 11 til, to'plam yaratishda 6 ta. Nomlari ham inglizcha qotirilgan.
- **O-5 (P1) Uzun ism qatorga sig'maydi.** `Flexible` va `ellipsis` qo'shish.
- **O-6 (P2) Bitta ish uchun ikkita qalam.** Bittasini qoldirish.
- **O-7 (P2) Ro'yxatdagi papka va to'plamlar bosilmaydi.** Bosilganda sahifasini ochish.
- **O-8 (P2) Keyingi unvongacha qancha qolgani yozilmagan.** "Sardorgacha yana 40 ta so'z" kabi progress.
- **O-9 (P2) Kunlik faollik yo'q.** Ketma-ket kunlar va haftalik grafik qaytib kelishga undaydi.
- **O-10 (P2) Tahrirlash dialogida "Saqlash" to'liq kenglikda,** tugmalar ustma-ust joylashadi. `isFullWidth: false`. [tekshirish kerak]

### 4.16 Sozlamalar

**Yaxshi:** bo'limlarga ajratilgan, joriy qiymat kartada ko'rinadi, xavfli amal oxirida va qizil.

- **S-1 (P0) Import buzilgan** ([data_service.dart](lib/core/services/data_service.dart#L105)). Papkaning yangi ID'si nusxaga yoziladi, so'zlarda eski `setId` qoladi. Natija: papkalar bo'sh, test progressi saqlanmaydi.
- **S-2 (P1) Import xatosi texnik matnda chiqadi.** Foydalanuvchiga "Bu fayl Nayza Vocab zaxirasi emas" deyish kifoya.
- **S-3 (P1) Ulashish bekor qilinsa ham "muvaffaqiyatli" chiqadi.** `shareXFiles` natijasini tekshirish.
- **S-4 (P1) Xavfli tugma izohida savol turibdi:** "Ishonchingiz komilmi?". Izohga "Barcha to'plam va progressni o'chiradi" deb yozish. Tasdiqlashdan oldin zaxira olishni taklif qilish.
- **S-5 (P2) Talaffuz tezligini eshitib ko'rib bo'lmaydi.** Tanlanganda namuna so'zni o'qitish. Tezlik "TIL" bo'limida turibdi, "Ovoz" bo'limi ochib, ovozni o'chirishni ham shu yerga qo'yish.
- **S-6 (P2) Til nomlari joriy tilda.** Har tilni o'z nomida yozish: Deutsch, 한국어, العربية. Aks holda adashgan foydalanuvchi o'z tilini topolmaydi.
- **S-7 (P2) Maxfiylik siyosati havolasi yo'q.** README'da bor, ilovada yo'q.

### 4.17 Bildirishnomalar va hodisalar

| Hodisa | Hozir | Kerak |
| :-- | :-- | :-- |
| Eslatma keldi, bosilmadi, ilova ochildi | Xuddi shu xabar yana chiqadi | Chiqmasligi kerak |
| Eslatma bosildi | Bosh sahifa | Qiyin so'zlar yoki mashq |
| Ilova yopiq holatda bosildi | Bosilgani aniqlanmaydi | `getNotificationAppLaunchDetails` bilan ochish |
| FCM xabari bosildi | Faqat statistikaga yoziladi | Kerakli sahifani ochish |
| Ruxsat rad etilgan | "Eslatma belgilandi" deyiladi | Ogohlantirish va telefon sozlamasiga havola |
| Eslatma bekor qilindi | "Eslatmani bekor qilish" | "Eslatma o'chirildi" |
| Ilova tili o'zgardi | Eslatma eski tilda qoladi | Qayta rejalashtirish |

- **E-N1 (P1) Takroriy eslatma** ([notification_service.dart](lib/core/services/notification_service.dart#L142)). "Ko'rsatildi" belgisi faqat bosilganda qo'yiladi. Ilova ochilganda ko'rsatiladigan zaxira xabarni olib tashlash, faqat qayta rejalashtirishni qoldirish.
- **E-N2 (P1) `difficult-words` payload'ini hech kim yubormaydi.** [main_screen.dart](lib/features/navigation/presentation/main_screen.dart#L33) uni kutadi, eslatma esa `daily_reminder` yuboradi.
- **E-N3 (P2) Vaqt tanlash doim 10:00 dan boshlanadi,** saqlangan vaqt ko'rsatilmaydi.
- **E-N4 (P2) Eslatma o'chiq bo'lsa ham "Har kuni qiyin so'zlarni eslatish" yozilgan.** Aniq kalit (switch) va "O'chiq" matni kerak.

### 4.18 Eksport sahifasi

- **X-1 (P1) Bitta to'plam tanlansa boshqacha ishlaydi:** "eksport" o'rniga "ulashish" chaqiriladi va papkasi saqlanmaydi. Bir xil format ishlatish.
- **X-2 (P2) Hech narsa tanlanmasa tugma nofaol bo'lsin** (B-1 bilan birga).

## 5. Ovoz, til va kod

- **A-1 (P0) Arab, nemis, koreys talaffuzi inglizcha o'qiladi** ([audio_helper.dart](lib/core/utils/audio_helper.dart#L115)). Faqat uz, ru, en bor. Til telefonda yo'q bo'lsa ham inglizchaga o'tmasdan, ogohlantirish kerak.
- **A-2 (P1) Ovozsiz rejim qayta ochilganda unutiladi.** Flashcard va matching'da ovoz chiqadi. Holatni `SettingsProvider._loadSettings`da ulash.
- **A-3 (P1) Interval takrorlash yo'q.** `lastTestedAt` yoziladi, lekin ishlatilmaydi. So'z bitta to'g'ri javobdan keyin "o'zlashtirilgan" bo'ladi. `nextReviewAt` va 1, 3, 7, 14, 30 kunlik bosqichlar qo'shish yoki README va introdagi va'dani o'zgartirish.
- **A-4 (P2) Rus tilida 10 dan ortiq matn inglizcha qolgan.**
- **A-5 (P2) Ishlatilmagan kod:** 25 ta tarjima kaliti, `page_transitions.dart`, `failures.dart`, `dartz`, `grouped_list`, `http` paketlari.
- **A-6 (P2) `AGENTS.md`dagi arxitektura bajarilmagan.** `repositories`, `usecases`, `datasources` yo'q, provider'lar Hive va Supabase'ga to'g'ridan-to'g'ri murojaat qiladi. Hozir majburiy emas, lekin hujjat va kodni moslash kerak.
- **A-7 (P1) Testlar yetarli emas.** Import, test variantlari, javob solishtirish, paste va route'lar qoplanmagan. P0 xatolarning ko'pini oddiy unit test ushlagan bo'lardi.

## 6. Tuzatish rejasi

### 1-bosqich: xatolar (P0)

**Holati (2026-12-11):** kod va unit testlar yozildi, `flutter analyze` va `flutter test` (69/69) muvaffaqiyatli o'tdi.

- [x] S-1 import va papka ID'lari
- [x] T-1 tasodifiy variantlar
- [x] T-2, Y-3 `trim` va umumiy `normalize()`
- [x] F-1, F-2 flashcard route va yo'nalish
- [x] K-1, K-2, K-3, K-4, K-5 kutubxona
- [x] Y-1, Y-2, Y-16 so'z kiritish (yo'l-yo'lakay Y-10, Y-12 va S-2 ham)
- [x] A-1 talaffuz tillari
- [x] A-7 asosiy mantiqqa unit testlar (K-2, K-4, K-5, Y-2 va TTS uchun test yo'q, qo'lda tekshiriladi)
- [x] `flutter analyze` va `flutter test`ni ishga tushirib, natijani tekshirish

**Tayyor mezoni:** `flutter analyze` va `flutter test` toza. Eksport qilib, ma'lumotni tozalab, import qilinganda papka, to'plam va progress to'liq qaytadi.

### 2-bosqich: asosiy yo'llar (P1)

**Holati (2026-12-11):** kod va unit testlar yozildi, `flutter gen-l10n`, `flutter analyze` va `flutter test` (69/69) muvaffaqiyatli o'tdi.

- [x] B-1, B-2, B-4 umumiy tugma
- [x] P-1, P-5, P-6 to'plam sahifasi
- [x] Y-4 dan Y-8 gacha, Y-13, Y-17, Y-19 so'z kiritish
- [x] T-3, T-4, T-5, T-10 dan T-13 gacha test oqimi
- [x] F-3, F-4, F-5 va M-1, M-2, M-3
- [x] E-1, E-2, E-3 natija sahifasi
- [x] P-2, P-3, Q-1, Q-2 papka va qiyin so'zlar
- [x] A-2, E-N1, E-N2 ovoz va eslatma
- [x] To'plam so'zlari, matching, test raundlari, yaratish formasi va papka o'chirishga unit testlar (ekranlar, ovoz va eslatma uchun test yo'q, qo'lda tekshiriladi)
- [x] `flutter gen-l10n`, `flutter analyze` va `flutter test`ni ishga tushirib, natijani tekshirish

**Tayyor mezoni:** yangi foydalanuvchi 1 daqiqada to'plam yaratib, testni yordamsiz boshlay oladi.

### 3-bosqich: joylashuv va navigatsiya (P1)

**Holati (2026-12-11):** 3-bosqichning asosiy UI/UX, l10n va struktura ishlari bajarildi; `flutter gen-l10n`, `flutter analyze` (0 xato/ogohlantirish) va `flutter test` (69/69) muvaffaqiyatli o'tdi.

- [x] N-1, N-2, N-3 to'rt tabli navbar (`Asosiy | Mashq | Kutubxona | Profil`)
- [x] D-1 dan D-4 gacha dashboard (statistika izohlari, umumiy qidiruv, papka 3-nuqta menyusi)
- [x] I-1, I-2, I-3 intro (tizim tilini aniqlash, 1-slaydda til tanlash, `SafeArea` + `Column`, ruxsatni kechiktirish)
- [x] K-6 dan K-10 gacha kutubxona (qidiruv kontrolleri, `clearFilters`, dars preview, o'rnatilganini ochish, bo'sh/xato holat)
- [x] O-1 dan O-5 gacha profil (karta sarlavhalari, takroriy raqam tuzatildi, uzun ism `ellipsis`)
- [x] S-3, S-4, X-1 sozlamalar va eksport (`ShareResultStatus`, reset izohi, yagona JSON eksport)
- [x] R-1, R-2, R-6 rang, kontrast va shrift (bitta to'ldirilgan oltin tugma, banner kontrasti, min 12px)

**Tayyor mezoni:** 360x640 ekranda, 1.3 barobar katta shriftda va arab tilida hech bir sahifa buzilmaydi.

### 4-bosqich: sayqal va rivojlantirish

**Holati (2026-12-11):** SRS interval takrorlash (`1, 3, 7, 14, 30` kun), unvon progressi, 7 kunlik faollik/streak va asosiy P2 bandlar (`E-7`, `S-6`, `S-7`, `E-N3`) bajarildi; `flutter analyze` va `flutter test` yashil.

- [x] Asosiy P2 bandlar (`E-7` review chegarasi 5/80%, `S-6` tillar o'z nomida, `S-7` maxfiylik siyosati havolasi, `E-N3` saqlangan eslatma vaqti)
- [x] A-3 haqiqiy interval takrorlash (`nextReviewAt` + 1, 3, 7, 14, 30 kunlik bosqichlar)
- [x] O-8, O-9 unvon progressi va kunlik faollik (streak + 7 kunlik faollik kartasi)

## 7. Tuzatishdan keyin qo'lda tekshirish

1. 360x640 va 412x915 ekranlar, klaviatura ochiq holatda.
2. Shrift 1.0 va 1.3 barobar.
3. Tillar: uz, ru, ar (o'ngdan chapga), ko.
4. Internetsiz birinchi ochilish va yuklash o'rtasida uzilish.
5. 1, 3, 4 va 200 ta so'zli to'plam.
6. Har asosiy tugmani tez ikki marta bosish.
7. TalkBack bilan to'plam yaratish va test yechish.
