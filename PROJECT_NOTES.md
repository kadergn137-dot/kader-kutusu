# Kader Kutusu (Box of Fate) – Proje Notları

## Kararlar
- Godot 4.8 standart (GDScript), Compatibility renderer. İlk yayın web, sonra Android/iOS.
- Oyunun adı: "Kader Kutusu" (TR), diğer dillerde "Box of Fate" gibi çevirisi (13.12.2026). Mağaza ve marka kontrolü yayından önce yapılacak.
- 1–26 numaralı 26 kutu, her birinde farklı ödül.
- Finalde oyuncu kendi kutusunu koruyabilir veya son kalan kutuyla değiştirebilir.
- Turlar: 6,5,4,3,2,1,1,1,1 kutu; her turdan sonra teklif. Son teklif de reddedilirse değiştirme sorusu.
- Her aşama sonunda çalışan sürüm. Önce oynanış, sonra görsellik.

- Kod deposu: github.com/kadergn137-dot/kader-kutusu (gizli, main dalı). Kullanıcı GitHub Desktop ile günceller.

## Hediyeler
- ₺1: paraya ek 2 kişilik hafta sonu tatili. ₺25.000: ek kahve makinesi. Yalnızca kutudan kazanılırsa (teklif kabulünde değil).

## Mimari
- Oyun mantığı (scripts/core) görüntüden ayrı. Yöneticiler Autoload (scripts/managers).
- Metinler localization/strings.csv içinde anahtarla (1. aşamadan itibaren).
- Ayrıntılı plan: https://claude.ai/artifact/Gznk2WQcpd6amJwJBo6MVU

## Tamamlanan
- Mimari plan onaylandı (13.12.2026).
- 0. aşama: iskelet ve web export ayarı; Windows'ta Godot 4.8 ile test edildi.
- 1. aşama kodu: scripts/core (game_state, banker), scripts/studio/prize_box, scripts/ui/hud, TR/EN strings.csv, TR/EN düğmesi, tests/test_game.gd (300 oyun, hatasız).

## Durum
2. aşama Windows'ta test edildi (14.12.2026).
3. aşama adım 1: ödül renkleri (mavi/sarı/kırmızı), banker telefon zili, seyirci tepkisi (sesler kodla üretiliyor). Test bekliyor.

## Kullanıcının istediği TV havası (sırayla)
1. Her kutunun başında yarışmacı adayı; "şu kutuyu aç" yorumları.
2. Yürüyüp telefonu açan ve konuşan sunucu.
3. Daha gerçekçi seyirci ve karakterler (ücretsiz, mobilde çalışan modeller; TV kalitesi beklenmemeli).
4. Sinematik kamera.

## Görsel tercih (14.12.2026)
- Ödül tablosu TV'deki gibi: kenarlarda 2D renkli şeritler, ₺ önde. Mavi ≤ ₺10.000, sarı ≤ ₺500.000, kırmızı üstü. 3D yan ekranlar kaldırıldı.
- Kullanıcı insanlarda %90 gerçekçilik istiyor; yöntem (3D karakter / fotoğraf benzeri 2D) henüz seçilmedi.

## Bilinen sorunlar
- Dokunmatik ve web gerçek cihazda denenmedi.
- Sesler ve karakterler geçici/basit.
