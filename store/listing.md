# Store listing copy — Arrows

Everything in a fenced block is ready to paste. A heading that ends in
"(limit N)" carries the store's limit; `python3 tool/check_listing.py` counts
every block and looks for wasted keywords. Run it after any change.

The rules for these texts:

- Never put a word in the keywords that is already in the name or subtitle —
  Apple indexes those already, so a repeat is wasted characters.
- No competitor or trademarked names.
- Nothing the app does not do, and no numbers or reviews that cannot be shown.
- The app's own strings in `lib/l10n/app_*.arb` set the terms in each language
  (pista / dica / petunjuk / संकेत for "hint").

The name is the English one in every language; it is the brand. "Arrows" is
also what the home-screen label says (`CFBundleDisplayName`). 1.0 shipped as
`Arrows: Line Puzzle`; the name since 1.1.0 puts "arrows", "tap", "escape" and
"puzzle" in the field Apple weights most.

**The US store also indexes Spanish (Mexico)**, so its keyword field doubles as
a second US keyword field.

The texts below describe the app from commit `8601cc4` on: the 3D mode, coins,
missions, the daily gift, the new themes and the sound styles. **Do not paste them while 1.1.0 is
still the version people download.** The promotional text and all Play texts go
live without a new build, so they are the easy ones to put up too early.

---

## English (U.S.)

### Name (limit 30)

```
Arrows: Tap Escape Puzzle
```

### Subtitle (limit 30)

```
Brain Teaser Logic Maze Game
```

### Keywords (limit 100)

```
3d,block,cube,unblock,iq,mind,offline,daily,challenge,board,strategy,relax,solve,line,streak,order
```

### Short description (limit 80)

```
Tap arrows out in the right order: 600 boards, endless 3D levels, daily gifts.
```

### Promotional text (limit 170)

```
Now in 3D: turn a shape around and take it apart, arrow by arrow, in levels that never run out. Plus 600 boards, daily missions and a streak to keep. Plays offline.
```

### Description (limit 4000)

```
Every arrow wants out. Only some of them can leave.

Arrows is a tap-to-escape logic puzzle. Tap an arrow and it slides off the board — but only if nothing stands in its way. Get the order wrong and it slams into whatever is blocking it, and you lose a heart.

The catch: an arrow blocks along its whole body, not just its head. A long arrow lying across the board is a wall. Read the whole line before you commit.

NOW IN 3D
Turn a cube, a castle or a crown around with your finger and take it apart, arrow by arrow. The 3D levels never run out: ten to a world, always another world after it, and harder shapes the further you go.

SOMETHING NEW EVERY DAY
• A daily board, with a streak to keep alive and a calendar that fills up
• Three missions a day, each worth coins
• A daily gift — miss a day and it waits for you
• A chest for every 30 stars you earn
• One reminder a day, only if you ask for it

WHAT YOU GET
• Endless 3D levels
• 600 boards in 20 packs, from a gentle 3x3 opener to dense 18x18 mazes
• Four difficulties — Easy, Medium, Hard, Expert
• Ten neon themes: three free, four to earn with coins, and a Theme Pack that opens them all
• Nine sound styles: three free, two for coins, four with the Theme Pack
• Three hearts per board — the ones you have left become your stars
• Undo, hints and an optional cell grid when a board gets tight

BUILT TO PLAY ANYWHERE
No account. No sign-up. No internet needed to play. Your progress stays on your phone. Pick it up for one board on a train, or lose an hour to an Expert chapter.

SIMPLE TO LEARN, HARD TO FINISH
The rule takes ten seconds to understand and the last boards will still take you a while. There is no timer and no pressure — just you, the board, and the order you choose.

Arrows is free to play, with ads. Removing the ads, the Theme Pack and hint packs are optional purchases.
```

### What's New, next version (limit 500)

```
Arrows is now in 3D, and there is something new every day.

• 3D Blocks: turn the shape around and take it apart, arrow by arrow. The levels never run out
• A new look for the whole app
• Three missions a day, a daily gift and star chests
• Earn coins as you play. Spend them on hints and four new themes
• A calendar for your streak, and a daily reminder if you want one
• Nine sound styles: marimba, bubbles, piano and more
```

## Spanish (Mexico)

### Subtitle (limit 30)

```
Rompecabezas de lógica
```

### Keywords (limit 100)

```
3d,bloques,cubo,flechas,juego,mente,laberinto,cerebro,reto,diario,ingenio,desbloquear,offline,iq
```

### Short description (limit 80)

```
Saca cada flecha en orden: 600 tableros, niveles 3D sin fin y regalos diarios.
```

### Promotional text (limit 170)

```
Ahora en 3D: gira la figura y desármala flecha por flecha, en niveles que no se acaban. Además, 600 tableros, misiones diarias y una racha que cuidar. Sin internet.
```

### Description (limit 4000)

```
Todas las flechas quieren salir. Solo algunas pueden.

Arrows es un rompecabezas de lógica. Toca una flecha y se desliza fuera del tablero, pero solo si no hay nada en su camino. Si te equivocas de orden, choca con lo que la bloquea y pierdes un corazón.

El truco: una flecha bloquea con todo su cuerpo, no solo con la punta. Una flecha larga atravesada en el tablero es un muro. Mira la línea completa antes de tocar.

AHORA EN 3D
Gira con el dedo un cubo, un castillo o una corona y desármalo flecha por flecha. Los niveles 3D no se acaban: hay diez en cada mundo, siempre hay otro mundo después, y las figuras se complican conforme avanzas.

ALGO NUEVO CADA DÍA
• Un tablero diario, con una racha que cuidar y un calendario que se va llenando
• Tres misiones al día, cada una con monedas
• Un regalo diario: si faltas un día, te espera
• Un cofre por cada 30 estrellas que ganes
• Un recordatorio al día, solo si tú lo pides

QUÉ INCLUYE
• Niveles 3D sin fin
• 600 tableros en 20 capítulos, desde un 3x3 tranquilo hasta laberintos de 18x18
• Cuatro dificultades: Fácil, Medio, Difícil y Experto
• Diez temas de neón: tres gratis, cuatro que consigues con monedas y un Pack de temas que los abre todos
• Nueve estilos de sonido: tres gratis, dos con monedas y cuatro con el Pack de temas
• Tres corazones por tablero: los que te queden se convierten en tus estrellas
• Deshacer, pistas y una cuadrícula opcional para los tableros más apretados

PARA JUGAR DONDE SEA
Sin cuenta. Sin registro. No necesitas internet para jugar. Tu progreso se queda en tu teléfono.

FÁCIL DE APRENDER, DIFÍCIL DE TERMINAR
La regla se entiende en diez segundos, pero los últimos tableros te van a tomar un buen rato. No hay reloj ni prisa: solo tú, el tablero y el orden que elijas.

Arrows es gratis y tiene anuncios. Quitar los anuncios, el Pack de temas y los paquetes de pistas son compras opcionales.
```

### What's New, next version (limit 500)

```
Arrows ahora está en 3D, y hay algo nuevo cada día.

• Bloques 3D: gira la figura y desármala flecha por flecha. Los niveles no se acaban
• Un nuevo diseño en toda la app
• Tres misiones al día, un regalo diario y cofres de estrellas
• Gana monedas al jugar y cámbialas por pistas y cuatro temas nuevos
• Un calendario para tu racha y un recordatorio diario, si lo quieres
• Nueve estilos de sonido: marimba, burbujas, piano y más
```

## Portuguese (Brazil)

### Subtitle (limit 30)

```
Quebra-cabeça de lógica
```

### Keywords (limit 100)

```
3d,blocos,cubo,setas,jogo,mente,labirinto,cérebro,desafio,diário,raciocínio,desbloquear,offline,iq
```

### Short description (limit 80)

```
Tire cada seta na ordem certa: 600 tabuleiros, níveis 3D sem fim e presentes.
```

### Promotional text (limit 170)

```
Agora em 3D: gire a forma e desmonte-a seta por seta, em níveis que nunca acabam. E mais: 600 tabuleiros, missões diárias e uma sequência para manter. Sem internet.
```

### Description (limit 4000)

```
Toda seta quer sair. Só algumas conseguem.

Arrows é um quebra-cabeça de lógica. Toque em uma seta e ela desliza para fora do tabuleiro, mas só se não houver nada no caminho. Se você errar a ordem, ela bate no que está bloqueando e você perde um coração.

O segredo: uma seta bloqueia com o corpo inteiro, não só com a ponta. Uma seta comprida atravessada no tabuleiro é um muro. Olhe a linha toda antes de tocar.

AGORA EM 3D
Gire com o dedo um cubo, um castelo ou uma coroa e desmonte tudo, seta por seta. Os níveis 3D nunca acabam: são dez em cada mundo, sempre há outro mundo depois, e as formas ficam mais difíceis conforme você avança.

ALGO NOVO TODO DIA
• Um tabuleiro diário, com uma sequência para manter e um calendário que vai se enchendo
• Três missões por dia, cada uma valendo moedas
• Um presente diário: se você faltar um dia, ele espera
• Um baú a cada 30 estrelas que você ganhar
• Um lembrete por dia, só se você pedir

O QUE VEM NO JOGO
• Níveis 3D sem fim
• 600 tabuleiros em 20 capítulos, de um 3x3 tranquilo a labirintos de 18x18
• Quatro dificuldades: Fácil, Médio, Difícil e Expert
• Dez temas neon: três grátis, quatro que você consegue com moedas e um Pacote de temas que abre todos
• Nove estilos de som: três grátis, dois com moedas e quatro com o Pacote de temas
• Três corações por tabuleiro: os que sobrarem viram suas estrelas
• Desfazer, dicas e uma grade opcional para os tabuleiros mais apertados

PARA JOGAR EM QUALQUER LUGAR
Sem conta. Sem cadastro. Não precisa de internet para jogar. Seu progresso fica no seu celular.

FÁCIL DE APRENDER, DIFÍCIL DE TERMINAR
A regra se entende em dez segundos, mas os últimos tabuleiros ainda vão dar trabalho. Não há cronômetro nem pressa: só você, o tabuleiro e a ordem que escolher.

Arrows é grátis e tem anúncios. Remover os anúncios, o Pacote de temas e os pacotes de dicas são compras opcionais.
```

### What's New, next version (limit 500)

```
Arrows agora está em 3D, e tem algo novo todo dia.

• Blocos 3D: gire a forma e desmonte-a seta por seta. Os níveis nunca acabam
• Um visual novo em todo o app
• Três missões por dia, um presente diário e baús de estrelas
• Ganhe moedas jogando e troque por dicas e quatro temas novos
• Um calendário para a sua sequência e um lembrete diário, se você quiser
• Nove estilos de som: marimba, bolhas, piano e mais
```

## Indonesian

### Subtitle (limit 30)

```
Teka-teki logika & asah otak
```

### Keywords (limit 100)

```
3d,balok,kubus,panah,permainan,labirin,tantangan,harian,offline,strategi,santai,pikiran,blok,iq
```

### Short description (limit 80)

```
Keluarkan panah sesuai urutan: 600 papan, level 3D tanpa akhir, hadiah harian.
```

### Promotional text (limit 170)

```
Kini dalam 3D: putar bentuknya dan bongkar panah demi panah, di level yang tak pernah habis. Ada juga 600 papan, misi harian, dan beruntun yang dijaga. Bisa offline.
```

### Description (limit 4000)

```
Semua panah ingin keluar. Hanya sebagian yang bisa.

Arrows adalah teka-teki logika. Ketuk sebuah panah dan ia meluncur keluar dari papan, tetapi hanya jika tidak ada yang menghalangi. Kalau urutannya salah, panah menabrak penghalangnya dan kamu kehilangan satu hati.

Kuncinya: panah menghalangi dengan seluruh badannya, bukan hanya ujungnya. Panah panjang yang melintang di papan adalah tembok. Lihat seluruh garisnya sebelum mengetuk.

KINI DALAM 3D
Putar kubus, kastel, atau mahkota dengan jarimu, lalu bongkar panah demi panah. Level 3D tidak pernah habis: sepuluh level di setiap dunia, selalu ada dunia berikutnya, dan bentuknya makin sulit seiring kamu maju.

SELALU ADA YANG BARU SETIAP HARI
• Papan harian, dengan beruntun yang dijaga dan kalender yang terus terisi
• Tiga misi sehari, masing-masing berhadiah koin
• Hadiah harian: kalau terlewat sehari, hadiahnya menunggu
• Peti untuk setiap 30 bintang yang kamu raih
• Satu pengingat sehari, hanya jika kamu memintanya

YANG KAMU DAPATKAN
• Level 3D tanpa akhir
• 600 papan dalam 20 bab, dari 3x3 yang santai hingga labirin 18x18 yang padat
• Empat tingkat kesulitan: Mudah, Sedang, Sulit, dan Pakar
• Sepuluh tema neon: tiga gratis, empat bisa didapat dengan koin, dan Paket tema yang membuka semuanya
• Sembilan gaya suara: tiga gratis, dua dengan koin, dan empat dengan Paket tema
• Tiga hati per papan: hati yang tersisa menjadi bintangmu
• Urungkan, petunjuk, dan garis kotak opsional saat papan terasa sempit

BISA DIMAINKAN DI MANA SAJA
Tanpa akun. Tanpa mendaftar. Tidak perlu internet untuk bermain. Kemajuanmu tersimpan di ponselmu.

MUDAH DIPELAJARI, SULIT DITAMATKAN
Aturannya bisa dipahami dalam sepuluh detik, tetapi papan-papan terakhir tetap butuh waktu. Tidak ada batas waktu dan tidak perlu terburu-buru: hanya kamu, papan, dan urutan pilihanmu.

Arrows gratis dimainkan dan menampilkan iklan. Hapus iklan, Paket tema, dan paket petunjuk adalah pembelian opsional.
```

### What's New, next version (limit 500)

```
Arrows kini hadir dalam 3D, dan selalu ada yang baru setiap hari.

• Balok 3D: putar bentuknya dan bongkar panah demi panah. Levelnya tidak pernah habis
• Tampilan baru di seluruh aplikasi
• Tiga misi sehari, hadiah harian, dan peti bintang
• Kumpulkan koin sambil bermain, tukar dengan petunjuk dan empat tema baru
• Kalender untuk beruntunmu, dan pengingat harian kalau kamu mau
• Sembilan gaya suara: marimba, gelembung, piano, dan lainnya
```

## Hindi

### Subtitle (limit 30)

```
दिमाग़ी पहेली और लॉजिक गेम
```

### Keywords (limit 100)

```
3d,ब्लॉक,क्यूब,तीर,दिमाग,खेल,भूलभुलैया,चुनौती,रोज़ाना,डेली,ऑफ़लाइन,block,cube,brain,logic,offline
```

### Short description (limit 80)

```
तीर सही क्रम में निकालें: 600 बोर्ड, कभी न खत्म होने वाले 3D लेवल, डेली गिफ़्ट।
```

### Promotional text (limit 170)

```
अब 3D में: आकृति को घुमाएँ और एक-एक तीर निकालकर उसे खोल दें। 3D लेवल कभी खत्म नहीं होते। साथ में 600 बोर्ड, रोज़ के मिशन और स्ट्रीक। बिना इंटरनेट के खेलें।
```

### Description (limit 4000)

```
हर तीर बाहर निकलना चाहता है। पर निकल कुछ ही सकते हैं।

Arrows एक लॉजिक पहेली है। किसी तीर पर टैप करें और वह बोर्ड से बाहर निकल जाता है, लेकिन तभी जब उसके रास्ते में कुछ न हो। क्रम गलत हुआ तो वह सामने वाले तीर से टकराता है और आपका एक दिल कम हो जाता है।

असली पेच: तीर सिर्फ़ अपनी नोक से नहीं, अपने पूरे शरीर से रास्ता रोकता है। बोर्ड पर आड़ा पड़ा लंबा तीर एक दीवार है। टैप करने से पहले पूरी लाइन देखें।

अब 3D में
क्यूब, किला या ताज को उँगली से घुमाएँ और एक-एक तीर निकालकर उसे खोल दें। 3D लेवल कभी खत्म नहीं होते: हर दुनिया में दस लेवल, उसके बाद हमेशा एक और दुनिया, और आगे बढ़ने के साथ आकृतियाँ और मुश्किल।

हर दिन कुछ नया
• डेली बोर्ड, साथ में स्ट्रीक और भरता हुआ कैलेंडर
• रोज़ तीन मिशन, हर एक पर सिक्के
• डेली गिफ़्ट: कोई दिन छूट जाए तो गिफ़्ट इंतज़ार करता है
• हर 30 सितारों पर एक बक्सा
• दिन में एक रिमाइंडर, वह भी सिर्फ़ आपके कहने पर

गेम में क्या है
• कभी न खत्म होने वाले 3D लेवल
• 20 चैप्टर में 600 बोर्ड, आसान 3x3 से लेकर घने 18x18 तक
• चार स्तर: आसान, मध्यम, कठिन और एक्सपर्ट
• दस नियॉन थीम: तीन मुफ़्त, चार सिक्कों से, और एक थीम पैक जो सभी थीम खोल देता है
• नौ साउंड स्टाइल: तीन मुफ़्त, दो सिक्कों से, और चार थीम पैक के साथ
• हर बोर्ड पर तीन दिल: जितने बचेंगे, उतने सितारे मिलेंगे
• मुश्किल बोर्ड के लिए अनडू, संकेत और ग्रिड

कहीं भी खेलें
न अकाउंट, न साइन-अप। खेलने के लिए इंटरनेट की ज़रूरत नहीं। आपकी प्रगति आपके फ़ोन पर ही रहती है।

सीखना आसान, पूरा करना मुश्किल
नियम दस सेकंड में समझ आ जाता है, पर आखिरी बोर्ड समय लेंगे। कोई टाइमर नहीं, कोई जल्दी नहीं: बस आप, बोर्ड और आपका चुना हुआ क्रम।

Arrows मुफ़्त है और इसमें विज्ञापन आते हैं। विज्ञापन हटाना, थीम पैक और संकेत पैक वैकल्पिक खरीदारी हैं।
```

### What's New, next version (limit 500)

```
Arrows अब 3D में, और हर दिन कुछ नया।

• 3D ब्लॉक: आकृति को घुमाएँ और एक-एक तीर निकालकर उसे खोल दें। लेवल कभी खत्म नहीं होते
• पूरे ऐप का नया रूप
• रोज़ तीन मिशन, डेली गिफ़्ट और सितारों का बक्सा
• खेलते हुए सिक्के कमाएँ, और उनसे संकेत और चार नई थीम लें
• स्ट्रीक का कैलेंडर, और चाहें तो रोज़ का रिमाइंडर
• नौ साउंड स्टाइल: मरिम्बा, बबल्स, पियानो और बहुत कुछ
```

---

## What's New, earlier versions

1.1.0:

```
• 520 new boards in 13 chapters — 600 in all
• The board now sits in the middle of the screen
• Arrows opens in your phone's language: English, Español, Português,
  Bahasa Indonesia or हिन्दी
• Hint packs and an Everything Pack in the Shop
• Try a premium theme free for a day
```

First release:

```
First release. 80 boards, daily challenges, six themes, and no internet
required.
```

## In-app products

| Product id | Type | Price (USD tier) | What it gives |
| --- | --- | --- | --- |
| `arrows_remove_ads` | Non-consumable | $3.99 (was $1.99) | No banners or interstitials, +10 hints once. Rewarded ads stay optional. |
| `arrows_theme_pack` | Non-consumable | $0.99 | Every theme, for good: Aurora, Noir and Solar, which come no other way, and the four that otherwise cost coins. The same for the sound styles: Piano, Crystal, Sitar and Space, and the two that cost coins |
| `arrows_bundle` | Non-consumable | $4.99 | Everything Pack: both of the above + 30 hints |
| `arrows_hints_15` | Consumable | $0.99 | 15 hints |
| `arrows_hints_60` | Consumable | $2.99 | 60 hints |

Hint counts live in `AppConfig.hintsPerProduct`; keep this table and the store
descriptions in step with it. The Theme Pack's own description in both consoles
should say "Unlock every theme and sound", not name three. Until a build with the
sound styles is live it has to stay "Unlock every theme".

Coins are not sold. They come from playing, gifts and optional rewarded ads,
and buy hints, the four coin themes and two sound styles.

## Category

- App Store: Games → Puzzle (secondary: Board)
- Play: Games → Puzzle

## Content rating

Everyone / 3+. No violence, no user-generated content, no chat, no gambling.
Declare **contains ads** and **in-app purchases** on both stores.

## Data safety (Play) / Privacy labels (App Store)

Declare, matching `ios/Runner/PrivacyInfo.xcprivacy` and the privacy policy:

| Item | Answer |
| --- | --- |
| Device or other IDs | Collected, for advertising, **used for tracking** |
| Location | Approximate, derived from IP by the ad SDK |
| Purchases | Handled by the store, not collected by the app |
| App interactions (Play: "App activity") | Collected by Aptabase, **for analytics only**, not linked to identity, not used for tracking, not shared (Aptabase is a service provider). App Store label: add the **Analytics** purpose to Product Interaction, "Not linked to you" |
| Data encrypted in transit | Yes |
| Users can request deletion | Uninstalling removes everything; nothing is held on our servers |

Everything else: not collected. There are no accounts and no backend.

## Screenshots

Generated by `tool/store_screenshots.dart` into `store/screenshots/`:

| Folder | Size | Where it goes |
| --- | --- | --- |
| `ios/` | 1206x2622 | App Store, the "iPhone with Dynamic Island (medium display)" slot — it rejects the older 1290x2796 |
| `ipad/` | 2048x2732 | App Store, the "iPad 13\" display" slot — **required**, the app supports iPad |
| `android/` | 1080x2400 | Play Console phone screenshots |
| `android_tablet/` | 1600x2560 | Play Console tablet screenshots — without them the listing is marked down for large screens |

`iap_review_shop` and `iap_review_hints` are not listing shots; they are the
ones both stores ask for when reviewing the in-app purchases. The four
`theme_*` captures are not listing shots either — they are the same board under
four palettes, which the themes panel cuts into bands of one screen.

`store/marketing/` mirrors those four folders and holds eight panels each,
which is the most Play takes. The App Store takes ten.

**Upload `store/marketing/`, not `store/screenshots/`.** The captures are raw
screens; `tool/store_marketing.dart` frames each one with the claim it backs
up, at the same pixel sizes. Run it after regenerating the captures. The first
two carry the listing — they are all most people see before they scroll on.

The captures show a made-up player on a fixed day, 24 December 2026: 2D level
56, 3D level 106 and an 18-day streak. The two boards being played are really
played by the tool, tap by tap, and it stops while the last piece is still
leaving.

The panels, in order: the 3D cube, the hard board, the blocking rule drawn
out, the home screen, the streak calendar, the 3D worlds, an Expert board and
the themes. Panel three is drawn live rather than captured — a five-by-five
board with a cross where one arrow's body stops another and a tick where a
third has a clear run — and panel eight is one board captured under four
palettes and cut into four bands. Each panel takes its background hue from the
palette or the world on its screen, so eight panels do not read as eight
near-black rectangles in a search result. On a phone every capture is windowed
to the part of the screen that is actually drawn; the empty black under a board
is not framed. On a tablet the board fills the screen, so all of it is shown.

The window is one size for the whole platform, taken from the Expert board
and reused by every panel, so the eight phones come out identical and sit in
the same place. A capture with more content than fits — the home screen, the
level list — is slid into that window and loses a little from the bottom
rather than being given a phone of its own size. The headline and sub-line
sit in fixed-height boxes for the same reason: a one-line headline must not
lift that panel's phone up the frame.

App Store Connect states the accepted sizes on the slot itself. The iPhone
slot takes 2556x1179, 1179x2556, 2622x1206 and 1206x2622; the iPad slot takes
2732x2048, 2048x2732, 2752x2064 and 2064x2752.

## App icon

The game's cube with an arrow running out of each face. `tool/app_icon.dart`
draws it and `tool/generate_icons.py` writes every size, including the two for
the websites. The App Store takes the icon out of the build; Play wants
`store/play/icon_512.png` uploaded by hand. **Put that one up together with the
build that has the new icon**, or the store and the phone show different ones.

## Feature graphic (Play)

`store/play/feature_graphic.png`, 1024x500, from
`tool/generate_store_assets.py`. It cuts the 3D board out of the iPad capture
`01_blocks`, so take the captures first.

## App previews

`store/preview/`, regenerated by `tool/app_preview.sh` in about a minute:

| File | Size | Where it goes |
| --- | --- | --- |
| `app_preview_iphone_6.7.mp4` | 886x1920 | App Store, iPhone 6.5"/6.7" |
| `app_preview_ipad_12.9.mp4` | 1200x1600 | App Store, iPad 12.9" |

Both H.264, 30fps, 27.8s (30 is the most Apple takes), with a silent audio
track — Apple expects an audio track even when there is nothing to hear. The
version page states the sizes it takes: 1920x886 or 886x1920 for iPhone,
1600x1200 or 1200x1600 for iPad. Play Store takes a YouTube link instead, not
a file.

They show the 3D mode, combos and coins, so they go up with the build that has
them, not before. Six scenes, each with a caption in English: the cube coming
apart, a flat board up to the win, five 3D shapes, five themes, the streak and
Home. The themes shown are all free or bought with coins; one that needs the
Theme Pack would have to say on screen that it takes a purchase.

The recorder drives the real game, so it reaches `SoundService` the moment it
taps an arrow — and `audioplayers` has no implementation under `flutter
test`. Its `AudioPlayer` is built in a field initialiser, so turning sound
off is not enough; `tool/store_play.dart` mocks the two audioplayers method
channels, and drops the `MissingPluginException` raised by the per-player
event channel, whose name is a fresh random id that cannot be mocked ahead of
time.

## Header and search results asset

`store/header/`, generated by `tool/store_header.dart`:

| File | Size | Where it goes |
| --- | --- | --- |
| `header_universal.png` | 5244x2950 | App Store Connect → version page → Product Page Information → Header and Search Results |

App Store Connect states the sizes on that page itself: a header asset takes
5244x2950 or 3840x1646, and a search results asset takes 5244x2950, 3840x2560
or 1920x1280. 5244x2950 is the one size both accept, so the same file serves
both slots — what Apple calls a universal asset. The store crops it, so
everything that matters sits inside the centred 3840x1646 rectangle, which is
73% of the width and 56% of the height.

It shows the 3D mode on the blue of the new icon, so upload it together with the
build that has both. Apple reviews it with the version.

## Required URLs

- Privacy policy — live at https://arrows-privacy.netlify.app
- Support URL — https://arrows-privacy.netlify.app/support/ (source in `store/site/support/`)
- `app-ads.txt` — `store/site/app-ads.txt`, served from the site root so AdMob can
  crawl it. Without it AdMob reports no ad requests. The App Store Marketing
  URL points at the same domain, which is how the crawler finds it.
