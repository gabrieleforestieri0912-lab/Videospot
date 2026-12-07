# Videospot: redesign e audit per la pubblicazione sugli store

Stato al 7 dicembre 2026, branch `claude/gracious-tesla-z9insg`.

---

## 1. Il redesign in breve

Le schermate nuove sono in `docs/redesign/*.png` (render dei widget con dati di esempio, 393×852 pt).

**Idea guida.** Videospot si usa soprattutto a schermo spento: l'interfaccia deve stare zitta e lasciare il colore ai video. Prima ogni superficie era viola (sfondi a gradiente, bagliori, bordi, testi lilla). Ora:

| Ruolo | Prima | Ora |
|---|---|---|
| Sfondo | gradiente nero → viola | nero vero `#000000` (OLED, consuma meno) |
| Superfici | viola scuro `#140033` | grafite neutra `#141416` / `#1E1E21` |
| Testo | bianco + lilla | carta calda `#F3F1ED`, cenere `#A3A19C`, fumo `#6E6D69` |
| Viola | ovunque | solo azione principale, brano in riproduzione, progresso, cuore |
| Colore | dal tema | dalla copertina del video (il player si tinge con l'artwork sfocato) |

**Tipografia.** Funnel Display (titoli) + Funnel Sans (testo): la stessa famiglia del sito, ora inclusa nell'app (`assets/fonts`, licenza OFL). Scala 1,25 a partire da 15 px, cifre tabulari per tempi e durate.

**Elemento distintivo.** Le tre barre del logo diventano l'unica animazione ricorrente: segnano il brano che stai ascoltando (in libreria, sul benvenuto, sul paywall). Si fermano in pausa e quando il sistema chiede di ridurre il movimento.

**Cosa è cambiato, schermata per schermata**

- **Benvenuto + accesso**: unificati. Prima c'erano tre schermate (welcome, login, register) per lo stesso tasto "Google"; il link "Hai già un account? Accedi con Google" portava a se stesso. Ora c'è una sola schermata, con il rimando a Termini e Privacy.
- **Shell**: tolto il FAB "Import", che copriva il tab Account. L'aggiunta di un video ora è un "+" nel titolo della libreria. Mini player e tab bar sono in un unico blocco, con una barra di progresso sottile.
- **Libreria**: lista invece di griglia a card vuote; filtri Tutti / Preferiti / Da finire; riepilogo "6 video, 15 h 5 min di ascolto"; progresso sulla miniatura; il brano in corso è evidenziato.
- **Player**: sfondo dalla copertina sfocata; un tasto play grande e chiaro; velocità e timer in due pillole invece di 7 chip; tempo rimanente; cuore accanto al titolo.
- **Playlist**: copertina a mosaico con le miniature; tasti Riproduci / Casuale nel dettaglio; eliminazione da menu e non più solo da pressione lunga.
- **Aggiungi video**: tasto "Incolla" dagli appunti, riconosce da solo i link di canale, toglie gli esempi da sviluppatore (Rick Astley), dice chiaro che per ora funziona solo YouTube (prima accettava TikTok e Instagram e poi falliva).
- **Account**: profilo, scheda del piano, gruppi Supporto / Informazioni / Accesso. Aggiunta **Elimina account** (obbligatoria sugli store).
- **Paywall nuovo (`/premium`)**: piani annuale e mensile, risparmio calcolato, nota sul rinnovo automatico richiesta dagli store. Si apre da Account e da "Importa tutto il canale".
- **Testi**: tutta l'app in italiano (prima c'era un misto di italiano e inglese), errori che dicono cosa fare.
- **Accessibilità**: la dimensione del testo di sistema ora è rispettata (prima era bloccata a 1,0; ora il limite è 1,3×), tooltip ed etichette per lo screen reader sui controlli del player, transizione "indietro predittivo" su Android.

**Da fare tu dopo il merge**

1. `flutter pub get` (nuove dipendenze: `flutter_localizations`, vincolo `intl` allargato).
2. Sul DB esistente esegui, in ordine, i due file in `supabase/migrations/`: piani, RevenueCat, `delete_my_account()`, pulizia delle colonne Stripe e limite del piano gratuito.
3. Configura RevenueCat, gli store e le Edge Functions (sezione 4.3).

---

## 2. Bloccanti per la pubblicazione (P0)

### 2.1 Estrazione audio da YouTube: rischio di rifiuto molto alto

L'app usa `youtube_explode_dart` per prendere lo stream audio da YouTube e riprodurlo in background, fuori dal player ufficiale. Questo:

- viola i Termini di YouTube e le YouTube API Services Policies (niente download o accesso ai contenuti fuori dal player ufficiale, niente riproduzione in background separata dal video);
- **App Store**: la linea guida 5.2.3 vieta esplicitamente le app che salvano, convertono o scaricano media da fonti terze (YouTube compreso) senza autorizzazione. Il rifiuto è praticamente certo;
- **Google Play**: le norme sulla proprietà intellettuale e sull'abuso di servizi di terzi portano alla rimozione di app di questo tipo, spesso dopo un reclamo, e l'account sviluppatore rischia la sospensione.

Le strade realistiche:

| Opzione | Store | Note |
|---|---|---|
| Distribuire l'APK fuori dagli store (come fai già dal sito) | Android | La strada che hai oggi. Gli abbonamenti con Stripe vanno bene fuori da Play. |
| Spostare il prodotto su contenuti con licenza: podcast (RSS), audio caricato dall'utente, archivi aperti | entrambi | Riusa tutto il player, la libreria e le playlist. |
| Player ufficiale YouTube (IFrame) senza background | entrambi | Toglie proprio la funzione chiave: ha poco senso. |

Decidi questo **prima** di investire in IAP, schede store e marketing.

### 2.2 Pagamenti: Stripe non va bene per un abbonamento digitale venduto in app

Sbloccare funzioni nell'app con un pagamento Stripe viola Play Payments Policy e App Store 3.1.1. Dentro gli store servono Google Play Billing e StoreKit: ora l'app usa RevenueCat (sezione 4) e Stripe è stato rimosso. Eccezioni, se ti servono: link esterno al pagamento sullo storefront USA dell'App Store (dopo la sentenza Epic del 2025), condizioni alternative UE (DMA) per l'App Store e fatturazione alternativa di Play nello SEE. Tutte e tre hanno commissioni e requisiti di UI precisi.

Il limite del piano gratuito è applicato dal database (sezione 4.5): un'app modificata non può importare canali interi senza Plus.

### 2.3 Eliminazione dell'account: fatta in app, manca la pagina web

- In app: fatto (Account → Elimina account → `delete_my_account()`).
- Google Play chiede anche un **URL web** dove chiedere la cancellazione senza reinstallare l'app: aggiungi `/elimina-account` sul sito e indicalo nel modulo Sicurezza dei dati.

### 2.4 iOS: progetto incompleto e Sign in with Apple

- In `ios/` mancano `Runner.xcodeproj`, gli asset e le icone. Rigeneralo con `flutter create --platforms=ios .`, poi ricontrolla `Info.plist`.
- Manca lo URL scheme `com.videospot.app` in `CFBundleURLTypes`: senza, il ritorno dal login Google non arriva all'app.
- **Linea guida 4.8**: se offri il login con Google devi offrire anche Sign in with Apple (o un login equivalente che protegga la privacy). Supabase lo supporta (`signInWithApple`, pacchetto `sign_in_with_apple`).
- Serve `PrivacyInfo.xcprivacy` (manifest privacy, obbligatorio dal 2024), con le API "required reason" usate da `shared_preferences` e simili.

### 2.5 Android: build di release

- **Firma**: `build.gradle.kts` non ha un `signingConfig` di release. Crea la upload key, mettila in `key.properties` (fuori da git) e attiva Play App Signing.
- **targetSdk 34 è troppo basso**: Play richiede di puntare all'ultima API entro un anno dal suo rilascio (da agosto 2026 serve API 36 per app nuove e aggiornamenti). Alza `targetSdk` e prova notifiche, servizio in primo piano ed edge-to-edge.
- Togli `android:usesCleartextTraffic="true"` e `android:requestLegacyExternalStorage="true"` dal manifest: non servono e insospettiscono i revisori.
- Attiva R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) con le regole ProGuard di `just_audio` / `audio_service`.
- Esporta un **AAB** (`flutter build appbundle`), non un APK.
- `POST_NOTIFICATIONS` (Android 13+): oggi non viene mai chiesto il permesso. Chiedilo alla prima riproduzione, spiegando che serve per i comandi sulla schermata di blocco.

### 2.6 Privacy e moduli degli store

- L'informativa privacy e i termini sul sito dicono che l'app è gratuita e senza pagamenti (commit `a21fb92`). Con gli abbonamenti vanno aggiornati: chi incassa (Google e Apple, con RevenueCat come responsabile del trattamento), quali dati (ID acquisto, stato abbonamento), per quanto tempo.
- Compila **Sicurezza dei dati** (Play) e **Privacy dell'app** (App Store): email e nome (account), ID utente, cronologia di ascolto (libreria/progresso), feedback, dati di acquisto.
- Il piano gratuito nel DB prometteva funzioni che non esistono (320 kbps, download offline, statistiche avanzate, sync). Le ho tolte dal seed: un abbonamento che promette funzioni mancanti viene rifiutato (Apple 3.1.2 e 2.3.1).

---

## 3. Mancanze importanti, non bloccanti (P1)

**Qualità e operatività**
- Crash reporting: nessuno. Aggiungi Sentry (`sentry_flutter`) o Firebase Crashlytics prima del lancio.
- Analytics: nessuno. Se lo aggiungi, chiedi il consenso (GDPR) e dichiaralo nei moduli privacy.
- Test: la cartella `test/` non esiste. Almeno i test dei modelli (`Video`, `SubscriptionPlan`), del parsing degli URL in `YouTubeService` e un test widget per schermata.
- CI: nessuna. Una GitHub Action con `flutter analyze`, `flutter test` e `flutter build appbundle` su ogni PR.
- Configurazione: `.env` viene incluso negli asset dell'APK. Ora contiene solo chiavi pubbliche, ma è meglio passarle con `--dart-define-from-file` e togliere `flutter_dotenv`.
- Dipendenze: molti pacchetti hanno versioni più nuove (`flutter pub outdated`). `flutter_stripe` è stato tolto.

**Prodotto**
- Lingue: l'app ora è tutta in italiano, con testi scritti nel codice. Per la scheda in inglese sposta le stringhe in file ARB (`flutter gen-l10n`).
- Gestione abbonamento: un link "Gestisci abbonamento" (Play: `https://play.google.com/store/account/subscriptions`, iOS: `showManageSubscriptions`) e "Ripristina acquisti" sul paywall (obbligatorio per Apple).
- Versione app e "Informazioni" nell'account (`package_info_plus`).
- Richiesta di recensione dopo qualche ascolto completato (`in_app_review`).
- Offline: la coda di importazione c'è, ma la libreria non ha una cache locale leggibile senza rete.
- Splash e icona: lo splash Android è bianco e l'app si apre sul nero, quindi all'avvio c'è un lampo. Serve una versione del logo per fondo scuro (la parte nera del logo sparirebbe sul nero), poi metti lo sfondo nero in `drawable*/launch_background.xml`. Aggiungi anche l'icona monocromatica per le icone a tema di Android 13+.

**Materiale per le schede store**
- Screenshot (Play: almeno 2, telefono 16:9 o 9:16; iOS: 6,9" e 6,5"). Puoi partire da `docs/redesign/`.
- Feature graphic 1024×500 (Play), icona 512×512 (Play) e 1024×1024 (iOS).
- Titolo (30 caratteri), descrizione breve (80) e lunga; parole chiave (iOS, 100 caratteri).
- Questionario di classificazione dei contenuti, categoria (Musica e audio), email e URL di supporto, URL della privacy.
- Account demo per i revisori: con il solo login Google, Apple chiede credenziali funzionanti o una demo. Prepara un account di prova.

---

## 4. Abbonamenti con RevenueCat (implementato)

### 4.1 Come funziona

```
 App (Flutter)                RevenueCat                  Supabase
 ─────────────                ──────────                  ────────
 PurchasesService   ──────►  Play Billing / StoreKit
   logIn(supabaseUserId)      valida le ricevute,
   getOfferings()             rinnovi, prove, rimborsi
   purchase(package)                │
   restorePurchases()               │ webhook
        │                           ▼
        │                     revenuecat-webhook  ────►  users.subscription_*
        │                     (rilegge lo stato           subscription_events
        │                      da RevenueCat)
        └── dopo l'acquisto ► revenuecat-sync ─────────►  users (solo il chiamante)
```

- L'app usa `CustomerInfo` per sbloccare subito la UI (`isPlusProvider`), e il DB per tutto il resto.
- Il webhook non si fida del payload: per ogni utente coinvolto rilegge lo stato da `GET /v1/subscribers/{id}` con la chiave segreta. Eventi duplicati, fuori ordine, trasferimenti e alias si risolvono da soli.
- I client non possono più scriversi `subscription_type = 'premium'` da soli: un trigger lo impedisce (prima la policy `users_policy` lo permetteva).
- `CANCELLATION` non toglie l'accesso: l'utente resta Plus fino alla scadenza. Durante il periodo di grazia resta Plus e vede l'avviso "Problema col pagamento".

File:

| Dove | Cosa |
|---|---|
| `supabase/migrations/20261207120000_revenuecat_pricing.sql` | Piani, colonne abbonamento, trigger di protezione, `subscription_events`, `is_plus()` |
| `supabase/migrations/20261207130000_cleanup_and_import_limit.sql` | Elimina le colonne Stripe e `subscription_expiry`, limite di 10 video all'ora per il piano gratuito |
| `supabase/functions/revenuecat-webhook` | Riceve gli eventi di RevenueCat |
| `supabase/functions/revenuecat-sync` | Sincronizza l'utente loggato subito dopo un acquisto o un ripristino |
| `lib/services/purchases_service.dart` | Wrapper di `purchases_flutter` |
| `lib/providers/subscription_provider.dart` | Offering, `CustomerInfo`, `isPlusProvider`, acquisto e ripristino |
| `lib/screens/premium_screen.dart` | Paywall, stato abbonamento, "Ripristina", "Gestisci abbonamento" |

Stripe è stato rimosso del tutto: pacchetto, servizio, funzioni e colonne `stripe_*` (la seconda migrazione le elimina).

### 4.2 Prodotti (devono coincidere ovunque)

| Piano | Prezzo | Pacchetto RevenueCat | Google Play | App Store |
|---|---|---|---|---|
| Mensile | 4,99 € | `$rc_monthly` | abbonamento `plus`, piano base `monthly` | `videospot_plus_monthly` |
| Annuale | 39,99 € | `$rc_annual` | abbonamento `plus`, piano base `yearly` | `videospot_plus_yearly` |

Entitlement: `plus`. I prezzi mostrati nel paywall arrivano dallo store (`priceString`), quelli in `subscription_plans` servono solo da riserva quando lo store non risponde. Se cambi un id, aggiornalo anche nella tabella.

### 4.3 Configurazione, in ordine

**Database**
1. Sul database esistente esegui, in quest'ordine, `supabase/migrations/20261207120000_revenuecat_pricing.sql` e `supabase/migrations/20261207130000_cleanup_and_import_limit.sql` (SQL editor oppure `supabase db push`). Sono idempotenti. Su un progetto nuovo basta `supabase/schema.sql`, che contiene già tutto.

**Google Play Console**
2. Monetizza → Abbonamenti → crea `plus` con i piani base `monthly` (1 mese, rinnovo automatico) e `yearly` (1 anno). Una prova gratuita si aggiunge come offerta sul piano base: l'app la mostra da sola ("Prova gratis per 7 giorni").
3. Per creare prodotti serve un'app già caricata con il permesso Billing: carica un AAB nella traccia di test interno (`purchases_flutter` aggiunge il permesso).
4. Crea un service account con accesso alle API finanziarie e collegalo in RevenueCat (Project settings → Google Play). Attiva anche le notifiche in tempo reale (RTDN) dal pannello di RevenueCat.

**App Store Connect** (quando il progetto iOS sarà pronto, vedi 2.4)
5. Contratto Paid Apps, dati fiscali e bancari.
6. Gruppo di abbonamenti "Videospot Plus" con `videospot_plus_monthly` e `videospot_plus_yearly`.
7. Chiave In-App Purchase (.p8) caricata in RevenueCat. In Xcode: capability **In-App Purchase**.

**RevenueCat**
8. Products: importa i prodotti dei due store.
9. Entitlements: `plus`, con tutti e quattro i prodotti collegati.
10. Offerings: offering `default` (impostata come current) con `$rc_monthly` e `$rc_annual`.
11. API keys: copia la chiave pubblica Android (`goog_…`) e iOS (`appl_…`) nel `.env` dell'app come `REVENUECAT_ANDROID_KEY` e `REVENUECAT_IOS_KEY`. Crea anche una **secret key v1** (`sk_…`) per Supabase.
12. Integrations → Webhooks: URL `https://<progetto>.supabase.co/functions/v1/revenuecat-webhook`, header Authorization con un valore casuale lungo (ad esempio `openssl rand -hex 32`).

**Supabase Edge Functions**
13. Imposta i segreti:

```bash
supabase secrets set REVENUECAT_SECRET_API_KEY=sk_... REVENUECAT_WEBHOOK_AUTH=<lo stesso valore del punto 12>
```

   `REVENUECAT_ENTITLEMENT_ID` è facoltativo (predefinito `plus`).
14. Pubblica le funzioni. Il webhook non riceve un JWT Supabase, quindi va pubblicato senza verifica:

```bash
supabase functions deploy revenuecat-webhook --no-verify-jwt
```

```bash
supabase functions deploy revenuecat-sync
```

15. Elimina le vecchie funzioni Stripe dal progetto, se erano pubblicate:

```bash
supabase functions delete stripe-checkout
```

```bash
supabase functions delete stripe-webhook
```

**Build**
16. Serve Flutter 3.44 o successivo: lo richiedono le dipendenze attuali (`purchases_flutter` da solo chiede 3.41). Senza chiavi nel `.env`, o su desktop e web, l'app parte lo stesso e il paywall mostra "Acquisti non disponibili".

### 4.4 Test

- Dal pannello RevenueCat invia un evento di test al webhook: deve rispondere 200 e comparire in `subscription_events`.
- Play: aggiungi il tuo account ai tester di licenza e installa dalla traccia di test interno. Gli abbonamenti di test si rinnovano ogni 5 minuti (mensile) e scadono dopo 6 rinnovi.
- Apple: file StoreKit Configuration in Xcode, poi account Sandbox.
- Da provare: acquisto, prova gratuita, ripristino su un secondo dispositivo, disdetta (resta Plus fino alla scadenza), scadenza, cambio mensile ↔ annuale, rimborso, logout e login con un altro account.
- Verifica sul DB: `select subscription_type, current_period_end, subscription_will_renew from users where id = '<uid>';`

### 4.5 Limite del piano gratuito, lato server

L'import parla con YouTube dal telefono, quindi il database non può distinguere un import di canale da tanti import singoli. Controlla però l'effetto: un account gratuito aggiunge al massimo **10 video in un'ora** alla libreria. Un canale (25 video) non passa, mentre l'uso normale (un link alla volta) non se ne accorge. Plus non ha limiti.

- Trigger `user_videos_free_limit` (AFTER INSERT): salvare progresso e preferiti non viene mai bloccato.
- Trigger `user_videos_protect_created_at`: il client non può retrodatare i video per aggirare il conteggio.
- `free_videos_left()` restituisce quanti video restano nell'ora (NULL per Plus).
- Per cambiare il limite modifica il numero in `free_videos_per_hour()`.

L'app intercetta l'errore e mostra "Con il piano gratuito puoi aggiungere fino a 10 video all'ora" con il tasto "Scopri Plus".

### 4.6 Requisiti di UI coperti dal paywall

- Prezzo e periodo accanto al tasto ("Abbonati a 39,99 € all'anno"), prezzo mensile equivalente e percentuale di risparmio.
- Prova gratuita descritta con il prezzo che segue.
- Testo sul rinnovo automatico e sulla disdetta, link a Termini e Privacy.
- "Ripristina" in alto a destra e "Gestisci abbonamento" che apre la pagina dello store.
- Avviso di pagamento non riuscito durante il periodo di grazia, anche nella schermata Account.


---

## 5. Ordine consigliato

1. Decidi la questione YouTube (2.1): cambia cosa ha senso fare dopo.
2. Se resti su YouTube fuori dagli store: RevenueCat può gestire anche pagamenti web (Stripe o RevenueCat Web Billing) sullo stesso entitlement `plus`.
3. Se vai sugli store con contenuti consentiti: configura RevenueCat e gli store (sez. 4.3), Sign in with Apple, progetto iOS, firma Android e targetSdk, moduli privacy, poi le schede store.
4. In parallelo: crash reporting, CI e test di base.
