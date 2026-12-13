# Kader Kutusu (Box of Fate) – Proje Notları

## Kararlar
- Godot 4.8 standart (GDScript), Compatibility renderer. İlk yayın web, sonra Android/iOS.
- Oyunun adı: "Kader Kutusu" (TR), diğer dillerde "Box of Fate" gibi çevirisi (13.12.2026). Mağaza ve marka kontrolü yayından önce yapılacak.
- 1–26 numaralı 26 kutu, her birinde farklı ödül.
- Finalde oyuncu kendi kutusunu koruyabilir veya son kalan kutuyla değiştirebilir.
- Turlar: 6,5,4,3,2,1,1,1,1 kutu; her turdan sonra teklif. Son teklif de reddedilirse değiştirme sorusu.
- Her aşama sonunda çalışan sürüm. Önce oynanış, sonra görsellik.

- Kod deposu: github.com/kadergn137-dot/kader-kutusu (gizli, main dalı). Kullanıcı GitHub Desktop ile günceller.

## Mimari
- Oyun mantığı (scripts/core) görüntüden ayrı. Yöneticiler Autoload (scripts/managers).
- Metinler localization/strings.csv içinde anahtarla (1. aşamadan itibaren).
- Ayrıntılı plan: https://claude.ai/artifact/Gznk2WQcpd6amJwJBo6MVU

## Tamamlanan
- Mimari plan onaylandı (13.12.2026).
- 0. aşama: iskelet ve web export ayarı; Windows'ta Godot 4.8 ile test edildi.
- 1. aşama kodu: scripts/core (game_state, banker), scripts/studio/prize_box, scripts/ui/hud, TR/EN strings.csv, TR/EN düğmesi, tests/test_game.gd (300 oyun, hatasız).

## Durum
2. aşama ilk sürüm: scripts/studio/studio.gd (sahne, basamaklar, 3 LED ekran, ödül tablosu artık 3D ekranlarda, MultiMesh seyirci, spot ve ışık huzmeleri). Kullanıcının Windows testi bekleniyor. Web testi yapılmadı.

## Bilinen sorunlar
- Dokunmatik ve web gerçek cihazda denenmedi.
- Stüdyo basit şekillerden oluşuyor; model ve dokular sonra.

## Sıradaki
3. aşama: kutu animasyonları ve sinematik kamera.
