# PPG Co-op Multiplayer (People Playground)

> **İndir:** [Releases sayfasından `PPGCoop-v1.3.12.zip` dosyasını indir](https://github.com/Beatherr/PPGCoop-Mod/releases/latest)
> *(**Tüm güncel People Playground sürümleri — Windows x64** ile uyumludur. Odaya girebilmek için Host ve tüm katılanların **aynı ve en güncel** People Playground + **`v1.3.12`** mod sürümünde olması gerekir; yeni mod çıktığında `F8` menüsünden tek tıkla güncellenir.)*

---

## İndirdikten Sonra Adım Adım Kurulum

### 1. İndir ve Klasöre Çıkar
1. Yukarıdaki linkten **`PPGCoop-v1.3.12.zip`** dosyasını indir.
2. İndirdiğin ZIP dosyasına sağ tıkla → **Tümünü Ayıkla (Extract All)** → masaüstüne veya indirilenlere çıkar.

### 2. Tek Tıkla Otomatik Kur
3. Çıkan klasörde sadece 3 öğe göreceksin (`KURULUM_BASLAT.bat`, `README.md`, `dosyalar`). **`KURULUM_BASLAT.bat`** dosyasına çift tıkla.
   - *(Windows "Bilgisayarınızı korudu" uyarısı çıkarsa **Ek bilgi → Yine de çalıştır** de.)*
4. Açılan ekranda **`1`** yazıp **Enter**'a bas.
   - Steam'deki `People Playground` klasörünü otomatik bulur ve en güncel sürümü kurar.
   - **Gelecekteki güncellemeler için yeni ZIP indirmene gerek yok:** aynı klasördeki `KURULUM_BASLAT.bat` → **`1`**'i tekrar çalıştırman yeterli; yeni sürümü GitHub'dan otomatik çekip günceller.
   - Oyun açıksa kapatmak için izin ister; oyunun hiçbir orijinal dosyası değişmez.
5. Kurulum bitince çıkan *"Oyunu şimdi başlatayım mı?"* sorusuna **`E`** yaz (veya oyunu Steam'den kendin aç).
   - *(İlk açılışta 2–3 saniye normalden geç açılabilir; bu normaldir.)*

### 3. Arkadaşlarınla Odaya Gir (`F8`)
- **Odayı Kuran Kişi (Host):**
  1. Oyundan istediğin bir haritaya gir.
  2. **`F8`** tuşuna bas → **Steam Lobby** sekmesinde **`Steam Lobisi Kur`** butonuna tıkla.
  3. **`Steam Arkadaş Davet Et`** ile arkadaşlarını davet et *(veya **`Kopyala`** deyip Lobby ID'yi at)*.
- **Katılan Arkadaşlar (Guest):**
  1. Oyunu Steam'den aç.
  2. Steam'den gelen **"Oyuna Katıl"** davetine tıkla **VEYA** oyunda **`F8`** → **`Yapıştır`** → **`Lobby ID ile Katıl`** butonuna bas.
  3. Harita otomatik olarak Host'un haritasına geçer *(geçmezse `F8` menüsündeki **`Host'un Haritasını Yükle`** butonuna bas)*.

*(Manuel kurmak istersen: `dosyalar/` klasörü içindeki `BepInEx`, `winhttp.dll`, `doorstop_config.ini` ve `.doorstop_version` öğelerini doğrudan `People Playground.exe` yanına kopyalaman yeterli.)*

---

## Kısayollar ve Kontroller

### Mod Kısayolları
| Tuş / Kontrol | Ne İşe Yarar? |
| :--- | :--- |
| **`F8`** | Co-op menüsünü açar / gizler |
| **`B`** | İmlecin bulunduğu harita noktasına kendi renginde işaret (Ping) bırakır |
| **`Mouse Tekerleği`** | `F8` menüsü üstündeyken menüyü aşağı / yukarı kaydırır *(oyun kamerası zoom yapmaz)* |

### Oyun İçi Senkronize Kontroller
| Tuş / Kontrol | Ne İşe Yarar? |
| :--- | :--- |
| **`Sol Tık (Basılı Tut)`** | Nesneyi tutar, sürükler ve fırlatır |
| **`A` / `D`** | Tutulan nesneyi döndürür |
| **`R`** | Seçili nesneyi yatay çevirir (Flip) |
| **`F`** | Seçili/tutulan silahı, bombayı, ışığı veya makineyi tetikler |
| **`Delete` / `Backspace`** | Seçili nesneyi siler *(yetkine göre)* |
| **`Sağ Tık Menüsü`** | Dondurma (`Freeze`), Çarpışmasız (`No-Collide`), Ağırlıksız (`Weightless`), Silme, Tetikleme |
| **`Space` / `G`** | Pause / Slow-Motion *(Host veya izinli oyuncu)* |

### `F8` Menü İçi Hızlı Kontroller
- **`Kameraya Git`:** Kameranı tek tıkla arkadaşının imlecine götürür.
- **`Koyduklarını Sil` / `Koyduklarımı Sil`:** Yalnızca o oyuncunun koyduğu nesneleri tek tıkla temizler.
- **`Yetkiler ▼` *(Host)*:** Her oyuncu için ayrı ayrı 8 yetkiyi veya hazır profilleri (*Tam Yetki / Standart / Sadece Kendi / İzleyici*) değiştirir.
- **`At` *(Host)*:** Seçili oyuncuyu odadan çıkarır.
- **`Lobi Sohbeti`:** Menü içinden mesaj yazıp **Enter** veya **Gönder** ile paylaşır.

---

## Kaldırma

**`KURULUM_BASLAT.bat`** dosyasına çift tıkla → **`2`** (Kaldır) yazıp Enter'a bas.
*(Veya oyun klasöründen `BepInEx`, `winhttp.dll`, `doorstop_config.ini`, `.doorstop_version` ve `KURULUM.txt` öğelerini elle sil.)*
